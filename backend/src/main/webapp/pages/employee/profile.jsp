<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My Profile — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<c:set var="nav" value="profile"/><c:set var="pageTitle" value="My Profile"/>
<%@ include file="/WEB-INF/includes/employee-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/employee-topbar.jsp" %>
    <div class="dashboard-content">
      <div class="page-header"><h1 class="page-title">My Profile</h1><p class="page-subtitle">Your account and work summary</p></div>
      <c:choose>
        <c:when test="${empty employee}">
          <div class="card"><div class="card-body">Your account is not linked to an employee record yet. Please contact the admin.</div></div>
        </c:when>
        <c:otherwise>
          <div class="grid" style="grid-template-columns:320px minmax(0,1fr);gap:24px;" id="profGrid">
            <div class="card"><div class="card-body" style="text-align:center;padding:28px 20px;">
              <div class="sidebar-avatar" style="width:84px;height:84px;font-size:2rem;margin:0 auto 14px;background:linear-gradient(135deg,#10B981,#059669);">${employee.initials}</div>
              <h2 style="font-size:1.15rem;font-weight:700;">${employee.name}</h2>
              <div style="color:var(--gray-500);font-size:.85rem;margin:4px 0 12px;">${employee.designation}</div>
              <span class="badge badge-resolved">${employee.employeeStatus}</span>
              <div style="margin-top:18px;font-size:.82rem;color:var(--gray-500);">Hubballi-Dharwad Municipal Corporation</div>
            </div></div>
            <div style="display:flex;flex-direction:column;gap:20px;min-width:0;">
              <div class="card"><div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Details</h3></div>
                <div class="card-body" style="display:grid;grid-template-columns:1fr 1fr;gap:16px;">
                  <div><div class="dl">Email</div><div class="dv">${employee.user.email}</div></div>
                  <div><div class="dl">Mobile</div><div class="dv">${empty employee.user.mobile ? '—' : employee.user.mobile}</div></div>
                  <div><div class="dl">Department</div><div class="dv">${employee.department.name}</div></div>
                  <div><div class="dl">Joined</div><div class="dv">${empty employee.joiningDateStr ? '—' : employee.joiningDateStr}</div></div>
                </div></div>
              <div class="grid grid-cols-4 gap-4" id="statGrid">
                <div class="stat-card blue"><div class="stat-value">${activeTasks}</div><div class="stat-label">Active Tasks</div></div>
                <div class="stat-card green"><div class="stat-value">${resolvedTotal}</div><div class="stat-label">Resolved</div></div>
                <div class="stat-card amber"><div class="stat-value">${employee.performanceRating}★</div><div class="stat-label">Citizen Rating</div></div>
                <div class="stat-card"><div class="stat-value">${tasks.size()}</div><div class="stat-label">Total Assigned</div></div>
              </div>
              <a href="${pageContext.request.contextPath}/employee/tasks" class="btn btn-primary" style="align-self:flex-start;">Go to My Tasks →</a>
            </div>
          </div>
        </c:otherwise>
      </c:choose>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<style>.dl{font-size:.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;}.dv{font-size:.9rem;word-break:break-word;}
@media(max-width:900px){#profGrid{grid-template-columns:1fr !important;}#statGrid{grid-template-columns:repeat(2,1fr) !important;}}</style>
</body>
</html>
