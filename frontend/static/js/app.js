/**
 * CivicSense Core JavaScript
 * Pure JS — No frameworks, no dependencies
 */

'use strict';

/* ─────────────────────────────────────────
   CONFIG
───────────────────────────────────────── */
const CONFIG = {
  API_BASE: 'http://localhost:8080/CivicSense/api',
  APP_BASE: '/CivicSense-Frontend',
  TOKEN_KEY: 'cs_token',
  USER_KEY: 'cs_user',
  THEME_KEY: 'cs_theme'
};

/* ─────────────────────────────────────────
   THEME
───────────────────────────────────────── */
const Theme = {
  init() {
    const saved = localStorage.getItem(CONFIG.THEME_KEY) || 'light';
    this.apply(saved);
    document.querySelectorAll('[data-theme-toggle]').forEach(btn =>
      btn.addEventListener('click', () => this.toggle())
    );
  },
  apply(theme) {
    document.documentElement.setAttribute('data-theme', theme);
    localStorage.setItem(CONFIG.THEME_KEY, theme);
    document.querySelectorAll('.theme-icon').forEach(el =>
      el.textContent = theme === 'dark' ? '☀️' : '🌙'
    );
  },
  toggle() {
    this.apply(document.documentElement.getAttribute('data-theme') === 'dark' ? 'light' : 'dark');
  }
};

/* ─────────────────────────────────────────
   AUTH
───────────────────────────────────────── */
const Auth = {
  getToken() { return localStorage.getItem(CONFIG.TOKEN_KEY); },
  getUser()  {
    const u = localStorage.getItem(CONFIG.USER_KEY);
    return u ? JSON.parse(u) : null;
  },
  setSession(token, user) {
    localStorage.setItem(CONFIG.TOKEN_KEY, token);
    localStorage.setItem(CONFIG.USER_KEY, JSON.stringify(user));
  },
  clearSession() {
    localStorage.removeItem(CONFIG.TOKEN_KEY);
    localStorage.removeItem(CONFIG.USER_KEY);
  },
  isLoggedIn() { return !!this.getToken(); },
  getRole() { return this.getUser()?.role || null; },
  requireAuth(requiredRole) {
    if (!this.isLoggedIn()) {
      window.location.href = `${CONFIG.APP_BASE}/pages/login.html`;
      return false;
    }
    if (requiredRole && this.getRole() !== requiredRole) {
      window.location.href = `${CONFIG.APP_BASE}/pages/errors/403.html`;
      return false;
    }
    return true;
  },
  logout() {
    this.clearSession();
    window.location.href = `${CONFIG.APP_BASE}/pages/login.html?msg=logged_out`;
  },
  redirectByRole() {
    const role = this.getRole();
    const map = {
      CITIZEN:    'citizen/dashboard.html',
      EMPLOYEE:   'employee/dashboard.html',
      ADMIN:      'admin/dashboard.html',
      SUPERADMIN: 'superadmin/dashboard.html'
    };
    const page = map[role] || 'login.html';
    window.location.href = `${CONFIG.APP_BASE}/pages/${page}`;
  }
};

/* ─────────────────────────────────────────
   API CLIENT
───────────────────────────────────────── */
const API = {
  async request(method, endpoint, body = null, isFormData = false) {
    const headers = { 'X-Requested-With': 'XMLHttpRequest' };
    const token = Auth.getToken();
    if (token) headers['Authorization'] = `Bearer ${token}`;
    if (!isFormData && body) headers['Content-Type'] = 'application/json';

    const opts = { method, headers };
    if (body) opts.body = isFormData ? body : JSON.stringify(body);

    try {
      const res = await fetch(`${CONFIG.API_BASE}${endpoint}`, opts);
      if (res.status === 401) { Auth.logout(); return null; }
      if (res.status === 403) { window.location.href = `${CONFIG.APP_BASE}/pages/errors/403.html`; return null; }
      if (!res.ok) {
        const err = await res.json().catch(() => ({ message: `HTTP ${res.status}` }));
        throw new Error(err.message || `HTTP ${res.status}`);
      }
      const text = await res.text();
      return text ? JSON.parse(text) : null;
    } catch (e) {
      if (e.name !== 'AbortError') Toast.error('Error', e.message);
      throw e;
    }
  },
  get:    (url)       => API.request('GET',    url),
  post:   (url, data) => API.request('POST',   url, data),
  put:    (url, data) => API.request('PUT',    url, data),
  delete: (url)       => API.request('DELETE', url),
  upload: (url, fd)   => API.request('POST',   url, fd, true)
};

