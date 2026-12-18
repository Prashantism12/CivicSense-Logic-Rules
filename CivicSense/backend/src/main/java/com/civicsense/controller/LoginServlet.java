package com.civicsense.controller;

import java.io.IOException;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.civicsense.model.User;
import com.civicsense.service.AuditService;
import com.civicsense.service.UserService;

/**
 * Passwordless sign-in for every role.
 *   step 1  POST email + role tab        -> a 6-digit code is e-mailed
 *   step 2  POST action=verify + otp     -> session is created
 *   POST action=resend / action=change   -> new code / start over with another e-mail
 */
@WebServlet(urlPatterns = {"/login", "/logout"})
public class LoginServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(LoginServlet.class.getName());
    private static final String PENDING_ID = "pendingUserId";
    private static final String PENDING_ROLE = "pendingRole";
    private static final int MAX_CODE_REQUESTS = 8;       // per browser session, blunt brute-force / mail-bomb guard

    private UserService userService;
    private AuditService audit;

    @Override
    public void init() {
        userService = (UserService) getServletContext().getAttribute("userService");
        audit = (AuditService) getServletContext().getAttribute("auditService");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("/logout".equals(req.getServletPath())) { logout(req, resp); return; }
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            redirectByRole((User) session.getAttribute("user"), req, resp);
            return;
        }
        String msg = req.getParameter("msg");
        if ("logged_out".equals(msg)) req.setAttribute("success", "You have been signed out.");
        if ("deactivated".equals(msg)) req.setAttribute("error", "This account has been deactivated. Please contact the administrator.");
        if ("registered".equals(msg)) req.setAttribute("success", "Your e-mail is verified. Welcome to CivicSense!");
        String tab = req.getParameter("role");
        if (tab != null) req.setAttribute("selectedRole", UserService.roleFromTab(tab).name());
        forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("/logout".equals(req.getServletPath())) { logout(req, resp); return; }
        HttpSession session = req.getSession(true);
        String action = req.getParameter("action");
        if (action == null) action = "request";

        switch (action) {
            case "verify": verify(req, resp, session); break;
            case "password": passwordLogin(req, resp, session); break;
            case "resend": resend(req, resp, session); break;
            case "change":
                session.removeAttribute(PENDING_ID);
                session.removeAttribute(PENDING_ROLE);
                forward(req, resp);
                break;
            default: request(req, resp, session);
        }
    }

    // ── step 1 ──
    private void request(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws ServletException, IOException {
        String email = req.getParameter("email") == null ? "" : req.getParameter("email").trim();
        String tab = req.getParameter("role");
        User.Role role = UserService.roleFromTab(tab);
        req.setAttribute("selectedRole", role.name());
        if (role != User.Role.CITIZEN) {
            req.setAttribute("error", "Employees and administrators must sign in with their password.");
            req.setAttribute("emailValue", email);
            forward(req, resp);
            return;
        }
        if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            req.setAttribute("error", "Please enter a valid e-mail address.");
            forward(req, resp);
            return;
        }
        if (!allowCodeRequest(session)) { tooMany(req, resp); return; }
        try {
            User u = userService.requestLoginOtp(email, role);
            session.setAttribute(PENDING_ID, u.getId());
            session.setAttribute(PENDING_ROLE, role.name());
            showOtp(req, u, "We sent a 6-digit verification code to " + u.getEmail() + ". It is valid for "
                    + UserService.OTP_MINUTES + " minutes.");
            forward(req, resp);
        } catch (UserService.AuthException e) {
            audit.log(null, "LOGIN_REQUEST_FAILED", "USER", email, role + ": " + e.getMessage(), req);
            req.setAttribute("error", e.getMessage());
            req.setAttribute("emailValue", email);
            forward(req, resp);
        } catch (Exception e) {
            logger.warning("Login request failed: " + e);
            req.setAttribute("error", "Something went wrong. Please try again.");
            forward(req, resp);
        }
    }

    private void passwordLogin(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        User.Role role = UserService.roleFromTab(req.getParameter("role"));
        req.setAttribute("selectedRole", role.name());
        try {
            User u = userService.authenticateStaff(email, password, role);
            session.invalidate();
            HttpSession s = req.getSession(true);
            s.setAttribute("user", u); s.setAttribute("userId", u.getId());
            s.setAttribute("userRole", u.getRole().name()); s.setAttribute("userName", u.getName());
            s.setMaxInactiveInterval(30 * 60);
            audit.log(u, "LOGIN", "USER", String.valueOf(u.getId()), "Signed in with password", req);
            redirectByRole(u, req, resp);
        } catch (UserService.AuthException e) {
            audit.log(null, "LOGIN_FAILED", "USER", email, role + ": " + e.getMessage(), req);
            req.setAttribute("error", e.getMessage());
            req.setAttribute("emailValue", email);
            forward(req, resp);
        }
    }

    // ── step 2 ──
    private void verify(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws ServletException, IOException {
        Long pid = (Long) session.getAttribute(PENDING_ID);
        if (pid == null) {
            req.setAttribute("error", "Your sign-in session expired. Please enter your e-mail again.");
            forward(req, resp);
            return;
        }
        User u = userService.findById(pid).orElse(null);
        String code = req.getParameter("otp");
        req.setAttribute("selectedRole", String.valueOf(session.getAttribute(PENDING_ROLE)));
        try {
            if (u == null || code == null || !userService.verifyOtp(u, code)) {
                audit.log(u, "LOGIN_FAILED", "USER", String.valueOf(pid), "Wrong or expired code", req);
                if (u != null) showOtp(req, u, null);
                req.setAttribute("error", "Invalid or expired code. Please check your e-mail or request a new code.");
                forward(req, resp);
                return;
            }
        } catch (UserService.AuthException e) {
            showOtp(req, u, null);
            req.setAttribute("error", e.getMessage());
            forward(req, resp);
            return;
        }
        u = userService.findById(pid).get();               // reload: emailVerified / lastLogin changed
        session.removeAttribute(PENDING_ID);
        session.removeAttribute(PENDING_ROLE);
        session.removeAttribute("codeRequests");
        HttpSession old = req.getSession(false);
        if (old != null) old.invalidate();                  // new session id after authentication
        HttpSession s = req.getSession(true);
        s.setAttribute("user", u);
        s.setAttribute("userId", u.getId());
        s.setAttribute("userRole", u.getRole().name());
        s.setAttribute("userName", u.getName());
        s.setMaxInactiveInterval(30 * 60);
        audit.log(u, "LOGIN", "USER", String.valueOf(u.getId()), "Signed in with e-mail code", req);
        redirectByRole(u, req, resp);
    }

    private void resend(HttpServletRequest req, HttpServletResponse resp, HttpSession session)
            throws ServletException, IOException {
        Long pid = (Long) session.getAttribute(PENDING_ID);
        User u = pid == null ? null : userService.findById(pid).orElse(null);
        if (u == null) {
            req.setAttribute("error", "Your sign-in session expired. Please enter your e-mail again.");
            forward(req, resp);
            return;
        }
        req.setAttribute("selectedRole", String.valueOf(session.getAttribute(PENDING_ROLE)));
        showOtp(req, u, null);
        if (!allowCodeRequest(session)) { tooMany(req, resp); return; }
        try {
            userService.issueOtp(u, false);
            req.setAttribute("info", "A new code has been sent to " + u.getEmail() + ".");
        } catch (UserService.AuthException e) {
            req.setAttribute("error", e.getMessage());
        }
        forward(req, resp);
    }

    private void logout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession s = req.getSession(false);
        if (s != null) {
            User u = (User) s.getAttribute("user");
            if (u != null) audit.log(u, "LOGOUT", "USER", String.valueOf(u.getId()), "Signed out", req);
            s.invalidate();
        }
        resp.sendRedirect(req.getContextPath() + "/login?msg=logged_out");
    }

    // ── helpers ──
    private boolean allowCodeRequest(HttpSession s) {
        Integer n = (Integer) s.getAttribute("codeRequests");
        n = n == null ? 1 : n + 1;
        s.setAttribute("codeRequests", n);
        return n <= MAX_CODE_REQUESTS;
    }

    private void tooMany(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("error", "Too many code requests. Please wait a while and try again.");
        forward(req, resp);
    }

    private void showOtp(HttpServletRequest req, User u, String info) {
        req.setAttribute("showOtp", true);
        req.setAttribute("otpEmail", u.getEmail());
        if (info != null) req.setAttribute("info", info);
    }

    private void forward(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/pages/login.jsp").forward(req, resp);
    }

    static void redirectByRole(User user, HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String ctx = req.getContextPath();
        switch (user.getRole()) {
            case CITIZEN:     resp.sendRedirect(ctx + "/citizen/dashboard");    break;
            case EMPLOYEE:    resp.sendRedirect(ctx + "/employee/dashboard");   break;
            case ADMIN:       resp.sendRedirect(ctx + "/admin/dashboard");      break;
            case SUPER_ADMIN: resp.sendRedirect(ctx + "/superadmin/dashboard"); break;
            default:          resp.sendRedirect(ctx + "/");                     break;
        }
    }
}
