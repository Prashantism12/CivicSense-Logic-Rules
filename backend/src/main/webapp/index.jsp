<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="description" content="CivicSense — Report, track and resolve civic issues in Hubballi-Dharwad. A smart geo-enabled platform connecting citizens with city authorities.">
  <title>CivicSense — Smart Civic Issue Resolution Platform</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/landing.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.css">
  <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/static/images/logo.svg">
</head>
<body>

<!-- ════════ TOP NAVIGATION ════════ -->
<nav class="landing-nav" id="mainNav">
  <div class="container flex items-center justify-between" style="height:64px;">
    <a href="/" class="topbar-brand">
      <svg class="brand-logo" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
        <rect width="40" height="40" rx="10" fill="#1E4D7B"/>
        <path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="#3B82F6"/>
        <path d="M20 12L25 16.5V22C25 25 22.8 27.5 20 28.5C17.2 27.5 15 25 15 22V16.5L20 12Z" fill="white" opacity="0.9"/>
        <circle cx="20" cy="21" r="3" fill="#F59E0B"/>
      </svg>
      <span class="brand-name">CivicSense</span>
    </a>

    <div class="landing-nav-links">
      <a href="#features" class="nav-link">Features</a>
      <a href="#how-it-works" class="nav-link">How It Works</a>
      <a href="#stats" class="nav-link">Impact</a>
      <a href="#map-preview" class="nav-link">Live Map</a>
      <a href="/CivicSense/contact" class="nav-link">Contact</a>
    </div>

    <div class="flex items-center gap-3">
      <button class="theme-toggle" title="Toggle theme">
        <span aria-hidden="true">&#127769;</span>
      </button>
      <a href="${pageContext.request.contextPath}/login" class="btn btn-ghost btn-sm">Sign In</a>
      <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-sm">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>
        Report Issue
      </a>
      <button class="mobile-menu-btn" onclick="toggleMobileMenu()">
        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 12h18M3 6h18M3 18h18"/></svg>
      </button>
    </div>
  </div>
</nav>

<!-- Mobile Menu -->
<div class="mobile-menu" id="mobileMenu">
  <a href="#features" onclick="toggleMobileMenu()">Features</a>
  <a href="#how-it-works" onclick="toggleMobileMenu()">How It Works</a>
  <a href="#stats" onclick="toggleMobileMenu()">Impact</a>
  <a href="${pageContext.request.contextPath}/login" onclick="toggleMobileMenu()">Sign In</a>
  <a href="${pageContext.request.contextPath}/register" class="btn btn-primary">Get Started Free</a>
</div>