/* ─────────────────────────────────────────
   TOAST
───────────────────────────────────────── */
const Toast = {
  container: null,
  init() {
    this.container = document.querySelector('.toast-container');
    if (!this.container) {
      this.container = document.createElement('div');
      this.container.className = 'toast-container';
      document.body.appendChild(this.container);
    }
  },
  show(type, title, msg, duration = 4000) {
    const icons = { success: '✅', warning: '⚠️', error: '❌', info: 'ℹ️' };
    const t = document.createElement('div');
    t.className = `toast ${type}`;
    t.innerHTML = `
      <span style="font-size:1.1rem;flex-shrink:0;">${icons[type]||'ℹ️'}</span>
      <div style="flex:1;">
        <div class="toast-title">${title}</div>
        ${msg ? `<div class="toast-msg">${msg}</div>` : ''}
      </div>
      <button class="toast-x" onclick="this.closest('.toast').remove()">✕</button>`;
    this.container.appendChild(t);
    setTimeout(() => {
      t.style.opacity = '0'; t.style.transform = 'translateX(20px)';
      setTimeout(() => t.remove(), 300);
    }, duration);
  },
  success: (t, m) => Toast.show('success', t, m),
  error:   (t, m) => Toast.show('error',   t, m),
  warning: (t, m) => Toast.show('warning', t, m),
  info:    (t, m) => Toast.show('info',    t, m)
};

/* ─────────────────────────────────────────
   MODAL
───────────────────────────────────────── */
const Modal = {
  open(id) {
    const el = document.getElementById(id);
    if (!el) return;
    el.classList.add('open');
    document.body.style.overflow = 'hidden';
    el.addEventListener('click', e => { if (e.target === el) this.close(id); }, { once: true });
  },
  close(id) {
    const el = document.getElementById(id);
    if (!el) return;
    el.classList.remove('open');
    document.body.style.overflow = '';
  },
  closeAll() {
    document.querySelectorAll('.modal-overlay.open').forEach(el => el.classList.remove('open'));
    document.body.style.overflow = '';
  }
};

/* ─────────────────────────────────────────
   SIDEBAR
───────────────────────────────────────── */
const Sidebar = {
  init() {
    const sb  = document.getElementById('sidebar');
    const ov  = document.getElementById('sidebarOverlay');
    const btn = document.querySelector('.menu-btn');
    if (!sb) return;

    const open  = () => { sb.classList.add('open');  ov?.classList.add('open'); };
    const close = () => { sb.classList.remove('open'); ov?.classList.remove('open'); };

    btn?.addEventListener('click', () => sb.classList.contains('open') ? close() : open());
    ov?.addEventListener('click', close);

    // Mark active link
    const path = window.location.pathname;
    sb.querySelectorAll('.sidebar-link').forEach(a => {
      if (a.href && path.includes(a.getAttribute('href').split('/').pop().replace('.html',''))) {
        a.classList.add('active');
      }
    });

    // Populate user info
    const user = Auth.getUser();
    if (user) {
      const nameEl = sb.querySelector('.sidebar-user-name');
      const roleEl = sb.querySelector('.sidebar-user-role');
      const avatarEl = sb.querySelector('.s-avatar');
      if (nameEl)   nameEl.textContent  = user.name || user.firstName + ' ' + user.lastName;
      if (roleEl)   roleEl.textContent  = (user.ward ? `${user.role} · ${user.ward}` : user.role);
      if (avatarEl) avatarEl.textContent = (user.name || user.firstName || 'U')[0].toUpperCase();
    }

    // Topbar user avatar
    const topAvatar = document.querySelector('.user-avatar');
    if (topAvatar && user) {
      topAvatar.textContent = (user.name || user.firstName || 'U')[0].toUpperCase();
    }
  }
};

/* ─────────────────────────────────────────
   DROPDOWN
───────────────────────────────────────── */
const Dropdown = {
  init() {
    document.addEventListener('click', e => {
      const trigger = e.target.closest('[data-toggle]');
      if (trigger) {
        const menu = document.getElementById(trigger.dataset.toggle);
        if (!menu) return;
        const isOpen = menu.classList.contains('open');
        document.querySelectorAll('.dropdown-menu.open').forEach(m => m.classList.remove('open'));
        if (!isOpen) menu.classList.add('open');
        e.stopPropagation();
      } else {
        document.querySelectorAll('.dropdown-menu.open').forEach(m => m.classList.remove('open'));
      }
    });
  }
};

