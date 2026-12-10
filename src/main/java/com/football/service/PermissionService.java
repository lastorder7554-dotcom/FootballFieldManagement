package com.football.service;

import com.football.constant.PermissionConstants;
import com.football.constant.RoleConstants;
import com.football.model.AuthUser;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.Set;

/**
 * Dịch vụ quản lý ma trận phân quyền theo vai trò (RBAC).
 * Mọi tập quyền được đóng băng bất biến (unmodifiable), mặc định từ chối (deny-by-default)
 * đối với vai trò hoặc quyền không xác định.
 */
public class PermissionService {

    private static final Map<String, Set<String>> ROLE_PERMISSIONS_MAP = buildRolePermissionsMap();

    private static Map<String, Set<String>> buildRolePermissionsMap() {
        Map<String, Set<String>> map = new HashMap<>();

        // 1. ADMIN: Có toàn bộ quyền nghiệp vụ đã định nghĩa trong hệ thống
        map.put(RoleConstants.ADMIN, PermissionConstants.ALL_PERMISSIONS);

        // 2. STAFF: Chỉ có quyền vận hành sân, xử lý đơn, tra cứu/cập nhật khách hàng, thanh toán và hồ sơ cá nhân
        Set<String> staffPerms = new LinkedHashSet<>();
        staffPerms.add(PermissionConstants.FIELD_VIEW);
        staffPerms.add(PermissionConstants.TIME_SLOT_VIEW);
        staffPerms.add(PermissionConstants.PRICE_VIEW);
        staffPerms.add(PermissionConstants.BOOKING_CREATE);
        staffPerms.add(PermissionConstants.BOOKING_VIEW_ALL);
        staffPerms.add(PermissionConstants.BOOKING_CONFIRM);
        staffPerms.add(PermissionConstants.BOOKING_CANCEL_ALL);
        staffPerms.add(PermissionConstants.BOOKING_UPDATE_STATUS);
        staffPerms.add(PermissionConstants.CUSTOMER_VIEW);
        staffPerms.add(PermissionConstants.CUSTOMER_UPDATE);
        staffPerms.add(PermissionConstants.PAYMENT_VIEW_ALL);
        staffPerms.add(PermissionConstants.PAYMENT_PROCESS);
        staffPerms.add(PermissionConstants.PROFILE_VIEW);
        staffPerms.add(PermissionConstants.PROFILE_UPDATE);
        staffPerms.add(PermissionConstants.PASSWORD_CHANGE);
        map.put(RoleConstants.STAFF, Collections.unmodifiableSet(staffPerms));

        // 3. CUSTOMER: Quyền xem sân/giá/khung giờ, đặt sân, quản lý đơn của chính mình và hồ sơ cá nhân
        Set<String> customerPerms = new LinkedHashSet<>();
        customerPerms.add(PermissionConstants.FIELD_VIEW);
        customerPerms.add(PermissionConstants.TIME_SLOT_VIEW);
        customerPerms.add(PermissionConstants.PRICE_VIEW);
        customerPerms.add(PermissionConstants.BOOKING_CREATE);
        customerPerms.add(PermissionConstants.BOOKING_VIEW_OWN);
        customerPerms.add(PermissionConstants.BOOKING_CANCEL_OWN);
        customerPerms.add(PermissionConstants.PAYMENT_VIEW_OWN);
        customerPerms.add(PermissionConstants.PROFILE_VIEW);
        customerPerms.add(PermissionConstants.PROFILE_UPDATE);
        customerPerms.add(PermissionConstants.PASSWORD_CHANGE);
        map.put(RoleConstants.CUSTOMER, Collections.unmodifiableSet(customerPerms));

        return Collections.unmodifiableMap(map);
    }

    /**
     * Lấy tập quyền bất biến tương ứng với mã vai trò.
     * Trả về tập rỗng nếu vai trò null hoặc không hợp lệ.
     */
    public Set<String> getPermissions(String roleCode) {
        String normalizedRole = RoleConstants.normalizeRole(roleCode);
        if (normalizedRole == null) {
            return Collections.emptySet();
        }
        return ROLE_PERMISSIONS_MAP.getOrDefault(normalizedRole, Collections.emptySet());
    }

    /**
     * Kiểm tra một vai trò có quyền cụ thể hay không.
     * Từ chối ngay nếu vai trò hoặc quyền không nằm trong danh mục hợp lệ.
     */
    public boolean hasPermission(String roleCode, String permission) {
        String normalizedRole = RoleConstants.normalizeRole(roleCode);
        if (normalizedRole == null || !PermissionConstants.isValidPermission(permission)) {
            return false;
        }
        String trimmedPerm = permission.trim();
        return getPermissions(normalizedRole).contains(trimmedPerm);
    }

    /**
     * Kiểm tra người dùng đang đăng nhập có quyền cụ thể hay không.
     */
    public boolean hasPermission(AuthUser user, String permission) {
        if (user == null) {
            return false;
        }
        return hasPermission(user.getRoleCode(), permission);
    }

    /**
     * Kiểm tra người dùng có ít nhất một trong các quyền được liệt kê hay không.
     */
    public boolean hasAnyPermission(AuthUser user, String... permissions) {
        if (user == null || permissions == null || permissions.length == 0) {
            return false;
        }
        for (String perm : permissions) {
            if (hasPermission(user, perm)) {
                return true;
            }
        }
        return false;
    }

    /**
     * Kiểm tra người dùng có đầy đủ tất cả các quyền được liệt kê hay không.
     */
    public boolean hasAllPermissions(AuthUser user, String... permissions) {
        if (user == null || permissions == null || permissions.length == 0) {
            return false;
        }
        for (String perm : permissions) {
            if (!hasPermission(user, perm)) {
                return false;
            }
        }
        return true;
    }
}
