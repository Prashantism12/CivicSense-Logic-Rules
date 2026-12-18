<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Public Issue Map — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.css">
  <style>
    body { margin:0; }
    .map-page { display:flex; height:100vh; flex-direction:column; }
    .map-topbar { height:56px; background:white; border-bottom:1px solid var(--gray-200); display:flex; align-items:center; padding:0 20px; gap:16px; z-index:100; flex-shrink:0; box-shadow:var(--shadow-sm); }
    #fullMap { flex:1; }
    .map-sidebar { position:absolute; top:56px; left:0; bottom:0; width:320px; background:white; border-right:1px solid var(--gray-200); overflow-y:auto; z-index:50; box-shadow:var(--shadow-md); }
    .complaint-list-item { padding:14px 16px; border-bottom:1px solid var(--gray-100); cursor:pointer; transition:var(--transition-fast); }
    .complaint-list-item:hover { background:var(--civic-blue-50); }
    .map-filters { padding:12px 16px; border-bottom:1px solid var(--gray-200); background:var(--gray-50); }
    .map-stats { display:grid; grid-template-columns:repeat(4,1fr); gap:8px; padding:10px 16px; border-bottom:1px solid var(--gray-200); background:white; }
    .map-stat { text-align:center; }
    .map-stat-val { font-size:1.1rem; font-weight:800; color:var(--gray-900); font-family:var(--font-data); }
    .map-stat-lbl { font-size:0.65rem; color:var(--gray-400); text-transform:uppercase; letter-spacing:0.05em; }
    .map-container-wrapper { position:relative; flex:1; display:flex; }
    .toggle-sidebar-btn { position:absolute; top:10px; left:10px; z-index:60; background:white; border:1px solid var(--gray-200); border-radius:var(--radius-md); padding:6px 10px; font-size:0.8rem; cursor:pointer; box-shadow:var(--shadow-sm); }
    @media(max-width:768px) { .map-sidebar { display:none; } #fullMap { width:100%; } }
  </style>
</head>
<body>

<div class="map-page">
  <!-- Top bar -->
  <div class="map-topbar">
    <a href="${pageContext.request.contextPath}/" class="topbar-brand">
      <svg width="28" height="28" viewBox="0 0 40 40" fill="none"><rect width="40" height="40" rx="8" fill="#1E4D7B"/><path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="#3B82F6"/><path d="M20 12L25 16.5V22C25 25 22.8 27.5 20 28.5C17.2 27.5 15 25 15 22V16.5L20 12Z" fill="white" opacity="0.9"/><circle cx="20" cy="21" r="3" fill="#F59E0B"/></svg>
      <span class="brand-name">CivicSense</span>
    </a>
    <span style="font-size:0.85rem;font-weight:600;color:var(--gray-600);">Live Public Issue Map — Hubballi-Dharwad</span>
    <div style="flex:1;"></div>

    <!-- Filter chips -->
    <div style="display:flex;gap:6px;flex-wrap:wrap;">
      <button class="filter-chip active" onclick="mapFilter('all',this)">All</button>
      <button class="filter-chip" onclick="mapFilter('pending',this)" style="border-color:#EF4444;color:#EF4444;">🔴 Pending</button>
      <button class="filter-chip" onclick="mapFilter('inprogress',this)" style="border-color:#8B5CF6;color:#8B5CF6;">🟣 Active</button>
      <button class="filter-chip" onclick="mapFilter('resolved',this)" style="border-color:#10B981;color:#10B981;">🟢 Resolved</button>
    </div>

    <!-- Category filter -->
    <select class="form-control" style="width:auto;font-size:0.8rem;padding:6px 10px;" onchange="filterByCategory(this.value)">
      <option value="">All Categories</option>
      <option value="ROAD_DAMAGE">🚧 Road Damage</option>
      <option value="GARBAGE">🗑️ Garbage</option>
      <option value="STREET_LIGHT">💡 Street Light</option>
      <option value="WATER_LEAKAGE">💧 Water</option>
      <option value="DRAINAGE">🚰 Drainage</option>
      <option value="SANITATION">🧹 Sanitation</option>
    </select>

    <button class="theme-toggle"><span aria-hidden="true">&#127769;</span></button>
    <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm">Sign In</a>
    <a href="${pageContext.request.contextPath}/citizen/report" class="btn btn-amber btn-sm">+ Report Issue</a>
  </div>

  <!-- Map area -->
  <div class="map-container-wrapper">
    <!-- Sidebar -->
    <div class="map-sidebar" id="mapSidebar">
      <div class="map-stats">
        <div class="map-stat"><div class="map-stat-val" data-count="1247">0</div><div class="map-stat-lbl">Total</div></div>
        <div class="map-stat"><div class="map-stat-val" style="color:#EF4444;" data-count="186">0</div><div class="map-stat-lbl">Pending</div></div>
        <div class="map-stat"><div class="map-stat-val" style="color:#8B5CF6;" data-count="82">0</div><div class="map-stat-lbl">Active</div></div>
        <div class="map-stat"><div class="map-stat-val" style="color:#10B981;" data-count="979">0</div><div class="map-stat-lbl">Resolved</div></div>
      </div>
      <div class="map-filters">
        <div class="search-bar" style="width:100%;">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
          <input type="text" placeholder="Search complaints..." style="width:100%;" id="sidebarSearch" oninput="searchSidebar(this.value)">
        </div>
      </div>
      <div id="complaintList">
        <!-- dynamically populated -->
      </div>
    </div>

    <!-- Map -->
    <button class="toggle-sidebar-btn" onclick="toggleSidebar()">☰ List</button>
    <div id="fullMap"></div>
  </div>
</div>

<!-- Complaint popup modal -->
<div class="modal-overlay" id="complaintPopup">
  <div class="modal" style="max-width:480px;">
    <div class="modal-header">
      <h4 class="modal-title" id="popupId">CS-2025-XXXX</h4>
      <button class="modal-close" onclick="CivicSense.Modal.close('complaintPopup')">✕</button>
    </div>
    <div class="modal-body" id="popupBody"></div>
    <div class="modal-footer">
      <button class="btn btn-ghost" onclick="CivicSense.Modal.close('complaintPopup')">Close</button>
      <a href="#" class="btn btn-primary" id="popupViewBtn">View Details</a>
    </div>
  </div>
</div>

<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script src="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.js"></script>
<script>
// Extended complaint data for public map
const mapComplaints = [
  { id:'CS-2025-1301', lat:15.41, lng:75.07, cat:'Road Damage', status:'pending',    ward:'Vidyanagar',   date:'18 Jun',  severity:'HIGH' },
  { id:'CS-2025-1298', lat:12.9352, lng:77.6245, cat:'Garbage',     status:'inprogress', ward:'Keshwapur',  date:'17 Jun',  severity:'MEDIUM' },
  { id:'CS-2025-1295', lat:12.9698, lng:77.7500, cat:'Street Light', status:'assigned',  ward:'Saptapur',   date:'17 Jun',  severity:'HIGH' },
  { id:'CS-2025-1290', lat:13.0297, lng:77.5847, cat:'Water Leak',  status:'pending',    ward:'Mantur Road',    date:'15 Jun',  severity:'EMERGENCY' },
  { id:'CS-2025-1280', lat:12.9120, lng:77.6446, cat:'Drainage',    status:'resolved',   ward:'Gopankoppa',   date:'14 Jun',  severity:'MEDIUM' },
  { id:'CS-2025-1270', lat:12.9141, lng:77.5832, cat:'Pothole',     status:'inprogress', ward:'Anand Nagar',     date:'13 Jun',  severity:'HIGH' },
  { id:'CS-2025-1260', lat:12.9850, lng:77.5533, cat:'Garbage',     status:'pending',    ward:'Dajiban Peth',  date:'12 Jun',  severity:'MEDIUM' },
  { id:'CS-2025-1250', lat:12.9556, lng:77.7000, cat:'Road',        status:'resolved',   ward:'Tarihal', date:'11 Jun',  severity:'LOW' },
  { id:'CS-2025-1240', lat:13.0012, lng:75.0765, cat:'Water',       status:'pending',    ward:'Hebballi',       date:'10 Jun',  severity:'HIGH' },
  { id:'CS-2025-1230', lat:12.9259, lng:77.6762, cat:'Street Light',status:'inprogress', ward:'Saidapur',   date:'9 Jun',   severity:'MEDIUM' },
  { id:'CS-2025-1220', lat:12.9400, lng:77.5700, cat:'Sanitation',  status:'resolved',   ward:'Navalur',    date:'8 Jun',   severity:'MEDIUM' },
  { id:'CS-2025-1210', lat:13.0100, lng:77.6500, cat:'Road',        status:'pending',    ward:'Hebballi',       date:'7 Jun',   severity:'HIGH' },
];

const colors = { pending:'#EF4444', inprogress:'#8B5CF6', assigned:'#F59E0B', resolved:'#10B981' };
let leafletMap, allMarkers = [];

window.addEventListener('load', () => {
  leafletMap = L.map('fullMap').setView([15.41, 75.07], 12);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { attribution:'© OpenStreetMap', maxZoom:18 }).addTo(leafletMap);

  mapComplaints.forEach(c => addMarker(c));
  renderSidebar(mapComplaints);

  // Animate counters
  CivicSense.Counter = CivicSense.Counter || {};
  document.querySelectorAll('[data-count]').forEach(el => {
    let start = 0;
    const target = parseInt(el.dataset.count);
    const step = target / 60;
    const interval = setInterval(() => {
      start = Math.min(start + step, target);
      el.textContent = Math.floor(start).toLocaleString();
      if (start >= target) clearInterval(interval);
    }, 16);
  });
});

