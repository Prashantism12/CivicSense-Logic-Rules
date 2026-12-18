package com.civicsense.service;

import java.util.List;
import java.util.logging.Logger;

import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;
import javax.servlet.http.HttpServletRequest;

import com.civicsense.model.AuditLog;
import com.civicsense.model.User;

/** Writes / reads the audit trail. Never throws: auditing must not break the real action. */
public class AuditService {

    private static final Logger logger = Logger.getLogger(AuditService.class.getName());
    private final EntityManager em;

    public AuditService(EntityManager em) { this.em = em; }

    public void log(User actor, String action, String entityType, String entityId, String details, HttpServletRequest req) {
        try {
            AuditLog a = new AuditLog();
            if (actor != null) {
                a.setUserId(actor.getId());
                a.setUserEmail(actor.getEmail());
                a.setUserRole(actor.getRole() == null ? null : actor.getRole().name());
            } else {
                a.setUserEmail("SYSTEM");
                a.setUserRole("SYSTEM");
            }
            a.setAction(action);
            a.setEntityType(entityType);
            a.setEntityId(entityId);
            a.setDetails(details != null && details.length() > 2000 ? details.substring(0, 2000) : details);
            a.setIpAddress(req == null ? null : clientIp(req));
            EntityTransaction tx = em.getTransaction();
            boolean mine = !tx.isActive();
            if (mine) tx.begin();
            em.persist(a);
            if (mine) tx.commit();
        } catch (Exception e) {
            logger.warning("Audit log failed: " + e.getMessage());
            try { if (em.getTransaction().isActive()) em.getTransaction().rollback(); } catch (Exception ignored) { }
        }
    }

    public void logSystem(String action, String entityType, String entityId, String details) {
        log(null, action, entityType, entityId, details, null);
    }

    public List<AuditLog> recent(int limit) {
        return em.createQuery("SELECT a FROM AuditLog a ORDER BY a.createdAt DESC, a.id DESC", AuditLog.class)
                .setMaxResults(limit).getResultList();
    }

    public static String clientIp(HttpServletRequest req) {
        String ip = req.getRemoteAddr();
        return ip != null && ip.length() > 45 ? ip.substring(0, 45) : ip;
    }
}
