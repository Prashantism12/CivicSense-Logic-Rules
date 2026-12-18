<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Employee Dashboard — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<c:set var="nav" value="dashboard"/><c:set var="pageTitle" value="Dashboard"/>
<%@ include file="/WEB-INF/includes/employee-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/employee-topbar.jsp" %>
    <div class="dashboard-content">
      <div class="page-header">
        <h1 class="page-title">Welcome, ${sessionScope.user.firstName}! 👷</h1>
        <p class="page-subtitle">${not empty employee ? employee.designation : 'Field Officer'}<c:if test="${not empty employee}"> · ${employee.department.name}</c:if> · Hubballi-Dharwad Municipal Corporation</p>
      </div>
      <c:if test="${empty employee}"><div class="alert alert-warning" style="margin-bottom:16px;"><span>⚠️</span><span>Your account is not linked to a department yet. Please contact the admin.</span></div></c:if>

      <div class="grid grid-cols-4 gap-4" style="margin-bottom:24px;" id="statGrid">
        <div class="stat-card blue"><div class="stat-value">${activeTasks}</div><div class="stat-label">Active Tasks</div><div class="stat-change up">Assigned to you</div></div>
        <div class="stat-card green"><div class="stat-value">${empty resolvedTotal ? 0 : resolvedTotal}</div><div class="stat-label">Resolved</div></div>
        <div class="stat-card amber"><div class="stat-value">${empty employee ? 0 : employee.performanceRating}★</div><div class="stat-label">Citizen Rating</div></div>
        <div class="stat-card"><div class="stat-value">${tasks.size()}</div><div class="stat-label">Total Assigned</div></div>
      </div>

      <div class="card">
        <div class="card-header flex justify-between items-center">
          <h3 style="font-size:1rem;font-weight:700;">Open Tasks</h3>
          <a href="${pageContext.request.contextPath}/employee/tasks" class="btn btn-ghost btn-sm">View all</a>
        </div>
        <div class="card-body" style="padding:16px;display:flex;flex-direction:column;gap:12px;">
          <c:set var="shown" value="0"/>
          <c:forEach var="t" items="${tasks}">
            <c:if test="${not t.resolvedOrClosed && t.status != 'REJECTED' && shown < 6}">
              <c:set var="shown" value="${shown + 1}"/>
              <a href="${pageContext.request.contextPath}/employee/task/${t.complaintId}" style="display:flex;justify-content:space-between;gap:12px;align-items:center;padding:12px 14px;border:1px solid var(--gray-200);border-radius:10px;text-decoration:none;color:inherit;">
                <div style="min-width:0;">
                  <div style="font-size:.72rem;font-weight:700;color:var(--civic-blue-600);">${t.complaintId}</div>
                  <div style="font-size:.9rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;"><c:out value="${t.title}"/></div>
                  <div style="font-size:.76rem;color:var(--gray-500);">📍 <c:out value="${t.location}"/></div>
                </div>
                <div style="display:flex;gap:6px;flex-shrink:0;"><span class="badge badge-${t.statusClass}"><c:out value="${t.statusLabel}"/></span><span class="priority-badge ${t.priorityClass}">${t.priority}</span></div>
              </a>
            </c:if>
          </c:forEach>
          <c:if test="${shown == 0}"><div class="empty-state"><div class="empty-icon">✅</div><div class="empty-title">No open tasks</div><div class="empty-desc">New complaints appear here when the admin assigns them to you.</div></div></c:if>
        </div>
      </div>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<style>@media(max-width:900px){#statGrid{grid-template-columns:repeat(2,1fr) !important;}}</style>
</body>
</html>
