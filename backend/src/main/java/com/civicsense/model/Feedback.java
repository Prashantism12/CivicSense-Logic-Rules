package com.civicsense.model;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "feedback")
public class Feedback {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "complaint_id", nullable = false)
    private Complaint complaint;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "citizen_id", nullable = false)
    private User citizen;

    @Column(nullable = false)
    private Integer rating;

    @Column(columnDefinition = "TEXT")
    private String comments;

    @Column(name = "is_resolved_satisfactorily")
    private Boolean isResolvedSatisfactorily;

    @Column(name = "would_recommend")
    private Boolean wouldRecommend;

    @Column(name = "submitted_at", updatable = false)
    private LocalDateTime submittedAt;

    @PrePersist protected void onCreate() { submittedAt = LocalDateTime.now(); }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Complaint getComplaint() { return complaint; }
    public void setComplaint(Complaint c) { this.complaint = c; }
    public User getCitizen() { return citizen; }
    public void setCitizen(User u) { this.citizen = u; }
    public Integer getRating() { return rating; }
    public void setRating(Integer r) { this.rating = r; }
    public String getComments() { return comments; }
    public void setComments(String c) { this.comments = c; }
    public Boolean getIsResolvedSatisfactorily() { return isResolvedSatisfactorily; }
    public void setIsResolvedSatisfactorily(Boolean b) { this.isResolvedSatisfactorily = b; }
    public Boolean getWouldRecommend() { return wouldRecommend; }
    public void setWouldRecommend(Boolean b) { this.wouldRecommend = b; }
    public LocalDateTime getSubmittedAt() { return submittedAt; }
}
