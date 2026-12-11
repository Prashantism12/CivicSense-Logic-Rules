package com.civicsense.model;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "complaint_images")
public class ComplaintImage {

    public enum ImageType { BEFORE, DURING, AFTER, EVIDENCE }

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "complaint_id", nullable = false)
    private Complaint complaint;

    @Column(name = "image_url", nullable = false, length = 500)
    private String imageUrl;

    @Column(name = "original_filename", length = 255)
    private String originalFilename;

    @Enumerated(EnumType.STRING)
    @Column(name = "image_type", length = 10)
    private ImageType imageType = ImageType.BEFORE;

    @Column(name = "ai_score")
    private Double aiScore;

    @Column(name = "is_valid")
    private Boolean isValid = true;

    @Column(name = "uploaded_at", updatable = false)
    private LocalDateTime uploadedAt;

    @PrePersist protected void onCreate() { uploadedAt = LocalDateTime.now(); }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Complaint getComplaint() { return complaint; }
    public void setComplaint(Complaint c) { this.complaint = c; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String url) { this.imageUrl = url; }
    public String getOriginalFilename() { return originalFilename; }
    public void setOriginalFilename(String f) { this.originalFilename = f; }
    public ImageType getImageType() { return imageType; }
    public void setImageType(ImageType t) { this.imageType = t; }
    public Double getAiScore() { return aiScore; }
    public void setAiScore(Double s) { this.aiScore = s; }
    public Boolean getIsValid() { return isValid; }
    public void setIsValid(Boolean v) { this.isValid = v; }
    public LocalDateTime getUploadedAt() { return uploadedAt; }
}
