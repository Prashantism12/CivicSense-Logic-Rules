package com.civicsense.filter;

import java.io.IOException;
import java.net.URI;
import java.util.Set;

import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.civicsense.dao.UserDAO;
import com.civicsense.model.User;

/**
 * Session + role-based access control for every request.
 *
 *   /citizen/**     CITIZEN only
 *   /employee/**    EMPLOYEE only
 *   /admin/**       ADMIN and SUPER_ADMIN
 *   /superadmin/**  SUPER_ADMIN only
 *
 * On every protected request the account is re-read from the database, so deactivating a user (or changing
 * their role) takes effect immediately, not when their session expires.
 * Cross-site POSTs are rejected (Origin / Referer must match this server) and protected pages are never cached,
 * so the Back button after logout does not show private data.
 */
public class AuthFilter implements Filter {

    private static final Set<String> PUBLIC_PATHS = Set.of(
        "/", "/index.jsp", "/login", "/logout", "/register", "/forgot-password", "/reset-password",
        "/contact", "/about", "/departments"
    );

    private UserDAO userDAO;

    @Override
    public void init(FilterConfig cfg) {
        userDAO = (UserDAO) cfg.getServletContext().getAttribute("userDAO");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;
        String path = req.getServletPath();

        // static files
        if (path.startsWith("/static/") || path.startsWith("/uploads/") || path.endsWith(".css")
                || path.endsWith(".js") || path.endsWith(".png") || path.endsWith(".svg")
                || path.endsWith(".ico") || path.endsWith(".woff2")) {
            chain.doFilter(request, response);
            return;
        }

        resp.setHeader("X-Frame-Options", "SAMEORIGIN");
        resp.setHeader("X-Content-Type-Options", "nosniff");

        // CSRF defence: a state-changing request must come from our own pages
        if (!"GET".equals(req.getMethod()) && !"HEAD".equals(req.getMethod()) && !"OPTIONS".equals(req.getMethod())
                && !sameOrigin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Cross-site request blocked.");
            return;
        }

        boolean isPublic = PUBLIC_PATHS.contains(path) || path.startsWith("/public/");
        boolean isApi = path.startsWith("/api/");           // the API servlets check the role themselves

        HttpSession session = req.getSession(false);
        User sessionUser = session == null ? null : (User) session.getAttribute("user");

        if (isPublic || (isApi && sessionUser == null)) {
            if (!isApi && !path.startsWith("/public/") && sessionUser != null) noStore(resp);
            chain.doFilter(request, response);
            return;
        }

        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // fresh copy from the database
        User user = userDAO == null ? sessionUser : userDAO.findById(sessionUser.getId()).orElse(null);
        if (user == null || !user.isActive()) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login?msg=deactivated");
            return;
        }
        if (user.getRole() != sessionUser.getRole()) {      // role changed since login
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        noStore(resp);

        User.Role r = user.getRole();
        boolean allowed =
            !(path.startsWith("/citizen/")    && r != User.Role.CITIZEN) &&
            !(path.startsWith("/employee/")   && r != User.Role.EMPLOYEE) &&
            !(path.startsWith("/admin/")      && r != User.Role.ADMIN && r != User.Role.SUPER_ADMIN) &&
            !(path.startsWith("/superadmin/") && r != User.Role.SUPER_ADMIN);
        if (!allowed) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied.");
            return;
        }
        chain.doFilter(request, response);
    }

    private static void noStore(HttpServletResponse resp) {
        resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);
    }

    private static boolean sameOrigin(HttpServletRequest req) {
        String src = req.getHeader("Origin");
        if (src == null || src.isEmpty() || "null".equals(src)) src = req.getHeader("Referer");
        if (src == null || src.isEmpty()) return true;       // non-browser / very old client
        try {
            URI u = URI.create(src);
            String host = u.getHost();
            String expected = req.getServerName();
            // behind a proxy the Host header is what the browser used
            String hostHeader = req.getHeader("Host");
            if (hostHeader != null) {
                String hh = hostHeader.contains(":") ? hostHeader.substring(0, hostHeader.indexOf(':')) : hostHeader;
                if (hh.equalsIgnoreCase(host)) return true;
            }
            return host != null && host.equalsIgnoreCase(expected);
        } catch (Exception e) {
            return false;
        }
    }

    @Override public void destroy() {}
}
