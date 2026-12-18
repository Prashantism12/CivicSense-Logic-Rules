<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Create Account — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/auth.css">
</head>
<body class="auth-body">

<div class="auth-wrapper" style="grid-template-columns:1fr 1.4fr;">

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
          Join <span class="auth-title-highlight">Hubballi-Dharwad</span><br>
          citizens making<br>our twin city better
        </h1>
        <p class="auth-left-desc">
          Your free account lets you report issues, track resolutions, give feedback, and see your city improve in real time.
        </p>

        <div class="perks-list">
          <div class="perk-item">
            <div class="perk-check">✓</div>
            <span>Report unlimited civic issues for free</span>
          </div>
          <div class="perk-item">
            <div class="perk-check">✓</div>
            <span>Live status updates for every complaint</span>
          </div>
          <div class="perk-item">
            <div class="perk-check">✓</div>
            <span>Before/after photo proof of resolution</span>
          </div>
          <div class="perk-item">
            <div class="perk-check">✓</div>
            <span>Earn points & appear on leaderboard</span>
          </div>
          <div class="perk-item">
            <div class="perk-check">✓</div>
            <span>Covers all 20 Hubballi-Dharwad wards</span>
          </div>
        </div>
      </div>
    </div>
  </div>

  <!-- ══ RIGHT PANEL ══ -->
  <div class="auth-right" style="overflow-y:auto;">
    <div class="auth-right-inner" style="max-width:480px;padding:40px 0;">

      <div class="auth-right-header">
        <div>
          <h2 class="auth-form-title">Create your account</h2>
          <p class="auth-form-sub">Already have one? <a href="${pageContext.request.contextPath}/login" class="auth-link">Sign in</a></p>
        </div>
        <button class="theme-toggle"><span aria-hidden="true">&#127769;</span></button>
      </div>

      <c:if test="${not empty error}"><div class="alert alert-error"><span>❌</span><span><c:out value="${error}"/></span></div></c:if>
      <c:if test="${not empty info}"><div class="alert alert-info"><span>ℹ️</span><span><c:out value="${info}"/></span></div></c:if>

      <!-- Step Indicator -->
        <div class="step-indicator" id="stepIndicator">
          <div class="step-item active" data-step="1">
            <div class="step-circle">1</div>
            <span>Personal</span>
          </div>
          <div class="step-line"></div>
          <div class="step-item" data-step="2">
            <div class="step-circle">2</div>
            <span>Account</span>
          </div>
          <div class="step-line"></div>
          <div class="step-item" data-step="3">
            <div class="step-circle">3</div>
            <span>Verify</span>
          </div>
        </div>

      <!-- Registration Form -->
      <form id="registerForm" action="${pageContext.request.contextPath}/register" method="POST" novalidate>
        <input type="hidden" name="action" value="create">

        <!-- Step 1: Personal Info -->
        <div class="form-step active" id="step1">
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">First Name *</label>
              <div class="input-group">
                <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2M12 11a4 4 0 100-8 4 4 0 000 8z"/></svg>
                <input type="text" name="firstName" id="firstName" value="${param.firstName}" class="form-control" placeholder="Rajesh" required>
              </div>
            </div>
            <div class="form-group">
              <label class="form-label">Last Name *</label>
              <input type="text" name="lastName" id="lastName" value="${param.lastName}" class="form-control" placeholder="Kumar" required>
            </div>
          </div>

          <div class="form-group">
            <label class="form-label">Mobile Number *</label>
            <div class="input-group">
              <span class="input-prefix">+91</span>
              <input type="tel" name="mobile" id="mobile" value="${param.mobile}" class="form-control" style="padding-left:48px;" placeholder="9876543210" maxlength="10" pattern="[6-9][0-9]{9}" required>
            </div>
            <span class="form-hint">Used for OTP and issue updates via SMS</span>
          </div>

          <div class="form-group">
            <label class="form-label">Ward (Hubballi-Dharwad) *</label>
            <div class="input-group">
              <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17.657 16.657L13.414 20.9a2 2 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/><circle cx="12" cy="11" r="3"/></svg>
              <select name="ward" id="ward" class="form-control" style="padding-left:40px;" required>
                <option value="">Select your ward</option>
                <optgroup label="Dharwad">
                  <c:forEach var="w" items="${hdmcWards}"><c:if test="${w.city == 'Dharwad'}"><option value="${w.label}" ${param.ward == w.label ? 'selected' : ''}>Ward ${w.number} – ${w.locality}</option></c:if></c:forEach>
                </optgroup>
                <optgroup label="Hubballi">
                  <c:forEach var="w" items="${hdmcWards}"><c:if test="${w.city == 'Hubballi'}"><option value="${w.label}" ${param.ward == w.label ? 'selected' : ''}>Ward ${w.number} – ${w.locality}</option></c:if></c:forEach>
                </optgroup>
              </select>
            </div>
          </div>

          <button type="button" class="btn btn-primary w-full" onclick="nextStep(2)" style="justify-content:center;margin-top:8px;">
            Continue
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
          </button>
        </div>

        <!-- Step 2: Account Info -->
        <div class="form-step" id="step2" style="display:none;">
          <div class="form-group">
            <label class="form-label">Email Address *</label>
            <div class="input-group">
              <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
              <input type="email" name="email" id="regEmail" value="<c:out value='${param.email}'/>" class="form-control" placeholder="your@email.com" required>
            </div>
          </div>

          <p style="font-size:0.82rem;color:var(--gray-500);margin:4px 0 16px;">
            No password needed. We will e-mail you a 6-digit code to verify this address, and every time you sign in.
          </p>

          <label class="checkbox-label" style="margin-bottom:16px;">
            <input type="checkbox" id="agreeTerms" required class="checkbox-input">
            <span class="checkbox-custom"></span>
            <span style="font-size:0.85rem;color:var(--gray-600);">I agree to the <a href="#" class="auth-link">Terms of Service</a> and <a href="#" class="auth-link">Privacy Policy</a></span>
          </label>

          <label class="checkbox-label" style="margin-bottom:20px;">
            <input type="checkbox" name="notifications" class="checkbox-input" checked>
            <span class="checkbox-custom"></span>
            <span style="font-size:0.85rem;color:var(--gray-600);">Send me SMS/WhatsApp updates for my complaints</span>
          </label>

          <div class="flex gap-3">
            <button type="button" class="btn btn-ghost" onclick="prevStep(1)" style="flex:0 0 auto;">← Back</button>
            <button type="button" class="btn btn-primary w-full" onclick="submitRegistration()" style="justify-content:center;">
              Create Account
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
            </button>
          </div>
        </div>

      </form>

      <!-- Step 3: Email verification (server sends the OTP) -->
      <div id="verifyPanel" style="display:none;">
        <form action="${pageContext.request.contextPath}/register" method="POST" id="verifyForm">
          <input type="hidden" name="action" value="verify">
          <div style="text-align:center;padding:8px 0 4px;">
            <div style="font-size:3rem;margin-bottom:12px;">📧</div>
            <h3 style="font-size:1.2rem;font-weight:700;margin-bottom:8px;">Check your email</h3>
            <p style="font-size:.875rem;color:var(--gray-500);margin-bottom:12px;">We sent a 6-digit code to <strong><c:out value="${verifyEmail}"/></strong>. Enter it below to finish signing up.</p>
          </div>
          <div class="otp-inputs" id="regOtpInputs">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric" autocomplete="one-time-code">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
            <input type="text" class="otp-input" maxlength="1" inputmode="numeric">
          </div>
          <input type="hidden" name="otp" id="otpValue">
          <button type="submit" class="btn btn-primary w-full" style="justify-content:center;margin-top:16px;" onclick="return collectOTP()">✓ Verify &amp; Complete Registration</button>
        </form>
        <form action="${pageContext.request.contextPath}/register" method="POST" style="text-align:center;margin-top:14px;font-size:.8rem;color:var(--gray-400);">
          <input type="hidden" name="action" value="resend">
          Didn't get it? <button type="submit" class="auth-link" id="resendRegBtn" disabled>Resend in <span id="regTimer">60</span>s</button>
        </form>
        <p style="text-align:center;font-size:.75rem;color:var(--gray-400);margin-top:10px;">Also check your spam folder. The code is valid for 10 minutes.</p>
      </div>


    </div>
  </div>
