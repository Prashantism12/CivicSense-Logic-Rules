package com.civicsense.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.civicsense.dao.DepartmentDAO;
import com.civicsense.dao.EmployeeDAO;
import com.civicsense.model.Complaint;
import com.civicsense.model.Department;
import com.civicsense.model.Employee;
import com.civicsense.model.User;
import com.civicsense.dao.NotificationDAO;
import com.civicsense.service.AuditService;
import com.civicsense.service.ComplaintService;
import com.civicsense.service.UserService;

@WebServlet(urlPatterns = {
    "/admin/dashboard",
    "/admin/complaints",
    "/admin/complaint/*",
    "/admin/employees",
    "/admin/employees/add",
    "/admin/employees/edit",
    "/admin/departments",
    "/admin/departments/add",
    "/admin/departments/edit",
    "/admin/citizens",
    "/admin/analytics",
    "/admin/map",
    "/admin/leaderboard",
    "/admin/settings",
    "/admin/audit",
    "/admin/notifications",
    "/admin/profile",
    "/admin/assign",
    "/admin/verify",
    "/admin/approve",
    "/admin/reject",
    "/admin/update-status",
    "/admin/deactivate-employee"
})
public class AdminServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(AdminServlet.class.getName());
    private ComplaintService complaintService;
    private UserService userService;
    private DepartmentDAO deptDAO;
    private EmployeeDAO empDAO;
    private AuditService audit;
    private NotificationDAO notifDAO;

    @Override
    public void init() {
        audit            = (AuditService)     getServletContext().getAttribute("auditService");
        notifDAO         = (NotificationDAO)  getServletContext().getAttribute("notifDAO");
        complaintService = (ComplaintService) getServletContext().getAttribute("complaintService");
        userService      = (UserService)      getServletContext().getAttribute("userService");
        deptDAO          = (DepartmentDAO)    getServletContext().getAttribute("deptDAO");
        empDAO           = (EmployeeDAO)      getServletContext().getAttribute("empDAO");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = requireAdmin(req, resp);
        if (user == null) return;

        String path = req.getServletPath();

        switch (path) {
            case "/admin/dashboard":
                try {
                    req.setAttribute("totalComplaints",  complaintService.countAll());
                    req.setAttribute("pendingCount",     complaintService.countAwaitingReview());
                    req.setAttribute("resolvedCount",    complaintService.countByStatus(Complaint.Status.RESOLVED));
                    req.setAttribute("escalatedCount",   complaintService.countByStatus(Complaint.Status.ESCALATED));
                    req.setAttribute("departments",      deptDAO.findAll());
                    req.setAttribute("employees",        activeEmployees());
                    req.setAttribute("pendingComplaints",complaintService.findAwaitingReview());
                    List<Complaint> allC = complaintService.findAll(1, 5000);
                    long resolvedAll = allC.stream().filter(Complaint::isResolvedOrClosed).count();
                    req.setAttribute("resolutionRate", allC.isEmpty() ? 0 : Math.round(resolvedAll * 100.0 / allC.size()));
                    req.setAttribute("dashJson", buildDashJson(allC));
                } catch (Exception e) { logger.severe("Admin dashboard error: " + e);
                }
                req.getRequestDispatcher("/pages/admin/dashboard.jsp").forward(req, resp);
                break;

            case "/admin/complaints":
                String statusParam = req.getParameter("status");
                String catParam    = req.getParameter("category");
                String keyword     = req.getParameter("q");
                int page = parseInt(req.getParameter("page"), 1);
                Complaint.Status status = null;
                Complaint.Category cat  = null;
                try { if (statusParam != null && !statusParam.isEmpty()) status = Complaint.Status.valueOf(statusParam); } catch (Exception ignored) {}
                try { if (catParam    != null && !catParam.isEmpty())    cat    = Complaint.Category.valueOf(catParam);  } catch (Exception ignored) {}
                try {
                    req.setAttribute("complaints",  complaintService.searchComplaints(keyword, status, cat, page, 20));
                    req.setAttribute("departments", deptDAO.findAll());
                    req.setAttribute("employees",   activeEmployees());
                } catch (Exception e) { logger.warning("Complaints list error: " + e.getMessage()); }
                req.setAttribute("status",   status);
                req.setAttribute("category", cat);
                req.setAttribute("keyword",  keyword);
                req.setAttribute("page",     page);
                req.getRequestDispatcher("/pages/admin/complaints.jsp").forward(req, resp);
                break;

            case "/admin/employees":
            case "/admin/employees/add":
                try {
                    req.setAttribute("employees",   empDAO.findAll());
                    req.setAttribute("departments", deptDAO.findAll());
                } catch (Exception e) { logger.warning(e.getMessage()); }
                req.getRequestDispatcher("/pages/admin/employees.jsp").forward(req, resp);
                break;

            case "/admin/departments":
            case "/admin/departments/add":
                try {
                    List<Department> depts = deptDAO.findAll();
                    req.setAttribute("departments", depts);
                    // Compute per-department live stats (officer count, resolved, rate, volume)
                    // since these aren't stored columns - they're derived from real complaint data.
                    List<Map<String,Object>> deptStats = new ArrayList<>();
                    for (Department d : depts) {
                        List<Complaint> deptComplaints =complaintService.getComplaintsByDept(d.getId(),null);
                        long resolved = deptComplaints.stream()
                            .filter(c -> c.getStatus() == Complaint.Status.RESOLVED || c.getStatus() == Complaint.Status.CLOSED)
                            .count();
                        long volume = deptComplaints.size();
                        int rate = volume > 0 ? (int) Math.round((resolved * 100.0) / volume) : 0;
                        long officers = empDAO.findByDept(d.getId()).size();
                        Map<String,Object> stat = new HashMap<>();
                        stat.put("id", d.getId());
                        stat.put("name", d.getName());
                        stat.put("code", d.getCode());
                        stat.put("color", d.getColor() != null ? d.getColor() : "#3B82F6");
                        stat.put("icon", d.getIcon() != null ? d.getIcon() : "\uD83C\uDFE2");
                        stat.put("head", d.getHeadName() != null ? d.getHeadName() : "Unassigned");
                        stat.put("officers", officers);
                        stat.put("resolved", resolved);
                        stat.put("volume", volume);
                        stat.put("rate", rate);
                        stat.put("sla", d.getSlaHours() != null ? d.getSlaHours() : 72);
                        deptStats.add(stat);
                    }
                    req.setAttribute("deptStats", deptStats);
                } catch (Exception e) { logger.warning(e.getMessage()); }
                req.getRequestDispatcher("/pages/admin/departments.jsp").forward(req, resp);
                break;

            case "/admin/citizens":
                try {
                    List<User> cz = userService.getAllCitizens(0, 200);
                    Map<Long, Long> counts = new HashMap<>();
                    long active = 0, totalReports = 0;
                    for (User u : cz) {
                        long n = complaintService.countByCitizen(u.getId());
                        counts.put(u.getId(), n); totalReports += n;
                        if (u.isActive()) active++;
                    }
                    req.setAttribute("citizens", cz);
                    req.setAttribute("reportCounts", counts);
                    req.setAttribute("activeCitizens", active);
                    req.setAttribute("totalReports", totalReports);
                    req.setAttribute("canManage", user.getRole() == User.Role.SUPER_ADMIN);
                } catch (Exception e) { logger.warning(e.getMessage()); }
                req.getRequestDispatcher("/pages/admin/citizens.jsp").forward(req, resp);
                break;

            case "/admin/analytics":
                try { req.setAttribute("analyticsJson", buildAnalyticsJson(complaintService.findAll(1, 5000))); } catch (Exception e) { logger.warning("Analytics error: " + e); }
                req.getRequestDispatcher("/pages/admin/analytics.jsp").forward(req, resp);
                break;

            case "/admin/leaderboard":
                try { req.setAttribute("topEmployees", empDAO.getTopPerformers(20)); } catch (Exception e) { logger.warning(e.getMessage()); }
                req.getRequestDispatcher("/pages/admin/leaderboard.jsp").forward(req, resp);
                break;

            case "/admin/settings":
                req.getRequestDispatcher("/pages/admin/settings.jsp").forward(req, resp);
                break;

            case "/admin/audit":
                req.setAttribute("auditLogs", audit.recent(300));
                req.getRequestDispatcher("/pages/admin/audit.jsp").forward(req, resp);
                break;

            case "/admin/notifications":
                if ("1".equals(req.getParameter("read"))) notifDAO.markAllRead(user.getId());
                req.setAttribute("notifications", notifDAO.findByUser(user.getId(), 100));
                req.getRequestDispatcher("/pages/admin/notifications.jsp").forward(req, resp);
                break;

            case "/admin/map":
                try { req.setAttribute("departments", deptDAO.findAll()); } catch (Exception e) { logger.warning(e.getMessage()); }
                req.getRequestDispatcher("/pages/admin/map.jsp").forward(req, resp);
                break;

            case "/admin/profile":
                req.getRequestDispatcher("/pages/admin/profile.jsp").forward(req, resp);
                break;

            default:
                if (path.startsWith("/admin/complaint")) {
                    // mapping is /admin/complaint/* -> servletPath="/admin/complaint", id is in pathInfo
                    String pi = req.getPathInfo();
                    String complaintId = (pi == null || pi.length() < 2) ? "" : pi.substring(1);
                    try {
                        java.util.Optional<Complaint> found = complaintService.getByComplaintId(complaintId);
                        if (!found.isPresent()) { resp.sendError(404, "Complaint not found"); return; }
                        req.setAttribute("complaint", found.get());
                        req.setAttribute("employees",   activeEmployees());
                        req.setAttribute("departments", deptDAO.findAll());
                    } catch (Exception e) { logger.warning(e.getMessage()); }
                    req.getRequestDispatcher("/pages/admin/complaint-detail.jsp").forward(req, resp);
                } else {
                    resp.sendError(404);
                }
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User admin = requireAdmin(req, resp);
        if (admin == null) return;

        String path = req.getServletPath();

        switch (path) {
            case "/admin/assign": {
                String complaintId = req.getParameter("complaintId");
                Long deptId = parseLong(req.getParameter("deptId"));
                Long empId  = parseLong(req.getParameter("employeeId"));
                String back = safeBack(req.getParameter("returnTo"), "/admin/complaints");
                Complaint.Priority p = null;
                try { p = Complaint.Priority.valueOf(req.getParameter("priority")); } catch (Exception ignored) {}
                try {
                    complaintService.assignComplaint(complaintId, deptId, empId, p, req.getParameter("notes"), admin);
                    audit.log(admin, "COMPLAINT_ASSIGNED", "COMPLAINT", complaintId, "Assigned to employee #" + empId, req);
                    redirect(req, resp, back, "success", "assigned");
                } catch (RuntimeException e) {
                    redirect(req, resp, back, "error", e.getMessage());
                }
                break;
            }
            case "/admin/verify":
            case "/admin/approve": {
                String complaintId = req.getParameter("complaintId");
                String back = safeBack(req.getParameter("returnTo"), "/admin/complaints");
                try {
                    complaintService.approveComplaint(complaintId, req.getParameter("notes"), admin);
                    audit.log(admin, "COMPLAINT_APPROVED", "COMPLAINT", complaintId, "Approved", req);
                    redirect(req, resp, back, "success", "approved");
                } catch (RuntimeException e) {
                    redirect(req, resp, back, "error", e.getMessage());
                }
                break;
            }
            case "/admin/reject": {
                String complaintId = req.getParameter("complaintId");
                String reason      = req.getParameter("reason");
                String back = safeBack(req.getParameter("returnTo"), "/admin/complaints");
                try {
                    complaintService.rejectComplaint(complaintId, reason, admin);
                    audit.log(admin, "COMPLAINT_REJECTED", "COMPLAINT", complaintId, "Rejected: " + reason, req);
                    redirect(req, resp, back, "success", "rejected");
                } catch (RuntimeException e) {
                    redirect(req, resp, back, "error", e.getMessage());
                }
                break;
            }

            case "/admin/employees/edit": {
                Long empId = parseLong(req.getParameter("employeeId"));
                try {
                    Employee emp = empId == null ? null : empDAO.findById(empId).orElse(null);
                    if (emp == null) throw new IllegalArgumentException("Employee not found.");
                    String fn = req.getParameter("firstName");
                    String ln = req.getParameter("lastName");
                    String desig = req.getParameter("designation");
                    String deptIdStr = req.getParameter("departmentId");
                    User eu = userService.findById(emp.getUser().getId()).orElseThrow(() -> new IllegalArgumentException("User not found."));
                    if (fn != null && !fn.trim().isEmpty()) eu.setFirstName(fn.trim());
                    if (ln != null && !ln.trim().isEmpty()) eu.setLastName(ln.trim());
                    userDAO().update(eu);                      // the user row is a separate entity: save it explicitly
                    if (desig != null && !desig.trim().isEmpty()) emp.setDesignation(desig.trim());
                    Long newDept = parseLong(deptIdStr);
                    if (newDept != null) emp.setDepartment(deptDAO.findById(newDept).orElseThrow(() -> new IllegalArgumentException("Department not found.")));
                    empDAO.update(emp);
                    audit.log(admin, "EMPLOYEE_EDITED", "EMPLOYEE", String.valueOf(empId), eu.getEmail(), req);
                    redirect(req, resp, "/admin/employees", "success", "edited");
                } catch (RuntimeException e) {
                    redirect(req, resp, "/admin/employees", "error", e.getMessage());
                }
                break;
            }
            case "/admin/employees/add": {
                try {
                    Long deptId = parseLong(req.getParameter("departmentId"));
                    Department dept = deptId == null ? null : deptDAO.findById(deptId).orElse(null);
                    if (dept == null) throw new IllegalArgumentException("Please choose the employee's department.");
                    User empUser = userService.createStaff(req.getParameter("firstName"), req.getParameter("lastName"),
                            req.getParameter("email"), req.getParameter("mobile"), req.getParameter("password"), User.Role.EMPLOYEE);
                    Employee emp = new Employee();
                    emp.setUser(empUser);
                    emp.setDepartment(dept);
                    String desig = req.getParameter("designation");
                    emp.setDesignation(desig != null && !desig.trim().isEmpty() ? desig.trim() : "Field Officer");
                    empDAO.save(emp);
                    audit.log(admin, "EMPLOYEE_CREATED", "EMPLOYEE", String.valueOf(emp.getId()), empUser.getEmail(), req);
                    redirect(req, resp, "/admin/employees", "success", "added");
                } catch (RuntimeException e) {
                    req.setAttribute("error", e.getMessage());
                    req.setAttribute("employees", empDAO.findAll());
                    req.setAttribute("departments", deptDAO.findAll());
                    req.setAttribute("formOpen", true);
                    req.getRequestDispatcher("/pages/admin/employees.jsp").forward(req, resp);
                }
                break;
            }
            case "/admin/departments/add": {
                try {
                    Department dept = new Department();
                    dept.setName(req.getParameter("name"));
                    dept.setCode(req.getParameter("code") != null ? req.getParameter("code").toUpperCase() : "");
                    dept.setHeadName(req.getParameter("headName"));
                    dept.setHeadEmail(req.getParameter("headEmail"));
                    dept.setIcon(req.getParameter("icon"));
                    String slaHours = req.getParameter("slaHours");
                    if (slaHours != null && !slaHours.isEmpty()) dept.setSlaHours(Integer.parseInt(slaHours));
                    deptDAO.save(dept);
                    resp.sendRedirect(req.getContextPath() + "/admin/departments?success=added");
                } catch (Exception e) {
                    resp.sendRedirect(req.getContextPath() + "/admin/departments?error=" + enc(e.getMessage()));
                }
                break;
            }

            case "/admin/departments/edit": {
                try {
                    Long departmentId = parseLong(req.getParameter("departmentId"));
                    if (departmentId == null) {
                        throw new IllegalArgumentException( "Department ID is required.");
                    }
                    Department department = deptDAO.findById(departmentId).orElseThrow(() -> new RuntimeException("Department not found."));
                    String name = req.getParameter("name");
                    String code = req.getParameter("code");
                    String headName = req.getParameter("headName");
                    String slaHours = req.getParameter("slaHours");

                    if (name != null && !name.trim().isEmpty()) {
                        department.setName(name.trim());
                    }

                    if (code != null && !code.trim().isEmpty()) {
                        department.setCode(code.trim().toUpperCase());
                    }

                    department.setHeadName(headName);

                    if (slaHours != null && !slaHours.trim().isEmpty()) {
                        department.setSlaHours(Integer.parseInt(slaHours.trim()));
                    }

                    deptDAO.update(department);
                    resp.sendRedirect(req.getContextPath() + "/admin/departments?success=edited");
                } catch (Exception e) {
                    logger.warning("Edit department error: "+ e.getMessage());
                    resp.sendRedirect(req.getContextPath() + "/admin/departments?error=" + java.net.URLEncoder.encode(e.getMessage(),java.nio.charset.StandardCharsets.UTF_8));
                }
                break;
            }

            case "/admin/update-status": {
                String cId = req.getParameter("complaintId");
                String back = safeBack(req.getParameter("returnTo"), "/admin/complaints");
                try {
                    complaintService.updateStatus(cId, req.getParameter("status"), req.getParameter("notes"), admin);
                    audit.log(admin, "STATUS_CHANGED", "COMPLAINT", cId, req.getParameter("status"), req);
                    redirect(req, resp, back, "success", "status_updated");
                } catch (RuntimeException e) {
                    redirect(req, resp, back, "error", e.getMessage());
                }
                break;
            }
            case "/admin/deactivate-employee": {
                Long empId = parseLong(req.getParameter("employeeId"));
                boolean off = "deactivate".equals(req.getParameter("action"));
                try {
                    Employee emp = empId == null ? null : empDAO.findById(empId).orElse(null);
                    if (emp == null) throw new IllegalArgumentException("Employee not found.");
                    if (off && emp.getActiveTaskCount() > 0)
                        throw new IllegalStateException("This employee still has " + emp.getActiveTaskCount()
                                + " open complaint(s). Re-assign them first.");
                    emp.setEmployeeStatus(off ? Employee.EmployeeStatus.INACTIVE : Employee.EmployeeStatus.ACTIVE);
                    empDAO.update(emp);
                    audit.log(admin, off ? "EMPLOYEE_DEACTIVATED" : "EMPLOYEE_ACTIVATED", "EMPLOYEE", String.valueOf(empId), null, req);
                    redirect(req, resp, "/admin/employees", "success", "updated");
                } catch (RuntimeException e) {
                    redirect(req, resp, "/admin/employees", "error", e.getMessage());
                }
                break;
            }
            default:
                resp.sendError(404);
                break;
        }
    }

    private User requireAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        User u = (User) session.getAttribute("user");
        if (u.getRole() != User.Role.ADMIN && u.getRole() != User.Role.SUPER_ADMIN) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return null;
        }
        return u;
    }

    /** Real numbers for the dashboard charts, map and recent list (replaces the old hard-coded demo arrays). */
    private String buildDashJson(List<Complaint> all) {
        Map<String,Object> m = new HashMap<>();
        java.time.LocalDate today = java.time.LocalDate.now();
        List<String> labels = new ArrayList<>(); List<Integer> filed = new ArrayList<>(), resolved = new ArrayList<>(), esc = new ArrayList<>();
        for (int i = 11; i >= 0; i--) {
            java.time.YearMonth ym = java.time.YearMonth.from(today).minusMonths(i);
            labels.add(ym.getMonth().getDisplayName(java.time.format.TextStyle.SHORT, java.util.Locale.ENGLISH));
            int f = 0, r = 0, e = 0;
            for (Complaint c : all) {
                if (c.getCreatedAt() != null && java.time.YearMonth.from(c.getCreatedAt()).equals(ym)) {
                    f++;
                    if (c.isResolvedOrClosed()) r++;
                    if (Boolean.TRUE.equals(c.getIsEscalated())) e++;
                }
            }
            filed.add(f); resolved.add(r); esc.add(e);
        }
        m.put("labels", labels); m.put("filed", filed); m.put("resolved", resolved); m.put("escalated", esc);

        Map<String,Integer> cats = new java.util.LinkedHashMap<>();
        for (Complaint c : all) cats.merge(c.getCategory().name().replace('_', ' '), 1, Integer::sum);
        m.put("categories", cats);

        List<Map<String,Object>> depts = new ArrayList<>();
        for (Department d : deptDAO.findAll()) {
            int tot = 0, done = 0;
            for (Complaint c : all) if (c.getDepartment() != null && c.getDepartment().getId().equals(d.getId())) { tot++; if (c.isResolvedOrClosed()) done++; }
            Map<String,Object> x = new HashMap<>();
            x.put("name", d.getCode()); x.put("rate", tot == 0 ? 0 : Math.round(done * 100.0 / tot)); x.put("total", tot);
            depts.add(x);
        }
        m.put("departments", depts);

        List<Map<String,Object>> work = new ArrayList<>();
        for (Employee e : empDAO.findAll()) {
            if (e.getEmployeeStatus() != Employee.EmployeeStatus.ACTIVE) continue;
            Map<String,Object> x = new HashMap<>();
            x.put("name", e.getName()); x.put("active", e.getActiveTaskCount());
            work.add(x);
        }
        m.put("workload", work);

        List<Map<String,Object>> pts = new ArrayList<>(), recent = new ArrayList<>();
        for (Complaint c : all) {
            Map<String,Object> x = new HashMap<>();
            x.put("id", c.getComplaintId()); x.put("title", c.getTitle()); x.put("status", c.getStatus().name());
            x.put("priority", c.getPriority() == null ? "MEDIUM" : c.getPriority().name());
            x.put("ward", c.getWard() == null ? "" : c.getWard()); x.put("when", c.getCreatedAtStr());
            if (c.getLatitude() != null && c.getLongitude() != null) { Map<String,Object> pt = new HashMap<>(x); pt.put("lat", c.getLatitude()); pt.put("lng", c.getLongitude()); pts.add(pt); }
            if (!c.isResolvedOrClosed() && c.getStatus() != Complaint.Status.REJECTED && recent.size() < 8) recent.add(x);
        }
        m.put("points", pts); m.put("recent", recent);
        return new com.google.gson.Gson().toJson(m);
    }


    /** Real numbers for the analytics page: everything is computed from the complaints table. */
    private String buildAnalyticsJson(List<Complaint> all) {
        Map<String,Object> m = new HashMap<>();
        java.time.LocalDate today = java.time.LocalDate.now();
        int total = all.size(), done = 0, ratingN = 0; double ratingSum = 0;
        for (Complaint c : all) {
            if (c.isResolvedOrClosed()) done++;
            if (c.getFeedback() != null && c.getFeedback().getRating() != null) { ratingN++; ratingSum += c.getFeedback().getRating(); }
        }
        m.put("total", total);
        m.put("resolutionRate", total == 0 ? 0 : Math.round(done * 1000.0 / total) / 10.0);
        m.put("avgHours", Math.round(complaintService.avgResolutionHours() * 10) / 10.0);
        m.put("avgRating", ratingN == 0 ? 0 : Math.round(ratingSum * 10 / ratingN) / 10.0);
        m.put("ratingCount", ratingN);

        List<String> labels = new ArrayList<>(); List<Integer> filed = new ArrayList<>(), res = new ArrayList<>(), esc = new ArrayList<>();
        List<Object> sla = new ArrayList<>(), sat = new ArrayList<>();
        for (int i = 11; i >= 0; i--) {
            java.time.YearMonth ym = java.time.YearMonth.from(today).minusMonths(i);
            labels.add(ym.getMonth().getDisplayName(java.time.format.TextStyle.SHORT, java.util.Locale.ENGLISH));
            int f = 0, r = 0, e = 0, slaOk = 0, slaN = 0, rn = 0; double rs = 0;
            for (Complaint c : all) {
                if (c.getCreatedAt() != null && java.time.YearMonth.from(c.getCreatedAt()).equals(ym)) {
                    f++; if (c.isResolvedOrClosed()) r++; if (Boolean.TRUE.equals(c.getIsEscalated())) e++;
                }
                if (c.getResolvedAt() != null && java.time.YearMonth.from(c.getResolvedAt()).equals(ym)) {
                    if (c.getSlaDeadline() != null) { slaN++; if (!c.getResolvedAt().isAfter(c.getSlaDeadline())) slaOk++; }
                    if (c.getFeedback() != null && c.getFeedback().getRating() != null) { rn++; rs += c.getFeedback().getRating(); }
                }
            }
            filed.add(f); res.add(r); esc.add(e);
            sla.add(slaN == 0 ? null : Math.round(slaOk * 1000.0 / slaN) / 10.0);
            sat.add(rn == 0 ? null : Math.round(rs * 10 / rn) / 10.0);
        }
        m.put("labels", labels); m.put("filed", filed); m.put("resolved", res); m.put("escalated", esc); m.put("sla", sla); m.put("sat", sat);

        Map<String,Integer> cats = new java.util.LinkedHashMap<>(), wards = new HashMap<>(), wardDone = new HashMap<>(), prio = new java.util.LinkedHashMap<>();
        for (String p : new String[]{"LOW","MEDIUM","HIGH","EMERGENCY"}) prio.put(p, 0);
        for (Complaint c : all) {
            cats.merge(c.getCategory().name().replace('_', ' '), 1, Integer::sum);
            if (c.getWard() != null) { wards.merge(c.getWard(), 1, Integer::sum); if (c.isResolvedOrClosed()) wardDone.merge(c.getWard(), 1, Integer::sum); }
            if (c.getPriority() != null) prio.merge(c.getPriority().name(), 1, Integer::sum);
        }
        m.put("categories", cats); m.put("priority", prio);
        List<Map.Entry<String,Integer>> sorted = new ArrayList<>(wards.entrySet());
        sorted.sort((a, b) -> b.getValue() - a.getValue());
        List<String> wl = new ArrayList<>(); List<Integer> wt = new ArrayList<>(), wr = new ArrayList<>();
        for (int i = 0; i < Math.min(10, sorted.size()); i++) { wl.add(sorted.get(i).getKey()); wt.add(sorted.get(i).getValue()); wr.add(wardDone.getOrDefault(sorted.get(i).getKey(), 0)); }
        m.put("wardLabels", wl); m.put("wardTotal", wt); m.put("wardResolved", wr);

        List<String> dl = new ArrayList<>(); List<Integer> dres = new ArrayList<>(), dpen = new ArrayList<>();
        for (Department d : deptDAO.findAll()) {
            int r = 0, p = 0;
            for (Complaint c : all) if (c.getDepartment() != null && c.getDepartment().getId().equals(d.getId())) { if (c.isResolvedOrClosed()) r++; else if (c.getStatus() != Complaint.Status.REJECTED) p++; }
            dl.add(d.getName()); dres.add(r); dpen.add(p);
        }
        m.put("deptLabels", dl); m.put("deptResolved", dres); m.put("deptPending", dpen);

        List<String> dayL = new ArrayList<>(); List<Integer> dayV = new ArrayList<>();
        for (int i = 13; i >= 0; i--) {
            java.time.LocalDate d = today.minusDays(i);
            dayL.add(d.getDayOfMonth() + " " + d.getMonth().getDisplayName(java.time.format.TextStyle.SHORT, java.util.Locale.ENGLISH));
            int n = 0; for (Complaint c : all) if (c.getCreatedAt() != null && c.getCreatedAt().toLocalDate().equals(d)) n++;
            dayV.add(n);
        }
        m.put("dayLabels", dayL); m.put("dayValues", dayV);
        return new com.google.gson.GsonBuilder().serializeNulls().create().toJson(m);
    }

    private java.util.List<Employee> activeEmployees() {
        java.util.List<Employee> out = new ArrayList<>();
        for (Employee e : empDAO.findAll())
            if (e.getEmployeeStatus() == Employee.EmployeeStatus.ACTIVE) out.add(e);
        return out;
    }

    private com.civicsense.dao.UserDAO userDAO() {
        return (com.civicsense.dao.UserDAO) getServletContext().getAttribute("userDAO");
    }

    /** Redirects to {back}?key=value, adding to an existing query string when there is one. */
    private static void redirect(HttpServletRequest req, HttpServletResponse resp, String back, String key, String value) throws IOException {
        resp.sendRedirect(req.getContextPath() + back + (back.contains("?") ? "&" : "?") + key + "=" + enc(value));
    }

    private static String enc(String s) {
        return java.net.URLEncoder.encode(s == null ? "Error" : s, java.nio.charset.StandardCharsets.UTF_8);
    }

    /** Only allow redirects to our own /admin/ pages. */
    private static String safeBack(String p, String def) {
        if (p == null || !p.startsWith("/admin/") || p.contains("//") || p.contains("\\") || p.contains(":")) return def;
        return p;
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }

    private Long parseLong(String s) {
        try { return s == null ? null : Long.parseLong(s); } catch (Exception e) { return null; }
    }
}
