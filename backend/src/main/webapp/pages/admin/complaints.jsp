<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="en" data-theme="light">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Complaints — CivicSense Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head><body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout"><main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content">

<c:if test="${not empty param.success}"><div class="alert alert-success" style="margin-bottom:16px;"><span>&#9989;</span><span>
  <c:choose>
    <c:when test="${param.success == 'approved'}">Complaint approved. You can now assign it to an employee.</c:when>
    <c:when test="${param.success == 'rejected'}">Complaint rejected. The citizen was notified with your reason.</c:when>
    <c:when test="${param.success == 'assigned'}">Complaint assigned. The employee and the citizen were notified.</c:when>
    <c:when test="${param.success == 'status_updated'}">Status updated. The citizen was notified.</c:when>
    <c:otherwise>Action completed successfully.</c:otherwise>
  </c:choose></span></div></c:if>
<c:if test="${not empty param.error}"><div class="alert alert-error" style="margin-bottom:16px;"><span>&#10060;</span><span><c:out value="${param.error}"/></span></div></c:if>

<div class="page-header flex justify-between items-center">
  <div><h1 class="page-title">Complaints Management</h1><p class="page-subtitle">Review, assign and track all civic complaints</p></div>
  <div style="display:flex;gap:8px;">
    <button class="btn btn-ghost btn-sm" onclick="exportCsv()">&#128202; CSV</button>
    <button class="btn btn-primary btn-sm" onclick="bulkAssign()">&#128296; Assign Selected</button>
  </div>
</div>

<!-- Filters -->
<div class="card" style="padding:14px 16px;margin-bottom:16px;">
  <form method="get" action="${pageContext.request.contextPath}/admin/complaints" style="display:flex;gap:10px;flex-wrap:wrap;align-items:flex-end;">
    <div class="search-wrap" style="flex:1;"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
      <input type="text" name="q" placeholder="Search ID, title, citizen..." value="<c:out value='${param.q}'/>" style="width:100%;"></div>
    <select name="status" class="form-control" style="width:auto;">
      <option value="">All Status</option>
      <option value="SUBMITTED" <c:if test="${param.status=='SUBMITTED'}">selected</c:if>>Submitted (awaiting review)</option>
      <option value="PENDING" <c:if test="${param.status=='PENDING'}">selected</c:if>>Pending</option>
      <option value="VERIFIED" <c:if test="${param.status=='VERIFIED'}">selected</c:if>>Approved</option>
      <option value="ASSIGNED" <c:if test="${param.status=='ASSIGNED'}">selected</c:if>>Assigned</option>
      <option value="IN_PROGRESS" <c:if test="${param.status=='IN_PROGRESS'}">selected</c:if>>In Progress</option>
      <option value="RESOLVED" <c:if test="${param.status=='RESOLVED'}">selected</c:if>>Resolved</option>
      <option value="REJECTED" <c:if test="${param.status=='REJECTED'}">selected</c:if>>Rejected</option>
      <option value="ESCALATED" <c:if test="${param.status=='ESCALATED'}">selected</c:if>>Escalated</option>
    </select>
    <select name="category" class="form-control" style="width:auto;">
      <option value="">All Categories</option>
      <option value="ROAD_DAMAGE" <c:if test="${param.category=='ROAD_DAMAGE'}">selected</c:if>>Road Damage</option>
      <option value="GARBAGE" <c:if test="${param.category=='GARBAGE'}">selected</c:if>>Garbage</option>
      <option value="STREET_LIGHT" <c:if test="${param.category=='STREET_LIGHT'}">selected</c:if>>Street Light</option>
      <option value="WATER_LEAKAGE" <c:if test="${param.category=='WATER_LEAKAGE'}">selected</c:if>>Water Leakage</option>
      <option value="DRAINAGE" <c:if test="${param.category=='DRAINAGE'}">selected</c:if>>Drainage</option>
      <option value="SANITATION" <c:if test="${param.category=='SANITATION'}">selected</c:if>>Sanitation</option>
      <option value="PUBLIC_PROPERTY" <c:if test="${param.category=='PUBLIC_PROPERTY'}">selected</c:if>>Public Property</option>
      <option value="OTHERS" <c:if test="${param.category=='OTHERS'}">selected</c:if>>Others</option>
    </select>
    <button type="submit" class="btn btn-primary btn-sm">Filter</button>
    <a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-ghost btn-sm">Reset</a>
  </form>
