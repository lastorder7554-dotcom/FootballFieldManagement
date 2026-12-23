package com.football.dao;

import com.football.config.DBConnection;
import com.football.model.PricingRule;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Time;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO truy xuất dữ liệu bảng pricing_rules kết hợp JOIN bảng field_types và time_slots bằng JDBC thuần.
 */
public class PricingRuleDAO {

    private static final String BASE_SELECT =
            "SELECT pr.id, pr.field_type_id, ft.name AS field_type_name, ft.player_count, "
                    + "ft.status AS field_type_status, pr.time_slot_id, ts.name AS time_slot_name, "
                    + "ts.start_time, ts.end_time, ts.status AS time_slot_status, "
                    + "pr.day_type, pr.price, pr.status, pr.created_at, pr.updated_at "
                    + "FROM pricing_rules pr "
                    + "INNER JOIN field_types ft ON pr.field_type_id = ft.id "
                    + "INNER JOIN time_slots ts ON pr.time_slot_id = ts.id";

    private static final String DEFAULT_ORDER =
            " ORDER BY ft.player_count ASC, ft.id ASC, pr.day_type ASC, ts.start_time ASC";

    private static final String SQL_FIND_ALL =
            BASE_SELECT + DEFAULT_ORDER;

    private static final String SQL_FIND_BY_ID =
            BASE_SELECT + " WHERE pr.id = ?";

    private static final String SQL_FIND_BY_FIELD_TYPE =
            BASE_SELECT + " WHERE pr.field_type_id = ? ORDER BY ts.start_time ASC, pr.day_type ASC";

    private static final String SQL_FIND_ACTIVE_BY_FIELD_TYPE =
            BASE_SELECT
                    + " WHERE pr.field_type_id = ? "
                    + "   AND pr.status = 'ACTIVE' "
                    + "   AND ts.status = 'ACTIVE' "
                    + "   AND ft.status = 'ACTIVE' "
                    + " ORDER BY ts.start_time ASC, pr.day_type ASC";

    private static final String SQL_FIND_APPLICABLE_PRICE =
            BASE_SELECT
                    + " WHERE pr.field_type_id = ? "
                    + "   AND pr.time_slot_id = ? "
                    + "   AND pr.day_type = ? "
                    + "   AND pr.status = 'ACTIVE' "
                    + "   AND ts.status = 'ACTIVE' "
                    + "   AND ft.status = 'ACTIVE' "
                    + " LIMIT 1";

    private static final String SQL_MIN_ACTIVE_PRICES_BY_TYPE =
            "SELECT pr.field_type_id, MIN(pr.price) AS min_price "
                    + "FROM pricing_rules pr "
                    + "INNER JOIN field_types ft ON pr.field_type_id = ft.id "
                    + "INNER JOIN time_slots ts ON pr.time_slot_id = ts.id "
                    + "WHERE pr.status = 'ACTIVE' "
                    + "  AND ft.status = 'ACTIVE' "
                    + "  AND ts.status = 'ACTIVE' "
                    + "GROUP BY pr.field_type_id";

    private static final String SQL_INSERT =
            "INSERT INTO pricing_rules (field_type_id, time_slot_id, day_type, price, status) "
                    + "VALUES (?, ?, ?, ?, ?)";

    private static final String SQL_UPDATE =
            "UPDATE pricing_rules SET field_type_id = ?, time_slot_id = ?, day_type = ?, "
                    + "price = ?, status = ? WHERE id = ?";

    private static final String SQL_DELETE =
            "DELETE FROM pricing_rules WHERE id = ?";

    private static final String SQL_UPDATE_STATUS =
            "UPDATE pricing_rules SET status = ? WHERE id = ?";

    private static final String SQL_COUNT_BY_STATUS =
            "SELECT COUNT(*) FROM pricing_rules WHERE status = ?";

