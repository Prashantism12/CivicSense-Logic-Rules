<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Report Issue — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.css">
</head>
<body>

<%@ include file="/WEB-INF/includes/sidebar.jsp" %>

<div class="dashboard-layout">
  <main class="dashboard-main">

    <%@ include file="/WEB-INF/includes/topbar.jsp" %>

    <div class="dashboard-content">
      <div class="page-header">
        <div>
          <h1 class="page-title">Report a Civic Issue</h1>
          <p class="page-subtitle">Describe the problem and our team will get it resolved.</p>
        </div>
      </div>

      <!-- Duplicate Warning Banner (shown via JS if duplicate found) -->
      <div id="duplicateWarning" class="alert alert-warning" style="display:none;margin-bottom:20px;">
        <span>⚠️</span>
        <div>
          <strong>Similar complaint found nearby!</strong>
          <span id="duplicateDetails"></span>
          <button class="btn btn-sm btn-amber" style="margin-left:12px;" onclick="supportExisting()">Support Existing Complaint</button>
          <button class="btn btn-sm btn-ghost" style="margin-left:6px;" onclick="hideDuplicate()">File New Anyway</button>
        </div>
      </div>

      <form id="reportForm" action="${pageContext.request.contextPath}/citizen/report" method="POST" enctype="multipart/form-data" novalidate>

        <div class="report-layout">

          <!-- ── LEFT: Form ── -->
          <div class="report-form-card">

            <!-- Section 1: Category -->
            <div class="report-section">
              <div class="report-section-title">
                <div class="report-section-num">1</div>
                Select Issue Category
              </div>
              <div class="category-grid">
                <label class="cat-option" onclick="selectCategory('ROAD_DAMAGE','road','🚧')">
                  <input type="radio" name="category" value="ROAD_DAMAGE" style="display:none;" required>
                  <span class="cat-opt-icon">🚧</span>
                  <span class="cat-opt-name">Road Damage</span>
                </label>
                <label class="cat-option" onclick="selectCategory('GARBAGE','garbage','🗑️')">
                  <input type="radio" name="category" value="GARBAGE" style="display:none;">
                  <span class="cat-opt-icon">🗑️</span>
                  <span class="cat-opt-name">Garbage</span>
                </label>
                <label class="cat-option" onclick="selectCategory('STREET_LIGHT','light','💡')">
                  <input type="radio" name="category" value="STREET_LIGHT" style="display:none;">
                  <span class="cat-opt-icon">💡</span>
                  <span class="cat-opt-name">Street Light</span>
                </label>
                <label class="cat-option" onclick="selectCategory('WATER_LEAKAGE','water','💧')">
                  <input type="radio" name="category" value="WATER_LEAKAGE" style="display:none;">
                  <span class="cat-opt-icon">💧</span>
                  <span class="cat-opt-name">Water Leak</span>
                </label>
                <label class="cat-option" onclick="selectCategory('DRAINAGE','drainage','🚰')">
                  <input type="radio" name="category" value="DRAINAGE" style="display:none;">
                  <span class="cat-opt-icon">🚰</span>
                  <span class="cat-opt-name">Drainage</span>
                </label>
                <label class="cat-option" onclick="selectCategory('PUBLIC_PROPERTY','other','🏗️')">
                  <input type="radio" name="category" value="PUBLIC_PROPERTY" style="display:none;">
                  <span class="cat-opt-icon">🏗️</span>
                  <span class="cat-opt-name">Public Property</span>
                </label>
                <label class="cat-option" onclick="selectCategory('SANITATION','other','🧹')">
                  <input type="radio" name="category" value="SANITATION" style="display:none;">
                  <span class="cat-opt-icon">🧹</span>
                  <span class="cat-opt-name">Sanitation</span>
                </label>
                <label class="cat-option" onclick="selectCategory('OTHERS','other','📋')">
                  <input type="radio" name="category" value="OTHERS" style="display:none;">
                  <span class="cat-opt-icon">📋</span>
                  <span class="cat-opt-name">Others</span>
                </label>
              </div>
              <div id="categoryError" class="form-error" style="display:none;margin-top:8px;">Please select a category.</div>
            </div>

            <!-- Section 2: Issue Details -->
            <div class="report-section">
              <div class="report-section-title">
                <div class="report-section-num">2</div>
                Issue Details
              </div>

              <div class="form-group" style="margin-bottom:16px;">
                <label class="form-label">Issue Title *</label>
                <div class="input-group">
                  <input type="text" name="title" id="issueTitle" class="form-control" placeholder="e.g. Large pothole causing accidents on MG Road" required maxlength="150" oninput="checkDuplicates()">
                </div>
                <div style="display:flex;justify-content:space-between;margin-top:4px;">
                  <span class="form-hint">Be specific — include street name if possible</span>
                  <span class="form-hint" id="titleCount">0/150</span>
                </div>
              </div>

              <div class="form-group" style="margin-bottom:16px;">
                <label class="form-label">Description *</label>
                <textarea name="description" id="issueDesc" class="form-control" rows="4"
                  placeholder="Describe the issue in detail. How severe is it? When did you first notice it? Is it a safety hazard?"
                  required maxlength="1000" oninput="updateDescCount()"></textarea>
                <div style="display:flex;justify-content:space-between;margin-top:4px;">
                  <span class="form-hint">More detail → faster resolution</span>
                  <span class="form-hint" id="descCount">0/1000</span>
                </div>
              </div>

              <div class="form-row">
                <div class="form-group">
                  <label class="form-label">Priority *</label>
                  <select name="priority" class="form-control" required>
                    <option value="">Select priority</option>
                    <option value="LOW">🟢 Low — Minor inconvenience</option>
                    <option value="MEDIUM" selected>🟡 Medium — Needs attention soon</option>
                    <option value="HIGH">🔴 High — Urgent safety issue</option>
                    <option value="EMERGENCY">🚨 Emergency — Immediate action needed</option>
                  </select>
                </div>
                <div class="form-group">
                  <label class="form-label">Severity</label>
                  <select name="severity" class="form-control">
                    <option value="MINOR">Minor</option>
                    <option value="MODERATE" selected>Moderate</option>
                    <option value="SEVERE">Severe</option>
                    <option value="CRITICAL">Critical</option>
                  </select>
                </div>
              </div>
            </div>

            <!-- Section 3: Location -->
            <div class="report-section">
              <div class="report-section-title">
                <div class="report-section-num">3</div>
                Location
                <button type="button" class="btn btn-primary btn-sm" style="margin-left:auto;" onclick="detectLocation()">
                  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M12 8v4l3 3"/></svg>
                  Use My Location
                </button>
              </div>

              <div id="reportMap" style="height:240px;border-radius:var(--radius-lg);margin-bottom:16px;border:1px solid var(--gray-200);"></div>

              <div class="form-row">
                <div class="form-group">
                  <label class="form-label">Latitude</label>
                  <input type="number" name="latitude" id="latitude" class="form-control" placeholder="15.41" step="any" readonly style="background:var(--gray-50);">
                </div>
                <div class="form-group">
                  <label class="form-label">Longitude</label>
                  <input type="number" name="longitude" id="longitude" class="form-control" placeholder="75.07" step="any" readonly style="background:var(--gray-50);">
                </div>
              </div>

              <div class="form-group" style="margin-bottom:12px;">
                <label class="form-label">Address / Location Description *</label>
                <div class="input-group">
                  <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17.657 16.657L13.414 20.9a2 2 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/><circle cx="12" cy="11" r="3"/></svg>
                  <input type="text" name="location" id="locationInput" class="form-control" placeholder="e.g. 5th Main Road, Vidyanagar, near HDFC Bank" required>
                </div>
              </div>

              <div class="form-row">
                <div class="form-group">
                  <label class="form-label">Ward *</label>
                  <select name="ward" id="wardSel" class="form-control" required onchange="onWardChange(this)">
                    <option value="">Select Ward</option>
                    <optgroup label="Dharwad">
                      <c:forEach var="w" items="${hdmcWards}"><c:if test="${w.city == 'Dharwad'}"><option value="${w.label}" data-zone="${w.zone}" data-lat="${w.lat}" data-lng="${w.lng}" ${sessionScope.user.ward == w.label ? 'selected' : ''}>Ward ${w.number} – ${w.locality}</option></c:if></c:forEach>
                    </optgroup>
                    <optgroup label="Hubballi">
                      <c:forEach var="w" items="${hdmcWards}"><c:if test="${w.city == 'Hubballi'}"><option value="${w.label}" data-zone="${w.zone}" data-lat="${w.lat}" data-lng="${w.lng}" ${sessionScope.user.ward == w.label ? 'selected' : ''}>Ward ${w.number} – ${w.locality}</option></c:if></c:forEach>
                    </optgroup>
                  </select>
                </div>
                <div class="form-group">
                  <label class="form-label">Zone</label>
                  <input type="text" id="zoneShow" class="form-control" readonly placeholder="Filled from ward" style="background:var(--gray-50);">
                </div>
              </div>
              </div>
            </div>

            <!-- Section 4: Photo Upload -->
            <div class="report-section">
              <div class="report-section-title">
                <div class="report-section-num">4</div>
                Upload Photos
                <span style="margin-left:auto;font-size:0.75rem;font-weight:400;color:var(--gray-400);">Max 5 photos · 5MB each</span>
              </div>

              <div class="upload-zone" id="uploadZone" onclick="document.getElementById('photoInput').click()">
                <input type="file" name="photos" id="photoInput" accept="image/jpeg,image/png,image/webp,image/heic,image/heif" multiple style="display:none;" onchange="handlePhotoUpload(this)">
                <div class="upload-icon" id="uploadIcon">📸</div>
                <div class="upload-text">
                  <strong>Click to upload</strong> or drag and drop<br>
                  JPEG, PNG — reference photo is checked for validity
                </div>
              </div>

              <!-- AI Validation Status -->
              <div id="aiValidation" style="display:none;margin-top:12px;">
                <div class="alert" id="aiResult" style="margin-bottom:0;">
                  <span id="aiIcon">⏳</span>
                  <span id="aiMessage">Validating image...</span>
                </div>
              </div>

              <div class="preview-grid" id="previewGrid"></div>
            </div>

            <!-- Submit -->
            <div class="report-section" style="background:var(--gray-50);">
              <div style="display:flex;align-items:center;gap:12px;">
                <div style="flex:1;">
                  <div style="font-size:0.8rem;font-weight:600;margin-bottom:2px;">Ready to submit?</div>
                  <div style="font-size:0.75rem;color:var(--gray-400);">Our team will review and assign an officer within 24 hours.</div>
                </div>
                <button type="button" class="btn btn-ghost btn-sm" onclick="saveDraft()">Save Draft</button>
                <button type="submit" class="btn btn-primary btn-lg" id="submitBtn">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 2L11 13M22 2l-7 20-4-9-9-4 20-7z"/></svg>
                  Submit Report
                </button>
              </div>
            </div>
          </div>

          <!-- ── RIGHT: Sidebar Info ── -->
          <div style="display:flex;flex-direction:column;gap:20px;">

            <!-- AI Chatbot Quick Report -->
            <div class="card" style="background:linear-gradient(135deg,var(--civic-blue-800),var(--civic-blue-700));border:none;">
              <div class="card-body" style="padding:20px;">
                <div style="display:flex;align-items:center;gap:10px;margin-bottom:12px;">
                  <div style="font-size:1.4rem;">🤖</div>
                  <div>
                    <div style="font-size:0.9rem;font-weight:700;color:white;">CivicBot</div>
                    <div style="font-size:0.72rem;color:rgba(255,255,255,0.5);">AI-Assisted Reporting</div>
                  </div>
                </div>
                <p style="font-size:0.82rem;color:rgba(255,255,255,0.7);margin-bottom:14px;">Describe the problem in plain text and I'll fill the form for you.</p>
                <textarea id="botInput" class="form-control" rows="3" placeholder="e.g. There's a large pothole near the traffic signal on 100 Feet Road..." style="background:rgba(255,255,255,0.1);border-color:rgba(255,255,255,0.15);color:white;"></textarea>
                <button type="button" class="btn btn-amber w-full" style="margin-top:10px;justify-content:center;" onclick="autofillFromBot()">
                  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 3l14 9-14 9V3z"/></svg>
                  Auto-Fill Form
                </button>
              </div>
            </div>

            <!-- Tips -->
            <div class="card">
              <div class="card-header"><h4 style="font-size:0.875rem;font-weight:700;">Tips for a Good Report</h4></div>
              <div class="card-body" style="padding:16px;">
                <div class="tip-item">
                  <span class="tip-num">📸</span>
                  <span class="tip-text">Upload clear, well-lit photos of the actual issue</span>
                </div>
                <div class="tip-item">
                  <span class="tip-num">📍</span>
                  <span class="tip-text">Use GPS for precise location — tap "Use My Location"</span>
                </div>
                <div class="tip-item">
                  <span class="tip-num">📝</span>
                  <span class="tip-text">Mention any road/landmark name in the description</span>
                </div>
                <div class="tip-item">
                  <span class="tip-num">⚡</span>
                  <span class="tip-text">Set correct priority — Emergency = immediate danger only</span>
                </div>
                <div class="tip-item">
                  <span class="tip-num">🔁</span>
                  <span class="tip-text">Check for similar nearby reports before submitting</span>
                </div>
              </div>
            </div>

            <!-- Nearby Reports Widget -->
            <div class="card">
              <div class="card-header flex justify-between items-center">
                <h4 style="font-size:0.875rem;font-weight:700;">Nearby Open Issues</h4>
                <span class="badge badge-pending" style="font-size:0.65rem;" id="nearbyCount">Loading...</span>
              </div>
              <div class="card-body" style="padding:0;" id="nearbyList">
                <div style="padding:16px;text-align:center;color:var(--gray-400);font-size:0.8rem;">
                  Enable location to see nearby reports
                </div>
              </div>
            </div>

            <!-- Department Info -->
            <div class="card" id="deptInfo" style="display:none;">
              <div class="card-body" style="padding:16px;">
                <div style="font-size:0.75rem;font-weight:600;text-transform:uppercase;letter-spacing:0.06em;color:var(--gray-400);margin-bottom:10px;">Will be routed to</div>
                <div id="deptName" style="font-weight:700;font-size:0.95rem;color:var(--gray-900);margin-bottom:4px;"></div>
                <div id="deptDetails" style="font-size:0.8rem;color:var(--gray-500);"></div>
                <div style="margin-top:10px;padding-top:10px;border-top:1px solid var(--gray-100);">
                  <div style="font-size:0.75rem;color:var(--gray-400);">Expected SLA</div>
                  <div id="deptSLA" style="font-size:0.9rem;font-weight:700;color:var(--civic-blue-600);"></div>
                </div>
              </div>
            </div>

          </div>
        </div>

      </form>
    </div>
  </main>
