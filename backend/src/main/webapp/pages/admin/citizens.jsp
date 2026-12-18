<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html><html lang="en" data-theme="light">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Citizens — CivicSense Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head><body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout"><main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content">

<div class="page-header flex justify-between items-center">
  <div><h1 class="page-title">Citizen Management</h1><p class="page-subtitle">All registered citizens</p></div>
  <div style="display:flex;gap:8px;">
    <button class="btn btn-ghost btn-sm" onclick="exportCitizens()">&#128202; Export</button>
  </div>
</div>

<c:if test="${not empty param.success}"><div class="alert alert-success" style="margin-bottom:16px;"><span>&#9989;</span><span>Citizen account <c:out value="${param.success}"/>.</span></div></c:if>
<c:if test="${not empty param.error}"><div class="alert alert-error" style="margin-bottom:16px;"><span>&#10060;</span><span><c:out value="${param.error}"/></span></div></c:if>

<div class="grid g-cols-4 g-gap-4" style="margin-bottom:20px;">
  <div class="stat-card blue"><div class="stat-value">${empty citizens ? 0 : citizens.size()}</div><div class="stat-label">Total Citizens</div></div>
  <div class="stat-card green"><div class="stat-value">${activeCitizens}</div><div class="stat-label">Active</div></div>
  <div class="stat-card amber"><div class="stat-value">${totalReports}</div><div class="stat-label">Total Reports</div></div>
</div>

<div style="display:flex;gap:10px;margin-bottom:16px;flex-wrap:wrap;align-items:center;">
  <div class="search-wrap" style="flex:1;min-width:200px;">
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
    <input type="text" id="citSearch" placeholder="Search by name, e-mail, ward..." oninput="filterCitizens()" style="width:100%;">
  </div>
  <select id="citStatus" class="form-control" style="width:auto;" onchange="filterCitizens()">
    <option value="">All Status</option><option value="ACTIVE">Active</option><option value="INACTIVE">Inactive</option>
  </select>
</div>

<div class="table-wrap">
<table class="table" id="citTable">
<thead><tr><th>Citizen</th><th>Email</th><th>Ward</th><th>Reports</th><th>Points</th><th>Joined</th><th>Status</th><c:if test="${canManage}"><th>Actions</th></c:if></tr></thead>
<tbody id="citBody">
<c:forEach var="cz" items="${citizens}">
  <tr class="cit-row" data-status="${cz.status}" data-text="<c:out value='${cz.name} ${cz.email} ${cz.ward}'/>">
    <td><div style="display:flex;align-items:center;gap:8px;">
      <div style="width:30px;height:30px;border-radius:50%;background:#3B82F6;display:flex;align-items:center;justify-content:center;font-size:0.72rem;font-weight:700;color:#fff;"><c:out value="${cz.initials}"/></div>
      <div style="font-size:0.875rem;font-weight:600;"><c:out value="${cz.name}"/></div></div></td>
    <td style="font-size:0.8rem;color:var(--gray-500);"><c:out value="${cz.email}"/></td>
    <td style="font-size:0.82rem;">&#128205; <c:out value="${empty cz.ward ? '—' : cz.ward}"/></td>
    <td style="text-align:center;font-weight:700;color:#1E4D7B;">${reportCounts[cz.id]}</td>
    <td style="text-align:center;font-weight:800;color:#F59E0B;">${cz.civicPoints}</td>
    <td style="font-size:0.75rem;color:var(--gray-400);"><c:out value="${cz.createdAtStr}"/></td>
    <td><span class="badge ${cz.active ? 'badge-resolved' : 'badge-rejected'}" style="font-size:0.62rem;"><c:out value="${cz.status}"/></span></td>
    <c:if test="${canManage}">
      <td>
        <form method="post" action="${pageContext.request.contextPath}/superadmin/users/status" style="display:inline;">
          <input type="hidden" name="userId" value="${cz.id}">
          <input type="hidden" name="action" value="${cz.active ? 'deactivate' : 'activate'}">
          <button type="submit" class="btn btn-ghost btn-xs">${cz.active ? 'Deactivate' : 'Activate'}</button>
        </form>
      </td>
    </c:if>
  </tr>
</c:forEach>
<c:if test="${empty citizens}"><tr><td colspan="8" style="text-align:center;padding:32px;color:var(--gray-400);">No citizens have registered yet.</td></tr></c:if>
</tbody>
</table>
</div>

</div></main></div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
function filterCitizens() {
  var q = document.getElementById('citSearch').value.toLowerCase();
  var st = document.getElementById('citStatus').value;
  document.querySelectorAll('.cit-row').forEach(function (r) {
    var ok = (!q || r.dataset.text.toLowerCase().indexOf(q) >= 0) && (!st || r.dataset.status === st);
    r.style.display = ok ? '' : 'none';
  });
}
function exportCitizens() {
  var rows = [['Name','Email','Ward','Reports','Points','Joined','Status']];
  document.querySelectorAll('.cit-row').forEach(function (r) {
    if (r.style.display === 'none') return;
    var td = r.querySelectorAll('td');
    rows.push([td[0], td[1], td[2], td[3], td[4], td[5], td[6]].map(function (x) { return x.innerText.trim(); }));
  });
  var csv = rows.map(function (r) { return r.map(function (v) { return '"' + v.replace(/"/g, '""') + '"'; }).join(','); }).join('\n');
  var a = document.createElement('a'); a.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv); a.download = 'citizens.csv'; a.click();
}
</script>
</body></html>
