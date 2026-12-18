package com.civicsense.config;

import com.civicsense.dao.*;
import com.civicsense.model.*;
import com.civicsense.service.*;
import com.civicsense.util.HdmcData;
import com.civicsense.util.EntityManagers;
import com.civicsense.util.MailConfig;

import javax.persistence.EntityManager;
import javax.persistence.EntityManagerFactory;
import javax.persistence.Persistence;
import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import java.time.LocalDateTime;
import java.util.logging.Logger;

@WebListener
public class AppContextListener implements ServletContextListener {

    private static final Logger logger = Logger.getLogger(AppContextListener.class.getName());
    private EntityManagerFactory emf;
    private java.util.concurrent.ScheduledExecutorService scheduler;
    private NotificationService notifSvc;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        logger.info("=== CivicSense starting up ===");
        ServletContext ctx = sce.getServletContext();

        try {
            // 1. JPA - database settings can be overridden with environment variables (no password in the code)
            java.util.Map<String, Object> over = new java.util.HashMap<>();
            String url = MailConfig.env("CIVICSENSE_DB_URL", null);
            String usr = MailConfig.env("CIVICSENSE_DB_USER", null);
            String pwd = System.getenv("CIVICSENSE_DB_PASSWORD");
            if (pwd == null) pwd = System.getProperty("civicsense.db.password");
            if (url != null) over.put("javax.persistence.jdbc.url", url);
            if (usr != null) over.put("javax.persistence.jdbc.user", usr);
            if (pwd != null) over.put("javax.persistence.jdbc.password", pwd);
            emf = Persistence.createEntityManagerFactory("CivicSensePU", over);
            SchemaMigrator.run(emf);

            // every request gets its own EntityManager; the DAOs use this thread-bound facade
            EntityManagers.init(emf);
            EntityManager em = EntityManagers.proxy();
            ctx.setAttribute("emf", emf);

            // 2. DAOs
            UserDAO       userDAO  = new UserDAO(em);
            ComplaintDAO  cDAO     = new ComplaintDAO(em);
            DepartmentDAO deptDAO  = new DepartmentDAO(em);
            EmployeeDAO   empDAO   = new EmployeeDAO(em);
            NotificationDAO notifDAO = new NotificationDAO(em);
            ctx.setAttribute("userDAO",  userDAO);
            ctx.setAttribute("cDAO",     cDAO);
            ctx.setAttribute("deptDAO",  deptDAO);
            ctx.setAttribute("empDAO",   empDAO);
            ctx.setAttribute("notifDAO", notifDAO);
            ctx.setAttribute("hdmcWards", HdmcData.getWards());
            ctx.setAttribute("corpName", HdmcData.CORPORATION_NAME);

            // 3. Services
            notifSvc = new NotificationService();
            notifSvc.setNotificationDAO(notifDAO);
            notifSvc.setUserDAO(userDAO);
            UserService      userSvc = new UserService(userDAO, notifSvc);
            ComplaintService cSvc    = new ComplaintService(cDAO, deptDAO, empDAO, userDAO, notifSvc);
            AuditService     audit   = new AuditService(em);
            ctx.setAttribute("notifService",     notifSvc);
            ctx.setAttribute("userService",      userSvc);
            ctx.setAttribute("complaintService", cSvc);
            ctx.setAttribute("auditService",     audit);

            // 4. Reference data + first Super Admin (NO demo users, NO sample complaints)
            try {
                seedDepartments(deptDAO);
                bootstrapSuperAdmin(userDAO, audit);
                cSvc.refreshAllEmployeeStats();
            } finally {
                EntityManagers.release();
            }

            // 5. Escalation checker
            scheduler = java.util.concurrent.Executors.newSingleThreadScheduledExecutor(r -> {
                Thread t = new Thread(r, "civicsense-escalation"); t.setDaemon(true); return t; });
            scheduler.scheduleAtFixedRate(() -> {
                try { cSvc.runEscalationCheck(); }
                catch (Exception e) { logger.warning("Escalation check failed: " + e.getMessage()); }
                finally { EntityManagers.release(); }
            }, 1, 6, java.util.concurrent.TimeUnit.HOURS);

            if (!MailConfig.isConfigured())
                logger.warning("E-MAIL IS NOT CONFIGURED - nobody can sign in until you set CIVICSENSE_MAIL_USER and "
                        + "CIVICSENSE_MAIL_PASSWORD (or CIVICSENSE_MAIL_DEV_LOG=true for local testing). See README.md.");
            logger.info("=== CivicSense ready ===");

        } catch (Exception e) {
            logger.severe("Failed to initialize CivicSense: " + e.getMessage());
            throw new RuntimeException(e);
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (scheduler != null) scheduler.shutdownNow();
        if (notifSvc != null) notifSvc.shutdown();
        if (emf != null && emf.isOpen()) emf.close();
        logger.info("=== CivicSense shutdown ===");
    }

