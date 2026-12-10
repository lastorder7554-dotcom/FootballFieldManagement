package com.football.service;

import com.football.constant.RoleConstants;
import com.football.dao.RoleDAO;
import com.football.dao.UserDAO;
import com.football.dao.UserDAO.UserAuthRecord;
import com.football.model.AuthUser;
import com.football.model.Role;
import com.football.model.User;
import com.football.util.PasswordUtil;
import com.football.util.ValidationUtil;
import java.sql.SQLException;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Tầng nghiệp vụ xử lý Đăng ký khách hàng, Đăng nhập xác thực BCrypt và kiểm tra trạng thái tài khoản.
 * Không xử lý chuyển hướng HTTP bên trong Service và không trả stack trace/lỗi SQL ra giao diện.
 */
public class AuthService {

    public static final String GENERIC_LOGIN_ERROR = "Tên đăng nhập hoặc mật khẩu không chính xác.";

    /**
     * Chuỗi BCrypt mẫu hợp lệ dùng để cân bằng thời gian xử lý khi username không tồn tại.
     */
    private static final String DUMMY_BCRYPT_HASH =
            "$2a$10$fHO54iId/FJ2VW6oOSPzTO2FMabM5GJprKX7rnWQ9RjY1Ao9GKXMG";

    // Giới hạn tần suất đăng nhập thất bại theo cặp (IP + username) trong bộ nhớ ứng dụng,
    // tránh khóa cứng tài khoản trong CSDL gây từ chối dịch vụ (DoS) cho người dùng thật.
    private static final int MAX_FAILED_ATTEMPTS = 6;
    private static final long ATTEMPT_WINDOW_MS = 5 * 60 * 1000L;
    private static final long COOLDOWN_MS = 60 * 1000L;
    private static final ConcurrentHashMap<String, LoginAttemptState> LOGIN_ATTEMPTS = new ConcurrentHashMap<>();

    private final UserDAO userDAO;
    private final RoleDAO roleDAO;

    public AuthService() {
        this.userDAO = new UserDAO();
        this.roleDAO = new RoleDAO();
    }

    /**
     * Kết quả trả về của nghiệp vụ đăng ký tài khoản khách hàng.
     */
    public static class RegistrationResult {

        private final boolean success;
        private final String generalError;
        private final Map<String, String> fieldErrors;

        private RegistrationResult(boolean success, String generalError, Map<String, String> fieldErrors) {
            this.success = success;
            this.generalError = generalError;
            this.fieldErrors = fieldErrors != null
                    ? Collections.unmodifiableMap(fieldErrors)
                    : Collections.emptyMap();
        }

        public static RegistrationResult ok() {
            return new RegistrationResult(true, null, Collections.emptyMap());
        }

        public static RegistrationResult invalidFields(Map<String, String> errors) {
            return new RegistrationResult(false, "Vui lòng kiểm tra lại các thông tin đăng ký chưa hợp lệ.", errors);
        }

        public static RegistrationResult systemFailure(String message) {
            return new RegistrationResult(false, message, Collections.emptyMap());
        }

        public boolean isSuccess() {
            return success;
        }

        public String getGeneralError() {
            return generalError;
        }

        public Map<String, String> getFieldErrors() {
            return fieldErrors;
        }
    }

    /**
     * Kết quả trả về của nghiệp vụ đăng nhập.
     */
    public static class LoginResult {

        private final boolean success;
        private final AuthUser authUser;
        private final String errorMessage;

        private LoginResult(boolean success, AuthUser authUser, String errorMessage) {
            this.success = success;
            this.authUser = authUser;
            this.errorMessage = errorMessage;
        }

        public static LoginResult ok(AuthUser authUser) {
            return new LoginResult(true, authUser, null);
        }

        public static LoginResult fail(String errorMessage) {
            return new LoginResult(false, null, errorMessage);
        }

        public boolean isSuccess() {
            return success;
        }

        public AuthUser getAuthUser() {
            return authUser;
        }

        public String getErrorMessage() {
            return errorMessage;
        }
    }

