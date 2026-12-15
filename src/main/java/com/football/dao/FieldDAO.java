package com.football.dao;

import com.football.config.DBConnection;
import com.football.model.FootballField;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO truy xuất dữ liệu bảng football_fields kết hợp JOIN bảng field_types bằng JDBC thuần.
 */
public class FieldDAO {

    private static final String BASE_SELECT =
            "SELECT f.id, f.field_type_id, ft.name AS field_type_name, ft.player_count, "
                    + "ft.status AS field_type_status, f.field_code, f.name, f.location, "
                    + "f.description, f.image_url, f.base_price, f.status, f.created_at, f.updated_at "
                    + "FROM football_fields f "
                    + "INNER JOIN field_types ft ON f.field_type_id = ft.id";

    private static final String SQL_FIND_ALL =
            BASE_SELECT + " ORDER BY f.id DESC";

    private static final String SQL_FIND_BY_ID =
            BASE_SELECT + " WHERE f.id = ?";

    private static final String SQL_FIND_PUBLIC_BY_ID =
            BASE_SELECT + " WHERE f.id = ? AND f.status = 'ACTIVE' AND ft.status = 'ACTIVE'";

    private static final String SQL_FIND_BY_CODE =
            BASE_SELECT + " WHERE UPPER(f.field_code) = UPPER(?)";

    private static final String SQL_FIND_ALL_ACTIVE =
            BASE_SELECT + " WHERE f.status = 'ACTIVE' AND ft.status = 'ACTIVE' ORDER BY f.id DESC";

    private static final String SQL_FIND_FEATURED_PUBLIC =
            BASE_SELECT + " WHERE f.status = 'ACTIVE' AND ft.status = 'ACTIVE' ORDER BY f.id DESC LIMIT ?";

    private static final String SQL_FIND_BY_FIELD_TYPE =
            BASE_SELECT + " WHERE f.field_type_id = ? ORDER BY f.id DESC";

    private static final String SQL_INSERT =
            "INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String SQL_UPDATE =
            "UPDATE football_fields SET field_type_id = ?, field_code = ?, name = ?, description = ?, "
                    + "image_url = ?, status = ? WHERE id = ?";

    private static final String SQL_DELETE =
            "DELETE FROM football_fields WHERE id = ?";

    private static final String SQL_UPDATE_STATUS =
            "UPDATE football_fields SET status = ? WHERE id = ?";

    private static final String SQL_EXISTS_BY_CODE =
            "SELECT 1 FROM football_fields WHERE UPPER(field_code) = UPPER(?) LIMIT 1";

    private static final String SQL_EXISTS_BY_CODE_EXCEPT_ID =
            "SELECT 1 FROM football_fields WHERE UPPER(field_code) = UPPER(?) AND id <> ? LIMIT 1";

    private static final String SQL_EXISTS_BY_NAME =
            "SELECT 1 FROM football_fields WHERE LOWER(name) = LOWER(?) LIMIT 1";

    private static final String SQL_EXISTS_BY_NAME_EXCEPT_ID =
            "SELECT 1 FROM football_fields WHERE LOWER(name) = LOWER(?) AND id <> ? LIMIT 1";

    private static final String SQL_HAS_BOOKING =
            "SELECT 1 FROM booking_details WHERE field_id = ? LIMIT 1";

    private static final String SQL_HAS_RELATED_BUSINESS_DATA =
            "SELECT 1 FROM football_fields f "
                    + "WHERE f.id = ? AND ("
                    + "  EXISTS (SELECT 1 FROM booking_details bd WHERE bd.field_id = f.id) "
                    + "  OR EXISTS (SELECT 1 FROM booking_slot_locks bsl WHERE bsl.field_id = f.id) "
                    + "  OR EXISTS (SELECT 1 FROM field_prices fp WHERE fp.field_id = f.id)"
                    + ") LIMIT 1";

    private static final String SQL_HAS_ACTIVE_FUTURE_BOOKINGS =
            "SELECT 1 "
                    + "FROM booking_details bd "
                    + "INNER JOIN bookings b ON bd.booking_id = b.id "
                    + "WHERE bd.field_id = ? "
                    + "  AND b.status IN ('PENDING', 'CONFIRMED') "
                    + "  AND (bd.booking_date > CURDATE() "
                    + "       OR (bd.booking_date = CURDATE() AND bd.end_time > CURTIME())) "
                    + "LIMIT 1";

    private static final String SQL_COUNT_BY_STATUS =
            "SELECT COUNT(*) FROM football_fields WHERE status = ?";