<!-- ════════ HERO SECTION ════════ -->
<section class="hero-section" id="home">
  <div class="hero-bg-grid"></div>
  <div class="hero-glow"></div>
  <div class="hero-glow-2"></div>

  <!-- Floating particles -->
  <div class="hero-particles" id="particles"></div>

  <div class="container hero-container">
    <div class="hero-content animate-slide-up">
      <div class="hero-badge">
        <span class="dot"></span>
        <span>Now serving Hubballi-Dharwad — Join 12,000+ active citizens</span>
      </div>

      <h1 class="hero-title">
        Fix Your City,<br>
        <span class="highlight">One Report</span><br>
        at a Time.
      </h1>

      <p class="hero-subtitle">
        CivicSense connects Hubballi-Dharwad citizens directly to city departments. Report potholes, garbage, broken streetlights, and more — with real-time tracking, AI validation, and guaranteed follow-through.
      </p>

      <div class="hero-actions">
        <a href="${pageContext.request.contextPath}/citizen/report" class="btn btn-amber btn-lg">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 5v14M5 12h14"/></svg>
          Report an Issue
        </a>
        <a href="${pageContext.request.contextPath}/public/map" class="btn btn-secondary btn-lg" style="background:rgba(255,255,255,0.1);color:white;border-color:rgba(255,255,255,0.2);">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-.553-.894L15 4m0 13V4m0 0L9 7"/></svg>
          View Live Map
        </a>
      </div>

      <div class="hero-stats">
        <div class="hero-stat">
          <div class="hero-stat-value" data-count="48291">0</div>
          <div class="hero-stat-label">Issues Reported</div>
        </div>
        <div class="hero-stat-divider"></div>
        <div class="hero-stat">
          <div class="hero-stat-value" data-count="39847">0</div>
          <div class="hero-stat-label">Resolved</div>
        </div>
        <div class="hero-stat-divider"></div>
        <div class="hero-stat">
          <div class="hero-stat-value" data-count="12431">0</div>
          <div class="hero-stat-label">Active Citizens</div>
        </div>
        <div class="hero-stat-divider"></div>
        <div class="hero-stat">
          <div class="hero-stat-value"><span data-count="83">0</span>%</div>
          <div class="hero-stat-label">Resolution Rate</div>
        </div>
      </div>
    </div>

    <!-- Hero Visual -->
    <div class="hero-visual animate-fade-in stagger-2">
      <div class="hero-phone-mockup">
        <div class="phone-notch"></div>
        <div class="phone-screen">
          <!-- Live complaint feed simulation -->
          <div class="live-feed-header">
            <span class="live-dot"></span>
            <span>Live Issues — Hubballi-Dharwad</span>
          </div>
          <div class="live-feed" id="liveFeed">
            <div class="feed-item">
              <div class="feed-icon road">🚧</div>
              <div class="feed-info">
                <div class="feed-title">Pothole on MG Road</div>
                <div class="feed-meta">Vidyanagar · 2 min ago</div>
              </div>
              <span class="badge badge-pending" style="font-size:0.6rem;">Pending</span>
            </div>
            <div class="feed-item">
              <div class="feed-icon garbage">🗑️</div>
              <div class="feed-info">
                <div class="feed-title">Garbage Overflow</div>
                <div class="feed-meta">Keshwapur · 5 min ago</div>
              </div>
              <span class="badge badge-assigned" style="font-size:0.6rem;">Assigned</span>
            </div>
            <div class="feed-item">
              <div class="feed-icon light">💡</div>
              <div class="feed-info">
                <div class="feed-title">Street Light Out</div>
                <div class="feed-meta">Saptapur · Resolved ✅</div>
              </div>
              <span class="badge badge-resolved" style="font-size:0.6rem;">Done</span>
            </div>
            <div class="feed-item">
              <div class="feed-icon water">💧</div>
              <div class="feed-info">
                <div class="feed-title">Water Leakage</div>
                <div class="feed-meta">Saidapur · 12 min ago</div>
              </div>
              <span class="badge badge-inprogress" style="font-size:0.6rem;">Active</span>
            </div>
          </div>

          <!-- Mini Map in phone -->
          <div class="phone-map-preview">
            <div class="map-dot dot-red" style="top:30%;left:40%;"></div>
            <div class="map-dot dot-green" style="top:50%;left:65%;"></div>
            <div class="map-dot dot-amber" style="top:65%;left:35%;"></div>
            <div class="map-dot dot-blue" style="top:25%;left:70%;"></div>
            <div class="map-label">Hubballi-Dharwad City</div>
          </div>
        </div>
      </div>

      <!-- Floating Stats Cards -->
      <div class="floating-card card-1">
        <div class="fc-icon">⚡</div>
        <div>
          <div class="fc-value">4.2h</div>
          <div class="fc-label">Avg Response Time</div>
        </div>
      </div>
      <div class="floating-card card-2">
        <div class="fc-icon">🏆</div>
        <div>
          <div class="fc-value">#1</div>
          <div class="fc-label">In Karnataka</div>
        </div>
      </div>
    </div>
  </div>

  <!-- Scroll indicator -->
  <div class="scroll-indicator">
    <div class="scroll-dot"></div>
  </div>
</section>

<!-- ════════ TRUSTED BY SECTION ════════ -->
<section class="trusted-section">
  <div class="container">
    <p class="trusted-label">Trusted by departments across Hubballi-Dharwad</p>
    <div class="trusted-logos">
      <div class="dept-pill">🏗️ HDMC Roads</div>
      <div class="dept-pill">💧 HDMC Water Works</div>
      <div class="dept-pill">⚡ HESCOM</div>
      <div class="dept-pill">🗑️ Solid Waste Management</div>
      <div class="dept-pill">🌿 Parks & Gardens</div>
      <div class="dept-pill">🏥 Public Health</div>
    </div>
  </div>
</section>

