<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Notifications — CivicSense Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
    <div class="dashboard-content">
      <div class="page-header flex justify-between items-center">
        <div><h1 class="page-title">Admin Notifications</h1><p class="page-subtitle">System alerts and escalation notices</p></div>
        <a class="btn btn-ghost btn-sm" href="${pageContext.request.contextPath}/admin/notifications?read=1">✓ Mark All Read</a>
      </div>
      <div class="card" id="notifList">
        <c:forEach var="n" items="${notifications}">
          <div class="notif-full-item ${n.isRead ? '' : 'unread'}">
            <div class="notif-icon" style="background:#EFF6FF;color:#1E40AF;"><c:out value="${n.icon}"/></div>
            <div style="flex:1"><div class="notif-title"><c:out value="${n.title}"/></div>
              <div style="font-size:.78rem;color:var(--gray-500);"><c:out value="${n.message}"/></div>
              <div class="notif-time"><c:out value="${n.timeAgo}"/></div></div>
          </div>
        </c:forEach>
        <c:if test="${empty notifications}"><div style="padding:32px;text-align:center;color:var(--gray-400);">No notifications yet.</div></c:if>
      </div>
    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
</body></html>
