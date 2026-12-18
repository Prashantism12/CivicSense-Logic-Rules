package com.civicsense.controller;

import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import com.civicsense.dao.EmployeeDAO;
import com.civicsense.model.Complaint;
import com.civicsense.model.Employee;
import com.civicsense.model.User;
import com.civicsense.service.ComplaintService;
import com.civicsense.util.UploadStore;

@WebServlet(urlPatterns = {
    "/employee/dashboard",
    "/employee/tasks",
    "/employee/task/*",
    "/employee/submit-resolution",
    "/employee/profile"
})
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 20 * 1024 * 1024)
public class EmployeeServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(EmployeeServlet.class.getName());
    private ComplaintService complaintService;
    private EmployeeDAO empDAO;
    private com.civicsense.service.AuditService audit;

    @Override
    public void init() {
        complaintService = (ComplaintService) getServletContext().getAttribute("complaintService");
        empDAO           = (EmployeeDAO)      getServletContext().getAttribute("empDAO");
        audit            = (com.civicsense.service.AuditService) getServletContext().getAttribute("auditService");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = requireEmployee(req, resp);
        if (user == null) return;

        Optional<Employee> empOpt = empDAO.findByUserId(user.getId());
        String path = req.getServletPath();

        if (!empOpt.isPresent()) {
            logger.warning("No Employee record for userId=" + user.getId());
            req.setAttribute("tasks", new ArrayList<Complaint>());
            req.setAttribute("activeTasks", 0L);
            req.setAttribute("employee", null);
            String jsp = "/employee/profile".equals(path) ? "profile" : "dashboard";
            req.getRequestDispatcher("/pages/employee/" + jsp + ".jsp").forward(req, resp);
            return;
        }
        Employee emp = empOpt.get();
        req.setAttribute("employee", emp);

        switch (path) {
            case "/employee/dashboard": {
                List<Complaint> all = loadAll(emp);
                long active = all.stream().filter(c -> c.getStatus() != Complaint.Status.RESOLVED
                        && c.getStatus() != Complaint.Status.CLOSED && c.getStatus() != Complaint.Status.REJECTED).count();
                req.setAttribute("tasks", all);
                req.setAttribute("activeTasks", active);
                req.setAttribute("resolvedTotal", all.stream().filter(Complaint::isResolvedOrClosed).count());
                req.getRequestDispatcher("/pages/employee/dashboard.jsp").forward(req, resp);
                return;
            }
            case "/employee/tasks": {
                req.setAttribute("tasks", loadAll(emp));
                req.getRequestDispatcher("/pages/employee/tasks.jsp").forward(req, resp);
                return;
            }
            case "/employee/profile": {
                List<Complaint> all = loadAll(emp);
                req.setAttribute("tasks", all);
                req.setAttribute("resolvedTotal", all.stream().filter(Complaint::isResolvedOrClosed).count());
                req.getRequestDispatcher("/pages/employee/profile.jsp").forward(req, resp);
                return;
            }
            case "/employee/task": {
                String pi = req.getPathInfo();           // "/CS-2026-00001"
                if (pi == null || pi.length() < 2) { resp.sendRedirect(req.getContextPath() + "/employee/tasks"); return; }
                Optional<Complaint> opt = complaintService.getByComplaintId(pi.substring(1));
                if (!opt.isPresent()) { resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Complaint not found"); return; }
                Complaint c = opt.get();
                if (c.getAssignedEmployee() == null || !c.getAssignedEmployee().getId().equals(emp.getId())) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "This complaint is not assigned to you.");
                    return;
                }
                req.setAttribute("complaint", c);
                req.getRequestDispatcher("/pages/employee/task-detail.jsp").forward(req, resp);
                return;
            }
            default:
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = requireEmployee(req, resp);
        if (user == null) return;
        Optional<Employee> empOpt = empDAO.findByUserId(user.getId());
        if (!empOpt.isPresent()) { resp.sendRedirect(req.getContextPath() + "/employee/dashboard"); return; }
        Employee emp = empOpt.get();

        if (!"/employee/submit-resolution".equals(req.getServletPath())) { resp.sendError(404); return; }

        String complaintId = req.getParameter("complaintId");
        String action = req.getParameter("action");
        String base = req.getContextPath() + "/employee/task/" + complaintId;
        try {
            if ("start".equals(action)) {
                complaintService.startWork(complaintId, emp.getId());
                audit.log(user, "WORK_STARTED", "COMPLAINT", complaintId, null, req);
                redirect(req, resp, base + "?success=started");
            } else if ("note".equals(action)) {
                complaintService.addProgressNote(complaintId, emp.getId(), req.getParameter("note"));
                audit.log(user, "PROGRESS_NOTE", "COMPLAINT", complaintId, null, req);
                redirect(req, resp, base + "?success=note");
            } else if ("help".equals(action)) {
                complaintService.requestHelp(complaintId, emp.getId(), req.getParameter("note"));
                audit.log(user, "HELP_REQUESTED", "COMPLAINT", complaintId, null, req);
                redirect(req, resp, base + "?success=help");
            } else {
                String notes = req.getParameter("resolutionNotes");
                String afterUrl = null;
                Part part = req.getPart("afterImage");
                if (part == null || part.getSize() == 0)
                    throw new IllegalArgumentException("Please upload the after-fix photo as proof.");
                byte[] data;
                try (InputStream in = part.getInputStream()) { data = in.readAllBytes(); }
                afterUrl = UploadStore.save("evidence", part.getSubmittedFileName(), data);
                complaintService.submitResolution(complaintId, emp.getId(), notes, afterUrl);
                audit.log(user, "COMPLAINT_RESOLVED", "COMPLAINT", complaintId, null, req);
                redirect(req, resp, base + "?success=resolved");
            }
        } catch (Exception e) {
            logger.warning("Employee action failed: " + e.getMessage());
            String m = URLEncoder.encode(e.getMessage() == null ? "Action failed" : e.getMessage(), StandardCharsets.UTF_8);
            redirect(req, resp, base + "?error=" + m);
        }
    }

    private List<Complaint> loadAll(Employee emp) {
        try { return complaintService.getAllComplaintsByEmployee(emp.getId()); }
        catch (Exception e) { logger.warning("Tasks load error: " + e.getMessage()); return new ArrayList<>(); }
    }

    private void redirect(HttpServletRequest req, HttpServletResponse resp, String url) throws IOException {
        // Fetch/AJAX callers (My Tasks page buttons) just need a status code
        if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
            resp.setStatus(HttpServletResponse.SC_OK);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"ok\":" + !url.contains("error=") + "}");
            return;
        }
        resp.sendRedirect(url);
    }

    private User requireEmployee(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        User u = (User) session.getAttribute("user");
        if (u.getRole() != User.Role.EMPLOYEE) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return null;
        }
        return u;
    }
}
