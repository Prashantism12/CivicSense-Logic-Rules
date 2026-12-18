<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Settings — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/topbar.jsp" %>
    <div class="dashboard-content">
      <div class="page-header"><h1 class="page-title">Settings</h1><p class="page-subtitle">Customize your CivicSense experience</p></div>

      <div style="max-width:640px;display:flex;flex-direction:column;gap:20px;">

        <!-- Appearance -->
        <div class="card">
          <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">🎨 Appearance</h3></div>
          <div class="card-body" style="padding:20px;">
            <div style="margin-bottom:16px;">
              <div style="font-size:0.875rem;font-weight:600;margin-bottom:10px;">Theme</div>
              <div style="display:flex;gap:12px;">
                <label style="flex:1;cursor:pointer;">
                  <input type="radio" name="theme" value="light" style="display:none;" onchange="CivicSense.Theme.apply('light')" checked>
                  <div class="theme-preview light-preview">
                    <div style="height:60px;background:white;border-radius:8px;border:1px solid var(--gray-200);margin-bottom:6px;display:flex;align-items:center;justify-content:center;font-size:1.5rem;">☀️</div>
                    <div style="font-size:0.8rem;font-weight:600;text-align:center;">Light</div>
                  </div>
                </label>
                <label style="flex:1;cursor:pointer;">
                  <input type="radio" name="theme" value="dark" style="display:none;" onchange="CivicSense.Theme.apply('dark')">
                  <div class="theme-preview dark-preview">
                    <div style="height:60px;background:#1C2333;border-radius:8px;border:1px solid #30363D;margin-bottom:6px;display:flex;align-items:center;justify-content:center;font-size:1.5rem;">🌙</div>
                    <div style="font-size:0.8rem;font-weight:600;text-align:center;">Dark</div>
                  </div>
                </label>
              </div>
            </div>
            <div class="form-group">
              <label class="form-label">Language</label>
              <select class="form-control" onchange="setLanguage(this.value)">
                <option value="en" selected>🇬🇧 English</option>
                <option value="kn">🇮🇳 ಕನ್ನಡ (Kannada)</option>
              </select>
            </div>
          </div>
        </div>

        <!-- Notifications -->
        <div class="card">
          <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">🔔 Notification Preferences</h3></div>
          <div class="card-body" style="padding:20px;">
            <div style="display:flex;flex-direction:column;gap:14px;">
              <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><div style="font-size:0.875rem;font-weight:600;">📧 Email Notifications</div><div style="font-size:0.78rem;color:var(--gray-400);">Status updates, OTP, resolved alerts</div></div>
                <label style="cursor:pointer;"><input type="checkbox" style="display:none;" id="emailNotif" checked><div class="toggle" onclick="toggleNotif('email',this)"><div class="toggle-thumb"></div></div></label>
              </div>
              <div style="height:1px;background:var(--gray-100);"></div>
              <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><div style="font-size:0.875rem;font-weight:600;">📱 SMS Notifications</div><div style="font-size:0.78rem;color:var(--gray-400);">Quick status updates on mobile</div></div>
                <label style="cursor:pointer;"><input type="checkbox" style="display:none;" id="smsNotif" checked><div class="toggle" onclick="toggleNotif('sms',this)"><div class="toggle-thumb"></div></div></label>
              </div>
              <div style="height:1px;background:var(--gray-100);"></div>
              <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><div style="font-size:0.875rem;font-weight:600;">💬 WhatsApp Updates</div><div style="font-size:0.78rem;color:var(--gray-400);">Rich messages with images and details</div></div>
                <label style="cursor:pointer;"><input type="checkbox" style="display:none;" id="waNotif" checked><div class="toggle" onclick="toggleNotif('whatsapp',this)"><div class="toggle-thumb"></div></div></label>
              </div>
              <div style="height:1px;background:var(--gray-100);"></div>
              <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><div style="font-size:0.875rem;font-weight:600;">🔔 Push Notifications</div><div style="font-size:0.78rem;color:var(--gray-400);">Browser push notifications</div></div>
                <label style="cursor:pointer;"><input type="checkbox" style="display:none;" id="pushNotif"><div class="toggle" onclick="toggleNotif('push',this)"><div class="toggle-thumb"></div></div></label>
              </div>
            </div>
          </div>
        </div>

        <!-- Privacy -->
        <div class="card">
          <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">🔒 Privacy</h3></div>
          <div class="card-body" style="padding:20px;">
            <div style="display:flex;flex-direction:column;gap:12px;">
              <label class="checkbox-label"><input type="checkbox" class="checkbox-input" checked><span class="checkbox-custom"></span><span style="font-size:0.875rem;">Show my name on leaderboard</span></label>
              <label class="checkbox-label"><input type="checkbox" class="checkbox-input" checked><span class="checkbox-custom"></span><span style="font-size:0.875rem;">Allow ward-level complaint aggregation</span></label>
              <label class="checkbox-label"><input type="checkbox" class="checkbox-input"><span class="checkbox-custom"></span><span style="font-size:0.875rem;">Share anonymous usage data for platform improvement</span></label>
            </div>
          </div>
        </div>

        <!-- Danger zone -->
        <div class="card" style="border-color:var(--danger-100);">
          <div class="card-header" style="background:var(--danger-100);"><h3 style="font-size:1rem;font-weight:700;color:var(--danger-700);">⚠️ Danger Zone</h3></div>
          <div class="card-body" style="padding:20px;display:flex;flex-direction:column;gap:12px;">
            <div style="display:flex;justify-content:space-between;align-items:center;padding:12px;border:1px solid var(--danger-100);border-radius:var(--radius-md);">
              <div><div style="font-size:0.875rem;font-weight:600;">Deactivate Account</div><div style="font-size:0.78rem;color:var(--gray-400);">Temporarily hide your profile and complaints</div></div>
              <button class="btn btn-ghost btn-sm" style="border-color:var(--danger-300);color:var(--danger-600);" onclick="deactivate()">Deactivate</button>
            </div>
            <div style="display:flex;justify-content:space-between;align-items:center;padding:12px;border:1px solid var(--danger-200);border-radius:var(--radius-md);">
              <div><div style="font-size:0.875rem;font-weight:600;">Delete All Data</div><div style="font-size:0.78rem;color:var(--gray-400);">Permanently delete your account and all data</div></div>
              <button class="btn btn-danger btn-sm" onclick="deleteAccount()">Delete Account</button>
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
function toggleNotif(type, toggleEl) {
  toggleEl.classList.toggle('on');
  const isOn = toggleEl.classList.contains('on');
  fetch('${pageContext.request.contextPath}/citizen/profile/preferences',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'type=' + (type) + '&value=' + (isOn) + ''});
  CivicSense.Toast.success('Saved', type + ' notifications ' + (isOn?'enabled':'disabled') + '.');
}
function setLanguage(lang) { CivicSense.Toast.success('Language', lang === 'kn' ? 'ಕನ್ನಡ ಆಯ್ಕೆ ಮಾಡಲಾಗಿದೆ' : 'Language set to English'); }
function deactivate() {
  CivicSense.confirm({ title:'Deactivate Account', message:'Your profile and complaints will be hidden. You can reactivate anytime by logging in.', type:'warning', confirmText:'Deactivate',
    onConfirm: () => { CivicSense.Toast.success('Deactivated','Account deactivated. Redirecting...'); setTimeout(()=>window.location='/CivicSense/logout',2000); }
  });
}
function deleteAccount() {
  CivicSense.confirm({ title:'Delete Account', message:'This permanently deletes all your data including complaints, points, and feedback. This cannot be undone.', type:'danger', confirmText:'Delete Permanently',
    onConfirm: () => CivicSense.Toast.error('Requested','Account deletion requested. You will receive a confirmation email.')
  });
}
</script>
<style>
.toggle { width:44px;height:24px;background:var(--gray-300);border-radius:12px;position:relative;cursor:pointer;transition:background 0.2s;flex-shrink:0; }
.toggle.on { background:var(--civic-blue-500); }
.toggle-thumb { width:20px;height:20px;background:white;border-radius:50%;position:absolute;top:2px;left:2px;transition:left 0.2s;box-shadow:0 1px 3px rgba(0,0,0,0.2); }
.toggle.on .toggle-thumb { left:22px; }
.theme-preview { padding:10px;border:2px solid var(--gray-200);border-radius:var(--radius-lg);transition:var(--transition-fast); }
input[name="theme"]:checked + .theme-preview { border-color:var(--civic-blue-500); }
</style>
</body>
</html>
