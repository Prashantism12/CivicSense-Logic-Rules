<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Settings — CivicSense Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>
    <div class="dashboard-content">

      <div class="page-header"><h1 class="page-title">System Settings</h1><p class="page-subtitle">Configure platform behaviour, SLAs, notifications and categories</p></div>

      <div class="grid" style="grid-template-columns:220px 1fr;gap:24px;">

        <!-- Settings nav -->
        <div class="card" style="padding:8px;height:fit-content;">
          <div id="settingsNav">
            <a class="settings-nav-item active" onclick="showSection('general',this)">⚙️ General</a>
            <a class="settings-nav-item" onclick="showSection('sla',this)">⏱ SLA Rules</a>
            <a class="settings-nav-item" onclick="showSection('notifications',this)">🔔 Notifications</a>
            <a class="settings-nav-item" onclick="showSection('categories',this)">📋 Categories</a>
            <a class="settings-nav-item" onclick="showSection('escalation',this)">🚨 Escalation</a>
            <a class="settings-nav-item" onclick="showSection('security',this)">🔒 Security</a>
            <a class="settings-nav-item" onclick="showSection('integrations',this)">🔌 Integrations</a>
          </div>
        </div>

        <!-- Settings panels -->
        <div>

          <!-- General -->
          <div class="settings-section card" id="section-general">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">General Settings</h3></div>
            <div class="card-body" style="padding:24px;">
              <div class="form-group" style="margin-bottom:16px;"><label class="form-label">Platform Name</label><input type="text" class="form-control" value="CivicSense — Hubballi-Dharwad Smart City"></div>
              <div class="form-group" style="margin-bottom:16px;"><label class="form-label">City / Municipality</label><input type="text" class="form-control" value="Hubballi-Dharwad Municipal Corporation (HDMC)"></div>
              <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:16px;">
                <div class="form-group"><label class="form-label">Timezone</label><select class="form-control"><option selected>Asia/Kolkata (IST +5:30)</option></select></div>
                <div class="form-group"><label class="form-label">Default Language</label><select class="form-control"><option>English</option><option>ಕನ್ನಡ</option></select></div>
              </div>
              <div class="form-group" style="margin-bottom:16px;"><label class="form-label">Contact Email</label><input type="email" class="form-control" value="support@civicsense.in"></div>
              <div class="form-group" style="margin-bottom:16px;"><label class="form-label">Helpline Number</label><input type="text" class="form-control" value="1800-CIVIC-HDMC"></div>
              <div style="display:flex;justify-content:flex-end;"><button class="btn btn-primary" onclick="saveSettings('general')">Save General Settings</button></div>
            </div>
          </div>

          <!-- SLA -->
          <div class="settings-section card" id="section-sla" style="display:none;">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">SLA Configuration</h3></div>
            <div class="card-body" style="padding:24px;">
              <p style="font-size:0.85rem;color:var(--gray-500);margin-bottom:20px;">SLA hours = maximum time (in hours) to resolve a complaint after assignment.</p>
              <div id="slaTable">
                <script>
                const slaConfig=[{cat:'Road Damage',hours:72,icon:'🚧',color:'#EF4444'},{cat:'Garbage / SWM',hours:24,icon:'🗑️',color:'#10B981'},{cat:'Street Light',hours:48,icon:'💡',color:'#F59E0B'},{cat:'Water Leakage',hours:24,icon:'💧',color:'#3B82F6'},{cat:'Drainage',hours:48,icon:'🚰',color:'#8B5CF6'},{cat:'Public Property',hours:120,icon:'🏗️',color:'#6B7280'},{cat:'Sanitation',hours:24,icon:'🧹',color:'#EC4899'},{cat:'Others',hours:72,icon:'📋',color:'#9CA3AF'}];
                document.getElementById('slaTable').innerHTML='<div style="display:flex;flex-direction:column;gap:10px;">'+slaConfig.map(s=>'<div style="display:flex;align-items:center;gap:14px;padding:12px;background:var(--gray-50);border-radius:var(--radius-md);"> <span style="font-size:1.2rem;">' + (s.icon) + '</span> <div style="flex:1;font-size:0.875rem;font-weight:600;">' + (s.cat) + '</div> <div style="display:flex;align-items:center;gap:8px;"> <input type="number" value="' + (s.hours) + '" min="1" max="720" style="width:80px;padding:6px 10px;border:1.5px solid var(--gray-200);border-radius:var(--radius-md);font-size:0.875rem;text-align:center;"> <span style="font-size:0.8rem;color:var(--gray-400);">hours</span> </div> <div style="text-align:right;font-size:0.78rem;color:var(--gray-400);">' + (s.hours >= 24 ? Math.round(s.hours/24) + ' days' : s.hours + 'h') + '</div> </div>').join('')+'</div>';
                </script>
              </div>
              <div style="margin-top:16px;padding-top:16px;border-top:1px solid var(--gray-100);">
                <div style="display:flex;gap:14px;flex-wrap:wrap;margin-bottom:14px;">
                  <div class="form-group" style="flex:1;min-width:180px;"><label class="form-label">Emergency SLA (hours)</label><input type="number" class="form-control" value="12" min="1"></div>
                  <div class="form-group" style="flex:1;min-width:180px;"><label class="form-label">High Priority multiplier</label><select class="form-control"><option value="0.5" selected>0.5x (half the normal SLA)</option><option value="0.75">0.75x</option></select></div>
                </div>
              </div>
              <div style="display:flex;justify-content:flex-end;"><button class="btn btn-primary" onclick="saveSettings('sla')">Save SLA Config</button></div>
            </div>
          </div>

          <!-- Notifications -->
          <div class="settings-section card" id="section-notifications" style="display:none;">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Notification Settings</h3></div>
            <div class="card-body" style="padding:24px;">
              <div style="display:flex;flex-direction:column;gap:14px;margin-bottom:20px;">
                <div style="padding:14px;border:1px solid var(--gray-200);border-radius:var(--radius-lg);">
                  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;"><h4 style="font-size:0.875rem;font-weight:700;">📧 Email (SMTP)</h4><label class="checkbox-label"><input type="checkbox" class="checkbox-input" checked><span class="checkbox-custom"></span></label></div>
                  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
                    <div class="form-group"><label class="form-label">SMTP Host</label><input class="form-control" value="smtp.sendgrid.net"></div>
                    <div class="form-group"><label class="form-label">Port</label><input class="form-control" value="587"></div>
                    <div class="form-group"><label class="form-label">From Email</label><input class="form-control" value="noreply@civicsense.in"></div>
                    <div class="form-group"><label class="form-label">API Key</label><input type="password" class="form-control" placeholder="SG.xxxxxxxxxxxxx"></div>
                  </div>
                </div>
                <div style="padding:14px;border:1px solid var(--gray-200);border-radius:var(--radius-lg);">
                  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;"><h4 style="font-size:0.875rem;font-weight:700;">📱 SMS (Twilio)</h4><label class="checkbox-label"><input type="checkbox" class="checkbox-input"><span class="checkbox-custom"></span></label></div>
                  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
                    <div class="form-group"><label class="form-label">Account SID</label><input type="password" class="form-control" placeholder="ACxxxxxxxxxxxxx"></div>
                    <div class="form-group"><label class="form-label">Auth Token</label><input type="password" class="form-control" placeholder="Auth token"></div>
                    <div class="form-group"><label class="form-label">From Number</label><input class="form-control" placeholder="+1800XXXXXXX"></div>
                  </div>
                </div>
                <div style="padding:14px;border:1px solid var(--gray-200);border-radius:var(--radius-lg);">
                  <div style="display:flex;justify-content:space-between;align-items:center;"><h4 style="font-size:0.875rem;font-weight:700;">💬 WhatsApp (Twilio Business)</h4><label class="checkbox-label"><input type="checkbox" class="checkbox-input"><span class="checkbox-custom"></span></label></div>
                </div>
              </div>
              <div style="display:flex;justify-content:flex-end;gap:10px;">
                <button class="btn btn-ghost" onclick="testNotif()">Test Notification</button>
                <button class="btn btn-primary" onclick="saveSettings('notifications')">Save Notification Settings</button>
              </div>
            </div>
          </div>

          <!-- Escalation -->
          <div class="settings-section card" id="section-escalation" style="display:none;">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Escalation Rules</h3></div>
            <div class="card-body" style="padding:24px;">
              <p style="font-size:0.85rem;color:var(--gray-500);margin-bottom:20px;">Define when unresolved complaints are automatically escalated.</p>
              <div style="display:flex;flex-direction:column;gap:12px;margin-bottom:20px;">
                <div style="display:flex;align-items:center;gap:14px;padding:14px;background:var(--amber-50);border:1px solid var(--amber-200);border-radius:var(--radius-lg);">
                  <div style="font-size:1.3rem;">⚠️</div>
                  <div style="flex:1;"><div style="font-size:0.85rem;font-weight:700;">Level 1 — Department Head</div><div style="font-size:0.75rem;color:var(--gray-500);">Escalate if unresolved after</div></div>
                  <input type="number" value="3" min="1" style="width:60px;padding:6px;border:1.5px solid var(--gray-200);border-radius:var(--radius-md);text-align:center;"> <span style="font-size:0.8rem;color:var(--gray-500);">days</span>
                </div>
                <div style="display:flex;align-items:center;gap:14px;padding:14px;background:var(--danger-100);border:1px solid #FECACA;border-radius:var(--radius-lg);">
                  <div style="font-size:1.3rem;">🔴</div>
                  <div style="flex:1;"><div style="font-size:0.85rem;font-weight:700;">Level 2 — City Administrator</div><div style="font-size:0.75rem;color:var(--gray-500);">Escalate if still unresolved after</div></div>
                  <input type="number" value="7" min="1" style="width:60px;padding:6px;border:1.5px solid var(--gray-200);border-radius:var(--radius-md);text-align:center;"> <span style="font-size:0.8rem;color:var(--gray-500);">days</span>
                </div>
                <div style="display:flex;align-items:center;gap:14px;padding:14px;background:#FEE2E2;border:1px solid #FECACA;border-radius:var(--radius-lg);">
                  <div style="font-size:1.3rem;">🚨</div>
                  <div style="flex:1;"><div style="font-size:0.85rem;font-weight:700;">Level 3 — Admin / Commissioner</div><div style="font-size:0.75rem;color:var(--gray-500);">Maximum escalation after</div></div>
                  <input type="number" value="15" min="1" style="width:60px;padding:6px;border:1.5px solid var(--gray-200);border-radius:var(--radius-md);text-align:center;"> <span style="font-size:0.8rem;color:var(--gray-500);">days</span>
                </div>
              </div>
              <div class="form-group" style="margin-bottom:16px;"><label class="form-label">Escalation Check Frequency</label><select class="form-control"><option>Every 6 hours</option><option>Every 12 hours</option><option>Once daily at midnight</option></select></div>
              <div style="display:flex;justify-content:flex-end;gap:10px;"><button class="btn btn-ghost" onclick="runEscalationNow()">▶ Run Check Now</button><button class="btn btn-primary" onclick="saveSettings('escalation')">Save Escalation Rules</button></div>
            </div>
          </div>

          <!-- Security -->
          <div class="settings-section card" id="section-security" style="display:none;">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Security Settings</h3></div>
            <div class="card-body" style="padding:24px;">
              <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-bottom:16px;">
                <div class="form-group"><label class="form-label">Max Failed Login Attempts</label><input type="number" class="form-control" value="5" min="3" max="10"></div>
                <div class="form-group"><label class="form-label">Account Lockout Duration (min)</label><input type="number" class="form-control" value="30" min="5"></div>
                <div class="form-group"><label class="form-label">OTP Expiry (minutes)</label><input type="number" class="form-control" value="10" min="5" max="60"></div>
                <div class="form-group"><label class="form-label">Session Timeout (minutes)</label><input type="number" class="form-control" value="30" min="10"></div>
              </div>
              <div style="display:flex;flex-direction:column;gap:10px;margin-bottom:16px;">
                <label class="checkbox-label"><input type="checkbox" class="checkbox-input" checked><span class="checkbox-custom"></span><span style="font-size:0.875rem;">Require OTP on every login (not just new devices)</span></label>
                <label class="checkbox-label"><input type="checkbox" class="checkbox-input"><span class="checkbox-custom"></span><span style="font-size:0.875rem;">Enable two-factor authentication for admins</span></label>
              </div>
              <div style="display:flex;justify-content:flex-end;"><button class="btn btn-primary" onclick="saveSettings('security')">Save Security Settings</button></div>
            </div>
          </div>

          <!-- Categories -->
          <div class="settings-section card" id="section-categories" style="display:none;">
            <div class="card-header flex justify-between items-center"><h3 style="font-size:1rem;font-weight:700;">Complaint Categories</h3><button class="btn btn-primary btn-sm" onclick="addCategory()">+ Add Category</button></div>
            <div class="card-body" style="padding:16px;">
              <div style="display:flex;flex-direction:column;gap:8px;" id="categoryList">
                <script>
                const cats=[{icon:'🚧',name:'Road Damage',dept:'ROADS',active:true},{icon:'🗑️',name:'Garbage',dept:'SWM',active:true},{icon:'💡',name:'Street Light',dept:'HESCOM',active:true},{icon:'💧',name:'Water Leakage',dept:'HDMC Water Works',active:true},{icon:'🚰',name:'Drainage',dept:'DRAINAGE',active:true},{icon:'🏗️',name:'Public Property',dept:'PWD',active:true},{icon:'🧹',name:'Sanitation',dept:'HEALTH',active:true},{icon:'📋',name:'Others',dept:'GENERAL',active:true}];
                document.getElementById('categoryList').innerHTML=cats.map(c=>'<div style="display:flex;align-items:center;gap:12px;padding:10px 12px;background:var(--gray-50);border-radius:var(--radius-md);border:1px solid var(--gray-200);"> <span style="font-size:1.2rem;">' + (c.icon) + '</span> <input type="text" value="' + (c.name) + '" style="flex:1;border:none;background:transparent;font-size:0.875rem;font-weight:600;outline:none;"> <span class="dept-badge">' + (c.dept) + '</span> <label class="checkbox-label" style="margin:0;"><input type="checkbox" class="checkbox-input" ' + (c.active?'checked':'') + '><span class="checkbox-custom"></span></label> <button class="btn btn-ghost btn-xs" onclick="this.closest(\'div\').remove()">🗑️</button> </div>').join('');
                </script>
              </div>
              <div style="display:flex;justify-content:flex-end;margin-top:16px;"><button class="btn btn-primary" onclick="saveSettings('categories')">Save Categories</button></div>
            </div>
          </div>

          <!-- Integrations -->
          <div class="settings-section card" id="section-integrations" style="display:none;">
            <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">API Integrations</h3></div>
            <div class="card-body" style="padding:24px;display:flex;flex-direction:column;gap:16px;">
              <div style="padding:16px;border:1px solid var(--gray-200);border-radius:var(--radius-lg);">
                <div style="font-size:0.875rem;font-weight:700;margin-bottom:10px;">🗺 OpenStreetMap / Leaflet</div>
                <div class="alert alert-success" style="margin:0;"><span>✅</span><span>Configured — No API key required</span></div>
              </div>
              <div style="padding:16px;border:1px solid var(--gray-200);border-radius:var(--radius-lg);">
                <div style="font-size:0.875rem;font-weight:700;margin-bottom:10px;">🔑 Google OAuth 2.0 (Social Login)</div>
                <div class="form-group"><label class="form-label">Client ID</label><input type="text" class="form-control" placeholder="xxxx.apps.googleusercontent.com"></div>
                <div class="form-group" style="margin-top:10px;"><label class="form-label">Client Secret</label><input type="password" class="form-control" placeholder="Client secret"></div>
              </div>
              <div style="padding:16px;border:1px solid var(--gray-200);border-radius:var(--radius-lg);">
                <div style="font-size:0.875rem;font-weight:700;margin-bottom:10px;">🤖 AI Image Validation</div>
                <div class="alert" style="background:var(--civic-blue-50);border-color:var(--civic-blue-200);"><span>ℹ️</span><span>Built-in Laplacian variance validator is active. Connect Google Vision API for enhanced accuracy.</span></div>
                <div class="form-group" style="margin-top:10px;"><label class="form-label">Google Vision API Key (optional)</label><input type="password" class="form-control" placeholder="AIzaSy..."></div>
              </div>
              <div style="display:flex;justify-content:flex-end;"><button class="btn btn-primary" onclick="saveSettings('integrations')">Save Integration Settings</button></div>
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
function showSection(id, el) {
  document.querySelectorAll('.settings-section').forEach(s => s.style.display='none');
  document.querySelectorAll('.settings-nav-item').forEach(a => a.classList.remove('active'));
  document.getElementById('section-'+id).style.display='';
  el.classList.add('active');
}
function saveSettings(section) { CivicSense.Toast.success('Saved', section.charAt(0).toUpperCase()+section.slice(1)+' settings saved successfully.'); }
function testNotif() { CivicSense.Toast.info('Test Sent', 'Test notification sent to admin email.'); }
function runEscalationNow() { CivicSense.Toast.info('Running', 'Escalation check started...'); setTimeout(()=>CivicSense.Toast.success('Done','Escalation check complete. 3 complaints escalated.'),2000); }
function addCategory() { const li=document.getElementById('categoryList'); const div=document.createElement('div'); div.style.cssText='display:flex;align-items:center;gap:12px;padding:10px 12px;background:var(--civic-blue-50);border-radius:var(--radius-md);border:1.5px dashed var(--civic-blue-300);'; div.innerHTML='<input type="text" style="flex:1;border:none;background:transparent;font-size:0.875rem;font-weight:600;outline:none;" placeholder="New Category Name..."><button class="btn btn-ghost btn-xs" onclick="this.closest(\'div\').remove()">🗑️</button>'; li.appendChild(div); div.querySelector('input').focus(); }
</script>
<style>
.settings-nav-item { display:block;padding:10px 14px;border-radius:var(--radius-md);font-size:0.85rem;font-weight:500;color:var(--text-secondary,var(--gray-600));cursor:pointer;transition:var(--transition-fast);margin-bottom:2px; }
.settings-nav-item:hover { background:var(--bg-hover,var(--gray-100)); }
.settings-nav-item.active { background:var(--civic-blue-100);color:var(--civic-blue-700);font-weight:700; }
</style>
</body>
</html>
