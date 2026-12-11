<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Admin Dashboard — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.css">
  <script src="${pageContext.request.contextPath}/static/vendor/chartjs/chart.umd.js"></script>
</head>
<body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout">
<main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content">

<!-- Page Header -->
<div class="page-header flex justify-between items-center">
  <div>
    <h1 class="page-title">Admin Dashboard</h1>
    <p class="page-subtitle" id="adminDate">Loading...</p>
  </div>
  <div style="display:flex;gap:10px;">
    <button class="btn btn-ghost btn-sm" onclick="exportReport()">&#128202; Export Report</button>
    <a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-primary">&#9889; Review Pending</a>
  </div>
</div>

<!-- KPI Cards -->
<div class="grid g-cols-4 g-gap-4" style="margin-bottom:24px;">
  <div class="stat-card blue">
    <div class="stat-icon blue"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 12h6M9 16h6M17 21H7"/></svg></div>
    <div class="stat-value">${totalComplaints}</div>
    <div class="stat-label">Total Complaints</div>
    <div class="stat-change up">All time</div>
  </div>
  <div class="stat-card">
    <div class="stat-icon" style="background:#FEF3C7;color:#D97706;"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></div>
    <div class="stat-value" style="color:#D97706;">${pendingCount}</div>
    <div class="stat-label">Pending Review</div>
    <div class="stat-change down">Action needed</div>
  </div>
  <div class="stat-card" style="border-left:3px solid #EF4444;">
    <div class="stat-icon" style="background:#FEE2E2;color:#EF4444;"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg></div>
    <div class="stat-value" style="color:#EF4444;">${escalatedCount}</div>
    <div class="stat-label">Escalated &#128680;</div>
    <div class="stat-change down">Urgent!</div>
  </div>
  <div class="stat-card green">
    <div class="stat-icon green"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg></div>
    <div class="stat-value">${resolutionRate}%</div>
    <div class="stat-label">Resolution Rate</div>
    <div class="stat-change up">Resolved + closed</div>
  </div>
</div>

<!-- Charts Row 1 -->
<div class="grid" style="grid-template-columns:2fr 1fr;gap:22px;margin-bottom:22px;">
  <!-- Complaints Overview (Trend Chart) -->
  <div class="card">
    <div class="card-header flex justify-between items-center">
      <div>
        <div class="chart-title">Complaints Overview</div>
        <div class="chart-sub">Filed vs Resolved vs Escalated</div>
      </div>
      <select class="form-control" style="width:auto;font-size:0.8rem;" onchange="updateTrendChart(this.value)">
        <option value="6">6 months</option><option value="3">3 months</option><option value="12">12 months</option>
      </select>
    </div>
    <div class="card-body"><div style="position:relative;height:280px;"><canvas id="trendChart"></canvas></div></div>
  </div>
  <!-- Category Distribution -->
  <div class="card">
    <div class="card-header">
      <div class="chart-title">By Category Distribution</div>
      <div class="chart-sub">All complaints</div>
    </div>
    <div class="card-body" style="display:flex;flex-direction:column;align-items:center;gap:12px;">
      <div style="width:160px;"><canvas id="catChart"></canvas></div>
      <div id="catLegend" style="width:100%;font-size:0.75rem;"></div>
    </div>
  </div>
</div>

<!-- Charts Row 2 -->
<div class="grid g-cols-2 g-gap-5" style="margin-bottom:22px;">
  <!-- Department Performance -->
  <div class="card">
    <div class="card-header">
      <div class="chart-title">Department Performance</div>
      <div class="chart-sub">Resolution rate by department</div>
    </div>
    <div class="card-body"><div style="position:relative;height:260px;"><canvas id="deptChart"></canvas></div></div>
  </div>
  <!-- SLA Health -->
  <div class="card">
    <div class="card-header">
      <div class="chart-title">Resolved per month</div>
      <div class="chart-sub">Complaints resolved or closed</div>
    </div>
    <div class="card-body"><div style="position:relative;height:260px;"><canvas id="slaChart"></canvas></div></div>
  </div>
</div>

