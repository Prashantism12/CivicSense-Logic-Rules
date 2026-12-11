<%-- Admin Topbar Include --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<header class="dashboard-topbar">
  <button class="sidebar-toggle">
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 12h18M3 6h18M3 18h18"/></svg>
  </button>
  <nav class="breadcrumb" style="flex:1;">
    <a href="${pageContext.request.contextPath}/${sessionScope.user.role == 'SUPER_ADMIN' ? 'superadmin' : 'admin'}/dashboard">${sessionScope.user.role == 'SUPER_ADMIN' ? 'Super Admin' : 'Admin'}</a>
    <c:if test="${not empty pageTitle}"><span class="sep">›</span><span class="current">${pageTitle}</span></c:if>
  </nav>
  <div class="search-bar">
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
    <input type="text" placeholder="Search complaints, employees..." id="adminSearch">
  </div>
  <button class="theme-toggle"><span aria-hidden="true">&#127769;</span></button>
  <div class="dropdown">
    <button class="notification-btn" data-dropdown="adminNotifBar">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0"/></svg>
      <c:if test="${navUnread > 0}"><span class="notification-dot"></span></c:if>
    </button>
    <div class="dropdown-menu notification-panel" id="adminNotifBar" style="right:0;">
      <div style="padding:12px 16px;border-bottom:1px solid var(--gray-100);font-weight:700;">Alerts</div>
      <c:if test="${navAwaiting > 0}">
        <a href="${pageContext.request.contextPath}/admin/complaints?status=SUBMITTED" class="notification-item unread" style="text-decoration:none;color:inherit;">
          <div class="notif-icon" style="background:#FEF3C7;color:#92400E;">⏰</div>
          <div class="notif-text"><div class="notif-title">${navAwaiting} complaint(s) awaiting review</div><div class="notif-time">Approve, reject or assign</div></div>
        </a>
      </c:if>
      <c:forEach var="n" items="${navNotifs}">
        <div class="notification-item ${n.isRead ? '' : 'unread'}"><div class="notif-icon" style="background:#E0F2FE;color:#075985;"><c:out value="${n.icon}"/></div><div class="notif-text"><div class="notif-title"><c:out value="${n.title}"/></div><div class="notif-time"><c:out value="${n.timeAgo}"/></div></div></div>
      </c:forEach>
      <c:if test="${empty navNotifs and not (navAwaiting > 0)}"><div style="padding:18px 16px;text-align:center;font-size:0.82rem;color:var(--gray-400);">Nothing new.</div></c:if>
      <div style="padding:10px 16px;text-align:center;"><a href="${pageContext.request.contextPath}/admin/notifications" class="auth-link" style="font-size:0.8rem;">View all →</a></div>
    </div>
  </div>
  <div class="dropdown">
    <div class="sidebar-avatar" style="cursor:pointer;width:36px;height:36px;font-size:0.85rem;background:linear-gradient(135deg,#F59E0B,#D97706);" data-dropdown="adminUserBar"><c:out value="${sessionScope.user.initials}"/></div>
    <div class="dropdown-menu" id="adminUserBar" style="right:0;">
      <div style="padding:12px 14px;border-bottom:1px solid var(--gray-100);"><div style="font-weight:600;font-size:0.875rem;"><c:out value="${sessionScope.user.name}"/></div><div style="font-size:0.75rem;color:var(--gray-400);"><c:out value="${sessionScope.user.roleLabel}"/></div></div>
      <a href="${pageContext.request.contextPath}/admin/profile" class="dropdown-item">👤 My Profile</a>
      <a href="${pageContext.request.contextPath}/admin/settings" class="dropdown-item">⚙️ Settings</a>
      <div class="dropdown-divider"></div>
      <a href="${pageContext.request.contextPath}/logout" class="dropdown-item danger">🚪 Sign Out</a>
    </div>
  </div>
</header>
