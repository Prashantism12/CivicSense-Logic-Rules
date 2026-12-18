<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Leaderboard — CivicSense Admin</title>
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
        <div><h1 class="page-title">🏆 Performance Leaderboard</h1><p class="page-subtitle">Rankings for departments, employees, and citizens</p></div>
        <div style="display:flex;gap:10px;">
          <select class="form-control" style="width:auto;" onchange="refreshPeriod(this.value)">
            <option value="30">Last 30 days</option><option value="90">Last quarter</option><option value="365">This year</option>
          </select>
          <button class="btn btn-ghost btn-sm" onclick="window.print()">🖨️ Print</button>
        </div>
      </div>

      <div class="grid" style="grid-template-columns:1fr 1fr 1fr;gap:24px;margin-bottom:24px;">

        <!-- Top Departments -->
        <div class="card">
          <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">🏢 Top Departments</h3></div>
          <div class="card-body" style="padding:16px;">
            <div id="deptLb">
              <script>
              const deptData=[{r:1,icon:'🚧',n:'Roads Dept',v:87,label:'87% rate',cls:'gold'},{r:2,icon:'🌿',n:'Parks & Gardens',v:85,label:'85% rate',cls:'silver'},{r:3,icon:'🗑️',n:'Solid Waste Mgmt',v:82,label:'82% rate',cls:'bronze'},{r:4,icon:'🏥',n:'Public Health',v:72,label:'72% rate',cls:4},{r:5,icon:'💧',n:'HDMC Water Supply',v:75,label:'75% rate',cls:5},{r:6,icon:'💡',n:'HESCOM Lighting',v:79,label:'79% rate',cls:6},{r:7,icon:'🚰',n:'Drainage Dept',v:68,label:'68% rate',cls:7},{r:8,icon:'🏗️',n:'Public Works',v:65,label:'65% rate',cls:8}];
              document.getElementById('deptLb').innerHTML=deptData.sort((a,b)=>b.v-a.v).map((d,i)=>'<div class="performance-item"> <div class="perf-rank ' + (['gold','silver','bronze'][i]||'') + '">' + (i<3?['🥇','🥈','🥉'][i]:i+1) + '</div> <div style="font-size:1rem;">' + (d.icon) + '</div> <div style="flex:1;"><div style="font-size:0.82rem;font-weight:600;">' + (d.n) + '</div></div> <div style="text-align:right;"><div style="font-size:0.9rem;font-weight:800;color:' + (d.v>=80?'var(--success-500)':'var(--amber-500)') + ';">' + (d.v) + '%</div></div> </div>').join('');
              </script>
            </div>
          </div>
        </div>

        <!-- Top Employees -->
        <div class="card">
          <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">🔧 Top Field Officers</h3></div>
          <div class="card-body" style="padding:16px;">
            <div id="empLb">
              <script>
              const empData=[{init:'SR',n:'Suresh Reddy',dept:'Roads',resolved:47,rating:4.9,color:'#EF4444'},{init:'KT',n:'Kiran Teja',dept:'HESCOM',resolved:38,rating:4.8,color:'#F59E0B'},{init:'RB',n:'Ravi Bhat',dept:'Drainage',resolved:35,rating:4.7,color:'#8B5CF6'},{init:'LN',n:'Lakshmi Nair',dept:'SWM',resolved:32,rating:4.6,color:'#10B981'},{init:'MK',n:'Muthu Kumar',dept:'Roads',resolved:29,rating:4.5,color:'#3B82F6'},{init:'DP',n:'Deepa Patel',dept:'Health',resolved:25,rating:4.4,color:'#EC4899'},{init:'AM',n:'Anand Mohan',dept:'HDMC Water Works',resolved:22,rating:4.3,color:'#06B6D4'},{init:'GN',n:'Gopal Nair',dept:'Parks',resolved:18,rating:4.2,color:'#059669'}];
              document.getElementById('empLb').innerHTML=empData.map((e,i)=>'<div class="performance-item"> <div class="perf-rank ' + (['gold','silver','bronze'][i]||'') + '">' + (i<3?['🥇','🥈','🥉'][i]:i+1) + '</div> <div style="width:28px;height:28px;border-radius:50%;background:' + (e.color) + ';display:flex;align-items:center;justify-content:center;font-size:0.68rem;font-weight:700;color:white;flex-shrink:0;">' + (e.init) + '</div> <div style="flex:1;min-width:0;"><div style="font-size:0.82rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">' + (e.n) + '</div><div style="font-size:0.68rem;color:var(--gray-400);">' + (e.dept) + ' · ' + (e.resolved) + ' resolved</div></div> <div style="text-align:right;"><div style="font-size:0.85rem;font-weight:800;color:var(--amber-500);">' + (e.rating) + '★</div></div> </div>').join('');
              </script>
            </div>
          </div>
        </div>

        <!-- Top Citizens -->
        <div class="card">
          <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">👤 Top Citizens</h3></div>
          <div class="card-body" style="padding:16px;">
            <div id="citizenLb">
              <script>
              const czData=[{init:'RK',n:'Rajesh Kumar',ward:'Vidyanagar',pts:1240,reports:28,color:'#F59E0B'},{init:'PK',n:'Priya Kumar',ward:'Keshwapur',pts:890,reports:22,color:'#8B5CF6'},{init:'AS',n:'Anand Sharma',ward:'Saidapur',pts:720,reports:18,color:'#10B981'},{init:'SN',n:'Sunita Nair',ward:'Saptapur',pts:610,reports:15,color:'#3B82F6'},{init:'MR',n:'Mohan Reddy',ward:'Gopankoppa',pts:570,reports:14,color:'#EF4444'},{init:'KP',n:'Kavitha Patel',ward:'Navalur',pts:490,reports:12,color:'#EC4899'},{init:'VK',n:'Vijay Kumar',ward:'Anand Nagar',pts:440,reports:11,color:'#06B6D4'},{init:'DR',n:'Deepa Rao',ward:'Hebballi',pts:400,reports:10,color:'#F97316'}];
              document.getElementById('citizenLb').innerHTML=czData.map((c,i)=>'<div class="performance-item"> <div class="perf-rank ' + (['gold','silver','bronze'][i]||'') + '">' + (i<3?['🥇','🥈','🥉'][i]:i+1) + '</div> <div style="width:28px;height:28px;border-radius:50%;background:' + (c.color) + ';display:flex;align-items:center;justify-content:center;font-size:0.68rem;font-weight:700;color:white;flex-shrink:0;">' + (c.init) + '</div> <div style="flex:1;min-width:0;"><div style="font-size:0.82rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">' + (c.n) + '</div><div style="font-size:0.68rem;color:var(--gray-400);">' + (c.ward) + ' · ' + (c.reports) + ' reports</div></div> <div style="text-align:right;"><div style="font-size:0.85rem;font-weight:800;color:var(--civic-blue-600);">' + (c.pts.toLocaleString()) + '</div><div style="font-size:0.62rem;color:var(--gray-400);">pts</div></div> </div>').join('');
              </script>
            </div>
          </div>
        </div>
      </div>

      <!-- Charts row -->
      <div class="grid grid-cols-2 gap-5">
        <div class="card"><div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Department Resolution Comparison</h3></div><div class="card-body"><canvas id="deptComp" height="200"></canvas></div></div>
        <div class="card"><div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Employee Performance Distribution</h3></div><div class="card-body"><canvas id="empPerf" height="200"></canvas></div></div>
      </div>

    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
