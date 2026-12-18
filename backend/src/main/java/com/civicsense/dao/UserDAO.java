package com.civicsense.dao;

import com.civicsense.model.User;
import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;
import java.util.List;
import java.util.Optional;

public class UserDAO {
    private final EntityManager em;
    public UserDAO(EntityManager em) { this.em = em; }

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

    public void save(User u)   { runInTx(() -> em.persist(u)); }
    public void update(User u) { runInTx(() -> em.merge(u)); }

    public Optional<User> findById(Long id) {
        return Optional.ofNullable(em.find(User.class, id));
    }

    public Optional<User> findByEmail(String email) {
        return em.createQuery("SELECT u FROM User u WHERE LOWER(u.email) = LOWER(:e)", User.class)
            .setParameter("e", email).getResultList().stream().findFirst();
    }

    public boolean existsByEmail(String email) { return findByEmail(email).isPresent(); }

    public boolean existsByMobile(String mobile) {
        return em.createQuery("SELECT COUNT(u) FROM User u WHERE u.mobile = :m", Long.class)
            .setParameter("m", mobile).getSingleResult() > 0;
    }

    public Optional<User> findByResetToken(String token) {
        return em.createQuery("SELECT u FROM User u WHERE u.resetToken = :t", User.class)
            .setParameter("t", token).getResultList().stream().findFirst();
    }

    public List<User> findByRole(User.Role role) {
        return em.createQuery("SELECT u FROM User u WHERE u.role = :r ORDER BY u.createdAt DESC", User.class)
            .setParameter("r", role).getResultList();
    }

    public List<User> findByRoleSearch(User.Role role, String q) {
        if (q == null || q.trim().isEmpty()) return findByRole(role);
        return em.createQuery("SELECT u FROM User u WHERE u.role = :r AND (LOWER(u.firstName) LIKE :q OR LOWER(u.lastName) LIKE :q OR LOWER(u.email) LIKE :q OR u.mobile LIKE :q) ORDER BY u.createdAt DESC", User.class)
            .setParameter("r", role).setParameter("q", "%" + q.trim().toLowerCase() + "%").getResultList();
    }

    public long countByRoleAndStatus(User.Role role, User.AccountStatus status) {
        return em.createQuery("SELECT COUNT(u) FROM User u WHERE u.role = :r AND u.status = :s", Long.class)
            .setParameter("r", role).setParameter("s", status).getSingleResult();
    }

    /** Position of a citizen on the city leaderboard (1 = most civic points). */
    public long citizenRank(int points) {
        return 1 + em.createQuery("SELECT COUNT(u) FROM User u WHERE u.role = :r AND u.civicPoints > :p", Long.class)
            .setParameter("r", User.Role.CITIZEN).setParameter("p", points).getSingleResult();
    }

    public long countByRole(User.Role role) {
        return em.createQuery("SELECT COUNT(u) FROM User u WHERE u.role = :r", Long.class)
            .setParameter("r", role).getSingleResult();
    }

    public List<User> getLeaderboard(int limit) {
        return em.createQuery("SELECT u FROM User u WHERE u.role = :r AND u.status = :s ORDER BY u.civicPoints DESC", User.class)
            .setParameter("r", User.Role.CITIZEN).setParameter("s", User.AccountStatus.ACTIVE)
            .setMaxResults(limit).getResultList();
    }

    public long countAll() {
        return em.createQuery("SELECT COUNT(u) FROM User u", Long.class).getSingleResult();
    }

    public void delete(Long id) {
        User u = em.find(User.class, id);
        if (u != null) runInTx(() -> em.remove(em.contains(u) ? u : em.merge(u)));
    }
}
