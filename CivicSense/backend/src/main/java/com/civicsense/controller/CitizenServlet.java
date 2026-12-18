package com.civicsense.controller;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.TextStyle;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.civicsense.dao.ComplaintDAO;
import com.civicsense.dao.NotificationDAO;
import com.civicsense.dao.UserDAO;
import com.civicsense.model.Complaint;
import com.civicsense.model.User;
import com.civicsense.service.UserService;

/** Citizen dashboard (real data only), profile, settings and notifications. */
@WebServlet(urlPatterns = {
    "/citizen/profile", "/citizen/profile/preferences", "/citizen/settings",
    "/citizen/notifications", "/citizen/dashboard"
})
public class CitizenServlet extends HttpServlet {

    private UserService userService;
    private UserDAO userDAO;
    private ComplaintDAO complaintDAO;
    private NotificationDAO notifDAO;

    @Override
    public void init() {
        userService  = (UserService)     getServletContext().getAttribute("userService");
        userDAO      = (UserDAO)         getServletContext().getAttribute("userDAO");
        complaintDAO = (ComplaintDAO)    getServletContext().getAttribute("cDAO");
        notifDAO     = (NotificationDAO) getServletContext().getAttribute("notifDAO");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User sessionUser = (User) req.getSession().getAttribute("user");
        User user = userDAO.findById(sessionUser.getId()).orElse(sessionUser);
        req.getSession().setAttribute("user", user);
        req.setAttribute("user", user);

        switch (req.getServletPath()) {
            case "/citizen/dashboard":
                loadDashboard(req, user);
                req.getRequestDispatcher("/pages/citizen/dashboard.jsp").forward(req, resp);
                break;
            case "/citizen/profile":
                req.getRequestDispatcher("/pages/citizen/profile.jsp").forward(req, resp);
                break;
            case "/citizen/settings":
                req.getRequestDispatcher("/pages/citizen/settings.jsp").forward(req, resp);
                break;
            case "/citizen/notifications":
                if ("1".equals(req.getParameter("read"))) notifDAO.markAllRead(user.getId());
                req.setAttribute("notifications", notifDAO.findByUser(user.getId(), 100));
                req.getRequestDispatcher("/pages/citizen/notifications.jsp").forward(req, resp);
                break;
            default: resp.sendError(404);
        }
    }

