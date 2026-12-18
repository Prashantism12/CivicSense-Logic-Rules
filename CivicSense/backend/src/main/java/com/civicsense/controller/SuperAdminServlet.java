package com.civicsense.controller;

import java.io.IOException;
import java.util.List;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.civicsense.dao.ComplaintDAO;
import com.civicsense.dao.EmployeeDAO;
import com.civicsense.dao.UserDAO;
import com.civicsense.model.Complaint;
import com.civicsense.model.User;
import com.civicsense.service.AuditService;
import com.civicsense.service.UserService;

/**
 * Super Admin: system overview and management of admins, employees and citizens.
 * (Complaint management is shared with the admin pages under /admin/, which a Super Admin may also open.)
 * AuthFilter already restricts /superadmin/** to SUPER_ADMIN; every action is re-checked here as well.
 */
@WebServlet(urlPatterns = {
    "/superadmin/dashboard", "/superadmin/users", "/superadmin/users/add", "/superadmin/users/status"
})
public class SuperAdminServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(SuperAdminServlet.class.getName());
    private UserService userService;
    private UserDAO userDAO;
    private ComplaintDAO complaintDAO;
    private EmployeeDAO empDAO;
    private AuditService audit;

    @Override
    public void init() {
        userService  = (UserService)  getServletContext().getAttribute("userService");
        userDAO      = (UserDAO)      getServletContext().getAttribute("userDAO");
        complaintDAO = (ComplaintDAO) getServletContext().getAttribute("cDAO");
        empDAO       = (EmployeeDAO)  getServletContext().getAttribute("empDAO");
        audit        = (AuditService) getServletContext().getAttribute("auditService");
    }

    private User me(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User u = (User) req.getSession().getAttribute("user");
        if (u == null || u.getRole() != User.Role.SUPER_ADMIN) { resp.sendError(403); return null; }
        return u;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User me = me(req, resp);
        if (me == null) return;

        if ("/superadmin/dashboard".equals(req.getServletPath())) {
            req.setAttribute("superAdmins", userDAO.countByRole(User.Role.SUPER_ADMIN));
            req.setAttribute("adminCount", userDAO.countByRole(User.Role.ADMIN));
            req.setAttribute("employeeCount", userDAO.countByRole(User.Role.EMPLOYEE));
            req.setAttribute("citizenCount", userDAO.countByRole(User.Role.CITIZEN));
            req.setAttribute("inactiveUsers", userDAO.countAll() - userDAO.countByRoleAndStatus(User.Role.CITIZEN, User.AccountStatus.ACTIVE)
                    - userDAO.countByRoleAndStatus(User.Role.EMPLOYEE, User.AccountStatus.ACTIVE)
                    - userDAO.countByRoleAndStatus(User.Role.ADMIN, User.AccountStatus.ACTIVE)
                    - userDAO.countByRoleAndStatus(User.Role.SUPER_ADMIN, User.AccountStatus.ACTIVE));
            req.setAttribute("totalComplaints", complaintDAO.countAll());
            req.setAttribute("awaitingReview", complaintDAO.countByStatuses(ComplaintDAO.AWAITING_REVIEW));
            req.setAttribute("inProgress", complaintDAO.countByStatuses(java.util.Arrays.asList(Complaint.Status.ASSIGNED, Complaint.Status.IN_PROGRESS)));
            req.setAttribute("resolved", complaintDAO.countByStatuses(ComplaintDAO.DONE_STATUSES));
            req.setAttribute("rejected", complaintDAO.countByStatus(Complaint.Status.REJECTED));
            req.setAttribute("recentComplaints", complaintDAO.findAll(1, 8));
            req.setAttribute("auditLogs", audit.recent(8));
            req.getRequestDispatcher("/pages/superadmin/dashboard.jsp").forward(req, resp);
            return;
        }

        // users list: ?role=ADMIN|EMPLOYEE|CITIZEN|SUPER_ADMIN&q=search
        String roleParam = req.getParameter("role");
        User.Role role = User.Role.ADMIN;
        try { if (roleParam != null) role = User.Role.valueOf(roleParam); } catch (IllegalArgumentException ignored) { }
        String q = req.getParameter("q");
        List<User> users = userDAO.findByRoleSearch(role, q);
        req.setAttribute("users", users);
        req.setAttribute("roleFilter", role.name());
        req.setAttribute("q", q == null ? "" : q);
        req.setAttribute("success", req.getParameter("success"));
        if (req.getParameter("error") != null) req.setAttribute("error", req.getParameter("error"));
        req.getRequestDispatcher("/pages/superadmin/users.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User me = me(req, resp);
        if (me == null) return;
        String back = "/superadmin/users";
        try {
            if ("/superadmin/users/add".equals(req.getServletPath())) {
                User.Role role = User.Role.valueOf(req.getParameter("role"));
                if (role != User.Role.ADMIN && role != User.Role.SUPER_ADMIN)
                    throw new IllegalArgumentException("Admins and Super Admins are created here. Add employees from the Admin > Employees page, citizens register themselves.");
                User u = userService.createStaff(req.getParameter("firstName"), req.getParameter("lastName"),
                        req.getParameter("email"), req.getParameter("mobile"), req.getParameter("password"), role);
                audit.log(me, "USER_CREATED", "USER", String.valueOf(u.getId()), role + " " + u.getEmail(), req);
                back += "?role=" + role.name();
                redirect(req, resp, back, "success", "added");
            } else if ("/superadmin/users/status".equals(req.getServletPath())) {
                Long id = Long.parseLong(req.getParameter("userId"));
                boolean active = "activate".equals(req.getParameter("action"));
                User target = userDAO.findById(id).orElseThrow(() -> new IllegalArgumentException("User not found."));
                back += "?role=" + target.getRole().name();
                if (target.getId().equals(me.getId())) throw new IllegalStateException("You cannot deactivate your own account.");
                if (!active && target.getRole() == User.Role.SUPER_ADMIN
                        && userDAO.countByRoleAndStatus(User.Role.SUPER_ADMIN, User.AccountStatus.ACTIVE) <= 1)
                    throw new IllegalStateException("At least one active Super Admin must remain.");
                userService.setStatus(id, active ? User.AccountStatus.ACTIVE : User.AccountStatus.INACTIVE);
                if (target.getRole() == User.Role.EMPLOYEE) {
                    empDAO.findByUserId(id).ifPresent(e -> {
                        e.setEmployeeStatus(active ? com.civicsense.model.Employee.EmployeeStatus.ACTIVE : com.civicsense.model.Employee.EmployeeStatus.INACTIVE);
                        empDAO.update(e);
                    });
                }
                audit.log(me, active ? "USER_ACTIVATED" : "USER_DEACTIVATED", "USER", String.valueOf(id), target.getEmail(), req);
                redirect(req, resp, back, "success", active ? "activated" : "deactivated");
            } else resp.sendError(404);
        } catch (IllegalArgumentException | IllegalStateException | UserService.AuthException e) {
            redirect(req, resp, back, "error", e.getMessage());
        } catch (RuntimeException e) {
            logger.warning("Super admin action failed: " + e);
            redirect(req, resp, back, "error", "The action failed. Please try again.");
        }
    }

    private static void redirect(HttpServletRequest req, HttpServletResponse resp, String back, String k, String v) throws IOException {
        resp.sendRedirect(req.getContextPath() + back + (back.contains("?") ? "&" : "?") + k + "="
                + java.net.URLEncoder.encode(v == null ? "Error" : v, java.nio.charset.StandardCharsets.UTF_8));
    }
}
