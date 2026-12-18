<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><c:out value="${complaint.complaintId}"/> — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.css">
</head>
<body>
<c:set var="nav" value="tasks"/><c:set var="pageTitle" value="${complaint.complaintId}"/>
<%@ include file="/WEB-INF/includes/employee-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/employee-topbar.jsp" %>
    <div class="dashboard-content">

      <c:if test="${param.success == 'started'}"><div class="alert alert-success" style="margin-bottom:16px;"><span>🔧</span><span>Work started. The citizen has been notified.</span></div></c:if>
      <c:if test="${param.success == 'resolved'}"><div class="alert alert-success" style="margin-bottom:16px;"><span>✅</span><span>Resolution submitted. The citizen and admin can now see your photo.</span></div></c:if>
      <c:if test="${param.success == 'note'}"><div class="alert alert-success" style="margin-bottom:16px;"><span>📝</span><span>Progress update added.</span></div></c:if>
      <c:if test="${param.success == 'help'}"><div class="alert alert-success" style="margin-bottom:16px;"><span>⚠️</span><span>Help request sent to the admin.</span></div></c:if>
      <c:if test="${not empty param.error}"><div class="alert alert-error" style="margin-bottom:16px;"><span>❌</span><span><c:out value="${param.error}"/></span></div></c:if>

      <div class="page-header flex justify-between items-center" style="gap:12px;flex-wrap:wrap;">
        <div>
          <div style="display:flex;align-items:center;gap:10px;margin-bottom:6px;flex-wrap:wrap;">
            <span style="font-family:var(--font-data);font-size:.8rem;font-weight:700;color:var(--civic-blue-600);">${complaint.complaintId}</span>
            <span class="badge badge-${complaint.statusClass}"><c:out value="${complaint.statusLabel}"/></span>
            <span class="priority-badge ${complaint.priorityClass}">${complaint.priority}</span>
          </div>
          <h1 class="page-title" style="font-size:1.35rem;"><c:out value="${complaint.title}"/></h1>
          <div style="font-size:.82rem;color:var(--gray-400);margin-top:4px;">📍 <c:out value="${complaint.location}"/> · <c:out value="${complaint.ward}"/></div>
        </div>
        <div style="display:flex;gap:10px;flex-wrap:wrap;">
          <button type="button" class="btn btn-primary" onclick="openGoogleNav()">🧭 Navigate</button>
          <c:if test="${complaint.status == 'ASSIGNED' || complaint.status == 'IN_PROGRESS' || complaint.status == 'ESCALATED'}">
            <button type="button" class="btn btn-amber" onclick="CivicSense.Modal.open('resolveModal')">✔ Submit Resolution</button>
          </c:if>
        </div>
      </div>

      <div class="grid" style="grid-template-columns:minmax(0,1fr) 330px;gap:24px;">
        <div style="display:flex;flex-direction:column;gap:20px;min-width:0;">
          <div class="card">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Complaint Details</h3></div>
            <div class="card-body" style="padding:20px;">
              <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:16px;">
                <div><div class="dl">Category</div><span class="cat-chip cat-${complaint.categoryClass}">${complaint.category}</span></div>
                <div><div class="dl">Assigned On</div><div class="dv">${complaint.assignedAtStr}</div></div>
                <div><div class="dl">SLA Deadline</div><div class="dv" style="color:var(--amber-600);font-weight:600;">${complaint.slaDeadlineStr}</div></div>
                <div><div class="dl">Supporters</div><div class="dv">${complaint.supportCount} citizens</div></div>
              </div>
              <div class="dl" style="margin-bottom:6px;">Description</div>
              <p style="font-size:.875rem;color:var(--gray-600);line-height:1.7;"><c:out value="${complaint.description}"/></p>
              <c:if test="${not empty complaint.adminNotes}">
                <div style="background:var(--amber-50);border:1px solid var(--amber-200);border-radius:var(--radius-md);padding:12px;margin-top:14px;">
                  <div class="dl" style="color:var(--amber-600);">Admin Notes</div>
                  <p style="font-size:.85rem;color:var(--gray-700);"><c:out value="${complaint.adminNotes}"/></p>
                </div>
              </c:if>
              <c:if test="${not empty complaint.feedback}">
                <div style="background:var(--gray-50);border:1px solid var(--gray-200);border-radius:var(--radius-md);padding:12px;margin-top:14px;">
                  <div class="dl">Citizen feedback</div>
                  <div style="font-size:.9rem;">${complaint.feedback.rating} / 5 ★ — <c:out value="${complaint.feedback.comments}"/></div>
                </div>
              </c:if>
            </div>
          </div>

          <%@ include file="/WEB-INF/includes/photos.jsp" %>

          <div class="card">
            <div class="card-header flex justify-between items-center"><h3 style="font-size:1rem;font-weight:700;">Issue Location</h3>
              <button type="button" class="btn btn-primary btn-sm" onclick="openGoogleNav()">🗺 Open in Maps</button></div>
            <div class="card-body" style="padding:0;"><div id="taskMap" style="height:240px;"></div></div>
          </div>

          <%@ include file="/WEB-INF/includes/progress.jsp" %>
        </div>

        <div style="display:flex;flex-direction:column;gap:20px;min-width:0;">
          <div class="card">
            <div class="card-header"><h4 style="font-size:.875rem;font-weight:700;">Quick Actions</h4></div>
            <div class="card-body" style="padding:14px;display:flex;flex-direction:column;gap:10px;">
              <c:if test="${complaint.status == 'ASSIGNED' || complaint.status == 'ESCALATED'}">
                <form action="${pageContext.request.contextPath}/employee/submit-resolution" method="POST" style="display:contents;">
                  <input type="hidden" name="complaintId" value="${complaint.complaintId}"><input type="hidden" name="action" value="start">
                  <button type="submit" class="btn btn-primary w-full" style="justify-content:center;">▶ Mark as Started</button>
                </form>
              </c:if>
              <c:if test="${complaint.status == 'ASSIGNED' || complaint.status == 'IN_PROGRESS' || complaint.status == 'ESCALATED'}">
                <button type="button" class="btn btn-success w-full" style="justify-content:center;" onclick="CivicSense.Modal.open('resolveModal')">✔ Submit Resolution</button>
                <button type="button" class="btn btn-ghost w-full" style="justify-content:center;" onclick="CivicSense.Modal.open('updateModal')">📝 Add Progress Note</button>
                <button type="button" class="btn btn-ghost w-full" style="justify-content:center;color:var(--danger-500);" onclick="CivicSense.Modal.open('helpModal')">⚠️ Request Help</button>
              </c:if>
              <button type="button" class="btn btn-ghost w-full" style="justify-content:center;" onclick="openGoogleNav()">🗺 Google Maps Navigation</button>
              <c:if test="${complaint.status == 'RESOLVED'}"><div class="photo-empty">Waiting for the citizen to confirm or rate the work.</div></c:if>
              <c:if test="${complaint.status == 'CLOSED'}"><div class="photo-empty">✅ Closed — citizen confirmed the work.</div></c:if>
            </div>
          </div>
          <div class="card">
            <div class="card-header"><h4 style="font-size:.875rem;font-weight:700;">Reported By</h4></div>
            <div class="card-body" style="padding:16px;">
              <div style="display:flex;align-items:center;gap:10px;">
                <div class="sidebar-avatar" style="width:36px;height:36px;font-size:.85rem;background:var(--civic-blue-200);color:var(--civic-blue-800);"><c:out value="${complaint.citizen.initials}"/></div>
                <div><div style="font-size:.875rem;font-weight:600;"><c:out value="${complaint.citizen.name}"/></div><div style="font-size:.72rem;color:var(--gray-400);"><c:out value="${complaint.citizen.ward}"/></div></div>
              </div>
              <c:if test="${not empty complaint.citizen.mobile}">
                <div style="margin-top:10px;font-size:.82rem;">📞 <a href="tel:<c:out value='${complaint.citizen.mobile}'/>" class="auth-link"><c:out value="${complaint.citizen.mobile}"/></a>
                  <div style="font-size:.7rem;color:var(--gray-400);">Use only to coordinate this complaint.</div></div>
              </c:if>
            </div>
          </div>
        </div>
      </div>
    </div>
  </main>
