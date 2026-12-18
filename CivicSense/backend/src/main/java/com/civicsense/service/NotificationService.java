package com.civicsense.service;

import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.logging.Logger;

import com.civicsense.dao.NotificationDAO;
import com.civicsense.dao.UserDAO;
import com.civicsense.model.Complaint;
import com.civicsense.model.Notification;
import com.civicsense.model.User;
import com.civicsense.util.HdmcData;
import com.civicsense.util.MailConfig;

/**
 * In-app notifications are saved to the DB (all portals read the same rows).
 * E-mails go through the SMTP server configured with environment variables (see {@link MailConfig}).
 *
 * - Sign-in / registration OTP e-mails are sent synchronously and FAIL LOUDLY (the user must receive them).
 * - Complaint e-mails (submitted, rejected, assigned, status updated, resolved) are sent in the background so a
 *   slow SMTP server never blocks the admin / employee / citizen who clicked the button. Failures are logged.
 */
public class NotificationService {

    private static final Logger logger = Logger.getLogger(NotificationService.class.getName());

    private NotificationDAO notificationDAO;
    private UserDAO userDAO;
    private final ExecutorService mailPool = Executors.newFixedThreadPool(2, r -> {
        Thread t = new Thread(r, "civicsense-mail");
        t.setDaemon(true);
        return t;
    });

    public void setNotificationDAO(NotificationDAO dao) { this.notificationDAO = dao; }
    public void setUserDAO(UserDAO dao) { this.userDAO = dao; }

    public void shutdown() {
        mailPool.shutdown();
        try { mailPool.awaitTermination(5, TimeUnit.SECONDS); } catch (InterruptedException ignored) { Thread.currentThread().interrupt(); }
    }

    // ═════════════ Complaint life-cycle notifications ═════════════

    /** Complaint successfully submitted -> citizen (app + e-mail) and every admin (app). */
    public void notifyComplaintSubmitted(Complaint c) {
        User citizen = c.getCitizen();
        String title = "Complaint Submitted: " + c.getComplaintId();
        String msg = "Your complaint \"" + c.getTitle() + "\" has been received. The admin will review it shortly.";
        sendAppNotif(citizen, title, msg, Notification.NotifType.COMPLAINT_SUBMITTED, c.getComplaintId());
        sendEmailAsync(citizen.getEmail(), title, buildEmailBody(c, msg, null));
        notifyRole(User.Role.ADMIN, "New complaint: " + c.getComplaintId(),
                c.getTitle() + " (" + c.getCategory().name().replace('_', ' ') + ", " + c.getWard() + ") is waiting for review.",
                Notification.NotifType.ADMIN_ALERT, c.getComplaintId());
    }

    /** Complaint rejected -> citizen gets an app notification AND an e-mail that contains the reason. */
    public void notifyComplaintRejected(Complaint c, String reason) {
        User citizen = c.getCitizen();
        String title = "Complaint Rejected: " + c.getComplaintId();
        String msg = "Your complaint \"" + c.getTitle() + "\" was rejected. Reason: " + reason;
        sendAppNotif(citizen, title, msg, Notification.NotifType.COMPLAINT_REJECTED, c.getComplaintId());
        String intro = "We reviewed your complaint and are unable to take it forward.";
        String extra = "<div style='margin-top:16px;padding:14px;border-left:4px solid #DC2626;background:#FEF2F2;border-radius:6px;'>"
                + "<div style='font-weight:700;color:#991B1B;margin-bottom:4px;'>Reason for rejection</div>"
                + "<div style='color:#374151;'>" + esc(reason) + "</div></div>"
                + "<p style='margin-top:14px;color:#6B7280;font-size:13px;'>The complaint stays in your history. "
                + "You can submit a new complaint with more details at any time.</p>";
        sendEmailAsync(citizen.getEmail(), title, buildEmailBody(c, intro, extra));
    }

