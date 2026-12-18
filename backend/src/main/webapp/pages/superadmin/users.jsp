<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="en" data-theme="light">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Manage Users — CivicSense Super Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head><body>
<c:set var="pageTitle" value="Manage Users"/>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout"><main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content">

<div class="page-header flex justify-between items-center">
  <div><h1 class="page-title">Manage Users</h1><p class="page-subtitle">Admins, employees, citizens and Super Admins</p></div>
  <c:if test="${roleFilter == 'ADMIN' or roleFilter == 'SUPER_ADMIN'}">
    <button class="btn btn-primary" type="button" onclick="document.getElementById('addUserModal').classList.add('open')">+ Add ${roleFilter == 'ADMIN' ? 'Admin' : 'Super Admin'}</button>
  </c:if>
  <c:if test="${roleFilter == 'EMPLOYEE'}">
    <a class="btn btn-primary" href="${pageContext.request.contextPath}/admin/employees">+ Add employee (with department)</a>
  </c:if>
</div>

<c:if test="${not empty success}"><div class="alert alert-success" style="margin-bottom:16px;"><span>&#9989;</span><span>Done: user <c:out value="${success}"/>.</span></div></c:if>
<c:if test="${not empty error}"><div class="alert alert-error" style="margin-bottom:16px;"><span>&#10060;</span><span><c:out value="${error}"/></span></div></c:if>

<div style="display:flex;gap:8px;margin-bottom:16px;flex-wrap:wrap;">
  <a class="filter-chip ${roleFilter == 'ADMIN' ? 'active' : ''}" href="?role=ADMIN">Admins</a>
  <a class="filter-chip ${roleFilter == 'EMPLOYEE' ? 'active' : ''}" href="?role=EMPLOYEE">Employees</a>
  <a class="filter-chip ${roleFilter == 'CITIZEN' ? 'active' : ''}" href="?role=CITIZEN">Citizens</a>
  <a class="filter-chip ${roleFilter == 'SUPER_ADMIN' ? 'active' : ''}" href="?role=SUPER_ADMIN">Super Admins</a>
  <form method="get" style="margin-left:auto;display:flex;gap:6px;">
    <input type="hidden" name="role" value="${roleFilter}">
    <input type="text" name="q" value="<c:out value='${q}'/>" class="form-control" placeholder="Search name, e-mail, mobile" style="min-width:220px;">
    <button class="btn btn-ghost btn-sm" type="submit">Search</button>
  </form>
</div>

<div class="table-wrap">
<table class="table">
  <thead><tr><th>Name</th><th>E-mail</th><th>Mobile</th><th>E-mail verified</th><th>Last sign-in</th><th>Status</th><th>Actions</th></tr></thead>
  <tbody>
  <c:forEach var="u" items="${users}">
    <tr>
      <td style="font-weight:600;font-size:.85rem;"><c:out value="${u.name}"/><c:if test="${u.id == sessionScope.user.id}"> <span class="badge badge-assigned" style="font-size:.6rem;">you</span></c:if></td>
      <td style="font-size:.8rem;color:var(--gray-500);"><c:out value="${u.email}"/></td>
      <td style="font-size:.8rem;"><c:out value="${empty u.mobile ? '—' : u.mobile}"/></td>
      <td style="font-size:.8rem;">${u.emailVerified ? 'Yes' : 'Not yet'}</td>
      <td style="font-size:.75rem;color:var(--gray-400);"><c:out value="${empty u.lastLoginStr ? 'Never' : u.lastLoginStr}"/></td>
      <td><span class="badge ${u.active ? 'badge-resolved' : 'badge-rejected'}" style="font-size:.62rem;"><c:out value="${u.status}"/></span></td>
      <td>
        <c:if test="${u.id != sessionScope.user.id}">
          <form method="post" action="${pageContext.request.contextPath}/superadmin/users/status" style="display:inline;">
            <input type="hidden" name="userId" value="${u.id}">
            <input type="hidden" name="action" value="${u.active ? 'deactivate' : 'activate'}">
            <button type="submit" class="btn btn-ghost btn-xs" style="color:${u.active ? 'var(--danger-500)' : 'var(--success-500)'};">${u.active ? 'Deactivate' : 'Activate'}</button>
          </form>
        </c:if>
      </td>
    </tr>
  </c:forEach>
  <c:if test="${empty users}"><tr><td colspan="7" style="text-align:center;padding:32px;color:var(--gray-400);">No users found in this group.</td></tr></c:if>
  </tbody>
</table>
</div>

<!-- Add admin / super admin -->
<div class="modal-overlay" id="addUserModal">
  <div class="modal" style="max-width:480px;">
    <div class="modal-header"><h4 class="modal-title">Add ${roleFilter == 'SUPER_ADMIN' ? 'Super Admin' : 'Admin'}</h4><button class="modal-close" type="button" onclick="document.getElementById('addUserModal').classList.remove('open')">&#10005;</button></div>
    <form method="post" action="${pageContext.request.contextPath}/superadmin/users/add">
      <input type="hidden" name="role" value="${roleFilter == 'SUPER_ADMIN' ? 'SUPER_ADMIN' : 'ADMIN'}">
      <div class="modal-body">
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:12px;">
          <div class="form-group"><label class="form-label">First name *</label><input type="text" name="firstName" class="form-control" required></div>
          <div class="form-group"><label class="form-label">Last name *</label><input type="text" name="lastName" class="form-control" required></div>
        </div>
        <div class="form-group" style="margin-bottom:12px;"><label class="form-label">E-mail *</label><input type="email" name="email" class="form-control" required></div>
        <div class="form-group" style="margin-bottom:12px;"><label class="form-label">Mobile (optional)</label><input type="tel" name="mobile" class="form-control" pattern="[6-9][0-9]{9}"></div>
        <p style="font-size:.8rem;color:var(--gray-500);">No password is set. The person signs in on the matching tab with this e-mail and a code sent to it.</p>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-ghost" onclick="document.getElementById('addUserModal').classList.remove('open')">Cancel</button><button type="submit" class="btn btn-primary">Create account</button></div>
    </form>
  </div>
</div>

</div></main></div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
</body></html>