</div>

<div class="toast-container"></div>

<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script src="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.js"></script>
<script>
// Map setup
let map, marker;
const defaultLat = 15.41, defaultLng = 75.07;   // Hubballi-Dharwad


function onWardChange(sel) {
  var o = sel.options[sel.selectedIndex];
  document.getElementById('zoneShow').value = o && o.dataset.zone ? o.dataset.zone : '';
  var lat = document.getElementById('latitude');
  if (o && o.dataset.lat && lat && !lat.value && typeof map !== 'undefined' && map) map.setView([parseFloat(o.dataset.lat), parseFloat(o.dataset.lng)], 15);
}
window.addEventListener('load', function () { var w = document.getElementById('wardSel'); if (w) onWardChange(w); });

function reverseGeocode(lat, lng) {
  // Reverse geocode using Nominatim
  fetch('https://nominatim.openstreetmap.org/reverse?format=json&lat=' + lat + '&lon=' + lng)
    .then(r => r.json())
    .then(data => {
      if (data && data.display_name) {
        document.getElementById('locationInput').value = data.display_name;
      }
    }).catch(() => {
      document.getElementById('locationInput').value = 'Lat: ' + lat.toFixed(4) + ', Lng: ' + lng.toFixed(4);
    });
}

function initMap() {
  map = L.map('reportMap').setView([defaultLat, defaultLng], 13);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '© OpenStreetMap', maxZoom: 18
  }).addTo(map);

  const icon = L.divIcon({
    html: '<div style="background:#EF4444;width:20px;height:20px;border-radius:50%;border:3px solid white;box-shadow:0 2px 8px rgba(0,0,0,0.3);"></div>',
    iconSize: [20,20], iconAnchor: [10,10]
  });

  marker = L.marker([defaultLat, defaultLng], { draggable: true, icon }).addTo(map);
  marker.on('dragend', e => {
    const pos = e.target.getLatLng();
    updateCoords(pos.lat, pos.lng);
    reverseGeocode(pos.lat, pos.lng);
  });

  map.on('click', e => {
    marker.setLatLng(e.latlng);
    updateCoords(e.latlng.lat, e.latlng.lng);
    reverseGeocode(e.latlng.lat, e.latlng.lng);
  });

  // Pre-select category from URL param
  const cat = new URLSearchParams(window.location.search).get('category');
  if (cat) {
    const radio = document.querySelector('input[value="' + (cat) + '"]');
    if (radio) radio.closest('.cat-option').click();
  }
}

