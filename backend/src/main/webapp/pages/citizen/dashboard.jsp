<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My Dashboard — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
  <script src="${pageContext.request.contextPath}/static/vendor/chartjs/chart.umd.js"></script>
</head>
<body data-theme="light">

<%@ include file="/WEB-INF/includes/sidebar.jsp" %>

<!-- ════════ MAIN CONTENT ════════ -->
<div class="dashboard-layout">
  <main class="dashboard-main">

    <%@ include file="/WEB-INF/includes/topbar.jsp" %>

    <!-- Page Content -->
    <div class="dashboard-content">

      <!-- Page Header -->
      <div class="page-header flex justify-between items-center">
        <div>
          <h1 class="page-title">
            Welcome, <c:out value="${sessionScope.user.firstName}"/>! 👋
          </h1>
          <p class="page-subtitle">Here's what's happening with your civic reports</p>
        </div>
        <a href="${pageContext.request.contextPath}/citizen/report" class="btn btn-primary">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>
          Report New Issue
        </a>
      </div>

      <!-- ── STAT CARDS ── -->
      <div class="grid grid-cols-4 gap-4" style="margin-bottom:28px;">
        <div class="stat-card blue animate-slide-up stagger-1">
          <div class="stat-icon blue">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 12h6M9 16h6M17 21H7a2 2 0 01-2-2V5a2 2 0 012-2h7l5 5v11a2 2 0 01-2 2z"/></svg>
          </div>
          <div class="stat-value" data-count="${totalCount}">0</div>
          <div class="stat-label">Total Reports</div>
          <div class="stat-change up">${pendingCount} awaiting action</div>
        </div>

        <div class="stat-card green animate-slide-up stagger-2">
          <div class="stat-icon green">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg>
          </div>
          <div class="stat-value" data-count="${resolvedCount}">0</div>
          <div class="stat-label">Resolved</div>
          <div class="stat-change up">${resolvedRate}% resolved</div>
        </div>

        <div class="stat-card amber animate-slide-up stagger-3">
          <div class="stat-icon amber">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
          </div>
          <div class="stat-value" data-count="${inProgressCount}">0</div>
          <div class="stat-label">In Progress</div>
          <div class="stat-change up">${rejectedCount} rejected</div>
        </div>

        <div class="stat-card animate-slide-up stagger-4" style="--cat-color:#8B5CF6;">
          <div class="stat-icon" style="background:#EDE9FE;color:#7C3AED;">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 15l-2 5L4 18l8-3 8 3-6 2-2-5zM12 3l1.09 3.26L16 7.27l-2.45 2.39.58 3.34L12 11.27l-3.13 1.73.58-3.34L7 7.27l2.91-1.01L12 3z"/></svg>
          </div>
          <div class="stat-value" data-count="${civicPoints}">0</div>
          <div class="stat-label">Civic Points</div>
          <div class="stat-change up">&nbsp;</div>
        </div>
      </div>

      <!-- ── MAIN GRID ── -->
      <div class="grid" style="grid-template-columns:1fr 340px;gap:24px;margin-bottom:24px;">

        <!-- Recent Complaints -->
        <div class="card">
          <div class="card-header flex justify-between items-center">
            <h3 style="font-size:1rem;font-weight:700;">Recent Complaints</h3>
            <div class="flex gap-2">
              <div class="filter-bar">
                <button class="filter-chip active" onclick="filterComplaints('all',this)">All</button>
                <button class="filter-chip" onclick="filterComplaints('PENDING',this)">Pending</button>
                <button class="filter-chip" onclick="filterComplaints('RESOLVED',this)">Resolved</button>
                <button class="filter-chip" onclick="filterComplaints('REJECTED',this)">Rejected</button>
              </div>
              <a href="${pageContext.request.contextPath}/citizen/complaints" class="btn btn-ghost btn-sm">View All</a>
            </div>
          </div>
          <div class="card-body" style="padding:0;">
            <div class="table-wrapper" style="border:none;border-radius:0;box-shadow:none;">
              <table class="table">
                <thead>
                  <tr>
                    <th>Complaint ID</th>
                    <th>Issue</th>
                    <th>Category</th>
                    <th>Status</th>
                    <th>Date</th>
                    <th>Action</th>
                  </tr>
                </thead>
                <tbody id="complaintsTable">
                  <c:forEach var="c" items="${complaints}">
                    <tr class="complaint-row" data-status="${c.statusGroup}">
                      <td><span style="font-family:var(--font-data);font-size:0.78rem;font-weight:700;color:var(--gray-400);"><c:out value="${c.complaintId}"/></span></td>
                      <td>
                        <div style="font-weight:600;font-size:0.875rem;"><c:out value="${c.title}"/></div>
                        <div style="font-size:0.75rem;color:var(--gray-400);">📍 <c:out value="${c.location}"/></div>
                        <c:if test="${c.rejected and not empty c.rejectionReason}">
                          <div style="font-size:0.75rem;color:var(--danger-600,#DC2626);margin-top:2px;">Reason: <c:out value="${c.rejectionReason}"/></div>
                        </c:if>
                      </td>
                      <td><span class="cat-chip cat-${c.categoryClass}"><c:out value="${c.category}"/></span></td>
                      <td><span class="badge badge-${c.statusClass}"><c:out value="${c.statusLabel}"/></span></td>
                      <td style="font-size:0.8rem;color:var(--gray-400);"><c:out value="${c.createdDateStr}"/></td>
                      <td><a href="${pageContext.request.contextPath}/citizen/complaint/${c.complaintId}" class="btn btn-ghost btn-xs">View</a></td>
                    </tr>
                  </c:forEach>
                  <c:if test="${empty complaints}">
                    <tr><td colspan="6" style="text-align:center;padding:40px 16px;color:var(--gray-400);">
                      <div style="font-size:2rem;margin-bottom:8px;">📭</div>
                      <div style="font-weight:600;color:var(--gray-600,#4B5563);">No complaints submitted yet.</div>
                      <div style="font-size:0.8rem;margin-top:4px;">Spotted a civic issue? <a href="${pageContext.request.contextPath}/citizen/report" class="auth-link">Report it now</a>.</div>
                    </td></tr>
                  </c:if>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- Right Column -->
        <div style="display:flex;flex-direction:column;gap:20px;">

          <!-- Quick Report -->
          <div class="card">
            <div class="card-body" style="padding:20px;text-align:center;">
              <div style="width:56px;height:56px;background:linear-gradient(135deg,var(--civic-blue-500),var(--civic-blue-600));border-radius:16px;display:flex;align-items:center;justify-content:center;margin:0 auto 14px;box-shadow:var(--shadow-blue);">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="2.5"><path d="M12 5v14M5 12h14"/></svg>
              </div>
              <h4 style="font-size:0.95rem;font-weight:700;margin-bottom:6px;">Quick Report</h4>
              <p style="font-size:0.8rem;color:var(--gray-400);margin-bottom:16px;">Spotted an issue? Report it in under 30 seconds.</p>
              <a href="${pageContext.request.contextPath}/citizen/report" class="btn btn-primary w-full" style="justify-content:center;">
                Report an Issue
              </a>
            </div>
          </div>

          <!-- Civic Points Card -->
          <div class="card" style="background:linear-gradient(135deg,var(--civic-blue-800),var(--civic-blue-700));border:none;">
            <div class="card-body" style="padding:20px;">
              <div style="display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:14px;">
                <div>
                  <div style="font-size:0.72rem;font-weight:600;text-transform:uppercase;letter-spacing:0.08em;color:rgba(255,255,255,0.5);margin-bottom:4px;">Civic Points</div>
                  <div style="font-size:2rem;font-weight:900;color:white;font-family:var(--font-data);"><c:out value="${civicPoints}"/> <span style="font-size:1rem;color:rgba(255,255,255,0.5);">pts</span></div>
                </div>
                <div style="font-size:1.5rem;">🏆</div>
              </div>
              <div class="progress-bar" style="margin-bottom:8px;">
                <div class="progress-fill blue" style="width:${tierPercent}%;"></div>
              </div>
              <div style="font-size:0.72rem;color:rgba(255,255,255,0.5);"><c:choose><c:when test="${pointsToNext > 0}">${pointsToNext} more points to reach ${tierName} tier</c:when><c:otherwise>Top tier reached</c:otherwise></c:choose></div>
              <div style="margin-top:14px;padding-top:14px;border-top:1px solid rgba(255,255,255,0.1);">
                <div style="display:flex;justify-content:space-between;">
                  <div style="text-align:center;">
                    <div style="font-size:0.95rem;font-weight:800;color:white;">${totalCount}</div>
                    <div style="font-size:0.65rem;color:rgba(255,255,255,0.4);">Reports</div>
                  </div>
                  <div style="text-align:center;">
                    <div style="font-size:0.95rem;font-weight:800;color:white;"><c:choose><c:when test="${cityRank > 0}">#${cityRank}</c:when><c:otherwise>—</c:otherwise></c:choose></div>
                    <div style="font-size:0.65rem;color:rgba(255,255,255,0.4);">City Rank</div>
                  </div>
                  <div style="text-align:center;">
                    <div style="font-size:0.95rem;font-weight:800;color:white;"><c:choose><c:when test="${not empty avgRating}">${avgRating}★</c:when><c:otherwise>—</c:otherwise></c:choose></div>
                    <div style="font-size:0.65rem;color:rgba(255,255,255,0.4);">Avg Rating</div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Latest Update -->
          <div class="card">
            <div class="card-header"><h4 style="font-size:0.875rem;font-weight:700;">Latest Update</h4></div>
            <div class="card-body" style="padding:16px;">
              <c:choose>
                <c:when test="${not empty latest}">
                  <div style="font-size:0.8rem;font-weight:600;margin-bottom:12px;"><c:out value="${latest.complaintId}"/> · <c:out value="${latest.title}"/></div>
                  <c:choose>
                    <c:when test="${latest.rejected}">
                      <div style="padding:10px 12px;border-radius:8px;background:#FEF2F2;color:#B91C1C;font-size:0.8rem;">
                        <strong>Rejected</strong><c:if test="${not empty latest.rejectionReason}"> — <c:out value="${latest.rejectionReason}"/></c:if>
                      </div>
                    </c:when>
                    <c:otherwise>
                      <div class="timeline" style="padding-left:20px;">
                        <div class="timeline-item completed"><div class="timeline-dot">✓</div><div class="timeline-content"><div class="timeline-title" style="font-size:0.78rem;">Submitted</div><div class="timeline-time"><c:out value="${latest.createdAtStr}"/></div></div></div>
                        <div class="timeline-item ${latest.trackerStep >= 2 ? 'completed' : (latest.trackerStep == 1 ? 'active' : '')}"><div class="timeline-dot">${latest.trackerStep >= 2 ? '✓' : (latest.trackerStep == 1 ? '●' : '')}</div><div class="timeline-content"><div class="timeline-title" style="font-size:0.78rem;">Reviewed by Admin</div></div></div>
                        <div class="timeline-item ${latest.trackerStep >= 3 ? 'completed' : (latest.trackerStep == 2 ? 'active' : '')}"><div class="timeline-dot">${latest.trackerStep >= 3 ? '✓' : (latest.trackerStep == 2 ? '●' : '')}</div><div class="timeline-content"><div class="timeline-title" style="font-size:0.78rem;">Assigned to Officer</div><c:if test="${not empty latest.assignedAtStr}"><div class="timeline-time"><c:out value="${latest.assignedAtStr}"/></div></c:if></div></div>
                        <div class="timeline-item ${latest.trackerStep >= 4 ? 'completed' : (latest.trackerStep == 3 ? 'active' : '')}"><div class="timeline-dot">${latest.trackerStep >= 4 ? '✓' : (latest.trackerStep == 3 ? '●' : '')}</div><div class="timeline-content"><div class="timeline-title" style="font-size:0.78rem;">${latest.trackerStep >= 4 ? 'Resolved' : 'In Progress / Resolution'}</div></div></div>
                      </div>
                    </c:otherwise>
                  </c:choose>
                  <a href="${pageContext.request.contextPath}/citizen/complaint/${latest.complaintId}" class="btn btn-ghost btn-sm w-full" style="justify-content:center;margin-top:12px;">View Full Timeline</a>
                </c:when>
                <c:otherwise><div style="text-align:center;font-size:0.82rem;color:var(--gray-400);padding:12px 0;">No complaints submitted yet.</div></c:otherwise>
              </c:choose>
            </div>
          </div>
        </div>
      </div>

      <!-- ── SECOND ROW ── -->
      <div class="grid" style="grid-template-columns:1fr 1fr;gap:24px;">

        <!-- Activity Chart -->
        <div class="card">
          <div class="card-header flex justify-between items-center">
            <h3 style="font-size:1rem;font-weight:700;">My Complaint Activity</h3>
            <span style="font-size:0.8rem;color:var(--gray-400);">Last 6 months</span>
          </div>
          <div class="card-body">
            <canvas id="activityChart" height="200"></canvas>
          </div>
        </div>

        <!-- Category Breakdown -->
        <div class="card">
          <div class="card-header">
            <h3 style="font-size:1rem;font-weight:700;">Complaints by Category</h3>
          </div>
          <div class="card-body" style="display:flex;gap:20px;align-items:center;">
            <div style="width:160px;flex-shrink:0;">
              <canvas id="categoryChart"></canvas>
            </div>
            <div style="flex:1;">
              <div class="cat-legend">
                <c:forEach var="e" items="${categoryCounts}" varStatus="st">
                  <div class="cat-legend-item">
                    <div class="cat-dot" data-i="${st.index}"></div>
                    <div class="cat-legend-info"><span><c:out value="${e.key}"/></span><span style="font-weight:700;color:var(--gray-900);">${e.value}</span></div>
                  </div>
                </c:forEach>
                <c:if test="${empty categoryCounts}"><div style="font-size:0.82rem;color:var(--gray-400);">No data yet.</div></c:if>
              </div>
            </div>
          </div>
        </div>
      </div>

    </div>
  </main>
