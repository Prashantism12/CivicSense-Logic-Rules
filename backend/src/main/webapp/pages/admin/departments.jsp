<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en" data-theme="light">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1.0">

    <title>Departments — CivicSense Admin</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/static/css/civicsense.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/static/css/dashboard.css">

    <script src="${pageContext.request.contextPath}/static/vendor/chartjs/chart.umd.js"></script>
</head>

<body>

<%@ include file="/WEB-INF/includes/admin-sidebar.jsp" %>

<div class="dashboard-layout">

    <main class="dashboard-main">

        <%@ include file="/WEB-INF/includes/admin-topbar.jsp" %>

        <div class="dashboard-content">

            <!-- HEADER -->
            <div class="page-header flex justify-between items-center">

                <div>
                    <h1 class="page-title">
                        Department Management
                    </h1>

                    <p class="page-subtitle">
                        Performance and configuration
                    </p>
                </div>

                <button
                    type="button"
                    class="btn btn-primary"
                    onclick="openModal('addDeptModal')">

                    + Add Department

                </button>

            </div>


            <!-- PERFORMANCE CHART -->
            <div class="card" style="margin-bottom:22px;">

                <div class="card-header flex justify-between items-center">

                    <div>
                        <div class="chart-title">
                            Department Performance Comparison
                        </div>

                        <div class="chart-sub">
                            Resolution rate, SLA compliance and volume
                        </div>
                    </div>

                    <select
                        id="chartType"
                        class="form-control"
                        style="width:auto;font-size:0.8rem;"
                        onchange="updateChart(this.value)">

                        <option value="rate">
                            Resolution Rate
                        </option>

                        <option value="sla">
                            SLA Compliance
                        </option>

                        <option value="volume">
                            Complaint Volume
                        </option>

                    </select>

                </div>

                <div class="card-body">

                    <canvas
                        id="deptCompareChart"
                        height="180">
                    </canvas>

                </div>

            </div>


            <!-- DEPARTMENT CARDS -->
            <div
                id="deptGrid"
                style="
                    display:grid;
                    grid-template-columns:
                        repeat(auto-fill,minmax(320px,1fr));
                    gap:18px;
                ">

                <c:choose>

                    <c:when test="${not empty deptStats}">

                        <c:forEach
                            var="dept"
                            items="${deptStats}">

                            <c:set
                                var="rateColor"
                                value="#EF4444" />

                            <c:if test="${dept.rate >= 70}">
                                <c:set
                                    var="rateColor"
                                    value="#F59E0B" />
                            </c:if>

                            <c:if test="${dept.rate >= 80}">
                                <c:set
                                    var="rateColor"
                                    value="#10B981" />
                            </c:if>


                            <div
                                class="card dept-card"
                                style="
                                    border-top:
                                    4px solid
                                    ${dept.color};
                                ">

                                <div
                                    class="card-body"
                                    style="padding:18px;">

                                    <!-- HEADER -->
                                    <div
                                        style="
                                            display:flex;
                                            align-items:center;
                                            gap:12px;
                                            margin-bottom:14px;
                                        ">

                                        <div
                                            style="
                                                width:48px;
                                                height:48px;
                                                background:
                                                ${dept.color}20;
                                                border-radius:12px;
                                                display:flex;
                                                align-items:center;
                                                justify-content:center;
                                                font-size:1.3rem;
                                                flex-shrink:0;
                                            ">

                                            ${dept.icon}

                                        </div>


                                        <div style="flex:1;">

                                            <div
                                                style="
                                                    font-size:0.95rem;
                                                    font-weight:700;
                                                ">

                                                ${dept.name}

                                            </div>


                                            <div
                                                style="
                                                    font-size:0.72rem;
                                                    color:var(--gray-400);
                                                    font-family:monospace;
                                                ">

                                                ${dept.code}

                                            </div>

                                        </div>


                                        <span
                                            class="badge badge-resolved"
                                            style="font-size:0.62rem;">

                                            Active

                                        </span>

                                    </div>


                                    <!-- STATS -->
                                    <div
                                        style="
                                            display:grid;
                                            grid-template-columns:
                                                repeat(3,1fr);
                                            gap:8px;
                                            margin-bottom:12px;
                                        ">

                                        <div
                                            style="
                                                text-align:center;
                                                padding:6px;
                                                background:
                                                    var(--gray-50);
                                                border-radius:6px;
                                            ">

                                            <div
                                                style="
                                                    font-size:0.95rem;
                                                    font-weight:800;
                                                    color:#3B82F6;
                                                ">

                                                ${dept.officers}

                                            </div>

                                            <div
                                                style="
                                                    font-size:0.6rem;
                                                    color:
                                                        var(--gray-400);
                                                ">

                                                Officers

                                            </div>

                                        </div>


                                        <div
                                            style="
                                                text-align:center;
                                                padding:6px;
                                                background:
                                                    var(--gray-50);
                                                border-radius:6px;
                                            ">

                                            <div
                                                style="
                                                    font-size:0.95rem;
                                                    font-weight:800;
                                                    color:#10B981;
                                                ">

                                                ${dept.resolved}

                                            </div>

                                            <div
                                                style="
                                                    font-size:0.6rem;
                                                    color:
                                                        var(--gray-400);
                                                ">

                                                Resolved

                                            </div>

                                        </div>


                                        <div
                                            style="
                                                text-align:center;
                                                padding:6px;
                                                background:
                                                    var(--gray-50);
                                                border-radius:6px;
                                            ">

                                            <div
                                                style="
                                                    font-size:0.95rem;
                                                    font-weight:800;
                                                    color:
                                                        ${rateColor};
                                                ">

                                                ${dept.rate}%

                                            </div>

                                            <div
                                                style="
                                                    font-size:0.6rem;
                                                    color:
                                                        var(--gray-400);
                                                ">

                                                Rate

                                            </div>

                                        </div>

                                    </div>


                                    <!-- SLA / HEAD -->
                                    <div
                                        style="
                                            display:flex;
                                            gap:6px;
                                            font-size:0.72rem;
                                            color:var(--gray-400);
                                            margin-bottom:10px;
                                        ">

                                        <span>
                                            SLA:
                                            <strong>
                                                ${dept.sla}h
                                            </strong>
                                        </span>

                                        <span
                                            style="
                                                color:
                                                var(--gray-200);
                                            ">

                                            &middot;

                                        </span>

                                        <span>

                                            Head:
                                            <strong>
                                                ${dept.head}
                                            </strong>

                                        </span>

                                    </div>


                                    <!-- PROGRESS -->
                                    <div
                                        class="progress-bar"
                                        style="margin-bottom:10px;">

                                        <div
                                            style="
                                                height:100%;
                                                width:${dept.rate}%;
                                                background:
                                                    ${rateColor};
                                                border-radius:99px;
                                            ">
                                        </div>

                                    </div>


                                    <!-- ACTIONS -->
                                    <div
                                        style="
                                            display:flex;
                                            gap:6px;
                                        ">

                                        <button
                                            type="button"
                                            class="btn btn-ghost btn-xs"
                                            style="
                                                flex:1;
                                                justify-content:center;
                                            "
                                            onclick="
                                                editDept(
                                                    '${dept.id}',
                                                    '${dept.code}',
                                                    '${dept.name}',
                                                    '${dept.head}',
                                                    '${dept.sla}'
                                                )
                                            ">

                                            &#9998; Edit

                                        </button>


                                        <button
                                            type="button"
                                            class="btn btn-ghost btn-xs"
                                            style="
                                                flex:1;
                                                justify-content:center;
                                            "
                                            onclick="
                                                viewStats('${dept.code}')
                                            ">

                                            &#128202; Stats

                                        </button>

                                    </div>

                                </div>

                            </div>

                        </c:forEach>

                    </c:when>


                    <c:otherwise>

                        <div
                            class="card"
                            style="
                                grid-column:1/-1;
                                padding:40px;
                                text-align:center;
                            ">

                            <div style="font-size:2.5rem;">
                                🏢
                            </div>

                            <h3>
                                No departments found
                            </h3>

                            <p
                                style="
                                    color:
                                    var(--gray-400);
                                ">

                                No active departments were
                                returned from the database.

                            </p>

                        </div>

                    </c:otherwise>

                </c:choose>

            </div>


            <!-- ADD DEPARTMENT MODAL -->
            <div
                class="modal-overlay"
                id="addDeptModal">

                <div
                    class="modal"
                    style="max-width:480px;">

                    <div class="modal-header">

                        <h4 class="modal-title">
                            Add Department
                        </h4>

                        <button
                            type="button"
                            class="modal-close"
                            onclick="
                                closeModal('addDeptModal')
                            ">

                            &#10005;

                        </button>

                    </div>


                    <form
                        method="post"
                        action="${pageContext.request.contextPath}/admin/departments/add">

                        <div class="modal-body">

                            <div
                                style="
                                    display:grid;
                                    grid-template-columns:
                                        1fr 1fr;
                                    gap:12px;
                                    margin-bottom:12px;
                                ">

                                <div class="form-group">

                                    <label class="form-label">
                                        Name *
                                    </label>

                                    <input
                                        type="text"
                                        name="name"
                                        class="form-control"
                                        required
                                        placeholder="
                                            Roads Department
                                        ">

                                </div>


                                <div class="form-group">

                                    <label class="form-label">
                                        Code *
                                    </label>

                                    <input
                                        type="text"
                                        name="code"
                                        class="form-control"
                                        required
                                        placeholder="ROADS">

                                </div>

                            </div>


                            <div
                                style="
                                    display:grid;
                                    grid-template-columns:
                                        1fr 1fr;
                                    gap:12px;
                                    margin-bottom:12px;
                                ">

                                <div class="form-group">

                                    <label class="form-label">
                                        Head Name
                                    </label>

                                    <input
                                        type="text"
                                        name="headName"
                                        class="form-control"
                                        placeholder="
                                            Suresh Nair
                                        ">

                                </div>


                                <div class="form-group">

                                    <label class="form-label">
                                        SLA (hours) *
                                    </label>

                                    <input
                                        type="number"
                                        name="slaHours"
                                        class="form-control"
                                        value="72"
                                        min="1"
                                        required>

                                </div>

                            </div>


                            <div class="form-group">

                                <label class="form-label">
                                    Head Email
                                </label>

                                <input
                                    type="email"
                                    name="headEmail"
                                    class="form-control"
                                    placeholder="
                                        head@dept.gov.in
                                    ">

                            </div>

                        </div>


                        <div class="modal-footer">

                            <button
                                type="button"
                                class="btn btn-ghost"
                                onclick="
                                    closeModal('addDeptModal')
                                ">

                                Cancel

                            </button>


                            <button
                                type="submit"
                                class="btn btn-primary">

                                Add Department

                            </button>

                        </div>

                    </form>

                </div>

            </div>


            <!-- EDIT DEPARTMENT MODAL -->
            <div
                class="modal-overlay"
                id="editDeptModal">

                <div
                    class="modal"
                    style="max-width:480px;">

                    <div class="modal-header">

                        <h4 class="modal-title">
                            Edit Department
                        </h4>

                        <button
                            type="button"
                            class="modal-close"
                            onclick="
                                closeModal('editDeptModal')
                            ">

                            &#10005;

                        </button>

                    </div>


                    <form
                        method="post"
                        action="${pageContext.request.contextPath}/admin/departments/edit">

                        <div class="modal-body">

                            <input
                                type="hidden"
                                name="departmentId"
                                id="editDeptId">


                            <div
                                class="form-group"
                                style="margin-bottom:12px;">

                                <label class="form-label">
                                    Department Name *
                                </label>

                                <input
                                    type="text"
                                    name="name"
                                    id="editDeptName"
                                    class="form-control"
                                    required>

                            </div>


                            <div
                                class="form-group"
                                style="margin-bottom:12px;">

                                <label class="form-label">
                                    Department Code *
                                </label>

                                <input
                                    type="text"
                                    name="code"
                                    id="editDeptCode"
                                    class="form-control"
                                    required>

                            </div>


                            <div
                                class="form-group"
                                style="margin-bottom:12px;">

                                <label class="form-label">
                                    Head Name
                                </label>

                                <input
                                    type="text"
                                    name="headName"
                                    id="editDeptHead"
                                    class="form-control">

                            </div>


                            <div class="form-group">

                                <label class="form-label">
                                    SLA Hours *
                                </label>

                                <input
                                    type="number"
                                    name="slaHours"
                                    id="editDeptSla"
                                    class="form-control"
                                    min="1"
                                    required>

                            </div>

                        </div>


                        <div class="modal-footer">

                            <button
                                type="button"
                                class="btn btn-ghost"
                                onclick="
                                    closeModal('editDeptModal')
                                ">

                                Cancel

                            </button>


                            <button
                                type="submit"
                                class="btn btn-primary">

                                Save Changes

                            </button>

                        </div>

                    </form>

                </div>

            </div>

        </div>

    </main>

