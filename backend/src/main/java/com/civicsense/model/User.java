package com.civicsense.model;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.EnumType;
import javax.persistence.Enumerated;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.OneToMany;
import javax.persistence.PrePersist;
import javax.persistence.PreUpdate;
import javax.persistence.Table;

@Entity
@Table(name = "users")
public class User {

    public enum Role { CITIZEN, EMPLOYEE, ADMIN, SUPER_ADMIN }
    public enum AccountStatus { ACTIVE, INACTIVE, LOCKED, SUSPENDED }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "first_name", nullable = false, length = 60)
    private String firstName;

    @Column(name = "last_name", nullable = false, length = 60)
    private String lastName;

    @Column(nullable = false, unique = true, length = 150)
    private String email;

    /** Legacy column. Sign-in is passwordless (e-mail OTP) so this is always NULL for new accounts. */
    @Column(length = 255)
    private String password;

    @Column(name = "mobile", length = 15, unique = true)
    private String mobile;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private Role role = Role.CITIZEN;

    @Enumerated(EnumType.STRING)
    @Column(length = 15)
    private AccountStatus status = AccountStatus.ACTIVE;

    @Column(length = 100)
    private String ward;

    @Column(length = 100)
    private String zone;

    @Column(name = "profile_image", length = 500)
    private String profileImage;

    @Column(name = "civic_points")
    private Integer civicPoints = 0;

    @Column(name = "google_id", length = 100)
    private String googleId;

    @Column(name = "email_verified")
    private Boolean emailVerified = false;

    @Column(name = "mobile_verified")
    private Boolean mobileVerified = false;

    @Column(name = "notifications_sms")
    private Boolean notificationsSms = true;

    @Column(name = "notifications_whatsapp")
    private Boolean notificationsWhatsapp = true;

    @Column(name = "notifications_push")
    private Boolean notificationsPush = true;

    @Column(name = "preferred_language", length = 5)
    private String preferredLanguage = "en";

    @Column(name = "failed_login_attempts")
    private Integer failedLoginAttempts = 0;

    @Column(name = "locked_until")
    private LocalDateTime lockedUntil;

    @Column(name = "last_login")
    private LocalDateTime lastLogin;

    @Column(name = "otp", length = 255)
    private String otp;

    @Column(name = "otp_expiry")
    private LocalDateTime otpExpiry;

    @Column(name = "otp_attempts")
    private Integer otpAttempts = 0;

    @Column(name = "otp_sent_at")
    private LocalDateTime otpSentAt;

    @Column(name = "reset_token", length = 100)
    private String resetToken;

    @Column(name = "reset_token_expiry")
    private LocalDateTime resetTokenExpiry;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @OneToMany(mappedBy = "citizen",fetch = FetchType.LAZY)
    private List<Complaint> complaints = new ArrayList<>();
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() { updatedAt = LocalDateTime.now(); }

    // ── Getters & Setters ──
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    public String getName() { return firstName + " " + lastName; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getMobile() { return mobile; }
    public void setMobile(String mobile) { this.mobile = mobile; }
    public Role getRole() { return role; }
    public void setRole(Role role) { this.role = role; }
    public AccountStatus getStatus() { return status; }
    public void setStatus(AccountStatus status) { this.status = status; }
    public String getWard() { return ward; }
    public void setWard(String ward) { this.ward = ward; }
    public String getZone() { return zone; }
    public void setZone(String zone) { this.zone = zone; }
    public String getProfileImage() { return profileImage; }
    public void setProfileImage(String profileImage) { this.profileImage = profileImage; }
    public Integer getCivicPoints() { return civicPoints; }
    public void setCivicPoints(Integer civicPoints) { this.civicPoints = civicPoints; }
    public void addPoints(int pts) { this.civicPoints += pts; }
    public String getGoogleId() { return googleId; }
    public void setGoogleId(String googleId) { this.googleId = googleId; }
    public Boolean getEmailVerified() { return emailVerified; }
    public void setEmailVerified(Boolean emailVerified) { this.emailVerified = emailVerified; }
    public Boolean getMobileVerified() { return mobileVerified; }
    public void setMobileVerified(Boolean mobileVerified) { this.mobileVerified = mobileVerified; }
    public Boolean getNotificationsSms() { return notificationsSms; }
    public void setNotificationsSms(Boolean n) { this.notificationsSms = n; }
    public Boolean getNotificationsWhatsapp() { return notificationsWhatsapp; }
    public void setNotificationsWhatsapp(Boolean n) { this.notificationsWhatsapp = n; }
    public Boolean getNotificationsPush() { return notificationsPush; }
    public void setNotificationsPush(Boolean n) { this.notificationsPush = n; }
    public String getPreferredLanguage() { return preferredLanguage; }
    public void setPreferredLanguage(String lang) { this.preferredLanguage = lang; }
    public Integer getFailedLoginAttempts() { return failedLoginAttempts; }
    public void setFailedLoginAttempts(Integer n) { this.failedLoginAttempts = n; }
    public LocalDateTime getLockedUntil() { return lockedUntil; }
    public void setLockedUntil(LocalDateTime t) { this.lockedUntil = t; }
    public LocalDateTime getLastLogin() { return lastLogin; }
    public void setLastLogin(LocalDateTime t) { this.lastLogin = t; }
    public String getOtp() { return otp; }
    public void setOtp(String otp) { this.otp = otp; }
    public Integer getOtpAttempts() { return otpAttempts == null ? 0 : otpAttempts; }
    public void setOtpAttempts(Integer n) { this.otpAttempts = n; }
    public LocalDateTime getOtpSentAt() { return otpSentAt; }
    public void setOtpSentAt(LocalDateTime t) { this.otpSentAt = t; }
    public LocalDateTime getOtpExpiry() { return otpExpiry; }
    public void setOtpExpiry(LocalDateTime t) { this.otpExpiry = t; }
    public String getResetToken() { return resetToken; }
    public void setResetToken(String token) { this.resetToken = token; }
    public LocalDateTime getResetTokenExpiry() { return resetTokenExpiry; }
    public void setResetTokenExpiry(LocalDateTime t) { this.resetTokenExpiry = t; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public List<Complaint> getComplaints() { return complaints; }
    public void setComplaints(List<Complaint> c) { this.complaints = c; }


    public String getCreatedAtStr() {
        if (createdAt == null) return "";
        return createdAt.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy"));
    }
    public String getUpdatedAtStr() {
        if (updatedAt == null) return "";
        return updatedAt.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy"));
    }
    public boolean isActive() { return status == null || status == AccountStatus.ACTIVE; }

    public String getRoleLabel() {
        if (role == null) return "";
        switch (role) {
            case SUPER_ADMIN: return "Super Admin";
            case ADMIN:       return "Admin";
            case EMPLOYEE:    return "Employee";
            default:          return "Citizen";
        }
    }

    public String getLastLoginStr() {
        return lastLogin == null ? "Never" : lastLogin.format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a"));
    }

    public boolean isAccountLocked() {
        return lockedUntil != null && LocalDateTime.now().isBefore(lockedUntil);
    }

    public String getInitials() {
        return (firstName != null && !firstName.isEmpty() ? firstName.substring(0,1) : "") +
               (lastName  != null && !lastName.isEmpty()  ? lastName.substring(0,1)  : "");
    }
}