    /** Complaint assigned -> citizen (app + e-mail) and the employee (app + e-mail with the full complaint details). */
    public void notifyComplaintAssigned(Complaint c) {
        User citizen = c.getCitizen();
        String empName = c.getAssignedEmployee() != null ? c.getAssignedEmployee().getName() : "a field officer";
        String msg = "Your complaint " + c.getComplaintId() + " has been assigned to " + empName + " for resolution.";
        sendAppNotif(citizen, "Officer Assigned: " + c.getComplaintId(), msg, Notification.NotifType.COMPLAINT_ASSIGNED, c.getComplaintId());
        sendEmailAsync(citizen.getEmail(), "Officer assigned to " + c.getComplaintId(), buildEmailBody(c, msg, null));

        if (c.getAssignedEmployee() != null && c.getAssignedEmployee().getUser() != null) {
            User emp = c.getAssignedEmployee().getUser();
            sendAppNotif(emp, "New task assigned: " + c.getComplaintId(), c.getTitle(),
                    Notification.NotifType.COMPLAINT_ASSIGNED, c.getComplaintId());
            String intro = "A new complaint has been assigned to you. Please start work as soon as possible.";
            String extra = "<table style='width:100%;border-collapse:collapse;margin-top:12px;'>"
                    + row("Description", c.getDescription())
                    + row("Reported by", citizen.getName() + (citizen.getMobile() != null ? " (" + citizen.getMobile() + ")" : ""))
                    + row("Ward / Zone", nz(c.getWard()) + " / " + nz(c.getZone()))
                    + row("Priority", String.valueOf(c.getPriority()))
                    + row("SLA deadline", c.getSlaDeadlineStr())
                    + (c.getAdminNotes() != null && !c.getAdminNotes().isEmpty() ? row("Admin notes", c.getAdminNotes()) : "")
                    + "</table>";
            sendEmailAsync(emp.getEmail(), "New task assigned: " + c.getComplaintId(),
                    buildEmailBody(c, intro, extra, "/employee/task/" + c.getComplaintId(), "Open Task"));
        }
    }

    /** Any status change (approved, in progress, escalated ...) -> citizen app notification + e-mail. */
    public void notifyStatusChanged(Complaint c, String message) {
        String title = "Status update: " + c.getComplaintId() + " is now " + c.getStatusLabel();
        sendAppNotif(c.getCitizen(), title, message, Notification.NotifType.STATUS_UPDATE, c.getComplaintId());
        sendEmailAsync(c.getCitizen().getEmail(), title, buildEmailBody(c, message, null));
    }

    public void notifyComplaintResolved(Complaint c) {
        String msg = "Your complaint " + c.getComplaintId() + " has been resolved. Please check the photo and rate the work.";
        sendAppNotif(c.getCitizen(), "Complaint Resolved: " + c.getComplaintId(), msg, Notification.NotifType.COMPLAINT_RESOLVED, c.getComplaintId());
        String extra = c.getResolutionNotes() == null || c.getResolutionNotes().isEmpty() ? null
                : "<div style='margin-top:14px;padding:12px;background:#ECFDF5;border-radius:6px;'><b>Officer's note:</b> " + esc(c.getResolutionNotes()) + "</div>";
        sendEmailAsync(c.getCitizen().getEmail(), "Your complaint " + c.getComplaintId() + " has been resolved", buildEmailBody(c, msg, extra));
    }

    public void notifyEscalation(Complaint c, String escalateTo) {
        String msg = "Complaint " + c.getComplaintId() + " has been escalated to " + escalateTo + ".";
        sendAppNotif(c.getCitizen(), "Complaint Escalated", msg, Notification.NotifType.ESCALATION, c.getComplaintId());
        notifyRole(User.Role.ADMIN, "Escalated: " + c.getComplaintId(), msg, Notification.NotifType.ESCALATION, c.getComplaintId());
    }

