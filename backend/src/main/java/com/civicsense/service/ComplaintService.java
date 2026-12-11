package com.civicsense.service;

import java.io.InputStream;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.logging.Logger;

import com.civicsense.dao.ComplaintDAO;
import com.civicsense.dao.DepartmentDAO;
import com.civicsense.dao.EmployeeDAO;
import com.civicsense.dao.UserDAO;
import com.civicsense.model.Complaint;
import com.civicsense.model.ComplaintImage;
import com.civicsense.model.Department;
import com.civicsense.model.Employee;
import com.civicsense.model.Feedback;
import com.civicsense.model.User;
import com.civicsense.util.GeoUtil;
import com.civicsense.util.IdGenerator;
import com.civicsense.util.LevenshteinUtil;

/**
 * Complaint service — handles complaint submission, duplicate detection,
 * department/employee assignment, SLA, escalation and complaint queries.
 */
public class ComplaintService {

    private static final Logger logger =
            Logger.getLogger(ComplaintService.class.getName());

    private final ComplaintDAO complaintDAO;
    private final DepartmentDAO departmentDAO;
    private final EmployeeDAO employeeDAO;
    private final UserDAO userDAO;
    private final NotificationService notificationService;

    // SLA in hours per category
    private static final Map<Complaint.Category, Integer> SLA_HOURS = Map.of(
        Complaint.Category.ROAD_DAMAGE,     72,
        Complaint.Category.GARBAGE,         24,
        Complaint.Category.STREET_LIGHT,    48,
        Complaint.Category.WATER_LEAKAGE,   24,
        Complaint.Category.DRAINAGE,        48,
        Complaint.Category.PUBLIC_PROPERTY, 120,
        Complaint.Category.SANITATION,      24,
        Complaint.Category.OTHERS,          72
    );

    // Department mapping by category
    private static final Map<Complaint.Category, String> DEPT_MAP = Map.of(
        Complaint.Category.ROAD_DAMAGE,     "ROADS",
        Complaint.Category.GARBAGE,         "SWM",
        Complaint.Category.STREET_LIGHT,    "HESCOM",
        Complaint.Category.WATER_LEAKAGE,   "WATER",
        Complaint.Category.DRAINAGE,        "DRAINAGE",
        Complaint.Category.PUBLIC_PROPERTY, "PWD",
        Complaint.Category.SANITATION,      "HEALTH",
        Complaint.Category.OTHERS,          "GENERAL"
    );

    public ComplaintService(
            ComplaintDAO complaintDAO,
            DepartmentDAO departmentDAO,
            EmployeeDAO employeeDAO,
            UserDAO userDAO,
            NotificationService notificationService) {

        this.complaintDAO = complaintDAO;
        this.departmentDAO = departmentDAO;
        this.employeeDAO = employeeDAO;
        this.userDAO = userDAO;
        this.notificationService = notificationService;
    }

    // ═════════════════════════════════════════════════════════════
    //  1. CITIZEN SUBMITS
    // ═════════════════════════════════════════════════════════════

