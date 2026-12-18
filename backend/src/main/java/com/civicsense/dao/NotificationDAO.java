package com.civicsense.dao;

import java.time.LocalDateTime;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;

import com.civicsense.model.Notification;

/** Persists in-app notifications so every portal reads the same data. */
public class NotificationDAO {

    private final EntityManager em;

    public NotificationDAO(EntityManager em) { this.em = em; }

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

    public synchronized void save(Notification n) {
        n.setIsSent(true);
        runInTx(() -> em.persist(n));
    }

    public synchronized List<Notification> findByUser(Long userId, int limit) {
        return em.createQuery(
            "SELECT n FROM Notification n WHERE n.user.id = :uid AND n.channel = com.civicsense.model.Notification.Channel.APP ORDER BY n.createdAt DESC",
            Notification.class)
            .setParameter("uid", userId).setMaxResults(limit).getResultList();
    }

    public synchronized long countUnread(Long userId) {
        return em.createQuery(
            "SELECT COUNT(n) FROM Notification n WHERE n.user.id = :uid AND n.isRead = FALSE AND n.channel = com.civicsense.model.Notification.Channel.APP", Long.class)
            .setParameter("uid", userId).getSingleResult();
    }

    public synchronized void markAllRead(Long userId) {
        runInTx(() -> em.createQuery(
            "UPDATE Notification n SET n.isRead = TRUE, n.readAt = :t WHERE n.user.id = :uid AND n.isRead = FALSE")
            .setParameter("t", LocalDateTime.now()).setParameter("uid", userId).executeUpdate());
        em.clear();
    }
}