<!-- Charts Row 3 -->
<div class="grid g-cols-2 g-gap-5" style="margin-bottom:22px;">
  <!-- Employee Workload -->
  <div class="card">
    <div class="card-header flex justify-between items-center">
      <div>
        <div class="chart-title">Employee Workload</div>
        <div class="chart-sub">Active tasks per officer</div>
      </div>
      <a href="${pageContext.request.contextPath}/admin/employees" class="btn btn-ghost btn-sm">View All</a>
    </div>
    <div class="card-body"><div style="position:relative;height:260px;"><canvas id="workloadChart"></canvas></div></div>
  </div>
  <!-- Issue Heatmap (Leaflet Map) -->
  <div class="card">
    <div class="card-header">
      <div class="chart-title">Issue Heatmap</div>
      <div class="chart-sub">Live complaint locations</div>
    </div>
    <div id="adminMap" style="height:260px;border-radius:0 0 var(--radius-xl) var(--radius-xl);"></div>
  </div>
</div>

<!-- Recent Complaints + Quick Assign -->
<div class="grid g-cols-2 g-gap-5" style="margin-bottom:22px;">
  <!-- Recent Complaints -->
  <div class="card">
    <div class="card-header flex justify-between items-center">
      <h3 style="font-size:1rem;font-weight:700;">&#9889; Recent Complaints</h3>
      <a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-ghost btn-sm">View All</a>
    </div>
    <div id="recentList"></div>
  </div>
  <!-- Quick Actions -->
  <div class="card">
    <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Quick Actions</h3></div>
    <div class="card-body" style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
      <a href="${pageContext.request.contextPath}/admin/complaints?status=PENDING" class="quick-action-btn">
        <div class="qa-icon" style="background:#FEF3C7;color:#D97706;">&#9203;</div>
        <div class="qa-info"><div class="qa-title">Pending</div><div class="qa-count">Review &amp; Assign</div></div>
      </a>
      <a href="${pageContext.request.contextPath}/admin/employees" class="quick-action-btn">
        <div class="qa-icon" style="background:#D1FAE5;color:#065F46;">&#128101;</div>
        <div class="qa-info"><div class="qa-title">Employees</div><div class="qa-count">Manage officers</div></div>
      </a>
      <a href="${pageContext.request.contextPath}/admin/departments" class="quick-action-btn">
        <div class="qa-icon" style="background:#EDE9FE;color:#6D28D9;">&#127962;</div>
        <div class="qa-info"><div class="qa-title">Departments</div><div class="qa-count">Performance</div></div>
      </a>
      <a href="${pageContext.request.contextPath}/admin/map" class="quick-action-btn">
        <div class="qa-icon" style="background:#CFFAFE;color:#0E7490;">&#128506;</div>
        <div class="qa-info"><div class="qa-title">Issue Map</div><div class="qa-count">Live view</div></div>
      </a>
      <a href="${pageContext.request.contextPath}/admin/citizens" class="quick-action-btn">
        <div class="qa-icon" style="background:#FEE2E2;color:#991B1B;">&#128100;</div>
        <div class="qa-info"><div class="qa-title">Citizens</div><div class="qa-count">Manage users</div></div>
      </a>
      <a href="${pageContext.request.contextPath}/admin/audit" class="quick-action-btn">
        <div class="qa-icon" style="background:#F3F4F6;color:#374151;">&#128196;</div>
        <div class="qa-info"><div class="qa-title">Audit Logs</div><div class="qa-count">All actions</div></div>
      </a>
    </div>
  </div>
</div>

