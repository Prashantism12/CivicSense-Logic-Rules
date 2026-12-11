-- CivicSense v3: passwordless (e-mail OTP) sign-in, Super Admin role, rejection reasons.
-- Run once against an existing civicsense_db (MySQL 8). Safe to re-run: every step checks first.
-- (The application also applies these fixes automatically at start-up via SchemaMigrator.)
USE civicsense_db;
DELIMITER //
DROP PROCEDURE IF EXISTS cs_add_col //
CREATE PROCEDURE cs_add_col(t VARCHAR(64), c VARCHAR(64), ddl VARCHAR(255))
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = t AND COLUMN_NAME = c) THEN
    SET @s = CONCAT('ALTER TABLE `', t, '` ADD COLUMN `', c, '` ', ddl);
    PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
  END IF;
END //
DELIMITER ;

-- users: no password, longer role / otp, OTP bookkeeping
ALTER TABLE users MODIFY password VARCHAR(255) NULL;
ALTER TABLE users MODIFY role VARCHAR(20) NOT NULL DEFAULT 'CITIZEN';
ALTER TABLE users MODIFY otp VARCHAR(255) NULL;
CALL cs_add_col('users', 'otp_attempts', 'INT NOT NULL DEFAULT 0');
CALL cs_add_col('users', 'otp_sent_at', 'DATETIME NULL');
-- old password hashes are no longer used for anything
UPDATE users SET password = NULL, reset_token = NULL, reset_token_expiry = NULL;

-- complaints: rejection reason is kept with the complaint (rejected complaints are never deleted)
CALL cs_add_col('complaints', 'rejection_reason', 'TEXT NULL');
CALL cs_add_col('complaints', 'rejected_at', 'DATETIME NULL');
CALL cs_add_col('complaints', 'progress_log', 'TEXT NULL');

-- notifications: allow the new notification types
ALTER TABLE notifications MODIFY type VARCHAR(40) NULL;

-- audit log: who did it
CALL cs_add_col('audit_logs', 'user_email', 'VARCHAR(150) NULL');
CALL cs_add_col('audit_logs', 'user_role', 'VARCHAR(20) NULL');

-- the old trigger double-counted employee tasks now that the application maintains them
DROP TRIGGER IF EXISTS trg_update_employee_tasks;

DROP PROCEDURE IF EXISTS cs_add_col;
-- Next: set CIVICSENSE_SUPERADMIN_EMAIL and restart; the first Super Admin is created automatically.
-- Existing demo/sample accounts, if any, should be removed by an admin:
--   DELETE FROM users WHERE email LIKE '%@demo.com';