    /**
     * Submit a new complaint:
     * validate -> (ignore an accidental double submit) -> duplicate hint -> photos -> unique ID -> auto department
     * -> SLA -> save -> points -> e-mail + notifications. The complaint always belongs to the logged-in citizen
     * and starts with status SUBMITTED.
     */
    public Complaint submitComplaint(
            Complaint complaint,
            List<InputStream> imageStreams,
            List<String> imagePaths,
            User citizenRef) throws Exception {

        // 0. the owner is always re-read from the database (never trust a stale session copy)
        User citizen = citizenRef == null ? null : userDAO.findById(citizenRef.getId()).orElse(null);
        if (citizen == null || citizen.getRole() != User.Role.CITIZEN)
            throw new SecurityException("Only a registered citizen can submit a complaint.");
        if (!citizen.isActive())
            throw new SecurityException("Your account is deactivated.");

        // 1. validation
        String title = complaint.getTitle() == null ? "" : complaint.getTitle().trim();
        String desc  = complaint.getDescription() == null ? "" : complaint.getDescription().trim();
        String loc   = complaint.getLocation() == null ? "" : complaint.getLocation().trim();
        if (title.length() < 5)   throw new IllegalArgumentException("Please enter a title of at least 5 characters.");
        if (title.length() > 200) throw new IllegalArgumentException("The title can have at most 200 characters.");
        if (desc.length() < 10)   throw new IllegalArgumentException("Please describe the issue in at least 10 characters.");
        if (desc.length() > 5000) throw new IllegalArgumentException("The description can have at most 5000 characters.");
        if (loc.isEmpty())        throw new IllegalArgumentException("Please provide the issue location.");
        if (loc.length() > 500)   throw new IllegalArgumentException("The location can have at most 500 characters.");
        if (complaint.getCategory() == null) throw new IllegalArgumentException("Please select an issue category.");
        complaint.setTitle(title);
        complaint.setDescription(desc);
        complaint.setLocation(loc);

        // 2. the same citizen sending the same title twice within 2 minutes = accidental double click
        Optional<Complaint> same = complaintDAO.findRecentSameByCitizen(citizen.getId(), title, 2);
        if (same.isPresent()) {
            logger.info("Ignored double submit of '" + title + "' by " + citizen.getEmail());
            return same.get();
        }

        // 3. duplicate hint (marks the new complaint, still saved)
        DuplicateResult dup = checkDuplicate(title, complaint.getLatitude(), complaint.getLongitude());
        if (dup.isDuplicate && dup.similarity > 0.85) {
            complaint.setIsDuplicate(true);
            complaint.setParentComplaintId(dup.complaintId);
        }

        // 4. photos (the servlet already checked type/size)
        if (imageStreams != null) {
            for (int i = 0; i < imageStreams.size(); i++) {
                ComplaintImage ci = new ComplaintImage();
                ci.setComplaint(complaint);
                ci.setAiScore(1.0);
                ci.setIsValid(true);
                if (imagePaths != null && i < imagePaths.size()) ci.setImageUrl(imagePaths.get(i));
                complaint.getImages().add(ci);
            }
        }

        // 5. ward / zone / coordinates
        com.civicsense.util.HdmcData.Ward hw = com.civicsense.util.HdmcData.find(complaint.getWard());
        if (hw == null) throw new IllegalArgumentException("Please select the ward of the issue.");
        complaint.setWard(hw.getLabel());
        complaint.setZone(hw.getZone());
        if (complaint.getLatitude() == null || complaint.getLongitude() == null) {
            complaint.setLatitude(hw.getLat());
            complaint.setLongitude(hw.getLng());
        }

        // 6. owner + status + department (routed by category, the admin can change it)
        complaint.setCitizen(citizen);
        complaint.setStatus(Complaint.Status.SUBMITTED);
        complaint.setAssignedEmployee(null);
        Department dept = departmentDAO.findByCode(DEPT_MAP.getOrDefault(complaint.getCategory(), "GENERAL")).orElse(null);
        complaint.setDepartment(dept);

        // 7. SLA
        int slaHours = SLA_HOURS.getOrDefault(complaint.getCategory(), 72);
        if (complaint.getPriority() == null) complaint.setPriority(Complaint.Priority.MEDIUM);
        if (complaint.getPriority() == Complaint.Priority.HIGH) slaHours = (int) (slaHours * 0.5);
        if (complaint.getPriority() == Complaint.Priority.EMERGENCY) slaHours = 12;
        complaint.setSlaDeadline(LocalDateTime.now().plusHours(slaHours));
        complaint.addProgress(citizen.getName(), "Complaint submitted");

        // 8. save + unique public ID, built from the database key
        complaintDAO.saveNew(complaint, LocalDateTime.now().getYear());

        // 9. points
        citizen.addPoints(10);
        userDAO.update(citizen);

        // 10. e-mail + in-app notifications
        notificationService.notifyComplaintSubmitted(complaint);
        logger.info("Complaint " + complaint.getComplaintId() + " submitted by citizen " + citizen.getEmail());
        return complaint;
    }

