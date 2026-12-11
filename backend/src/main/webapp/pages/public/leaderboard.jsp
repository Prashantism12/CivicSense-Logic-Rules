<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Leaderboard — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body style="background:var(--bg-page,#F8FAFC);min-height:100vh;">

<nav style="background:#fff;border-bottom:1px solid var(--gray-200);padding:0 24px;height:60px;display:flex;align-items:center;justify-content:space-between;position:sticky;top:0;z-index:100;box-shadow:0 1px 4px rgba(0,0,0,.06);">
  <a href="${pageContext.request.contextPath}/" style="display:flex;align-items:center;gap:10px;text-decoration:none;">
    <div style="width:34px;height:34px;background:#1E4D7B;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:1rem;">&#127973;</div>
    <span style="font-family:'Poppins',sans-serif;font-size:1.1rem;font-weight:800;color:#1E4D7B;">Civic<span style="color:#F59E0B;">Sense</span></span>
  </a>
  <div style="display:flex;gap:8px;">
    <a href="${pageContext.request.contextPath}/public/map" class="btn btn-ghost btn-sm">&#128506; Map</a>
    <a href="${pageContext.request.contextPath}/public/track" class="btn btn-ghost btn-sm">&#128269; Track</a>
    <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm">Sign In</a>
  </div>
</nav>

