/**
 * CivicSense — Core JavaScript
 * Handles: Theme, Sidebar, Modals, Toasts, Dropdowns, Animations, AJAX
 */

'use strict';

/* ── Theme Manager ── */
const Theme = {
  KEY: 'civicsense_theme',

  init() {
    const saved = localStorage.getItem(this.KEY) || 'light';
    this.apply(saved);
    document.querySelectorAll('.theme-toggle').forEach(btn => {
      btn.addEventListener('click', () => this.toggle());
    });
  },

  apply(theme) {
    document.documentElement.setAttribute('data-theme', theme);
    localStorage.setItem(this.KEY, theme);
    document.querySelectorAll('.theme-icon').forEach(el => {
      el.textContent = theme === 'dark' ? '☀️' : '🌙';
    });
  },

  toggle() {
    const current = document.documentElement.getAttribute('data-theme');
    this.apply(current === 'dark' ? 'light' : 'dark');
  }
};

/* ── Toast Notifications ── */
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

  show(type = 'info', title, message, duration = 4000) {
    const icons = { success: '✅', warning: '⚠️', error: '❌', info: 'ℹ️' };
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.innerHTML = `
      <span class="toast-icon">${icons[type] || icons.info}</span>
      <div class="toast-content">
        <div class="toast-title">${title}</div>
        ${message ? `<div class="toast-message">${message}</div>` : ''}
      </div>
      <button class="toast-close" onclick="this.closest('.toast').remove()">✕</button>
    `;
    this.container.appendChild(toast);
    setTimeout(() => {
      toast.style.opacity = '0';
      toast.style.transform = 'translateX(20px)';
      setTimeout(() => toast.remove(), 300);
    }, duration);
    return toast;
  },

  success(title, msg) { return this.show('success', title, msg); },
  error(title, msg)   { return this.show('error', title, msg); },
  warning(title, msg) { return this.show('warning', title, msg); },
  info(title, msg)    { return this.show('info', title, msg); }
};

/* ── Modal Manager ── */
const Modal = {
  open(id) {
    const overlay = document.getElementById(id);
    if (overlay) {
      overlay.classList.add('open');
      document.body.style.overflow = 'hidden';
      overlay.addEventListener('click', e => {
        if (e.target === overlay) this.close(id);
      }, { once: true });
    }
  },

  close(id) {
    const overlay = document.getElementById(id);
    if (overlay) {
      overlay.classList.remove('open');
      document.body.style.overflow = '';
    }
  },

  closeAll() {
    document.querySelectorAll('.modal-overlay.open').forEach(el => {
      el.classList.remove('open');
    });
    document.body.style.overflow = '';
  }
};

/* ── Sidebar ── */
const Sidebar = {
  init() {
    const sidebar   = document.querySelector('.sidebar');
    const toggle    = document.querySelector('.sidebar-toggle');
    const overlay   = document.querySelector('.sidebar-overlay');
    const closeBtn  = document.querySelector('.sidebar-close');

    if (!sidebar) return;

    const open  = () => { sidebar.classList.add('open'); overlay?.classList.add('open'); };
    const close = () => { sidebar.classList.remove('open'); overlay?.classList.remove('open'); };

    toggle?.addEventListener('click', () => sidebar.classList.contains('open') ? close() : open());
    overlay?.addEventListener('click', close);
    closeBtn?.addEventListener('click', close);

    // Active link detection
    const path = window.location.pathname;
    sidebar.querySelectorAll('.sidebar-link').forEach(link => {
      const href = link.getAttribute('href');
      if (href && path.includes(href.replace('.jsp',''))) {
        link.classList.add('active');
      }
    });
  },

  collapse() {
    const sidebar = document.querySelector('.sidebar');
    const main    = document.querySelector('.dashboard-main');
    sidebar?.classList.toggle('collapsed');
    main?.classList.toggle('expanded');
  }
};

/* ── Dropdown ── */
const Dropdown = {
  init() {
    document.addEventListener('click', e => {
      const trigger = e.target.closest('[data-dropdown]');
      if (trigger) {
        const id = trigger.dataset.dropdown;
        const dropdown = document.getElementById(id);
        if (dropdown) {
          const parent = dropdown.closest('.dropdown');
          const isOpen = parent.classList.contains('open');
          document.querySelectorAll('.dropdown.open').forEach(d => d.classList.remove('open'));
          if (!isOpen) parent.classList.add('open');
          e.stopPropagation();
        }
      } else {
        document.querySelectorAll('.dropdown.open').forEach(d => d.classList.remove('open'));
      }
    });
  }
};

