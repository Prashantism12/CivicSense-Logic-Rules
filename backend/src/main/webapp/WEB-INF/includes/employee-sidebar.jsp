<%-- Employee sidebar. Set <c:set var="nav" value="dashboard|tasks|profile"/> before including. --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<aside class="sidebar" id="sidebar">
  <div class="sidebar-header">
    <svg width="32" height="32" viewBox="0 0 40 40" fill="none"><rect width="40" height="40" rx="8" fill="rgba(255,255,255,0.1)"/><path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="rgba(255,255,255,0.7)"/><circle cx="20" cy="21" r="3" fill="#F59E0B"/></svg>
    <span class="sidebar-brand">Civic<span>Sense</span></span>
  </div>
  <div style="padding:8px 12px;margin-bottom:4px;">
    <div style="background:rgba(16,185,129,0.15);border:1px solid rgba(16,185,129,0.3);border-radius:8px;padding:8px 12px;display:flex;align-items:center;gap:8px;">
      <span style="font-size:.8rem;">🔧</span>
      <span style="font-size:.72rem;font-weight:700;color:#34D399;text-transform:uppercase;letter-spacing:.05em;">Field Officer</span>
    </div>
  </div>
  <nav class="sidebar-nav">
    <p class="nav-section-label">Overview</p>
    <a href="${pageContext.request.contextPath}/employee/dashboard" class="sidebar-link ${nav == 'dashboard' ? 'active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>Dashboard</a>
    <p class="nav-section-label">My Work</p>
    <a href="${pageContext.request.contextPath}/employee/tasks" class="sidebar-link ${nav == 'tasks' ? 'active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 12l2 2 4-4M7 3H5a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2V5a2 2 0 00-2-2h-2"/><rect x="7" y="3" width="10" height="4" rx="1"/></svg>My Tasks</a>
    <p class="nav-section-label">Account</p>
    <a href="${pageContext.request.contextPath}/employee/profile" class="sidebar-link ${nav == 'profile' ? 'active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2M12 11a4 4 0 100-8 4 4 0 000 8z"/></svg>My Profile</a>
  </nav>
  <div class="sidebar-footer">
    <div class="sidebar-user">
      <div class="sidebar-avatar" style="background:linear-gradient(135deg,#10B981,#059669);">${sessionScope.user.firstName.substring(0,1)}</div>
      <div class="sidebar-user-info">
        <div class="sidebar-user-name">${sessionScope.user.name}</div>
        <div class="sidebar-user-role">${not empty employee ? employee.designation : 'Field Officer'}</div>
      </div>
      <a href="${pageContext.request.contextPath}/logout" title="Sign out" style="color:rgba(255,255,255,0.5);margin-left:4px;">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4M16 17l5-5-5-5M21 12H9"/></svg></a>
    </div>
  </div>
</aside>
<div class="sidebar-overlay" id="sidebarOverlay"></div>
