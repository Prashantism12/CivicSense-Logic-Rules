<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My Tasks — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<c:set var="nav" value="tasks"/><c:set var="pageTitle" value="My Tasks"/>
<%@ include file="/WEB-INF/includes/employee-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/employee-topbar.jsp" %>
    <div class="dashboard-content">
      <div class="page-header flex justify-between items-center">
        <div><h1 class="page-title">My Tasks</h1><p class="page-subtitle">All complaints assigned to you by the admin</p></div>
        <select class="form-control" style="width:auto;" id="sortSel" onchange="sortTasks(this.value)">
          <option value="priority">Sort: Priority</option>
          <option value="sla">Sort: SLA deadline</option>
          <option value="date">Sort: Newest</option>
        </select>
      </div>

      <div style="display:flex;gap:8px;margin-bottom:20px;flex-wrap:wrap;" id="chips">
        <button type="button" class="filter-chip active" data-f="all">All Tasks</button>
        <button type="button" class="filter-chip" data-f="ASSIGNED">📋 Assigned</button>
        <button type="button" class="filter-chip" data-f="IN_PROGRESS">🔧 In Progress</button>
        <button type="button" class="filter-chip" data-f="RESOLVED">✅ Resolved</button>
        <button type="button" class="filter-chip" data-f="EMERGENCY">🚨 Emergency</button>
      </div>

      <div id="taskGrid" style="display:flex;flex-direction:column;gap:14px;">
        <c:forEach var="t" items="${tasks}">
          <c:set var="prio" value="${t.priority == 'EMERGENCY' ? 4 : t.priority == 'HIGH' ? 3 : t.priority == 'MEDIUM' ? 2 : 1}"/>
          <div class="card task-full-card" data-status="${t.status}" data-priority="${t.priority}" data-prio="${prio}"
               data-sla="${empty t.slaDeadline ? '9999-12-31T00:00' : t.slaDeadline}" data-created="${t.createdAt}"
               style="cursor:pointer;" data-href="${pageContext.request.contextPath}/employee/task/${t.complaintId}">
            <div class="card-body" style="padding:20px;">
              <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:12px;margin-bottom:12px;">
                <div style="flex:1;min-width:0;">
                  <div style="display:flex;align-items:center;gap:10px;margin-bottom:6px;flex-wrap:wrap;">
                    <span style="font-family:var(--font-data);font-size:.78rem;font-weight:700;color:var(--civic-blue-600);">${t.complaintId}</span>
                    <span class="badge badge-${t.statusClass}"><c:out value="${t.statusLabel}"/></span>
                    <span class="priority-badge ${t.priorityClass}">${t.priority}</span>
                  </div>
                  <h3 style="font-size:.95rem;font-weight:700;margin-bottom:4px;"><c:out value="${t.title}"/></h3>
                  <div style="font-size:.8rem;color:var(--gray-500);">📍 <c:out value="${t.location}"/> · ${t.ward}</div>
                </div>
                <c:if test="${not t.resolvedOrClosed}">
                  <div class="sla-indicator ${t.slaBreached ? 'sla-breach' : 'sla-ok'}"><span class="sla-dot"></span>${t.slaBreached ? 'SLA Breached' : 'On Track'}</div>
                </c:if>
              </div>
              <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap;">
                <span class="cat-chip cat-${t.categoryClass}">${t.category}</span>
                <span style="font-size:.75rem;color:var(--gray-400);">Filed by <c:out value="${t.citizen.name}"/> · Assigned ${t.assignedAtStr}</span>
                <div style="margin-left:auto;display:flex;gap:8px;">
                  <a class="btn btn-ghost btn-xs" href="${pageContext.request.contextPath}/employee/task/${t.complaintId}">View</a>
                  <c:if test="${t.status == 'ASSIGNED' || t.status == 'ESCALATED'}">
                    <button type="button" class="btn btn-primary btn-xs js-start" data-id="${t.complaintId}">Start Work</button>
                  </c:if>
                  <c:if test="${t.status == 'ASSIGNED' || t.status == 'IN_PROGRESS' || t.status == 'ESCALATED'}">
                    <a class="btn btn-success btn-xs" href="${pageContext.request.contextPath}/employee/task/${t.complaintId}#resolve">Resolve</a>
                  </c:if>
                </div>
              </div>
            </div>
          </div>
        </c:forEach>
        <div id="emptyTasks" style="display:${empty tasks ? 'block' : 'none'};" class="empty-state">
          <div class="empty-icon">✅</div><div class="empty-title">No tasks found</div>
          <div class="empty-desc">${empty tasks ? 'The admin has not assigned any complaint to you yet.' : 'No tasks match this filter.'}</div>
        </div>
      </div>
    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
var CTX = '${pageContext.request.contextPath}';
var cards = function(){ return Array.prototype.slice.call(document.querySelectorAll('.task-full-card')); };

function applyFilter(val) {
  var shown = 0;
  document.querySelectorAll('#chips .filter-chip').forEach(function(b){ b.classList.toggle('active', b.dataset.f === val); });
  cards().forEach(function(c){
    var ok = val === 'all' || c.dataset.status === val || c.dataset.priority === val;
    c.style.display = ok ? '' : 'none';
    if (ok) shown++;
  });
  document.getElementById('emptyTasks').style.display = shown === 0 ? 'block' : 'none';
}
document.getElementById('chips').addEventListener('click', function(e){
  var b = e.target.closest('.filter-chip'); if (b) applyFilter(b.dataset.f);
});

function sortTasks(mode) {
  var grid = document.getElementById('taskGrid');
  var list = cards();
  list.sort(function(a, b){
    if (mode === 'priority') return (b.dataset.prio - a.dataset.prio);
    if (mode === 'sla')      return a.dataset.sla.localeCompare(b.dataset.sla);
    return b.dataset.created.localeCompare(a.dataset.created);
  });
  var empty = document.getElementById('emptyTasks');
  list.forEach(function(c){ grid.insertBefore(c, empty); });
}

document.getElementById('taskGrid').addEventListener('click', function(e){
  var start = e.target.closest('.js-start');
  if (start) {
    e.stopPropagation();
    start.disabled = true;
    fetch(CTX + '/employee/submit-resolution', {
      method: 'POST',
      headers: {'Content-Type': 'application/x-www-form-urlencoded', 'X-Requested-With': 'XMLHttpRequest'},
      body: 'action=start&complaintId=' + encodeURIComponent(start.dataset.id)
    }).then(function(r){ return r.json(); }).then(function(j){
      if (j.ok) { CivicSense.Toast.success('Started', 'Task marked In Progress. Citizen notified.'); setTimeout(function(){ location.reload(); }, 900); }
      else { start.disabled = false; CivicSense.Toast.error('Failed', 'Could not start this task.'); }
    }).catch(function(){ start.disabled = false; CivicSense.Toast.error('Failed', 'Network error.'); });
    return;
  }
  if (e.target.closest('a,button')) return;          // links/buttons keep their own behaviour
  var card = e.target.closest('.task-full-card');
  if (card) window.location = card.dataset.href;
});

var q = new URLSearchParams(location.search).get('status');
if (q) applyFilter(q);
</script>
</body>
</html>