/* ── Tabs ── */
const Tabs = {
  init() {
    document.querySelectorAll('.tab-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const tabGroup = btn.closest('[data-tabs]');
        const tabId = btn.dataset.tab;

        tabGroup.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');

        const panelGroup = document.querySelector(`[data-tab-panels="${tabGroup.dataset.tabs}"]`);
        if (panelGroup) {
          panelGroup.querySelectorAll('.tab-panel').forEach(p => p.classList.remove('active'));
          const panel = panelGroup.querySelector(`[data-panel="${tabId}"]`);
          if (panel) {
            panel.classList.add('active');
            panel.classList.add('animate-fade-in');
          }
        }
      });
    });
  }
};

/* ── Intersection Observer Animations ── */
const Animations = {
  init() {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('animate-slide-up');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.1, rootMargin: '0px 0px -50px 0px' });

    document.querySelectorAll('[data-animate]').forEach(el => observer.observe(el));
  }
};

/* ── Counter Animations ── */
const Counter = {
  animate(el, target, duration = 2000) {
    let start = 0;
    const step = timestamp => {
      if (!start) start = timestamp;
      const progress = Math.min((timestamp - start) / duration, 1);
      const eased = 1 - Math.pow(1 - progress, 3);
      const current = Math.floor(eased * target);
      el.textContent = current.toLocaleString();
      if (progress < 1) requestAnimationFrame(step);
      else el.textContent = target.toLocaleString();
    };
    requestAnimationFrame(step);
  },

  init() {
    const observer = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          const el = entry.target;
          const target = parseInt(el.dataset.count);
          if (!isNaN(target)) this.animate(el, target);
          observer.unobserve(el);
        }
      });
    }, { threshold: 0.5 });

    document.querySelectorAll('[data-count]').forEach(el => observer.observe(el));
  }
};

/* ── Form Validation ── */
const FormValidator = {
  rules: {
    required:  (v) => v.trim() !== '' || 'This field is required',
    email:     (v) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v) || 'Enter a valid email address',
    mobile:    (v) => /^[6-9]\d{9}$/.test(v) || 'Enter a valid 10-digit mobile number',
    minLength: (len) => (v) => v.length >= len || `Minimum ${len} characters required`,
    maxLength: (len) => (v) => v.length <= len || `Maximum ${len} characters allowed`,
    match:     (field) => (v) => v === document.getElementById(field)?.value || 'Passwords do not match',
    password:  (v) => /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/.test(v) || 'Password must be 8+ chars with uppercase, lowercase & number'
  },

  validate(input, validations = []) {
    const errors = [];
    for (const rule of validations) {
      const fn = typeof rule === 'function' ? rule : this.rules[rule];
      if (fn) {
        const result = fn(input.value);
        if (result !== true) errors.push(result);
      }
    }
    this.setError(input, errors[0] || null);
    return errors.length === 0;
  },

  setError(input, msg) {
    input.classList.toggle('error', !!msg);
    input.classList.toggle('success', !msg && input.value.trim() !== '');
    const existing = input.parentElement.querySelector('.form-error');
    if (existing) existing.remove();
    if (msg) {
      const err = document.createElement('span');
      err.className = 'form-error';
      err.textContent = msg;
      input.parentElement.appendChild(err);
    }
  },

  bindForm(formId, validationMap, onSuccess) {
    const form = document.getElementById(formId);
    if (!form) return;

    const inputs = form.querySelectorAll('input, textarea, select');
    inputs.forEach(input => {
      const rules = validationMap[input.name] || validationMap[input.id] || [];
      input.addEventListener('blur', () => this.validate(input, rules));
    });

    form.addEventListener('submit', e => {
      e.preventDefault();
      let valid = true;
      for (const [key, rules] of Object.entries(validationMap)) {
        const input = form.querySelector(`[name="${key}"], #${key}`);
        if (input && !this.validate(input, rules)) valid = false;
      }
      if (valid && onSuccess) onSuccess(new FormData(form));
    });
  }
};