function updateCoords(lat, lng) {
  document.getElementById('latitude').value  = lat.toFixed(7);
  document.getElementById('longitude').value = lng.toFixed(7);
  checkDuplicates();
}

function detectLocation() {
  const btn = event.target.closest('button');
  CivicSense.setLoading(btn, true);
  CivicSense.Geo.getCurrentPosition().then(pos => {
    const {latitude:lat, longitude:lng} = pos.coords;
    map.setView([lat, lng], 16);
    marker.setLatLng([lat, lng]);
    updateCoords(lat, lng);
    reverseGeocode(lat, lng);
    CivicSense.Toast.success('Location detected', 'Map updated with your current location.');
  }).catch(() => {
    CivicSense.Toast.error('Location denied', 'Please allow location access or pin manually on the map.');
  }).finally(() => CivicSense.setLoading(btn, false));
}


// Category selection
const deptMap = {
  ROAD_DAMAGE:    { name: 'Roads Department (HDMC)', detail: 'Handles potholes, road damage & maintenance', sla: '3 working days' },
  GARBAGE:        { name: 'Solid Waste Management', detail: 'Manages garbage collection & disposal', sla: '24 hours' },
  STREET_LIGHT:   { name: 'Street Lighting Dept (HESCOM)', detail: 'Maintains all public street lights', sla: '48 hours' },
  WATER_LEAKAGE:  { name: 'HDMC Water Supply', detail: 'Handles water supply & pipeline issues', sla: '24 hours' },
  DRAINAGE:       { name: 'Drainage Department', detail: 'Storm water drains & sewage', sla: '48 hours' },
  PUBLIC_PROPERTY:{ name: 'Public Works Dept', detail: 'Manages public infrastructure', sla: '5 working days' },
  SANITATION:     { name: 'Public Health Department', detail: 'Sanitation & hygiene', sla: '24 hours' },
  OTHERS:         { name: 'General Department', detail: 'Categorized on review', sla: '3 working days' },
};

