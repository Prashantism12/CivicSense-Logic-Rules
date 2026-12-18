<%-- Shared by citizen, admin and employee complaint pages. Needs request attribute "complaint". --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<div class="card">
  <div class="card-header"><h3 style="font-size:1rem;font-weight:700;">Photos</h3></div>
  <div class="card-body">
    <div class="photo-section-title">Reported by citizen</div>
    <c:choose>
      <c:when test="${not empty complaint.citizenImages}">
        <div class="photo-grid">
          <c:forEach var="img" items="${complaint.citizenImages}">
            <a href="${pageContext.request.contextPath}${img.imageUrl}" target="_blank" rel="noopener" class="photo-tile">
              <img src="${pageContext.request.contextPath}${img.imageUrl}" alt="Photo of the problem" loading="lazy">
              <span class="photo-tag">Problem</span>
            </a>
          </c:forEach>
        </div>
      </c:when>
      <c:otherwise><div class="photo-empty">📷 The citizen did not upload a photo.</div></c:otherwise>
    </c:choose>

    <div class="photo-section-title" style="margin-top:18px;">Work evidence by employee</div>
    <c:choose>
      <c:when test="${not empty complaint.evidenceImages}">
        <div class="photo-grid">
          <c:forEach var="img" items="${complaint.evidenceImages}">
            <a href="${pageContext.request.contextPath}${img.imageUrl}" target="_blank" rel="noopener" class="photo-tile">
              <img src="${pageContext.request.contextPath}${img.imageUrl}" alt="Work evidence" loading="lazy">
              <span class="photo-tag photo-tag-ok">After fix</span>
            </a>
          </c:forEach>
        </div>
      </c:when>
      <c:otherwise><div class="photo-empty">🛠️ No evidence photo uploaded yet.</div></c:otherwise>
    </c:choose>
  </div>
</div>
<style>
.photo-section-title{font-size:.72rem;font-weight:700;text-transform:uppercase;letter-spacing:.06em;color:var(--gray-400);margin-bottom:8px;}
.photo-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:10px;}
.photo-tile{position:relative;display:block;aspect-ratio:4/3;border-radius:10px;overflow:hidden;border:1px solid var(--gray-200);background:var(--gray-100);}
.photo-tile img{width:100%;height:100%;object-fit:cover;display:block;}
.photo-tag{position:absolute;left:6px;bottom:6px;background:rgba(0,0,0,.65);color:#fff;font-size:.66rem;font-weight:600;padding:2px 8px;border-radius:999px;}
.photo-tag-ok{background:rgba(5,150,105,.9);}
.photo-empty{padding:18px;border:1px dashed var(--gray-300);border-radius:10px;color:var(--gray-500);font-size:.82rem;text-align:center;}
</style>