    /** Everything on the dashboard comes from this citizen's own complaints. A new account therefore sees zeros. */
    private void loadDashboard(HttpServletRequest req, User user) {
        List<Complaint> all = complaintDAO.findByCitizenId(user.getId());     // newest first, only this citizen's
        int total = all.size(), resolved = 0, inProgress = 0, pending = 0, rejected = 0;
        Map<String, Integer> byCategory = new LinkedHashMap<>();
        YearMonth now = YearMonth.now();
        int[] reported = new int[6], solved = new int[6];
        String[] labels = new String[6];
        for (int i = 0; i < 6; i++) labels[i] = now.minusMonths(5 - i).getMonth().getDisplayName(TextStyle.SHORT, Locale.ENGLISH);

        for (Complaint c : all) {
            switch (c.getStatusGroup()) {
                case "RESOLVED":    resolved++; break;
                case "IN_PROGRESS":
                case "ASSIGNED":    inProgress++; break;
                case "REJECTED":    rejected++; break;
                default:            pending++;   // submitted / pending / approved
            }
            String cat = c.getCategory() == null ? "Others" : pretty(c.getCategory().name());
            byCategory.merge(cat, 1, Integer::sum);
            LocalDateTime created = c.getCreatedAt();
            if (created != null) {
                int idx = 5 - (int) java.time.temporal.ChronoUnit.MONTHS.between(YearMonth.from(created), now);
                if (idx >= 0 && idx < 6) reported[idx]++;
            }
            if (c.getResolvedAt() != null) {
                int idx = 5 - (int) java.time.temporal.ChronoUnit.MONTHS.between(YearMonth.from(c.getResolvedAt()), now);
                if (idx >= 0 && idx < 6) solved[idx]++;
            }
        }
        req.setAttribute("complaints", all.size() > 8 ? new ArrayList<>(all.subList(0, 8)) : all);
        req.setAttribute("totalCount", total);
        req.setAttribute("resolvedCount", resolved);
        req.setAttribute("inProgressCount", inProgress);
        req.setAttribute("pendingCount", pending);
        req.setAttribute("rejectedCount", rejected);
        req.setAttribute("resolvedRate", total == 0 ? 0 : Math.round(resolved * 100f / total));
        req.setAttribute("categoryCounts", byCategory);
        req.setAttribute("chartLabels", toJson(labels));
        req.setAttribute("chartReported", java.util.Arrays.toString(reported));
        req.setAttribute("chartResolved", java.util.Arrays.toString(solved));
        req.setAttribute("catLabels", toJson(byCategory.keySet().toArray(new String[0])));
        req.setAttribute("catValues", byCategory.values().toString());
        req.setAttribute("latest", all.isEmpty() ? null : all.get(0));
        int pts = user.getCivicPoints() == null ? 0 : user.getCivicPoints();
        req.setAttribute("civicPoints", pts);
        req.setAttribute("cityRank", total == 0 && pts == 0 ? 0 : userDAO.citizenRank(pts));
        Double avg = complaintDAO.avgRatingForCitizen(user.getId());
        req.setAttribute("avgRating", avg == null ? null : String.format("%.1f", avg));
        int nextTier = pts < 400 ? 400 : pts < 1000 ? 1000 : 0;
        req.setAttribute("tierName", pts < 400 ? "Silver" : pts < 1000 ? "Gold" : "");
        req.setAttribute("pointsToNext", nextTier == 0 ? 0 : nextTier - pts);
        req.setAttribute("tierPercent", nextTier == 0 ? 100 : Math.min(100, pts * 100 / nextTier));
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");

        if ("/citizen/profile".equals(req.getServletPath())) {
            String ward = req.getParameter("ward");
            if (ward != null && !ward.isEmpty() && !com.civicsense.util.HdmcData.isValidWard(ward)) ward = null;
            try {
                User updated = userService.updateProfile(user.getId(), req.getParameter("firstName"),
                        req.getParameter("lastName"), req.getParameter("mobile"), ward, req.getParameter("language"));
                req.getSession().setAttribute("user", updated);
                req.getSession().setAttribute("userName", updated.getName());
                resp.sendRedirect(req.getContextPath() + "/citizen/profile?success=updated");
            } catch (IllegalArgumentException e) {
                req.setAttribute("user", userDAO.findById(user.getId()).orElse(user));
                req.setAttribute("error", e.getMessage());
                req.getRequestDispatcher("/pages/citizen/profile.jsp").forward(req, resp);
            }
            return;
        }

        if ("/citizen/profile/preferences".equals(req.getServletPath())) {
            resp.setContentType("application/json");
            try {
                String type = req.getParameter("type");
                boolean val = "true".equals(req.getParameter("value"));
                User fresh = userDAO.findById(user.getId()).orElse(user);
                if ("sms".equals(type))      fresh.setNotificationsSms(val);
                if ("whatsapp".equals(type)) fresh.setNotificationsWhatsapp(val);
                if ("push".equals(type))     fresh.setNotificationsPush(val);
                if ("language".equals(type)) fresh.setPreferredLanguage(req.getParameter("value"));
                userDAO.update(fresh);
                req.getSession().setAttribute("user", fresh);
                resp.getWriter().write("{\"success\":true}");
            } catch (Exception e) {
                resp.getWriter().write("{\"success\":false}");
            }
            return;
        }
        resp.sendError(404);
    }

    private static String pretty(String enumName) {
        StringBuilder b = new StringBuilder();
        for (String w : enumName.toLowerCase().split("_"))
            b.append(Character.toUpperCase(w.charAt(0))).append(w.substring(1)).append(' ');
        return b.toString().trim();
    }

    private static String toJson(String[] a) {
        StringBuilder b = new StringBuilder("[");
        for (int i = 0; i < a.length; i++) {
            if (i > 0) b.append(',');
            b.append('"').append(a[i].replace("\\", "\\\\").replace("\"", "\\\"")).append('"');
        }
        return b.append(']').toString();
    }
}
