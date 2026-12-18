package com.civicsense.filter;

import java.io.IOException;
import java.util.List;

import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import com.civicsense.dao.ComplaintDAO;
import com.civicsense.dao.NotificationDAO;
import com.civicsense.model.Notification;
import com.civicsense.model.User;

/**
 * Puts the numbers shown in the sidebar and the notification bell on the request, from the database:
 *   navUnread (bell count), navNotifs (latest 5), navOpenComplaints (sidebar badge)
 * Runs after AuthFilter, only for logged-in portal pages.
 */
public class NavInfoFilter implements Filter {

    private NotificationDAO notifDAO;
    private ComplaintDAO complaintDAO;

    @Override
    public void init(FilterConfig cfg) {
        ServletContext ctx = cfg.getServletContext();
        notifDAO = (NotificationDAO) ctx.getAttribute("notifDAO");
        complaintDAO = (ComplaintDAO) ctx.getAttribute("cDAO");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpSession s = req.getSession(false);
        User u = s == null ? null : (User) s.getAttribute("user");
        String p = req.getServletPath();
        if (u != null && notifDAO != null && (p.startsWith("/citizen/") || p.startsWith("/employee/")
                || p.startsWith("/admin/") || p.startsWith("/superadmin/"))) {
            try {
                List<Notification> latest = notifDAO.findByUser(u.getId(), 5);
                req.setAttribute("navNotifs", latest);
                req.setAttribute("navUnread", notifDAO.countUnread(u.getId()));
                if (u.getRole() == User.Role.CITIZEN && complaintDAO != null)
                    req.setAttribute("navOpenComplaints", complaintDAO.countByCitizen(u.getId()));
                if ((u.getRole() == User.Role.ADMIN || u.getRole() == User.Role.SUPER_ADMIN) && complaintDAO != null)
                    req.setAttribute("navAwaiting", complaintDAO.countByStatuses(ComplaintDAO.AWAITING_REVIEW));
            } catch (RuntimeException ignored) { /* the page still renders without the badges */ }
        }
        chain.doFilter(request, response);
    }

    @Override public void destroy() {}
}
