<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Page Not Found — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <style>
    body { min-height:100vh; display:flex; align-items:center; justify-content:center; background:var(--gray-50); }
    .error-page { text-align:center; max-width:480px; padding:40px 24px; }
    .error-code { font-size:7rem; font-weight:900; color:var(--civic-blue-100); font-family:var(--font-data); line-height:1; margin-bottom:8px; }
    .error-title { font-size:1.6rem; font-weight:800; color:var(--gray-900); margin-bottom:12px; }
    .error-desc { font-size:0.95rem; color:var(--gray-500); line-height:1.7; margin-bottom:28px; }
    .error-actions { display:flex; gap:12px; justify-content:center; flex-wrap:wrap; }
  </style>
</head>
<body>
<div class="error-page animate-slide-up">
  <div style="font-size:4rem;margin-bottom:16px;">🗺️</div>
  <div class="error-code">404</div>
  <h1 class="error-title">Page Not Found</h1>
  <p class="error-desc">The page you're looking for doesn't exist or may have been moved. Check the URL or navigate back to safety.</p>
  <div class="error-actions">
    <a href="${pageContext.request.contextPath}/" class="btn btn-primary btn-lg">🏠 Go Home</a>
    <a href="javascript:history.back()" class="btn btn-ghost btn-lg">← Go Back</a>
    <a href="${pageContext.request.contextPath}/public/track" class="btn btn-secondary btn-lg">🔍 Track Complaint</a>
  </div>
</div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
</body>
</html>
