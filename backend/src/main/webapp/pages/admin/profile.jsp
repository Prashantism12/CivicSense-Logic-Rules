<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Admin Profile — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
    <div class="dashboard-content">
      <div class="page-header"><h1 class="page-title">Admin Profile</h1><p class="page-subtitle">Manage your account</p></div>
      <div class="card" style="max-width:600px;">
        <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Account Information</h3></div>
        <div class="card-body">
          <c:set var="u" value="${sessionScope.user}"/>
          <div style="display:flex;align-items:center;gap:18px;margin-bottom:24px;">
            <div style="width:64px;height:64px;border-radius:50%;background:linear-gradient(135deg,#F59E0B,#D97706);display:flex;align-items:center;justify-content:center;font-size:1.5rem;font-weight:800;color:white;">${u.initials}</div>
            <div><div style="font-size:1.1rem;font-weight:700;">${u.name}</div><div style="font-size:.82rem;color:var(--gray-400);">${u.email}</div><div style="font-size:.72rem;font-weight:700;color:var(--amber-600);margin-top:3px;">🛡️ ${u.role}</div></div>
          </div>
          <form method="post" action="${pageContext.request.contextPath}/citizen/profile">
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:14px;">
              <div class="form-group"><label class="form-label">First Name</label><input type="text" name="firstName" class="form-control" value="${u.firstName}"></div>
              <div class="form-group"><label class="form-label">Last Name</label><input type="text" name="lastName" class="form-control" value="${u.lastName}"></div>
            </div>
            <div class="form-group" style="margin-bottom:14px;"><label class="form-label">Email</label><input type="email" class="form-control" value="${u.email}" readonly style="background:var(--gray-50);"></div>
            <div style="display:flex;justify-content:flex-end;"><button type="submit" class="btn btn-primary">Save Changes</button></div>
          </form>
        </div>
      </div>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
</body></html>