/* ─────────────────────────────────────────
   FORM VALIDATION
───────────────────────────────────────── */
const Validator = {
  required:  v => v.trim() !== '' || 'This field is required',
  email:     v => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v) || 'Enter a valid email address',
  mobile:    v => /^[6-9]\d{9}$/.test(v) || 'Enter a valid 10-digit mobile number',
  minLen:  n => v => v.length >= n || `Minimum ${n} characters required`,
  password:  v => /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/.test(v) || 'Min 8 chars with uppercase, lowercase & number',
  match:   f => v => v === document.getElementById(f)?.value || 'Passwords do not match',

  validate(input, rules = []) {
    const errors = [];
    for (const rule of rules) {
      const fn = typeof rule === 'function' ? rule : this[rule];
      if (fn) {
        const result = fn(input.value);
        if (result !== true) errors.push(result);
      }
    }
    this._setError(input, errors[0] || null);
    return errors.length === 0;
  },

  _setError(input, msg) {
    input.classList.toggle('error', !!msg);
    const existing = input.parentElement?.querySelector('.form-error');
    if (existing) existing.remove();
    if (msg) {
      const e = document.createElement('span');
      e.className = 'form-error'; e.textContent = msg;
      input.parentElement?.appendChild(e);
    }
  },

  bindLive(formEl, rulesMap) {
    Object.entries(rulesMap).forEach(([name, rules]) => {
      const input = formEl.querySelector(`[name="${name}"], #${name}`);
      if (input) input.addEventListener('blur', () => this.validate(input, rules));
    });
  },

  validateForm(formEl, rulesMap) {
    let valid = true;
    for (const [name, rules] of Object.entries(rulesMap)) {
      const input = formEl.querySelector(`[name="${name}"], #${name}`);
      if (input && !this.validate(input, rules)) valid = false;
    }
    return valid;
  }
};

/* ─────────────────────────────────────────
   COUNTER ANIMATION
───────────────────────────────────────── */
const Counter = {
  animate(el, target, duration = 2000) {
    let start = 0;
    const step = ts => {
      if (!start) start = ts;
      const progress = Math.min((ts - start) / duration, 1);
      const eased = 1 - Math.pow(1 - progress, 3);
      el.textContent = Math.floor(eased * target).toLocaleString();
      if (progress < 1) requestAnimationFrame(step);
      else el.textContent = target.toLocaleString();
    };
    requestAnimationFrame(step);
  },
  init() {
    const io = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          const el = entry.target;
          this.animate(el, parseInt(el.dataset.count));
          io.unobserve(el);
        }
      });
    }, { threshold: 0.5 });
    document.querySelectorAll('[data-count]').forEach(el => io.observe(el));
  }
};

/* ─────────────────────────────────────────
   INTERSECTION OBSERVER ANIMATIONS
───────────────────────────────────────── */
const Anim = {
  init() {
    const io = new IntersectionObserver(entries => {
      entries.forEach(e => {
        if (e.isIntersecting) {
          e.target.classList.add('anim-up');
          io.unobserve(e.target);
        }
      });
    }, { threshold: 0.1, rootMargin: '0px 0px -50px 0px' });
    document.querySelectorAll('[data-anim]').forEach(el => io.observe(el));
  }
};

/* ─────────────────────────────────────────
   OTP INPUT CONTROLLER
───────────────────────────────────────── */
function initOTP(containerId) {
  const inputs = document.querySelectorAll(`#${containerId} .otp-input`);
  inputs.forEach((inp, i) => {
    inp.addEventListener('keyup', e => {
      if (e.key !== 'Backspace' && inp.value && i < inputs.length - 1) inputs[i+1].focus();
      if (e.key === 'Backspace' && i > 0) inputs[i-1].focus();
    });
    inp.addEventListener('paste', e => {
      const paste = e.clipboardData.getData('text').replace(/\D/g,'');
      paste.split('').forEach((c, j) => { if (inputs[i+j]) inputs[i+j].value = c; });
      e.preventDefault();
      inputs[Math.min(i + paste.length, inputs.length-1)].focus();
    });
  });
}

