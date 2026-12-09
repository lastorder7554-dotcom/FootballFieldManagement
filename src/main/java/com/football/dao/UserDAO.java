package com.football.dao;

import com.football.config.DBConnection;
import com.football.model.AuthUser;
import com.football.model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;

/**
 * DAO truy xuất dữ liệu bảng users kết hợp bảng roles qua JDBC thuần.
 * Chỉ đọc password_hash trong phương thức phục vụ xác thực đăng nhập.
 */
public class UserDAO {

    private static final String SQL_FIND_BY_ID =
            "SELECT id, role_id, username, full_name, email, phone, address, avatar, status, created_at, updated_at "
                    + "FROM users WHERE id = ?";

    private static final String SQL_FIND_BY_USERNAME =
            "SELECT id, role_id, username, full_name, email, phone, address, avatar, status, created_at, updated_at "
                    + "FROM users WHERE LOWER(username) = LOWER(?)";

    private static final String SQL_FIND_BY_EMAIL =
            "SELECT id, role_id, username, full_name, email, phone, address, avatar, status, created_at, updated_at "
                    + "FROM users WHERE LOWER(email) = LOWER(?)";

    private static final String SQL_EXISTS_BY_USERNAME =
            "SELECT 1 FROM users WHERE LOWER(username) = LOWER(?) LIMIT 1";

    private static final String SQL_EXISTS_BY_EMAIL =
            "SELECT 1 FROM users WHERE LOWER(email) = LOWER(?) LIMIT 1";

    private static final String SQL_FIND_FOR_AUTH_BY_USERNAME =
            "SELECT u.id, u.role_id, u.username, u.password_hash, u.full_name, u.email, u.phone, u.avatar, u.status, "
                    + "r.code AS role_code "
                    + "FROM users u "
                    + "INNER JOIN roles r ON r.id = u.role_id "
                    + "WHERE LOWER(u.username) = LOWER(?)";

    private static final String SQL_FIND_ACTIVE_AUTH_USER_BY_ID =
            "SELECT u.id, u.username, u.full_name, u.email, u.phone, u.avatar, u.status, r.code AS role_code "
                    + "FROM users u "
                    + "INNER JOIN roles r ON r.id = u.role_id "
                    + "WHERE u.id = ?";

    /**
     * Luôn tự động xác định role_id từ bảng roles với code = 'CUSTOMER' ngay tại tầng Server/SQL,
     * tuyệt đối không nhận role_id do người dùng gửi lên.
     */
    private static final String SQL_INSERT_CUSTOMER =
            "INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, avatar, status) "
                    + "SELECT r.id, ?, ?, ?, ?, ?, ?, ?, 'ACTIVE' "
                    + "FROM roles r "
                    + "WHERE r.code = 'CUSTOMER'";

    /**
     * Bản ghi nội bộ phục vụ riêng cho bước xác thực đăng nhập tại AuthService.
     */
    public static class UserAuthRecord {

        private final Integer id;
        private final String username;
        private final String passwordHash;
        private final String fullName;
        private final String email;
        private final String phone;
        private final String avatar;
        private final String status;
        private final String roleCode;

        public UserAuthRecord(Integer id, String username, String passwordHash,
                              String fullName, String email, String phone,
                              String avatar, String status, String roleCode) {
            this.id = id;
            this.username = username;
            this.passwordHash = passwordHash;
            this.fullName = fullName;
            this.email = email;
            this.phone = phone;
            this.avatar = avatar;
            this.status = status;
            this.roleCode = roleCode;
        }

        public Integer getId() {
            return id;
        }

        public String getUsername() {
            return username;
        }

        public String getPasswordHash() {
            return passwordHash;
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

        public String getStatus() {
            return status;
        }

        public String getRoleCode() {
            return roleCode;
        }

        public AuthUser toAuthUser() {
            return new AuthUser(id, username, fullName, email, phone, avatar, roleCode);
        }
    }