</div>

<!-- Resolution Modal -->
<div class="modal-overlay" id="resolveModal" data-modal>
  <div class="modal" style="max-width:500px;">
    <div class="modal-header"><h4 class="modal-title">✅ Submit Resolution</h4><button type="button" class="modal-close" onclick="CivicSense.Modal.close('resolveModal')">✕</button></div>
    <form action="${pageContext.request.contextPath}/employee/submit-resolution" method="POST" enctype="multipart/form-data">
      <input type="hidden" name="action" value="resolve"><input type="hidden" name="complaintId" value="${complaint.complaintId}">
      <div class="modal-body">
        <div class="alert alert-warning" style="margin-bottom:16px;"><span>📋</span><span>Submit only when the issue is fully fixed. The citizen will see your photo and can rate the work.</span></div>
        <div class="form-group" style="margin-bottom:16px;">
          <label class="form-label">Resolution Notes *</label>
          <textarea name="resolutionNotes" class="form-control" rows="4" required placeholder="What was done, materials used, team size..."></textarea>
        </div>
        <div class="form-group">
          <label class="form-label">After Photo — Proof of Resolution *</label>
          <div class="upload-zone" onclick="document.getElementById('afterImg').click()">
            <input type="file" id="afterImg" name="afterImage" accept="image/*" style="display:none;" onchange="previewAfter(this)" required>
            <img id="afterPreview" alt="" style="display:none;max-height:150px;border-radius:8px;width:100%;object-fit:cover;">
            <div id="afterPlaceholder"><div class="upload-icon">📷</div><div class="upload-text"><strong>Click to upload</strong><br>Photo of the fixed issue (max 5 MB)</div></div>
          </div>
        </div>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="CivicSense.Modal.close('resolveModal')">Cancel</button><button type="submit" class="btn btn-success">Submit Resolution</button></div>
    </form>
  </div>
