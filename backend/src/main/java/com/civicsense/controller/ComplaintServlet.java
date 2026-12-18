package com.civicsense.controller;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import com.civicsense.model.Complaint;
import com.civicsense.model.User;
import com.civicsense.service.ComplaintService;
import com.civicsense.util.UploadStore;

@WebServlet(urlPatterns = {
    "/citizen/report",
    "/citizen/complaints",
    "/citizen/complaint/*",
    "/citizen/feedback",
    "/citizen/support"
})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB
    maxFileSize       = 5 * 1024 * 1024,  // 5 MB per file
    maxRequestSize    = 25 * 1024 * 1024  // 25 MB total
)
public class ComplaintServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(ComplaintServlet.class.getName());
    private ComplaintService complaintService;
    private com.civicsense.dao.ComplaintDAO complaintDAO;
    private com.civicsense.service.AuditService audit;

    @Override
    public void init() {
        complaintService = (ComplaintService) getServletContext().getAttribute("complaintService");
        complaintDAO = (com.civicsense.dao.ComplaintDAO) getServletContext().getAttribute("cDAO");
        audit = (com.civicsense.service.AuditService) getServletContext().getAttribute("auditService");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = getSessionUser(req, resp);
        if (user == null) return;

        String path = req.getServletPath();

        switch (path) {
            case "/citizen/report":
                req.getRequestDispatcher("/pages/citizen/report.jsp").forward(req, resp);
                break;
            case "/citizen/complaints":
                List<Complaint> complaints = complaintService.getComplaintsByCitizen(user.getId());
                req.setAttribute("complaints", complaints);
                req.getRequestDispatcher("/pages/citizen/complaints.jsp").forward(req, resp);
                break;
            default: {
                // /citizen/complaint/{id}
                String complaintId = extractLastPathSegment(req);
                Optional<Complaint> opt = complaintService.getByComplaintId(complaintId);
                if (!opt.isPresent()) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Complaint not found: " + complaintId);
                return;
            }
                Complaint c = opt.get();
                // Only citizen owner or admin can view
                if (!c.getCitizen().getId().equals(user.getId())) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "This complaint belongs to another citizen.");
                    return;
                }
                if ("GET".equals(req.getMethod())) {
                    try { complaintDAO.incrementViewCount(c.getId()); } catch (RuntimeException ignored) { }
                }
                req.setAttribute("complaint", c);
                String flashError = req.getParameter("error");
                if (flashError != null) req.setAttribute("error", flashError);

                String action = req.getParameter("action");
                if ("support".equals(action)) {
                    req.setAttribute("showSupport", true);
                }
                req.getRequestDispatcher("/pages/citizen/complaint-detail.jsp").forward(req, resp);
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = getSessionUser(req, resp);
        if (user == null) return;

        String path = req.getServletPath();

        switch (path) {
            case "/citizen/report": handleReport(req, resp, user); break;
            case "/citizen/feedback": handleFeedback(req, resp, user); break;
            case "/citizen/support": handleSupport(req, resp, user); break;
            default: resp.sendError(HttpServletResponse.SC_NOT_FOUND); break;
        }
    }

    // ── Report Submission ──
    private void handleReport(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException, ServletException {
        try {
            Complaint c = new Complaint();
            String title = sanitize(req.getParameter("title"));
            String description = sanitize(req.getParameter("description"));

            if (title.isEmpty()) {
                throw new IllegalArgumentException("Please enter an issue title.");
            }

            if (description.isEmpty()) {
                throw new IllegalArgumentException("Please describe the issue.");
            }

            c.setTitle(title);
            c.setDescription(description);

        String categoryParam = req.getParameter("category");
            if (categoryParam == null || categoryParam.isEmpty())
                throw new IllegalArgumentException("Please select an issue category.");
            c.setCategory(parseEnum(Complaint.Category.class, categoryParam, "issue category"));
            String priorityParam = req.getParameter("priority");
            c.setPriority(priorityParam != null && !priorityParam.isEmpty()
                ? parseEnum(Complaint.Priority.class, priorityParam, "priority")
                : Complaint.Priority.MEDIUM);
            String severityParam = req.getParameter("severity");
            c.setSeverity(severityParam != null && !severityParam.isEmpty()
                ? parseEnum(Complaint.Severity.class, severityParam, "severity")
                : Complaint.Severity.MODERATE);
            c.setLocation(sanitize(req.getParameter("location")));
            if (c.getLocation().isEmpty()) {
                throw new IllegalArgumentException(
                "Please provide the issue location.");
}
            String wardParam = req.getParameter("ward");
            if (wardParam == null || wardParam.isEmpty()) wardParam = user.getWard();
            com.civicsense.util.HdmcData.Ward hw = com.civicsense.util.HdmcData.find(wardParam);
            if (hw == null) throw new IllegalArgumentException("Please select the ward of the issue.");
            c.setWard(hw.getLabel());
            c.setZone(hw.getZone());

            String lat = req.getParameter("latitude");
            String lng = req.getParameter("longitude");
            try {
                if (lat != null && !lat.isEmpty()) c.setLatitude(Double.parseDouble(lat));
                if (lng != null && !lng.isEmpty()) c.setLongitude(Double.parseDouble(lng));
            } catch (NumberFormatException nfe) {
                throw new IllegalArgumentException("The map location is not valid. Please pick the location again.");
            }
            if ((c.getLatitude() != null && (c.getLatitude() < -90 || c.getLatitude() > 90))
                    || (c.getLongitude() != null && (c.getLongitude() < -180 || c.getLongitude() > 180)))
                throw new IllegalArgumentException("The map location is not valid. Please pick the location again.");

            // Handle uploaded images
            List<InputStream> imageStreams = new ArrayList<>();
            Collection<Part> parts = req.getParts();
            List<String> savedPaths = new ArrayList<>();

            for (Part part : parts) {
                if (!"photos".equals(part.getName()) || part.getSize() == 0) continue;

                // Read the part's bytes into memory ONCE. Reusing part.getInputStream()
                // or part.write() after the part has already been written/read is not
                // reliable across servlet containers (the backing temp file may already
                // be moved/closed), which was silently failing the whole submission
                // whenever a photo was attached.
                byte[] fileBytes;
                try (InputStream in = part.getInputStream()) {
                    fileBytes = in.readAllBytes();
                }

                if (fileBytes.length > 5 * 1024 * 1024) throw new IllegalArgumentException("Each photo can be at most 5 MB.");
                if (savedPaths.size() >= 5) throw new IllegalArgumentException("You can attach at most 5 photos.");
                String savedUrl = UploadStore.save("complaints", getSubmittedFileName(part), fileBytes);
                imageStreams.add(new java.io.ByteArrayInputStream(fileBytes));
                savedPaths.add(savedUrl);
            }

            // Submit through service
            Complaint saved = complaintService.submitComplaint(c, imageStreams,savedPaths, user);


            audit.log(user, "COMPLAINT_CREATED", "COMPLAINT", saved.getComplaintId(), c.getCategory() + " · " + c.getWard(), req);
            resp.sendRedirect(req.getContextPath() + "/citizen/complaint/" + saved.getComplaintId() + "?success=submitted");

        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/pages/citizen/report.jsp").forward(req, resp);
        } catch (Exception e) {
            logger.severe("Error submitting complaint: " + e);
            req.setAttribute("error", e instanceof SecurityException ? e.getMessage()
                    : "We could not save your complaint. Please try again.");
            req.getRequestDispatcher("/pages/citizen/report.jsp").forward(req, resp);
        }
    }

    // ── Feedback ──
    private void handleFeedback(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        String complaintId = req.getParameter("complaintId");
        String back = req.getContextPath() + "/citizen/complaint/" + complaintId;
        try {
            int rating = Integer.parseInt(req.getParameter("rating"));
            String comment = sanitize(req.getParameter("comment"));
            boolean satisfied = "true".equals(req.getParameter("satisfied"));
            if (!satisfied && comment.isEmpty())
                throw new IllegalArgumentException("Please tell us what is still wrong so the complaint can be raised again.");
            complaintService.citizenVerify(complaintId, user.getId(), satisfied, rating, comment);
            resp.sendRedirect(back + "?success=" + (satisfied ? "feedback" : "reopened"));
        } catch (Exception e) {
            String m = e instanceof NumberFormatException ? "Please choose a rating." : e.getMessage();
            resp.sendRedirect(back + "?error=" + java.net.URLEncoder.encode(m == null ? "Error" : m, java.nio.charset.StandardCharsets.UTF_8));
        }
    }

    // ── Support Existing Complaint ──
    private void handleSupport(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        String complaintId = req.getParameter("complaintId");
        try {
            complaintService.supportComplaint(complaintId, user.getId());
            resp.sendRedirect(req.getContextPath() + "/citizen/complaint/" + complaintId + "?success=supported");
        } catch (RuntimeException e) {
            resp.sendRedirect(req.getContextPath() + "/citizen/complaint/" + complaintId + "?error="
                + java.net.URLEncoder.encode(String.valueOf(e.getMessage()), java.nio.charset.StandardCharsets.UTF_8));
        }
    }

    // ── Helpers ──
    private User getSessionUser(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        User user = (User) session.getAttribute("user");
        if (user.getRole() != User.Role.CITIZEN) {
            try { resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Citizen access required."); }
            catch (Exception ignored) {}
            return null;
        }
        return user;
    }

    private static <E extends Enum<E>> E parseEnum(Class<E> type, String value, String what) {
        try { return Enum.valueOf(type, value.trim().toUpperCase()); }
        catch (Exception e) { throw new IllegalArgumentException("Please choose a valid " + what + "."); }
    }

    private String extractLastPathSegment(HttpServletRequest req) {
        String uri = req.getRequestURI();
        return uri.substring(uri.lastIndexOf('/') + 1);
    }

    private String getSubmittedFileName(Part part) {
        String cd = part.getHeader("content-disposition");
        if (cd == null) return "upload.jpg";
        for (String token : cd.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                return token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
            }
        }
        return "upload.jpg";
    }

    /** Trims and strips control characters. HTML is NOT escaped here: every JSP prints with c:out, so escaping on input would double-escape. */
    private String sanitize(String input) {
        if (input == null) return "";
        return input.replaceAll("[\\p{Cntrl}&&[^\\r\\n\\t]]", "").trim();
    }
}
