<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Audit Logs — CivicSense Admin</title>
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
        <div><h1 class="page-title">Audit Logs</h1><p class="page-subtitle">Complete trail of all system actions and changes</p></div>
        <button class="btn btn-ghost btn-sm" onclick="exportLogs()">📊 Export Logs</button>
      </div>

      <!-- Filters -->
      <div class="card" style="padding:14px 16px;margin-bottom:16px;">
        <div style="display:flex;gap:12px;flex-wrap:wrap;align-items:center;">
          <div class="search-bar" style="flex:1;min-width:200px;"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg><input type="text" placeholder="Search by action, user, entity..." style="width:100%;" oninput="searchLogs(this.value)"></div>
          <select class="form-control" style="width:auto;" onchange="filterLogs('action',this.value)">
            <option value="">All Actions</option>
            <option>LOGIN</option><option>LOGOUT</option><option>LOGIN_FAILED</option><option>REGISTER</option>
            <option>COMPLAINT_CREATED</option><option>COMPLAINT_APPROVED</option><option>COMPLAINT_ASSIGNED</option>
            <option>COMPLAINT_REJECTED</option><option>STATUS_CHANGED</option>
            <option>EMPLOYEE_CREATED</option><option>EMPLOYEE_EDITED</option>
            <option>USER_CREATED</option><option>USER_ACTIVATED</option><option>USER_DEACTIVATED</option>
          </select>
          <select class="form-control" style="width:auto;" onchange="filterLogs('role',this.value)">
            <option value="">All Roles</option><option>CITIZEN</option><option>EMPLOYEE</option><option>ADMIN</option><option>SUPER_ADMIN</option><option>SYSTEM</option>
          </select>
                    <button class="btn btn-ghost btn-sm" onclick="clearFilters()">Reset</button>
        </div>
      </div>

      <!-- Audit table -->
      <div class="card">
        <div class="card-body" style="padding:0;">
          <div class="table-wrapper" style="border:none;border-radius:0;box-shadow:none;">
            <table class="table" id="auditTable">
              <thead>
                <tr>
                  <th>#</th>
                  <th>Timestamp</th>
                  <th>User</th>
                  <th>Role</th>
                  <th>Action</th>
                  <th>Entity</th>
                  <th>Details</th>
                  <th>IP Address</th>
                </tr>
              </thead>
              <tbody id="auditBody">
                <c:forEach var="l" items="${auditLogs}">
                  <tr class="audit-row" data-action="${l.action}" data-role="${l.userRole}" data-text="<c:out value='${l.userEmail} ${l.action} ${l.entityId} ${l.details}'/>">
                    <td style="font-family:var(--font-data);font-size:0.72rem;color:var(--gray-400);">#${l.id}</td>
                    <td style="font-size:0.78rem;color:var(--gray-500);white-space:nowrap;"><c:out value="${l.createdAtStr}"/></td>
                    <td style="font-size:0.82rem;max-width:160px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;"><c:out value="${l.userEmail}"/></td>
                    <td><span class="badge badge-pending" style="font-size:0.68rem;"><c:out value="${l.userRole}"/></span></td>
                    <td><span class="badge badge-assigned" style="font-size:0.65rem;"><c:out value="${l.action}"/></span></td>
                    <td style="font-family:var(--font-data);font-size:0.78rem;font-weight:700;color:var(--civic-blue-600);"><c:out value="${l.entityId}"/></td>
                    <td style="font-size:0.78rem;color:var(--gray-500);max-width:260px;overflow:hidden;text-overflow:ellipsis;" title="<c:out value='${l.details}'/>"><c:out value="${l.details}"/></td>
                    <td style="font-family:var(--font-data);font-size:0.72rem;color:var(--gray-400);"><c:out value="${l.ipAddress}"/></td>
                  </tr>
                </c:forEach>
                <c:if test="${empty auditLogs}"><tr><td colspan="8" style="text-align:center;padding:32px;color:var(--gray-400);">No activity recorded yet.</td></tr></c:if>
              </tbody>
            </table>
          </div>
        </div>
        <div class="card-footer"><span style="font-size:0.8rem;color:var(--gray-400);">Showing the latest ${empty auditLogs ? 0 : auditLogs.size()} entries</span></div>
      </div>

    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
function searchLogs(q) {
  const term = q.toLowerCase();
  document.querySelectorAll('.audit-row').forEach(r => { r.style.display = r.dataset.text.toLowerCase().includes(term) ? '' : 'none'; });
}
function filterLogs(type, val) {
  document.querySelectorAll('.audit-row').forEach(r => {
    if (!val) { r.style.display = ''; return; }
    r.style.display = r.dataset[type] === val ? '' : 'none';
  });
}
function clearFilters() { document.querySelectorAll('.audit-row').forEach(r => r.style.display=''); document.querySelectorAll('.card select').forEach(x => x.selectedIndex = 0); }
function exportLogs() {
  var rows = [['ID','Time','User','Role','Action','Entity','Details','IP']];
  document.querySelectorAll('#auditBody tr.audit-row').forEach(function (r) {
    if (r.style.display === 'none') return;
    rows.push(Array.prototype.map.call(r.querySelectorAll('td'), function (td) { return td.innerText.trim(); }));
  });
  var csv = rows.map(function (r) { return r.map(function (c) { return '"' + c.replace(/"/g, '""') + '"'; }).join(','); }).join('\n');
  var a = document.createElement('a'); a.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv); a.download = 'audit_logs.csv'; a.click();
}
</script>
</body>
</html>
