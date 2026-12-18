<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Sign In — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/auth.css">
  <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/static/images/logo.svg">
</head>
<body class="auth-body">

<div class="auth-wrapper">

  <!-- ══ LEFT PANEL ══ -->
  <div class="auth-left">
    <div class="auth-left-bg"></div>
    <div class="auth-left-grid"></div>
    <div class="auth-left-content">
      <a href="${pageContext.request.contextPath}/" class="auth-brand">
        <svg width="44" height="44" viewBox="0 0 40 40" fill="none">
          <rect width="40" height="40" rx="10" fill="rgba(255,255,255,0.15)"/>
          <path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="rgba(255,255,255,0.8)"/>
          <path d="M20 12L25 16.5V22C25 25 22.8 27.5 20 28.5C17.2 27.5 15 25 15 22V16.5L20 12Z" fill="white"/>
          <circle cx="20" cy="21" r="3" fill="#F59E0B"/>
        </svg>
        <span class="auth-brand-name">CivicSense</span>
      </a>

      <div class="auth-left-main">
        <h1 class="auth-left-title">
          Welcome back to<br>
          <span class="auth-title-highlight">Hubballi-Dharwad's</span><br>
          civic platform
        </h1>
        <p class="auth-left-desc">
          Sign in to track your complaints, report new issues, and see the impact of your civic participation.
        </p>

        <div class="auth-impact-cards">
          <div class="impact-card">
            <div class="impact-icon">📍</div>
            <div class="impact-text">
              <strong>20</strong>
              <span>Wards covered</span>
            </div>
          </div>
          <div class="impact-card">
            <div class="impact-icon">✅</div>
            <div class="impact-text">
              <strong>2</strong>
              <span>Twin cities</span>
            </div>
          </div>
          <div class="impact-card">
            <div class="impact-icon">⚡</div>
            <div class="impact-text">
              <strong>24×7</strong>
              <span>Complaint tracking</span>
            </div>
          </div>
        </div>
      </div>

      <div class="auth-testimonial">
        <p>No password to remember. Enter your e-mail, type the 6-digit code we send you, and you are in.</p>
      </div>
    </div>
  </div>

  <!-- ══ RIGHT PANEL ══ -->
  <div class="auth-right">
    <div class="auth-right-inner">

      <div class="auth-right-header">
        <div>
          <h2 class="auth-form-title">Sign in</h2>
          <p class="auth-form-sub">Don't have an account? <a href="${pageContext.request.contextPath}/register" class="auth-link">Create one free</a></p>
        </div>
        <button class="theme-toggle" title="Toggle theme">
          <span class="theme-icon">🌙</span>
        </button>
      </div>

      <c:set var="roleSel" value="${empty selectedRole ? 'CITIZEN' : selectedRole}"/>

      <!-- Role Selector -->
      <div class="role-tabs" id="roleTabs">
        <button type="button" class="role-tab ${roleSel == 'CITIZEN' ? 'active' : ''}" data-role="citizen" ${showOtp == true ? 'disabled' : ''} onclick="setRole('citizen', this)">
          <span class="role-tab-icon">👤</span><span>Citizen</span>
        </button>
        <button type="button" class="role-tab ${roleSel == 'EMPLOYEE' ? 'active' : ''}" data-role="employee" ${showOtp == true ? 'disabled' : ''} onclick="setRole('employee', this)">
          <span class="role-tab-icon">🔧</span><span>Employee</span>
        </button>
        <button type="button" class="role-tab ${roleSel == 'ADMIN' ? 'active' : ''}" data-role="admin" ${showOtp == true ? 'disabled' : ''} onclick="setRole('admin', this)">
          <span class="role-tab-icon">🛡️</span><span>Admin</span>
        </button>
        <button type="button" class="role-tab ${roleSel == 'SUPER_ADMIN' ? 'active' : ''}" data-role="superadmin" ${showOtp == true ? 'disabled' : ''} onclick="setRole('superadmin', this)">
          <span class="role-tab-icon">👑</span><span>Super Admin</span>
        </button>
      </div>

      <!-- Error / Success Messages -->
      <c:if test="${not empty error}">
        <div class="alert alert-error"><span>❌</span><span><c:out value="${error}"/></span></div>
      </c:if>
      <c:if test="${not empty success}">
        <div class="alert alert-success"><span>✅</span><span><c:out value="${success}"/></span></div>
      </c:if>
      <c:if test="${not empty info}">
        <div class="alert alert-info"><span>ℹ️</span><span><c:out value="${info}"/></span></div>
      </c:if>

      <c:choose>
      <c:when test="${showOtp != true}">
      <!-- STEP 1: e-mail only (no password) -->
      <form id="loginForm" action="${pageContext.request.contextPath}/login" method="POST" autocomplete="off" novalidate>
        <input type="hidden" name="action" value="request">
        <input type="hidden" name="role" id="roleInput" value="${roleSel == 'SUPER_ADMIN' ? 'superadmin' : fn:toLowerCase(roleSel)}">

        <div class="form-group" style="margin-bottom:18px;">
          <label class="form-label" for="email">Email Address</label>
          <div class="input-group">
            <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
            <input type="email" name="email" id="email" value="<c:out value='${emailValue}'/>" class="form-control" placeholder="Your registered e-mail" required autocomplete="email" autofocus>
          </div>
          <p style="font-size:0.78rem;color:var(--gray-400);margin-top:6px;" id="roleHint">We will e-mail a 6-digit verification code to this address.</p>
        </div>

        <button type="submit" class="btn btn-primary w-full btn-lg" id="loginBtn" style="margin-top:6px;justify-content:center;">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 3h4a2 2 0 012 2v14a2 2 0 01-2 2h-4M10 17l5-5-5-5M15 12H3"/></svg>
          Send verification code
        </button>
      </form>
      </c:when>
      <c:otherwise>
      <!-- STEP 2: enter the code from the e-mail -->
      <form id="otpForm" action="${pageContext.request.contextPath}/login" method="POST" autocomplete="off">
        <input type="hidden" name="action" value="verify">
        <input type="hidden" name="otp" id="otpValue">
        <div class="otp-section">
          <div class="otp-header">
            <div class="otp-icon">✉️</div>
            <div>
              <div style="font-weight:600;font-size:0.9rem;">Check your e-mail</div>
              <div style="font-size:0.8rem;color:var(--gray-500);">Code sent to <strong><c:out value="${otpEmail}"/></strong></div>
            </div>
          </div>
          <div class="otp-inputs" id="otpInputs">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric" autocomplete="one-time-code">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
          </div>
          <button type="submit" class="btn btn-primary w-full" style="justify-content:center;">Verify &amp; Sign In</button>
        </div>
      </form>
      <div style="display:flex;justify-content:space-between;margin-top:14px;font-size:0.8rem;">
        <form action="${pageContext.request.contextPath}/login" method="POST" style="display:inline;">
          <input type="hidden" name="action" value="resend">
          <button type="submit" class="auth-link" id="resendBtn" disabled>Resend code (<span id="otpTimer">30</span>s)</button>
        </form>
        <form action="${pageContext.request.contextPath}/login" method="POST" style="display:inline;">
          <input type="hidden" name="action" value="change">
          <button type="submit" class="auth-link">Use a different e-mail</button>
        </form>
      </div>
      </c:otherwise>
      </c:choose>

      <div class="auth-footer-links">
        <span style="font-size:0.78rem;color:var(--gray-400);">By signing in, you agree to our</span>
        <a href="#" class="auth-link" style="font-size:0.78rem;">Terms</a>
        <span style="color:var(--gray-300);">·</span>
        <a href="#" class="auth-link" style="font-size:0.78rem;">Privacy</a>
      </div>
    </div>
  </div>
