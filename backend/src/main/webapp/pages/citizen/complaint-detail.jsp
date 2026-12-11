<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><c:out value="${complaint.complaintId}"/> — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/topbar.jsp" %>
    <div class="dashboard-content">

      <c:if test="${param.success == 'submitted'}"><div class="alert alert-success" style="margin-bottom:20px;"><span>🎉</span><div><strong>Complaint submitted!</strong> Your complaint ID is <strong><c:out value="${complaint.complaintId}"/></strong>. The admin will review it and assign an officer. A confirmation e-mail is on its way.</div></div></c:if>
      <c:if test="${param.success == 'feedback'}"><div class="alert alert-success" style="margin-bottom:20px;"><span>✅</span><span>Thank you for your feedback! +5 civic points added.</span></div></c:if>
      <c:if test="${param.success == 'reopened'}"><div class="alert alert-warning" style="margin-bottom:20px;"><span>🔁</span><span>Your complaint has been raised again. The admin will assign it to an officer.</span></div></c:if>
      <c:if test="${param.success == 'supported'}"><div class="alert alert-success" style="margin-bottom:20px;"><span>👍</span><span>You've supported this complaint.</span></div></c:if>
      <c:if test="${not empty param.error}"><div class="alert alert-error" style="margin-bottom:20px;"><span>❌</span><span><c:out value="${param.error}"/></span></div></c:if>

      <c:if test="${complaint.rejected}">
        <div class="alert alert-error" style="margin-bottom:20px;display:block;">
          <strong>❌ This complaint was rejected</strong><c:if test="${not empty complaint.rejectedAtStr}"> on <c:out value="${complaint.rejectedAtStr}"/></c:if>.<br>
          <strong>Reason from the admin:</strong> <c:out value="${complaint.rejectionReason}"/><br>
          <span style="font-size:.82rem;">It stays in your history. If the issue still exists, you can <a href="${pageContext.request.contextPath}/citizen/report" class="auth-link">submit a new complaint</a> with more details.</span>
        </div>
      </c:if>

      <div class="page-header flex justify-between items-center" style="gap:12px;flex-wrap:wrap;">
        <div>
          <div style="display:flex;align-items:center;gap:10px;margin-bottom:4px;">
            <a href="${pageContext.request.contextPath}/citizen/complaints" style="color:var(--gray-400);font-size:.8rem;">← My Complaints</a>
            <span style="color:var(--gray-300);">›</span>
            <span style="font-family:var(--font-data);font-size:.8rem;font-weight:700;color:var(--civic-blue-600);"><c:out value="${complaint.complaintId}"/></span>
          </div>
          <h1 class="page-title" style="font-size:1.4rem;"><c:out value="${complaint.title}"/></h1>
          <div style="display:flex;align-items:center;gap:10px;margin-top:6px;flex-wrap:wrap;">
            <span class="badge badge-${complaint.statusClass}"><c:out value="${complaint.statusLabel}"/></span>
            <span class="cat-chip cat-${complaint.categoryClass}"><c:out value="${complaint.category}"/></span>
            <span class="priority-badge ${complaint.priorityClass}">${complaint.priority}</span>
            
          </div>
        </div>
        <div style="display:flex;gap:10px;">
          <button type="button" class="btn btn-ghost btn-sm" onclick="shareComplaint()">🔗 Share</button>
          <button type="button" class="btn btn-ghost btn-sm" onclick="window.print()">🖨️ Print</button>
        </div>
      </div>

      <div class="grid" id="detailGrid" style="grid-template-columns:minmax(0,1.5fr) minmax(0,1fr);gap:24px;">
        <div style="display:flex;flex-direction:column;gap:20px;min-width:0;">

          <div class="card">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Complaint Details</h3></div>
            <div class="card-body">
              <div class="detail-grid">
                <div><div class="detail-label">Department</div><div class="detail-value"><c:choose><c:when test="${not empty complaint.department}"><c:out value="${complaint.department.name}"/></c:when><c:otherwise>Awaiting admin review</c:otherwise></c:choose></div></div>
                <div><div class="detail-label">Assigned Officer</div><div class="detail-value"><c:choose><c:when test="${not empty complaint.assignedEmployee}"><c:out value="${complaint.assignedEmployee.name}"/></c:when><c:otherwise>Not assigned yet</c:otherwise></c:choose></div></div>
                <div><div class="detail-label">Ward</div><div class="detail-value"><c:out value="${complaint.ward}"/></div></div>
                <div><div class="detail-label">Zone</div><div class="detail-value"><c:out value="${complaint.zone}"/></div></div>
                <div><div class="detail-label">Location</div><div class="detail-value"><c:out value="${complaint.location}"/></div></div>
                <div><div class="detail-label">SLA Deadline</div><div class="detail-value">${complaint.slaDeadlineStr}</div></div>
              </div>
              <div style="margin-top:16px;padding-top:16px;border-top:1px solid var(--gray-100);">
                <div class="detail-label" style="margin-bottom:8px;">Description</div>
                <p style="font-size:.875rem;color:var(--gray-600);line-height:1.7;white-space:pre-wrap;"><c:out value="${complaint.description}"/></p>
              </div>
              <c:if test="${not empty complaint.resolutionNotes && complaint.resolvedOrClosed}">
                <div style="margin-top:16px;padding:12px;background:var(--success-50,#ECFDF5);border:1px solid #A7F3D0;border-radius:10px;">
                  <div class="detail-label">Officer's resolution note</div>
                  <p style="font-size:.85rem;"><c:out value="${complaint.resolutionNotes}"/></p>
                </div>
              </c:if>
            </div>
          </div>

          <%@ include file="/WEB-INF/includes/photos.jsp" %>

          <!-- Feedback / rating -->
          <c:if test="${complaint.status == 'RESOLVED'}">
            <div class="card" style="border:2px solid var(--success-500,#10B981);">
              <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">✅ Marked as resolved — are you satisfied?</h3></div>
              <div class="card-body">
                <p style="font-size:.85rem;color:var(--gray-500);margin-bottom:12px;">Check the officer's photo above, then rate the work. If the problem is still there, tell us and we will raise the same complaint again.</p>
                <form action="${pageContext.request.contextPath}/citizen/feedback" method="POST" id="fbForm">
                  <input type="hidden" name="complaintId" value="${complaint.complaintId}">
                  <input type="hidden" name="rating" id="ratingValue" value="0">
                  <div class="rating" id="ratingStars" style="margin-bottom:12px;">
                    <span class="star" data-v="1">★</span><span class="star" data-v="2">★</span><span class="star" data-v="3">★</span><span class="star" data-v="4">★</span><span class="star" data-v="5">★</span>
                  </div>
                  <textarea name="comment" id="fbComment" class="form-control" rows="3" placeholder="Your feedback (required if you are not satisfied)"></textarea>
                  <div style="display:flex;gap:10px;margin-top:14px;flex-wrap:wrap;">
                    <button type="submit" name="satisfied" value="true" class="btn btn-success" style="flex:1;justify-content:center;" onclick="return checkFb(true)">👍 Satisfied — close complaint</button>
                    <button type="submit" name="satisfied" value="false" class="btn btn-danger" style="flex:1;justify-content:center;" onclick="return checkFb(false)">🔁 Not satisfied — raise again</button>
                  </div>
                </form>
              </div>
            </div>
          </c:if>

          <c:if test="${not empty complaint.feedback}">
            <div class="card">
              <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Your feedback</h3></div>
              <div class="card-body">
                <div style="color:#F59E0B;font-size:1.2rem;">
                  <c:forEach begin="1" end="${complaint.feedback.rating}">★</c:forEach><span style="color:var(--gray-300);"><c:forEach begin="${complaint.feedback.rating + 1}" end="5">★</c:forEach></span>
                </div>
                <p style="font-size:.85rem;margin-top:6px;"><c:out value="${complaint.feedback.comments}"/></p>
                <c:if test="${complaint.status == 'REOPENED'}"><span class="badge badge-pending">Raised again — waiting for the admin to assign an officer</span></c:if>
              </div>
            </div>
          </c:if>

          <div class="card">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Location</h3></div>
            <div class="card-body" style="padding:0;"><div id="detailMap" style="height:240px;border-radius:0 0 12px 12px;"></div></div>
          </div>
        </div>

        <div style="display:flex;flex-direction:column;gap:20px;min-width:0;">
          <div class="card">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Track status</h3></div>
            <div class="card-body" style="padding:16px;">
              <c:set var="step" value="${complaint.trackerStep}"/>
              <c:choose>
                <c:when test="${step < 0}">
                  <div style="font-size:.85rem;color:#B91C1C;">Rejected &mdash; see the reason above.</div>
                </c:when>
                <c:otherwise>
                  <div class="timeline" style="padding-left:20px;">
                    <div class="timeline-item completed"><div class="timeline-dot">✓</div><div class="timeline-content"><div class="timeline-title">Submitted</div><div class="timeline-time"><c:out value="${complaint.createdAtStr}"/></div></div></div>
                    <div class="timeline-item ${step >= 2 ? 'completed' : (step == 1 ? 'active' : '')}"><div class="timeline-dot">${step >= 2 ? '✓' : (step == 1 ? '●' : '')}</div><div class="timeline-content"><div class="timeline-title">Reviewed by admin</div></div></div>
                    <div class="timeline-item ${step >= 3 ? 'completed' : (step == 2 ? 'active' : '')}"><div class="timeline-dot">${step >= 3 ? '✓' : (step == 2 ? '●' : '')}</div><div class="timeline-content"><div class="timeline-title">Assigned to officer</div><c:if test="${not empty complaint.assignedAtStr}"><div class="timeline-time"><c:out value="${complaint.assignedAtStr}"/></div></c:if></div></div>
                    <div class="timeline-item ${step >= 4 ? 'completed' : (step == 3 ? 'active' : '')}"><div class="timeline-dot">${step >= 4 ? '✓' : (step == 3 ? '●' : '')}</div><div class="timeline-content"><div class="timeline-title">Work in progress</div></div></div>
                    <div class="timeline-item ${step >= 4 ? 'completed' : ''}"><div class="timeline-dot">${step >= 4 ? '✓' : ''}</div><div class="timeline-content"><div class="timeline-title">Resolved</div><c:if test="${not empty complaint.resolvedAtStr}"><div class="timeline-time"><c:out value="${complaint.resolvedAtStr}"/></div></c:if></div></div>
                  </div>
                </c:otherwise>
              </c:choose>
            </div>
          </div>
          <%@ include file="/WEB-INF/includes/progress.jsp" %>
        </div>
      </div>
    </div>
  </main>