</div>

<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
let currentStep = 1;

function nextStep(step) {
  if (!validateStep(currentStep)) return;
  document.getElementById('step' + (currentStep) + '').style.display = 'none';
  document.getElementById('step' + (step) + '').style.display = 'block';
  currentStep = step;
  updateStepIndicator(step);
}

function prevStep(step) {
  document.getElementById('step' + (currentStep) + '').style.display = 'none';
  document.getElementById('step' + (step) + '').style.display = 'block';
  currentStep = step;
  updateStepIndicator(step);
}

function updateStepIndicator(step) {
  document.querySelectorAll('.step-item').forEach(item => {
    const n = parseInt(item.dataset.step);
    item.classList.toggle('active', n === step);
    item.classList.toggle('done', n < step);
  });
}

function validateStep(step) {
  if (step === 1) {
    const fn = document.getElementById('firstName').value.trim();
    const ln = document.getElementById('lastName').value.trim();
    const mob = document.getElementById('mobile').value.trim();
    const ward = document.getElementById('ward').value;
    if (!fn || !ln) { CivicSense.Toast.error('Name required', 'Please enter your first and last name.'); return false; }
    if (!/^[6-9]\d{9}$/.test(mob)) { CivicSense.Toast.error('Invalid Mobile', 'Enter a valid 10-digit Indian mobile number.'); return false; }
    if (!ward) { CivicSense.Toast.error('Ward required', 'Please select your ward.'); return false; }
    return true;
  }
  if (step === 2) {
    const email = document.getElementById('regEmail').value.trim();
    const terms = document.getElementById('agreeTerms').checked;
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { CivicSense.Toast.error('Invalid Email', 'Enter a valid email address.'); return false; }
    if (!terms) { CivicSense.Toast.error('Terms Required', 'You must agree to the Terms of Service.'); return false; }
    return true;
  }
  return true;
}