    public List<PricingRule> findAll() throws SQLException {
        List<PricingRule> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public PricingRule findById(int id) throws SQLException {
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

    public List<PricingRule> findByFieldType(int fieldTypeId) throws SQLException {
        List<PricingRule> list = new ArrayList<>();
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

    public List<PricingRule> findActiveByFieldType(int fieldTypeId) throws SQLException {
        List<PricingRule> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ACTIVE_BY_FIELD_TYPE)) {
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
     * Lấy cấu hình giá hợp lệ đang hoạt động theo loại sân, khung giờ và loại ngày (WEEKDAY / WEEKEND).
     * Chỉ trả về bản ghi khi bảng giá, loại sân và khung giờ đều đang ACTIVE.
     */
    public PricingRule findApplicablePrice(int fieldTypeId, int timeSlotId, String dayType) throws SQLException {
        if (dayType == null || dayType.isBlank()) {
            return null;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_APPLICABLE_PRICE)) {
            ps.setInt(1, fieldTypeId);
            ps.setInt(2, timeSlotId);
            ps.setString(3, dayType.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    /**
     * Truy xuất mức giá thấp nhất đang hoạt động cho từng loại sân (phục vụ hiển thị "Từ ... đ/giờ").
     */
    public Map<Integer, BigDecimal> findMinActivePricesByFieldTypes() throws SQLException {
        Map<Integer, BigDecimal> result = new HashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_MIN_ACTIVE_PRICES_BY_TYPE);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                result.put(rs.getInt("field_type_id"), rs.getBigDecimal("min_price"));
            }
        }
        return result;
    }

    public List<PricingRule> search(String keyword, Integer fieldTypeId, Integer timeSlotId,
                                    String dayType, String status, int offset, int limit) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildWhereClause(keyword, fieldTypeId, timeSlotId, dayType, status, params);
        String sql = BASE_SELECT + whereClause + DEFAULT_ORDER + " LIMIT ? OFFSET ?";

        List<PricingRule> list = new ArrayList<>();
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

    public int count(String keyword, Integer fieldTypeId, Integer timeSlotId,
                     String dayType, String status) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildWhereClause(keyword, fieldTypeId, timeSlotId, dayType, status, params);
        String sql = "SELECT COUNT(*) FROM pricing_rules pr "
                + "INNER JOIN field_types ft ON pr.field_type_id = ft.id "
                + "INNER JOIN time_slots ts ON pr.time_slot_id = ts.id"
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

    public int countByStatus(String status) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_COUNT_BY_STATUS)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public int insert(PricingRule rule) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, rule.getFieldTypeId());
            ps.setInt(2, rule.getTimeSlotId());
            ps.setString(3, rule.getDayType());
            ps.setBigDecimal(4, rule.getPrice());
            ps.setString(5, rule.getStatus());

            int affected = ps.executeUpdate();
            if (affected == 0) {
                return 0;
            }
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int generatedId = keys.getInt(1);
                    rule.setId(generatedId);
                    return generatedId;
                }
            }
            return affected;
        }
    }

    public boolean update(PricingRule rule) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE)) {
            ps.setInt(1, rule.getFieldTypeId());
            ps.setInt(2, rule.getTimeSlotId());
            ps.setString(3, rule.getDayType());
            ps.setBigDecimal(4, rule.getPrice());
            ps.setString(5, rule.getStatus());
            ps.setInt(6, rule.getId());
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

    /**
     * Kiểm tra trùng tổ hợp (field_type_id, time_slot_id, day_type).
     */
    public boolean existsDuplicateRule(int fieldTypeId, int timeSlotId, String dayType, Integer excludeId)
            throws SQLException {
        String sql = excludeId == null
                ? "SELECT 1 FROM pricing_rules WHERE field_type_id = ? AND time_slot_id = ? AND day_type = ? LIMIT 1"
                : "SELECT 1 FROM pricing_rules WHERE field_type_id = ? AND time_slot_id = ? AND day_type = ? AND id <> ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fieldTypeId);
            ps.setInt(2, timeSlotId);
            ps.setString(3, dayType);
            if (excludeId != null) {
                ps.setInt(4, excludeId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private String buildWhereClause(String keyword, Integer fieldTypeId, Integer timeSlotId,
                                    String dayType, String status, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE 1=1");
        if (keyword != null && !keyword.isBlank()) {
            String pattern = "%" + escapeLike(keyword.trim()) + "%";
            where.append(" AND (ft.name LIKE ? ESCAPE '\\\\' "
                    + "OR ts.name LIKE ? ESCAPE '\\\\' "
                    + "OR TIME_FORMAT(ts.start_time, '%H:%i') LIKE ? ESCAPE '\\\\')");
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }
        if (fieldTypeId != null && fieldTypeId > 0) {
            where.append(" AND pr.field_type_id = ?");
            params.add(fieldTypeId);
        }
        if (timeSlotId != null && timeSlotId > 0) {
            where.append(" AND pr.time_slot_id = ?");
            params.add(timeSlotId);
        }
        if ("WEEKDAY".equals(dayType) || "WEEKEND".equals(dayType)) {
            where.append(" AND pr.day_type = ?");
            params.add(dayType);
        }
        if ("ACTIVE".equals(status) || "INACTIVE".equals(status)) {
            where.append(" AND pr.status = ?");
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

    private PricingRule mapRow(ResultSet rs) throws SQLException {
        PricingRule rule = new PricingRule();
        rule.setId(rs.getInt("id"));
        rule.setFieldTypeId(rs.getInt("field_type_id"));
        rule.setFieldTypeName(rs.getString("field_type_name"));
        rule.setPlayerCount(rs.getInt("player_count"));
        rule.setFieldTypeStatus(rs.getString("field_type_status"));
        rule.setTimeSlotId(rs.getInt("time_slot_id"));
        rule.setTimeSlotName(rs.getString("time_slot_name"));

        Time start = rs.getTime("start_time");
        if (start != null) {
            rule.setStartTime(start.toLocalTime());
        }
        Time end = rs.getTime("end_time");
        if (end != null) {
            rule.setEndTime(end.toLocalTime());
        }
        rule.setTimeSlotStatus(rs.getString("time_slot_status"));
        rule.setDayType(rs.getString("day_type"));
        rule.setPrice(rs.getBigDecimal("price"));
        rule.setStatus(rs.getString("status"));

        Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            rule.setCreatedAt(createdTs.toLocalDateTime());
        }
        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            rule.setUpdatedAt(updatedTs.toLocalDateTime());
        }
        return rule;
    }
}