function addMarker(c) {
  const color = colors[c.status] || '#6B7280';
  const icon = L.divIcon({
    html: '<div style="background:' + (color) + ';width:14px;height:14px;border-radius:50%;border:2px solid white;box-shadow:0 2px 6px rgba(0,0,0,0.25);"></div>',
    iconSize:[14,14], iconAnchor:[7,7], className:''
  });
  const marker = L.marker([c.lat, c.lng], { icon }).addTo(leafletMap);
  marker._data = c;
  marker.on('click', () => showComplaintPopup(c));
  allMarkers.push({ marker, data:c });
}

function showComplaintPopup(c) {
  document.getElementById('popupId').textContent = c.id;
  document.getElementById('popupViewBtn').href = '${pageContext.request.contextPath}/public/track?id=' + c.id;
  document.getElementById('popupBody').innerHTML = '<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:16px;"> <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Category</div><div style="font-size:0.875rem;font-weight:600;">' + (c.cat) + '</div></div> <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Status</div><span class="badge badge-' + (c.status) + '">' + (c.status.replace('inprogress','In Progress')) + '</span></div> <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Ward</div><div style="font-size:0.875rem;">' + (c.ward) + '</div></div> <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Priority</div><span class="priority-badge ' + (c.severity.toLowerCase()) + '">' + (c.severity) + '</span></div> <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Filed</div><div style="font-size:0.875rem;">' + (c.date) + ' 2025</div></div> </div>';
  CivicSense.Modal.open('complaintPopup');
}