function getOTPValue(containerId) {
  return [...document.querySelectorAll(`#${containerId} .otp-input`)].map(i => i.value).join('');
}

/* ─────────────────────────────────────────
   PASSWORD STRENGTH
───────────────────────────────────────── */
function checkPasswordStrength(val, fillId, labelId) {
  let score = 0;
  const rules = {
    len:   val.length >= 8,
    upper: /[A-Z]/.test(val),
    lower: /[a-z]/.test(val),
    num:   /[0-9]/.test(val),
    sym:   /[^A-Za-z0-9]/.test(val)
  };
  score = Object.values(rules).filter(Boolean).length;
  const fill  = document.getElementById(fillId);
  const label = document.getElementById(labelId);
  const cfg = [['0%','',''],['25%','#EF4444','Weak'],['50%','#F59E0B','Fair'],['75%','#3B82F6','Good'],['100%','#10B981','Strong'],['100%','#059669','Very Strong']];
  const [w,c,l] = cfg[score];
  if (fill)  { fill.style.width = w; fill.style.background = c; }
  if (label) { label.textContent = l; label.style.color = c; }
  return score >= 3;
}

/* ─────────────────────────────────────────
   IMAGE UPLOAD & PREVIEW
───────────────────────────────────────── */
function initUpload(zoneId, inputId, previewGridId, opts = {}) {
  const zone  = document.getElementById(zoneId);
  const input = document.getElementById(inputId);
  const grid  = document.getElementById(previewGridId);
  if (!zone || !input) return;

  zone.addEventListener('click', () => input.click());
  zone.addEventListener('dragover', e => { e.preventDefault(); zone.classList.add('drag'); });
  zone.addEventListener('dragleave', () => zone.classList.remove('drag'));
  zone.addEventListener('drop', e => {
    e.preventDefault(); zone.classList.remove('drag');
    handleFiles([...e.dataTransfer.files], grid, opts);
  });
  input.addEventListener('change', () => handleFiles([...input.files], grid, opts));
}

function handleFiles(files, grid, opts = {}) {
  const maxFiles = opts.max || 5;
  const maxSize  = opts.maxSize || 5 * 1024 * 1024;
  const existing = grid ? grid.querySelectorAll('.preview-item').length : 0;

  for (const file of files) {
    if (existing + grid?.querySelectorAll('.preview-item').length >= maxFiles) {
      Toast.warning('Limit reached', `Maximum ${maxFiles} images allowed.`); break;
    }
    if (!file.type.startsWith('image/')) { Toast.error('Invalid file', 'Only images are allowed.'); continue; }
    if (file.size > maxSize) { Toast.error('Too large', `Max ${maxSize/1024/1024}MB per image.`); continue; }

    const reader = new FileReader();
    reader.onload = e => {
      if (grid) {
        const item = document.createElement('div');
        item.className = 'preview-item';
        item.innerHTML = `<img src="${e.target.result}" alt="Preview"><button class="preview-rm" onclick="this.parentElement.remove()">✕</button>`;
        grid.appendChild(item);
      }
      opts.onFile?.(file, e.target.result);
    };
    reader.readAsDataURL(file);
  }
}

/* ─────────────────────────────────────────
   GEO
───────────────────────────────────────── */
const Geo = {
  async getPosition() {
    return new Promise((res, rej) => {
      if (!navigator.geolocation) { rej(new Error('Geolocation not supported')); return; }
      navigator.geolocation.getCurrentPosition(res, rej, { enableHighAccuracy: true, timeout: 10000 });
    });
  },
  async reverseGeocode(lat, lng) {
    try {
      const r = await fetch(`https://nominatim.openstreetmap.org/reverse?format=json&lat=${lat}&lon=${lng}`);
      const d = await r.json();
      return d.display_name || `${lat.toFixed(5)}, ${lng.toFixed(5)}`;
    } catch { return `${lat.toFixed(5)}, ${lng.toFixed(5)}`; }
  },
  haversine(lat1, lon1, lat2, lon2) {
    const R = 6371000, dLat = (lat2-lat1)*Math.PI/180, dLon = (lon2-lon1)*Math.PI/180;
    const a = Math.sin(dLat/2)**2 + Math.cos(lat1*Math.PI/180)*Math.cos(lat2*Math.PI/180)*Math.sin(dLon/2)**2;
    return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
  }
};