</div>

<!-- Toast -->
<div class="toast-container"></div>

<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
const PALETTE = ['#EF4444','#10B981','#F59E0B','#3B82F6','#8B5CF6','#14B8A6','#EC4899','#6B7280'];
document.querySelectorAll('.cat-dot[data-i]').forEach(d => d.style.background = PALETTE[d.dataset.i % PALETTE.length]);

const ctx1 = document.getElementById('activityChart');
if (ctx1) {
  new Chart(ctx1, {
    type: 'bar',
    data: {
      labels: ${chartLabels},
      datasets: [
        { label: 'Reported', data: ${chartReported}, backgroundColor: 'rgba(30,111,191,0.8)', borderRadius: 6 },
        { label: 'Resolved', data: ${chartResolved}, backgroundColor: 'rgba(16,185,129,0.8)', borderRadius: 6 }
      ]
    },
    options: {
      responsive: true,
      plugins: { legend: { position: 'top', labels: { font: { family: 'Inter', size: 12 }, boxWidth: 12, padding: 16 } } },
      scales: {
        x: { grid: { display: false }, ticks: { font: { family: 'Inter', size: 11 } } },
        y: { beginAtZero: true, grid: { color: 'rgba(0,0,0,0.05)' }, ticks: { font: { family: 'Inter', size: 11 }, stepSize: 1, precision: 0 } }
      }
    }
  });
}

const ctx2 = document.getElementById('categoryChart');
if (ctx2) {
  const vals = ${catValues};
  new Chart(ctx2, {
    type: 'doughnut',
    data: {
      labels: ${catLabels},
      datasets: [{ data: vals.length ? vals : [1], backgroundColor: vals.length ? PALETTE : ['#E5E7EB'], borderWidth: 0, hoverOffset: 4 }]
    },
    options: { responsive: true, cutout: '65%', plugins: { legend: { display: false }, tooltip: { enabled: vals.length > 0 } } }
  });
}

function filterComplaints(status, btn) {
  document.querySelectorAll('.filter-chip').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
  document.querySelectorAll('.complaint-row').forEach(row => {
    row.style.display = status === 'all' || row.dataset.status === status || (status === 'PENDING' && row.dataset.status === 'SUBMITTED') ? '' : 'none';
  });
}
</script>
</body>
</html>
