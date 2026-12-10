package com.football.util;

import com.football.constant.PermissionConstants;
import com.football.constant.RoleConstants;
import com.football.model.AuthUser;
import com.football.service.PermissionService;
import javax.servlet.http.HttpServletRequest;

/**
 * Tiện ích kiểm tra vai trò, quyền nghiệp vụ và quyền sở hữu tài nguyên trong Servlet / Service.
 */
public final class PermissionUtil {

    private static final PermissionService PERMISSION_SERVICE = new PermissionService();

    private PermissionUtil() {
    }

    public static AuthUser getCurrentUser(HttpServletRequest request) {
        return SessionUtil.getCurrentUser(request);
    }

    public static boolean hasRole(HttpServletRequest request, String roleCode) {
        String normalizedRole = RoleConstants.normalizeRole(roleCode);
        if (normalizedRole == null) {
            return false;
        }
        return SessionUtil.hasRole(request, normalizedRole);
    }

    public static boolean hasPermission(HttpServletRequest request, String permission) {
        AuthUser currentUser = getCurrentUser(request);
        return PERMISSION_SERVICE.hasPermission(currentUser, permission);
    }

    public static boolean hasAnyPermission(HttpServletRequest request, String... permissions) {
        AuthUser currentUser = getCurrentUser(request);
        return PERMISSION_SERVICE.hasAnyPermission(currentUser, permissions);
    }

    public static boolean hasAllPermissions(HttpServletRequest request, String... permissions) {
        AuthUser currentUser = getCurrentUser(request);
        return PERMISSION_SERVICE.hasAllPermissions(currentUser, permissions);
    }

    public static boolean isAdmin(HttpServletRequest request) {
        return hasRole(request, RoleConstants.ADMIN);
    }

    public static boolean isStaff(HttpServletRequest request) {
        return hasRole(request, RoleConstants.STAFF);
    }

    public static boolean isCustomer(HttpServletRequest request) {
        return hasRole(request, RoleConstants.CUSTOMER);
    }

    /**
     * Kiểm tra người dùng hiện tại có phải chủ sở hữu thực sự của bản ghi dữ liệu hay không.
     * Lưu ý: resourceOwnerUserId bắt buộc phải được truy vấn từ CSDL, tuyệt đối không lấy từ tham số Client.
     */
    public static boolean isResourceOwner(AuthUser currentUser, Integer resourceOwnerUserId) {
        if (currentUser == null || currentUser.getId() == null || resourceOwnerUserId == null) {
            return false;
        }
        return currentUser.getId().equals(resourceOwnerUserId);
    }

    public static boolean isResourceOwner(HttpServletRequest request, Integer resourceOwnerUserId) {
        return isResourceOwner(getCurrentUser(request), resourceOwnerUserId);
    }

    /**
     * Kiểm tra quyền xem chi tiết một đơn đặt sân dựa trên customer_id thực tế của đơn trong CSDL.
     */
    public static boolean canViewBooking(HttpServletRequest request, Integer bookingOwnerIdFromDb) {
        if (hasPermission(request, PermissionConstants.BOOKING_VIEW_ALL)) {
            return true;
        }
        return hasPermission(request, PermissionConstants.BOOKING_VIEW_OWN)
                && isResourceOwner(request, bookingOwnerIdFromDb);
    }

    /**
     * Kiểm tra quyền hủy đơn đặt sân dựa trên customer_id thực tế của đơn trong CSDL.
     */
    public static boolean canCancelBooking(HttpServletRequest request, Integer bookingOwnerIdFromDb) {
        if (hasPermission(request, PermissionConstants.BOOKING_CANCEL_ALL)) {
            return true;
        }
        return hasPermission(request, PermissionConstants.BOOKING_CANCEL_OWN)
                && isResourceOwner(request, bookingOwnerIdFromDb);
    }

    /**
     * Kiểm tra quyền chỉnh sửa hồ sơ cá nhân của chính tài khoản đang đăng nhập.
     */
    public static boolean canUpdateOwnProfile(HttpServletRequest request, Integer targetUserIdFromDb) {
        return hasPermission(request, PermissionConstants.PROFILE_UPDATE)
                && isResourceOwner(request, targetUserIdFromDb);
    }
}