    /** Duplicate detection: Levenshtein text similarity + Haversine geo distance. */
    public DuplicateResult checkDuplicate(String title, Double lat, Double lng) {
        if (title == null || title.trim().isEmpty()) return DuplicateResult.noDuplicate();
        for (Complaint c : complaintDAO.findRecentOpenComplaints(30)) {
            if (lat != null && lng != null && c.getLatitude() != null && c.getLongitude() != null) {
                double dist = GeoUtil.haversineDistance(lat, lng, c.getLatitude(), c.getLongitude());
                if (dist > 500) continue;
            }
            double sim = LevenshteinUtil.similarity(title.toLowerCase(), c.getTitle().toLowerCase());
            if (sim >= 0.75) return new DuplicateResult(true, c.getComplaintId(), c.getTitle(), sim, c.getStatus().name());
        }
        return DuplicateResult.noDuplicate();
    }

    // ═════════════════════════════════════════════════════════════
    //  2. ADMIN: approve / assign / reject / change status
    // ═════════════════════════════════════════════════════════════

    private Complaint load(String complaintId) {
        return complaintDAO.findByComplaintId(complaintId)
                .orElseThrow(() -> new IllegalArgumentException("Complaint not found: " + complaintId));
    }

    private static String who(User admin) { return admin != null ? admin.getName() : "Admin"; }

    /** Admin approves a complaint after reviewing it (status "Approved"). It can be assigned afterwards. */
    public void approveComplaint(String complaintId, String notes, User admin) {
        Complaint c = load(complaintId);
        if (c.getStatus() != Complaint.Status.SUBMITTED && c.getStatus() != Complaint.Status.PENDING
                && c.getStatus() != Complaint.Status.REOPENED)
            throw new IllegalStateException("Only a complaint that is waiting for review can be approved (current status: " + c.getStatusLabel() + ").");
        c.setStatus(Complaint.Status.VERIFIED);
        if (notes != null && !notes.trim().isEmpty()) c.setAdminNotes(notes.trim());
        c.addProgress(who(admin), "Complaint reviewed and approved");
        complaintDAO.update(c);
        notificationService.notifyStatusChanged(c, "Your complaint has been reviewed and approved. An officer will be assigned soon.");
    }

    /**
     * Admin assigns the complaint to ONE chosen employee. The employee must be active and belong to the department.
     * Assigning also approves the complaint. The citizen and the employee are notified by e-mail.
     */
    public void assignComplaint(String complaintId, Long deptId, Long employeeId,
                                Complaint.Priority priority, String notes, User admin) {
        Complaint c = load(complaintId);
        if (!c.isOpen())
            throw new IllegalStateException("This complaint is " + c.getStatusLabel() + " and can no longer be assigned.");
        if (employeeId == null) throw new IllegalArgumentException("Please choose the employee who will do this work.");

        Employee emp = employeeDAO.findById(employeeId)
                .orElseThrow(() -> new IllegalArgumentException("Employee not found."));
        if (emp.getEmployeeStatus() != Employee.EmployeeStatus.ACTIVE || emp.getUser() == null || !emp.getUser().isActive())
            throw new IllegalArgumentException("That employee is not active.");

        Department dept = c.getDepartment();
        if (deptId != null) {
            dept = departmentDAO.findById(deptId).orElseThrow(() -> new IllegalArgumentException("Department not found."));
        }
        if (dept != null && emp.getDepartment() != null && !dept.getId().equals(emp.getDepartment().getId()))
            throw new IllegalArgumentException("Choose an employee from the " + dept.getName() + " department.");
        if (dept == null) dept = emp.getDepartment();
        c.setDepartment(dept);

        Employee old = c.getAssignedEmployee();
        c.setAssignedEmployee(emp);
        c.setAssignedAt(LocalDateTime.now());
        c.setStatus(Complaint.Status.ASSIGNED);
        if (priority != null) c.setPriority(priority);
        if (notes != null && !notes.trim().isEmpty()) c.setAdminNotes(notes.trim());
        c.addProgress(who(admin), (old != null && !old.getId().equals(emp.getId()) ? "Re-assigned to " : "Assigned to ") + emp.getName()
                + " (" + (dept == null ? "" : dept.getName()) + ")");
        complaintDAO.update(c);

        refreshEmployeeStats(emp);
        if (old != null && !old.getId().equals(emp.getId())) refreshEmployeeStats(old);
        notificationService.notifyComplaintAssigned(c);
        logger.info("Complaint " + complaintId + " assigned to " + emp.getName() + " by " + who(admin));
    }

