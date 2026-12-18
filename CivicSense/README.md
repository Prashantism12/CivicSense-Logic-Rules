# CivicSense – HDMC civic complaint platform

Java 17 · Servlets/JSP (Tomcat 9) · JPA/Hibernate · MySQL 8 · Maven WAR.
One backend and one database serve all four roles: **Citizen → Admin → Employee**, plus **Super Admin**.

```
CivicSense/
├── README.md          ← this file
├── backend/           ← the application (pom.xml, sql/, src/)
└── frontend/          ← static HTML mock-ups of the original design; NOT used by the running app
```

## What changed in this version

* **Role-based sign-in.** Citizens use e-mail OTP. Employees, Admins and Super Admins use e-mail + password. Staff passwords are stored as BCrypt hashes; passwords are never stored as plain text.
* **Real data only.** No sample users, no hard-coded complaints. A new citizen sees `0` complaints and "No complaints submitted yet."
* **Workflow:** Citizen submits → Admin approves / rejects (reason required) / assigns → Employee starts, adds progress notes, resolves (with an "after" photo) → everyone sees the same live status.
* **Statuses:** Submitted, Pending, Approved (`VERIFIED`), Assigned, In Progress, Resolved, Rejected (also Closed, Reopened, Escalated). Rejected complaints are never deleted; the citizen sees "Rejected" with the admin's reason, and gets an e-mail containing it.
* **Super Admin:** own sign-in tab and dashboard (`/superadmin/dashboard`), system overview, and user management (admins, employees, citizens, complaints).
* **E-mails** for: login code, complaint submitted, rejected (with reason), assigned (to citizen and employee), status updated, resolved.
* Role checks are enforced on the server for every request (`AuthFilter`), the user is re-read from the DB on each request (so deactivation takes effect immediately), and state-changing requests from other origins are refused.

### Removed on purpose (they only make sense with passwords or were not real)
Password reset / change-password pages, "delete my account", the citizen "Support" button on complaints, the "broadcast" button and the client-only status toggle, the demo-credentials box and testimonial on the login page.

## 1. Requirements
JDK 17, Maven 3.8+, MySQL 8, Tomcat 9 (javax.servlet; **not** Tomcat 10+).

## 2. Database
The schema is created automatically on first start (`hbm2ddl=update`), and `SchemaMigrator` makes the small idempotent fixes needed on older databases. Or create it by hand:

```bash
mysql -u <user> -p < backend/sql/schema.sql
```

**Upgrading an existing database** (from the password-based version):

```bash
mysql -u <user> -p < backend/sql/migration_v3_passwordless.sql   # idempotent, safe to re-run
```
It clears old password hashes, widens `role`/`otp`, adds the rejection-reason, OTP and audit columns, and drops the old task-count trigger. Remove any old demo accounts yourself (`DELETE FROM users WHERE email LIKE '%@demo.com';`).