/* ─────────────────────────────────────────
   FORMAT HELPERS
───────────────────────────────────────── */
const Fmt = {
  number: n => n >= 1e6 ? (n/1e6).toFixed(1)+'M' : n >= 1e3 ? (n/1e3).toFixed(1)+'K' : String(n),
  date:   d => new Date(d).toLocaleDateString('en-IN', { day:'2-digit', month:'short', year:'numeric' }),
  time:   d => new Date(d).toLocaleTimeString('en-IN', { hour:'2-digit', minute:'2-digit' }),
  ago(d) {
    const diff = Date.now() - new Date(d), m = Math.floor(diff/60000), h = Math.floor(diff/3600000), days = Math.floor(diff/86400000);
    if (m < 1) return 'Just now';
    if (m < 60) return `${m}m ago`;
    if (h < 24) return `${h}h ago`;
    if (days < 30) return `${days}d ago`;
    return Fmt.date(d);
  }
};

/* ─────────────────────────────────────────
   CONFIRM DIALOG
───────────────────────────────────────── */
function confirm({ title, message, type = 'warning', onConfirm, confirmText = 'Confirm', cancelText = 'Cancel' }) {
  document.getElementById('confirm-modal')?.remove();
  const colors = { warning: 'btn-amber', danger: 'btn-danger', info: 'btn-primary', success: 'btn-success' };
  const icons  = { warning: '⚠️', danger: '🗑️', info: 'ℹ️', success: '✅' };
  const ov = document.createElement('div');
  ov.id = 'confirm-modal';
  ov.className = 'modal-overlay';
  ov.innerHTML = `
    <div class="modal" style="max-width:420px;">
      <div class="modal-header">
        <div class="flex items-center gap-3"><span style="font-size:1.3rem;">${icons[type]}</span><h4 class="modal-title">${title}</h4></div>
        <button class="modal-close" onclick="this.closest('.modal-overlay').remove();document.body.style.overflow=''">✕</button>
      </div>
      <div class="modal-body"><p style="color:var(--text-secondary);font-size:.9rem;line-height:1.6;">${message}</p></div>
      <div class="modal-footer">
        <button class="btn btn-ghost" onclick="this.closest('.modal-overlay').remove();document.body.style.overflow=''">${cancelText}</button>
        <button class="btn ${colors[type]||'btn-primary'}" id="confirm-ok">${confirmText}</button>
      </div>
    </div>`;
  document.body.appendChild(ov);
  setTimeout(() => ov.classList.add('open'), 10);
  document.body.style.overflow = 'hidden';
  ov.querySelector('#confirm-ok').addEventListener('click', () => {
    ov.classList.remove('open'); document.body.style.overflow = '';
    setTimeout(() => ov.remove(), 200);
    onConfirm?.();
  });
}

/* ─────────────────────────────────────────
   LOADING BUTTON
───────────────────────────────────────── */
function setLoading(btn, loading) {
  if (loading) {
    btn._html = btn.innerHTML;
    btn.innerHTML = '<span class="btn-spinner"></span> Processing...';
    btn.classList.add('btn-loading'); btn.disabled = true;
  } else {
    btn.innerHTML = btn._html;
    btn.classList.remove('btn-loading'); btn.disabled = false;
  }
}

/* ─────────────────────────────────────────
   EXPORT
───────────────────────────────────────── */
const Export = {
  csv(data, filename) {
    if (!data.length) return;
    const keys = Object.keys(data[0]);
    const csv  = [keys.join(','), ...data.map(r => keys.map(k => `"${r[k]??''}"`).join(','))].join('\n');
    const url  = URL.createObjectURL(new Blob([csv], { type: 'text/csv' }));
    const a = document.createElement('a');
    a.href = url; a.download = filename + '.csv'; a.click();
    URL.revokeObjectURL(url);
  },
  print(elementId) {
    const el = document.getElementById(elementId);
    if (!el) return window.print();
    const w = window.open('', '_blank');
    w.document.write(`<html><head><title>CivicSense Report</title><style>body{font-family:Arial,sans-serif;margin:20px;color:#333}table{width:100%;border-collapse:collapse}th{background:#1E4D7B;color:#fff;padding:10px;text-align:left;font-size:12px}td{padding:8px;border-bottom:1px solid #E5E7EB;font-size:11px}tr:nth-child(even){background:#F9FAFB}</style></head><body>${el.outerHTML}<script>window.print();<\/script></body></html>`);
    w.document.close();
  }
};

