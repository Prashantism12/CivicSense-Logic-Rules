<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<header class="dashboard-topbar">
  <button class="sidebar-toggle" aria-label="Menu"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 12h18M3 6h18M3 18h18"/></svg></button>
  <nav class="breadcrumb" style="flex:1;">
    <a href="${pageContext.request.contextPath}/employee/dashboard">Employee</a>
    <c:if test="${not empty pageTitle}"><span class="sep">›</span><span class="current">${pageTitle}</span></c:if>
  </nav>
  <button class="theme-toggle"><span aria-hidden="true">&#127769;</span></button>
  <a href="${pageContext.request.contextPath}/employee/profile" class="sidebar-avatar" title="My profile" style="width:36px;height:36px;font-size:.85rem;background:linear-gradient(135deg,#10B981,#059669);text-decoration:none;color:#fff;">${sessionScope.user.firstName.substring(0,1)}</a>
</header>