</div>


<div class="toast-container"></div>


<script src="${pageContext.request.contextPath}/static/js/civicsense.js"></script>

<script>

function openModal(id) {

    var modal =
        document.getElementById(id);

    if (modal) {

        modal.classList.add('open');

        document.body.style.overflow =
            'hidden';
    }
}


function closeModal(id) {

    var modal =
        document.getElementById(id);

    if (modal) {

        modal.classList.remove('open');

        document.body.style.overflow =
            '';
    }
}


function editDept(
    id,
    code,
    name,
    head,
    sla
) {

    document.getElementById(
        'editDeptId'
    ).value = id || '';

    document.getElementById(
        'editDeptCode'
    ).value = code || '';

    document.getElementById(
        'editDeptName'
    ).value = name || '';

    document.getElementById(
        'editDeptHead'
    ).value =
        (head === 'Unassigned'
            ? ''
            : (head || ''));

    document.getElementById(
        'editDeptSla'
    ).value = sla || 72;

    openModal('editDeptModal');
}


function viewStats(code) {

    window.location.href =
        '${pageContext.request.contextPath}' +
        '/admin/analytics#dept-' +
        encodeURIComponent(code);

}


document
    .querySelectorAll('.modal-overlay')
    .forEach(function(modal) {

        modal.addEventListener(
            'click',
            function(event) {

                if (event.target === modal) {
                    closeModal(modal.id);
                }

            }
        );

    });