    public List<FootballField> findAll() throws SQLException {
        List<FootballField> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public FootballField findById(int id) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_ID)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    /**
     * Truy vấn chi tiết sân dành riêng cho giao diện công khai (chỉ sân ACTIVE thuộc loại sân ACTIVE).
     */
    public FootballField findPublicById(int id) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_PUBLIC_BY_ID)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public FootballField findByCode(String code) throws SQLException {
        if (code == null || code.isBlank()) {
            return null;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_CODE)) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public List<FootballField> findAllActive() throws SQLException {
        List<FootballField> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL_ACTIVE);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    /**
     * Lấy danh sách sân nổi bật cho Trang chủ (chỉ sân ACTIVE thuộc loại sân ACTIVE, giới hạn số lượng).
     */
    public List<FootballField> findFeaturedPublic(int limit) throws SQLException {
        int safeLimit = Math.max(1, Math.min(limit, 24));
        List<FootballField> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_FEATURED_PUBLIC)) {
            ps.setInt(1, safeLimit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<FootballField> findByFieldType(int fieldTypeId) throws SQLException {
        List<FootballField> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_FIELD_TYPE)) {
            ps.setInt(1, fieldTypeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    /**
     * Tìm kiếm, lọc theo loại sân + trạng thái và phân trang dành cho Admin và Staff.
     */
    public List<FootballField> search(String keyword, Integer fieldTypeId, String status, int offset, int limit)
            throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildAdminWhereClause(keyword, fieldTypeId, status, params);
        String sql = BASE_SELECT + whereClause + " ORDER BY f.id DESC LIMIT ? OFFSET ?";

        List<FootballField> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int idx = bindParams(ps, params);
            ps.setInt(idx++, limit);
            ps.setInt(idx, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    /**
     * Đếm tổng số bản ghi khớp điều kiện tìm kiếm dành cho Admin và Staff.
     */
    public int count(String keyword, Integer fieldTypeId, String status) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildAdminWhereClause(keyword, fieldTypeId, status, params);
        String sql = "SELECT COUNT(*) FROM football_fields f "
                + "INNER JOIN field_types ft ON f.field_type_id = ft.id"
                + whereClause;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bindParams(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    /**
     * Truy vấn danh sách sân công khai dành riêng cho Khách hàng và Khách chưa đăng nhập.
     * Bắt buộc chỉ lấy sân ACTIVE thuộc loại sân ACTIVE, không phụ thuộc tham số trạng thái từ Client.
     */
    public List<FootballField> searchPublic(String keyword, Integer fieldTypeId, int offset, int limit)
            throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildPublicWhereClause(keyword, fieldTypeId, params);
        String sql = BASE_SELECT + whereClause + " ORDER BY f.id DESC LIMIT ? OFFSET ?";

        List<FootballField> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int idx = bindParams(ps, params);
            ps.setInt(idx++, limit);
            ps.setInt(idx, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    /**
     * Đếm tổng số sân công khai khớp điều kiện tìm kiếm (chỉ sân ACTIVE thuộc loại sân ACTIVE).
     */
    public int countPublic(String keyword, Integer fieldTypeId) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildPublicWhereClause(keyword, fieldTypeId, params);
        String sql = "SELECT COUNT(*) FROM football_fields f "
                + "INNER JOIN field_types ft ON f.field_type_id = ft.id"
                + whereClause;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bindParams(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public int insert(FootballField field) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, field.getFieldTypeId());
            ps.setString(2, field.getFieldCode());
            ps.setString(3, field.getName());
            ps.setString(4, field.getLocation());
            ps.setString(5, field.getDescription());
            ps.setString(6, field.getImageUrl());
            ps.setBigDecimal(7, field.getBasePrice() != null ? field.getBasePrice() : BigDecimal.ZERO);
            ps.setString(8, field.getStatus());

            int affected = ps.executeUpdate();
            if (affected == 0) {
                return 0;
            }
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int generatedId = keys.getInt(1);
                    field.setId(generatedId);
                    return generatedId;
                }
            }
            return affected;
        }
    }

    public boolean update(FootballField field) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE)) {
            ps.setInt(1, field.getFieldTypeId());
            ps.setString(2, field.getFieldCode());
            ps.setString(3, field.getName());
            ps.setString(4, field.getDescription());
            ps.setString(5, field.getImageUrl());
            ps.setString(6, field.getStatus());
            ps.setInt(7, field.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_DELETE)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateStatus(int id, String status) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE_STATUS)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean existsByCode(String code) throws SQLException {
        if (code == null || code.isBlank()) {
            return false;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_EXISTS_BY_CODE)) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean existsByCodeExceptId(String code, int id) throws SQLException {
        if (code == null || code.isBlank()) {
            return false;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_EXISTS_BY_CODE_EXCEPT_ID)) {
            ps.setString(1, code.trim());
            ps.setInt(2, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean existsByName(String name) throws SQLException {
        if (name == null || name.isBlank()) {
            return false;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_EXISTS_BY_NAME)) {
            ps.setString(1, name.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean existsByNameExceptId(String name, int id) throws SQLException {
        if (name == null || name.isBlank()) {
            return false;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_EXISTS_BY_NAME_EXCEPT_ID)) {
            ps.setString(1, name.trim());
            ps.setInt(2, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Kiểm tra sân bóng đã từng phát sinh chi tiết đơn đặt sân hay chưa.
     */
    public boolean hasBooking(int fieldId) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_HAS_BOOKING)) {
            ps.setInt(1, fieldId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Kiểm tra sân bóng đã phát sinh bất kỳ dữ liệu nghiệp vụ liên quan nào (đơn đặt sân, khóa lịch hoặc bảng giá).
     */
    public boolean hasRelatedBusinessData(int fieldId) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_HAS_RELATED_BUSINESS_DATA)) {
            ps.setInt(1, fieldId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Kiểm tra sân bóng còn đơn đặt sân đang có hiệu lực (PENDING hoặc CONFIRMED) trong tương lai hay không.
     */
    public boolean hasActiveFutureBookings(int fieldId) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_HAS_ACTIVE_FUTURE_BOOKINGS)) {
            ps.setInt(1, fieldId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int countByStatus(String status) throws SQLException {
        if (status == null || status.isBlank()) {
            return 0;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_COUNT_BY_STATUS)) {
            ps.setString(1, status.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    private String buildAdminWhereClause(String keyword, Integer fieldTypeId, String status, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE 1=1");
        if (keyword != null && !keyword.isBlank()) {
            String pattern = "%" + escapeLike(keyword.trim()) + "%";
            where.append(" AND (f.field_code LIKE ? ESCAPE '\\\\' OR f.name LIKE ? ESCAPE '\\\\')");
            params.add(pattern);
            params.add(pattern);
        }
        if (fieldTypeId != null && fieldTypeId > 0) {
            where.append(" AND f.field_type_id = ?");
            params.add(fieldTypeId);
        }
        if ("ACTIVE".equals(status) || "MAINTENANCE".equals(status) || "INACTIVE".equals(status)) {
            where.append(" AND f.status = ?");
            params.add(status);
        }
        return where.toString();
    }

    private String buildPublicWhereClause(String keyword, Integer fieldTypeId, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE f.status = 'ACTIVE' AND ft.status = 'ACTIVE'");
        if (keyword != null && !keyword.isBlank()) {
            String pattern = "%" + escapeLike(keyword.trim()) + "%";
            where.append(" AND f.name LIKE ? ESCAPE '\\\\'");
            params.add(pattern);
        }
        if (fieldTypeId != null && fieldTypeId > 0) {
            where.append(" AND f.field_type_id = ?");
            params.add(fieldTypeId);
        }
        return where.toString();
    }

    private int bindParams(PreparedStatement ps, List<Object> params) throws SQLException {
        int idx = 1;
        for (Object p : params) {
            ps.setObject(idx++, p);
        }
        return idx;
    }

    private String escapeLike(String input) {
        return input
                .replace("\\", "\\\\")
                .replace("%", "\\%")
                .replace("_", "\\_");
    }

    private FootballField mapRow(ResultSet rs) throws SQLException {
        FootballField field = new FootballField();
        field.setId(rs.getInt("id"));
        field.setFieldTypeId(rs.getInt("field_type_id"));
        field.setFieldTypeName(rs.getString("field_type_name"));
        field.setPlayerCount(rs.getInt("player_count"));
        field.setFieldTypeStatus(rs.getString("field_type_status"));
        field.setFieldCode(rs.getString("field_code"));
        field.setName(rs.getString("name"));
        field.setLocation(rs.getString("location"));
        field.setDescription(rs.getString("description"));
        field.setImageUrl(rs.getString("image_url"));
        field.setBasePrice(rs.getBigDecimal("base_price"));
        field.setStatus(rs.getString("status"));

        Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            field.setCreatedAt(createdTs.toLocalDateTime());
        }
        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            field.setUpdatedAt(updatedTs.toLocalDateTime());
        }
        return field;
    }
}