<!-- ════════ FEATURES SECTION ════════ -->
<section class="features-section" id="features">
  <div class="container">
    <div class="section-header text-center" style="margin-bottom:60px;">
      <p class="section-eyebrow">Platform Features</p>
      <h2 class="section-title">Everything a smart city needs</h2>
      <p class="section-subtitle" style="margin:0 auto;">
        From AI-powered image validation to automated escalation — CivicSense brings enterprise-grade civic management to every ward in Hubballi-Dharwad.
      </p>
    </div>

    <div class="features-grid">
      <div class="feature-card" data-animate>
        <div class="feature-icon" style="background:#EFF6FF;color:#3B82F6;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/><circle cx="12" cy="11" r="3"/></svg>
        </div>
        <h3 class="feature-title">Geo-Tagged Complaints</h3>
        <p class="feature-desc">Every issue is automatically pinned to GPS coordinates on an interactive map. No ambiguity — exact location, every time.</p>
        <div class="feature-tag">GPS + OpenStreetMap</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.05s;">
        <div class="feature-icon" style="background:#FEF3C7;color:#D97706;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 3H5a2 2 0 00-2 2v4m6-6h10a2 2 0 012 2v4M9 3v18m0 0h10a2 2 0 002-2V9M9 21H5a2 2 0 01-2-2V9m0 0h18"/></svg>
        </div>
        <h3 class="feature-title">AI Image Validation</h3>
        <p class="feature-desc">Advanced AI instantly filters out selfies, memes, and irrelevant uploads — ensuring only genuine civic issues get through.</p>
        <div class="feature-tag">Computer Vision</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.1s;">
        <div class="feature-icon" style="background:#D1FAE5;color:#065F46;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"/></svg>
        </div>
        <h3 class="feature-title">Real-Time Tracking</h3>
        <p class="feature-desc">Follow your complaint from submission to resolution with a live status timeline — no more wondering what happened to your report.</p>
        <div class="feature-tag">Live Updates</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.15s;">
        <div class="feature-icon" style="background:#EDE9FE;color:#7C3AED;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
        </div>
        <h3 class="feature-title">Auto-Escalation</h3>
        <p class="feature-desc">If an issue stays unresolved past the SLA, it automatically escalates — from officer to department head to city admin. No issue falls through the cracks.</p>
        <div class="feature-tag">SLA Enforcement</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.2s;">
        <div class="feature-icon" style="background:#FCE7F3;color:#9D174D;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"/></svg>
        </div>
        <h3 class="feature-title">AI Chatbot</h3>
        <p class="feature-desc">Just describe your problem. Our chatbot extracts details, detects the category, and fills the complaint form automatically.</p>
        <div class="feature-tag">Conversational AI</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.25s;">
        <div class="feature-icon" style="background:#CFFAFE;color:#0E7490;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 3.055A9.001 9.001 0 1020.945 13H11V3.055z"/><path d="M20.488 9H15V3.512A9.025 9.025 0 0120.488 9z"/></svg>
        </div>
        <h3 class="feature-title">Analytics Dashboard</h3>
        <p class="feature-desc">City officials get powerful charts on complaint trends, department performance, and ward-wise resolution rates — enabling data-driven governance.</p>
        <div class="feature-tag">Data Intelligence</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.3s;">
        <div class="feature-icon" style="background:#FEE2E2;color:#991B1B;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0"/></svg>
        </div>
        <h3 class="feature-title">Multi-Channel Alerts</h3>
        <p class="feature-desc">Get notified via SMS, WhatsApp, and push notifications at every stage — assignment, progress, and resolution.</p>
        <div class="feature-tag">SMS · WhatsApp · Push</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.35s;">
        <div class="feature-icon" style="background:#F0FDF4;color:#166534;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2M12 11a4 4 0 100-8 4 4 0 000 8zM23 21v-2a4 4 0 00-3-3.87M16 3.13a4 4 0 010 7.75"/></svg>
        </div>
        <h3 class="feature-title">Duplicate Detection</h3>
        <p class="feature-desc">Before submitting, we search nearby complaints using GPS + AI similarity scoring. Citizens can support an existing report instead of creating duplicates.</p>
        <div class="feature-tag">Smart Deduplication</div>
      </div>

      <div class="feature-card" data-animate style="animation-delay:0.4s;">
        <div class="feature-icon" style="background:#FFF7ED;color:#9A3412;">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 5h12M9 3v2m1.048 9.5A18.022 18.022 0 016.412 9m6.088 9h7M11 21l5-10 5 10M12.751 5C11.783 10.77 8.07 15.61 3 18.129"/></svg>
        </div>
        <h3 class="feature-title">Kannada Support</h3>
        <p class="feature-desc">Full bilingual interface in English and ಕನ್ನಡ — because every citizen of Hubballi-Dharwad deserves to be heard in their language.</p>
        <div class="feature-tag">ಕನ್ನಡ · English</div>
      </div>
    </div>
  </div>