<div style="max-width:900px;margin:0 auto;padding:40px 20px;">
  <div style="text-align:center;margin-bottom:36px;">
    <div style="font-size:3rem;margin-bottom:12px;">&#127942;</div>
    <h1 style="font-size:2.2rem;font-weight:900;margin-bottom:8px;color:var(--gray-900);">Civic Champions</h1>
    <p style="color:var(--gray-500);font-size:1rem;">Top citizens making Hubballi-Dharwad better. Earn points by reporting and supporting civic issues.</p>
  </div>

  <!-- Tabs -->
  <div style="display:flex;justify-content:center;margin-bottom:28px;">
    <div style="display:flex;background:#fff;border-radius:12px;padding:4px;box-shadow:0 1px 4px rgba(0,0,0,.08);gap:4px;">
      <button class="lb-tab active" onclick="showLbTab('citizens',this)" id="tab-citizens">&#128100; Citizens</button>
      <button class="lb-tab" onclick="showLbTab('departments',this)" id="tab-departments">&#127962; Departments</button>
      <button class="lb-tab" onclick="showLbTab('officers',this)" id="tab-officers">&#128296; Officers</button>
    </div>
  </div>

  <!-- Citizens Tab -->
  <div id="lb-citizens">
    <!-- Podium -->
    <div style="display:flex;justify-content:center;align-items:flex-end;gap:20px;margin-bottom:32px;">
      <div style="display:flex;flex-direction:column;align-items:center;gap:8px;">
        <div style="font-size:1.5rem;">&#129352;</div>
        <div style="width:60px;height:60px;border-radius:50%;background:#8B5CF6;display:flex;align-items:center;justify-content:center;font-size:1rem;font-weight:700;color:#fff;border:3px solid #DDD6FE;">PK</div>
        <div style="font-size:0.85rem;font-weight:700;text-align:center;">Priya Kumar</div>
        <div style="font-size:0.78rem;color:var(--gray-500);">890 pts</div>
        <div style="width:80px;height:55px;background:#9CA3AF;border-radius:8px 8px 0 0;display:flex;align-items:center;justify-content:center;font-size:1.2rem;font-weight:900;color:#fff;">2</div>
      </div>
      <div style="display:flex;flex-direction:column;align-items:center;gap:8px;">
        <div style="font-size:1.5rem;">&#129351;</div>
        <div style="width:72px;height:72px;border-radius:50%;background:#F59E0B;display:flex;align-items:center;justify-content:center;font-size:1.1rem;font-weight:700;color:#fff;border:3px solid #FDE68A;">RK</div>
        <div style="font-size:0.9rem;font-weight:700;text-align:center;">Rajesh Kumar</div>
        <div style="font-size:0.78rem;color:var(--gray-500);">1,240 pts</div>
        <div style="width:80px;height:75px;background:#F59E0B;border-radius:8px 8px 0 0;display:flex;align-items:center;justify-content:center;font-size:1.2rem;font-weight:900;color:#fff;">1</div>
      </div>
      <div style="display:flex;flex-direction:column;align-items:center;gap:8px;">
        <div style="font-size:1.5rem;">&#129353;</div>
        <div style="width:60px;height:60px;border-radius:50%;background:#10B981;display:flex;align-items:center;justify-content:center;font-size:1rem;font-weight:700;color:#fff;border:3px solid #A7F3D0;">AS</div>
        <div style="font-size:0.85rem;font-weight:700;text-align:center;">Anand Sharma</div>
        <div style="font-size:0.78rem;color:var(--gray-500);">720 pts</div>
        <div style="width:80px;height:42px;background:#B45309;border-radius:8px 8px 0 0;display:flex;align-items:center;justify-content:center;font-size:1.2rem;font-weight:900;color:#fff;">3</div>
      </div>
    </div>

    <!-- All Citizens Table -->
    <div class="card">
      <div class="card-header flex justify-between items-center">
        <h3 style="font-size:1rem;font-weight:700;">All Citizens</h3>
        <div class="search-wrap"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg><input type="text" placeholder="Search..." id="citizenSearch" oninput="searchCitizens(this.value)" style="width:180px;"></div>
      </div>
      <div id="citizenRows"></div>
    </div>
  </div>

  <!-- Departments Tab -->
  <div id="lb-departments" style="display:none;">
    <div class="card">
      <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Department Performance Rankings</h3></div>
      <div id="deptRows"></div>
    </div>
  </div>

  <!-- Officers Tab -->
  <div id="lb-officers" style="display:none;">
    <div class="card">
      <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Top Field Officers</h3></div>
      <div id="officerRows"></div>
    </div>
  </div>

  <!-- How to earn points -->
  <div class="card" style="margin-top:24px;background:linear-gradient(135deg,#1E3A5F,#1E4D7B);border:none;">
    <div class="card-body" style="padding:22px;color:#fff;">
      <h3 style="font-size:1rem;font-weight:700;margin-bottom:14px;">&#127919; How to Earn Points</h3>
      <div style="display:grid;grid-template-columns:repeat(2,1fr);gap:10px;">
        <div style="background:rgba(255,255,255,.08);border-radius:8px;padding:10px;display:flex;align-items:center;gap:10px;"><span>&#128221;</span><div><div style="font-size:0.85rem;font-weight:700;">Report Issue</div><div style="font-size:0.72rem;color:rgba(255,255,255,.5);">+10 points</div></div></div>
        <div style="background:rgba(255,255,255,.08);border-radius:8px;padding:10px;display:flex;align-items:center;gap:10px;"><span>&#128077;</span><div><div style="font-size:0.85rem;font-weight:700;">Support Complaint</div><div style="font-size:0.72rem;color:rgba(255,255,255,.5);">+2 points</div></div></div>
        <div style="background:rgba(255,255,255,.08);border-radius:8px;padding:10px;display:flex;align-items:center;gap:10px;"><span>&#9989;</span><div><div style="font-size:0.85rem;font-weight:700;">Verify Resolution</div><div style="font-size:0.72rem;color:rgba(255,255,255,.5);">+5 points</div></div></div>
        <div style="background:rgba(255,255,255,.08);border-radius:8px;padding:10px;display:flex;align-items:center;gap:10px;"><span>&#11088;</span><div><div style="font-size:0.85rem;font-weight:700;">Leave Feedback</div><div style="font-size:0.72rem;color:rgba(255,255,255,.5);">+3 points</div></div></div>
      </div>
    </div>
  </div>
</div>

