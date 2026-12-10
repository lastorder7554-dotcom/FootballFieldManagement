package com.football.config;

import com.football.constant.RoleConstants;

/**
 * Cấu hình bảo mật tập trung định nghĩa phân vùng URL và kiểm tra đường dẫn chuyển hướng an toàn.
 */
public final class SecurityConfig {

    public static final String ADMIN_PREFIX = "/admin";
    public static final String STAFF_PREFIX = "/staff";
    public static final String CUSTOMER_PREFIX = "/customer";
    public static final String BOOKING_PREFIX = "/booking";
    public static final String PROFILE_PATH = "/profile";
    public static final String CHANGE_PASSWORD_PATH = "/change-password";

    private SecurityConfig() {
    }

    /**
     * Kiểm tra đường dẫn nội bộ (đã bỏ contextPath) có thuộc phân vùng của một vai trò cụ thể hay không.
     *
     * @param relativePath đường dẫn tương đối bắt đầu bằng '/'
     * @param roleCode     mã vai trò hiện tại từ CSDL
     * @return true nếu vai trò được phép đi vào phân vùng URL này, ngược lại false (mặc định từ chối)
     */
    public static boolean isAuthorizedForPath(String relativePath, String roleCode) {
        String normalizedRole = RoleConstants.normalizeRole(roleCode);
        if (normalizedRole == null || relativePath == null) {
            return false;
        }

        // 1. Phân vùng riêng của Quản trị viên (/admin, /admin/*) -> Chỉ ADMIN
        if (matchesZone(relativePath, ADMIN_PREFIX)) {
            return RoleConstants.ADMIN.equals(normalizedRole);
        }

        // 2. Phân vùng riêng của Nhân viên (/staff, /staff/*) -> Chỉ STAFF (TC09: ADMIN vào /staff/* nhận 403)
        if (matchesZone(relativePath, STAFF_PREFIX)) {
            return RoleConstants.STAFF.equals(normalizedRole);
        }

        // 3. Phân vùng tài khoản Khách hàng (/customer, /customer/*) -> Chỉ CUSTOMER
        if (matchesZone(relativePath, CUSTOMER_PREFIX)) {
            return RoleConstants.CUSTOMER.equals(normalizedRole);
        }

        // 4. Luồng đặt sân yêu cầu đăng nhập (/booking, /booking/*) -> CUSTOMER hoặc STAFF/ADMIN có quyền tạo đơn
        if (matchesZone(relativePath, BOOKING_PREFIX)) {
            return RoleConstants.CUSTOMER.equals(normalizedRole)
                    || RoleConstants.STAFF.equals(normalizedRole)
                    || RoleConstants.ADMIN.equals(normalizedRole);
        }

        // 5. Hồ sơ cá nhân & Đổi mật khẩu (/profile, /profile/*, /change-password) -> Mọi tài khoản hợp lệ đã đăng nhập
        if (matchesZone(relativePath, PROFILE_PATH) || CHANGE_PASSWORD_PATH.equals(relativePath)) {
            return true;
        }

        // Mặc định từ chối nếu một đường dẫn lạ được ánh xạ vào AuthorizationFilter mà chưa khai báo quy tắc
        return false;
    }

    /**
     * Đảm bảo đường dẫn chuyển hướng chỉ nằm trong nội bộ ứng dụng, chống lỗi Open Redirect.
     */
    public static String sanitizeInternalPath(String candidatePath, String fallbackPath) {
        if (candidatePath == null || candidatePath.isBlank()) {
            return fallbackPath;
        }
        String trimmed = candidatePath.trim();
        // Chặn tuyệt đối URL tuyệt đối (http://, https://), protocol-relative (//), backslash (\) hoặc CRLF
        if (!trimmed.startsWith("/")
                || trimmed.startsWith("//")
                || trimmed.contains("\\")
                || trimmed.contains("://")
                || trimmed.contains("\r")
                || trimmed.contains("\n")) {
            return fallbackPath;
        }
        return trimmed;
    }

    private static boolean matchesZone(String path, String prefix) {
        return prefix.equals(path) || path.startsWith(prefix + "/");
    }
}
