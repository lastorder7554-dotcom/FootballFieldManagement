package com.football.dao;

import com.football.config.DBConnection;
import com.football.model.FieldType;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO truy xuất dữ liệu bảng field_types bằng JDBC thuần và PreparedStatement.
 */
public class FieldTypeDAO {

    private static final String BASE_SELECT =
            "SELECT id, name, player_count, description, status, created_at, updated_at FROM field_types";

    private static final String SQL_FIND_ALL =
            BASE_SELECT + " ORDER BY id DESC";

    private static final String SQL_FIND_BY_ID =
            BASE_SELECT + " WHERE id = ?";

    private static final String SQL_FIND_ALL_ACTIVE =
            BASE_SELECT + " WHERE status = 'ACTIVE' ORDER BY id DESC";

    private static final String SQL_INSERT =
            "INSERT INTO field_types (name, player_count, description, status) VALUES (?, ?, ?, ?)";

    private static final String SQL_UPDATE =
            "UPDATE field_types SET name = ?, player_count = ?, description = ?, status = ? WHERE id = ?";

    private static final String SQL_DELETE =
            "DELETE FROM field_types WHERE id = ?";

    private static final String SQL_UPDATE_STATUS =
            "UPDATE field_types SET status = ? WHERE id = ?";

    private static final String SQL_EXISTS_BY_NAME =
            "SELECT 1 FROM field_types WHERE LOWER(name) = LOWER(?) LIMIT 1";

    private static final String SQL_EXISTS_BY_NAME_EXCEPT_ID =
            "SELECT 1 FROM field_types WHERE LOWER(name) = LOWER(?) AND id <> ? LIMIT 1";

    private static final String SQL_IS_USED_BY_FIELD =
            "SELECT 1 FROM field_types ft WHERE ft.id = ? AND ("
                    + "  EXISTS (SELECT 1 FROM football_fields f WHERE f.field_type_id = ft.id) "
                    + "  OR EXISTS (SELECT 1 FROM pricing_rules pr WHERE pr.field_type_id = ft.id)"
                    + ") LIMIT 1";

    public List<FieldType> findAll() throws SQLException {
        List<FieldType> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public FieldType findById(int id) throws SQLException {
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

    public List<FieldType> findAllActive() throws SQLException {
        List<FieldType> list = new ArrayList<>();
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
     * Tìm kiếm theo tên hoặc mô tả, kết hợp lọc trạng thái và phân trang bằng LIMIT / OFFSET.
     */
    public List<FieldType> search(String keyword, String status, int offset, int limit) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildWhereClause(keyword, status, params);
        String sql = BASE_SELECT + whereClause + " ORDER BY id DESC LIMIT ? OFFSET ?";

        List<FieldType> list = new ArrayList<>();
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
     * Đếm số lượng bản ghi khớp từ khóa và trạng thái.
     */
    public int count(String keyword, String status) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildWhereClause(keyword, status, params);
        String sql = "SELECT COUNT(*) FROM field_types" + whereClause;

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

    public int insert(FieldType fieldType) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, fieldType.getName());
            ps.setInt(2, fieldType.getPlayerCount());
            ps.setString(3, fieldType.getDescription());
            ps.setString(4, fieldType.getStatus());

            int affected = ps.executeUpdate();
            if (affected == 0) {
                return 0;
            }
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int generatedId = keys.getInt(1);
                    fieldType.setId(generatedId);
                    return generatedId;
                }
            }
            return affected;
        }
    }

    public boolean update(FieldType fieldType) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE)) {
            ps.setString(1, fieldType.getName());
            ps.setInt(2, fieldType.getPlayerCount());
            ps.setString(3, fieldType.getDescription());
            ps.setString(4, fieldType.getStatus());
            ps.setInt(5, fieldType.getId());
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

    public boolean isUsedByField(int id) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_IS_USED_BY_FIELD)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private String buildWhereClause(String keyword, String status, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE 1=1");
        if (keyword != null && !keyword.isBlank()) {
            String escaped = escapeLike(keyword.trim());
            String pattern = "%" + escaped + "%";
            where.append(" AND (name LIKE ? ESCAPE '\\\\' OR COALESCE(description, '') LIKE ? ESCAPE '\\\\')");
            params.add(pattern);
            params.add(pattern);
        }
        if ("ACTIVE".equals(status) || "INACTIVE".equals(status)) {
            where.append(" AND status = ?");
            params.add(status);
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

    private FieldType mapRow(ResultSet rs) throws SQLException {
        FieldType ft = new FieldType();
        ft.setId(rs.getInt("id"));
        ft.setName(rs.getString("name"));
        ft.setPlayerCount(rs.getInt("player_count"));
        ft.setDescription(rs.getString("description"));
        ft.setStatus(rs.getString("status"));

        Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            ft.setCreatedAt(createdTs.toLocalDateTime());
        }
        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            ft.setUpdatedAt(updatedTs.toLocalDateTime());
        }
        return ft;
    }
}
