package com.football.constant;

import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.Set;

/**
 * Tập hợp đầy đủ các hằng số quyền nghiệp vụ (RBAC Permissions) của hệ thống quản lý sân bóng.
 */
public final class PermissionConstants {

    // 1. Quản lý loại sân
    public static final String FIELD_TYPE_VIEW = "FIELD_TYPE_VIEW";
    public static final String FIELD_TYPE_CREATE = "FIELD_TYPE_CREATE";
    public static final String FIELD_TYPE_UPDATE = "FIELD_TYPE_UPDATE";
    public static final String FIELD_TYPE_DELETE = "FIELD_TYPE_DELETE";

    // 2. Quản lý sân bóng
    public static final String FIELD_VIEW = "FIELD_VIEW";
    public static final String FIELD_CREATE = "FIELD_CREATE";
    public static final String FIELD_UPDATE = "FIELD_UPDATE";
    public static final String FIELD_DELETE = "FIELD_DELETE";

    // 3. Quản lý khung giờ
    public static final String TIME_SLOT_VIEW = "TIME_SLOT_VIEW";
    public static final String TIME_SLOT_CREATE = "TIME_SLOT_CREATE";
    public static final String TIME_SLOT_UPDATE = "TIME_SLOT_UPDATE";
    public static final String TIME_SLOT_DELETE = "TIME_SLOT_DELETE";

    // 4. Quản lý giá thuê
    public static final String PRICE_VIEW = "PRICE_VIEW";
    public static final String PRICE_MANAGE = "PRICE_MANAGE";

    // 5. Quản lý đặt sân
    public static final String BOOKING_CREATE = "BOOKING_CREATE";
    public static final String BOOKING_VIEW_ALL = "BOOKING_VIEW_ALL";
    public static final String BOOKING_VIEW_OWN = "BOOKING_VIEW_OWN";
    public static final String BOOKING_CONFIRM = "BOOKING_CONFIRM";
    public static final String BOOKING_CANCEL_ALL = "BOOKING_CANCEL_ALL";
    public static final String BOOKING_CANCEL_OWN = "BOOKING_CANCEL_OWN";
    public static final String BOOKING_UPDATE_STATUS = "BOOKING_UPDATE_STATUS";

    // 6. Quản lý khách hàng
    public static final String CUSTOMER_VIEW = "CUSTOMER_VIEW";
    public static final String CUSTOMER_UPDATE = "CUSTOMER_UPDATE";

    // 7. Quản lý tài khoản
    public static final String USER_VIEW = "USER_VIEW";
    public static final String USER_CREATE = "USER_CREATE";
    public static final String USER_UPDATE = "USER_UPDATE";
    public static final String USER_CHANGE_STATUS = "USER_CHANGE_STATUS";
    public static final String USER_ASSIGN_ROLE = "USER_ASSIGN_ROLE";

    // 8. Quản lý thanh toán
    public static final String PAYMENT_VIEW_ALL = "PAYMENT_VIEW_ALL";
    public static final String PAYMENT_VIEW_OWN = "PAYMENT_VIEW_OWN";
    public static final String PAYMENT_PROCESS = "PAYMENT_PROCESS";

    // 9. Thống kê & báo cáo
    public static final String REPORT_VIEW = "REPORT_VIEW";
    public static final String REVENUE_VIEW = "REVENUE_VIEW";

    // 10. Thông tin cá nhân
    public static final String PROFILE_VIEW = "PROFILE_VIEW";
    public static final String PROFILE_UPDATE = "PROFILE_UPDATE";
    public static final String PASSWORD_CHANGE = "PASSWORD_CHANGE";

    /**
     * Danh sách bất biến chứa toàn bộ các quyền hợp lệ đã được định nghĩa trong hệ thống.
     */
    public static final Set<String> ALL_PERMISSIONS;

    static {
        Set<String> perms = new LinkedHashSet<>();
        // Loại sân
        perms.add(FIELD_TYPE_VIEW);
        perms.add(FIELD_TYPE_CREATE);
        perms.add(FIELD_TYPE_UPDATE);
        perms.add(FIELD_TYPE_DELETE);
        // Sân bóng
        perms.add(FIELD_VIEW);
        perms.add(FIELD_CREATE);
        perms.add(FIELD_UPDATE);
        perms.add(FIELD_DELETE);
        // Khung giờ
        perms.add(TIME_SLOT_VIEW);
        perms.add(TIME_SLOT_CREATE);
        perms.add(TIME_SLOT_UPDATE);
        perms.add(TIME_SLOT_DELETE);
        // Giá thuê
        perms.add(PRICE_VIEW);
        perms.add(PRICE_MANAGE);
        // Đặt sân
        perms.add(BOOKING_CREATE);
        perms.add(BOOKING_VIEW_ALL);
        perms.add(BOOKING_VIEW_OWN);
        perms.add(BOOKING_CONFIRM);
        perms.add(BOOKING_CANCEL_ALL);
        perms.add(BOOKING_CANCEL_OWN);
        perms.add(BOOKING_UPDATE_STATUS);
        // Khách hàng
        perms.add(CUSTOMER_VIEW);
        perms.add(CUSTOMER_UPDATE);
        // Tài khoản
        perms.add(USER_VIEW);
        perms.add(USER_CREATE);
        perms.add(USER_UPDATE);
        perms.add(USER_CHANGE_STATUS);
        perms.add(USER_ASSIGN_ROLE);
        // Thanh toán
        perms.add(PAYMENT_VIEW_ALL);
        perms.add(PAYMENT_VIEW_OWN);
        perms.add(PAYMENT_PROCESS);
        // Thống kê
        perms.add(REPORT_VIEW);
        perms.add(REVENUE_VIEW);
        // Cá nhân
        perms.add(PROFILE_VIEW);
        perms.add(PROFILE_UPDATE);
        perms.add(PASSWORD_CHANGE);

        ALL_PERMISSIONS = Collections.unmodifiableSet(perms);
    }

    private PermissionConstants() {
    }

    public static boolean isValidPermission(String permission) {
        if (permission == null || permission.isBlank()) {
            return false;
        }
        return ALL_PERMISSIONS.contains(permission.trim());
    }
}