function selectCategory(val, cls, icon) {
  document.querySelectorAll('.cat-option').forEach(o => o.classList.remove('selected'));
  // Find the label with this radio value and mark it selected
  const radio = document.querySelector('input[name="category"][value="' + val + '"]');
  if (radio) {
    radio.checked = true;
    radio.closest('.cat-option').classList.add('selected');
  }
  document.getElementById('categoryError').style.display = 'none';
  // Show dept info
  const dept = deptMap[val];
  if (dept) {
    document.getElementById('deptInfo').style.display = 'block';
    document.getElementById('deptName').textContent    = dept.name;
    document.getElementById('deptDetails').textContent = dept.detail;
    document.getElementById('deptSLA').textContent     = '⏱ SLA: ' + dept.sla;
  }
  checkDuplicates();
}

// Duplicate detection
let dupTimeout;
function checkDuplicates() {
  clearTimeout(dupTimeout);
  dupTimeout = setTimeout(async () => {
    const title = document.getElementById('issueTitle').value;
    const lat   = document.getElementById('latitude').value;
    const lng   = document.getElementById('longitude').value;
    if (title.length < 10 || !lat) return;

    try {
      const res = await fetch('${pageContext.request.contextPath}/api/complaints/check-duplicate?title=' + (encodeURIComponent(title)) + '&lat=' + (lat) + '&lng=' + (lng) + '');
      const data = await res.json();
      if (data.isDuplicate) {
        document.getElementById('duplicateWarning').style.display = 'flex';
        document.getElementById('duplicateDetails').textContent   = ' — "' + (data.existingTitle) + '" was filed ' + (data.daysAgo) + 'd ago, ' + (data.distance) + 'm away. (' + (data.status) + ')';
        window._duplicateId = data.complaintId;
      } else {
        document.getElementById('duplicateWarning').style.display = 'none';
      }
    } catch(e) {}
  }, 800);
}

