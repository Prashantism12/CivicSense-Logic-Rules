<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html><html lang="en" data-theme="light">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Issue Map — CivicSense Admin</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.css">
<style>
html,body{height:100%;margin:0;padding:0;}
.dashboard-layout{height:100vh;}
.dashboard-main{height:100%;}
.dashboard-content{padding:0!important;height:calc(100vh - 60px);}
#mapWrap{position:relative;height:100%;}
#mainMap{height:100%;width:100%;}
.map-topbar{position:absolute;top:12px;left:12px;right:12px;z-index:1000;display:flex;gap:8px;align-items:center;background:rgba(255,255,255,.95);backdrop-filter:blur(10px);border-radius:var(--radius-xl);padding:10px 16px;box-shadow:0 2px 16px rgba(0,0,0,.12);}
.map-legend{position:absolute;bottom:16px;left:16px;z-index:1000;background:rgba(255,255,255,.95);backdrop-filter:blur(10px);border-radius:var(--radius-xl);padding:14px;box-shadow:0 2px 16px rgba(0,0,0,.12);min-width:160px;}
.map-sidebar-panel{position:absolute;top:12px;right:12px;bottom:16px;z-index:1000;background:rgba(255,255,255,.97);backdrop-filter:blur(10px);border-radius:var(--radius-xl);box-shadow:0 2px 16px rgba(0,0,0,.12);width:280px;display:flex;flex-direction:column;overflow:hidden;}
</style>
</head><body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout"><main class="dashboard-main">
<%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
<div class="dashboard-content">
<div id="mapWrap">
  <!-- Map Topbar -->
  <div class="map-topbar">
    <div style="font-size:0.875rem;font-weight:700;color:#1E4D7B;white-space:nowrap;">&#128506; Live Issue Map</div>
    <select id="statusFilter" class="form-control" style="width:auto;font-size:0.8rem;" onchange="applyFilter()">
      <option value="">All Status</option><option value="PENDING">Pending</option>
      <option value="IN_PROGRESS">In Progress</option><option value="RESOLVED">Resolved</option><option value="ESCALATED">Escalated</option>
    </select>
    <select id="catFilter" class="form-control" style="width:auto;font-size:0.8rem;" onchange="applyFilter()">
      <option value="">All Categories</option><option value="ROAD_DAMAGE">Road Damage</option>
      <option value="GARBAGE">Garbage</option><option value="STREET_LIGHT">Street Light</option>
      <option value="WATER_LEAKAGE">Water Leakage</option><option value="DRAINAGE">Drainage</option>
    </select>
    <button class="btn btn-ghost btn-sm" onclick="resetFilters()">Reset</button>
    <span style="font-size:0.78rem;color:var(--gray-400);margin-left:auto;" id="mapCount">10 complaints</span>
  </div>

  <!-- Leaflet Map -->
  <div id="mainMap"></div>

  <!-- Legend -->
  <div class="map-legend">
    <div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:8px;">Legend</div>
    <div style="display:flex;flex-direction:column;gap:5px;font-size:0.78rem;">
      <div style="display:flex;align-items:center;gap:7px;"><div style="width:10px;height:10px;border-radius:50%;background:#EF4444;"></div>Pending</div>
      <div style="display:flex;align-items:center;gap:7px;"><div style="width:10px;height:10px;border-radius:50%;background:#8B5CF6;"></div>In Progress</div>
      <div style="display:flex;align-items:center;gap:7px;"><div style="width:10px;height:10px;border-radius:50%;background:#10B981;"></div>Resolved</div>
      <div style="display:flex;align-items:center;gap:7px;"><div style="width:10px;height:10px;border-radius:50%;background:#991B1B;"></div>Escalated</div>
    </div>
  </div>

  <!-- Side Panel -->
  <div class="map-sidebar-panel">
    <div style="padding:12px 14px;border-bottom:1px solid var(--gray-100);font-size:0.78rem;font-weight:700;color:var(--gray-400);text-transform:uppercase;">Complaints</div>
    <div style="flex:1;overflow-y:auto;" id="sideList"></div>
    <div style="padding:10px 12px;border-top:1px solid var(--gray-100);">
      <a href="${pageContext.request.contextPath}/admin/complaints" class="btn btn-primary w-full" style="justify-content:center;font-size:0.82rem;">View All Complaints &#8594;</a>
    </div>
  </div>
</div>
</div></main></div>