function submitRegistration() {
  if (!validateStep(2)) return;
  document.getElementById('registerForm').submit();      // server validates, creates the account and e-mails the OTP
}

function collectOTP() {
  var otp = [].slice.call(document.querySelectorAll('#regOtpInputs .otp-input')).map(function(i){ return i.value; }).join('');
  if (otp.length !== 6) { CivicSense.Toast.error('Incomplete code', 'Please enter all 6 digits.'); return false; }
  document.getElementById('otpValue').value = otp;
  return true;
}

var regTimer;
function startRegTimer() {
  var secs = 60, el = document.getElementById('regTimer'), btn = document.getElementById('resendRegBtn');
  clearInterval(regTimer);
  regTimer = setInterval(function () {
    secs--; if (el) el.textContent = secs;
    if (secs <= 0) { clearInterval(regTimer); btn.disabled = false; btn.textContent = 'Resend code'; }
  }, 1000);
}

function showVerifyStep() {
  document.getElementById('registerForm').style.display = 'none';
  document.getElementById('verifyPanel').style.display = 'block';
  updateStepIndicator(3);
  startRegTimer();
}
<c:if test="${showVerify == true}">
window.addEventListener('load', showVerifyStep);
</c:if>
<c:if test="${showVerify != true && not empty error}">
window.addEventListener('load', function(){ if (!document.getElementById('firstName').value) return; });
</c:if>
</script>
</body>
</html>