</section>

<!-- ════════ HOW IT WORKS ════════ -->
<section class="how-section" id="how-it-works">
  <div class="container">
    <div class="section-header text-center" style="margin-bottom:60px;">
      <p class="section-eyebrow">Simple Process</p>
      <h2 class="section-title">From report to resolution in 3 steps</h2>
    </div>

    <div class="how-steps">
      <div class="how-step" data-animate>
        <div class="step-number">01</div>
        <div class="step-icon-wrap">
          <div class="step-icon">📸</div>
        </div>
        <div class="step-content">
          <h3 class="step-title">Report the Issue</h3>
          <p class="step-desc">Open CivicSense, snap a photo, describe the problem. AI validates the image and GPS auto-captures the exact location. Done in under 30 seconds.</p>
          <div class="step-tags">
            <span>Photo Upload</span>
            <span>GPS Location</span>
            <span>AI Validation</span>
          </div>
        </div>
      </div>

      <div class="step-connector">
        <svg viewBox="0 0 60 20" fill="none"><path d="M0 10 Q30 0 60 10" stroke="#E5E7EB" stroke-width="2" stroke-dasharray="4 4"/><polygon points="56,7 60,10 56,13" fill="#9CA3AF"/></svg>
      </div>

      <div class="how-step" data-animate style="animation-delay:0.15s;">
        <div class="step-number">02</div>
        <div class="step-icon-wrap">
          <div class="step-icon">⚙️</div>
        </div>
        <div class="step-content">
          <h3 class="step-title">Automatic Assignment</h3>
          <p class="step-desc">The system detects the category, selects the right department, and assigns the lowest-workload officer automatically — no manual intervention needed.</p>
          <div class="step-tags">
            <span>Smart Routing</span>
            <span>Workload Balancing</span>
            <span>Priority Setting</span>
          </div>
        </div>
      </div>

      <div class="step-connector">
        <svg viewBox="0 0 60 20" fill="none"><path d="M0 10 Q30 0 60 10" stroke="#E5E7EB" stroke-width="2" stroke-dasharray="4 4"/><polygon points="56,7 60,10 56,13" fill="#9CA3AF"/></svg>
      </div>

      <div class="how-step" data-animate style="animation-delay:0.3s;">
        <div class="step-number">03</div>
        <div class="step-icon-wrap">
          <div class="step-icon">✅</div>
        </div>
        <div class="step-content">
          <h3 class="step-title">Track & Verify</h3>
          <p class="step-desc">Watch real-time status updates. When work is complete, review the before/after proof images and confirm — only then is the complaint officially closed.</p>
          <div class="step-tags">
            <span>Live Timeline</span>
            <span>Proof Images</span>
            <span>Citizen Verification</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- ════════ STATS SECTION ════════ -->