<script src="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.js"></script>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
var COMPLAINTS = [
  {id:'CS-2025-1320',lat:12.9352,lng:77.6245,title:'Sewage overflow near hospital',cat:'DRAINAGE',status:'ESCALATED',color:'#991B1B',emoji:'&#128680;',ward:'Keshwapur'},
  {id:'CS-2025-1315',lat:12.9698,lng:77.7500,title:'Large pothole on main road',cat:'ROAD_DAMAGE',status:'PENDING',color:'#EF4444',emoji:'&#128679;',ward:'Saptapur'},
  {id:'CS-2025-1310',lat:12.9120,lng:77.6310,title:'Garbage not collected 4 days',cat:'GARBAGE',status:'PENDING',color:'#EF4444',emoji:'&#128465;',ward:'Gopankoppa'},
  {id:'CS-2025-1301',lat:15.41,lng:77.6412,title:'Large pothole 5th Main Road',cat:'ROAD_DAMAGE',status:'IN_PROGRESS',color:'#8B5CF6',emoji:'&#128679;',ward:'Vidyanagar'},
  {id:'CS-2025-1295',lat:12.9450,lng:77.5750,title:'Water pipe burst',cat:'WATER_LEAKAGE',status:'ESCALATED',color:'#991B1B',emoji:'&#128167;',ward:'Dajiban Peth'},
  {id:'CS-2025-1290',lat:13.0298,lng:75.0763,title:'Water pipe leakage',cat:'WATER_LEAKAGE',status:'IN_PROGRESS',color:'#8B5CF6',emoji:'&#128167;',ward:'Mantur Road'},
  {id:'CS-2025-1280',lat:12.9082,lng:77.6476,title:'Street light out near school',cat:'STREET_LIGHT',status:'PENDING',color:'#EF4444',emoji:'&#128161;',ward:'Gopankoppa'},
  {id:'CS-2025-1270',lat:13.0550,lng:75.0750,title:'Broken footpath tiles',cat:'ROAD_DAMAGE',status:'IN_PROGRESS',color:'#8B5CF6',emoji:'&#127959;',ward:'Mantur Road'},
  {id:'CS-2025-1260',lat:13.0210,lng:77.5690,title:'Garbage dump overflowing',cat:'GARBAGE',status:'RESOLVED',color:'#10B981',emoji:'&#128465;',ward:'Hebballi'},
  {id:'CS-2025-1250',lat:12.9279,lng:77.5610,title:'Drain blocked near park',cat:'DRAINAGE',status:'RESOLVED',color:'#10B981',emoji:'&#128704;',ward:'Navalur'}
];

var map, markers = [], visible = COMPLAINTS.slice();

function initMap() {
  map = L.map('mainMap', {zoomControl:true}).setView([15.41,75.07],12);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{attribution:'&copy; <a href="https://openstreetmap.org">OSM</a>'}).addTo(map);
  addMarkers(COMPLAINTS);
  renderSideList(COMPLAINTS);
}

function addMarkers(list) {
  markers.forEach(function(m){ map.removeLayer(m); });
  markers = [];
  list.forEach(function(c) {
    var icon = L.divIcon({
      html: '<div style="width:28px;height:28px;background:' + c.color + ';border-radius:50%;border:2.5px solid #fff;display:flex;align-items:center;justify-content:center;font-size:0.72rem;box-shadow:0 2px 8px rgba(0,0,0,.25);">' + c.emoji + '</div>',
      iconSize:[28,28],iconAnchor:[14,14],className:''
    });
    var m = L.marker([c.lat,c.lng],{icon:icon}).addTo(map);
    m.bindPopup(
      '<div style="font-family:Inter,sans-serif;min-width:200px;">' +
      '<div style="font-weight:700;font-size:0.875rem;margin-bottom:4px;">' + c.emoji + ' ' + c.title + '</div>' +
      '<div style="font-size:0.72rem;color:#6B7280;margin-bottom:6px;">&#128205; ' + c.ward + ' &middot; ' + c.id + '</div>' +
      '<span style="padding:2px 8px;background:' + c.color + '20;color:' + c.color + ';border-radius:999px;font-size:0.68rem;font-weight:600;">' + c.status.replace('_',' ') + '</span>' +
      '<br><br><a href="${pageContext.request.contextPath}/admin/complaints" style="color:#3B82F6;font-size:0.75rem;font-weight:600;">Manage &#8594;</a>' +
      '</div>',
      {closeButton:false}
    );
    markers.push(m);
  });
  document.getElementById('mapCount').textContent = list.length + ' complaint' + (list.length !== 1 ? 's' : '');
}

function renderSideList(list) {
  document.getElementById('sideList').innerHTML = list.map(function(c) {
    return '<div style="display:flex;align-items:center;gap:8px;padding:10px 12px;border-bottom:1px solid var(--gray-100);cursor:pointer;transition:background .1s;" onclick="flyTo(' + c.lat + ',' + c.lng + ')" onmouseover="this.style.background=\'var(--gray-50)\'" onmouseout="this.style.background=\'\'">' +
      '<div style="width:8px;height:8px;border-radius:50%;background:' + c.color + ';flex-shrink:0;"></div>' +
      '<div style="flex:1;min-width:0;">' +
        '<div style="font-size:0.78rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">' + c.title + '</div>' +
        '<div style="font-size:0.65rem;color:var(--gray-400);">&#128205; ' + c.ward + ' &middot; ' + c.id + '</div>' +
      '</div>' +
    '</div>';
  }).join('');
}

function flyTo(lat, lng) {
  map.flyTo([lat, lng], 16, {duration:1.2});
}

function applyFilter() {
  var sf = document.getElementById('statusFilter').value;
  var cf = document.getElementById('catFilter').value;
  visible = COMPLAINTS.filter(function(c) {
    return (!sf || c.status === sf) && (!cf || c.cat === cf);
  });
  addMarkers(visible);
  renderSideList(visible);
}

function resetFilters() {
  document.getElementById('statusFilter').value = '';
  document.getElementById('catFilter').value = '';
  addMarkers(COMPLAINTS);
  renderSideList(COMPLAINTS);
}

window.addEventListener('load', initMap);
</script>
</body></html>
