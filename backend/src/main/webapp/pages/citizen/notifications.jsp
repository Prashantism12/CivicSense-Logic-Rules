<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Notifications — CivicSense</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/civicsense.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css">
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jsp" %>
<div class="dashboard-layout">
  <main class="dashboard-main">
    <%@ include file="/WEB-INF/includes/topbar.jsp" %>
    <div class="dashboard-content">
      <div class="page-header flex justify-between items-center">
        <div><h1 class="page-title">Notifications</h1><p class="page-subtitle">All updates about your complaints</p></div>
        <button class="btn btn-ghost btn-sm" onclick="markAllRead()">&#10003; Mark All Read</button>
      </div>

      <div style="display:flex;gap:8px;margin-bottom:20px;flex-wrap:wrap;">
        <button class="filter-chip active" onclick="filterNotifs('all',this)">All</button>
        <button class="filter-chip" onclick="filterNotifs('unread',this)">&#128309; Unread</button>
        <button class="filter-chip" onclick="filterNotifs('resolved',this)">&#9989; Resolved</button>
        <button class="filter-chip" onclick="filterNotifs('assigned',this)">&#128296; Assigned</button>
        <button class="filter-chip" onclick="filterNotifs('alert',this)">&#9888; Alerts</button>
      </div>

      <div class="card" id="notifCard">
        <div id="notifList"></div>
        <div id="notifEmpty" style="display:none;text-align:center;padding:48px 24px;">
          <div style="font-size:3rem;margin-bottom:12px;">&#128276;</div>
          <div style="font-weight:700;font-size:1.1rem;color:var(--gray-600);">No notifications</div>
          <div style="color:var(--gray-400);font-size:0.875rem;">You are all caught up!</div>
        </div>
      </div>

    </div>
  </main>
</div>
<div class="toast-container"></div>
<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>
<script>
var CTX = '${pageContext.request.contextPath}';

var TYPEMAP = {COMPLAINT_RESOLVED:['resolved','&#9989;','#D1FAE5'], COMPLAINT_ASSIGNED:['assigned','&#128296;','#EFF6FF'],
  COMPLAINT_SUBMITTED:['assigned','&#128203;','#EFF6FF'], ESCALATION:['alert','&#9888;','#FEF3C7'], WORK_STARTED:['assigned','&#128295;','#EDE9FE']};
var notifs = [
<c:forEach var="n" items="${notifications}" varStatus="st">
  {id:${n.id}, type:TYPEMAP['${n.type}'] ? TYPEMAP['${n.type}'][0] : 'assigned', icon:TYPEMAP['${n.type}'] ? TYPEMAP['${n.type}'][1] : '&#128276;', bg:TYPEMAP['${n.type}'] ? TYPEMAP['${n.type}'][2] : '#EFF6FF',
   title:"<c:out value='${n.title}'/>".replace(/&amp;/g,'&'), msg:"<c:out value='${n.message}'/>".replace(/&amp;/g,'&'),
   time:'${n.createdAt.toLocalDate()} ${n.createdAt.toLocalTime().toString().substring(0,5)}', read:${n.isRead == true},
   link:'${not empty n.complaintId ? "/citizen/complaint/".concat(n.complaintId) : "/citizen/dashboard"}'}${st.last ? '' : ','}
</c:forEach>
];

function esc(t){ var d=document.createElement('div'); d.textContent=t; return d.innerHTML; }
function renderNotifs(list) {
  var container = document.getElementById('notifList');
  if (!list || list.length === 0) {
    container.innerHTML = '';
    document.getElementById('notifEmpty').style.display = '';
    return;
  }
  document.getElementById('notifEmpty').style.display = 'none';
  container.innerHTML = list.map(function(n) {
    var bg = n.read ? '' : 'background:var(--civic-blue-50,#EFF6FF);';
    var dot = n.read ? '' : '<span style="display:inline-block;width:7px;height:7px;border-radius:50%;background:var(--civic-blue-500,#3B82F6);margin-left:6px;vertical-align:middle;"></span>';
    var fw  = n.read ? '600' : '700';
    return '<a href="' + CTX + n.link + '" class="notif-full-item' + (n.read ? '' : ' unread') + '" data-type="' + n.type + '" data-id="' + n.id + '" style="text-decoration:none;display:flex;align-items:flex-start;gap:14px;padding:16px 20px;border-bottom:1px solid var(--gray-100);cursor:pointer;' + bg + '">' +
      '<div style="width:42px;height:42px;background:' + n.bg + ';border-radius:12px;display:flex;align-items:center;justify-content:center;font-size:1.1rem;flex-shrink:0;">' + n.icon + '</div>' +
      '<div style="flex:1;">' +
        '<div style="display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:4px;">' +
          '<div style="font-size:0.875rem;font-weight:' + fw + ';color:var(--gray-900);">' + esc(n.title) + '</div>' +
          '<div style="font-size:0.72rem;color:var(--gray-400);white-space:nowrap;margin-left:12px;">' + n.time + dot + '</div>' +
        '</div>' +
        '<div style="font-size:0.8rem;color:var(--gray-500);line-height:1.5;">' + esc(n.msg) + '</div>' +
      '</div>' +
    '</a>';
  }).join('');
}

renderNotifs(notifs);

function filterNotifs(type, btn) {
  document.querySelectorAll('.filter-chip').forEach(function(b){ b.classList.remove('active'); });
  btn.classList.add('active');
  var filtered;
  if (type === 'all') {
    filtered = notifs;
  } else if (type === 'unread') {
    filtered = notifs.filter(function(n){ return !n.read; });
  } else {
    filtered = notifs.filter(function(n){ return n.type === type; });
  }
  renderNotifs(filtered);
}

function markAllRead() {
  fetch(CTX + '/citizen/notifications?read=1', {credentials:'same-origin'});
  notifs.forEach(function(n){ n.read = true; });
  renderNotifs(notifs);
  if (window.CivicSense && CivicSense.Toast) {
    CivicSense.Toast.success('Done', 'All notifications marked as read.');
  }
}
</script>
</body>
</html>