<section class="stats-section" id="stats">
  <div class="container">
    <div class="stats-inner">
      <div class="section-header" style="margin-bottom:40px;">
        <p class="section-eyebrow" style="color:var(--amber-400);">Platform Impact</p>
        <h2 class="section-title" style="color:white;">Numbers that matter</h2>
        <p class="section-subtitle" style="color:rgba(255,255,255,0.6);">
          Real results from real citizens. CivicSense is making Hubballi-Dharwad measurably better, one complaint at a time.
        </p>
      </div>

      <div class="stats-grid">
        <div class="big-stat" data-animate>
          <div class="big-stat-value"><span data-count="48291">0</span></div>
          <div class="big-stat-label">Total Complaints Filed</div>
          <div class="big-stat-bar"><div class="bar-fill" style="width:95%;"></div></div>
        </div>
        <div class="big-stat" data-animate style="animation-delay:0.1s;">
          <div class="big-stat-value"><span data-count="39847">0</span></div>
          <div class="big-stat-label">Issues Resolved</div>
          <div class="big-stat-bar"><div class="bar-fill" style="width:83%;"></div></div>
        </div>
        <div class="big-stat" data-animate style="animation-delay:0.2s;">
          <div class="big-stat-value" style="color:var(--amber-400);"><span data-count="4">0</span>.2h</div>
          <div class="big-stat-label">Average Response Time</div>
          <div class="big-stat-bar"><div class="bar-fill" style="width:70%;background:var(--amber-400);"></div></div>
        </div>
        <div class="big-stat" data-animate style="animation-delay:0.3s;">
          <div class="big-stat-value"><span data-count="9">0</span> Depts</div>
          <div class="big-stat-label">City Departments Active</div>
          <div class="big-stat-bar"><div class="bar-fill" style="width:90%;"></div></div>
        </div>
      </div>

      <div class="category-breakdown" style="margin-top:48px;">
        <h3 style="color:white;font-size:1rem;margin-bottom:20px;opacity:0.8;">Complaints by Category</h3>
        <div class="cat-bar-list">
          <div class="cat-bar-item">
            <div class="cat-bar-label">🚧 Road Damage</div>
            <div class="cat-bar-track"><div class="cat-bar-fill" style="width:78%;background:#EF4444;"></div></div>
            <span class="cat-bar-pct">78%</span>
          </div>
          <div class="cat-bar-item">
            <div class="cat-bar-label">🗑️ Garbage</div>
            <div class="cat-bar-track"><div class="cat-bar-fill" style="width:62%;background:#10B981;"></div></div>
            <span class="cat-bar-pct">62%</span>
          </div>
          <div class="cat-bar-item">
            <div class="cat-bar-label">💡 Street Light</div>
            <div class="cat-bar-track"><div class="cat-bar-fill" style="width:55%;background:#F59E0B;"></div></div>
            <span class="cat-bar-pct">55%</span>
          </div>
          <div class="cat-bar-item">
            <div class="cat-bar-label">💧 Water Leakage</div>
            <div class="cat-bar-track"><div class="cat-bar-fill" style="width:44%;background:#3B82F6;"></div></div>
            <span class="cat-bar-pct">44%</span>
          </div>
          <div class="cat-bar-item">
            <div class="cat-bar-label">🚰 Drainage</div>
            <div class="cat-bar-track"><div class="cat-bar-fill" style="width:38%;background:#8B5CF6;"></div></div>
            <span class="cat-bar-pct">38%</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- ════════ MAP PREVIEW ════════ -->
<section class="map-section" id="map-preview">
  <div class="container">
    <div class="section-header text-center" style="margin-bottom:40px;">
      <p class="section-eyebrow">Public Transparency</p>
      <h2 class="section-title">Every issue, visible to all</h2>
      <p class="section-subtitle" style="margin:0 auto;">
        Our public map shows all active and resolved complaints across Hubballi-Dharwad — full transparency, no filters, no hiding.
      </p>
    </div>

    <div class="map-preview-container">
      <div class="map-legend">
        <div class="legend-item"><span class="legend-dot" style="background:#EF4444;"></span>Pending</div>
        <div class="legend-item"><span class="legend-dot" style="background:#8B5CF6;"></span>In Progress</div>
        <div class="legend-item"><span class="legend-dot" style="background:#10B981;"></span>Resolved</div>
      </div>
      <div id="publicMap" style="height:460px;border-radius:16px;"></div>
      <div class="map-overlay-cta">
        <a href="${pageContext.request.contextPath}/public/map" class="btn btn-primary">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-.553-.894L15 4m0 13V4m0 0L9 7"/></svg>
          Open Full Map
        </a>
      </div>
    </div>
  </div>
</section>

