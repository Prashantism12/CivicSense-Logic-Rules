<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Analytics — CivicSense Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
  <script src="${pageContext.request.contextPath}/static/vendor/chartjs/chart.umd.js"></script>
</head>
<body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
    <div class="dashboard-content">

      <div class="page-header flex justify-between items-center">
        <div><h1 class="page-title">Analytics & Reports</h1><p class="page-subtitle">City-wide civic data insights</p></div>
        <div style="display:flex;gap:10px;">
          <button class="btn btn-ghost btn-sm" onclick="window.print()">🖨️ Print</button>
          <button class="btn btn-primary btn-sm" onclick="exportAnalytics()">📊 Export</button>
        </div>
      </div>

      <!-- KPI Row (filled from the database) -->
      <div class="grid grid-cols-4 gap-4" style="margin-bottom:24px;">
        <div class="stat-card blue"><div class="stat-value" id="kTotal">0</div><div class="stat-label">Total Complaints</div></div>
        <div class="stat-card green"><div class="stat-value" id="kRate">0%</div><div class="stat-label">Resolution Rate</div></div>
        <div class="stat-card amber"><div class="stat-value" id="kHours">—</div><div class="stat-label">Avg Resolution Time</div></div>
        <div class="stat-card"><div class="stat-value" id="kRating">—</div><div class="stat-label">Citizen Satisfaction</div></div>
      </div>

      <!-- Charts Row 1 -->
      <div class="grid" style="grid-template-columns:2fr 1fr;gap:20px;margin-bottom:20px;">
        <div class="card"><div class="card-header flex justify-between items-center"><div><div class="chart-title">Monthly Complaint Trend</div><div class="chart-subtitle">Filed vs Resolved vs Escalated over time</div></div></div><div class="card-body"><canvas id="trendChart" height="220"></canvas></div></div>
        <div class="card"><div class="card-header"><div class="chart-title">By Category</div><div class="chart-subtitle">Distribution breakdown</div></div><div class="card-body" style="display:flex;flex-direction:column;align-items:center;gap:12px;"><div style="width:160px;"><canvas id="catChart"></canvas></div><div id="catLegend" style="width:100%;"></div></div></div>
      </div>

      <!-- Charts Row 2 -->
      <div class="grid grid-cols-2 gap-5" style="margin-bottom:20px;">
        <div class="card"><div class="card-header"><div class="chart-title">Ward-wise Complaints</div><div class="chart-subtitle">Top 10 wards by volume</div></div><div class="card-body"><canvas id="wardChart" height="260"></canvas></div></div>
        <div class="card"><div class="card-header"><div class="chart-title">Resolution by Department</div><div class="chart-subtitle">Performance comparison</div></div><div class="card-body"><canvas id="deptChart" height="260"></canvas></div></div>
      </div>

      <!-- Charts Row 3 -->
      <div class="grid grid-cols-2 gap-5" style="margin-bottom:20px;">
        <div class="card"><div class="card-header"><div class="chart-title">SLA Compliance Over Time</div><div class="chart-subtitle">% of complaints resolved within SLA</div></div><div class="card-body"><canvas id="slaChart" height="220"></canvas></div></div>
        <div class="card"><div class="card-header"><div class="chart-title">Citizen Satisfaction Trend</div><div class="chart-subtitle">Average star rating by month</div></div><div class="card-body"><canvas id="satChart" height="220"></canvas></div></div>
      </div>

      <!-- Priority breakdown -->
      <div class="grid grid-cols-2 gap-5">
        <div class="card"><div class="card-header"><div class="chart-title">Complaints by Priority</div></div><div class="card-body"><canvas id="priorityChart" height="200"></canvas></div></div>
        <div class="card"><div class="card-header"><div class="chart-title">Daily Volume (Last 14 days)</div></div><div class="card-body"><canvas id="dailyChart" height="200"></canvas></div></div>
      </div>

    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
const chartDefaults = {
  font: { family: 'Inter', size: 11 },
  gridColor: 'rgba(0,0,0,0.04)',
  plugins: { legend: { labels: { font: { family:'Inter', size:11 }, boxWidth:10, padding:12 } } }
};

