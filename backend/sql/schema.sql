-- ============================================================
--  CivicSense v2.0 — Complete MySQL Schema
--  Engine: InnoDB | Charset: utf8mb4 | Collation: utf8mb4_unicode_ci
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+05:30";

CREATE DATABASE IF NOT EXISTS civicsense_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE civicsense_db;

-- ── Users ─────────────────────────────────────────────────
CREATE TABLE users (
  id                     BIGINT AUTO_INCREMENT PRIMARY KEY,
  first_name             VARCHAR(60)  NOT NULL,
  last_name              VARCHAR(60)  NOT NULL,
  email                  VARCHAR(150) NOT NULL UNIQUE,
  password               VARCHAR(255) NULL,   -- unused: sign-in is passwordless (e-mail OTP)
  mobile                 VARCHAR(15)  UNIQUE,
  role                   VARCHAR(20)  NOT NULL DEFAULT 'CITIZEN',  -- CITIZEN | EMPLOYEE | ADMIN | SUPER_ADMIN
  status                 ENUM('ACTIVE','INACTIVE','LOCKED','SUSPENDED') NOT NULL DEFAULT 'ACTIVE',
  ward                   VARCHAR(100),
  zone                   VARCHAR(100),
  profile_image          VARCHAR(500),
  civic_points           INT          NOT NULL DEFAULT 0,
  google_id              VARCHAR(100),
  email_verified         TINYINT(1)   NOT NULL DEFAULT 0,
  mobile_verified        TINYINT(1)   NOT NULL DEFAULT 0,
  notifications_sms      TINYINT(1)   NOT NULL DEFAULT 1,
  notifications_whatsapp TINYINT(1)   NOT NULL DEFAULT 1,
  notifications_push     TINYINT(1)   NOT NULL DEFAULT 1,
  preferred_language     VARCHAR(5)   NOT NULL DEFAULT 'en',
  failed_login_attempts  INT          NOT NULL DEFAULT 0,
  locked_until           DATETIME,
  last_login             DATETIME,
  otp                    VARCHAR(255),          -- BCrypt hash of the 6-digit code
  otp_expiry             DATETIME,
  otp_attempts           INT          NOT NULL DEFAULT 0,
  otp_sent_at            DATETIME,
  reset_token            VARCHAR(100),
  reset_token_expiry     DATETIME,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_email   (email),
  INDEX idx_mobile  (mobile),
  INDEX idx_role    (role),
  INDEX idx_ward    (ward),
  INDEX idx_points  (civic_points DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Departments ───────────────────────────────────────────
CREATE TABLE departments (
  id             BIGINT AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(100) NOT NULL UNIQUE,
  code           VARCHAR(30)  NOT NULL UNIQUE,
  description    TEXT,
  head_name      VARCHAR(100),
  head_email     VARCHAR(150),
  contact_number VARCHAR(20),
  sla_hours      INT          NOT NULL DEFAULT 72,
  is_active      TINYINT(1)   NOT NULL DEFAULT 1,
  icon           VARCHAR(30),
  color          VARCHAR(20),
  created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Employees ─────────────────────────────────────────────
CREATE TABLE employees (
  id                  BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id             BIGINT       NOT NULL UNIQUE,
  department_id       BIGINT       NOT NULL,
  employee_code       VARCHAR(20)  UNIQUE,
  designation         VARCHAR(100),
  employee_status     ENUM('ACTIVE','INACTIVE','ON_LEAVE','SUSPENDED') NOT NULL DEFAULT 'ACTIVE',
  active_task_count   INT          NOT NULL DEFAULT 0,
  total_resolved      INT          NOT NULL DEFAULT 0,
  avg_resolution_hours DOUBLE,
  performance_rating  DOUBLE       NOT NULL DEFAULT 0.0,
  joining_date        DATETIME,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id)       REFERENCES users(id)       ON DELETE CASCADE,
  FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE RESTRICT,
  INDEX idx_dept   (department_id),
  INDEX idx_status (employee_status),
  INDEX idx_tasks  (active_task_count)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Complaints ────────────────────────────────────────────
CREATE TABLE complaints (
  id                   BIGINT AUTO_INCREMENT PRIMARY KEY,
  complaint_id         VARCHAR(20)  NOT NULL UNIQUE,
  citizen_id           BIGINT       NOT NULL,
  title                VARCHAR(200) NOT NULL,
  description          TEXT         NOT NULL,
  category             ENUM('ROAD_DAMAGE','GARBAGE','STREET_LIGHT','WATER_LEAKAGE','DRAINAGE','PUBLIC_PROPERTY','SANITATION','OTHERS') NOT NULL,
  priority             ENUM('LOW','MEDIUM','HIGH','EMERGENCY') NOT NULL DEFAULT 'MEDIUM',
  status               ENUM('SUBMITTED','PENDING','VERIFIED','ASSIGNED','IN_PROGRESS','RESOLVED','REJECTED','ESCALATED','CLOSED','REOPENED') NOT NULL DEFAULT 'SUBMITTED',
  severity             ENUM('MINOR','MODERATE','SEVERE','CRITICAL') NOT NULL DEFAULT 'MODERATE',
  location             VARCHAR(500) NOT NULL,
  ward                 VARCHAR(100),
  zone                 VARCHAR(100),
  latitude             DECIMAL(10,7),
  longitude            DECIMAL(10,7),
  department_id        BIGINT,
  assigned_employee_id BIGINT,
  admin_notes          TEXT,
  rejection_reason     TEXT,
  rejected_at          DATETIME,
  progress_log         TEXT,
  resolution_notes     TEXT,
  resolution_image_url VARCHAR(500),
  before_image_url     VARCHAR(500),
  sla_deadline         DATETIME,
  is_escalated         TINYINT(1)   NOT NULL DEFAULT 0,
  escalation_level     INT          NOT NULL DEFAULT 0,
  escalated_at         DATETIME,
  support_count        INT          NOT NULL DEFAULT 0,
  view_count           INT          NOT NULL DEFAULT 0,
  is_duplicate         TINYINT(1)   NOT NULL DEFAULT 0,
  parent_complaint_id  VARCHAR(20),
  ai_validated         TINYINT(1)   NOT NULL DEFAULT 0,
  ai_confidence_score  DOUBLE,
  citizen_verified     TINYINT(1)   NOT NULL DEFAULT 0,
  citizen_verified_at  DATETIME,
  assigned_at          DATETIME,
  resolved_at          DATETIME,
  closed_at            DATETIME,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (citizen_id)           REFERENCES users(id)       ON DELETE RESTRICT,
  FOREIGN KEY (department_id)        REFERENCES departments(id) ON DELETE SET NULL,
  FOREIGN KEY (assigned_employee_id) REFERENCES employees(id)   ON DELETE SET NULL,
  INDEX idx_complaint_id   (complaint_id),
  INDEX idx_citizen        (citizen_id),
  INDEX idx_status         (status),
  INDEX idx_category       (category),
  INDEX idx_priority       (priority),
  INDEX idx_dept           (department_id),
  INDEX idx_employee       (assigned_employee_id),
  INDEX idx_ward           (ward),
  INDEX idx_created        (created_at DESC),
  INDEX idx_escalated      (is_escalated),
  INDEX idx_latlong        (latitude, longitude),
  FULLTEXT idx_search      (title, description, location)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Complaint Images ──────────────────────────────────────
CREATE TABLE complaint_images (
  id                BIGINT AUTO_INCREMENT PRIMARY KEY,
  complaint_id      BIGINT       NOT NULL,
  image_url         VARCHAR(500) NOT NULL,
  original_filename VARCHAR(255),
  image_type        ENUM('BEFORE','DURING','AFTER','EVIDENCE') NOT NULL DEFAULT 'BEFORE',
  ai_score          DOUBLE,
  is_valid          TINYINT(1)   NOT NULL DEFAULT 1,
  uploaded_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (complaint_id) REFERENCES complaints(id) ON DELETE CASCADE,
  INDEX idx_complaint (complaint_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Feedback ──────────────────────────────────────────────
CREATE TABLE feedback (
  id                          BIGINT AUTO_INCREMENT PRIMARY KEY,
  complaint_id                BIGINT NOT NULL UNIQUE,
  citizen_id                  BIGINT NOT NULL,
  rating                      INT    NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comments                    TEXT,
  is_resolved_satisfactorily  TINYINT(1),
  would_recommend             TINYINT(1),
  submitted_at                DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (complaint_id) REFERENCES complaints(id) ON DELETE CASCADE,
  FOREIGN KEY (citizen_id)   REFERENCES users(id)      ON DELETE RESTRICT,
  INDEX idx_complaint (complaint_id),
  INDEX idx_citizen   (citizen_id),
  INDEX idx_rating    (rating)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Notifications ─────────────────────────────────────────
CREATE TABLE notifications (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id      BIGINT       NOT NULL,
  title        VARCHAR(200) NOT NULL,
  message      TEXT         NOT NULL,
  type         VARCHAR(40),
  channel      ENUM('APP','SMS','WHATSAPP','EMAIL','PUSH') NOT NULL DEFAULT 'APP',
  complaint_id VARCHAR(20),
  is_read      TINYINT(1)   NOT NULL DEFAULT 0,
  is_sent      TINYINT(1)   NOT NULL DEFAULT 0,
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  read_at      DATETIME,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user    (user_id),
  INDEX idx_unread  (user_id, is_read),
  INDEX idx_created (created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Audit Logs ────────────────────────────────────────────
CREATE TABLE audit_logs (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id      BIGINT,
  user_email   VARCHAR(150),
  user_role    VARCHAR(20),
  action       VARCHAR(100) NOT NULL,
  entity_type  VARCHAR(50),
  entity_id    VARCHAR(50),
  old_value    TEXT,
  new_value    TEXT,
  ip_address   VARCHAR(45),
  user_agent   VARCHAR(255),
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user   (user_id),
  INDEX idx_entity (entity_type, entity_id),
  INDEX idx_action (action),
  INDEX idx_date   (created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Complaint Supporters (citizens who supported existing complaint) ──
CREATE TABLE complaint_supporters (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  complaint_id BIGINT   NOT NULL,
  citizen_id   BIGINT   NOT NULL,
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_support (complaint_id, citizen_id),
  FOREIGN KEY (complaint_id) REFERENCES complaints(id) ON DELETE CASCADE,
  FOREIGN KEY (citizen_id)   REFERENCES users(id)      ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Employee Attendance ───────────────────────────────────
CREATE TABLE employee_attendance (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  employee_id BIGINT NOT NULL,
  date        DATE   NOT NULL,
  check_in    DATETIME,
  check_out   DATETIME,
  status      ENUM('PRESENT','ABSENT','LEAVE','HALF_DAY') NOT NULL DEFAULT 'PRESENT',
  notes       VARCHAR(255),
  UNIQUE KEY uq_emp_date (employee_id, date),
  FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
  INDEX idx_emp  (employee_id),
  INDEX idx_date (date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Complaint History (status change log) ─────────────────
CREATE TABLE complaint_history (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  complaint_id BIGINT      NOT NULL,
  changed_by   BIGINT,
  old_status   VARCHAR(20),
  new_status   VARCHAR(20) NOT NULL,
  notes        TEXT,
  created_at   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (complaint_id) REFERENCES complaints(id) ON DELETE CASCADE,
  INDEX idx_complaint (complaint_id),
  INDEX idx_date      (created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Analytics cache (pre-computed summaries) ──────────────
CREATE TABLE analytics_cache (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  metric     VARCHAR(100) NOT NULL,
  value      TEXT         NOT NULL,
  period     VARCHAR(20),
  computed   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME,
  INDEX idx_metric (metric),
  INDEX idx_period (period)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── Views for Analytics ───────────────────────────────────

CREATE OR REPLACE VIEW v_complaint_summary AS
SELECT
  c.category,
  c.status,
  c.priority,
  c.ward,
  c.zone,
  DATE(c.created_at)  AS complaint_date,
  MONTH(c.created_at) AS complaint_month,
  YEAR(c.created_at)  AS complaint_year,
  d.name              AS department_name,
  COUNT(*)            AS total,
  AVG(TIMESTAMPDIFF(HOUR, c.created_at, c.resolved_at)) AS avg_resolution_hours
FROM complaints c
LEFT JOIN departments d ON c.department_id = d.id
GROUP BY c.category, c.status, c.priority, c.ward, c.zone,
         DATE(c.created_at), MONTH(c.created_at), YEAR(c.created_at), d.name;

CREATE OR REPLACE VIEW v_department_stats AS
SELECT
  d.id,
  d.name,
  d.code,
  COUNT(c.id)                                                         AS total_complaints,
  SUM(c.status IN ('RESOLVED','CLOSED'))                              AS resolved,
  SUM(c.status IN ('SUBMITTED','PENDING','ASSIGNED','IN_PROGRESS'))   AS active,
  ROUND(SUM(c.status IN ('RESOLVED','CLOSED')) * 100.0 / NULLIF(COUNT(c.id),0), 1) AS resolution_rate,
  AVG(TIMESTAMPDIFF(HOUR, c.assigned_at, c.resolved_at))             AS avg_hours
FROM departments d
LEFT JOIN complaints c ON c.department_id = d.id
GROUP BY d.id, d.name, d.code;

CREATE OR REPLACE VIEW v_employee_performance AS
SELECT
  e.id,
  u.first_name,
  u.last_name,
  d.name                       AS department,
  e.designation,
  e.active_task_count,
  e.total_resolved,
  e.performance_rating,
  AVG(f.rating)                AS avg_citizen_rating,
  COUNT(c.id)                  AS total_assigned
FROM employees e
JOIN users u       ON e.user_id       = u.id
JOIN departments d ON e.department_id = d.id
LEFT JOIN complaints c ON c.assigned_employee_id = e.id
LEFT JOIN feedback   f ON f.complaint_id = c.id
WHERE e.employee_status = 'ACTIVE'
GROUP BY e.id, u.first_name, u.last_name, d.name, e.designation, e.active_task_count, e.total_resolved, e.performance_rating;

CREATE OR REPLACE VIEW v_citizen_leaderboard AS
SELECT
  u.id,
  u.first_name,
  u.last_name,
  u.ward,
  u.civic_points,
  COUNT(c.id)                             AS total_reports,
  SUM(c.status IN ('RESOLVED','CLOSED'))  AS resolved_reports,
  RANK() OVER (ORDER BY u.civic_points DESC) AS city_rank
FROM users u
LEFT JOIN complaints c ON c.citizen_id = u.id
WHERE u.role = 'CITIZEN'
GROUP BY u.id, u.first_name, u.last_name, u.ward, u.civic_points;

-- ── Stored Procedures ─────────────────────────────────────

DELIMITER //

-- Escalation checker
CREATE PROCEDURE sp_check_escalations()
BEGIN
  -- Escalate to Dept Head after 3 days
  UPDATE complaints SET
    is_escalated = 1, escalation_level = 1, escalated_at = NOW(),
    status = 'ESCALATED'
  WHERE status IN ('ASSIGNED','IN_PROGRESS')
    AND escalation_level < 1
    AND assigned_at IS NOT NULL
    AND TIMESTAMPDIFF(DAY, assigned_at, NOW()) >= 3;

  -- Escalate to City Admin after 7 days
  UPDATE complaints SET escalation_level = 2, escalated_at = NOW()
  WHERE is_escalated = 1 AND escalation_level = 1
    AND TIMESTAMPDIFF(DAY, assigned_at, NOW()) >= 7;

  -- Escalate to Admin after 15 days
  UPDATE complaints SET escalation_level = 3, escalated_at = NOW()
  WHERE is_escalated = 1 AND escalation_level = 2
    AND TIMESTAMPDIFF(DAY, assigned_at, NOW()) >= 15;
END //

-- Get dashboard stats
CREATE PROCEDURE sp_dashboard_stats()
BEGIN
  SELECT
    (SELECT COUNT(*) FROM complaints)                                          AS total,
    (SELECT COUNT(*) FROM complaints WHERE status IN ('SUBMITTED','PENDING'))  AS pending,
    (SELECT COUNT(*) FROM complaints WHERE status IN ('ASSIGNED','IN_PROGRESS')) AS active,
    (SELECT COUNT(*) FROM complaints WHERE status IN ('RESOLVED','CLOSED'))    AS resolved,
    (SELECT COUNT(*) FROM complaints WHERE is_escalated = 1)                   AS escalated,
    (SELECT COUNT(*) FROM users     WHERE role = 'CITIZEN')                    AS citizens,
    (SELECT COUNT(*) FROM employees WHERE employee_status = 'ACTIVE')          AS active_employees,
    (SELECT AVG(TIMESTAMPDIFF(HOUR, created_at, resolved_at)) FROM complaints WHERE resolved_at IS NOT NULL) AS avg_resolution_hours,
    (SELECT AVG(rating) FROM feedback)                                         AS avg_satisfaction;
END //

DELIMITER ;

-- (No triggers: status history and employee task counters are maintained by the
--  application services so behaviour is identical on every database.)

-- ── Initial data ─────────────────────────────────────────
-- No users or complaints are inserted by this script. Departments are seeded and the
-- first Super Admin is created from CIVICSENSE_SUPERADMIN_EMAIL on first start (see README).

-- ── Useful Queries for Admin Reference ───────────────────

-- Top 10 wards by complaint volume
-- SELECT ward, COUNT(*) as cnt FROM complaints GROUP BY ward ORDER BY cnt DESC LIMIT 10;

-- Department resolution rates
-- SELECT * FROM v_department_stats ORDER BY resolution_rate DESC;

-- Complaints breaching SLA
-- SELECT complaint_id, title, sla_deadline, TIMESTAMPDIFF(HOUR, sla_deadline, NOW()) as hours_overdue
-- FROM complaints WHERE sla_deadline < NOW() AND status NOT IN ('RESOLVED','CLOSED','REJECTED')
-- ORDER BY hours_overdue DESC;

-- Citizen leaderboard
-- SELECT * FROM v_citizen_leaderboard ORDER BY city_rank LIMIT 20;