    /**
     * Admin rejects a complaint. A reason is REQUIRED. The complaint is kept (never deleted) so the citizen
     * sees it in their history with the reason, and receives an e-mail containing that reason.
     */
    public void rejectComplaint(String complaintId, String reason, User admin) {
        String r = reason == null ? "" : reason.trim();
        if (r.isEmpty()) throw new IllegalArgumentException("Please give a reason for rejecting this complaint.");
        if (r.length() < 5) throw new IllegalArgumentException("The rejection reason is too short. Please explain why the complaint is rejected.");
        if (r.length() > 1000) throw new IllegalArgumentException("The rejection reason can have at most 1000 characters.");

        Complaint c = load(complaintId);
        if (c.getStatus() == Complaint.Status.REJECTED) throw new IllegalStateException("This complaint is already rejected.");
        if (c.getStatus() == Complaint.Status.RESOLVED || c.getStatus() == Complaint.Status.CLOSED)
            throw new IllegalStateException("A resolved complaint cannot be rejected.");

        Employee previous = c.getAssignedEmployee();
        c.setStatus(Complaint.Status.REJECTED);
        c.setRejectionReason(r);
        c.setRejectedAt(LocalDateTime.now());
        c.setAssignedEmployee(null);
        c.setAssignedAt(null);
        c.addProgress(who(admin), "Complaint rejected. Reason: " + r);
        complaintDAO.update(c);

        if (previous != null) {
            refreshEmployeeStats(previous);
            notificationService.notifyUser(previous.getUser(), "Task withdrawn: " + c.getComplaintId(),
                    "The admin rejected this complaint, so it is no longer assigned to you.", c.getComplaintId());
        }
        notificationService.notifyComplaintRejected(c, r);
        logger.info("Complaint " + complaintId + " rejected by " + who(admin));
    }

