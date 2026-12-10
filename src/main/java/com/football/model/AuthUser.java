package com.football.model;

import com.football.constant.RoleConstants;
import java.io.Serializable;

/**
 * DTO bất biến lưu thông tin người dùng đã đăng nhập trong HttpSession ("authUser").
 * Tuyệt đối không chứa password, passwordHash hoặc thông tin kết nối cơ sở dữ liệu.
 */
public class AuthUser implements Serializable {

    private static final long serialVersionUID = 1L;

    private final Integer id;
    private final String username;
    private final String fullName;
    private final String email;
    private final String phone;
    private final String avatar;
    private final String roleCode;

    public AuthUser(Integer id, String username, String fullName,
                    String email, String phone, String avatar, String roleCode) {
        this.id = id;
        this.username = username;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.avatar = avatar;
        this.roleCode = roleCode;
    }

    public Integer getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public String getFullName() {
        return fullName;
    }

    public String getEmail() {
        return email;
    }

    public String getPhone() {
        return phone;
    }

    public String getAvatar() {
        return avatar;
    }

    public String getRoleCode() {
        return roleCode;
    }

    /**
     * Tên vai trò tiếng Việt phục vụ hiển thị trên thanh điều hướng và Dashboard.
     */
    public String getRoleDisplayName() {
        if (RoleConstants.ADMIN.equalsIgnoreCase(roleCode)) {
            return "Quản trị viên";
        }
        if (RoleConstants.STAFF.equalsIgnoreCase(roleCode)) {
            return "Nhân viên";
        }
        return "Khách hàng";
    }

    @Override
    public String toString() {
        return "AuthUser{" +
                "id=" + id +
                ", username='" + username + '\'' +
                ", fullName='" + fullName + '\'' +
                ", roleCode='" + roleCode + '\'' +
                '}';
    }
}