</div>

<div class="table-wrap">
<table class="table" id="cTable">
<thead><tr>
  <th><input type="checkbox" id="checkAll" onchange="document.querySelectorAll('.row-check').forEach(function(c){c.checked=this.checked;}.bind(this))"></th>
  <th>ID</th><th>Title</th><th>Category</th><th>Priority</th><th>Status</th><th>Ward</th><th>Filed</th><th>Actions</th>
</tr></thead>
<tbody>
<c:choose>
  <c:when test="${not empty complaints}">
    <c:forEach var="c" items="${complaints}">
    <tr>
      <td><input type="checkbox" class="row-check" value="${c.complaintId}"></td>
      <td><a href="${pageContext.request.contextPath}/admin/complaint/${c.complaintId}" style="font-family:'Manrope',sans-serif;font-size:0.72rem;font-weight:700;color:#1E4D7B;text-decoration:none;">${c.complaintId}</a></td>
      <td style="max-width:200px;"><a href="${pageContext.request.contextPath}/admin/complaint/${c.complaintId}" style="display:block;font-size:0.82rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;color:inherit;text-decoration:none;" title="<c:out value='${c.title}'/>"><c:out value="${c.title}"/></a>
        <div style="font-size:0.7rem;color:var(--gray-400);">by <c:out value="${c.citizen.name}"/></div></td>
      <td><span class="cat-chip cat-${c.categoryClass}">${c.category}</span></td>
      <td><span class="priority-badge ${c.priority}" style="font-size:0.65rem;">${c.priority}</span></td>
      <td><span class="badge badge-${c.statusClass}" style="font-size:0.65rem;"><c:out value="${c.statusLabel}"/></span></td>
      <td style="font-size:0.78rem;">&#128205; <c:out value="${c.ward}"/><div style="font-size:.68rem;color:var(--gray-400);"><c:choose><c:when test="${not empty c.assignedEmployee}"><c:out value="${c.assignedEmployee.name}"/></c:when><c:otherwise>Unassigned</c:otherwise></c:choose></div></td>
      <td style="font-size:0.72rem;color:var(--gray-400);">${c.createdAtStr}</td>
      <td>
        <div style="display:flex;gap:4px;flex-wrap:wrap;">
          <a class="btn btn-ghost btn-xs" href="${pageContext.request.contextPath}/admin/complaint/${c.complaintId}">&#128065; View</a>
          <c:if test="${c.status == 'SUBMITTED' or c.status == 'PENDING' or c.status == 'REOPENED'}">
            <form method="post" action="${pageContext.request.contextPath}/admin/approve" style="display:inline;">
              <input type="hidden" name="complaintId" value="${c.complaintId}"><input type="hidden" name="returnTo" value="/admin/complaints">
              <button type="submit" class="btn btn-success btn-xs">&#10003; Approve</button>
            </form>
          </c:if>
          <c:if test="${c.open}">
            <button class="btn btn-primary btn-xs" onclick="openAssign('${c.complaintId}','${c.department != null ? c.department.id : ''}')">&#128296; Assign</button>
            <button class="btn btn-ghost btn-xs" onclick="openStatus('${c.complaintId}','${c.status}')">&#128260; Status</button>
            <button class="btn btn-ghost btn-xs" onclick="openReject('${c.complaintId}')">&#10060; Reject</button>
          </c:if>
          <c:if test="${c.rejected}"><span style="font-size:.7rem;color:var(--danger-600,#DC2626);" title="<c:out value='${c.rejectionReason}'/>">Rejected &mdash; reason on detail page</span></c:if>
        </div>
      </td>
    </tr>
    </c:forEach>
  </c:when>
  <c:otherwise><tr><td colspan="9" style="text-align:center;padding:32px;color:var(--gray-400);">No complaints found.</td></tr></c:otherwise>
