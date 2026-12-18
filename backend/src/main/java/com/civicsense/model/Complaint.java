package com.civicsense.model;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.EnumType;
import javax.persistence.Enumerated;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.OneToMany;
import javax.persistence.OneToOne;
import javax.persistence.PrePersist;
import javax.persistence.PreUpdate;
import javax.persistence.Table;

@Entity
@Table(name = "complaints")
public class Complaint {

    public enum Category {
        ROAD_DAMAGE, GARBAGE, STREET_LIGHT, WATER_LEAKAGE,
        DRAINAGE, PUBLIC_PROPERTY, SANITATION, OTHERS
    }

    public enum Priority { LOW, MEDIUM, HIGH, EMERGENCY }

    public enum Status {
        SUBMITTED, PENDING, VERIFIED, ASSIGNED, IN_PROGRESS,
        RESOLVED, REJECTED, ESCALATED, CLOSED, REOPENED
    }

    public enum Severity { MINOR, MODERATE, SEVERE, CRITICAL }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "complaint_id", unique = true, nullable = false, length = 20)
    private String complaintId;   // e.g. CS-2025-00001

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "citizen_id", nullable = false)
    private User citizen;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private Category category;

    @Enumerated(EnumType.STRING)
    @Column(length = 20)
    private Priority priority = Priority.MEDIUM;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private Status status = Status.SUBMITTED;

    @Enumerated(EnumType.STRING)
    @Column(length = 20)
    private Severity severity = Severity.MODERATE;

    // Location
    @Column(nullable = false, length = 500)
    private String location;

    @Column(name = "ward", length = 100)
    private String ward;

    @Column(name = "zone", length = 100)
    private String zone;

    @Column(precision = 10, scale = 7)
    private Double latitude;

    @Column(precision = 10, scale = 7)
    private Double longitude;

    // Images
    @OneToMany(mappedBy = "complaint", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<ComplaintImage> images = new ArrayList<>();

    // Assignment
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "department_id")
    private Department department;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assigned_employee_id")
    private Employee assignedEmployee;

    @Column(name = "admin_notes", columnDefinition = "TEXT")
    private String adminNotes;

    /** Reason given by the admin when the complaint is rejected (shown to the citizen and e-mailed). */
    @Column(name = "rejection_reason", columnDefinition = "TEXT")
    private String rejectionReason;

    @Column(name = "rejected_at")
    private LocalDateTime rejectedAt;

    @Column(name = "resolution_notes", columnDefinition = "TEXT")
    private String resolutionNotes;

    // Resolution proof
    @Column(name = "resolution_image_url", length = 500)
    private String resolutionImageUrl;

    @Column(name = "before_image_url", length = 500)
    private String beforeImageUrl;

    // Timestamps
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @Column(name = "assigned_at")
    private LocalDateTime assignedAt;

    @Column(name = "resolved_at")
    private LocalDateTime resolvedAt;

    @Column(name = "closed_at")
    private LocalDateTime closedAt;

    // SLA
    @Column(name = "sla_deadline")
    private LocalDateTime slaDeadline;

    @Column(name = "is_escalated")
    private Boolean isEscalated = false;

    @Column(name = "escalation_level")
    private Integer escalationLevel = 0;

    @Column(name = "escalated_at")
    private LocalDateTime escalatedAt;

    // Votes / Support
    @Column(name = "support_count")
    private Integer supportCount = 0;

    @Column(name = "view_count")
    private Integer viewCount = 0;

    // Duplicate detection
    @Column(name = "is_duplicate")
    private Boolean isDuplicate = false;

    @Column(name = "parent_complaint_id")
    private String parentComplaintId;

    // Feedback
    @OneToOne(mappedBy = "complaint", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private Feedback feedback;

    // AI validation
    @Column(name = "ai_validated")
    private Boolean aiValidated = false;

    @Column(name = "ai_confidence_score")
    private Double aiConfidenceScore;

    // Citizen verification of resolution
    @Column(name = "citizen_verified")
    private Boolean citizenVerified = false;

    // Work-progress log: one line per entry -> "yyyy-MM-dd HH:mm|Author|Text"
    @Column(name = "progress_log", columnDefinition = "TEXT")
    private String progressLog;

    @Column(name = "citizen_verified_at")
    private LocalDateTime citizenVerifiedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    // ── Getters & Setters ──
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getComplaintId() { return complaintId; }
    public void setComplaintId(String complaintId) { this.complaintId = complaintId; }

    public User getCitizen() { return citizen; }
    public void setCitizen(User citizen) { this.citizen = citizen; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Category getCategory() { return category; }
    public void setCategory(Category category) { this.category = category; }

    public Priority getPriority() { return priority; }
    public void setPriority(Priority priority) { this.priority = priority; }

    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }

    public Severity getSeverity() { return severity; }
    public void setSeverity(Severity severity) { this.severity = severity; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public String getWard() { return ward; }
    public void setWard(String ward) { this.ward = ward; }

    public String getZone() { return zone; }
    public void setZone(String zone) { this.zone = zone; }

    public Double getLatitude() { return latitude; }
    public void setLatitude(Double latitude) { this.latitude = latitude; }

    public Double getLongitude() { return longitude; }
    public void setLongitude(Double longitude) { this.longitude = longitude; }

    public List<ComplaintImage> getImages() { return images; }
    public void setImages(List<ComplaintImage> images) { this.images = images; }

    public Department getDepartment() { return department; }
    public void setDepartment(Department department) { this.department = department; }

    public Employee getAssignedEmployee() { return assignedEmployee; }
    public void setAssignedEmployee(Employee assignedEmployee) { this.assignedEmployee = assignedEmployee; }

    public String getRejectionReason() { return rejectionReason; }
    public void setRejectionReason(String r) { this.rejectionReason = r; }
    public LocalDateTime getRejectedAt() { return rejectedAt; }
    public void setRejectedAt(LocalDateTime t) { this.rejectedAt = t; }
    public String getRejectedAtStr() {
        return rejectedAt == null ? "" : rejectedAt.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a"));
    }
    public boolean isRejected() { return status == Status.REJECTED; }
    public boolean isOpen() {
        return status != Status.RESOLVED && status != Status.CLOSED && status != Status.REJECTED;
    }

    public String getAdminNotes() { return adminNotes; }
    public void setAdminNotes(String adminNotes) { this.adminNotes = adminNotes; }

    public String getResolutionNotes() { return resolutionNotes; }
    public void setResolutionNotes(String resolutionNotes) { this.resolutionNotes = resolutionNotes; }

    public String getResolutionImageUrl() { return resolutionImageUrl; }
    public void setResolutionImageUrl(String resolutionImageUrl) { this.resolutionImageUrl = resolutionImageUrl; }

    public String getBeforeImageUrl() { return beforeImageUrl; }
    public void setBeforeImageUrl(String beforeImageUrl) { this.beforeImageUrl = beforeImageUrl; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public LocalDateTime getAssignedAt() { return assignedAt; }
    public void setAssignedAt(LocalDateTime assignedAt) { this.assignedAt = assignedAt; }
    public LocalDateTime getResolvedAt() { return resolvedAt; }
    public void setResolvedAt(LocalDateTime resolvedAt) { this.resolvedAt = resolvedAt; }
    public LocalDateTime getClosedAt() { return closedAt; }
    public void setClosedAt(LocalDateTime closedAt) { this.closedAt = closedAt; }

    public LocalDateTime getSlaDeadline() { return slaDeadline; }
    public void setSlaDeadline(LocalDateTime slaDeadline) { this.slaDeadline = slaDeadline; }

    public Boolean getIsEscalated() { return isEscalated; }
    public void setIsEscalated(Boolean isEscalated) { this.isEscalated = isEscalated; }

    public Integer getEscalationLevel() { return escalationLevel; }
    public void setEscalationLevel(Integer escalationLevel) { this.escalationLevel = escalationLevel; }

    public LocalDateTime getEscalatedAt() { return escalatedAt; }
    public void setEscalatedAt(LocalDateTime escalatedAt) { this.escalatedAt = escalatedAt; }

    public Integer getSupportCount() { return supportCount; }
    public void setSupportCount(Integer supportCount) { this.supportCount = supportCount; }

    public Integer getViewCount() { return viewCount; }
    public void setViewCount(Integer viewCount) { this.viewCount = viewCount; }

    public Boolean getIsDuplicate() { return isDuplicate; }
    public void setIsDuplicate(Boolean isDuplicate) { this.isDuplicate = isDuplicate; }

    public String getParentComplaintId() { return parentComplaintId; }
    public void setParentComplaintId(String parentComplaintId) { this.parentComplaintId = parentComplaintId; }

    public Feedback getFeedback() { return feedback; }
    public void setFeedback(Feedback feedback) { this.feedback = feedback; }

    public Boolean getAiValidated() { return aiValidated; }
    public void setAiValidated(Boolean aiValidated) { this.aiValidated = aiValidated; }

    public Double getAiConfidenceScore() { return aiConfidenceScore; }
    public void setAiConfidenceScore(Double aiConfidenceScore) { this.aiConfidenceScore = aiConfidenceScore; }

    public Boolean getCitizenVerified() { return citizenVerified; }
    public void setCitizenVerified(Boolean citizenVerified) { this.citizenVerified = citizenVerified; }

    public LocalDateTime getCitizenVerifiedAt() { return citizenVerifiedAt; }
    public void setCitizenVerifiedAt(LocalDateTime citizenVerifiedAt) { this.citizenVerifiedAt = citizenVerifiedAt; }

    public String getPriorityClass() {
        return priority == null
                ? "medium"
                : priority.name().toLowerCase(java.util.Locale.ROOT);
    }

    // Helper
    public boolean isSlaBreached() {
        return slaDeadline != null && LocalDateTime.now().isAfter(slaDeadline) && isOpen();
    }


    public String getCreatedAtStr() {
        if (createdAt == null) return "";
        return createdAt.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a"));
    }
    public String getCreatedDateStr() {
        if (createdAt == null) return "";
        return createdAt.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy"));
    }
    public String getAssignedAtStr() {
        if (assignedAt == null) return "";
        return assignedAt.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a"));
    }
    public String getResolvedAtStr() {
        if (resolvedAt == null) return "";
        return resolvedAt.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy"));
    }
    public String getSlaDeadlineStr() {
        if (slaDeadline == null) return "";
        return slaDeadline.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a"));
    }
    public String getStatusClass() {
        if (status == null) return "pending";
        switch (status) {
            case SUBMITTED:  return "submitted";
            case VERIFIED:   return "verified";
            case ASSIGNED:   return "assigned";
            case IN_PROGRESS: return "inprogress";
            case RESOLVED:   return "resolved";
            case CLOSED:     return "resolved";
            case REJECTED:   return "rejected";
            case ESCALATED:  return "escalated";
            case REOPENED:   return "reopened";
            default:         return "pending";
        }
    }

    /** Human-friendly status shown in every portal. */
    public String getStatusLabel() {
        if (status == null) return "Pending";
        switch (status) {
            case SUBMITTED:   return "Submitted";
            case PENDING:     return "Pending";
            case VERIFIED:    return "Approved";
            case ASSIGNED:    return "Assigned";
            case IN_PROGRESS: return "In Progress";
            case RESOLVED:    return "Resolved";
            case REJECTED:    return "Rejected";
            case ESCALATED:   return "Escalated";
            case CLOSED:      return "Closed";
            case REOPENED:    return "Reopened";
            default:          return status.name();
        }
    }

    /** Groups used by the citizen filter chips: SUBMITTED, PENDING, ASSIGNED, IN_PROGRESS, RESOLVED, REJECTED. */
    public String getStatusGroup() {
        if (status == null) return "PENDING";
        switch (status) {
            case SUBMITTED:   return "SUBMITTED";
            case ASSIGNED:    return "ASSIGNED";
            case IN_PROGRESS:
            case ESCALATED:   return "IN_PROGRESS";
            case RESOLVED:
            case CLOSED:      return "RESOLVED";
            case REJECTED:    return "REJECTED";
            default:          return "PENDING";   // PENDING, VERIFIED (approved), REOPENED
        }
    }

    /** 0..4 position on the tracker: Submitted, Reviewed, Assigned, In progress, Resolved. -1 when rejected. */
    public int getTrackerStep() {
        if (status == null) return 0;
        switch (status) {
            case REJECTED:    return -1;
            case SUBMITTED:   return 0;
            case PENDING:
            case VERIFIED:
            case REOPENED:    return 1;
            case ASSIGNED:    return 2;
            case IN_PROGRESS:
            case ESCALATED:   return 3;
            default:          return 4;   // RESOLVED, CLOSED
        }
    }

    public String getCategoryClass() {
        if (category == null) return "other";
        switch (category) {
            case ROAD_DAMAGE:    return "road";
            case GARBAGE:        return "garbage";
            case STREET_LIGHT:   return "light";
            case WATER_LEAKAGE:  return "water";
            case DRAINAGE:       return "drainage";
            case SANITATION:     return "sanitation";
            default:             return "other";
        }
    }

    // ── Progress log helpers (shown in citizen, admin and employee portals) ──
    public static class ProgressEntry {
        private final String time, by, text;
        public ProgressEntry(String time, String by, String text) { this.time = time; this.by = by; this.text = text; }
        public String getTime() { return time; }
        public String getBy() { return by; }
        public String getText() { return text; }
    }

    public String getProgressLog() { return progressLog; }
    public void setProgressLog(String progressLog) { this.progressLog = progressLog; }

    public void addProgress(String by, String text) {
        if (text == null || text.trim().isEmpty()) return;
        String clean = text.replace("|", "/").replace("\r", " ").replace("\n", " ").trim();
        String who = (by == null ? "System" : by.replace("|", "/"));
        String line = LocalDateTime.now().format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"))
                + "|" + who + "|" + clean;
        progressLog = (progressLog == null || progressLog.isEmpty()) ? line : progressLog + "\n" + line;
    }

    public List<ProgressEntry> getProgressEntries() {
        List<ProgressEntry> out = new ArrayList<>();
        if (progressLog == null || progressLog.isEmpty()) return out;
        for (String line : progressLog.split("\n")) {
            String[] p = line.split("\\|", 3);
            if (p.length == 3) out.add(new ProgressEntry(p[0], p[1], p[2]));
        }
        java.util.Collections.reverse(out);   // newest first
        return out;
    }

    // ── Photos: citizen's photos (BEFORE) vs employee evidence (AFTER) ──
    public List<ComplaintImage> getCitizenImages() {
        List<ComplaintImage> out = new ArrayList<>();
        for (ComplaintImage i : images) if (i.getImageType() != ComplaintImage.ImageType.AFTER) out.add(i);
        return out;
    }

    public List<ComplaintImage> getEvidenceImages() {
        List<ComplaintImage> out = new ArrayList<>();
        for (ComplaintImage i : images) if (i.getImageType() == ComplaintImage.ImageType.AFTER) out.add(i);
        return out;
    }

    public boolean isResolvedOrClosed() { return status == Status.RESOLVED || status == Status.CLOSED; }
}
