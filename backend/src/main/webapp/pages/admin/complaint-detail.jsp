<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html><html lang="en" data-theme="light">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Complaint Detail — CivicSense Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head><body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout"><main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content" style="padding:24px;">

<c:choose>
<c:when test="${empty complaint}">
  <div class="card" style="padding:32px;text-align:center;">
    <h3>Complaint not found</h3>
    <a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-primary" style="margin-top:12px;">&larr; Back to Complaints</a>
  </div>
</c:when>
<c:otherwise>

<div class="page-header" style="display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:16px;">
  <div>
    <h1 class="page-title"><c:out value="${complaint.complaintId}"/> &middot; <c:out value="${complaint.title}"/> <span class="badge badge-${complaint.statusClass}" style="font-size:.7rem;vertical-align:middle;"><c:out value="${complaint.statusLabel}"/></span></h1>
    <p class="page-subtitle">Filed by <c:out value="${complaint.citizen.name}"/> &middot; <c:out value="${complaint.location}"/></p>
  </div>
  <a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-ghost">&larr; Back</a>
</div>

<c:if test="${param.error != null}"><div class="alert alert-error" style="margin-bottom:16px;"><c:out value="${param.error}"/></div></c:if>
<c:if test="${param.success != null}"><div class="alert alert-success" style="margin-bottom:16px;">
  <c:choose>
    <c:when test="${param.success == 'approved'}">Complaint approved. You can now assign it to an employee.</c:when>
    <c:when test="${param.success == 'rejected'}">Complaint rejected. The citizen was notified with your reason.</c:when>
    <c:when test="${param.success == 'assigned'}">Complaint assigned. The employee and the citizen were notified.</c:when>
    <c:otherwise>Status updated. The citizen was notified.</c:otherwise>
  </c:choose></div></c:if>
<c:if test="${complaint.rejected}">
  <div class="alert alert-error" style="margin-bottom:16px;display:block;">
    <strong>Rejected</strong> <c:if test="${not empty complaint.rejectedAtStr}">on <c:out value="${complaint.rejectedAtStr}"/></c:if><br>
    Reason: <c:out value="${complaint.rejectionReason}"/><br>
    <span style="font-size:.8rem;">The complaint is kept in the citizen's history and cannot be changed.</span>
  </div>
</c:if>