<!-- Assign Modal -->
<div class="modal-overlay" id="assignModal" style="display:none;">
  <div class="modal" style="max-width:480px;">
    <div class="modal-header">
      <h4 class="modal-title">&#128296; Assign Complaint</h4>
      <button class="modal-close" onclick="closeModal('assignModal')">&#10005;</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/admin/assign">
      <div class="modal-body">
        <input type="hidden" name="complaintId" id="assignComplaintId">
        <input type="hidden" name="returnTo" value="/admin/dashboard">
        <div class="form-group" style="margin-bottom:14px;">
          <label class="form-label">Complaint ID</label>
          <input type="text" class="form-control" id="assignComplaintDisplay" readonly style="background:var(--gray-50);">
        </div>
        <div class="form-group" style="margin-bottom:14px;">
          <label class="form-label">Department *</label>
          <select name="deptId" id="assignDept" class="form-control" onchange="loadEmployees(this.value)" required>
            <option value="">Select department...</option>
            <c:forEach var="d" items="${departments}"><option value="${d.id}">${d.name}</option></c:forEach>
          </select>
        </div>
        <div class="form-group" style="margin-bottom:14px;">
          <label class="form-label">Employee * <span style="font-weight:400;color:var(--gray-400);">(you choose — no auto-assign)</span></label>
          <select name="employeeId" id="assignEmp" class="form-control" required>
            <option value="">Select department first</option>
          </select>
        </div>
        <div class="form-group" style="margin-bottom:14px;">
          <label class="form-label">Priority</label>
          <select name="priority" class="form-control">
            <option value="">Keep current</option>
            <option value="LOW">&#128994; Low</option>
            <option value="MEDIUM">&#128993; Medium</option>
            <option value="HIGH">&#128308; High</option>
            <option value="EMERGENCY">&#128680; Emergency</option>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Admin Notes</label>
          <textarea name="notes" class="form-control" rows="3" placeholder="Instructions for the officer..."></textarea>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-ghost" onclick="closeModal('assignModal')">Cancel</button>
        <button type="submit" class="btn btn-primary">&#128296; Assign Now</button>
      </div>
    </form>
  </div>
</div>

<!-- Status Update Modal -->
<div class="modal-overlay" id="statusModal" style="display:none;">
  <div class="modal" style="max-width:420px;">
    <div class="modal-header">
      <h4 class="modal-title">Update Status</h4>
      <button class="modal-close" onclick="closeModal('statusModal')">&#10005;</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/admin/update-status">
      <div class="modal-body">
        <input type="hidden" name="complaintId" id="statusComplaintId">
        <div class="form-group" style="margin-bottom:14px;">
          <label class="form-label">New Status *</label>
          <select name="status" class="form-control" required>
            <option value="PENDING">&#9203; Pending</option>
            <option value="ASSIGNED">&#128296; Assigned</option>
            <option value="IN_PROGRESS">&#128295; In Progress</option>
            <option value="RESOLVED">&#9989; Resolved</option>
            <option value="CLOSED">&#128274; Closed</option>
            <option value="REJECTED">&#10060; Rejected</option>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Notes</label>
          <textarea name="notes" class="form-control" rows="3" placeholder="Reason for status change..."></textarea>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-ghost" onclick="closeModal('statusModal')">Cancel</button>
        <button type="submit" class="btn btn-primary">Update Status</button>
      </div>
    </form>
  </div>
</div>

</div>
</main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.js"></script>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
var CTX = '${pageContext.request.contextPath}';
var D = ${dashJson};

document.getElementById('adminDate').textContent =
  new Date().toLocaleDateString('en-IN',{weekday:'long',day:'numeric',month:'long',year:'numeric'});

var cf = {family:'Inter,sans-serif',size:11};
var palette = ['#EF4444','#10B981','#F59E0B','#3B82F6','#8B5CF6','#EC4899','#06B6D4','#6B7280'];

// Trend
var trendChart = new Chart(document.getElementById('trendChart'), {
  type:'line',
  data:{labels:[],datasets:[
    {label:'Filed',borderColor:'#3B82F6',backgroundColor:'rgba(59,130,246,.06)',fill:true,tension:.4,pointRadius:3,data:[]},
    {label:'Resolved',borderColor:'#10B981',backgroundColor:'rgba(16,185,129,.04)',fill:true,tension:.4,pointRadius:3,data:[]},
    {label:'Escalated',borderColor:'#EF4444',backgroundColor:'rgba(239,68,68,.04)',fill:true,tension:.4,pointRadius:3,data:[]}]},
  options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{position:'top',labels:{font:cf,boxWidth:10}}},
    scales:{x:{grid:{display:false},ticks:{font:cf}},y:{beginAtZero:true,grid:{color:'rgba(0,0,0,.04)'},ticks:{font:cf,precision:0}}}}
});
function updateTrendChart(n) {
  n = parseInt(n, 10) || 6;
  trendChart.data.labels = D.labels.slice(-n);
  trendChart.data.datasets[0].data = D.filed.slice(-n);
  trendChart.data.datasets[1].data = D.resolved.slice(-n);
  trendChart.data.datasets[2].data = D.escalated.slice(-n);
  trendChart.update();
}
updateTrendChart(6);