const f={family:'Inter',size:11};
new Chart(document.getElementById('deptComp'),{type:'radar',data:{labels:['Resolution Rate','Response Speed','Citizen Rating','SLA Compliance','Issue Volume'],datasets:[{label:'Roads',data:[87,75,82,80,90],borderColor:'#EF4444',backgroundColor:'rgba(239,68,68,0.1)',pointBackgroundColor:'#EF4444'},{label:'SWM',data:[82,85,80,88,78],borderColor:'#10B981',backgroundColor:'rgba(16,185,129,0.1)',pointBackgroundColor:'#10B981'},{label:'HESCOM',data:[79,70,78,75,65],borderColor:'#F59E0B',backgroundColor:'rgba(245,158,11,0.1)',pointBackgroundColor:'#F59E0B'}]},options:{responsive:true,plugins:{legend:{position:'top',labels:{font:f,boxWidth:10}}},scales:{r:{ticks:{font:{family:'Inter',size:9}},grid:{color:'rgba(0,0,0,0.06)'}}}}});
new Chart(document.getElementById('empPerf'),{type:'bar',data:{labels:['< 2h','2-4h','4-8h','8-24h','> 24h'],datasets:[{label:'Officers by Avg Resolution Time',data:[8,15,12,7,5],backgroundColor:['#10B981','#3B82F6','#F59E0B','#EF4444','#991B1B'],borderRadius:6}]},options:{responsive:true,plugins:{legend:{display:false}},scales:{x:{grid:{display:false},ticks:{font:f}},y:{grid:{color:'rgba(0,0,0,0.04)'},ticks:{font:f}}}}});
function refreshPeriod(p){CivicSense.Toast.info('Refreshed','Leaderboard updated for last '+p+' days.');}
</script>
</body>
</html>