<div class="grid" id="detailGrid" style="grid-template-columns:minmax(0,1.4fr) minmax(0,1fr);gap:20px;">
<div style="display:flex;flex-direction:column;gap:20px;">

  <!-- Details -->
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Issue Details</h3></div>
    <div class="card-body">
      <p style="font-size:0.9rem;color:var(--gray-600);line-height:1.6;white-space:pre-wrap;"><c:out value="${complaint.description}"/></p>
      <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:14px;margin-top:16px;font-size:0.8rem;">
        <div><div style="color:var(--gray-400);">Category</div><strong><c:out value="${complaint.category}"/></strong></div>
        <div><div style="color:var(--gray-400);">Priority</div><strong><c:out value="${complaint.priority}"/></strong></div>
        <div><div style="color:var(--gray-400);">Severity</div><strong><c:out value="${complaint.severity}"/></strong></div>
        <div><div style="color:var(--gray-400);">Status</div><strong><c:out value="${complaint.statusLabel}"/></strong></div>
        <div><div style="color:var(--gray-400);">Ward</div><strong><c:out value="${complaint.ward}"/></strong></div>
        <div><div style="color:var(--gray-400);">Zone</div><strong><c:out value="${complaint.zone}"/></strong></div>
      </div>
    </div>
  </div>

  <%@ include file="/WEB-INF/includes/photos.jsp" %>

  <c:if test="${complaint.status == 'SUBMITTED' or complaint.status == 'PENDING' or complaint.status == 'REOPENED'}">
  <div class="card" style="border:2px solid #F59E0B;">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Review this complaint</h3></div>
    <div class="card-body">
      <p style="font-size:.85rem;color:var(--gray-500);margin-bottom:12px;">Approve it so it can be assigned, or reject it with a reason the citizen will see by e-mail.</p>
      <form method="POST" action="${pageContext.request.contextPath}/admin/approve" style="display:inline-block;margin-right:8px;">
        <input type="hidden" name="complaintId" value="${complaint.complaintId}">
        <input type="hidden" name="returnTo" value="/admin/complaint/${complaint.complaintId}">
        <button type="submit" class="btn btn-success">&#10003; Approve</button>
      </form>
    </div>
  </div>
  </c:if>

  <c:if test="${complaint.open}">
  <!-- Assign -->
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Assign to employee</h3></div>
    <div class="card-body">
      <form method="POST" action="${pageContext.request.contextPath}/admin/assign">
        <input type="hidden" name="complaintId" value="${complaint.complaintId}">
        <input type="hidden" name="returnTo" value="/admin/complaint/${complaint.complaintId}">
        <div class="form-row" style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
          <div class="form-group">
            <label class="form-label">Department</label>
            <select name="deptId" id="deptSel" class="form-control" onchange="filterEmps()">
              <option value="">— Select Department —</option>
              <c:forEach var="d" items="${departments}">
                <option value="${d.id}" ${complaint.department != null && complaint.department.id == d.id ? 'selected' : ''}><c:out value="${d.name}"/></option>
              </c:forEach>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label">Employee</label>
            <select name="employeeId" id="empSel" class="form-control" required>
              <option value="">— Choose employee (required) —</option>
              <c:forEach var="e" items="${employees}">
                <option value="${e.id}" data-dept="${e.department.id}" ${complaint.assignedEmployee != null && complaint.assignedEmployee.id == e.id ? 'selected' : ''}><c:out value="${e.name}"/> (<c:out value="${e.department.name}"/>) - ${e.activeTaskCount} active</option>
              </c:forEach>
            </select>
          </div>
        </div>
        <div class="form-group">
          <label class="form-label">Priority Override</label>
          <select name="priority" class="form-control">
            <option value="">Keep current (${complaint.priority})</option>
            <option value="LOW">Low</option><option value="MEDIUM">Medium</option>
            <option value="HIGH">High</option><option value="EMERGENCY">Emergency</option>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Notes</label>
          <textarea name="notes" class="form-control" rows="2" placeholder="Assignment notes (optional)"></textarea>
        </div>
        <button type="submit" class="btn btn-primary">Assign Complaint</button>
        <p style="font-size:.75rem;color:var(--gray-400);margin-top:8px;">Complaints are never auto-assigned. Pick the employee who should do this work.</p>
      </form>
    </div>
  </div>

  <!-- Update Status -->
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Update Status</h3></div>
    <div class="card-body">
      <form method="POST" action="${pageContext.request.contextPath}/admin/update-status">
        <input type="hidden" name="complaintId" value="${complaint.complaintId}">
        <input type="hidden" name="returnTo" value="/admin/complaint/${complaint.complaintId}">
        <div class="form-row" style="display:flex;gap:12px;align-items:flex-end;">
          <div class="form-group" style="flex:1;">
            <label class="form-label">New Status</label>
            <select name="status" class="form-control" required>
                            <option value="PENDING" ${complaint.status == 'PENDING' ? 'selected' : ''}>Pending</option>
              <option value="VERIFIED" ${complaint.status == 'VERIFIED' ? 'selected' : ''}>Approved</option>
              <option value="ASSIGNED" ${complaint.status == 'ASSIGNED' ? 'selected' : ''}>Assigned</option>
              <option value="IN_PROGRESS" ${complaint.status == 'IN_PROGRESS' ? 'selected' : ''}>In Progress</option>
              <option value="RESOLVED" ${complaint.status == 'RESOLVED' ? 'selected' : ''}>Resolved</option>
              <option value="ESCALATED" ${complaint.status == 'ESCALATED' ? 'selected' : ''}>Escalated</option>
              <option value="CLOSED" ${complaint.status == 'CLOSED' ? 'selected' : ''}>Closed</option>
              <option value="REOPENED" ${complaint.status == 'REOPENED' ? 'selected' : ''}>Reopened</option>
            </select>
          </div>
          <button type="submit" class="btn btn-primary">Update</button>
        </div>
        <div class="form-group">
          <label class="form-label">Notes</label>
          <textarea name="notes" class="form-control" rows="2" placeholder="Reason / update notes"></textarea>
        </div>
      </form>

      <hr style="margin:16px 0;border-color:var(--border);">

      <form method="POST" action="${pageContext.request.contextPath}/admin/reject" onsubmit="return confirm('Reject this complaint?');">
        <input type="hidden" name="complaintId" value="${complaint.complaintId}">
        <input type="hidden" name="returnTo" value="/admin/complaint/${complaint.complaintId}">
        <div class="form-group">
          <label class="form-label">Rejection reason (required, shown to the citizen)</label>
          <input type="text" name="reason" class="form-control" required minlength="5" maxlength="1000" placeholder="e.g. duplicate of CS-2026-00012, not a civic issue, insufficient information">
        </div>
        <button type="submit" class="btn btn-danger">Reject Complaint</button>
      </form>
    </div>
  </div>

  </c:if>
