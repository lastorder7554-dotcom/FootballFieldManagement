package com.football.util;

import com.football.config.SecurityConfig;
import com.football.constant.RoleConstants;
import com.football.model.AuthUser;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Tiện ích quản lý phiên đăng nhập an toàn bằng HttpSession.
 * Lưu thông tin xác thực tại thuộc tính "authUser", đổi Session ID khi đăng nhập chống Session Fixation,
 * và tự động hết hạn sau 30 phút không hoạt động.
 */
public final class SessionUtil {

    public static final String AUTH_USER_KEY = "authUser";
    public static final int SESSION_TIMEOUT_SECONDS = 30 * 60;

    private SessionUtil() {
    }

    /**
     * Lấy người dùng đang đăng nhập từ Session hiện tại.
     * Không tạo mới HttpSession nếu người dùng chưa có phiên làm việc.
     */
    public static AuthUser getCurrentUser(HttpServletRequest request) {
        if (request == null) {
            return null;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        Object attr = session.getAttribute(AUTH_USER_KEY);
        if (attr instanceof AuthUser) {
            return (AuthUser) attr;
        }
        return null;
    }

    public static boolean isLoggedIn(HttpServletRequest request) {
        return getCurrentUser(request) != null;
    }

    public static boolean hasRole(HttpServletRequest request, String roleCode) {
        if (roleCode == null || roleCode.isBlank()) {
            return false;
        }
        AuthUser currentUser = getCurrentUser(request);
        return currentUser != null && roleCode.equalsIgnoreCase(currentUser.getRoleCode());
    }

    /**
     * Thiết lập phiên đăng nhập an toàn:
     * 1. Đổi Session ID (request.changeSessionId()) chống tấn công Session Fixation.
     * 2. Đặt thời gian chờ không hoạt động 30 phút.
     * 3. Lưu đối tượng AuthUser (không chứa passwordHash).
     * 4. Xoay vòng CSRF token mới cho phiên đã xác thực.
     */
    public static void login(HttpServletRequest request, AuthUser user) {
        if (request == null || user == null) {
            throw new IllegalArgumentException("Request và AuthUser không được phép null khi đăng nhập.");
        }
        HttpSession session = request.getSession(true);
        request.changeSessionId();
        session.setMaxInactiveInterval(SESSION_TIMEOUT_SECONDS);
        session.setAttribute(AUTH_USER_KEY, user);
        CsrfUtil.rotateToken(session);
    }

    /**
     * Đăng xuất: xóa thuộc tính xác thực và hủy hoàn toàn HttpSession hiện tại.
     */
    public static void logout(HttpServletRequest request) {
        if (request == null) {
            return;
        }
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.removeAttribute(AUTH_USER_KEY);
            session.invalidate();
        }
    }

    /**
     * Trả về đường dẫn điều hướng mặc định (không kèm contextPath) tương ứng với vai trò người dùng.
     */
    public static String getTargetUrlByRole(String roleCode) {
        String normalizedRole = RoleConstants.normalizeRole(roleCode);
        if (RoleConstants.ADMIN.equals(normalizedRole)) {
            return SecurityConfig.sanitizeInternalPath("/admin/dashboard", "/home");
        }
        if (RoleConstants.STAFF.equals(normalizedRole)) {
            return SecurityConfig.sanitizeInternalPath("/staff/dashboard", "/home");
        }
        return "/home";
    }
}
