<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Access Denied — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <style>
    body{min-height:100vh;display:flex;align-items:center;justify-content:center;background:var(--gray-50);}
    .error-page{text-align:center;max-width:480px;padding:40px 24px;}
    .error-code{font-size:7rem;font-weight:900;color:var(--danger-100);font-family:var(--font-data);line-height:1;margin-bottom:8px;}
  </style>
</head>
<body>
<div class="error-page animate-slide-up">
  <div style="font-size:4rem;margin-bottom:16px;">🔒</div>
  <div class="error-code">403</div>
  <h1 style="font-size:1.6rem;font-weight:800;margin-bottom:12px;">Access Denied</h1>
  <p style="color:var(--gray-500);line-height:1.7;margin-bottom:28px;">You don't have permission to access this page. Please sign in with the correct account role or contact your administrator.</p>
  <div style="display:flex;gap:12px;justify-content:center;flex-wrap:wrap;">
    <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-lg">Sign In</a>
    <a href="${pageContext.request.contextPath}/" class="btn btn-ghost btn-lg">🏠 Home</a>
  </div>
</div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
</body>
</html>