    /** Admin sets a status directly (Pending, Approved, In Progress, Resolved, Closed, Escalated, Reopened ...). */
    public void updateStatus(String complaintId, String statusStr, String notes, User admin) {
        Complaint.Status target;
        try { target = Complaint.Status.valueOf(statusStr == null ? "" : statusStr.trim().toUpperCase()); }
        catch (IllegalArgumentException e) { throw new IllegalArgumentException("Invalid status: " + statusStr); }

        if (target == Complaint.Status.REJECTED) { rejectComplaint(complaintId, notes, admin); return; }

        Complaint c = load(complaintId);
        if (c.getStatus() == target) throw new IllegalStateException("The complaint is already " + c.getStatusLabel() + ".");
        if (c.getStatus() == Complaint.Status.REJECTED)
            throw new IllegalStateException("A rejected complaint cannot be changed. Ask the citizen to submit a new complaint.");
        boolean needsEmployee = target == Complaint.Status.ASSIGNED || target == Complaint.Status.IN_PROGRESS
                || target == Complaint.Status.RESOLVED;
        if (needsEmployee && c.getAssignedEmployee() == null)
            throw new IllegalStateException("Assign the complaint to an employee first (use \"Assign\").");

        c.setStatus(target);
        if (target == Complaint.Status.RESOLVED) c.setResolvedAt(LocalDateTime.now());
        if (target == Complaint.Status.CLOSED) { if (c.getResolvedAt() == null) c.setResolvedAt(LocalDateTime.now()); c.setClosedAt(LocalDateTime.now()); }
        if (target != Complaint.Status.RESOLVED && target != Complaint.Status.CLOSED) { c.setResolvedAt(null); c.setClosedAt(null); }
        if (target == Complaint.Status.ESCALATED) { c.setIsEscalated(true); c.setEscalatedAt(LocalDateTime.now()); }
        if (target == Complaint.Status.REOPENED) { c.setCitizenVerified(false); }
        if (notes != null && !notes.trim().isEmpty()) c.setAdminNotes(notes.trim());
        c.addProgress(who(admin), "Status changed to " + c.getStatusLabel()
                + (notes != null && !notes.trim().isEmpty() ? ". " + notes.trim() : ""));
        complaintDAO.update(c);

        if (c.getAssignedEmployee() != null) refreshEmployeeStats(c.getAssignedEmployee());
        if (target == Complaint.Status.RESOLVED) notificationService.notifyComplaintResolved(c);
        else notificationService.notifyStatusChanged(c, "Your complaint status has been updated to: " + c.getStatusLabel() + ".");
        logger.info("Status of " + complaintId + " -> " + target + " by " + who(admin));
    }

    // ═════════════════════════════════════════════════════════════
    //  3. EMPLOYEE: start work, notes, help, resolve
    // ═════════════════════════════════════════════════════════════

    /** Employee: start work on a complaint (status -> In Progress). */
    public void startWork(String complaintId, Long employeeId) {
        Complaint c = getAndValidateEmployeeAccess(complaintId, employeeId);
        if (c.getStatus() != Complaint.Status.ASSIGNED && c.getStatus() != Complaint.Status.ESCALATED)
            throw new IllegalStateException("Work can only be started on a complaint that is Assigned (current status: " + c.getStatusLabel() + ").");
        c.setStatus(Complaint.Status.IN_PROGRESS);
        c.addProgress(c.getAssignedEmployee().getName(), "Started work");
        complaintDAO.update(c);
        notificationService.notifyStatusChanged(c, "Work has started on your complaint. Officer: " + c.getAssignedEmployee().getName() + ".");
    }

    /** Employee: mark the complaint resolved (needs notes + an "after" photo, checked by the servlet). */
    public void submitResolution(String complaintId, Long employeeId, String resolutionNotes, String afterImageUrl) {
        Complaint c = getAndValidateEmployeeAccess(complaintId, employeeId);
        if (c.getStatus() != Complaint.Status.ASSIGNED && c.getStatus() != Complaint.Status.IN_PROGRESS
                && c.getStatus() != Complaint.Status.ESCALATED)
            throw new IllegalStateException("This complaint cannot be resolved now (current status: " + c.getStatusLabel() + ").");
        String notes = resolutionNotes == null ? "" : resolutionNotes.trim();
        if (notes.isEmpty()) throw new IllegalArgumentException("Please write what was done to fix the issue.");
        if (notes.length() > 2000) throw new IllegalArgumentException("The resolution notes can have at most 2000 characters.");

        c.setResolutionNotes(notes);
        if (afterImageUrl != null) {
            c.setResolutionImageUrl(afterImageUrl);
            ComplaintImage ev = new ComplaintImage();
            ev.setComplaint(c);
            ev.setImageUrl(afterImageUrl);
            ev.setImageType(ComplaintImage.ImageType.AFTER);
            ev.setIsValid(true);
            c.getImages().add(ev);
        }
        c.addProgress(c.getAssignedEmployee().getName(), "Marked as resolved. " + notes);
        c.setStatus(Complaint.Status.RESOLVED);
        c.setResolvedAt(LocalDateTime.now());
        complaintDAO.update(c);

        refreshEmployeeStats(c.getAssignedEmployee());
        notificationService.notifyComplaintResolved(c);
    }

