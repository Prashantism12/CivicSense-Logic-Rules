<%-- Work progress log, same data in every portal. Needs request attribute "complaint". --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<div class="card">
  <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Progress Log</h3></div>
  <div class="card-body" style="padding:16px;">
    <c:choose>
      <c:when test="${not empty complaint.progressEntries}">
        <ul class="plog">
          <c:forEach var="p" items="${complaint.progressEntries}">
            <li><div class="plog-text"><c:out value="${p.text}"/></div><div class="plog-meta"><c:out value="${p.by}"/> · <c:out value="${p.time}"/></div></li>
          </c:forEach>
        </ul>
      </c:when>
      <c:otherwise><div class="photo-empty">No updates yet.</div></c:otherwise>
    </c:choose>
  </div>
</div>
<style>
.plog{list-style:none;margin:0;padding:0;border-left:2px solid var(--gray-200);}
.plog li{position:relative;padding:0 0 14px 16px;}
.plog li::before{content:"";position:absolute;left:-6px;top:4px;width:10px;height:10px;border-radius:50%;background:var(--civic-blue-600);}
.plog-text{font-size:.86rem;color:var(--gray-700);}
.plog-meta{font-size:.72rem;color:var(--gray-400);margin-top:2px;}
</style>
