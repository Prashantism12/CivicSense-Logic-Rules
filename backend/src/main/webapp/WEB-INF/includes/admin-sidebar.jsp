<%-- Admin Sidebar Include --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="isSuper" value="${sessionScope.user.role == 'SUPER_ADMIN'}"/>
<aside class="sidebar" id="sidebar">
  <div class="sidebar-header">
    <svg width="32" height="32" viewBox="0 0 40 40" fill="none"><rect width="40" height="40" rx="8" fill="rgba(255,255,255,0.1)"/><path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="rgba(255,255,255,0.7)"/><circle cx="20" cy="21" r="3" fill="#F59E0B"/></svg>
    <span class="sidebar-brand">Civic<span>Sense</span></span>
  </div>
  <div style="padding:6px 12px;margin-bottom:4px;"><div style="background:rgba(245,158,11,0.15);border:1px solid rgba(245,158,11,0.3);border-radius:8px;padding:6px 12px;font-size:0.7rem;font-weight:700;color:#FBB040;text-transform:uppercase;letter-spacing:0.06em;">${isSuper ? '👑 Super Admin' : '🛡️ Admin Panel'}</div></div>
  <nav class="sidebar-nav">
    <c:if test="${isSuper}">
    <p class="nav-section-label">Super Admin</p>
    <a href="${pageContext.request.contextPath}/superadmin/dashboard" class="sidebar-link">System Overview</a>
    <a href="${pageContext.request.contextPath}/superadmin/users?role=ADMIN" class="sidebar-link">Manage Admins</a>
    <a href="${pageContext.request.contextPath}/superadmin/users?role=EMPLOYEE" class="sidebar-link">Manage Employees</a>
    <a href="${pageContext.request.contextPath}/superadmin/users?role=CITIZEN" class="sidebar-link">Manage Citizens</a>
    </c:if>
    <p class="nav-section-label">Overview</p>
    <a href="${pageContext.request.contextPath}/admin/dashboard" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>Dashboard</a>
    <a href="${pageContext.request.contextPath}/admin/analytics" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 20V10M12 20V4M6 20v-6"/></svg>Analytics</a>
    <p class="nav-section-label">Complaints</p>
    <a href="${pageContext.request.contextPath}/admin/complaints" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 12h6M9 16h6M17 21H7a2 2 0 01-2-2V5a2 2 0 012-2h7l5 5v11a2 2 0 01-2 2z"/></svg>All Complaints <c:if test="${not empty totalComplaints}"><span class="link-badge">${totalComplaints}</span></c:if></a>
    <a href="${pageContext.request.contextPath}/admin/complaints?status=SUBMITTED" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>Pending Review <c:if test="${navAwaiting > 0}"><span class="link-badge">${navAwaiting}</span></c:if></a>
    <a href="${pageContext.request.contextPath}/admin/complaints?status=ESCALATED" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2L2 7l10 5 10-5-10-5z"/></svg>Escalated <c:if test="${not empty escalatedCount}"><span class="link-badge">${escalatedCount}</span></c:if></a>
    <a href="${pageContext.request.contextPath}/admin/map" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618z"/></svg>Issue Map</a>
    <p class="nav-section-label">Management</p>
    <a href="${pageContext.request.contextPath}/admin/employees" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2M9 11a4 4 0 100-8 4 4 0 000 8zM23 21v-2a4 4 0 00-3-3.87M16 3.13a4 4 0 010 7.75"/></svg>Employees</a>
    <a href="${pageContext.request.contextPath}/admin/departments" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 01-2 2H5a2 2 0 01-2-2z"/></svg>Departments</a>
    <a href="${pageContext.request.contextPath}/admin/citizens" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2M12 11a4 4 0 100-8 4 4 0 000 8z"/></svg>Citizens</a>
    <p class="nav-section-label">Reports</p>
    <a href="${pageContext.request.contextPath}/admin/leaderboard" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 15l-2 5L4 18l8-3 8 3-6 2-2-5z"/></svg>Leaderboard</a>
    <a href="${pageContext.request.contextPath}/admin/reports/export" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4M7 10l5 5 5-5M12 15V3"/></svg>Export Reports</a>
    <p class="nav-section-label">System</p>
    <a href="${pageContext.request.contextPath}/admin/settings" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="3"/><path d="M12 1v4M12 19v4M4.22 4.22l2.83 2.83M16.95 16.95l2.83 2.83M1 12h4M19 12h4M4.22 19.78l2.83-2.83M16.95 7.05l2.83-2.83"/></svg>Settings</a>
    <a href="${pageContext.request.contextPath}/admin/audit" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/></svg>Audit Logs</a>
  </nav>
  <div class="sidebar-footer">
    <div class="sidebar-user">
      <div class="sidebar-avatar" style="background:linear-gradient(135deg,#F59E0B,#D97706);"><c:out value="${sessionScope.user.initials}"/></div>
      <div class="sidebar-user-info">
        <div class="sidebar-user-name"><c:out value="${sessionScope.user.name}"/></div>
        <div class="sidebar-user-role">${isSuper ? 'Super Admin' : 'Administrator'}</div>
      </div>
      <a href="${pageContext.request.contextPath}/logout" style="color:rgba(255,255,255,0.3);margin-left:4px;">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4M16 17l5-5-5-5M21 12H9"/></svg>
      </a>
    </div>
  </div>
</aside>
<div class="sidebar-overlay" id="sidebarOverlay"></div>