    /**
     * 13.1. Nghiệp vụ đăng ký tài khoản khách hàng (luôn gán vai trò CUSTOMER từ bảng roles).
     */
    public RegistrationResult registerCustomer(String fullName, String username,
                                               String email, String phone,
                                               String password, String confirmPassword) {
        String normFullName = ValidationUtil.normalizeFullName(fullName);
        String normUsername = ValidationUtil.normalizeUsername(username);
        String normEmail = ValidationUtil.normalizeEmail(email);
        String normPhone = ValidationUtil.normalizePhone(phone);

        Map<String, String> fieldErrors = new LinkedHashMap<>();

        String fullNameErr = ValidationUtil.getFullNameError(fullName);
        if (fullNameErr != null) {
            fieldErrors.put("fullName", fullNameErr);
        }

        // Kiểm tra trên chuỗi gốc trước khi trim để bắt lỗi chứa khoảng trắng
        String usernameErr = ValidationUtil.getUsernameError(username != null ? username.trim() : null);
        if (username != null && !username.equals(username.trim())) {
            usernameErr = "Tên đăng nhập không được chứa khoảng trắng ở đầu hoặc cuối.";
        }
        if (usernameErr != null) {
            fieldErrors.put("username", usernameErr);
        }

        String emailErr = ValidationUtil.getEmailError(email);
        if (emailErr != null) {
            fieldErrors.put("email", emailErr);
        }

        String phoneErr = ValidationUtil.getPhoneError(phone);
        if (phoneErr != null) {
            fieldErrors.put("phone", phoneErr);
        }

        String passwordErr = ValidationUtil.getPasswordError(password, normUsername);
        if (passwordErr != null) {
            fieldErrors.put("password", passwordErr);
        }

        String confirmErr = ValidationUtil.getConfirmPasswordError(password, confirmPassword);
        if (confirmErr != null) {
            fieldErrors.put("confirmPassword", confirmErr);
        }

        if (!fieldErrors.isEmpty()) {
            return RegistrationResult.invalidFields(fieldErrors);
        }

        try {
            // Kiểm tra trùng lặp username và email
            if (userDAO.existsByUsername(normUsername)) {
                fieldErrors.put("username", "Tên đăng nhập này đã tồn tại. Vui lòng chọn tên đăng nhập khác.");
            }
            if (userDAO.existsByEmail(normEmail)) {
                fieldErrors.put("email", "Địa chỉ email này đã được đăng ký cho một tài khoản khác.");
            }
            if (!fieldErrors.isEmpty()) {
                return RegistrationResult.invalidFields(fieldErrors);
            }

            // Tìm vai trò CUSTOMER từ bảng roles (không viết cứng role_id)
            Role customerRole = roleDAO.findByCode(RoleConstants.CUSTOMER);
            if (customerRole == null) {
                return RegistrationResult.systemFailure(
                        "Hệ thống chưa được cấu hình vai trò Khách hàng. Vui lòng liên hệ quản trị viên.");
            }

            // Băm mật khẩu bằng BCrypt
            String passwordHash = PasswordUtil.hashPassword(password);

            User newUser = new User();
            newUser.setRoleId(customerRole.getId());
            newUser.setUsername(normUsername);
            newUser.setPasswordHash(passwordHash);
            newUser.setFullName(normFullName);
            newUser.setEmail(normEmail);
            newUser.setPhone(normPhone);
            newUser.setStatus("ACTIVE");

            userDAO.insertCustomer(newUser);
            return RegistrationResult.ok();

        } catch (SQLException e) {
            // Xử lý an toàn lỗi vi phạm ràng buộc UNIQUE khi có hai yêu cầu đăng ký đồng thời
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                String dbMsg = e.getMessage() != null ? e.getMessage().toLowerCase(Locale.ROOT) : "";
                if (dbMsg.contains("uk_users_username") || dbMsg.contains("username")) {
                    fieldErrors.put("username", "Tên đăng nhập này vừa được đăng ký. Vui lòng chọn tên khác.");
                } else if (dbMsg.contains("uk_users_email") || dbMsg.contains("email")) {
                    fieldErrors.put("email", "Địa chỉ email này vừa được đăng ký. Vui lòng sử dụng email khác.");
                } else {
                    try {
                        if (userDAO.existsByUsername(normUsername)) {
                            fieldErrors.put("username", "Tên đăng nhập này đã tồn tại.");
                        }
                        if (userDAO.existsByEmail(normEmail)) {
                            fieldErrors.put("email", "Địa chỉ email này đã được đăng ký.");
                        }
                    } catch (SQLException ignored) {
                        // Bỏ qua lỗi phụ khi kiểm tra lại
                    }
                }
                if (!fieldErrors.isEmpty()) {
                    return RegistrationResult.invalidFields(fieldErrors);
                }
                return RegistrationResult.systemFailure("Tên đăng nhập hoặc email đã tồn tại trong hệ thống.");
            }
            return RegistrationResult.systemFailure(
                    "Không thể hoàn tất đăng ký tài khoản do lỗi kết nối cơ sở dữ liệu. Vui lòng thử lại sau.");
        }
    }

    /**
     * 13.2. Nghiệp vụ đăng nhập xác thực người dùng bằng BCrypt và kiểm tra trạng thái tài khoản.
     */
    public LoginResult login(String username, String password, String clientIp) {
        String normUsername = ValidationUtil.normalizeUsername(username);
        if (ValidationUtil.isNullOrBlank(normUsername) || password == null || password.isEmpty()) {
            return LoginResult.fail("Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.");
        }

        String throttleKey = buildThrottleKey(clientIp, normUsername);
        if (isTemporarilyThrottled(throttleKey)) {
            return LoginResult.fail(
                    "Bạn đã nhập sai quá nhiều lần liên tiếp. Vui lòng đợi 1 phút trước khi thử lại.");
        }

        try {
            UserAuthRecord record = userDAO.findForAuthenticationByUsername(normUsername);
            if (record == null) {
                // Vẫn chạy BCrypt trên chuỗi mẫu để hạn chế suy đoán tài khoản qua thời gian phản hồi
                PasswordUtil.verifyPassword(password, DUMMY_BCRYPT_HASH);
                recordFailedAttempt(throttleKey);
                return LoginResult.fail(GENERIC_LOGIN_ERROR);
            }

            boolean passwordMatched = PasswordUtil.verifyPassword(password, record.getPasswordHash());
            if (!passwordMatched) {
                recordFailedAttempt(throttleKey);
                return LoginResult.fail(GENERIC_LOGIN_ERROR);
            }

            // Chỉ kiểm tra và thông báo trạng thái bị khóa / ngừng hoạt động SAU KHI đã xác minh đúng mật khẩu
            clearFailedAttempts(throttleKey);

            String status = record.getStatus();
            if ("LOCKED".equalsIgnoreCase(status)) {
                return LoginResult.fail(
                        "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên để được hỗ trợ.");
            }
            if ("INACTIVE".equalsIgnoreCase(status)) {
                return LoginResult.fail(
                        "Tài khoản của bạn hiện đang ngừng hoạt động. Vui lòng liên hệ quản trị viên.");
            }
            if (!"ACTIVE".equalsIgnoreCase(status)) {
                return LoginResult.fail("Tài khoản hiện không đủ điều kiện đăng nhập.");
            }
            if (!RoleConstants.isValidRole(record.getRoleCode())) {
                return LoginResult.fail("Vai trò tài khoản không hợp lệ. Vui lòng liên hệ quản trị viên.");
            }

            return LoginResult.ok(record.toAuthUser());

        } catch (SQLException e) {
            return LoginResult.fail(
                    "Hệ thống tạm thời không thể kết nối cơ sở dữ liệu để xác thực. Vui lòng thử lại sau.");
        }
    }

    /**
     * Xác minh tài khoản trong phiên hiện tại vẫn tồn tại và còn ACTIVE trong cơ sở dữ liệu.
     *
     * @return AuthUser mới nhất từ CSDL nếu hợp lệ và ACTIVE, ngược lại trả về null
     */
    public AuthUser verifyActiveSessionUser(Integer userId) throws SQLException {
        if (userId == null || userId <= 0) {
            return null;
        }
        return userDAO.findActiveAuthUserById(userId);
    }

    private String buildThrottleKey(String clientIp, String username) {
        String ipPart = (clientIp != null && !clientIp.isBlank()) ? clientIp.trim() : "unknown";
        return ipPart + "|" + username.toLowerCase(Locale.ROOT);
    }

    private boolean isTemporarilyThrottled(String key) {
        LoginAttemptState state = LOGIN_ATTEMPTS.get(key);
        if (state == null) {
            return false;
        }
        long now = System.currentTimeMillis();
        synchronized (state) {
            if (state.blockedUntilMs > now) {
                return true;
            }
            if (now - state.windowStartMs > ATTEMPT_WINDOW_MS) {
                LOGIN_ATTEMPTS.remove(key, state);
            }
            return false;
        }
    }

    private void recordFailedAttempt(String key) {
        long now = System.currentTimeMillis();
        LOGIN_ATTEMPTS.compute(key, (k, existing) -> {
            if (existing == null || (now - existing.windowStartMs > ATTEMPT_WINDOW_MS && existing.blockedUntilMs <= now)) {
                return new LoginAttemptState(1, now, 0L);
            }
            synchronized (existing) {
                existing.count++;
                if (existing.count >= MAX_FAILED_ATTEMPTS) {
                    existing.blockedUntilMs = now + COOLDOWN_MS;
                    existing.count = 0;
                    existing.windowStartMs = now;
                }
                return existing;
            }
        });
    }

    private void clearFailedAttempts(String key) {
        LOGIN_ATTEMPTS.remove(key);
    }

    private static final class LoginAttemptState {
        private int count;
        private long windowStartMs;
        private long blockedUntilMs;

        private LoginAttemptState(int count, long windowStartMs, long blockedUntilMs) {
            this.count = count;
            this.windowStartMs = windowStartMs;
            this.blockedUntilMs = blockedUntilMs;
        }
    }
}