<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
// ── Data ──
var citizens = [
  {init:'RK',name:'Rajesh Kumar',ward:'Vidyanagar',reports:28,pts:1240,color:'#F59E0B'},
  {init:'PK',name:'Priya Kumar',ward:'Keshwapur',reports:22,pts:890,color:'#8B5CF6'},
  {init:'AS',name:'Anand Sharma',ward:'Saidapur',reports:18,pts:720,color:'#10B981'},
  {init:'SN',name:'Sunita Nair',ward:'Saptapur',reports:15,pts:610,color:'#3B82F6'},
  {init:'MR',name:'Mohan Reddy',ward:'Gopankoppa',reports:14,pts:570,color:'#EF4444'},
  {init:'KP',name:'Kavitha Patel',ward:'Navalur',reports:12,pts:490,color:'#EC4899'},
  {init:'VK',name:'Vijay Kumar',ward:'Anand Nagar',reports:11,pts:440,color:'#06B6D4'},
  {init:'DR',name:'Deepa Rao',ward:'Hebballi',reports:10,pts:400,color:'#F97316'},
  {init:'GM',name:'Govinda Murthy',ward:'Mantur Road',reports:9,pts:360,color:'#84CC16'},
  {init:'LN',name:'Lakshmi Naik',ward:'Tarihal',reports:8,pts:320,color:'#A855F7'}
];

var departments = [
  {icon:'&#128296;',name:'Roads Department (HDMC)',code:'ROADS',resolved:124,rate:'87%',sla:'72h',color:'#EF4444'},
  {icon:'&#127807;',name:'Parks & Gardens',code:'PARKS',resolved:98,rate:'85%',sla:'96h',color:'#059669'},
  {icon:'&#128093;',name:'Solid Waste Mgmt (SWM)',code:'SWM',resolved:91,rate:'82%',sla:'24h',color:'#10B981'},
  {icon:'&#128161;',name:'Street Lighting (HESCOM)',code:'HESCOM',resolved:76,rate:'79%',sla:'48h',color:'#F59E0B'},
  {icon:'&#128167;',name:'Water Supply (HDMC Water Works)',code:'HDMC Water Works',resolved:65,rate:'75%',sla:'24h',color:'#3B82F6'},
  {icon:'&#127978;',name:'Public Health Dept',code:'HEALTH',resolved:58,rate:'72%',sla:'24h',color:'#EC4899'},
  {icon:'&#128704;',name:'Drainage Department',code:'DRAINAGE',resolved:42,rate:'68%',sla:'48h',color:'#8B5CF6'},
  {icon:'&#127959;',name:'Public Works Dept',code:'PWD',resolved:28,rate:'65%',sla:'120h',color:'#6B7280'}
];

var officers = [
  {init:'SR',name:'Suresh Reddy',dept:'Roads',resolved:47,rating:'4.9',color:'#EF4444'},
  {init:'KT',name:'Kiran Teja',dept:'HESCOM',resolved:38,rating:'4.8',color:'#F59E0B'},
  {init:'RB',name:'Ravi Bhat',dept:'Drainage',resolved:35,rating:'4.7',color:'#8B5CF6'},
  {init:'LN',name:'Lakshmi Nair',dept:'SWM',resolved:32,rating:'4.6',color:'#10B981'},
  {init:'MK',name:'Muthu Kumar',dept:'Roads',resolved:29,rating:'4.5',color:'#3B82F6'},
  {init:'AM',name:'Anand Mohan',dept:'HDMC Water Works',resolved:25,rating:'4.4',color:'#0EA5E9'},
  {init:'DP',name:'Deepa Patel',dept:'Health',resolved:22,rating:'4.3',color:'#EC4899'},
  {init:'GN',name:'Gopal Nair',dept:'Parks',resolved:18,rating:'4.2',color:'#059669'}
];

// ── Render Citizens ──
function renderCitizens(list) {
  var medals = ['&#129351;','&#129352;','&#129353;'];
  document.getElementById('citizenRows').innerHTML = list.map(function(c, i) {
    var rank = medals[i] ? medals[i] : (i + 1);
    return '<div style="display:flex;align-items:center;gap:12px;padding:13px 18px;border-bottom:1px solid var(--gray-100);">' +
      '<div style="width:28px;text-align:center;font-size:1rem;font-weight:800;">' + rank + '</div>' +
      '<div style="width:38px;height:38px;border-radius:50%;background:' + c.color + ';display:flex;align-items:center;justify-content:center;font-size:0.78rem;font-weight:700;color:#fff;flex-shrink:0;">' + c.init + '</div>' +
      '<div style="flex:1;">' +
        '<div style="font-size:0.875rem;font-weight:600;">' + c.name + '</div>' +
        '<div style="font-size:0.72rem;color:var(--gray-400);">&#128205; ' + c.ward + ' &middot; ' + c.reports + ' reports</div>' +
      '</div>' +
      '<div style="text-align:right;">' +
        '<div style="font-size:1rem;font-weight:800;color:#1E4D7B;">' + c.pts.toLocaleString() + '</div>' +
        '<div style="font-size:0.65rem;color:var(--gray-400);">points</div>' +
      '</div>' +
    '</div>';
  }).join('');
}

