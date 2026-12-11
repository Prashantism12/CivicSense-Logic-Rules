<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="en" data-theme="light">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Employees — CivicSense Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head><body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout"><main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content">

<c:if test="${not empty param.success}"><div class="alert alert-success" style="margin-bottom:16px;"><span>&#9989;</span><span>Employee <c:out value="${param.success}"/> successfully.</span></div></c:if>
<c:if test="${not empty param.error or not empty error}"><div class="alert alert-error" style="margin-bottom:16px;"><span>&#10060;</span><span><c:out value="${empty error ? param.error : error}"/></span></div></c:if>

<div class="page-header flex justify-between items-center">
  <div><h1 class="page-title">Employee Management</h1><p class="page-subtitle">Field officers across all departments</p></div>
  <button class="btn btn-primary" type="button" onclick="openModal('addEmpModal')"> + Add Employee </button>
</div>

<div style="display:flex;gap:8px;margin-bottom:16px;flex-wrap:wrap;">
  <button class="filter-chip active" onclick="filterEmp('all',this)">All</button>
  <c:forEach var="d" items="${departments}"><button class="filter-chip" onclick="filterEmp('${d.code}',this)"><c:out value="${d.name}"/></button></c:forEach>
</div>

<div id="empGrid" style="display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:16px;">
<c:choose>
  <c:when test="${not empty employees}">
    <c:forEach var="emp" items="${employees}">
    <div class="card emp-card" data-dept="${emp.department.code}">
      <div class="card-body" style="padding:18px;">
        <div style="display:flex;align-items:center;gap:12px;margin-bottom:14px;">
          <div style="width:46px;height:46px;border-radius:50%;background:#3B82F6;display:flex;align-items:center;justify-content:center;font-size:0.95rem;font-weight:700;color:#fff;flex-shrink:0;">${emp.initials}</div>
          <div style="flex:1;"><div style="font-size:0.95rem;font-weight:700;"><c:out value="${emp.name}"/></div>
            <div style="font-size:0.72rem;color:var(--gray-400);"><c:out value="${emp.designation}"/></div>
            <div style="font-size:0.7rem;color:#3B82F6;font-weight:600;"><c:out value="${emp.department.name}"/></div></div>
          <span class="badge badge-${emp.employeeStatus == 'ACTIVE' ? 'resolved' : 'rejected'}" style="font-size:0.62rem;">${emp.employeeStatus}</span>
        </div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px;margin-bottom:12px;">
          <div style="text-align:center;padding:6px;background:var(--gray-50);border-radius:6px;"><div style="font-size:1rem;font-weight:800;color:#3B82F6;">${emp.activeTaskCount}</div><div style="font-size:0.6rem;color:var(--gray-400);">Active</div></div>
          <div style="text-align:center;padding:6px;background:var(--gray-50);border-radius:6px;"><div style="font-size:1rem;font-weight:800;color:#10B981;">${emp.totalResolved}</div><div style="font-size:0.6rem;color:var(--gray-400);">Resolved</div></div>
          <div style="text-align:center;padding:6px;background:var(--gray-50);border-radius:6px;"><div style="font-size:1rem;font-weight:800;color:#F59E0B;">${emp.performanceRating}&#9733;</div><div style="font-size:0.6rem;color:var(--gray-400);">Rating</div></div>
        </div>
        <div style="display:flex;gap:6px;">
          <button class="btn btn-ghost btn-xs" style="flex:1;justify-content:center;" data-id="${emp.id}" data-fn="<c:out value='${emp.user.firstName}'/>" data-ln="<c:out value='${emp.user.lastName}'/>" data-desig="<c:out value='<c:out value="${emp.designation}"/>'/>" data-dept="${emp.department.id}" onclick="editEmp(this)">&#9998; Edit</button>
          <form method="post" action="${pageContext.request.contextPath}/admin/deactivate-employee" style="flex:1;">
            <input type="hidden" name="employeeId" value="${emp.id}">
            <input type="hidden" name="action" value="${emp.employeeStatus == 'ACTIVE' ? 'deactivate' : 'activate'}">
            <button type="submit" class="btn btn-ghost btn-xs w-full" style="justify-content:center;color:${emp.employeeStatus == 'ACTIVE' ? 'var(--danger-500)' : 'var(--success-500)'};">
              ${emp.employeeStatus == 'ACTIVE' ? '&#10006; Deactivate' : '&#10003; Activate'}
            </button>
          </form>
        </div>
      </div>
    </div>
    </c:forEach>
  </c:when>
  <c:otherwise>
    <div style="grid-column:1/-1;text-align:center;padding:48px 16px;color:var(--gray-400);">
      <div style="font-size:2rem;margin-bottom:8px;">👷</div>
      <div style="font-weight:600;">No employees added yet.</div>
      <div style="font-size:0.82rem;margin-top:4px;">Use "Add Employee" to create the first one.</div>
    </div>
  </c:otherwise>
</c:choose>
</div>