    /** Progress note / small update: in-app only (no e-mail, to avoid spamming the citizen). */
    public void sendStatusUpdate(Complaint c, String message) {
        sendAppNotif(c.getCitizen(), "Update on " + c.getComplaintId(), message,
                Notification.NotifType.WORK_STARTED, c.getComplaintId());
    }

    /** In-app notification to one user. */
    public void notifyUser(User user, String title, String message, String complaintId) {
        if (user != null) sendAppNotif(user, title, message, Notification.NotifType.SYSTEM, complaintId);
    }

    /** In-app alert for every active user with the given role. */
    public void notifyRole(User.Role role, String title, String message, Notification.NotifType type, String complaintId) {
        if (userDAO == null) return;
        try {
            for (User u : userDAO.findByRole(role)) {
                if (u.isActive()) sendAppNotif(u, title, message, type, complaintId);
            }
        } catch (Exception e) {
            logger.warning("Could not notify role " + role + ": " + e.getMessage());
        }
    }

    // ═════════════ OTP e-mails (synchronous, errors reach the caller) ═════════════

    public void sendLoginOtp(String email, String otp) {
        sendOtp(email, otp, "Your CivicSense sign-in code", "Use this code to sign in to CivicSense:");
    }

    public void sendRegistrationOtp(String email, String otp) {
        sendOtp(email, otp, "Verify your CivicSense account", "Use this code to verify your e-mail and finish creating your CivicSense account:");
    }

    private void sendOtp(String email, String otp, String subject, String lead) {
        String body = "<div style='font-family:Arial,sans-serif;max-width:520px;'>"
                + "<h2 style='color:#1E4D7B;'>" + esc(HdmcData.CORPORATION_NAME) + "</h2>"
                + "<p>" + lead + "</p>"
                + "<p style='font-size:30px;font-weight:700;letter-spacing:8px;margin:18px 0;'>" + esc(otp) + "</p>"
                + "<p style='color:#6B7280;'>The code is valid for 10 minutes and works only once. "
                + "Never share it with anyone. If you did not request it, you can ignore this e-mail.</p></div>";
        sendEmail(email, subject + " (" + otp + ")", body);
    }

    // ═════════════ internals ═════════════

    private void sendAppNotif(User user, String title, String message, Notification.NotifType type, String complaintId) {
        if (user == null || notificationDAO == null) return;
        try {
            Notification n = new Notification();
            n.setUser(user);
            n.setTitle(title.length() > 200 ? title.substring(0, 200) : title);
            n.setMessage(message == null ? "" : message);
            n.setType(type);
            n.setChannel(Notification.Channel.APP);
            n.setComplaintId(complaintId);
            notificationDAO.save(n);
        } catch (Exception e) {
            logger.warning("Could not save notification: " + e.getMessage());
        }
    }

    private void sendEmailAsync(String to, String subject, String htmlBody) {
        if (to == null || to.isEmpty()) return;
        mailPool.submit(() -> {
            try { sendEmail(to, subject, htmlBody); }
            catch (Exception e) { logger.warning("E-mail not sent to " + to + " (" + subject + "): " + e.getMessage()); }
        });
    }

    private void sendEmail(String to, String subject, String htmlBody) {
        if (to == null || to.isEmpty()) return;
        if (!MailConfig.isConfigured()) {
            if (MailConfig.devLog()) {
                logger.warning("[MAIL DEV-LOG] SMTP not configured. To=" + to + " | Subject=" + subject
                        + "\n" + htmlBody.replaceAll("<[^>]+>", " ").replaceAll("\\s+", " ").trim());
                return;
            }
            throw new RuntimeException("E-mail is not configured. Set CIVICSENSE_MAIL_USER and CIVICSENSE_MAIL_PASSWORD "
                    + "(see README.md).");
        }
        final String user = MailConfig.user();
        final String pass = MailConfig.password();
        java.util.Properties props = new java.util.Properties();
        props.put("mail.smtp.host", MailConfig.host());
        props.put("mail.smtp.port", MailConfig.port());
        props.put("mail.smtp.auth", String.valueOf(MailConfig.auth()));
        if (MailConfig.ssl()) {
            props.put("mail.smtp.ssl.enable", "true");
        } else if (MailConfig.startTls()) {
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.starttls.required", "true");
        }
        if (MailConfig.ssl() || MailConfig.startTls()) {
            props.put("mail.smtp.ssl.protocols", "TLSv1.2 TLSv1.3");
            props.put("mail.smtp.ssl.trust", MailConfig.host());
        }
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "15000");
        props.put("mail.smtp.writetimeout", "15000");

