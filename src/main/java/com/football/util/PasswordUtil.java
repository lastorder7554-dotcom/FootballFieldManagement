package com.football.util;

import java.nio.charset.StandardCharsets;
import org.mindrot.jbcrypt.BCrypt;

/**
 * Tiện ích băm và xác minh mật khẩu bằng thuật toán BCrypt.
 * Không ghi mật khẩu hoặc chuỗi hash ra Console, kiểm tra chặt giới hạn 72 byte UTF-8.
 */
public final class PasswordUtil {

    private static final int WORK_FACTOR = 12;
    public static final int MAX_BCRYPT_PASSWORD_BYTES = 72;

    private PasswordUtil() {
    }

    /**
     * Băm mật khẩu văn bản thuần bằng BCrypt với salt ngẫu nhiên (work factor = 12).
     *
     * @param password mật khẩu gốc (không tự động trim)
     * @return chuỗi BCrypt hash dài 60 ký tự
     * @throws IllegalArgumentException nếu mật khẩu rỗng hoặc vượt quá 72 byte UTF-8
     */
    public static String hashPassword(String password) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("Mật khẩu không được để trống.");
        }
        int utf8ByteLength = password.getBytes(StandardCharsets.UTF_8).length;
        if (utf8ByteLength > MAX_BCRYPT_PASSWORD_BYTES) {
            throw new IllegalArgumentException("Mật khẩu không được vượt quá 72 byte theo mã hóa UTF-8.");
        }
        return BCrypt.hashpw(password, BCrypt.gensalt(WORK_FACTOR));
    }

    /**
     * Kiểm tra mật khẩu người dùng nhập vào có khớp với chuỗi BCrypt hash trong CSDL hay không.
     *
     * @param password     mật khẩu người dùng nhập
     * @param passwordHash chuỗi hash BCrypt lưu trong cơ sở dữ liệu
     * @return true nếu khớp hợp lệ, ngược lại trả về false
     */
    public static boolean verifyPassword(String password, String passwordHash) {
        if (password == null || password.isEmpty() || passwordHash == null || passwordHash.isBlank()) {
            return false;
        }
        // Không âm thầm cắt ngắn mật khẩu vượt quá 72 byte UTF-8
        if (password.getBytes(StandardCharsets.UTF_8).length > MAX_BCRYPT_PASSWORD_BYTES) {
            return false;
        }

        String normalizedHash = passwordHash.trim();
        if (normalizedHash.length() != 60) {
            return false;
        }

        // Hỗ trợ tương thích chuẩn $2y$ / $2b$ sang $2a$ cho thư viện jBCrypt 0.4
        if (normalizedHash.startsWith("$2y$") || normalizedHash.startsWith("$2b$")) {
            normalizedHash = "$2a$" + normalizedHash.substring(4);
        } else if (!normalizedHash.startsWith("$2a$")) {
            return false;
        }

        try {
            return BCrypt.checkpw(password, normalizedHash);
        } catch (RuntimeException e) {
            // Bắt an toàn mọi ngoại lệ định dạng hash không hợp lệ, không lộ hash
            return false;
        }
    }
}
