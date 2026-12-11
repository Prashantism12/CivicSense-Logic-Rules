package com.civicsense.config;

import java.util.logging.Logger;

import javax.persistence.EntityManager;
import javax.persistence.EntityManagerFactory;

/**
 * Idempotent clean-up of databases that were created from the OLD schema.sql (or by an older version of the app).
 * Hibernate's hbm2ddl "update" adds missing tables/columns but never changes the TYPE of an existing column, so:
 *   - users.password becomes nullable (sign-in is passwordless now)
 *   - users.role / notifications.type become plain VARCHAR so the new values (SUPER_ADMIN, STATUS_UPDATE ...) fit
 *   - users.otp becomes wide enough for a hashed code
 *   - the old trigger that changed employees.active_task_count is dropped (the app re-counts them itself)
 * Every step is best-effort: a failure is logged and start-up continues. The same statements are in
 * backend/sql/migration_v3_passwordless.sql for people who prefer to run them by hand.
 */
public final class SchemaMigrator {

    private static final Logger logger = Logger.getLogger(SchemaMigrator.class.getName());
    private SchemaMigrator() {}

    public static void run(EntityManagerFactory emf) {
        EntityManager em = emf.createEntityManager();
        try {
            exec(em, "ALTER TABLE users MODIFY password VARCHAR(255) NULL");
            exec(em, "ALTER TABLE users MODIFY role VARCHAR(20) NOT NULL DEFAULT 'CITIZEN'");
            exec(em, "ALTER TABLE users MODIFY otp VARCHAR(255) NULL");
            exec(em, "ALTER TABLE notifications MODIFY type VARCHAR(40) NULL");
            exec(em, "DROP TRIGGER IF EXISTS trg_update_employee_tasks");
        } finally {
            em.close();
        }
    }

    private static void exec(EntityManager em, String sql) {
        try {
            em.getTransaction().begin();
            em.createNativeQuery(sql).executeUpdate();
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) em.getTransaction().rollback();
            logger.fine("Schema step skipped (" + sql + "): " + e.getMessage());
        }
    }
}