    /** Employee adds a progress note visible in all portals. */
    public void addProgressNote(String complaintId, Long employeeId, String note) {
        Complaint c = getAndValidateEmployeeAccess(complaintId, employeeId);
        if (note == null || note.trim().isEmpty()) throw new IllegalArgumentException("Please write an update note.");
        if (note.trim().length() > 1000) throw new IllegalArgumentException("The note can have at most 1000 characters.");
        if (!c.isOpen()) throw new IllegalStateException("This complaint is already " + c.getStatusLabel() + ".");
        c.addProgress(c.getAssignedEmployee().getName(), note.trim());
        complaintDAO.update(c);
        notificationService.sendStatusUpdate(c, "Update from the officer: " + note.trim());
    }

    /** Employee asks for admin help; complaint shows as ESCALATED to the admin. */
    public void requestHelp(String complaintId, Long employeeId, String reason) {
        Complaint c = getAndValidateEmployeeAccess(complaintId, employeeId);
        if (!c.isOpen()) throw new IllegalStateException("This complaint is already " + c.getStatusLabel() + ".");
        c.setIsEscalated(true);
        c.setEscalationLevel(Math.max(1, c.getEscalationLevel() == null ? 0 : c.getEscalationLevel()));
        c.setEscalatedAt(LocalDateTime.now());
        c.setStatus(Complaint.Status.ESCALATED);
        c.addProgress(c.getAssignedEmployee().getName(), "Requested admin help. " + (reason == null ? "" : reason.trim()));
        complaintDAO.update(c);
        notificationService.notifyRole(User.Role.ADMIN, "Help requested: " + c.getComplaintId(),
                c.getAssignedEmployee().getName() + " needs help: " + (reason == null ? "" : reason.trim()),
                com.civicsense.model.Notification.NotifType.ESCALATION, c.getComplaintId());
    }

    // ═════════════════════════════════════════════════════════════
    //  4. CITIZEN feedback after resolution
    // ═════════════════════════════════════════════════════════════

    /**
     * Citizen rates the finished work. Satisfied -> CLOSED. Not satisfied -> the SAME complaint is re-opened
     * (REOPENED) and goes back to the admin to assign again.
     */
    public void citizenVerify(String complaintId, Long citizenId, boolean satisfied, int rating, String comment) {
        Complaint c = load(complaintId);
        if (!c.getCitizen().getId().equals(citizenId)) throw new SecurityException("Unauthorized");
        if (c.getStatus() != Complaint.Status.RESOLVED)
            throw new IllegalStateException("Feedback can be given only after the work is marked resolved.");
        if (rating < 1 || rating > 5) throw new IllegalArgumentException("Please choose a rating from 1 to 5.");

        Feedback fb = c.getFeedback();
        boolean isNew = fb == null;
        if (isNew) { fb = new Feedback(); fb.setComplaint(c); fb.setCitizen(c.getCitizen()); }
        fb.setRating(rating);
        fb.setComments(comment == null ? null : comment.trim());
        fb.setIsResolvedSatisfactorily(satisfied);
        if (isNew) { complaintDAO.saveFeedback(fb); c.setFeedback(fb); }

        Employee emp = c.getAssignedEmployee();
        String citizenName = c.getCitizen().getName();

        c.setCitizenVerified(satisfied);
        c.setCitizenVerifiedAt(LocalDateTime.now());

        if (satisfied) {
            c.setStatus(Complaint.Status.CLOSED);
            c.setClosedAt(LocalDateTime.now());
            c.addProgress(citizenName, "Confirmed the work. Rating " + rating + "/5");
            c.getCitizen().addPoints(5);
            userDAO.update(c.getCitizen());
        } else {
            c.setStatus(Complaint.Status.REOPENED);
            c.setResolvedAt(null);
            c.addProgress(citizenName, "Not satisfied (rating " + rating + "/5) - complaint raised again. "
                    + (comment == null ? "" : comment.trim()));
        }
        complaintDAO.update(c);          // saved while still linked to the employee, so the rating counts for them

        if (emp != null) {
            try {
                Double avg = complaintDAO.avgRatingForEmployee(emp.getId());
                if (avg != null) emp.setPerformanceRating(Math.round(avg * 10) / 10.0);
                employeeDAO.update(emp);
            } catch (Exception e) { logger.warning("Could not update rating: " + e.getMessage()); }
        }

        if (!satisfied) {
            c.setAssignedEmployee(null);      // admin chooses who handles it next
            c.setAssignedAt(null);
            complaintDAO.update(c);
            if (emp != null) {
                refreshEmployeeStats(emp);
                notificationService.notifyUser(emp.getUser(), "Complaint re-opened: " + c.getComplaintId(),
                        "The citizen was not satisfied with the work and raised it again.", c.getComplaintId());
            }
            notificationService.notifyRole(User.Role.ADMIN, "Re-opened: " + c.getComplaintId(),
                    citizenName + " is not satisfied with the work. Please assign it again.",
                    com.civicsense.model.Notification.NotifType.ADMIN_ALERT, c.getComplaintId());
        } else if (emp != null) {
            refreshEmployeeStats(emp);
        }
    }

