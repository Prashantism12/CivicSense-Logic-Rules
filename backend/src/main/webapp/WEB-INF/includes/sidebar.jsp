<%-- Citizen Sidebar Include --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<aside class="sidebar" id="sidebar">
  <div class="sidebar-header">
    <svg width="32" height="32" viewBox="0 0 40 40" fill="none">
      <rect width="40" height="40" rx="8" fill="rgba(255,255,255,0.1)"/>
      <path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="rgba(255,255,255,0.7)"/>
      <path d="M20 12L25 16.5V22C25 25 22.8 27.5 20 28.5C17.2 27.5 15 25 15 22V16.5L20 12Z" fill="white"/>
      <circle cx="20" cy="21" r="3" fill="#F59E0B"/>
    </svg>
    <span class="sidebar-brand">Civic<span>Sense</span></span>
    <button class="sidebar-close" style="margin-left:auto;background:none;border:none;color:rgba(255,255,255,0.4);font-size:1rem;cursor:pointer;">✕</button>
  </div>

  <nav class="sidebar-nav">
    <p class="nav-section-label">Main</p>
    <a href="${pageContext.request.contextPath}/citizen/dashboard" class="sidebar-link${pageContext.request.servletPath == '/citizen/dashboard' ? ' active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>
      Dashboard
    </a>
    <a href="${pageContext.request.contextPath}/citizen/report" class="sidebar-link${pageContext.request.servletPath == '/citizen/report' ? ' active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>
      Report Issue
    </a>
    <a href="${pageContext.request.contextPath}/citizen/complaints" class="sidebar-link${fn:startsWith(pageContext.request.servletPath, '/citizen/complaint') ? ' active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 12h6M9 16h6M17 21H7a2 2 0 01-2-2V5a2 2 0 012-2h7l5 5v11a2 2 0 01-2 2z"/></svg>
      My Complaints
      <c:if test="${navOpenComplaints > 0}"><span class="link-badge"><c:out value="${navOpenComplaints}"/></span></c:if>
    </a>
    <p class="nav-section-label">Explore</p>
    <a href="${pageContext.request.contextPath}/public/map" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-.553-.894L15 4m0 13V4m0 0L9 7"/></svg>
      Public Map
    </a>
    <a href="${pageContext.request.contextPath}/public/leaderboard" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 15l-2 5L4 18l8-3 8 3-6 2-2-5z"/></svg>
      Leaderboard
    </a>
    <a href="${pageContext.request.contextPath}/public/track" class="sidebar-link">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
      Track Complaint
    </a>
    <p class="nav-section-label">Account</p>
    <a href="${pageContext.request.contextPath}/citizen/profile" class="sidebar-link${pageContext.request.servletPath == '/citizen/profile' ? ' active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2M12 11a4 4 0 100-8 4 4 0 000 8z"/></svg>
      My Profile
    </a>
    <a href="${pageContext.request.contextPath}/citizen/notifications" class="sidebar-link${pageContext.request.servletPath == '/citizen/notifications' ? ' active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0"/></svg>
      Notifications
      <c:if test="${navUnread > 0}"><span class="link-badge"><c:out value="${navUnread}"/></span></c:if>
    </a>
    <a href="${pageContext.request.contextPath}/citizen/settings" class="sidebar-link${pageContext.request.servletPath == '/citizen/settings' ? ' active' : ''}">
      <svg class="link-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 00.33 1.82l.06.06a2 2 0 010 2.83 2 2 0 01-2.83 0l-.06-.06a1.65 1.65 0 00-1.82-.33 1.65 1.65 0 00-1 1.51V21a2 2 0 01-4 0v-.09A1.65 1.65 0 009 19.4a1.65 1.65 0 00-1.82.33l-.06.06a2 2 0 01-2.83-2.83l.06-.06A1.65 1.65 0 004.68 15a1.65 1.65 0 00-1.51-1H3a2 2 0 010-4h.09A1.65 1.65 0 004.6 9a1.65 1.65 0 00-.33-1.82l-.06-.06a2 2 0 012.83-2.83l.06.06A1.65 1.65 0 009 4.68a1.65 1.65 0 001-1.51V3a2 2 0 014 0v.09a1.65 1.65 0 001 1.51 1.65 1.65 0 001.82-.33l.06-.06a2 2 0 012.83 2.83l-.06.06A1.65 1.65 0 0019.4 9a1.65 1.65 0 001.51 1H21a2 2 0 010 4h-.09a1.65 1.65 0 00-1.51 1z"/></svg>
      Settings
    </a>
  </nav>

  <div class="sidebar-footer">
    <div class="sidebar-user">
      <div class="sidebar-avatar"><c:out value="${sessionScope.user.initials}"/></div>
      <div class="sidebar-user-info">
        <div class="sidebar-user-name"><c:out value="${sessionScope.user.name}"/></div>
        <div class="sidebar-user-role">Citizen · <c:out value="${empty sessionScope.user.ward ? 'Hubballi-Dharwad' : sessionScope.user.ward}"/></div>
      </div>
      <a href="${pageContext.request.contextPath}/logout" title="Logout" style="color:rgba(255,255,255,0.3);margin-left:4px;">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4M16 17l5-5-5-5M21 12H9"/></svg>
      </a>
    </div>
  </div>
</aside>
<div class="sidebar-overlay" id="sidebarOverlay"></div>