        javax.mail.Session session = MailConfig.auth()
                ? javax.mail.Session.getInstance(props, new javax.mail.Authenticator() {
                    @Override
                    protected javax.mail.PasswordAuthentication getPasswordAuthentication() {
                        return new javax.mail.PasswordAuthentication(user, pass);
                    }
                })
                : javax.mail.Session.getInstance(props);
        try {
            javax.mail.internet.MimeMessage msg = new javax.mail.internet.MimeMessage(session);
            msg.setFrom(new javax.mail.internet.InternetAddress(MailConfig.from(), MailConfig.fromName(), "UTF-8"));
            msg.setRecipients(javax.mail.Message.RecipientType.TO, javax.mail.internet.InternetAddress.parse(to));
            msg.setSubject(subject, "UTF-8");
            msg.setContent(htmlBody, "text/html; charset=utf-8");
            javax.mail.Transport.send(msg);
            logger.info("[EMAIL SENT] To=" + to + " Subject=" + subject);
        } catch (Exception e) {
            logger.severe("[EMAIL FAILED] to=" + to + " : " + e);
            throw new RuntimeException("Unable to send e-mail: " + e.getMessage(), e);
        }
    }

    // ── e-mail layout helpers ──

    private String buildEmailBody(Complaint c, String intro, String extraHtml) {
        return buildEmailBody(c, intro, extraHtml, "/citizen/complaint/" + c.getComplaintId(), "Track Your Complaint");
    }

    private String buildEmailBody(Complaint c, String intro, String extraHtml, String path, String buttonText) {
        return "<div style='font-family:Arial,sans-serif;max-width:600px;'>"
            + "<h2 style='color:#1E4D7B;margin-bottom:4px;'>" + esc(HdmcData.CORPORATION_NAME) + "</h2>"
            + "<p style='font-size:15px;'>" + esc(intro) + "</p>"
            + "<table style='width:100%;border-collapse:collapse;margin-top:16px;'>"
            + row("Complaint ID", c.getComplaintId())
            + row("Issue", c.getTitle())
            + row("Category", String.valueOf(c.getCategory()).replace('_', ' '))
            + row("Status", c.getStatusLabel())
            + row("Location", c.getLocation())
            + "</table>"
            + (extraHtml == null ? "" : extraHtml)
            + "<p style='margin-top:20px;'><a href='" + MailConfig.baseUrl() + path
            + "' style='background:#1E6FBF;color:white;padding:10px 20px;border-radius:8px;text-decoration:none;'>" + esc(buttonText) + "</a></p>"
            + "<p style='font-size:12px;color:#9CA3AF;margin-top:24px;'>CivicSense | " + esc(HdmcData.CORPORATION_NAME)
            + "<br>This is an automated message. Please do not reply to this e-mail.</p></div>";
    }

    private static String row(String label, String value) {
        return "<tr><td style='padding:8px;background:#f9fafb;font-weight:600;width:130px;vertical-align:top;border-bottom:1px solid #eee;'>" + esc(label)
             + "</td><td style='padding:8px;border-bottom:1px solid #eee;'>" + esc(value) + "</td></tr>";
    }

    private static String nz(String s) { return s == null ? "-" : s; }

    /** HTML-escape anything that came from a user before it goes into an e-mail. */
    public static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
}