    /**
     * Employee counters are always RE-COUNTED from the complaints table (never incremented / decremented),
     * so they can never drift - even if a database trigger or a crash touched them.
     */
    public void refreshEmployeeStats(Employee emp) {
        if (emp == null) return;
        try {
            Employee e = employeeDAO.findById(emp.getId()).orElse(null);
            if (e == null) return;
            e.setActiveTaskCount((int) complaintDAO.countOpenForEmployee(e.getId()));
            e.setTotalResolved((int) complaintDAO.countDoneForEmployee(e.getId()));
            employeeDAO.update(e);
        } catch (Exception ex) {
            logger.warning("Could not refresh employee stats: " + ex.getMessage());
        }
    }

    /** Employee counters for every employee (used after maintenance work). */
    public void refreshAllEmployeeStats() {
        for (Employee e : employeeDAO.findAll()) refreshEmployeeStats(e);
    }

    /**
     * Escalation logic: called by the scheduler.
     * 3 days -> Department Head, 7 days -> City Admin, 15 days -> Admin
     */
    public void runEscalationCheck() {
        LocalDateTime now = LocalDateTime.now();
        for (Complaint c : complaintDAO.findOpenUnresolvedComplaints()) {
            if (c.getAssignedAt() == null) continue;
            long days = java.time.temporal.ChronoUnit.DAYS.between(c.getAssignedAt(), now);
            int escLevel = c.getEscalationLevel() == null ? 0 : c.getEscalationLevel();
            if (days >= 15 && escLevel < 3) escalate(c, 3, "Admin");
            else if (days >= 7 && escLevel < 2) escalate(c, 2, "City Admin");
            else if (days >= 3 && escLevel < 1) escalate(c, 1, "Department Head");
        }
    }

    private void escalate(Complaint c, int level, String escalateTo) {
        c.setIsEscalated(true);
        c.setEscalationLevel(level);
        c.setEscalatedAt(LocalDateTime.now());
        c.setStatus(Complaint.Status.ESCALATED);
        c.addProgress("System", "Escalated to " + escalateTo + " (no resolution within the time limit)");
        complaintDAO.update(c);
        notificationService.notifyEscalation(c, escalateTo);
        logger.warning("Complaint " + c.getComplaintId() + " escalated to " + escalateTo);
    }

    /** Support (vote for) an existing complaint. */
    public void supportComplaint(String complaintId, Long citizenId) {
        Complaint c = load(complaintId);
        if (c.getCitizen() != null && c.getCitizen().getId().equals(citizenId))
            throw new IllegalStateException("You cannot support your own complaint.");
        c.setSupportCount((c.getSupportCount() == null ? 0 : c.getSupportCount()) + 1);
        complaintDAO.update(c);
        userDAO.findById(citizenId).ifPresent(u -> { u.addPoints(2); userDAO.update(u); });
    }

