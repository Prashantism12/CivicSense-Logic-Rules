<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My Profile — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/topbar.jsp" %>
    <div class="dashboard-content">

      <div class="page-header"><h1 class="page-title">My Profile</h1><p class="page-subtitle">Manage your account and preferences</p></div>

      <div class="grid" style="grid-template-columns:320px 1fr;gap:24px;">

        <!-- Profile Card -->
        <div style="display:flex;flex-direction:column;gap:20px;">
          <div class="card">
            <div class="card-body" style="padding:28px;text-align:center;">
              <div style="position:relative;display:inline-block;margin-bottom:16px;">
                <div style="width:80px;height:80px;border-radius:50%;background:linear-gradient(135deg,var(--civic-blue-500),var(--civic-blue-700));display:flex;align-items:center;justify-content:center;font-size:2rem;font-weight:800;color:white;margin:0 auto;">
                  ${not empty sessionScope.user ? sessionScope.user.name.substring(0,1) : 'U'}
                </div>
                <label for="avatarUpload" style="position:absolute;bottom:0;right:0;width:26px;height:26px;background:var(--civic-blue-600);border-radius:50%;display:flex;align-items:center;justify-content:center;cursor:pointer;border:2px solid white;font-size:0.75rem;">📷</label>
                <input type="file" id="avatarUpload" accept="image/*" style="display:none;" onchange="uploadAvatar(this)">
              </div>
              <h3 style="font-size:1.1rem;font-weight:700;margin-bottom:4px;">${not empty sessionScope.user ? sessionScope.user.name : 'Citizen User'}</h3>
              <p style="font-size:0.8rem;color:var(--gray-400);margin-bottom:4px;">${not empty sessionScope.user ? sessionScope.user.email : 'user@example.com'}</p>
              <p style="font-size:0.75rem;color:var(--gray-400);margin-bottom:16px;">📍 ${not empty sessionScope.user ? sessionScope.user.ward : 'Hubballi-Dharwad'}</p>
              <div style="display:flex;gap:10px;justify-content:center;margin-bottom:16px;">
                <div style="text-align:center;"><div style="font-size:1.2rem;font-weight:800;color:var(--civic-blue-600);">${not empty sessionScope.user ? sessionScope.user.civicPoints : 240}</div><div style="font-size:0.65rem;color:var(--gray-400);">Points</div></div>
                <div style="width:1px;background:var(--gray-200);"></div>
                <div style="text-align:center;"><div style="font-size:1.2rem;font-weight:800;color:var(--success-500);">12</div><div style="font-size:0.65rem;color:var(--gray-400);">Reports</div></div>
                <div style="width:1px;background:var(--gray-200);"></div>
                <div style="text-align:center;"><div style="font-size:1.2rem;font-weight:800;color:var(--amber-500);">4.8★</div><div style="font-size:0.65rem;color:var(--gray-400);">Avg Rating</div></div>
              </div>
              <div style="background:var(--civic-blue-50);border-radius:10px;padding:12px;text-align:left;">
                <div style="font-size:0.75rem;font-weight:700;color:var(--civic-blue-600);margin-bottom:6px;">🏅 Civic Tier: Bronze</div>
                <div class="progress-bar"><div class="progress-fill blue" style="width:48%;"></div></div>
                <div style="font-size:0.7rem;color:var(--gray-400);margin-top:4px;">160 more points → Silver</div>
              </div>
            </div>
          </div>

          <!-- Notification Prefs -->
          <div class="card">
            <div class="card-header"><h4 style="font-size:0.875rem;font-weight:700;">Notification Preferences</h4></div>
            <div class="card-body" style="padding:16px;">
              <label style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;cursor:pointer;">
                <div><div style="font-size:0.85rem;font-weight:600;">📧 Email</div><div style="font-size:0.72rem;color:var(--gray-400);">Status updates & OTP</div></div>
                <input type="checkbox" class="toggle-switch" checked onchange="savePref('email',this.checked)">
              </label>
              <label style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;cursor:pointer;">
                <div><div style="font-size:0.85rem;font-weight:600;">📱 SMS</div><div style="font-size:0.72rem;color:var(--gray-400);">Quick status notifications</div></div>
                <input type="checkbox" class="toggle-switch" checked onchange="savePref('sms',this.checked)">
              </label>
              <label style="display:flex;justify-content:space-between;align-items:center;cursor:pointer;">
                <div><div style="font-size:0.85rem;font-weight:600;">💬 WhatsApp</div><div style="font-size:0.72rem;color:var(--gray-400);">Rich updates with images</div></div>
                <input type="checkbox" class="toggle-switch" checked onchange="savePref('whatsapp',this.checked)">
              </label>
            </div>
          </div>
        </div>

        <!-- Edit Form -->
        <div>
          <div class="card">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Personal Information</h3></div>
            <div class="card-body" style="padding:24px;">
              <form action="${pageContext.request.contextPath}/citizen/profile" method="POST" id="profileForm">
                <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-bottom:16px;">
                  <div class="form-group"><label class="form-label">First Name</label><input type="text" name="firstName" class="form-control" value="${not empty sessionScope.user ? sessionScope.user.firstName : ''}"></div>
                  <div class="form-group"><label class="form-label">Last Name</label><input type="text" name="lastName" class="form-control" value="${not empty sessionScope.user ? sessionScope.user.lastName : ''}"></div>
                </div>
                <div class="form-group" style="margin-bottom:16px;"><label class="form-label">Email Address</label><input type="email" class="form-control" value="${not empty sessionScope.user ? sessionScope.user.email : ''}" readonly style="background:var(--gray-50);color:var(--gray-500);" title="Email cannot be changed"></div>
                <div class="form-group" style="margin-bottom:16px;"><label class="form-label">Mobile Number</label><div class="input-group"><span class="input-prefix">+91</span><input type="tel" name="mobile" class="form-control" value="${not empty sessionScope.user ? sessionScope.user.mobile : ''}" maxlength="10" style="padding-left:48px;"></div></div>
                <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-bottom:16px;">
                  <div class="form-group"><label class="form-label">Ward / Area</label>
                    <select name="ward" class="form-control">
                      <option value="">Select ward</option>
                      <c:forEach var="w" items="${hdmcWards}"><option value="${w.label}" ${sessionScope.user.ward == w.label ? 'selected' : ''}>${w.city} – Ward ${w.number} – ${w.locality}</option></c:forEach>
                    </select>
                  </div>
                  <div class="form-group"><label class="form-label">Preferred Language</label>
                    <select name="language" class="form-control">
                      <option value="en" ${sessionScope.user.preferredLanguage == 'en' ? 'selected' : ''}>English</option>
                      <option value="kn" ${sessionScope.user.preferredLanguage == 'kn' ? 'selected' : ''}>ಕನ್ನಡ (Kannada)</option>
                    </select>
                  </div>
                </div>
                <div style="display:flex;gap:10px;justify-content:flex-end;">
                  <button type="button" class="btn btn-ghost" onclick="document.getElementById('profileForm').reset()">Reset</button>
                  <button type="submit" class="btn btn-primary">Save Changes</button>
                </div>
              </form>
            </div>
          </div>

        </div>
      </div>

    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
function savePref(type, val) {
  fetch('${pageContext.request.contextPath}/citizen/profile/preferences', {
    method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
    body: 'type=' + (type) + '&value=' + (val) + ''
  }).then(() => CivicSense.Toast.success('Saved', type + ' notifications ' + (val?'enabled':'disabled') + '.'));
}

function uploadAvatar(input) {
  if (!input.files[0]) return;
  CivicSense.Toast.info('Uploading', 'Updating your profile photo...');
  setTimeout(() => CivicSense.Toast.success('Updated', 'Profile photo updated.'), 1500);
}


</script>
<style>
.toggle-switch { width:40px;height:22px;appearance:none;background:var(--gray-300);border-radius:11px;cursor:pointer;position:relative;transition:background 0.2s; }
.toggle-switch:checked { background:var(--civic-blue-500); }
.toggle-switch::after { content:'';position:absolute;width:18px;height:18px;background:white;border-radius:50%;top:2px;left:2px;transition:left 0.2s;box-shadow:0 1px 3px rgba(0,0,0,0.2); }
.toggle-switch:checked::after { left:20px; }
</style>
</body>
</html>
