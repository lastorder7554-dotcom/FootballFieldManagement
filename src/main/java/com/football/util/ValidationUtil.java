package com.football.util;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.regex.Pattern;

/**
 * Tiện ích chuẩn hóa và kiểm tra dữ liệu đầu vào phía Server cho đăng nhập, đăng ký.
 */
public final class ValidationUtil {

    private static final Pattern USERNAME_PATTERN = Pattern.compile("^[A-Za-z0-9_]{4,30}$");
    private static final Pattern FULL_NAME_PATTERN = Pattern.compile("^[\\p{L}][\\p{L}\\s.'\\-]{1,99}$");
    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^0[235789][0-9]{8,9}$");

    public static final int MAX_EMAIL_LENGTH = 100;
    public static final int MIN_PASSWORD_LENGTH = 8;

    private ValidationUtil() {
    }

    public static boolean isNullOrBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    /**
     * Chuẩn hóa họ tên: loại bỏ khoảng trắng thừa ở đầu, cuối và gộp khoảng trắng lặp ở giữa.
     */
    public static String normalizeFullName(String fullName) {
        if (fullName == null) {
            return null;
        }
        return fullName.trim().replaceAll("\\s+", " ");
    }

    /**
     * Chuẩn hóa tên đăng nhập: loại bỏ khoảng trắng hai đầu (nếu có khoảng trắng bên trong sẽ bị từ chối khi validate).
     */
    public static String normalizeUsername(String username) {
        if (username == null) {
            return null;
        }
        return username.trim();
    }

    /**
     * Chuẩn hóa email: loại bỏ khoảng trắng hai đầu và chuyển về chữ thường để kiểm tra trùng lặp chính xác.
     */
    public static String normalizeEmail(String email) {
        if (email == null) {
            return null;
        }
        return email.trim().toLowerCase(Locale.ROOT);
    }

    /**
     * Chuẩn hóa số điện thoại: loại bỏ khoảng trắng hai đầu và lưu dưới dạng String.
     */
    public static String normalizePhone(String phone) {
        if (phone == null) {
            return null;
        }
        return phone.trim();
    }

    public static boolean isValidUsername(String username) {
        return getUsernameError(username) == null;
    }

    public static String getUsernameError(String username) {
        if (isNullOrBlank(username)) {
            return "Tên đăng nhập không được để trống.";
        }
        if (!username.equals(username.trim()) || username.contains(" ")) {
            return "Tên đăng nhập không được chứa khoảng trắng.";
        }
        if (username.length() < 4 || username.length() > 30) {
            return "Tên đăng nhập phải từ 4 đến 30 ký tự.";
        }
        if (!USERNAME_PATTERN.matcher(username).matches()) {
            return "Tên đăng nhập chỉ được gồm chữ cái không dấu (A-Z, a-z), chữ số (0-9) và dấu gạch dưới (_).";
        }
        return null;
    }

    public static boolean isValidFullName(String fullName) {
        return getFullNameError(fullName) == null;
    }

    public static String getFullNameError(String fullName) {
        String normalized = normalizeFullName(fullName);
        if (isNullOrBlank(normalized)) {
            return "Họ và tên không được để trống.";
        }
        if (normalized.length() < 2 || normalized.length() > 100) {
            return "Họ và tên phải có độ dài từ 2 đến 100 ký tự.";
        }
        if (!FULL_NAME_PATTERN.matcher(normalized).matches()) {
            return "Họ và tên chỉ được chứa chữ cái tiếng Việt/tiếng Anh và khoảng trắng hợp lệ.";
        }
        return null;
    }

    public static boolean isValidEmail(String email) {
        return getEmailError(email) == null;
    }

    public static String getEmailError(String email) {
        String normalized = normalizeEmail(email);
        if (isNullOrBlank(normalized)) {
            return "Địa chỉ email không được để trống.";
        }
        if (normalized.length() > MAX_EMAIL_LENGTH) {
            return "Địa chỉ email không được vượt quá 100 ký tự.";
        }
        if (!EMAIL_PATTERN.matcher(normalized).matches()) {
            return "Địa chỉ email không đúng định dạng (ví dụ: tenban@example.com).";
        }
        return null;
    }

    public static boolean isValidPhone(String phone) {
        return getPhoneError(phone) == null;
    }

    public static String getPhoneError(String phone) {
        String normalized = normalizePhone(phone);
        if (isNullOrBlank(normalized)) {
            return "Số điện thoại không được để trống.";
        }
        if (!PHONE_PATTERN.matcher(normalized).matches()) {
            return "Số điện thoại không hợp lệ (gồm 10–11 chữ số bắt đầu bằng 02, 03, 05, 07, 08 hoặc 09).";
        }
        return null;
    }

    /**
     * Kiểm tra mật khẩu đăng ký mới (tuyệt đối không trim mật khẩu).
     */
    public static boolean isValidPassword(String password, String username) {
        return getPasswordError(password, username) == null;
    }

    public static String getPasswordError(String password, String username) {
        if (password == null || password.isEmpty()) {
            return "Mật khẩu không được để trống.";
        }
        if (password.length() < MIN_PASSWORD_LENGTH) {
            return "Mật khẩu phải có tối thiểu 8 ký tự.";
        }
        if (password.getBytes(StandardCharsets.UTF_8).length > PasswordUtil.MAX_BCRYPT_PASSWORD_BYTES) {
            return "Mật khẩu vượt quá giới hạn tối đa 72 byte UTF-8.";
        }
        if (username != null && !username.trim().isEmpty()
                && password.equalsIgnoreCase(username.trim())) {
            return "Mật khẩu không được trùng với tên đăng nhập.";
        }
        return null;
    }

    public static boolean isConfirmPasswordMatch(String password, String confirmPassword) {
        return getConfirmPasswordError(password, confirmPassword) == null;
    }

    public static String getConfirmPasswordError(String password, String confirmPassword) {
        if (confirmPassword == null || confirmPassword.isEmpty()) {
            return "Vui lòng nhập mật khẩu xác nhận.";
        }
        if (password == null || !password.equals(confirmPassword)) {
            return "Mật khẩu xác nhận không khớp với mật khẩu đã nhập.";
        }
        return null;
    }
}