</c:choose>
</tbody></table>
</div>

<!-- Assign Modal -->
<div class="modal-overlay" id="assignModal">
  <div class="modal" style="max-width:480px;">
    <div class="modal-header"><h4 class="modal-title">&#128296; Assign Complaint</h4><button class="modal-close" onclick="closeModal('assignModal')">&#10005;</button></div>
    <form method="post" action="${pageContext.request.contextPath}/admin/assign">
      <div class="modal-body">
        <input type="hidden" name="complaintId" id="aId">
        <input type="hidden" name="returnTo" value="/admin/complaints">
        <div class="form-group" style="margin-bottom:14px;"><label class="form-label">Complaint ID</label><input type="text" class="form-control" id="aIdShow" readonly style="background:var(--gray-50);"></div>
        <div class="form-group" style="margin-bottom:14px;"><label class="form-label">Department *</label>
          <select name="deptId" id="aDept" class="form-control" onchange="loadEmps(this.value)" required>
            <option value="">Select department...</option>
            <c:forEach var="d" items="${departments}"><option value="${d.id}"><c:out value="${d.name}"/></option></c:forEach>
          </select>
        </div>
        <div class="form-group" style="margin-bottom:14px;"><label class="form-label">Employee * <span style="font-weight:400;color:var(--gray-400);">(you choose — no auto-assign)</span></label>
          <select name="employeeId" id="aEmp" class="form-control" required><option value="">Select department first</option></select>
        </div>
        <div class="form-group" style="margin-bottom:14px;"><label class="form-label">Priority</label>
          <select name="priority" class="form-control"><option value="">Keep current</option><option value="LOW">Low</option><option value="MEDIUM">Medium</option><option value="HIGH">High</option><option value="EMERGENCY">Emergency</option></select>
        </div>
        <div class="form-group"><label class="form-label">Notes</label><textarea name="notes" class="form-control" rows="3" placeholder="Instructions for officer..."></textarea></div>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="closeModal('assignModal')">Cancel</button><button type="submit" class="btn btn-primary">Assign Now</button></div>
    </form>
  </div>
</div>

<!-- Status Modal -->
<div class="modal-overlay" id="statusModal">
  <div class="modal" style="max-width:420px;">
    <div class="modal-header"><h4 class="modal-title">Update Status</h4><button class="modal-close"onclick="closeModal('statusModal')" >&#10005;</button></div>
    <form method="post" action="${pageContext.request.contextPath}/admin/update-status">
      <div class="modal-body">
        <input type="hidden" name="complaintId" id="sId"><input type="hidden" name="returnTo" value="/admin/complaints">
        <div class="form-group" style="margin-bottom:14px;"><label class="form-label">New Status *</label>
          <select name="status" id="sStatus" class="form-control" required>
            <option value="PENDING">Pending</option><option value="VERIFIED">Approved</option>
            <option value="ASSIGNED">Assigned</option><option value="IN_PROGRESS">In Progress</option>
            <option value="RESOLVED">Resolved</option><option value="CLOSED">Closed</option>
            <option value="ESCALATED">Escalated</option><option value="REOPENED">Reopened</option>
          </select>
        </div>
        <div class="form-group"><label class="form-label">Notes</label><textarea name="notes" class="form-control" rows="3" placeholder="Reason for status change..."></textarea></div>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="closeModal('statusModal')">Cancel</button><button type="submit" class="btn btn-primary">Update Status</button></div>
    </form>
  </div>
</div>

