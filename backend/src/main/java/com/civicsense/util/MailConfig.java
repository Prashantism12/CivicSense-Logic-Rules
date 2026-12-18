package com.civicsense.util;

import java.io.InputStream;
import java.util.Properties;
import java.util.logging.Logger;

/**
 * Reads mail / application settings.
 *
 * Lookup order for every value:   environment variable  >  JVM -D property  >  mail.properties (non-secret defaults only).
 *
 * SECRETS (user name and password) are NEVER read from mail.properties - set them with environment variables:
 *
 *   CIVICSENSE_MAIL_HOST        SMTP host                         (default smtp.gmail.com)
 *   CIVICSENSE_MAIL_PORT        SMTP port                         (default 587)
 *   CIVICSENSE_MAIL_USER        SMTP login / sender address
 *   CIVICSENSE_MAIL_PASSWORD    SMTP password or Gmail "App password"
 *   CIVICSENSE_MAIL_FROM        "From" address                    (default = CIVICSENSE_MAIL_USER)
 *   CIVICSENSE_MAIL_FROM_NAME   "From" display name               (default HDMC CivicSense)
 *   CIVICSENSE_MAIL_STARTTLS    true/false                        (default true)
 *   CIVICSENSE_MAIL_SSL         true/false  (implicit TLS, port 465) (default false)
 *   CIVICSENSE_MAIL_AUTH        true/false                        (default: true when a user is set)
 *   CIVICSENSE_MAIL_DEV_LOG     true = when SMTP is NOT configured, print e-mails (incl. OTP) to the server log
 *                               instead of failing. DEVELOPMENT ONLY - never enable in production.
 *   CIVICSENSE_BASE_URL         public URL of the app, used in e-mail links (default http://localhost:8080/CivicSense)
 */
public final class MailConfig {

    private static final Logger logger = Logger.getLogger(MailConfig.class.getName());
    private static final Properties props = new Properties();

    static {
        try (InputStream in = MailConfig.class.getClassLoader().getResourceAsStream("mail.properties")) {
            if (in != null) props.load(in);
        } catch (Exception e) {
            logger.warning("Could not read mail.properties: " + e.getMessage());
        }
    }

    private MailConfig() {}

    // ── secrets: environment / JVM property only ──
    public static String user()     { return secret("CIVICSENSE_MAIL_USER", "civicsense.mail.user"); }
    public static String password() { return secret("CIVICSENSE_MAIL_PASSWORD", "civicsense.mail.password").replace(" ", ""); }

    // ── non-secret settings ──
    public static String host()     { return pick("CIVICSENSE_MAIL_HOST", "civicsense.mail.host", "mail.host", "smtp.gmail.com"); }
    public static String port()     { return pick("CIVICSENSE_MAIL_PORT", "civicsense.mail.port", "mail.port", "587"); }
    public static String fromName() { return pick("CIVICSENSE_MAIL_FROM_NAME", "civicsense.mail.from.name", "mail.from.name", "HDMC CivicSense"); }
    public static String from() {
        String f = pick("CIVICSENSE_MAIL_FROM", "civicsense.mail.from", "mail.from", "");
        return f.isEmpty() ? user() : f;
    }
    public static boolean startTls() { return bool(pick("CIVICSENSE_MAIL_STARTTLS", "civicsense.mail.starttls", "mail.starttls", "true")); }
    public static boolean ssl()      { return bool(pick("CIVICSENSE_MAIL_SSL", "civicsense.mail.ssl", "mail.ssl", "false")); }
    public static boolean auth() {
        String v = pick("CIVICSENSE_MAIL_AUTH", "civicsense.mail.auth", "mail.auth", "");
        return v.isEmpty() ? !user().isEmpty() : bool(v);
    }
    public static boolean devLog()   { return bool(pick("CIVICSENSE_MAIL_DEV_LOG", "civicsense.mail.devlog", "mail.devlog", "false")); }

    public static String baseUrl() {
        String u = pick("CIVICSENSE_BASE_URL", "civicsense.base.url", "app.base.url", "http://localhost:8080/CivicSense");
        return u.endsWith("/") ? u.substring(0, u.length() - 1) : u;
    }

    /** True when an SMTP server (and credentials, if authentication is on) are configured. */
    public static boolean isConfigured() {
        if (host().isEmpty() || from().isEmpty()) return false;
        return !auth() || (!user().isEmpty() && !password().isEmpty());
    }

    // ── database (see AppContextListener) ──
    public static String env(String name, String def) {
        String v = System.getenv(name);
        if (v == null || v.trim().isEmpty()) v = System.getProperty(name.toLowerCase().replace('_', '.'));
        return v == null || v.trim().isEmpty() ? def : v.trim();
    }

    private static String secret(String env, String sys) {
        String v = System.getenv(env);
        if (v == null || v.trim().isEmpty()) v = System.getProperty(sys);
        return v == null ? "" : v.trim();
    }

    private static String pick(String env, String sys, String key, String def) {
        String v = System.getenv(env);
        if (v == null || v.trim().isEmpty()) v = System.getProperty(sys);
        if (v == null || v.trim().isEmpty()) v = props.getProperty(key);
        return v == null || v.trim().isEmpty() ? def : v.trim();
    }

    private static boolean bool(String s) { return "true".equalsIgnoreCase(s) || "1".equals(s) || "yes".equalsIgnoreCase(s); }
}
