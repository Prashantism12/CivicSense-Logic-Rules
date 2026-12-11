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
import com.civicsense.service.UserService;
import com.civicsense.util.HdmcData;

/** Step 1: details -> OTP e-mailed.  Step 2: OTP verified -> logged in. */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(RegisterServlet.class.getName());
    private UserService userService;
    private com.civicsense.service.AuditService audit;

    @Override
    public void init() {
        userService = (UserService) getServletContext().getAttribute("userService");
        audit = (com.civicsense.service.AuditService) getServletContext().getAttribute("auditService");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            resp.sendRedirect(req.getContextPath() + "/citizen/dashboard");
            return;
        }
        String pending = session == null ? null : (String) session.getAttribute("pendingRegEmail");
        if (pending != null && "verify".equals(req.getParameter("step"))) {
            req.setAttribute("showVerify", true);
            req.setAttribute("verifyEmail", pending);
        }
        forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("verify".equals(action)) { verify(req, resp); return; }
        if ("resend".equals(action)) { resend(req, resp); return; }
        create(req, resp);
    }

    private void create(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String firstName = trim(req.getParameter("firstName"));
        String lastName  = trim(req.getParameter("lastName"));
        String email     = trim(req.getParameter("email"));
        String mobile    = trim(req.getParameter("mobile"));
        String ward      = trim(req.getParameter("ward"));

        String err = null;
        if (firstName.isEmpty() || lastName.isEmpty() || email.isEmpty() )
            err = "All required fields must be filled.";
        else if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) err = "Please enter a valid e-mail address.";
        else if (!mobile.isEmpty() && !mobile.matches("^[6-9]\\d{9}$")) err = "Enter a valid 10-digit Indian mobile number.";
        else if (!HdmcData.isValidWard(ward)) err = "Please select your Hubballi-Dharwad ward.";
        if (err != null) { fail(req, resp, err); return; }

        try {
            userService.registerPending(firstName, lastName, email, mobile, ward);
            req.getSession(true).setAttribute("pendingRegEmail", email.toLowerCase());
            req.setAttribute("showVerify", true);
            req.setAttribute("verifyEmail", email.toLowerCase());
            req.setAttribute("info", "We sent a 6-digit code to " + email + ". Enter it below to finish signing up.");
            forward(req, resp);
        } catch (IllegalArgumentException e) {
            fail(req, resp, e.getMessage());
        } catch (UserService.AuthException e) {
            fail(req, resp, e.getMessage());
        } catch (Exception e) {
            logger.warning("Registration failed: " + e);
            fail(req, resp, "Could not complete registration. Please try again.");
        }
    }

    private void verify(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        String email = session == null ? null : (String) session.getAttribute("pendingRegEmail");
        String otp = trim(req.getParameter("otp"));
        req.setAttribute("showVerify", true);
        req.setAttribute("verifyEmail", email);
        if (email == null) { req.setAttribute("showVerify", false); fail(req, resp, "Your sign-up session expired. Please register again."); return; }
        User u = userService.findByEmail(email).orElse(null);
        boolean ok = false;
        try { ok = u != null && userService.verifyOtp(u, otp); }
        catch (UserService.AuthException e) { req.setAttribute("error", e.getMessage()); forward(req, resp); return; }
        if (!ok) {
            req.setAttribute("error", "Invalid or expired code. Check your e-mail or request a new one.");
            forward(req, resp);
            return;
        }
        session.removeAttribute("pendingRegEmail");
        u = userService.findById(u.getId()).orElse(u);
        HttpSession old = req.getSession(false);
        if (old != null) old.invalidate();
        session = req.getSession(true);
        session.setAttribute("user", u);
        session.setAttribute("userId", u.getId());
        session.setAttribute("userRole", u.getRole().name());
        session.setAttribute("userName", u.getName());
        audit.log(u, "REGISTER", "USER", String.valueOf(u.getId()), "E-mail verified, citizen account active", req);
        resp.sendRedirect(req.getContextPath() + "/citizen/dashboard");
    }

    private void resend(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        String email = session == null ? null : (String) session.getAttribute("pendingRegEmail");
        req.setAttribute("showVerify", true);
        req.setAttribute("verifyEmail", email);
        try {
            if (email == null) throw new IllegalArgumentException("Your sign-up session expired. Please register again.");
            userService.resendOtp(email, true);
            req.setAttribute("info", "A new code has been sent to " + email + ".");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
        }
        forward(req, resp);
    }

    private void fail(HttpServletRequest req, HttpServletResponse resp, String msg) throws ServletException, IOException {
        req.setAttribute("error", msg);
        forward(req, resp);
    }

    private void forward(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/pages/register.jsp").forward(req, resp);
    }

    private String trim(String s) { return s == null ? "" : s.trim(); }
}