    public User findById(int id) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_ID)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapSafeUser(rs);
                }
            }
        }
        return null;
    }

    public User findByUsername(String username) throws SQLException {
        if (username == null || username.isBlank()) {
            return null;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_USERNAME)) {
            ps.setString(1, username.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapSafeUser(rs);
                }
            }
        }
        return null;
    }

    public User findByEmail(String email) throws SQLException {
        if (email == null || email.isBlank()) {
            return null;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_EMAIL)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapSafeUser(rs);
                }
            }
        }
        return null;
    }

    public boolean existsByUsername(String username) throws SQLException {
        if (username == null || username.isBlank()) {
            return false;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_EXISTS_BY_USERNAME)) {
            ps.setString(1, username.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean existsByEmail(String email) throws SQLException {
        if (email == null || email.isBlank()) {
            return false;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_EXISTS_BY_EMAIL)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Truy vấn thông tin tài khoản kèm password_hash và role_code (JOIN bảng roles)
     * phục vụ duy nhất cho luồng xác thực đăng nhập.
     */
    public UserAuthRecord findForAuthenticationByUsername(String username) throws SQLException {
        if (username == null || username.isBlank()) {
            return null;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_FOR_AUTH_BY_USERNAME)) {
            ps.setString(1, username.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new UserAuthRecord(
                            rs.getInt("id"),
                            rs.getString("username"),
                            rs.getString("password_hash"),
                            rs.getString("full_name"),
                            rs.getString("email"),
                            rs.getString("phone"),
                            rs.getString("avatar"),
                            rs.getString("status"),
                            rs.getString("role_code"));
                }
            }
        }
        return null;
    }

    /**
     * Kiểm tra tài khoản đang đăng nhập còn tồn tại và còn ở trạng thái ACTIVE hay không,
     * đồng thời trả về AuthUser với vai trò mới nhất từ CSDL (không đọc password_hash).
     */
    public AuthUser findActiveAuthUserById(int userId) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ACTIVE_AUTH_USER_BY_ID)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String status = rs.getString("status");
                    if (!"ACTIVE".equalsIgnoreCase(status)) {
                        return null;
                    }
                    return new AuthUser(
                            rs.getInt("id"),
                            rs.getString("username"),
                            rs.getString("full_name"),
                            rs.getString("email"),
                            rs.getString("phone"),
                            rs.getString("avatar"),
                            rs.getString("role_code"));
                }
            }
        }
        return null;
    }

    /**
     * Thêm mới tài khoản khách hàng (vai trò CUSTOMER được xác định cố định qua bảng roles ở phía Server).
     *
     * @param user đối tượng User đã chuẩn hóa và chứa passwordHash BCrypt
     * @return ID của bản ghi vừa tạo
     * @throws SQLException nếu lỗi kết nối hoặc vi phạm ràng buộc UNIQUE (username / email) khi đăng ký đồng thời
     */
    public int insertCustomer(User user) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT_CUSTOMER, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getPasswordHash());
            ps.setString(3, user.getFullName());
            ps.setString(4, user.getEmail());
            ps.setString(5, user.getPhone());
            ps.setString(6, user.getAddress());
            ps.setString(7, user.getAvatar());

            int affectedRows = ps.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("Không tìm thấy vai trò CUSTOMER trong hệ thống để tạo tài khoản.");
            }

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int generatedId = keys.getInt(1);
                    user.setId(generatedId);
                    return generatedId;
                }
            }
            return affectedRows;
        }
    }

    private User mapSafeUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setRoleId(rs.getInt("role_id"));
        user.setUsername(rs.getString("username"));
        user.setFullName(rs.getString("full_name"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setAddress(rs.getString("address"));
        user.setAvatar(rs.getString("avatar"));
        user.setStatus(rs.getString("status"));

        Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            user.setCreatedAt(createdTs.toLocalDateTime());
        }
        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            user.setUpdatedAt(updatedTs.toLocalDateTime());
        }
        return user;
    }
}
