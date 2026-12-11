package com.civicsense.model;

import java.time.LocalDateTime;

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
import javax.persistence.OneToOne;
import javax.persistence.PrePersist;
import javax.persistence.Table;

@Entity
@Table(name = "employees")
public class Employee {

    public enum EmployeeStatus { ACTIVE, INACTIVE, ON_LEAVE, SUSPENDED }

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "department_id", nullable = false)
    private Department department;

    @Column(name = "employee_code", unique = true, length = 20)
    private String employeeCode;

    @Column(name = "designation", length = 100)
    private String designation;

    @Enumerated(EnumType.STRING)
    @Column(length = 15)
    private EmployeeStatus employeeStatus = EmployeeStatus.ACTIVE;

    @Column(name = "active_task_count")
    private Integer activeTaskCount = 0;

    @Column(name = "total_resolved")
    private Integer totalResolved = 0;

    @Column(name = "avg_resolution_hours")
    private Double avgResolutionHours;

    @Column(name = "performance_rating")
    private Double performanceRating = 0.0;

    @Column(name = "joining_date")
    private LocalDateTime joiningDate;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @PrePersist protected void onCreate() { createdAt = LocalDateTime.now(); }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
    public Department getDepartment() { return department; }
    public void setDepartment(Department department) { this.department = department; }
    public String getEmployeeCode() { return employeeCode; }
    public void setEmployeeCode(String c) { this.employeeCode = c; }
    public String getDesignation() { return designation; }
    public void setDesignation(String d) { this.designation = d; }
    public EmployeeStatus getEmployeeStatus() { return employeeStatus; }
    public void setEmployeeStatus(EmployeeStatus s) { this.employeeStatus = s; }
    public Integer getActiveTaskCount() { return activeTaskCount == null ? 0 : activeTaskCount; }
    public void setActiveTaskCount(Integer n) { this.activeTaskCount = n; }
    public Integer getTotalResolved() { return totalResolved == null ? 0 : totalResolved; }
    public void setTotalResolved(Integer n) { this.totalResolved = n; }
    public Double getAvgResolutionHours() { return avgResolutionHours; }
    public void setAvgResolutionHours(Double h) { this.avgResolutionHours = h; }
    public Double getPerformanceRating() { return performanceRating == null ? 0.0 : performanceRating; }
    public void setPerformanceRating(Double r) { this.performanceRating = r; }
    public LocalDateTime getJoiningDate() { return joiningDate; }
    public void setJoiningDate(LocalDateTime d) { this.joiningDate = d; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public String getName() { return user != null ? user.getName() : ""; }
    public String getInitials() {
    if (user == null) {
        return "EM";
    }

    String first = user.getFirstName();
    String last = user.getLastName();

    String firstInitial =
            first != null && !first.trim().isEmpty()
                    ? first.trim().substring(0, 1).toUpperCase()
                    : "";

    String lastInitial =
            last != null && !last.trim().isEmpty()
                    ? last.trim().substring(0, 1).toUpperCase()
                    : "";

    String initials = firstInitial + lastInitial;

    return initials.isEmpty() ? "EM" : initials;
}
    public String getJoiningDateStr() {
        if (joiningDate == null) return "";
        return joiningDate.format(java.time.format.DateTimeFormatter.ofPattern("MMM yyyy"));
    }

}