// Chart is optional.
// Department cards do NOT depend on Chart.js.
var deptData = [
<c:forEach var="dept"
           items="${deptStats}"
           varStatus="loop">
    {
        code:
            '${dept.code}',
        rate:
            ${dept.rate},
        sla:
            ${dept.rate},
        volume:
            ${dept.volume},
        color:
            '${dept.color}'
    }
    <c:if test="${!loop.last}">,</c:if>
</c:forEach>
];


function updateChart(type) {

    if (!window.compareChart) {
        return;
    }

    var values;

    if (type === 'volume') {

        values = deptData.map(
            function(d) {
                return d.volume;
            }
        );

    } else if (type === 'sla') {

        values = deptData.map(
            function(d) {
                return d.sla;
            }
        );

    } else {

        values = deptData.map(
            function(d) {
                return d.rate;
            }
        );
    }

    compareChart.data.datasets[0].data =
        values;

    compareChart.update();
}


// Only initialize chart if Chart.js actually loaded.
if (
    typeof Chart !== 'undefined' &&
    document.getElementById(
        'deptCompareChart'
    )
) {

    window.compareChart =
        new Chart(
            document.getElementById(
                'deptCompareChart'
            ),
            {
                type: 'bar',

                data: {
                    labels:
                        deptData.map(
                            function(d) {
                                return d.code;
                            }
                        ),

                    datasets: [
                        {
                            label:
                                'Resolution Rate %',

                            data:
                                deptData.map(
                                    function(d) {
                                        return d.rate;
                                    }
                                ),

                            backgroundColor:
                                deptData.map(
                                    function(d) {
                                        return d.color +
                                            'CC';
                                    }
                                ),

                            borderRadius: 6
                        }
                    ]
                },

                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },

                    scales: {
                        y: {
                            beginAtZero: true,
                            max: 100
                        }
                    }
                }
            }
        );
}

</script>

</body>
</html>