</div>

<!-- Toast -->
<div class="toast-container"></div>

<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
  var hints = {
    citizen: 'We will e-mail a 6-digit verification code to this address.',
    employee: 'Use the e-mail address your administrator registered for you.',
    admin: 'Use the e-mail address registered for your admin account.',
    superadmin: 'Use the e-mail address registered for the Super Admin account.'
  };
  function setRole(role, btn) {
    document.querySelectorAll('.role-tab').forEach(function (b) { b.classList.remove('active'); });
    btn.classList.add('active');
    var r = document.getElementById('roleInput'); if (r) r.value = role;
    var h = document.getElementById('roleHint'); if (h) h.textContent = hints[role] || hints.citizen;
  }

  // 6 boxes -> one hidden value; paste and auto-advance supported
  (function () {
    var boxes = document.querySelectorAll('.otp-input');
    if (!boxes.length) return;
    boxes[0].focus();
    boxes.forEach(function (box, i) {
      box.addEventListener('input', function () {
        box.value = box.value.replace(/\D/g, '').slice(0, 1);
        if (box.value && i < boxes.length - 1) boxes[i + 1].focus();
      });
      box.addEventListener('keydown', function (e) {
        if (e.key === 'Backspace' && !box.value && i > 0) boxes[i - 1].focus();
      });
      box.addEventListener('paste', function (e) {
        var t = (e.clipboardData || window.clipboardData).getData('text').replace(/\D/g, '').slice(0, 6);
        if (!t) return;
        e.preventDefault();
        t.split('').forEach(function (ch, k) { if (boxes[k]) boxes[k].value = ch; });
        (boxes[Math.min(t.length, boxes.length - 1)]).focus();
      });
    });
    document.getElementById('otpForm').addEventListener('submit', function (e) {
      var code = Array.prototype.map.call(boxes, function (b) { return b.value; }).join('');
      if (code.length < 6) { e.preventDefault(); CivicSense.Toast.error('Incomplete code', 'Please enter all 6 digits.'); return; }
      document.getElementById('otpValue').value = code;
    });
    var secs = 30, el = document.getElementById('otpTimer'), rb = document.getElementById('resendBtn');
    var t = setInterval(function () {
      secs--; if (el) el.textContent = secs;
      if (secs <= 0) { clearInterval(t); rb.disabled = false; rb.textContent = 'Resend code'; }
    }, 1000);
  })();
</script>
</body>
</html>