<!-- ════════ TESTIMONIALS ════════ -->
<section class="testimonials-section">
  <div class="container">
    <div class="section-header text-center" style="margin-bottom:48px;">
      <p class="section-eyebrow">Citizen Stories</p>
      <h2 class="section-title">Real people. Real impact.</h2>
    </div>

    <div class="testimonials-grid">
      <div class="testimonial-card" data-animate>
        <div class="stars">⭐⭐⭐⭐⭐</div>
        <p class="testimonial-text">"I reported a pothole that had been damaging bikes for 2 years. CivicSense got it repaired in 4 days. Genuinely shocked."</p>
        <div class="testimonial-author">
          <div class="author-avatar" style="background:#3B82F6;">RK</div>
          <div>
            <div class="author-name">Rajesh Kumar</div>
            <div class="author-role">Citizen · Vidyanagar</div>
          </div>
        </div>
      </div>

      <div class="testimonial-card" data-animate style="animation-delay:0.1s;">
        <div class="stars">⭐⭐⭐⭐⭐</div>
        <p class="testimonial-text">"As a field officer, the mobile dashboard is a lifesaver. I see my assigned tasks, get navigation, and upload completion proofs — all in one app."</p>
        <div class="testimonial-author">
          <div class="author-avatar" style="background:#10B981;">PM</div>
          <div>
            <div class="author-name">Priya Murthy</div>
            <div class="author-role">Field Officer · HDMC</div>
          </div>
        </div>
      </div>

      <div class="testimonial-card" data-animate style="animation-delay:0.2s;">
        <div class="stars">⭐⭐⭐⭐⭐</div>
        <p class="testimonial-text">"The analytics dashboard helps us identify problem hotspots before citizens even report them. It's changed how our ward office operates."</p>
        <div class="testimonial-author">
          <div class="author-avatar" style="background:#8B5CF6;">AS</div>
          <div>
            <div class="author-name">Anitha Sharma</div>
            <div class="author-role">Ward Admin · Keshwapur</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- ════════ CTA SECTION ════════ -->
<section class="cta-section">
  <div class="container">
    <div class="cta-inner" data-animate>
      <div class="cta-badge">
        <span>🏙️</span>
        <span>Smart City Initiative</span>
      </div>
      <h2 class="cta-title">Your city deserves better.<br>Start today.</h2>
      <p class="cta-subtitle">Join 12,000+ active Hubballi-Dharwad citizens already making a difference. It's free, takes 30 seconds, and actually works.</p>
      <div class="cta-actions">
        <a href="${pageContext.request.contextPath}/register" class="btn btn-amber btn-lg">
          Create Free Account
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
        </a>
        <a href="${pageContext.request.contextPath}/public/track" class="btn btn-lg" style="background:rgba(255,255,255,0.1);color:white;border:1px solid rgba(255,255,255,0.2);">
          Track Existing Complaint
        </a>
      </div>
      <div class="cta-reassurance">
        <span>✓ No credit card</span>
        <span>✓ Free forever for citizens</span>
        <span>✓ Report in Kannada or English</span>
      </div>
    </div>
  </div>
</section>

