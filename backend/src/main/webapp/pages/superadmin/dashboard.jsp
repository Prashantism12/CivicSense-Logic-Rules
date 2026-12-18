<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html><html lang="en" data-theme="light">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Super Admin — CivicSense</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head><body>
<c:set var="pageTitle" value="System Overview"/>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout"><main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content">

<div class="page-header flex justify-between items-center">
  <div>
    <h1 class="page-title">Super Admin &mdash; System Overview</h1>
    <p class="page-subtitle">Signed in as <c:out value="${sessionScope.user.name}"/> &middot; full access to users, complaints and the audit trail</p>
  </div>
  <a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-primary">&#9889; Manage Complaints</a>
</div>

<h3 style="font-size:.9rem;font-weight:700;margin-bottom:10px;">People</h3>
<div class="grid grid-cols-4 gap-4" style="margin-bottom:24px;">
  <a class="stat-card blue" href="${pageContext.request.contextPath}/superadmin/users?role=SUPER_ADMIN" style="text-decoration:none;"><div class="stat-value">${superAdmins}</div><div class="stat-label">Super Admins</div></a>
  <a class="stat-card amber" href="${pageContext.request.contextPath}/superadmin/users?role=ADMIN" style="text-decoration:none;"><div class="stat-value">${adminCount}</div><div class="stat-label">Admins</div></a>
  <a class="stat-card green" href="${pageContext.request.contextPath}/superadmin/users?role=EMPLOYEE" style="text-decoration:none;"><div class="stat-value">${employeeCount}</div><div class="stat-label">Employees</div></a>
  <a class="stat-card" href="${pageContext.request.contextPath}/superadmin/users?role=CITIZEN" style="text-decoration:none;"><div class="stat-value">${citizenCount}</div><div class="stat-label">Citizens</div></a>
</div>

<h3 style="font-size:.9rem;font-weight:700;margin-bottom:10px;">Complaints</h3>
<div class="grid grid-cols-4 gap-4" style="margin-bottom:24px;">
  <a class="stat-card blue" href="${pageContext.request.contextPath}/admin/complaints" style="text-decoration:none;"><div class="stat-value">${totalComplaints}</div><div class="stat-label">Total</div></a>
  <a class="stat-card amber" href="${pageContext.request.contextPath}/admin/complaints?status=SUBMITTED" style="text-decoration:none;"><div class="stat-value">${awaitingReview}</div><div class="stat-label">Awaiting review</div></a>
  <a class="stat-card" href="${pageContext.request.contextPath}/admin/complaints?status=IN_PROGRESS" style="text-decoration:none;"><div class="stat-value">${inProgress}</div><div class="stat-label">Assigned / In progress</div></a>
  <a class="stat-card green" href="${pageContext.request.contextPath}/admin/complaints?status=RESOLVED" style="text-decoration:none;"><div class="stat-value">${resolved}</div><div class="stat-label">Resolved</div></a>
</div>
<p style="font-size:.8rem;color:var(--gray-500);margin:-12px 0 20px;">Rejected complaints are kept for the record: <strong>${rejected}</strong>. Inactive user accounts: <strong>${inactiveUsers}</strong>.</p>

<div class="grid" style="grid-template-columns:minmax(0,1.4fr) minmax(0,1fr);gap:20px;" id="saGrid">
  <div class="card">
    <div class="card-header flex justify-between items-center"><h3 style="font-size:1rem;font-weight:700;">Latest complaints</h3><a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-ghost btn-sm">View all</a></div>
    <div class="card-body" style="padding:0;">
      <table class="table">
        <thead><tr><th>ID</th><th>Title</th><th>Citizen</th><th>Status</th></tr></thead>
        <tbody>
          <c:forEach var="c" items="${recentComplaints}">
            <tr>
              <td><a href="${pageContext.request.contextPath}/admin/complaint/${c.complaintId}" style="font-size:.74rem;font-weight:700;color:#1E4D7B;text-decoration:none;"><c:out value="${c.complaintId}"/></a></td>
              <td style="font-size:.82rem;"><c:out value="${c.title}"/></td>
              <td style="font-size:.78rem;color:var(--gray-500);"><c:out value="${c.citizen.name}"/></td>
              <td><span class="badge badge-${c.statusClass}" style="font-size:.65rem;"><c:out value="${c.statusLabel}"/></span></td>
            </tr>
          </c:forEach>
          <c:if test="${empty recentComplaints}"><tr><td colspan="4" style="text-align:center;padding:28px;color:var(--gray-400);">No complaints have been submitted yet.</td></tr></c:if>
        </tbody>
      </table>
    </div>
  </div>

  <div class="card">
    <div class="card-header flex justify-between items-center"><h3 style="font-size:1rem;font-weight:700;">Recent activity</h3><a href="${pageContext.request.contextPath}/admin/audit" class="btn btn-ghost btn-sm">Audit log</a></div>
    <div class="card-body" style="padding:14px;display:flex;flex-direction:column;gap:10px;">
      <c:forEach var="l" items="${auditLogs}">
        <div style="font-size:.8rem;border-left:3px solid var(--civic-blue-600);padding-left:10px;">
          <strong><c:out value="${l.action}"/></strong> <span style="color:var(--gray-500);"><c:out value="${l.entityId}"/></span><br>
          <span style="color:var(--gray-400);font-size:.72rem;"><c:out value="${l.userEmail}"/> &middot; <c:out value="${l.createdAtStr}"/></span>
        </div>
      </c:forEach>
      <c:if test="${empty auditLogs}"><div style="color:var(--gray-400);font-size:.82rem;">No activity yet.</div></c:if>
    </div>
  </div>
</div>

</div></main></div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<style>@media(max-width:900px){#saGrid{grid-template-columns:1fr !important;}}</style>
</body></html>