// ── Render Departments ──
function renderDepartments() {
  var medals = ['&#129351;','&#129352;','&#129353;'];
  document.getElementById('deptRows').innerHTML = departments.map(function(dept, i) {
    var rank = medals[i] ? medals[i] : (i + 1);
    return '<div style="display:flex;align-items:center;gap:12px;padding:13px 18px;border-bottom:1px solid var(--gray-100);">' +
      '<div style="width:28px;text-align:center;font-size:1rem;font-weight:800;">' + rank + '</div>' +
      '<div style="width:38px;height:38px;background:' + dept.color + '20;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:1rem;flex-shrink:0;">' + dept.icon + '</div>' +
      '<div style="flex:1;">' +
        '<div style="font-size:0.875rem;font-weight:600;">' + dept.name + '</div>' +
        '<div style="font-size:0.72rem;color:var(--gray-400);">' + dept.resolved + ' resolved &middot; Avg SLA: ' + dept.sla + '</div>' +
      '</div>' +
      '<div style="text-align:right;">' +
        '<div style="font-size:1.1rem;font-weight:800;color:#F59E0B;">' + dept.rate + '</div>' +
        '<div style="font-size:0.65rem;color:var(--gray-400);">resolution rate</div>' +
      '</div>' +
    '</div>';
  }).join('');
}

// ── Render Officers ──
function renderOfficers() {
  var medals = ['&#129351;','&#129352;','&#129353;'];
  document.getElementById('officerRows').innerHTML = officers.map(function(off, i) {
    var rank = medals[i] ? medals[i] : (i + 1);
    return '<div style="display:flex;align-items:center;gap:12px;padding:13px 18px;border-bottom:1px solid var(--gray-100);">' +
      '<div style="width:28px;text-align:center;font-size:1rem;font-weight:800;">' + rank + '</div>' +
      '<div style="width:38px;height:38px;border-radius:50%;background:' + off.color + ';display:flex;align-items:center;justify-content:center;font-size:0.78rem;font-weight:700;color:#fff;flex-shrink:0;">' + off.init + '</div>' +
      '<div style="flex:1;">' +
        '<div style="font-size:0.875rem;font-weight:600;">' + off.name + '</div>' +
        '<div style="font-size:0.72rem;color:var(--gray-400);">' + off.dept + ' &middot; ' + off.resolved + ' resolved</div>' +
      '</div>' +
      '<div style="text-align:right;">' +
        '<div style="font-size:1.1rem;font-weight:800;color:#F59E0B;">' + off.rating + ' &#11088;</div>' +
        '<div style="font-size:0.65rem;color:var(--gray-400);">citizen rating</div>' +
      '</div>' +
    '</div>';
  }).join('');
}

// ── Tab switching ──
function showLbTab(tab, btn) {
  ['citizens','departments','officers'].forEach(function(t) {
    document.getElementById('lb-' + t).style.display = 'none';
    document.getElementById('tab-' + t).classList.remove('active');
  });
  document.getElementById('lb-' + tab).style.display = '';
  btn.classList.add('active');
}

// ── Search citizens ──
function searchCitizens(q) {
  var filtered = citizens.filter(function(c) {
    return c.name.toLowerCase().includes(q.toLowerCase()) ||
           c.ward.toLowerCase().includes(q.toLowerCase());
  });
  renderCitizens(filtered);
}

// ── Init ──
renderCitizens(citizens);
renderDepartments();
renderOfficers();
</script>

<style>
.lb-tab { padding:8px 20px;border:none;background:transparent;border-radius:8px;font-size:0.875rem;font-weight:600;color:var(--gray-500);cursor:pointer;transition:all .15s; }
.lb-tab.active { background:#1E4D7B;color:#fff;box-shadow:0 2px 8px rgba(30,77,123,.3); }
.lb-tab:hover:not(.active) { background:var(--gray-100); }
</style>
</body>
</html>