function supportExisting() {
  if (window._duplicateId) {
    window.location.href = '${pageContext.request.contextPath}/citizen/complaint/' + (window._duplicateId) + '?action=support';
  }
}
function hideDuplicate() { document.getElementById('duplicateWarning').style.display = 'none'; }

// Photo upload with AI validation simulation
function handlePhotoUpload(input) {
  const files = Array.from(input.files);
  if (files.length + document.querySelectorAll('.preview-item').length > 5) {
    CivicSense.Toast.warning('Too many files', 'Maximum 5 photos allowed.');
    return;
  }
  files.forEach(file => {
    if (!file.type.startsWith('image/')) return CivicSense.Toast.error('Invalid file', 'Only images allowed.');
    if (file.size > 5*1024*1024) return CivicSense.Toast.error('Too large', 'Max 5MB per image.');
    const reader = new FileReader();
    reader.onload = e => addPreview(e.target.result, file.name);
    reader.readAsDataURL(file);
    validateImageAI(file);
  });
}

function addPreview(src, name) {
  const grid = document.getElementById('previewGrid');
  const item = document.createElement('div');
  item.className = 'preview-item';
  item.innerHTML = '<img src="' + (src) + '" alt="' + (name) + '"><button type="button" class="preview-remove" onclick="this.parentElement.remove()">✕</button>';
  grid.appendChild(item);
}

