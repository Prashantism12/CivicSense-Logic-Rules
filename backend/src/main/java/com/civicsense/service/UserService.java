package com.civicsense.service;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.logging.Logger;

import com.civicsense.dao.UserDAO;
import com.civicsense.model.User;
import com.civicsense.util.OtpUtil;
import com.civicsense.util.PasswordUtil;

/**
 * Accounts and PASSWORDLESS sign-in.
 *
 * Every role signs in the same way: enter the e-mail address -> a 6-digit one-time code is e-mailed ->
 * entering the code proves the person owns the mailbox (the account becomes "e-mail verified") and starts the session.
 * The code is stored only as a BCrypt hash, expires after 10 minutes, works once, and is blocked after 5 wrong tries.
 */
public class UserService {

    private static final Logger logger = Logger.getLogger(UserService.class.getName());

    public static final int OTP_MINUTES = 10;
    public static final int OTP_MAX_ATTEMPTS = 5;
    public static final int OTP_RESEND_SECONDS = 30;

    private final UserDAO userDAO;
    private final NotificationService notificationService;

    public UserService(UserDAO userDAO, NotificationService notificationService) {
        this.userDAO = userDAO;
        this.notificationService = notificationService;
    }

    /** Thrown for problems the user can fix (wrong role, too many requests ...). The message is safe to display. */
    public static class AuthException extends RuntimeException {
        public AuthException(String m) { super(m); }
    }

    // ═════════════ Registration (citizens) ═════════════

    /**
     * Creates an UNVERIFIED citizen and e-mails a verification code. The account can only be used after verifyOtp().
     * Registering again with a still-unverified address just refreshes the details and sends a new code.
     */
    public User registerPending(String firstName, String lastName, String email, String mobile, String ward) {
        String mail = email.toLowerCase().trim();
        String mob = (mobile == null || mobile.trim().isEmpty()) ? null : mobile.trim();
        Optional<User> existing = userDAO.findByEmail(mail);
        if (existing.isPresent()) {
            User e = existing.get();
            if (e.getRole() != User.Role.CITIZEN || Boolean.TRUE.equals(e.getEmailVerified()))
                throw new IllegalArgumentException("This e-mail is already registered. Please sign in instead.");
        }
        if (mob != null && userDAO.existsByMobile(mob)
                && !(existing.isPresent() && mob.equals(existing.get().getMobile())))
            throw new IllegalArgumentException("This mobile number is already registered.");

        User u = existing.orElseGet(User::new);
        u.setFirstName(firstName.trim());
        u.setLastName(lastName.trim());
        u.setEmail(mail);
        u.setMobile(mob);
        u.setWard(ward);
        u.setRole(User.Role.CITIZEN);
        u.setStatus(User.AccountStatus.ACTIVE);
        u.setPassword(null);
        u.setEmailVerified(false);
        if (existing.isPresent()) userDAO.update(u); else userDAO.save(u);
        u = userDAO.findByEmail(mail).orElse(u);
        issueOtp(u, true);
        logger.info("Registration code sent to " + mail);
        return u;
    }

    // ═════════════ Sign-in ═════════════

    public static User.Role roleFromTab(String tab) {
        if (tab == null) return User.Role.CITIZEN;
        switch (tab.trim().toLowerCase().replace("-", "").replace("_", "")) {
            case "employee":   return User.Role.EMPLOYEE;
            case "admin":      return User.Role.ADMIN;
            case "superadmin": return User.Role.SUPER_ADMIN;
            default:           return User.Role.CITIZEN;
        }
    }