</div>

<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script src="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.js"></script>
<script>
window.addEventListener('load', function () {
  var lat = ${not empty complaint.latitude ? complaint.latitude : 15.41};
  var lng = ${not empty complaint.longitude ? complaint.longitude : 75.07};
  var map = L.map('detailMap').setView([lat, lng], 15);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { attribution: '© OpenStreetMap' }).addTo(map);
  L.marker([lat, lng]).addTo(map).bindPopup('${complaint.complaintId}').openPopup();
});

var starBox = document.getElementById('ratingStars');
if (starBox) starBox.addEventListener('click', function (e) {
  var s = e.target.closest('.star'); if (!s) return;
  var v = parseInt(s.dataset.v, 10);
  document.getElementById('ratingValue').value = v;
  starBox.querySelectorAll('.star').forEach(function (x, i) { x.classList.toggle('active', i < v); });
});
function checkFb(satisfied) {
  if (document.getElementById('ratingValue').value === '0') { CivicSense.Toast.error('Rating needed', 'Please tap the stars to rate the work.'); return false; }
  if (!satisfied && !document.getElementById('fbComment').value.trim()) { CivicSense.Toast.error('Tell us what is wrong', 'Please describe what is still not fixed.'); return false; }
  return true;
}
function shareComplaint() {
  navigator.clipboard.writeText(window.location.href).then(function () { CivicSense.Toast.success('Link copied', 'Complaint link copied to clipboard.'); });
}
</script>
<style>
.detail-grid { display:grid;grid-template-columns:1fr 1fr;gap:14px; }
.detail-label { font-size:.72rem;font-weight:700;text-transform:uppercase;letter-spacing:.06em;color:var(--gray-400);margin-bottom:3px; }
.detail-value { font-size:.875rem;font-weight:500;word-break:break-word; }
.rating .star { font-size:1.8rem;cursor:pointer;color:var(--gray-300); } .rating .star.active { color:#F59E0B; }
@media(max-width:900px){ #detailGrid{grid-template-columns:1fr !important;} .detail-grid{grid-template-columns:1fr;} }
</style>
</body>
</html>