function validateImageAI(file) {
    const aiDiv = document.getElementById('aiValidation');
    const icon = document.getElementById('aiIcon');
    const msg = document.getElementById('aiMessage');
    const res = document.getElementById('aiResult');

    aiDiv.style.display = 'block';

    icon.textContent = '🔍';
    msg.textContent = 'Image ready for validation...';
    res.className = 'alert alert-info';

    setTimeout(() => {
        icon.textContent = '✅';
        msg.textContent = 'Image selected successfully. It will be validated when submitted.';
        res.className = 'alert alert-success';

        setTimeout(() => {
            aiDiv.style.display = 'none';
        }, 2500);
    }, 500);
}

// Drag and drop
const zone = document.getElementById('uploadZone');
zone.addEventListener('dragover', e => { e.preventDefault(); zone.classList.add('dragover'); });
zone.addEventListener('dragleave', () => zone.classList.remove('dragover'));
zone.addEventListener('drop', e => {
  e.preventDefault();
  zone.classList.remove('dragover');
  const files = Array.from(e.dataTransfer.files);
  const input = document.getElementById('photoInput');
  // Create DataTransfer to set files on input
  const dt = new DataTransfer();
  files.forEach(f => dt.items.add(f));
  input.files = dt.files;
  handlePhotoUpload(input);
});

// Character counters
document.getElementById('issueTitle').addEventListener('input', function() {
  document.getElementById('titleCount').textContent = this.value.length + '/150';
});
function updateDescCount() {
  const el = document.getElementById('issueDesc');
  document.getElementById('descCount').textContent = el.value.length + '/1000';
}

// CivicBot auto-fill
async function autofillFromBot() {
  const text = document.getElementById('botInput').value.trim();
  if (!text) return CivicSense.Toast.warning('Empty input', 'Describe the issue first.');

  const btn = event.target.closest('button');
  CivicSense.setLoading(btn, true);

  try {
    // Simulate AI extraction (in production: call backend AI service)
    await new Promise(r => setTimeout(r, 1500));
    const analysis = analyzeText(text);
    document.getElementById('issueTitle').value = analysis.title;
    document.getElementById('issueDesc').value  = analysis.description;
    document.querySelector('input[value="' + (analysis.category) + '"]')?.closest('.cat-option')?.click();
    document.querySelector('input[value="' + (analysis.category) + '"]').checked = true;
    CivicSense.Toast.success('Form filled!', 'Review the details and submit.');
  } finally {
    CivicSense.setLoading(btn, false);
  }
}

