package com.civicsense.dao;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;
import javax.persistence.TypedQuery;

import com.civicsense.model.Complaint;
import com.civicsense.model.Complaint.Status;

public class ComplaintDAO {

    /** Statuses in which a complaint still needs work. */
    public static final List<Status> OPEN_STATUSES = Arrays.asList(
            Status.SUBMITTED, Status.PENDING, Status.VERIFIED, Status.ASSIGNED,
            Status.IN_PROGRESS, Status.ESCALATED, Status.REOPENED);
    /** Statuses in which a field employee is actively responsible. */
    public static final List<Status> EMPLOYEE_OPEN_STATUSES = Arrays.asList(
            Status.ASSIGNED, Status.IN_PROGRESS, Status.ESCALATED);
    /** Statuses waiting for the admin to review / approve / assign. */
    public static final List<Status> AWAITING_REVIEW = Arrays.asList(
            Status.SUBMITTED, Status.PENDING, Status.REOPENED);
    public static final List<Status> DONE_STATUSES = Arrays.asList(Status.RESOLVED, Status.CLOSED);

    private final EntityManager em;
    public ComplaintDAO(EntityManager em) { this.em = em; }

    private void runInTx(Runnable action) {
        EntityTransaction tx = em.getTransaction();
        boolean startedHere = !tx.isActive();
        try {
            if (startedHere) tx.begin();
            action.run();
            if (startedHere) tx.commit();
        } catch (Exception e) {
            if (startedHere && tx.isActive()) tx.rollback();
            throw new RuntimeException(e.getMessage(), e);
        }
    }

    public void save(Complaint c)   { runInTx(() -> em.persist(c)); }
    public void update(Complaint c) { runInTx(() -> em.merge(c)); }