var A = ${empty analyticsJson ? 'null' : analyticsJson};
if (A) {
  document.getElementById('kTotal').textContent = A.total;
  document.getElementById('kRate').textContent = A.resolutionRate + '%';
  document.getElementById('kHours').textContent = A.avgHours > 0 ? A.avgHours + 'h' : '—';
  document.getElementById('kRating').textContent = A.ratingCount > 0 ? A.avgRating + '★' : '—';

  var PAL = ['#EF4444','#10B981','#F59E0B','#3B82F6','#8B5CF6','#14B8A6','#EC4899','#6B7280'];
  var axes = { x: { grid: { display: false }, ticks: { font: chartDefaults.font } },
               y: { beginAtZero: true, grid: { color: chartDefaults.gridColor }, ticks: { font: chartDefaults.font, precision: 0 } } };
  function line(label, data, color) { return { label: label, data: data, borderColor: color, backgroundColor: color + '14', fill: true, tension: 0.4, pointRadius: 3, spanGaps: true }; }

  new Chart(document.getElementById('trendChart'), { type: 'line', data: { labels: A.labels, datasets: [
    line('Filed', A.filed, '#3B82F6'), line('Resolved', A.resolved, '#10B981'), line('Escalated', A.escalated, '#EF4444') ] },
    options: { responsive: true, plugins: Object.assign({}, chartDefaults.plugins), scales: axes } });

  var catKeys = Object.keys(A.categories), catVals = catKeys.map(function (k) { return A.categories[k]; });
  new Chart(document.getElementById('catChart'), { type: 'doughnut', data: { labels: catKeys, datasets: [{ data: catVals.length ? catVals : [1], backgroundColor: catVals.length ? PAL : ['#E5E7EB'], borderWidth: 0 }] },
    options: { responsive: true, cutout: '65%', plugins: { legend: { display: false } } } });
  var legend = document.getElementById('catLegend');
  catKeys.forEach(function (k, i) {
    var row = document.createElement('div');
    row.style.cssText = 'display:flex;justify-content:space-between;padding:4px 0;border-bottom:1px solid var(--gray-100);font-size:.78rem;';
    var l = document.createElement('span'); l.textContent = k; l.style.borderLeft = '10px solid ' + PAL[i % PAL.length]; l.style.paddingLeft = '6px';
    var v = document.createElement('strong'); v.textContent = catVals[i];
    row.appendChild(l); row.appendChild(v); legend.appendChild(row);
  });
  if (!catKeys.length) legend.textContent = 'No complaints yet.';

  new Chart(document.getElementById('wardChart'), { type: 'bar', data: { labels: A.wardLabels, datasets: [
    { label: 'Total', data: A.wardTotal, backgroundColor: 'rgba(30,111,191,0.75)', borderRadius: 5 },
    { label: 'Resolved', data: A.wardResolved, backgroundColor: 'rgba(16,185,129,0.65)', borderRadius: 5 } ] },
    options: { responsive: true, indexAxis: 'y', plugins: Object.assign({}, chartDefaults.plugins), scales: { x: axes.y, y: axes.x } } });

  new Chart(document.getElementById('deptChart'), { type: 'bar', data: { labels: A.deptLabels, datasets: [
    { label: 'Resolved', data: A.deptResolved, backgroundColor: '#10B981', borderRadius: 5 },
    { label: 'Open', data: A.deptPending, backgroundColor: 'rgba(239,68,68,0.7)', borderRadius: 5 } ] },
    options: { responsive: true, plugins: Object.assign({}, chartDefaults.plugins), scales: axes } });

  new Chart(document.getElementById('slaChart'), { type: 'line', data: { labels: A.labels, datasets: [line('SLA compliance %', A.sla, '#8B5CF6')] },
    options: { responsive: true, plugins: Object.assign({}, chartDefaults.plugins), scales: { x: axes.x, y: { min: 0, max: 100, grid: { color: chartDefaults.gridColor }, ticks: { callback: function (v) { return v + '%'; } } } } } });

  new Chart(document.getElementById('satChart'), { type: 'line', data: { labels: A.labels, datasets: [line('Average rating', A.sat, '#F59E0B')] },
    options: { responsive: true, plugins: Object.assign({}, chartDefaults.plugins), scales: { x: axes.x, y: { min: 0, max: 5, grid: { color: chartDefaults.gridColor } } } } });

  new Chart(document.getElementById('priorityChart'), { type: 'doughnut', data: { labels: Object.keys(A.priority), datasets: [{ data: Object.keys(A.priority).map(function (k) { return A.priority[k]; }), backgroundColor: ['#10B981','#F59E0B','#EF4444','#991B1B'], borderWidth: 0 }] },
    options: { responsive: true, cutout: '60%', plugins: { legend: { position: 'right', labels: { font: chartDefaults.font, boxWidth: 10 } } } } });

  new Chart(document.getElementById('dailyChart'), { type: 'bar', data: { labels: A.dayLabels, datasets: [{ label: 'Complaints filed', data: A.dayValues, backgroundColor: 'rgba(30,111,191,0.7)', borderRadius: 4 }] },
    options: { responsive: true, plugins: Object.assign({}, chartDefaults.plugins), scales: axes } });
}

function exportAnalytics() {
  if (!A) return;
  var rows = [['Month','Filed','Resolved','Escalated']];
  A.labels.forEach(function (l, i) { rows.push([l, A.filed[i], A.resolved[i], A.escalated[i]]); });
  var csv = rows.map(function (r) { return r.join(','); }).join('\n');
  var a = document.createElement('a'); a.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv); a.download = 'analytics.csv'; a.click();
}
</script>
</body>
</html>