<!-- Add Employee Modal -->
<div class="modal-overlay" id="addEmpModal">
  <div class="modal" style="max-width:500px;">
    <div class="modal-header"><h4 class="modal-title">Add Employee</h4><button class="modal-close" onclick="closeModal('addEmpModal')">&#10005;</button></div>
    <form method="post" action="${pageContext.request.contextPath}/admin/employees/add">
      <div class="modal-body">
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:12px;">
          <div class="form-group"><label class="form-label">First Name *</label><input type="text" name="firstName" class="form-control" required ></div>
          <div class="form-group"><label class="form-label">Last Name *</label><input type="text" name="lastName" class="form-control" required ></div>
        </div>
        <div class="form-group" style="margin-bottom:12px;"><label class="form-label">Email *</label><input type="email" name="email" class="form-control" required placeholder="employee e-mail address"></div>
        <div class="form-group" style="margin-bottom:12px;"><label class="form-label">Mobile</label><input type="tel" name="mobile" class="form-control" placeholder="9876543210"></div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:12px;">
          <div class="form-group"><label class="form-label">Department *</label>
            <select name="departmentId" class="form-control" required>
              <option value="">Select department...</option>
              <c:forEach var="d" items="${departments}">
                <option value="${d.id}">
                  <c:out value="${d.name}"/>
                </option>
              </c:forEach>
            </select>
          </div>
          <div class="form-group"><label class="form-label">Designation</label><input type="text" name="designation" class="form-control" value="Field Officer"></div>
        </div>
        <p style="font-size:0.8rem;color:var(--gray-500);">The employee has no password. They sign in on the Employee tab with this e-mail address and a code sent to it, so the address must be real.</p>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="document.getElementById('addEmpModal').style.display='none'">Cancel</button><button type="submit" class="btn btn-primary">Add Employee</button></div>
    </form>
  </div>
</div>

<!-- Edit Employee Modal -->
<div class="modal-overlay" id="editEmpModal">
  <div class="modal" style="max-width:480px;">
    <div class="modal-header"><h4 class="modal-title">Edit Employee</h4><button class="modal-close" onclick="document.getElementById('editEmpModal').style.display='none'">&#10005;</button></div>
    <form method="post" action="${pageContext.request.contextPath}/admin/employees/edit">
      <div class="modal-body">
        <input type="hidden" name="employeeId" id="editEmpId">
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:12px;">
          <div class="form-group"><label class="form-label">First Name</label><input type="text" name="firstName" id="editFirstName" class="form-control"></div>
          <div class="form-group"><label class="form-label">Last Name</label><input type="text" name="lastName" id="editLastName" class="form-control"></div>
        </div>
        <div class="form-group" style="margin-bottom:12px;"><label class="form-label">Designation</label><input type="text" name="designation" id="editDesig" class="form-control"></div>
        <div class="form-group"><label class="form-label">Department</label>
          <select name="departmentId" id="editDept" class="form-control">
            <c:forEach var="d" items="${departments}">
              <option value="${d.id}">
                <c:out value="${d.name}"/>
              </option>
            </c:forEach>
          </select>
        </div>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="closeModal('editEmpModal')">Cancel</button><button type="submit" class="btn btn-primary">Save Changes</button></div>
    </form>
  </div>
</div>

</div></main></div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
function openModal(id) {
    var modal = document.getElementById(id);

    if (modal) {
        modal.classList.add('open');
        document.body.style.overflow = 'hidden';
    }
}

function closeModal(id) {
    var modal = document.getElementById(id);

    if (modal) {
        modal.classList.remove('open');
        document.body.style.overflow = '';
    }
}

function editEmp(btn) {
    var id = btn.dataset.id, fn = btn.dataset.fn, ln = btn.dataset.ln, desig = btn.dataset.desig, deptId = btn.dataset.dept;

    document.getElementById('editEmpId').value = id;
    document.getElementById('editFirstName').value = fn || '';
    document.getElementById('editLastName').value = ln || '';
    document.getElementById('editDesig').value = desig || '';

    var deptSelect = document.getElementById('editDept');

    if (deptSelect) {
        deptSelect.value = String(deptId);
    }

    openModal('editEmpModal');
}

function filterEmp(dept, btn) {

    document.querySelectorAll('.filter-chip')
        .forEach(function(button) {
            button.classList.remove('active');
        });

    btn.classList.add('active');

    document.querySelectorAll('.emp-card')
        .forEach(function(card) {

            var cardDept = card.dataset.dept;

            if (dept === 'all' || cardDept === dept) {
                card.style.display = '';
            } else {
                card.style.display = 'none';
            }
        });
}

<c:if test="${formOpen == true}">openModal('addEmpModal');</c:if>
document.querySelectorAll('.modal-overlay')
    .forEach(function(modal) {

        modal.addEventListener('click', function(event) {

            if (event.target === modal) {
                closeModal(modal.id);
            }

        });

    });
</script></body></html>