</div>

<!-- Sidebar -->
<div style="display:flex;flex-direction:column;gap:20px;">
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Citizen</h3></div>
    <div class="card-body" style="font-size:0.85rem;">
      <div><strong><c:out value="${complaint.citizen.name}"/></strong></div>
      <div style="color:var(--gray-400);"><c:out value="${complaint.citizen.email}"/></div>
      <div style="color:var(--gray-400);"><c:out value="${complaint.citizen.mobile}"/></div>
      <div style="color:var(--gray-400);"><c:out value="${complaint.citizen.ward}"/></div>
    </div>
  </div>
  <c:if test="${not empty complaint.feedback}">
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Citizen Feedback</h3></div>
    <div class="card-body" style="font-size:.85rem;">
      <div style="font-size:1.1rem;color:#F59E0B;">${complaint.feedback.rating} / 5 ★</div>
      <div><c:out value="${complaint.feedback.comments}"/></div>
      <div style="margin-top:6px;color:var(--gray-400);">${complaint.feedback.isResolvedSatisfactorily ? 'Satisfied' : 'Not satisfied — complaint raised again'}</div>
    </div>
  </div>
  </c:if>
  <%@ include file="/WEB-INF/includes/progress.jsp" %>
  <c:if test="${complaint.department != null}">
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Current Assignment</h3></div>
    <div class="card-body" style="font-size:0.85rem;">
      <div><strong>Department:</strong> <c:out value="${complaint.department.name}"/></div>
      <div><strong>Officer:</strong> <c:choose><c:when test="${complaint.assignedEmployee != null}"><c:out value="${complaint.assignedEmployee.name}"/></c:when><c:otherwise>Not assigned</c:otherwise></c:choose></div>
    </div>
  </div>
  </c:if>
  <c:if test="${not empty complaint.adminNotes}">
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Admin Notes</h3></div>
    <div class="card-body" style="font-size:0.85rem;color:var(--gray-600);"><c:out value="${complaint.adminNotes}"/></div>
  </div>
  </c:if>
</div>

</div>
</c:otherwise>
</c:choose>

</div>
</main></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
function filterEmps(){
  var d = document.getElementById('deptSel').value, sel = document.getElementById('empSel');
  Array.prototype.forEach.call(sel.options, function(o){ if (!o.value) return; var ok = !d || o.dataset.dept === d; o.hidden = !ok; o.disabled = !ok; });
  if (sel.selectedOptions[0] && sel.selectedOptions[0].disabled) sel.value = '';
}
filterEmps();
</script>
<style>@media(max-width:900px){#detailGrid{grid-template-columns:1fr !important;}}</style>
</body></html>