/* ── AJAX Helpers ── */
const API = {
  async get(url) {
    const res = await fetch(url, { headers: { 'X-Requested-With': 'XMLHttpRequest' } });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return res.json();
  },

  async post(url, data) {
    const isForm = data instanceof FormData;
    const res = await fetch(url, {
      method: 'POST',
      headers: isForm ? { 'X-Requested-With': 'XMLHttpRequest' }
                      : { 'Content-Type': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
      body: isForm ? data : JSON.stringify(data)
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return res.json();
  }
};

/* ── Loading Button ── */
function setLoading(btn, loading) {
  if (loading) {
    btn._text = btn.innerHTML;
    btn.innerHTML = `<span class="btn-spinner"></span> Processing...`;
    btn.classList.add('btn-loading');
    btn.disabled = true;
  } else {
    btn.innerHTML = btn._text;
    btn.classList.remove('btn-loading');
    btn.disabled = false;
  }
}

/* ── Image Upload Preview ── */
function initImageUpload(inputId, previewId, zoneId) {
  const input   = document.getElementById(inputId);
  const preview = document.getElementById(previewId);
  const zone    = document.getElementById(zoneId);

  if (!input) return;

  const handleFile = (file) => {
    if (!file.type.startsWith('image/')) {
      Toast.error('Invalid File', 'Please upload an image file only.');
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      Toast.error('File Too Large', 'Image must be under 5MB.');
      return;
    }
    const reader = new FileReader();
    reader.onload = e => {
      if (preview) {
        preview.src = e.target.result;
        preview.style.display = 'block';
      }
      if (zone) zone.querySelector('.upload-icon').textContent = '✅';
    };
    reader.readAsDataURL(file);
  };

  input.addEventListener('change', e => handleFile(e.target.files[0]));

  if (zone) {
    zone.addEventListener('click', () => input.click());
    zone.addEventListener('dragover', e => { e.preventDefault(); zone.classList.add('dragover'); });
    zone.addEventListener('dragleave', () => zone.classList.remove('dragover'));
    zone.addEventListener('drop', e => {
      e.preventDefault();
      zone.classList.remove('dragover');
      handleFile(e.dataTransfer.files[0]);
    });
  }
}

/* ── OTP Input ── */
function initOTPInput() {
  const inputs = document.querySelectorAll('.otp-input');
  inputs.forEach((input, idx) => {
    input.addEventListener('keyup', e => {
      if (e.key !== 'Backspace' && input.value && idx < inputs.length - 1) {
        inputs[idx + 1].focus();
      }
      if (e.key === 'Backspace' && idx > 0) {
        inputs[idx - 1].focus();
      }
    });
    input.addEventListener('paste', e => {
      const paste = e.clipboardData.getData('text').replace(/\D/g, '');
      paste.split('').forEach((char, i) => {
        if (inputs[idx + i]) inputs[idx + i].value = char;
      });
      e.preventDefault();
    });
  });
}

/* ── Star Rating ── */
function initStarRating(containerId, inputId) {
  const container = document.getElementById(containerId);
  const input     = document.getElementById(inputId);
  if (!container) return;

  const stars = container.querySelectorAll('.star');
  stars.forEach((star, i) => {
    star.addEventListener('click', () => {
      const val = i + 1;
      if (input) input.value = val;
      stars.forEach((s, j) => s.classList.toggle('active', j < val));
    });
    star.addEventListener('mouseenter', () => {
      stars.forEach((s, j) => s.classList.toggle('active', j <= i));
    });
  });

  container.addEventListener('mouseleave', () => {
    const val = parseInt(input?.value || '0');
    stars.forEach((s, j) => s.classList.toggle('active', j < val));
  });
}

/* ── Geolocation ── */
const Geo = {
  async getCurrentPosition() {
    return new Promise((resolve, reject) => {
      if (!navigator.geolocation) {
        reject(new Error('Geolocation not supported'));
        return;
      }
      navigator.geolocation.getCurrentPosition(resolve, reject, {
        enableHighAccuracy: true,
        timeout: 10000,
        maximumAge: 60000
      });
    });
  },

  async getAddressFromCoords(lat, lng) {
    try {
      const res = await fetch(`https://nominatim.openstreetmap.org/reverse?format=json&lat=${lat}&lon=${lng}`);
      const data = await res.json();
      return data.display_name;
    } catch {
      return `${lat.toFixed(6)}, ${lng.toFixed(6)}`;
    }
  }
};

/* ── Number Formatter ── */
const Format = {
  number: n => n >= 1000000 ? (n/1000000).toFixed(1)+'M' : n >= 1000 ? (n/1000).toFixed(1)+'K' : n.toString(),
  date: d => new Date(d).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' }),
  time: d => new Date(d).toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit' }),
  datetime: d => `${Format.date(d)} at ${Format.time(d)}`,
  timeAgo(d) {
    const diff = Date.now() - new Date(d);
    const mins  = Math.floor(diff / 60000);
    const hours = Math.floor(diff / 3600000);
    const days  = Math.floor(diff / 86400000);
    if (mins < 1)   return 'Just now';
    if (mins < 60)  return `${mins}m ago`;
    if (hours < 24) return `${hours}h ago`;
    if (days < 30)  return `${days}d ago`;
    return Format.date(d);
  }
};

/* ── Confirmation Dialog ── */
function confirm({ title, message, type = 'warning', onConfirm, confirmText = 'Confirm', cancelText = 'Cancel' }) {
  const existingModal = document.getElementById('confirm-modal');
  if (existingModal) existingModal.remove();

  const icons = { warning: '⚠️', danger: '🗑️', info: 'ℹ️', success: '✅' };
  const colors = { warning: 'amber', danger: 'danger', info: 'blue', success: 'green' };

  const overlay = document.createElement('div');
  overlay.id = 'confirm-modal';
  overlay.className = 'modal-overlay';
  overlay.innerHTML = `
    <div class="modal" style="max-width: 420px;">
      <div class="modal-header">
        <div style="display:flex;align-items:center;gap:10px;">
          <span style="font-size:1.3rem;">${icons[type]}</span>
          <h4 class="modal-title">${title}</h4>
        </div>
        <button class="modal-close" onclick="document.getElementById('confirm-modal').classList.remove('open');document.body.style.overflow=''">✕</button>
      </div>
      <div class="modal-body">
        <p style="color:var(--gray-600);font-size:0.9rem;line-height:1.6;">${message}</p>
      </div>
      <div class="modal-footer">
        <button class="btn btn-ghost" onclick="document.getElementById('confirm-modal').classList.remove('open');document.body.style.overflow=''">
          ${cancelText}
        </button>
        <button class="btn btn-${colors[type] === 'danger' ? 'danger' : 'primary'}" id="confirm-ok">
          ${confirmText}
        </button>
      </div>
    </div>
  `;

  document.body.appendChild(overlay);
  setTimeout(() => overlay.classList.add('open'), 10);
  document.body.style.overflow = 'hidden';

  overlay.querySelector('#confirm-ok').addEventListener('click', () => {
    overlay.classList.remove('open');
    document.body.style.overflow = '';
    if (onConfirm) onConfirm();
  });
}

/* ── Session Timeout Warning ── */
const SessionManager = {
  TIMEOUT: 28 * 60 * 1000, // 28 minutes
  WARNING: 2 * 60 * 1000,  // warn 2 min before
  timer: null,
  warnTimer: null,

  reset() {
    clearTimeout(this.timer);
    clearTimeout(this.warnTimer);
    this.warnTimer = setTimeout(() => {
      Toast.warning('Session Expiring', 'Your session will expire in 2 minutes. Save your work.');
    }, this.TIMEOUT - this.WARNING);
    this.timer = setTimeout(() => {
      window.location.href = '/CivicSense/logout';
    }, this.TIMEOUT);
  },

  init() {
    ['click', 'keydown', 'scroll', 'mousemove'].forEach(evt => {
      document.addEventListener(evt, () => this.reset(), { passive: true });
    });
    this.reset();
  }
};

/* ── Export Functions ── */
const Export = {
  toCSV(data, filename) {
    if (!data.length) return;
    const keys = Object.keys(data[0]);
    const csv  = [keys.join(','), ...data.map(row => keys.map(k => `"${row[k] ?? ''}"`).join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url  = URL.createObjectURL(blob);
    const a    = document.createElement('a');
    a.href = url; a.download = filename + '.csv'; a.click();
    URL.revokeObjectURL(url);
  },

  toPDF(elementId, filename) {
    const el = document.getElementById(elementId);
    if (!el) return;
    window.print();
  }
};

/* ── Initialize Everything on DOM Ready ── */
document.addEventListener('DOMContentLoaded', () => {
  Theme.init();
  Toast.init();
  Sidebar.init();
  Dropdown.init();
  Tabs.init();
  Animations.init();
  Counter.init();
  initOTPInput();

  // Close modal on ESC
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape') Modal.closeAll();
  });

  // Password toggle
  document.querySelectorAll('.password-toggle').forEach(btn => {
    btn.addEventListener('click', () => {
      const input = btn.previousElementSibling || document.getElementById(btn.dataset.target);
      if (!input) return;
      const isText = input.type === 'text';
      input.type = isText ? 'password' : 'text';
      btn.textContent = isText ? '👁' : '🙈';
    });
  });

  // Mobile sidebar overlay
  let overlay = document.querySelector('.sidebar-overlay');
  if (!overlay) {
    overlay = document.createElement('div');
    overlay.className = 'sidebar-overlay';
    overlay.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:299;opacity:0;pointer-events:none;transition:opacity 0.3s;';
    document.body.appendChild(overlay);
  }

  // Session timeout (only on authenticated pages)
  if (document.querySelector('.sidebar')) {
    SessionManager.init();
  }
});

// Global accessible
window.CivicSense = { Theme, Toast, Modal, Sidebar, API, Format, Export, FormValidator, Geo, confirm, setLoading };
