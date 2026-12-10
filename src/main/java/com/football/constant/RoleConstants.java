package com.football.constant;

import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.Set;

/**
 * Hằng số mã vai trò người dùng trong hệ thống (khớp cột code của bảng roles).
 * Tuyệt đối không viết cứng role_id trong mã nguồn và không nhận vai trò từ Client.
 */
public final class RoleConstants {

    public static final String ADMIN = "ADMIN";
    public static final String STAFF = "STAFF";
    public static final String CUSTOMER = "CUSTOMER";

    public static final Set<String> VALID_ROLES;

    static {
        Set<String> roles = new LinkedHashSet<>();
        roles.add(ADMIN);
        roles.add(STAFF);
        roles.add(CUSTOMER);
        VALID_ROLES = Collections.unmodifiableSet(roles);
    }

    private RoleConstants() {
    }

    /**
     * Kiểm tra mã vai trò có nằm trong 3 vai trò hợp lệ của hệ thống hay không.
     */
    public static boolean isValidRole(String roleCode) {
        if (roleCode == null || roleCode.isBlank()) {
            return false;
        }
        return VALID_ROLES.contains(roleCode.trim().toUpperCase(Locale.ROOT));
    }

    /**
     * Chuẩn hóa mã vai trò hợp lệ về chữ in hoa; trả về null nếu không hợp lệ.
     */
    public static String normalizeRole(String roleCode) {
        if (!isValidRole(roleCode)) {
            return null;
        }
        return roleCode.trim().toUpperCase(Locale.ROOT);
    }
}