// Category donut
var catNames = Object.keys(D.categories);
new Chart(document.getElementById('catChart'), {
  type:'doughnut',
  data:{labels:catNames,datasets:[{data:catNames.map(function(k){return D.categories[k];}),backgroundColor:palette,borderWidth:0}]},
  options:{responsive:true,cutout:'65%',plugins:{legend:{display:false}}}
});
document.getElementById('catLegend').innerHTML = catNames.length ? catNames.map(function(k,i){
  return '<div style="display:flex;justify-content:space-between;padding:3px 0;border-bottom:1px solid var(--gray-100);"><div style="display:flex;align-items:center;gap:6px;"><div style="width:8px;height:8px;border-radius:50%;background:'+palette[i%palette.length]+';"></div>'+k+'</div><strong>'+D.categories[k]+'</strong></div>';
}).join('') : '<div style="text-align:center;color:var(--gray-400);">No complaints yet</div>';

// Department performance
new Chart(document.getElementById('deptChart'), {
  type:'bar',
  data:{labels:D.departments.map(function(d){return d.name;}),datasets:[{label:'Resolution rate %',data:D.departments.map(function(d){return d.rate;}),backgroundColor:palette,borderRadius:6}]},
  options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},scales:{x:{grid:{display:false},ticks:{font:cf}},y:{min:0,max:100,grid:{color:'rgba(0,0,0,.04)'},ticks:{font:cf,callback:function(v){return v+'%';}}}}}
});

// Resolved per month
new Chart(document.getElementById('slaChart'), {
  type:'bar',
  data:{labels:D.labels,datasets:[{label:'Resolved',data:D.resolved,backgroundColor:'rgba(16,185,129,.7)',borderRadius:5}]},
  options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},scales:{x:{grid:{display:false},ticks:{font:cf}},y:{beginAtZero:true,grid:{color:'rgba(0,0,0,.04)'},ticks:{font:cf,precision:0}}}}
});

// Employee workload
new Chart(document.getElementById('workloadChart'), {
  type:'bar',
  data:{labels:D.workload.map(function(w){return w.name;}),datasets:[{label:'Active tasks',data:D.workload.map(function(w){return w.active;}),backgroundColor:'rgba(59,130,246,.7)',borderRadius:5}]},
  options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},scales:{x:{grid:{display:false},ticks:{font:cf,maxRotation:60,autoSkip:false}},y:{beginAtZero:true,grid:{color:'rgba(0,0,0,.04)'},ticks:{font:cf,precision:0}}}}
});

// Map (Hubballi-Dharwad)
window.addEventListener('load', function() {
  var map = L.map('adminMap').setView([15.41, 75.07], 11);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{attribution:'&copy; OpenStreetMap'}).addTo(map);
  var colors = {PENDING:'#EF4444',SUBMITTED:'#EF4444',VERIFIED:'#F59E0B',ASSIGNED:'#F59E0B',IN_PROGRESS:'#8B5CF6',RESOLVED:'#10B981',CLOSED:'#10B981',ESCALATED:'#991B1B',REOPENED:'#EF4444',REJECTED:'#6B7280'};
  D.points.forEach(function(p) {
    var col = colors[p.status] || '#6B7280';
    var icon = L.divIcon({html:'<div style="width:16px;height:16px;background:'+col+';border-radius:50%;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3);"></div>',iconSize:[16,16],iconAnchor:[8,8],className:''});
    var m = L.marker([p.lat,p.lng],{icon:icon}).addTo(map);
    var pop = document.createElement('div');
    var b = document.createElement('b'); b.textContent = p.id + ' · ' + p.title; pop.appendChild(b);
    pop.appendChild(document.createElement('br'));
    var a = document.createElement('a'); a.href = CTX + '/admin/complaint/' + p.id; a.textContent = p.status + ' — open'; pop.appendChild(a);
    m.bindPopup(pop);
  });
});

