package com.civicsense.model;

import javax.persistence.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "departments")
public class Department {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 100)
    private String name;

    @Column(length = 50)
    private String code;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "head_name", length = 100)
    private String headName;

    @Column(name = "head_email", length = 150)
    private String headEmail;

    @Column(name = "contact_number", length = 20)
    private String contactNumber;

    @Column(name = "sla_hours")
    private Integer slaHours = 72;

    @Column(name = "is_active")
    private Boolean isActive = true;

    @Column(length = 30)
    private String icon;

    @Column(length = 20)
    private String color;

    @OneToMany(mappedBy = "department", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Employee> employees = new ArrayList<>();

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @PrePersist protected void onCreate() { createdAt = LocalDateTime.now(); }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public String getDescription() { return description; }
    public void setDescription(String d) { this.description = d; }
    public String getHeadName() { return headName; }
    public void setHeadName(String n) { this.headName = n; }
    public String getHeadEmail() { return headEmail; }
    public void setHeadEmail(String e) { this.headEmail = e; }
    public String getContactNumber() { return contactNumber; }
    public void setContactNumber(String n) { this.contactNumber = n; }
    public Integer getSlaHours() { return slaHours; }
    public void setSlaHours(Integer h) { this.slaHours = h; }
    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean a) { this.isActive = a; }
    public String getIcon() { return icon; }
    public void setIcon(String icon) { this.icon = icon; }
    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }
    public List<Employee> getEmployees() { return employees; }
    public void setEmployees(List<Employee> e) { this.employees = e; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
