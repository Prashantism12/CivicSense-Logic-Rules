<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Track Complaint — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <style>
    body{background:var(--gray-50);min-height:100vh;}
    .track-page{max-width:680px;margin:0 auto;padding:40px 20px;}
    .track-hero{text-align:center;margin-bottom:36px;}
  </style>
</head>
<body>
<!-- Simple public nav -->
<nav style="background:white;border-bottom:1px solid var(--gray-200);padding:0 24px;height:56px;display:flex;align-items:center;justify-content:space-between;">
  <a href="${pageContext.request.contextPath}/" class="topbar-brand">
    <svg width="28" height="28" viewBox="0 0 40 40" fill="none"><rect width="40" height="40" rx="8" fill="#1E4D7B"/><path d="M20 8L28 14V22C28 26.42 24.5 30.5 20 32C15.5 30.5 12 26.42 12 22V14L20 8Z" fill="#3B82F6"/><path d="M20 12L25 16.5V22C25 25 22.8 27.5 20 28.5C17.2 27.5 15 25 15 22V16.5L20 12Z" fill="white"/><circle cx="20" cy="21" r="3" fill="#F59E0B"/></svg>
    <span class="brand-name">CivicSense</span>
  </a>
  <div style="display:flex;gap:10px;">
    <a href="${pageContext.request.contextPath}/login" class="btn btn-ghost btn-sm">Sign In</a>
    <a href="${pageContext.request.contextPath}/citizen/report" class="btn btn-primary btn-sm">Report Issue</a>
  </div>
</nav>

