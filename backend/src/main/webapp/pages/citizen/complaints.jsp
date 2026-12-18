<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My Complaints — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/topbar.jsp" %>
    <div class="dashboard-content">

      <div class="page-header flex justify-between items-center">
        <div><h1 class="page-title">My Complaints</h1><p class="page-subtitle">Track all your reported civic issues</p></div>
        <a href="${pageContext.request.contextPath}/citizen/report" class="btn btn-primary">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>
          Report New Issue
        </a>
      </div>

      <!-- Quick filter + search -->
      <div style="display:flex;gap:12px;margin-bottom:20px;flex-wrap:wrap;align-items:center;">
        <div class="filter-bar">
          <button class="filter-chip active" onclick="filterCitizenComplaints('all',this)">All</button>
          <button class="filter-chip" onclick="filterCitizenComplaints('SUBMITTED',this)">📨 Submitted</button>
          <button class="filter-chip" onclick="filterCitizenComplaints('PENDING',this)">⏳ Pending</button>
          <button class="filter-chip" onclick="filterCitizenComplaints('ASSIGNED',this)">🔧 Assigned</button>
          <button class="filter-chip" onclick="filterCitizenComplaints('IN_PROGRESS',this)">🔵 In Progress</button>
          <button class="filter-chip" onclick="filterCitizenComplaints('RESOLVED',this)">✅ Resolved</button>
          <button class="filter-chip" onclick="filterCitizenComplaints('REJECTED',this)">❌ Rejected</button>
        </div>
        <div class="search-bar" style="margin-left:auto;">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
          <input type="text" placeholder="Search by ID or title..." oninput="searchMyComplaints(this.value)">
        </div>
        <select class="form-control" style="width:auto;font-size:0.8rem;" onchange="sortMyComplaints(this.value)">
          <option value="date_desc">Newest First</option>
          <option value="date_asc">Oldest First</option>
          <option value="priority">By Priority</option>
          <option value="status">By Status</option>
        </select>
        <button class="btn btn-ghost btn-sm" onclick="window.print()">🖨️ Print</button>
      </div>

      <!-- Complaints grid -->
      <div id="complaintCards" style="display:grid;grid-template-columns:repeat(auto-fill,minmax(340px,1fr));gap:16px;">

        <c:forEach var="c" items="${complaints}">
          <a href="${pageContext.request.contextPath}/citizen/complaint/${c.complaintId}" class="complaint-card" style="text-decoration:none;display:block;"
             data-status="${c.statusGroup}" data-date="${c.id}" data-priority="${c.priority}">
            <div class="complaint-meta">
              <span style="font-family:var(--font-data);font-size:0.72rem;font-weight:700;color:var(--gray-400);"><c:out value="${c.complaintId}"/></span>
              <span class="badge badge-${c.statusClass}" style="margin-left:auto;"><c:out value="${c.statusLabel}"/></span>
            </div>
            <div class="complaint-title"><c:out value="${c.title}"/></div>
            <div class="complaint-desc"><c:out value="${c.description}"/></div>
            <c:if test="${c.rejected}">
              <div style="margin:8px 0;padding:8px 10px;border-radius:8px;background:#FEF2F2;color:#B91C1C;font-size:0.78rem;">
                <strong>Rejected.</strong> Reason: <c:out value="${c.rejectionReason}"/>
              </div>
            </c:if>
            <div class="complaint-footer">
              <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
                <span class="cat-chip cat-${c.categoryClass}" style="font-size:0.7rem;"><c:out value="${c.category}"/></span>
                <span class="priority-badge ${fn:toLowerCase(c.priority)}" style="font-size:0.65rem;"><c:out value="${c.priority}"/></span>
              </div>
              <div class="complaint-location"><svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17.657 16.657L13.414 20.9a2 2 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/><circle cx="12" cy="11" r="3"/></svg><c:out value="${c.createdDateStr}"/></div>
            </div>
          </a>
        </c:forEach>

      </div>

      <!-- Empty states -->
      <c:if test="${empty complaints}">
        <div class="empty-state">
          <div class="empty-icon">📋</div>
          <div class="empty-title">No complaints submitted yet.</div>
          <div class="empty-desc"><a href="${pageContext.request.contextPath}/citizen/report" class="auth-link">Report your first issue</a></div>
        </div>
      </c:if>
      <c:if test="${not empty complaints}">
        <div id="emptyState" style="display:none;" class="empty-state">
          <div class="empty-icon">📋</div>
          <div class="empty-title">No complaints match this filter</div>
        </div>
      </c:if>

    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
function filterCitizenComplaints(status, btn) {
  document.querySelectorAll('.filter-chip').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
  let shown = 0;
  document.querySelectorAll('.complaint-card').forEach(card => {
    const match = status === 'all' || card.dataset.status === status;
    card.style.display = match ? '' : 'none';
    if (match) shown++;
  });
  const empty = document.getElementById('emptyState');
  if (empty) empty.style.display = shown === 0 ? '' : 'none';
}

function searchMyComplaints(q) {
  const term = q.toLowerCase();
  document.querySelectorAll('.complaint-card').forEach(card => {
    card.style.display = card.textContent.toLowerCase().includes(term) ? '' : 'none';
  });
}

function sortMyComplaints(val) {
  var box = document.getElementById('complaintCards');
  var rank = { EMERGENCY: 0, HIGH: 1, MEDIUM: 2, LOW: 3 };
  var cards = Array.prototype.slice.call(box.querySelectorAll('.complaint-card'));
  cards.sort(function (a, b) {
    if (val === 'date_asc') return a.dataset.date - b.dataset.date;
    if (val === 'priority') return (rank[a.dataset.priority] || 9) - (rank[b.dataset.priority] || 9);
    if (val === 'status') return a.dataset.status.localeCompare(b.dataset.status);
    return b.dataset.date - a.dataset.date;
  });
  cards.forEach(function (c) { box.appendChild(c); });
}
</script>
</body>
</html>