<!-- Reject Modal -->
<div class="modal-overlay" id="rejectModal">
  <div class="modal" style="max-width:420px;">
    <div class="modal-header"><h4 class="modal-title">Reject Complaint</h4><button class="modal-close" onclick="closeModal('rejectModal')">&#10005;</button></div>
    <form method="post" action="${pageContext.request.contextPath}/admin/reject">
      <div class="modal-body">
        <input type="hidden" name="complaintId" id="rId"><input type="hidden" name="returnTo" value="/admin/complaints">
        <div class="alert alert-warning" style="margin-bottom:14px;"><span>&#9888;</span><span>Citizen will be notified of this rejection.</span></div>
        <div class="form-group"><label class="form-label">Rejection Reason *</label><textarea name="reason" class="form-control" rows="4" minlength="5" maxlength="1000" placeholder="Explain why this complaint is being rejected..." required></textarea></div>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="closeModal('rejectModal')">Cancel</button><button type="submit" class="btn btn-danger">Reject Complaint</button></div>
    </form>
  </div>
</div>

</div></main></div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
var CTX = '${pageContext.request.contextPath}';
function openAssign(id, deptId) {
    document.getElementById('aId').value = id;
    document.getElementById('aIdShow').value = id;
    document.getElementById('aDept').value = deptId || '';
    if (deptId) loadEmps(deptId); else document.getElementById('aEmp').innerHTML = '<option value="">Select department first</option>';
    document.getElementById('assignModal').classList.add('open');
    document.body.style.overflow = 'hidden';
}

function openStatus(id, currentStatus) {
    document.getElementById('sId').value = id;
    document.getElementById('sStatus').value = currentStatus || 'PENDING';
    document.getElementById('statusModal').classList.add('open');
    document.body.style.overflow = 'hidden';
}

function openReject(id) {
    document.getElementById('rId').value = id;
    document.getElementById('rejectModal').classList.add('open');
    document.body.style.overflow = 'hidden';
}

function closeModal(id) {
    document.getElementById(id).classList.remove('open');
    document.body.style.overflow = '';
}

function loadEmps(deptId) {
  var sel = document.getElementById('aEmp');
  if (!deptId) { sel.innerHTML = '<option value="">Select department first</option>'; return; }
  sel.innerHTML = '<option value="">Loading...</option>';
  fetch(CTX + '/api/employees?deptId=' + encodeURIComponent(deptId), {credentials: 'same-origin'})
    .then(function(r){ return r.json(); })
    .then(function(data){
      if (!data.length) { sel.innerHTML = '<option value="">No active employees in this department</option>'; return; }
      sel.innerHTML = '';
      var first = document.createElement('option'); first.value = ''; first.textContent = 'Choose employee...'; sel.appendChild(first);
      data.forEach(function(e){ var o = document.createElement('option'); o.value = e.id; o.textContent = e.name + ' (' + e.activeTasks + ' active)'; sel.appendChild(o); });
    }).catch(function(){ sel.innerHTML = '<option value="">Could not load employees</option>'; });
}
function bulkAssign() {
  var checked = Array.from(document.querySelectorAll('.row-check:checked')).map(function(c){ return c.value; });
  if (checked.length !== 1) { alert('Select exactly one complaint to assign (each complaint needs a chosen employee).'); return; }
  openAssign(checked[0], '');
}
function exportCsv() {
  var rows = [['ID','Title','Priority','Status','Ward']];
  document.querySelectorAll('#cTable tbody tr').forEach(function(row) {
    var cells = row.querySelectorAll('td');
    if (cells.length > 1) rows.push([cells[1].innerText.trim(), cells[2].innerText.trim(), cells[4].innerText.trim(), cells[5].innerText.trim(), cells[6].innerText.trim()]);
  });
  var csv = rows.map(function(r){ return r.map(function(c){ return '"' + c + '"'; }).join(','); }).join('\n');
  var a = document.createElement('a'); a.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv); a.download = 'complaints.csv'; a.click();
}
document.querySelectorAll('.modal-overlay').forEach(function(el) {
    el.addEventListener('click', function(e) {
        if (e.target === el) {
            el.classList.remove('open');
            document.body.style.overflow = '';
        }
    });
});
</script></body></html>