## 3. Configuration (environment variables only)
**No secret is stored in the source or in any config file.** Set these in the environment of the process that runs Tomcat (e.g. `setenv.sh` / `setenv.bat` in Tomcat's `bin/`, or your service definition).

| Variable | Required | Meaning |
|---|---|---|
| `CIVICSENSE_DB_URL` | no | JDBC URL (default `jdbc:mysql://localhost:3306/civicsense_db?...`) |
| `CIVICSENSE_DB_USER` | yes* | DB user (default `root`) |
| `CIVICSENSE_DB_PASSWORD` | yes* | DB password |
| `CIVICSENSE_MAIL_HOST` | yes | SMTP host (default `smtp.gmail.com`) |
| `CIVICSENSE_MAIL_PORT` | no | SMTP port (default `587`) |
| `CIVICSENSE_MAIL_USER` | yes | SMTP user name |
| `CIVICSENSE_MAIL_PASSWORD` | yes | SMTP password / Gmail **App password** |
| `CIVICSENSE_MAIL_FROM` | no | From address (default = mail user) |
| `CIVICSENSE_MAIL_FROM_NAME` | no | From display name |
| `CIVICSENSE_MAIL_STARTTLS` / `_SSL` / `_AUTH` | no | `true`/`false` (defaults: STARTTLS on, SSL off, auth on) |
| `CIVICSENSE_MAIL_DEV_LOG` | no | `true` = if SMTP is not configured, print e-mails (including the login code) to the server log. **Local testing only – never in production.** |
| `CIVICSENSE_BASE_URL` | no | Public URL used in e-mail links, e.g. `https://civic.example.org/CivicSense` |
| `CIVICSENSE_SUPERADMIN_EMAIL` | first run | E-mail of the first Super Admin (created automatically if no Super Admin exists) |
| `CIVICSENSE_SUPERADMIN_PASSWORD` | first run | Initial Super Admin password (8+ chars, uppercase, lowercase and number) |
| `CIVICSENSE_SUPERADMIN_NAME` | no | Display name for that account |
| `CIVICSENSE_UPLOAD_DIR` | no | Folder for uploaded photos (default under the user's home) |

\* Required unless you accept the defaults of a local, password-less root.

Every `CIVICSENSE_*` value can alternatively be passed as a JVM property (`-Dcivicsense.mail.host=...`, see `MailConfig`).

### E-mail (verification codes) with Gmail
1. Turn on 2-Step Verification for the sending Google account.
2. Create an **App password** (Google Account → Security → App passwords).
3. Set `CIVICSENSE_MAIL_USER` to that address and `CIVICSENSE_MAIL_PASSWORD` to the 16-character app password.
4. Restart Tomcat. The log prints a warning at start-up if mail is not configured.

> **Security notice:** the original ZIP contained a real Gmail app password and a database password inside `persistence.xml` / mail settings. Both were removed from this version, but they are still in your old copy and any git history. **Revoke that Gmail app password and change that database password.**

## 4. Build and run
```bash
cd backend
mvn clean package            # produces target/CivicSense.war
# copy target/CivicSense.war into Tomcat's webapps/ and start Tomcat
```
Open `http://localhost:8080/CivicSense/`.

## 5. Signing in
On `/login`, choose the matching role tab. Citizens enter their e-mail and the 6-digit code sent by e-mail. Employees, Admins and Super Admins enter their registered e-mail and password.

* **Super Admin** – set `CIVICSENSE_SUPERADMIN_EMAIL` and `CIVICSENSE_SUPERADMIN_PASSWORD` before the first start. Sign in on the *Super Admin* tab. Further Super Admins/Admins are created from *Super Admin → Users → Add*, with a password entered during creation.
* **Admin** – created by a Super Admin, who enters a temporary password during account creation. Sign in on the *Admin* tab.
* **Employee** – created by an Admin (*Admin → Employees → Add*, a department is required). The Admin sets a temporary password. Sign in on the *Employee* tab with the registered e-mail and password.
* **Citizen** – self-registers on `/register` (name, e-mail, ward), confirms the e-mailed code, and signs in the same way later.

No default demo accounts or credentials exist. Existing staff accounts created by the earlier OTP-only version have no password; they must be assigned a password before password login can work.

## 6. Typical flow
1. Citizen: *Report an issue* (photo + location) → gets ID `CS-yyyy-nnnnn` and an e-mail; tracks it on the dashboard.
2. Admin: *Complaints* → open → **Approve**, or **Reject** (reason required), or **Assign** (department + employee).
3. Employee: *My tasks* → start work → add progress notes → **Resolve** with an after-photo and notes.
4. Citizen sees every status change (and receives e-mails); Admin and Super Admin see the same records.

## 7. Safeguards
A user cannot deactivate themself and at least one active Super Admin must always remain. Admins cannot create Admins or Super Admins. Citizens can open only their own complaints; employees only complaints assigned to them. Uploads are checked to be real images.

## 8. Testing notes (honest scope)
The full Citizen → Admin → Employee → Super Admin workflow was exercised end to end over HTTP (112 automated checks: registration/OTP, empty dashboard, submission, ownership, reject with reason and e-mail, approve/assign/start/resolve, role access matrix, deactivation, logout, XSS escaping, cross-origin POST blocking), with every page for every role rendered.
That run used **EclipseLink + MariaDB 10.11 + embedded Tomcat 9 + a local SMTP capture**, because Maven Central was not reachable in the build environment. **`mvn package`, Hibernate 5.6 and MySQL 8 themselves were not run here.** The code uses only standard JPA and a plain JPQL subset, but please run `mvn clean package` and one pass through the flow in section 6 on your machine before relying on it.

## Limitations
* The `frontend/` folder is the original static design preview and has no back end (its login/registration pages no longer show passwords or demo accounts).
* SMS/WhatsApp/push preference toggles are stored but only e-mail and in-app notifications are delivered.