    /**
     * Saves a NEW complaint and gives it its public ID (CS-yyyy-00001 ...) in ONE transaction.
     * The ID is built from the database primary key, so two complaints filed at the same moment can never get
     * the same ID (the old "last id + 1" approach could).
     */
    public void saveNew(Complaint c, int year) {
        runInTx(() -> {
            c.setComplaintId("TMP-" + java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 15));
            em.persist(c);
            em.flush();                                   // the primary key exists now
            c.setComplaintId(String.format("CS-%d-%05d", year, c.getId()));
            em.flush();
        });
    }

    public Optional<Complaint> findById(Long id) {
        return Optional.ofNullable(em.find(Complaint.class, id));
    }

    public Optional<Complaint> findByComplaintId(String complaintId) {
        return em.createQuery("SELECT c FROM Complaint c WHERE c.complaintId = :id", Complaint.class)
            .setParameter("id", complaintId).getResultList().stream().findFirst();
    }

    /** Complaints of ONE citizen, newest first. This is what the citizen dashboard shows. */
    public List<Complaint> findByCitizenId(Long citizenId) {
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.citizen.id = :cid ORDER BY c.createdAt DESC, c.id DESC", Complaint.class)
            .setParameter("cid", citizenId).getResultList();
    }

    public long countByCitizen(Long citizenId) {
        return em.createQuery("SELECT COUNT(c) FROM Complaint c WHERE c.citizen.id = :cid", Long.class)
            .setParameter("cid", citizenId).getSingleResult();
    }

    /** Open work of one employee. */
    public List<Complaint> findByEmployeeId(Long empId) {
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.assignedEmployee.id = :eid AND c.status IN :st ORDER BY c.createdAt ASC", Complaint.class)
            .setParameter("eid", empId).setParameter("st", OPEN_STATUSES).getResultList();
    }

    /** Every complaint ever assigned to this employee (open AND resolved) - used by My Tasks. */
    public List<Complaint> findAllByEmployeeId(Long empId) {
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.assignedEmployee.id = :eid ORDER BY c.createdAt DESC", Complaint.class)
            .setParameter("eid", empId).getResultList();
    }

    public long countOpenForEmployee(Long empId) {
        return em.createQuery("SELECT COUNT(c) FROM Complaint c WHERE c.assignedEmployee.id = :eid AND c.status IN :st", Long.class)
            .setParameter("eid", empId).setParameter("st", EMPLOYEE_OPEN_STATUSES).getSingleResult();
    }

    public long countDoneForEmployee(Long empId) {
        return em.createQuery("SELECT COUNT(c) FROM Complaint c WHERE c.assignedEmployee.id = :eid AND c.status IN :st", Long.class)
            .setParameter("eid", empId).setParameter("st", DONE_STATUSES).getSingleResult();
    }

    public void saveFeedback(com.civicsense.model.Feedback f) { runInTx(() -> em.persist(f)); }

    public Double avgRatingForEmployee(Long empId) {
        return em.createQuery(
            "SELECT AVG(f.rating) FROM Feedback f WHERE f.complaint.assignedEmployee.id = :eid", Double.class)
            .setParameter("eid", empId).getSingleResult();
    }

    public Double avgRatingForCitizen(Long citizenId) {
        return em.createQuery("SELECT AVG(f.rating) FROM Feedback f WHERE f.citizen.id = :cid", Double.class)
            .setParameter("cid", citizenId).getSingleResult();
    }

    public List<Complaint> findByStatus(Complaint.Status status) {
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.status = :s ORDER BY c.createdAt DESC", Complaint.class)
            .setParameter("s", status).getResultList();
    }

    public List<Complaint> findByStatuses(List<Status> statuses) {
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.status IN :s ORDER BY c.createdAt DESC", Complaint.class)
            .setParameter("s", statuses).getResultList();
    }

    public List<Complaint> findByDeptAndStatus(Long deptId, Complaint.Status status) {
        String jpql = "SELECT c FROM Complaint c WHERE c.department.id = :did"
            + (status != null ? " AND c.status = :s" : "") + " ORDER BY c.createdAt DESC";
        TypedQuery<Complaint> q = em.createQuery(jpql, Complaint.class).setParameter("did", deptId);
        if (status != null) q.setParameter("s", status);
        return q.getResultList();
    }

    public List<Complaint> findRecentOpenComplaints(int days) {
        LocalDateTime since = LocalDateTime.now().minusDays(days);
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.createdAt >= :since AND c.status IN :st", Complaint.class)
            .setParameter("since", since).setParameter("st", OPEN_STATUSES).getResultList();
    }

    public List<Complaint> findOpenUnresolvedComplaints() {
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.status IN :st AND c.assignedAt IS NOT NULL", Complaint.class)
            .setParameter("st", Arrays.asList(Status.ASSIGNED, Status.IN_PROGRESS)).getResultList();
    }

    public List<Complaint> findEscalated() {
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.isEscalated = TRUE ORDER BY c.escalationLevel DESC, c.escalatedAt DESC", Complaint.class)
            .getResultList();
    }

    public long countByStatus(Complaint.Status status) {
        return em.createQuery("SELECT COUNT(c) FROM Complaint c WHERE c.status = :s", Long.class)
            .setParameter("s", status).getSingleResult();
    }

    public long countByStatuses(List<Status> statuses) {
        return em.createQuery("SELECT COUNT(c) FROM Complaint c WHERE c.status IN :s", Long.class)
            .setParameter("s", statuses).getSingleResult();
    }

    public long countAll() {
        return em.createQuery("SELECT COUNT(c) FROM Complaint c", Long.class).getSingleResult();
    }

    public List<Complaint> findAll(int page, int size) {
        return em.createQuery("SELECT c FROM Complaint c ORDER BY c.createdAt DESC, c.id DESC", Complaint.class)
            .setFirstResult((page-1)*size).setMaxResults(size).getResultList();
    }

    public List<Complaint> findNearby(double lat, double lng, double radiusKm, int limit) {
        double latDelta = radiusKm / 111.0;
        double lngDelta = radiusKm / (111.0 * Math.cos(Math.toRadians(lat)));
        return em.createQuery(
            "SELECT c FROM Complaint c WHERE c.latitude BETWEEN :minLat AND :maxLat AND c.longitude BETWEEN :minLng AND :maxLng AND c.status IN :st", Complaint.class)
            .setParameter("minLat", lat - latDelta).setParameter("maxLat", lat + latDelta)
            .setParameter("minLng", lng - lngDelta).setParameter("maxLng", lng + lngDelta)
            .setParameter("st", OPEN_STATUSES)
            .setMaxResults(limit).getResultList();
    }

    public List<Object[]> countByCategory() {
        return em.createQuery("SELECT c.category, COUNT(c) FROM Complaint c GROUP BY c.category", Object[].class).getResultList();
    }

    public List<Object[]> countByStatusGrouped() {
        return em.createQuery("SELECT c.status, COUNT(c) FROM Complaint c GROUP BY c.status", Object[].class).getResultList();
    }

    public List<Object[]> countByWard() {
        return em.createQuery("SELECT c.ward, COUNT(c) FROM Complaint c WHERE c.ward IS NOT NULL GROUP BY c.ward ORDER BY COUNT(c) DESC", Object[].class).getResultList();
    }

    public double avgResolutionHours() {
        List<Complaint> done = em.createQuery("SELECT c FROM Complaint c WHERE c.resolvedAt IS NOT NULL", Complaint.class).getResultList();
        if (done.isEmpty()) return 0.0;
        double total = 0;
        for (Complaint c : done) total += java.time.Duration.between(c.getCreatedAt(), c.getResolvedAt()).toMinutes() / 60.0;
        return total / done.size();
    }

    public List<Complaint> searchComplaints(String keyword, Complaint.Status status, Complaint.Category category, int page, int size) {
        StringBuilder jpql = new StringBuilder("SELECT c FROM Complaint c WHERE 1=1");
        boolean kw = keyword != null && !keyword.trim().isEmpty();
        if (kw) jpql.append(" AND (LOWER(c.title) LIKE :kw OR LOWER(c.complaintId) LIKE :kw OR LOWER(c.location) LIKE :kw"
                + " OR LOWER(c.citizen.firstName) LIKE :kw OR LOWER(c.citizen.lastName) LIKE :kw)");
        if (status != null) jpql.append(" AND c.status = :status");
        if (category != null) jpql.append(" AND c.category = :category");
        jpql.append(" ORDER BY c.createdAt DESC, c.id DESC");

        TypedQuery<Complaint> q = em.createQuery(jpql.toString(), Complaint.class);
        if (kw) q.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
        if (status != null) q.setParameter("status", status);
        if (category != null) q.setParameter("category", category);
        return q.setFirstResult((page-1)*size).setMaxResults(size).getResultList();
    }

    public void incrementViewCount(Long id) {
        runInTx(() -> em.createQuery("UPDATE Complaint c SET c.viewCount = COALESCE(c.viewCount, 0) + 1 WHERE c.id = :id")
                .setParameter("id", id).executeUpdate());
    }

    /** Same citizen, same title, filed in the last few minutes - used to stop accidental double submits. */
    public Optional<Complaint> findRecentSameByCitizen(Long citizenId, String title, int minutes) {
        return em.createQuery("SELECT c FROM Complaint c WHERE c.citizen.id = :cid AND LOWER(c.title) = :t AND c.createdAt >= :since ORDER BY c.createdAt DESC", Complaint.class)
                .setParameter("cid", citizenId).setParameter("t", title.trim().toLowerCase())
                .setParameter("since", LocalDateTime.now().minusMinutes(minutes))
                .setMaxResults(1).getResultList().stream().findFirst();
    }
}