function analyzeText(text) {
  const lower = text.toLowerCase();
  let category = 'OTHERS', title = text.substring(0, 80);
  if (lower.includes('pothole') || lower.includes('road') || lower.includes('crack')) category = 'ROAD_DAMAGE';
  else if (lower.includes('garbage') || lower.includes('waste') || lower.includes('trash')) category = 'GARBAGE';
  else if (lower.includes('light') || lower.includes('streetlight') || lower.includes('lamp')) category = 'STREET_LIGHT';
  else if (lower.includes('water') || lower.includes('leak') || lower.includes('pipe')) category = 'WATER_LEAKAGE';
  else if (lower.includes('drain') || lower.includes('sewer') || lower.includes('flood')) category = 'DRAINAGE';

  const titles = {
    ROAD_DAMAGE: 'Road damage issue reported',
    GARBAGE: 'Garbage/waste management issue',
    STREET_LIGHT: 'Street light malfunction',
    WATER_LEAKAGE: 'Water leakage/pipeline issue',
    DRAINAGE: 'Drainage/flooding issue',
    OTHERS: 'Civic issue reported'
  };

  return { category, title: titles[category], description: text };
}

// Save draft
function saveDraft() {
  const draft = {
    title: document.getElementById('issueTitle').value,
    description: document.getElementById('issueDesc').value,
    location: document.getElementById('locationInput').value
  };
  localStorage.setItem('civicsense_draft', JSON.stringify(draft));
  CivicSense.Toast.success('Draft Saved', 'Your report has been saved locally.');
}

// Load draft if exists
const draft = localStorage.getItem('civicsense_draft');
if (draft) {
  try {
    const d = JSON.parse(draft);
    if (d.title) document.getElementById('issueTitle').value = d.title;
    if (d.description) document.getElementById('issueDesc').value = d.description;
  } catch(e) {}
}

// Form validation
document.getElementById('reportForm').addEventListener('submit', function(e) {
  e.preventDefault();
  const category = document.querySelector('input[name="category"]:checked');
  if (!category) {
    document.getElementById('categoryError').style.display = 'block';
    document.querySelector('.category-grid').scrollIntoView({ behavior:'smooth' });
    return;
  }
  const title = document.getElementById('issueTitle').value.trim();
  const loc   = document.getElementById('locationInput').value.trim();
  if (!title) return CivicSense.Toast.error('Title required', 'Please enter an issue title.');
  if (!loc)   return CivicSense.Toast.error('Location required', 'Please enter the issue location.');

  const btn = document.getElementById('submitBtn');
  CivicSense.setLoading(btn, true);
  localStorage.removeItem('civicsense_draft');
  this.submit();
});

// Initialize
window.addEventListener('load', () => {
  initMap();
  // Load nearby issues
  CivicSense.Geo.getCurrentPosition().then(pos => {
    loadNearby(pos.coords.latitude, pos.coords.longitude);
    map.setView([pos.coords.latitude, pos.coords.longitude], 14);
    marker.setLatLng([pos.coords.latitude, pos.coords.longitude]);
    updateCoords(pos.coords.latitude, pos.coords.longitude);
    reverseGeocode(pos.coords.latitude, pos.coords.longitude);
  }).catch(() => {});
});

function loadNearby(lat, lng) {
  document.getElementById('nearbyCount').textContent = 'Loading...';
  // In production: fetch from API
  setTimeout(() => {
    document.getElementById('nearbyCount').textContent = '3 nearby';
    document.getElementById('nearbyList').innerHTML =
      '<div style="padding:12px 16px;border-bottom:1px solid var(--gray-100);">' +
        '<div style="font-size:0.8rem;font-weight:600;">CS-2025-1180 · Pothole</div>' +
        '<div style="font-size:0.72rem;color:var(--gray-400);">📍 150m away · Pending</div>' +
      '</div>' +
      '<div style="padding:12px 16px;border-bottom:1px solid var(--gray-100);">' +
        '<div style="font-size:0.8rem;font-weight:600;">CS-2025-1145 · Garbage</div>' +
        '<div style="font-size:0.72rem;color:var(--gray-400);">📍 320m away · In Progress</div>' +
      '</div>' +
      '<div style="padding:12px 16px;">' +
        '<div style="font-size:0.8rem;font-weight:600;">CS-2025-1102 · Water Leak</div>' +
        '<div style="font-size:0.72rem;color:var(--gray-400);">📍 480m away · Resolved ✅</div>' +
      '</div>';
  }, 1000);
}
</script>

<style>
.tip-item { display:flex;align-items:flex-start;gap:10px;margin-bottom:12px; }
.tip-num  { font-size:1rem;flex-shrink:0;margin-top:1px; }
.tip-text { font-size:0.8rem;color:var(--gray-500);line-height:1.5; }
</style>
</body>
</html>