    // ---------------------------------------------------------
    // Queries
    // ---------------------------------------------------------

    public List<Complaint> getComplaintsByCitizen(
            Long citizenId) {

        return complaintDAO.findByCitizenId(
                citizenId
        );
    }

    public List<Complaint> getComplaintsByEmployee(
            Long employeeId) {

        return complaintDAO.findByEmployeeId(
                employeeId
        );
    }

    public List<Complaint> getAllComplaintsByEmployee(Long employeeId) {
        return complaintDAO.findAllByEmployeeId(employeeId);
    }

    public List<Complaint> getComplaintsByDept(
            Long deptId,
            Complaint.Status status) {

        return complaintDAO.findByDeptAndStatus(
                deptId,
                status
        );
    }

    public Optional<Complaint> getByComplaintId(
            String id) {

        return complaintDAO.findByComplaintId(id);
    }

    private Complaint getAndValidateEmployeeAccess(
            String complaintId,
            Long employeeId) {

        Complaint c = complaintDAO
                .findByComplaintId(complaintId)
                .orElseThrow(() ->
                        new RuntimeException(
                                "Complaint not found"
                        )
                );

        if (c.getAssignedEmployee() == null
                || !c.getAssignedEmployee()
                        .getId()
                        .equals(employeeId)) {

            throw new SecurityException(
                    "Unauthorized: this complaint "
                    + "is not assigned to you."
            );
        }

        return c;
    }

    // ---------------------------------------------------------
    // Inner classes
    // ---------------------------------------------------------

    public static class DuplicateResult {

        public final boolean isDuplicate;
        public final String complaintId;
        public final String existingTitle;
        public final double similarity;
        public final String status;

        public DuplicateResult(
                boolean isDuplicate,
                String complaintId,
                String existingTitle,
                double similarity,
                String status) {

            this.isDuplicate = isDuplicate;
            this.complaintId = complaintId;
            this.existingTitle = existingTitle;
            this.similarity = similarity;
            this.status = status;
        }

        public static DuplicateResult noDuplicate() {

            return new DuplicateResult(
                    false,
                    null,
                    null,
                    0.0,
                    null
            );
        }
    }

    // ---------------------------------------------------------
    // Methods required by AdminServlet
    // ---------------------------------------------------------

    public long countByCitizen(Long citizenId) { return complaintDAO.countByCitizen(citizenId); }

    public long countAll() {
        return complaintDAO.countAll();
    }

    public long countByStatus(
            Complaint.Status status) {

        return complaintDAO.countByStatus(
                status
        );
    }

    public List<Complaint> findByStatus(
            Complaint.Status status) {

        return complaintDAO.findByStatus(
                status
        );
    }

    public List<Complaint> findAll(
            int page,
            int size) {

        return complaintDAO.findAll(
                page,
                size
        );
    }

    public List<Complaint> searchComplaints(
            String keyword,
            Complaint.Status status,
            Complaint.Category category,
            int page,
            int size) {

        try {

            return complaintDAO.searchComplaints(
                    keyword,
                    status,
                    category,
                    page,
                    size
            );

        } catch (Exception e) {

            logger.warning(
                    "searchComplaints error: "
                    + e.getMessage()
            );

            return new java.util.ArrayList<>();
        }
    }

    public long countAwaitingReview() { return complaintDAO.countByStatuses(ComplaintDAO.AWAITING_REVIEW); }
    public List<Complaint> findAwaitingReview() { return complaintDAO.findByStatuses(ComplaintDAO.AWAITING_REVIEW); }

    public List<Object[]> countByCategory() {
        return complaintDAO.countByCategory();
    }

    public List<Object[]> countByStatusGrouped() {
        return complaintDAO.countByStatusGrouped();
    }

    public double avgResolutionHours() {
        return complaintDAO.avgResolutionHours();
    }

}
