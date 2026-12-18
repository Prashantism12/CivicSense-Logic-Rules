package com.civicsense.model;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "notifications")
public class Notification {

    public enum NotifType { COMPLAINT_SUBMITTED, COMPLAINT_ASSIGNED, WORK_STARTED, COMPLAINT_RESOLVED, COMPLAINT_REJECTED, STATUS_UPDATE, ADMIN_ALERT, SLA_WARNING, ESCALATION, FEEDBACK_REQUEST, SYSTEM }
    public enum Channel { APP, SMS, WHATSAPP, EMAIL, PUSH }

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String message;

    @Enumerated(EnumType.STRING)
    @Column(length = 30)
    private NotifType type;

    @Enumerated(EnumType.STRING)
    @Column(length = 15)
    private Channel channel = Channel.APP;

    @Column(name = "complaint_id", length = 20)
    private String complaintId;

    @Column(name = "is_read")
    private Boolean isRead = false;

    @Column(name = "is_sent")
    private Boolean isSent = false;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "read_at")
    private LocalDateTime readAt;

    @PrePersist protected void onCreate() { createdAt = LocalDateTime.now(); }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public User getUser() { return user; }
    public void setUser(User u) { this.user = u; }
    public String getTitle() { return title; }
    public void setTitle(String t) { this.title = t; }
    public String getMessage() { return message; }
    public void setMessage(String m) { this.message = m; }
    public NotifType getType() { return type; }
    public void setType(NotifType t) { this.type = t; }
    public Channel getChannel() { return channel; }
    public void setChannel(Channel c) { this.channel = c; }
    public String getComplaintId() { return complaintId; }
    public void setComplaintId(String c) { this.complaintId = c; }
    public Boolean getIsRead() { return isRead; }
    public void setIsRead(Boolean r) { this.isRead = r; }
    public Boolean getIsSent() { return isSent; }
    public void setIsSent(Boolean s) { this.isSent = s; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getReadAt() { return readAt; }
    public void setReadAt(LocalDateTime t) { this.readAt = t; }

    /** "5 min ago", "2 h ago", "3 d ago" - for the bell menu and the notification page. */
    public String getTimeAgo() {
        if (createdAt == null) return "";
        long m = java.time.Duration.between(createdAt, LocalDateTime.now()).toMinutes();
        if (m < 1) return "just now";
        if (m < 60) return m + " min ago";
        if (m < 60 * 24) return (m / 60) + " h ago";
        return (m / (60 * 24)) + " d ago";
    }

    /** Emoji for the bell menu, by type. */
    public String getIcon() {
        if (type == null) return "🔔";
        switch (type) {
            case COMPLAINT_SUBMITTED: return "📝";
            case COMPLAINT_ASSIGNED:  return "🔧";
            case WORK_STARTED:        return "🛠️";
            case COMPLAINT_RESOLVED:  return "✅";
            case COMPLAINT_REJECTED:  return "⛔";
            case STATUS_UPDATE:       return "🔄";
            case SLA_WARNING:         return "⏰";
            case ESCALATION:          return "🚨";
            default:                  return "🔔";
        }
    }
}