<!-- ════════ FOOTER ════════ -->
<footer class="landing-footer">
  <div class="container">
    <div class="footer-grid">
      <div class="footer-brand-col">
        <a href="/" class="topbar-brand">
          <svg class="brand-logo" viewBox="0 0 40 40" fill="none">
            <rect width="40" height="40" rx="10" fill="#1E4D7B"/>
            <path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="#3B82F6"/>
            <path d="M20 12L25 16.5V22C25 25 22.8 27.5 20 28.5C17.2 27.5 15 25 15 22V16.5L20 12Z" fill="white" opacity="0.9"/>
            <circle cx="20" cy="21" r="3" fill="#F59E0B"/>
          </svg>
          <span class="brand-name" style="color:white;">CivicSense</span>
        </a>
        <p class="footer-tagline">Making Hubballi-Dharwad better, one resolved complaint at a time.</p>
        <div class="footer-social">
          <a href="#" class="social-btn" title="Twitter">𝕏</a>
          <a href="#" class="social-btn" title="Facebook">f</a>
          <a href="#" class="social-btn" title="Instagram">📷</a>
          <a href="#" class="social-btn" title="LinkedIn">in</a>
        </div>
      </div>

      <div class="footer-links-col">
        <h4 class="footer-col-title">Citizens</h4>
        <ul>
          <li><a href="${pageContext.request.contextPath}/register">Register</a></li>
          <li><a href="${pageContext.request.contextPath}/citizen/report">Report Issue</a></li>
          <li><a href="${pageContext.request.contextPath}/public/track">Track Complaint</a></li>
          <li><a href="${pageContext.request.contextPath}/public/map">Live Map</a></li>
          <li><a href="${pageContext.request.contextPath}/public/leaderboard">Leaderboard</a></li>
        </ul>
      </div>

      <div class="footer-links-col">
        <h4 class="footer-col-title">Platform</h4>
        <ul>
          <li><a href="#features">Features</a></li>
          <li><a href="#how-it-works">How It Works</a></li>
          <li><a href="/CivicSense/departments">Departments</a></li>
          <li><a href="/CivicSense/about">About Us</a></li>
          <li><a href="/CivicSense/contact">Contact</a></li>
        </ul>
      </div>

      <div class="footer-links-col">
        <h4 class="footer-col-title">Legal</h4>
        <ul>
          <li><a href="#">Privacy Policy</a></li>
          <li><a href="#">Terms of Service</a></li>
          <li><a href="#">Data Usage</a></li>
          <li><a href="#">Accessibility</a></li>
          <li><a href="#">Cookie Policy</a></li>
        </ul>
      </div>

      <div class="footer-contact-col">
        <h4 class="footer-col-title">Contact</h4>
        <div class="footer-contact-item">
          <span>📧</span>
          <span>support@civicsense.in</span>
        </div>
        <div class="footer-contact-item">
          <span>📞</span>
          <span>1800-CIVIC-HDMC</span>
        </div>
        <div class="footer-contact-item">
          <span>📍</span>
          <span>Hubballi-Dharwad Municipal Corporation, Hubballi 580020</span>
        </div>
        <div class="footer-contact-item">
          <span>🕐</span>
          <span>Mon–Sat, 9:00 AM – 6:00 PM</span>
        </div>
      </div>
    </div>

    <div class="footer-bottom">
      <p>© 2025 CivicSense. All rights reserved. Built with ❤️ for Hubballi-Dharwad.</p>
      <div class="footer-bottom-links">
        <a href="#">Privacy</a>
        <a href="#">Terms</a>
        <a href="/CivicSense/admin/login">Admin Login</a>
      </div>
    </div>
  </div>
</footer>

<!-- ════════ AI CHATBOT WIDGET ════════ -->
<div class="chatbot-widget" id="chatbotWidget">
  <div class="chatbot-btn" onclick="toggleChatbot()" id="chatbotBtn">
    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
      <path d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"/>
    </svg>
    <div class="chatbot-badge">1</div>
  </div>

  <div class="chatbot-panel" id="chatbotPanel">
    <div class="chatbot-header">
      <div class="flex items-center gap-3">
        <div class="chatbot-avatar">🤖</div>
        <div>
          <div style="font-weight:600;color:white;font-size:0.9rem;">CivicBot</div>
          <div style="font-size:0.7rem;color:rgba(255,255,255,0.6);">● Online · Responds instantly</div>
        </div>
      </div>
      <button onclick="toggleChatbot()" style="color:rgba(255,255,255,0.7);background:none;border:none;font-size:1.2rem;cursor:pointer;">✕</button>
    </div>
    <div class="chatbot-messages" id="chatMessages">
      <div class="bot-msg">
        👋 नमस्ते! I'm CivicBot, your civic assistant.
        <br><br>
        Tell me about an issue in your area, or type <strong>"report"</strong> to start a new complaint.
      </div>
      <div class="bot-msg">
        Quick options:
        <div class="chat-options">
          <button onclick="chatOption('report pothole')">🚧 Report Pothole</button>
          <button onclick="chatOption('garbage overflow')">🗑️ Garbage Issue</button>
          <button onclick="chatOption('track complaint')">📍 Track Complaint</button>
          <button onclick="chatOption('broken streetlight')">💡 Street Light</button>
        </div>
      </div>
    </div>
    <div class="chatbot-input">
      <input type="text" id="chatInput" placeholder="Describe the issue..." onkeydown="if(event.key==='Enter')sendChat()">
      <button onclick="sendChat()" class="chat-send-btn">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 2L11 13M22 2l-7 20-4-9-9-4 20-7z"/></svg>
      </button>
    </div>
  </div>
</div>

<!-- Toast Container -->
<div class="toast-container"></div>

<!-- Scripts -->
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script src="${pageContext.request.contextPath}/static/vendor/leaflet/leaflet.js"></script>
<script src="${pageContext.request.contextPath}/static/js/landing.js"></script>

</body>
</html>