    /**
     * Step 1 of sign-in: find the account for this e-mail + selected role tab and e-mail a one-time code.
     * Accounts for employees, admins and super admins are created by an administrator; only citizens can self-register.
     */
    public User requestLoginOtp(String email, User.Role expectedRole) {
        String mail = email == null ? "" : email.toLowerCase().trim();
        User u = userDAO.findByEmail(mail).orElse(null);
        // Same message for "no such e-mail" and "wrong role tab" so the form does not reveal who has which account.
        if (u == null || u.getRole() != expectedRole)
            throw new AuthException(expectedRole == User.Role.CITIZEN
                    ? "No citizen account found for this e-mail. Please create an account first."
                    : "No " + roleName(expectedRole) + " account found for this e-mail.");
        if (!u.isActive())
            throw new AuthException("This account has been deactivated. Please contact the administrator.");
        issueOtp(u, false);
        return u;
    }

<<<<<<< HEAD
    /** Authenticate employees/admins using their e-mail, selected role and password. */
    public User authenticateStaff(String email, String rawPassword, User.Role expectedRole) {
        String mail = email == null ? "" : email.toLowerCase().trim();
        User u = userDAO.findByEmail(mail).orElse(null);
        if (expectedRole == User.Role.CITIZEN || u == null || u.getRole() != expectedRole
                || !u.isActive() || u.getPassword() == null
                || !PasswordUtil.matches(rawPassword, u.getPassword())) {
            throw new AuthException("Invalid e-mail or password.");
        }
        u.setLastLogin(LocalDateTime.now());
        u.setFailedLoginAttempts(0);
        userDAO.update(u);
        return userDAO.findById(u.getId()).orElse(u);
    }

=======
>>>>>>> 869f933babd8a9861661ddd65235ff8ddd0a9bea
    /** Generates a fresh code, stores its hash and e-mails it. */
    public void issueOtp(User u, boolean registration) {
        LocalDateTime now = LocalDateTime.now();
        if (u.getOtpSentAt() != null && u.getOtp() != null) {
            long wait = OTP_RESEND_SECONDS - Duration.between(u.getOtpSentAt(), now).getSeconds();
            if (wait > 0) throw new AuthException("A code was just sent. Please wait " + wait + " seconds before requesting another.");
        }
        String otp = OtpUtil.generate();
        u.setOtp(PasswordUtil.hash(otp));
        u.setOtpExpiry(now.plusMinutes(OTP_MINUTES));
        u.setOtpAttempts(0);
        u.setOtpSentAt(now);
        userDAO.update(u);
        try {
            if (registration) notificationService.sendRegistrationOtp(u.getEmail(), otp);
            else notificationService.sendLoginOtp(u.getEmail(), otp);
        } catch (RuntimeException e) {
            // the code never reached the user: forget it so they can retry immediately
            u.setOtp(null); u.setOtpExpiry(null); u.setOtpSentAt(null);
            userDAO.update(u);
            logger.severe("Could not e-mail the code to " + u.getEmail() + ": " + e.getMessage());
            throw new AuthException("We could not send the verification e-mail. "
                    + "Please check the e-mail settings of the server (see README) or try again later.");
        }
    }

    /** Re-sends the code for an existing account (resend button). */
    public void resendOtp(String email, boolean registration) {
        User u = userDAO.findByEmail(email.toLowerCase().trim())
                .orElseThrow(() -> new AuthException("No account found for this e-mail."));
        if (!u.isActive()) throw new AuthException("This account has been deactivated.");
        issueOtp(u, registration);
    }

    /**
     * Checks the code. On success the code is destroyed (single use), the e-mail is marked verified and the
     * last-login time is stored.
     */
    public boolean verifyOtp(User user, String inputOtp) {
        if (user == null) return false;
        User u = userDAO.findById(user.getId()).orElse(null);       // always judge against the database copy
        if (u == null || u.getOtp() == null || u.getOtpExpiry() == null) return false;
        if (!u.isActive()) return false;
        if (LocalDateTime.now().isAfter(u.getOtpExpiry())) {
            clearOtp(u);
            return false;
        }
        if (u.getOtpAttempts() >= OTP_MAX_ATTEMPTS) {
            clearOtp(u);
            throw new AuthException("Too many incorrect attempts. Please request a new code.");
        }
        String clean = inputOtp == null ? "" : inputOtp.replaceAll("\\s", "");
        if (!PasswordUtil.matches(clean, u.getOtp())) {
            u.setOtpAttempts(u.getOtpAttempts() + 1);
            userDAO.update(u);
            return false;
        }
        clearOtp(u);
        u.setEmailVerified(true);
        u.setLastLogin(LocalDateTime.now());
        u.setFailedLoginAttempts(0);
        userDAO.update(u);
        logger.info("E-mail code verified for " + u.getEmail());
        return true;
    }

    private void clearOtp(User u) {
        u.setOtp(null);
        u.setOtpExpiry(null);
        u.setOtpAttempts(0);
        userDAO.update(u);
    }