// Recent complaints (built with textContent so titles can't inject HTML)
(function() {
  var box = document.getElementById('recentList');
  if (!D.recent.length) { box.innerHTML = '<div style="padding:28px;text-align:center;color:var(--gray-400);">No open complaints.</div>'; return; }
  var pcol = {EMERGENCY:'#991B1B',HIGH:'#EF4444',MEDIUM:'#F59E0B',LOW:'#10B981'};
  D.recent.forEach(function(c) {
    var row = document.createElement('div');
    row.style.cssText = 'display:flex;align-items:center;gap:12px;padding:13px 18px;border-bottom:1px solid var(--gray-100);';
    var left = document.createElement('div'); left.style.cssText = 'flex:1;min-width:0;';
    var top = document.createElement('div'); top.style.cssText = 'display:flex;gap:6px;margin-bottom:3px;flex-wrap:wrap;';
    var id = document.createElement('a'); id.href = CTX + '/admin/complaint/' + c.id; id.textContent = c.id;
    id.style.cssText = 'font-size:.7rem;font-weight:700;color:#1E4D7B;text-decoration:none;';
    var pr = document.createElement('span'); pr.textContent = c.priority; var col = pcol[c.priority] || '#6B7280';
    pr.style.cssText = 'font-size:.65rem;font-weight:700;background:'+col+'20;color:'+col+';padding:1px 6px;border-radius:999px;';
    var st = document.createElement('span'); st.textContent = c.status; st.style.cssText = 'font-size:.65rem;color:var(--gray-500);';
    top.appendChild(id); top.appendChild(pr); top.appendChild(st);
    var title = document.createElement('a'); title.href = CTX + '/admin/complaint/' + c.id; title.textContent = c.title;
    title.style.cssText = 'display:block;font-size:.82rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;color:inherit;text-decoration:none;';
    var meta = document.createElement('div'); meta.style.cssText = 'font-size:.72rem;color:var(--gray-400);'; meta.textContent = c.ward + ' · ' + c.when;
    left.appendChild(top); left.appendChild(title); left.appendChild(meta);
    var btns = document.createElement('div'); btns.style.cssText = 'display:flex;gap:4px;flex-shrink:0;';
    var view = document.createElement('a'); view.className = 'btn btn-ghost btn-xs'; view.href = CTX + '/admin/complaint/' + c.id; view.textContent = 'View';
    var as = document.createElement('button'); as.className = 'btn btn-primary btn-xs'; as.textContent = 'Assign';
    as.onclick = function(){ openAssignModal(c.id); };
    btns.appendChild(view); btns.appendChild(as);
    row.appendChild(left); row.appendChild(btns); box.appendChild(row);
  });
})();

// Modals
function openAssignModal(id) {
  document.getElementById('assignComplaintId').value = id;
  document.getElementById('assignComplaintDisplay').value = id;
  document.getElementById('assignDept').value = '';
  document.getElementById('assignEmp').innerHTML = '<option value="">Select department first</option>';
  document.getElementById('assignModal').style.display = 'flex';
}
function closeModal(id) { document.getElementById(id).style.display = 'none'; }
function loadEmployees(deptId) {
  var sel = document.getElementById('assignEmp');
  if (!deptId) { sel.innerHTML = '<option value="">Select department first</option>'; return; }
  sel.innerHTML = '<option value="">Loading...</option>';
  fetch(CTX + '/api/employees?deptId=' + encodeURIComponent(deptId), {credentials:'same-origin'})
    .then(function(r){ return r.json(); })
    .then(function(data) {
      sel.innerHTML = data.length ? '<option value="">Choose employee...</option>' + data.map(function(e){
        return '<option value="' + e.id + '">' + e.name + ' (' + e.activeTasks + ' active)</option>'; }).join('')
        : '<option value="">No active employees in this department</option>';
    })
    .catch(function(){ sel.innerHTML = '<option value="">Could not load employees</option>'; });
}
function exportReport() { window.location = CTX + '/admin/reports/export'; }

document.querySelectorAll('.modal-overlay').forEach(function(el) {
  el.addEventListener('click', function(e) { if (e.target === el) el.style.display = 'none'; });
});
</script>
</body>
</html>