    /**
     * The first Super Admin cannot register through the web page, so it is created from the environment:
     * CIVICSENSE_SUPERADMIN_EMAIL (required), CIVICSENSE_SUPERADMIN_NAME (optional, "First Last").
     * The person then signs in with the e-mailed code - there is no password anywhere.
     */
    private void bootstrapSuperAdmin(UserDAO userDAO, AuditService audit) {
        String email = MailConfig.env("CIVICSENSE_SUPERADMIN_EMAIL", null);
        if (email == null) {
            if (userDAO.countByRole(User.Role.SUPER_ADMIN) == 0)
                logger.warning("No Super Admin exists. Set CIVICSENSE_SUPERADMIN_EMAIL and restart to create one (see README.md).");
            return;
        }
        email = email.toLowerCase().trim();
        if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) { logger.warning("CIVICSENSE_SUPERADMIN_EMAIL is not a valid e-mail address."); return; }
        java.util.Optional<User> existing = userDAO.findByEmail(email);
        if (existing.isPresent()) {
            if (existing.get().getRole() != User.Role.SUPER_ADMIN)
                logger.warning(email + " already exists with role " + existing.get().getRole() + "; it was NOT changed. Use another e-mail for the Super Admin.");
            return;
        }
        String name = MailConfig.env("CIVICSENSE_SUPERADMIN_NAME", "Super Admin");
        String[] n = name.trim().split("\\s+", 2);
        User u = new User();
        u.setFirstName(n[0]);
        u.setLastName(n.length > 1 ? n[1] : "Admin");
        u.setEmail(email);
        u.setRole(User.Role.SUPER_ADMIN);
        u.setStatus(User.AccountStatus.ACTIVE);
        u.setEmailVerified(false);
        userDAO.save(u);
        audit.logSystem("SUPER_ADMIN_CREATED", "USER", String.valueOf(u.getId()), "Bootstrapped from CIVICSENSE_SUPERADMIN_EMAIL");
        logger.info("Super Admin account created for " + email + " - sign in with the e-mailed code.");
    }

    /** Real HDMC departments (reference data used to route complaints). Created only when the table is empty. */
    private void seedDepartments(DepartmentDAO deptDAO) {
        if (!deptDAO.findAll().isEmpty()) return;
        logger.info("Creating the HDMC department list...");
        createDept(deptDAO, "Roads Department",            "ROADS",    "\uD83D\uDEA7", "#EF4444", 72,  "Suresh Nair",    "roads@hdmc.gov.in");
        createDept(deptDAO, "Solid Waste Management",      "SWM",      "\uD83D\uDDD1\uFE0F", "#10B981", 24,  "Radha Krishnan", "swm@hdmc.gov.in");
        createDept(deptDAO, "Street Lighting (HESCOM)",    "HESCOM",   "\uD83D\uDCA1", "#F59E0B", 48,  "Kiran Rao",      "lighting@hescom.in");
        createDept(deptDAO, "Water Supply (HDMC)",         "WATER",    "\uD83D\uDCA7", "#3B82F6", 24,  "Meena Devi",     "water@hdmc.gov.in");
        createDept(deptDAO, "Drainage Department",         "DRAINAGE", "\uD83D\uDEB0", "#8B5CF6", 48,  "Arun Kumar",     "drain@hdmc.gov.in");
        createDept(deptDAO, "Public Health & Sanitation",  "HEALTH",   "\uD83C\uDFE5", "#EC4899", 24,  "Dr. Sunita R.",  "health@hdmc.gov.in");
        createDept(deptDAO, "Parks & Gardens",             "PARKS",    "\uD83C\uDF3F", "#059669", 96,  "Gopal Nair",     "parks@hdmc.gov.in");
        createDept(deptDAO, "Public Works Dept",           "PWD",      "\uD83C\uDFD7\uFE0F", "#6B7280", 120, "Venkatesha B.",  "pwd@hdmc.gov.in");
        createDept(deptDAO, "General Administration",      "GENERAL",  "\uD83C\uDFDB\uFE0F", "#0EA5E9", 72,  "Shivanand K.",   "general@hdmc.gov.in");
    }

    private Department createDept(DepartmentDAO dao, String name, String code, String icon, String color,
                                   int sla, String head, String email) {
        Department d = new Department();
        d.setName(name); d.setCode(code); d.setIcon(icon); d.setColor(color);
        d.setSlaHours(sla); d.setHeadName(head); d.setHeadEmail(email);
        dao.save(d);
        return d;
    }
}