<div class="track-page">
  <div class="track-hero">
    <div style="font-size:3rem;margin-bottom:12px;">🔍</div>
    <h1 style="font-size:2rem;font-weight:800;margin-bottom:8px;">Track Your Complaint</h1>
    <p style="color:var(--gray-500);">Enter your Complaint ID to get real-time status updates.</p>
  </div>

  <div class="card" style="padding:28px;margin-bottom:24px;">
    <form action="${pageContext.request.contextPath}/public/track" method="GET" style="display:flex;gap:12px;">
      <div class="input-group" style="flex:1;">
        <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
        <input type="text" name="id" class="form-control" placeholder="e.g. CS-2025-00123"
               value="${param.id}" style="font-family:var(--font-data);font-weight:600;letter-spacing:0.05em;" autofocus>
      </div>
      <button type="submit" class="btn btn-primary btn-lg">Track</button>
    </form>
  </div>

  <!-- Result -->
  <c:choose>
    <c:when test="${not empty complaint}">
      <div class="card animate-slide-up" style="margin-bottom:20px;">
        <div class="card-header" style="background:var(--civic-blue-50);">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <div>
              <div style="font-family:var(--font-data);font-size:0.8rem;font-weight:700;color:var(--civic-blue-600);margin-bottom:4px;">${complaint.complaintId}</div>
              <h3 style="font-size:1.1rem;font-weight:700;">${complaint.title}</h3>
            </div>
            <span class="badge badge-${complaint.statusClass}" style="font-size:0.8rem;">${complaint.status}</span>
          </div>
        </div>
        <div class="card-body">
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:20px;">
            <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Category</div><span class="cat-chip cat-${complaint.categoryClass}">${complaint.category}</span></div>
            <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Priority</div><span class="priority-badge ${complaint.priority.toString().toLowerCase()}">${complaint.priority}</span></div>
            <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Location</div><div style="font-size:0.875rem;">📍 ${complaint.location}</div></div>
            <div><div style="font-size:0.7rem;font-weight:700;text-transform:uppercase;color:var(--gray-400);margin-bottom:3px;">Department</div><div style="font-size:0.875rem;">${not empty complaint.department ? complaint.department.name : 'Being assigned'}</div></div>
          </div>
          <!-- Timeline -->
          <div class="timeline">
            <div class="timeline-item completed"><div class="timeline-dot">✓</div><div class="timeline-content"><div class="timeline-title">Submitted</div><div class="timeline-time">${complaint.createdAtStr}</div></div></div>
            <div class="timeline-item ${complaint.status != 'SUBMITTED' ? 'completed' : ''}"><div class="timeline-dot">${complaint.status != 'SUBMITTED' ? '✓' : ''}</div><div class="timeline-content"><div class="timeline-title">Verified</div></div></div>
            <div class="timeline-item ${complaint.assignedAt != null ? 'completed' : complaint.status == 'ASSIGNED' ? 'active' : ''}"><div class="timeline-dot">${complaint.assignedAt != null ? '✓' : '●'}</div><div class="timeline-content"><div class="timeline-title">Assigned</div><c:if test="${not empty complaint.assignedEmployee}"><div class="timeline-time">${complaint.assignedEmployee.name}</div></c:if></div></div>
            <div class="timeline-item ${complaint.status == 'IN_PROGRESS' ? 'active' : complaint.resolvedAt != null ? 'completed' : ''}"><div class="timeline-dot">${complaint.resolvedAt != null ? '✓' : '●'}</div><div class="timeline-content"><div class="timeline-title">In Progress</div></div></div>
            <div class="timeline-item ${complaint.status == 'RESOLVED' || complaint.status == 'CLOSED' ? 'completed' : ''}"><div class="timeline-dot">${complaint.status == 'RESOLVED' || complaint.status == 'CLOSED' ? '✓' : ''}</div><div class="timeline-content"><div class="timeline-title">Resolved</div><c:if test="${not empty complaint.resolvedAt}"><div class="timeline-time">${complaint.resolvedAtStr}</div></c:if></div></div>
          </div>
        </div>
        <div class="card-footer" style="display:flex;justify-content:space-between;align-items:center;">
          <div style="font-size:0.8rem;color:var(--gray-400);">👥 ${complaint.supportCount} supporters · 👁 ${complaint.viewCount} views</div>
          <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm">Sign in for full details</a>
        </div>
      </div>
    </c:when>
    <c:when test="${param.id != null && not empty param.id && empty complaint}">
      <div class="card" style="padding:40px;text-align:center;">
        <div style="font-size:2.5rem;margin-bottom:12px;">🔎</div>
        <h3 style="font-size:1.1rem;font-weight:700;margin-bottom:8px;">No complaint found</h3>
        <p style="color:var(--gray-500);">No complaint with ID <strong>${param.id}</strong> was found. Please check the ID and try again.</p>
      </div>
    </c:when>
  </c:choose>

  <!-- Recent public complaints -->
  <c:if test="${empty param.id}">
    <div class="card">
      <div class="card-header"><h3 style="font-size:0.95rem;font-weight:700;">Recent Public Complaints</h3></div>
      <div class="card-body" style="padding:0;">
        <div style="padding:14px 16px;border-bottom:1px solid var(--gray-100);display:flex;justify-content:space-between;align-items:center;">
          <div><div style="font-family:var(--font-data);font-size:0.72rem;font-weight:700;color:var(--civic-blue-600);">CS-2025-1301</div><div style="font-size:0.875rem;font-weight:600;">Pothole on 5th Main Road</div><div style="font-size:0.75rem;color:var(--gray-400);">📍 Vidyanagar</div></div>
          <span class="badge badge-pending">Pending</span>
        </div>
        <div style="padding:14px 16px;border-bottom:1px solid var(--gray-100);display:flex;justify-content:space-between;align-items:center;">
          <div><div style="font-family:var(--font-data);font-size:0.72rem;font-weight:700;color:var(--civic-blue-600);">CS-2025-1298</div><div style="font-size:0.875rem;font-weight:600;">Garbage overflow near park</div><div style="font-size:0.75rem;color:var(--gray-400);">📍 Keshwapur</div></div>
          <span class="badge badge-inprogress">In Progress</span>
        </div>
        <div style="padding:14px 16px;display:flex;justify-content:space-between;align-items:center;">
          <div><div style="font-family:var(--font-data);font-size:0.72rem;font-weight:700;color:var(--civic-blue-600);">CS-2025-1280</div><div style="font-size:0.875rem;font-weight:600;">Drain blocked near school</div><div style="font-size:0.75rem;color:var(--gray-400);">📍 Gopankoppa</div></div>
          <span class="badge badge-resolved">Resolved ✅</span>
        </div>
      </div>
    </div>
  </c:if>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
</body>
</html>