/* ─────────────────────────────────────────
   SESSION TIMEOUT WARNING
───────────────────────────────────────── */
const Session = {
  TIMEOUT: 28 * 60 * 1000,
  WARNING:  2 * 60 * 1000,
  timer: null, warnTimer: null,
  reset() {
    clearTimeout(this.timer); clearTimeout(this.warnTimer);
    this.warnTimer = setTimeout(() => Toast.warning('Session Expiring', 'You will be logged out in 2 minutes.'), this.TIMEOUT - this.WARNING);
    this.timer     = setTimeout(() => Auth.logout(), this.TIMEOUT);
  },
  init() {
    if (!Auth.isLoggedIn()) return;
    ['click','keydown','scroll'].forEach(e => document.addEventListener(e, () => this.reset(), { passive:true }));
    this.reset();
  }
};

/* ─────────────────────────────────────────
   CHATBOT
───────────────────────────────────────── */
const Chatbot = {
  isOpen: false,
  responses: {
    'pothole|road|crack':     { cat: 'ROAD_DAMAGE',    dept: 'Roads Department (HDMC)',    msg: '🚧 I can see you have a road issue! <a href="../citizen/report.html?cat=ROAD_DAMAGE" style="color:var(--blue-500);font-weight:600;">Start your report →</a>' },
    'garbage|waste|trash':    { cat: 'GARBAGE',        dept: 'Solid Waste Management',    msg: '🗑️ Garbage issue detected! Routing to SWM. <a href="../citizen/report.html?cat=GARBAGE" style="color:var(--blue-500);font-weight:600;">Report now →</a>' },
    'light|streetlight|lamp': { cat: 'STREET_LIGHT',   dept: 'HESCOM',                    msg: '💡 Street light issue! Routing to HESCOM. <a href="../citizen/report.html?cat=STREET_LIGHT" style="color:var(--blue-500);font-weight:600;">File report →</a>' },
    'water|leak|pipe':        { cat: 'WATER_LEAKAGE',  dept: 'HDMC Water Works',                     msg: '💧 Water problem! Routing to HDMC Water Works. <a href="../citizen/report.html?cat=WATER_LEAKAGE" style="color:var(--blue-500);font-weight:600;">Report now →</a>' },
    'drain|sewer|flood':      { cat: 'DRAINAGE',       dept: 'Drainage Department',        msg: '🚰 Drainage issue! <a href="../citizen/report.html?cat=DRAINAGE" style="color:var(--blue-500);font-weight:600;">Report now →</a>' },
    'track|status|complaint': { cat: null, dept: null, msg: '🔍 Enter your complaint ID to track it: <a href="../public/track.html" style="color:var(--blue-500);font-weight:600;">Track Complaint →</a>' },
    'report':                 { cat: null, dept: null, msg: '📋 Ready to report! <a href="../citizen/report.html" style="color:var(--blue-500);font-weight:600;">Click here to start →</a>' },
  },

  init() {
    const btn   = document.getElementById('chatbotBtn');
    const panel = document.getElementById('chatPanel');
    const input = document.getElementById('chatInput');
    const send  = document.getElementById('chatSend');
    if (!btn) return;

    btn.addEventListener('click', () => {
      this.isOpen = !this.isOpen;
      panel?.classList.toggle('open', this.isOpen);
      const badge = btn.querySelector('.chat-badge');
      if (badge) badge.style.display = 'none';
      if (this.isOpen) input?.focus();
    });

    send?.addEventListener('click', () => this.send());
    input?.addEventListener('keydown', e => { if (e.key === 'Enter') this.send(); });
  },

  addMessage(text, isUser = false) {
    const msgs = document.getElementById('chatMessages');
    if (!msgs) return;
    const div = document.createElement('div');
    div.className = isUser ? 'user-msg' : 'bot-msg';
    div.innerHTML = text;
    msgs.appendChild(div);
    msgs.scrollTop = msgs.scrollHeight;
  },

  send() {
    const input = document.getElementById('chatInput');
    const text  = input?.value?.trim();
    if (!text) return;
    this.addMessage(text, true);
    input.value = '';

    // Show typing
    const msgs = document.getElementById('chatMessages');
    const typing = document.createElement('div');
    typing.className = 'bot-msg'; typing.id = 'typing';
    typing.innerHTML = '<span style="animation:pulse 1s infinite;">● ● ●</span>';
    msgs?.appendChild(typing);
    msgs.scrollTop = msgs.scrollHeight;

    setTimeout(() => {
      document.getElementById('typing')?.remove();
      const lower = text.toLowerCase();
      let response = '🏙️ I can help you report civic issues! Tell me what type of problem you have — road, water, garbage, street light, or drainage?';
      for (const [pattern, data] of Object.entries(this.responses)) {
        if (new RegExp(pattern).test(lower)) { response = data.msg; break; }
      }
      this.addMessage(response);
    }, 900);
  },

  quickOption(text) {
    document.getElementById('chatInput').value = text;
    this.send();
  }
};