function renderSidebar(data) {
  document.getElementById('complaintList').innerHTML = data.map(function(c) { return '<div class="complaint-list-item" onclick="focusMarker(c.id)"> <div style="display:flex;justify-content:space-between;margin-bottom:4px;"> <span style="font-family:var(--font-data);font-size:0.72rem;font-weight:700;color:var(--civic-blue-600);">' + (c.id) + '</span> <span class="badge badge-' + (c.status) + '" style="font-size:0.6rem;">' + (c.status) + '</span> </div> <div style="font-size:0.82rem;font-weight:600;">' + (c.cat) + '</div> <div style="font-size:0.72rem;color:var(--gray-400);">📍 ' + (c.ward) + ' · ' + (c.date) + '</div> </div>'; }).join('');
}

function focusMarker(id) {
  const found = allMarkers.find(m => m.data.id === id);
  if (found) {
    leafletMap.setView([found.data.lat, found.data.lng], 15);
    showComplaintPopup(found.data);
  }
}

let currentFilter = 'all', currentCategory = '';

function mapFilter(status, btn) {
  document.querySelectorAll('.filter-chip').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
  currentFilter = status;
  applyFilters();
}

function filterByCategory(cat) {
  currentCategory = cat;
  applyFilters();
}

function applyFilters() {
  const filtered = mapComplaints.filter(c => {
    const statusOk  = currentFilter === 'all' || c.status === currentFilter;
    const catOk     = !currentCategory || c.cat.toUpperCase().replace(' ','_').includes(currentCategory.split('_')[0]);
    return statusOk && catOk;
  });
  allMarkers.forEach(m => {
    const show = filtered.some(c => c.id === m.data.id);
    if (show) leafletMap.addLayer(m.marker);
    else leafletMap.removeLayer(m.marker);
  });
  renderSidebar(filtered);
}

function searchSidebar(q) {
  const term = q.toLowerCase();
  const filtered = mapComplaints.filter(c => c.id.toLowerCase().includes(term) || c.cat.toLowerCase().includes(term) || c.ward.toLowerCase().includes(term));
  renderSidebar(filtered);
}

function toggleSidebar() {
  const sb = document.getElementById('mapSidebar');
  sb.style.display = sb.style.display === 'none' ? '' : 'none';
}
</script>
</body>
</html>