    // ═════════════ Account administration ═════════════

<<<<<<< HEAD
    /** Creates a staff account with a BCrypt-hashed password. */
    public User createStaff(String firstName, String lastName, String email, String mobile, String rawPassword, User.Role role) {
=======
    /**
     * Creates an account for staff (employee / admin / super admin). There is no password: the person signs in
     * with an e-mailed code, so the e-mail address MUST be real.
     */
    public User createStaff(String firstName, String lastName, String email, String mobile, User.Role role) {
>>>>>>> 869f933babd8a9861661ddd65235ff8ddd0a9bea
        String mail = email == null ? "" : email.toLowerCase().trim();
        if (firstName == null || firstName.trim().isEmpty() || lastName == null || lastName.trim().isEmpty())
            throw new IllegalArgumentException("First name and last name are required.");
        if (!mail.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$"))
            throw new IllegalArgumentException("Please enter a valid e-mail address.");
<<<<<<< HEAD
        if (!PasswordUtil.isStrong(rawPassword))
            throw new IllegalArgumentException("Password must be at least 8 characters and include uppercase, lowercase and a number.");
=======
>>>>>>> 869f933babd8a9861661ddd65235ff8ddd0a9bea
        String mob = (mobile == null || mobile.trim().isEmpty()) ? null : mobile.trim();
        if (mob != null && !mob.matches("^[6-9]\\d{9}$"))
            throw new IllegalArgumentException("Enter a valid 10-digit Indian mobile number.");
        if (userDAO.existsByEmail(mail)) throw new IllegalArgumentException("A user with this e-mail already exists.");
        if (mob != null && userDAO.existsByMobile(mob)) throw new IllegalArgumentException("This mobile number is already used by another user.");

        User u = new User();
        u.setFirstName(firstName.trim());
        u.setLastName(lastName.trim());
        u.setEmail(mail);
        u.setMobile(mob);
        u.setRole(role);
<<<<<<< HEAD
        u.setPassword(PasswordUtil.hash(rawPassword));
        u.setEmailVerified(true);
=======
        u.setPassword(null);
        u.setEmailVerified(false);   // becomes true the first time the person signs in with the e-mailed code
>>>>>>> 869f933babd8a9861661ddd65235ff8ddd0a9bea
        u.setStatus(User.AccountStatus.ACTIVE);
        userDAO.save(u);
        logger.info("Account created: " + mail + " as " + role);
        return u;
    }

    public void setStatus(Long userId, User.AccountStatus status) {
        User u = userDAO.findById(userId).orElseThrow(() -> new IllegalArgumentException("User not found."));
        u.setStatus(status);
        userDAO.update(u);
    }

    public User updateProfile(Long userId, String firstName, String lastName,
                               String mobile, String ward, String language) {
        User u = userDAO.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
        if (firstName != null && !firstName.trim().isEmpty()) u.setFirstName(firstName.trim());
        if (lastName  != null && !lastName.trim().isEmpty())  u.setLastName(lastName.trim());
        if (mobile != null) {
            String m = mobile.trim();
            if (m.isEmpty()) u.setMobile(null);
            else {
                if (!m.matches("^[6-9]\\d{9}$")) throw new IllegalArgumentException("Enter a valid 10-digit Indian mobile number.");
                if (!m.equals(u.getMobile()) && userDAO.existsByMobile(m)) throw new IllegalArgumentException("This mobile number is already used by another account.");
                u.setMobile(m);
            }
        }
        if (ward != null && !ward.isEmpty()) u.setWard(ward);
        if (language != null && !language.isEmpty()) u.setPreferredLanguage(language);
        userDAO.update(u);
        return u;
    }

    public List<User> getAllCitizens(int page, int size) { return userDAO.findByRole(User.Role.CITIZEN); }
    public long countCitizens() { return userDAO.countByRole(User.Role.CITIZEN); }
    public Optional<User> findByEmail(String email) { return userDAO.findByEmail(email); }
    public Optional<User> findById(Long id) { return userDAO.findById(id); }

    private static String roleName(User.Role r) {
        switch (r) {
            case SUPER_ADMIN: return "Super Admin";
            case ADMIN:       return "Admin";
            case EMPLOYEE:    return "Employee";
            default:          return "Citizen";
        }
    }
}