/* ─────────────────────────────────────────
   LEADERBOARD TABLE HELPER
───────────────────────────────────────── */
function renderLeaderboard(containerId, data, fields) {
  const el = document.getElementById(containerId);
  if (!el) return;
  el.innerHTML = data.map((row, i) => `
    <div style="display:flex;align-items:center;gap:12px;padding:11px 0;border-bottom:1px solid var(--border);">
      <div style="width:28px;text-align:center;font-size:1rem;">${i<3?['🥇','🥈','🥉'][i]:i+1}</div>
      ${fields.map(f => `<div style="${f.style||''}">${typeof f.render === 'function' ? f.render(row) : row[f.key]}</div>`).join('')}
    </div>`).join('');
}

/* ─────────────────────────────────────────
   PAGINATION
───────────────────────────────────────── */
function initPagination(containerId, items, perPage, renderFn) {
  let page = 1;
  const total = () => Math.ceil(items.length / perPage);
  const render = () => {
    const start = (page-1)*perPage, end = start+perPage;
    renderFn(items.slice(start, end));
    updatePaginationUI();
  };
  const updatePaginationUI = () => {
    const el = document.getElementById(containerId);
    if (!el) return;
    el.innerHTML = `
      <span style="font-size:.8rem;color:var(--text-muted);">Showing ${Math.min((page-1)*perPage+1, items.length)}–${Math.min(page*perPage, items.length)} of ${items.length}</span>
      <div style="display:flex;gap:6px;align-items:center;">
        <button class="btn btn-ghost btn-xs" ${page===1?'disabled':''} onclick="window._pg_${containerId}(${page-1})">← Prev</button>
        <span style="padding:4px 10px;font-size:.8rem;color:var(--text-secondary);">Page ${page} of ${total()}</span>
        <button class="btn btn-ghost btn-xs" ${page===total()?'disabled':''} onclick="window._pg_${containerId}(${page+1})">Next →</button>
      </div>`;
  };
  window[`_pg_${containerId}`] = p => { page = p; render(); };
  render();
}

/* ─────────────────────────────────────────
   INIT ON DOM READY
───────────────────────────────────────── */
document.addEventListener('DOMContentLoaded', () => {
  Theme.init();
  Toast.init();
  Dropdown.init();
  Anim.init();
  Counter.init();
  Sidebar.init();
  Session.init();
  Chatbot.init();
  initOTP('otpContainer');
  initOTP('regOtpContainer');

  // Password toggle listeners
  document.querySelectorAll('.pw-toggle').forEach(btn => {
    btn.addEventListener('click', () => {
      const target = document.getElementById(btn.dataset.for) || btn.previousElementSibling;
      if (!target) return;
      const show = target.type === 'text';
      target.type = show ? 'password' : 'text';
      btn.textContent = show ? '👁' : '🙈';
    });
  });

  // ESC closes modals
  document.addEventListener('keydown', e => { if (e.key === 'Escape') Modal.closeAll(); });

  // Active link highlight
  const path = window.location.pathname;
  document.querySelectorAll('.sidebar-link').forEach(a => {
    if (a.href && path.endsWith(a.getAttribute('href').split('/').pop())) a.classList.add('active');
  });
});

// Global exports
window.CS = { Theme, Auth, API, Toast, Modal, Sidebar, Validator, Geo, Fmt, Export, Counter, Chatbot, confirm, setLoading, getOTPValue, checkPasswordStrength, initUpload, initOTP, handleFiles };