</div>

<!-- Progress note Modal -->
<div class="modal-overlay" id="updateModal">
  <div class="modal" style="max-width:420px;">
    <div class="modal-header"><h4 class="modal-title">📝 Add Progress Update</h4><button type="button" class="modal-close" onclick="CivicSense.Modal.close('updateModal')">✕</button></div>
    <form action="${pageContext.request.contextPath}/employee/submit-resolution" method="POST">
      <input type="hidden" name="action" value="note"><input type="hidden" name="complaintId" value="${complaint.complaintId}">
      <div class="modal-body"><div class="form-group"><label class="form-label">Update Note</label>
        <textarea name="note" class="form-control" rows="4" required placeholder="e.g. Materials procured. Work starts tomorrow morning."></textarea></div></div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="CivicSense.Modal.close('updateModal')">Cancel</button><button type="submit" class="btn btn-primary">Add Update</button></div>
    </form>
  </div>
</div>

<!-- Help Modal -->
<div class="modal-overlay" id="helpModal">
  <div class="modal" style="max-width:420px;">
    <div class="modal-header"><h4 class="modal-title">⚠️ Request Help</h4><button type="button" class="modal-close" onclick="CivicSense.Modal.close('helpModal')">✕</button></div>
    <form action="${pageContext.request.contextPath}/employee/submit-resolution" method="POST">
      <input type="hidden" name="action" value="help"><input type="hidden" name="complaintId" value="${complaint.complaintId}">
      <div class="modal-body"><div class="form-group"><label class="form-label">What do you need?</label>
        <textarea name="note" class="form-control" rows="3" required placeholder="Extra staff, permission, material..."></textarea></div></div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="CivicSense.Modal.close('helpModal')">Cancel</button><button type="submit" class="btn btn-danger">Send to Admin</button></div>
    </form>
  </div>
</div>

<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script src="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.js"></script>
<script>
var LAT = ${not empty complaint.latitude ? complaint.latitude : 15.41};
var LNG = ${not empty complaint.longitude ? complaint.longitude : 75.07};
window.addEventListener('load', function () {
  var map = L.map('taskMap').setView([LAT, LNG], 15);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { attribution: '© OpenStreetMap' }).addTo(map);
  L.marker([LAT, LNG]).addTo(map).bindPopup('<b>${complaint.complaintId}</b>').openPopup();
  if (location.hash === '#resolve') CivicSense.Modal.open('resolveModal');
});
function openGoogleNav() {
  window.open('https://www.google.com/maps/dir/?api=1&destination=' + LAT + ',' + LNG + '&travelmode=driving', '_blank');
}
function previewAfter(input) {
  var f = input.files[0]; if (!f) return;
  var r = new FileReader();
  r.onload = function (e) {
    var img = document.getElementById('afterPreview'); img.src = e.target.result; img.style.display = 'block';
    document.getElementById('afterPlaceholder').style.display = 'none';
  };
  r.readAsDataURL(f);
}
</script>
<style>.dl{font-size:.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;}.dv{font-size:.875rem;}
@media(max-width:900px){.dashboard-content .grid{grid-template-columns:1fr !important;}}</style>
</body>
</html>
