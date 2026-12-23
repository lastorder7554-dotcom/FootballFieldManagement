package com.football.dao;

import com.football.config.DBConnection;
import com.football.model.TimeSlot;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Time;
import java.sql.Timestamp;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO truy xuất dữ liệu bảng time_slots bằng JDBC thuần và PreparedStatement.
 * Danh sách khung giờ luôn được sắp xếp theo giờ bắt đầu tăng dần (start_time ASC).
 */
public class TimeSlotDAO {

    private static final String BASE_SELECT =
            "SELECT id, name, start_time, end_time, status, created_at, updated_at FROM time_slots";

    private static final String SQL_FIND_ALL =
            BASE_SELECT + " ORDER BY start_time ASC, end_time ASC";

    private static final String SQL_FIND_BY_ID =
            BASE_SELECT + " WHERE id = ?";

    private static final String SQL_FIND_ALL_ACTIVE =
            BASE_SELECT + " WHERE status = 'ACTIVE' ORDER BY start_time ASC, end_time ASC";

    private static final String SQL_INSERT =
            "INSERT INTO time_slots (name, start_time, end_time, status) VALUES (?, ?, ?, ?)";

    private static final String SQL_UPDATE =
            "UPDATE time_slots SET name = ?, start_time = ?, end_time = ?, status = ? WHERE id = ?";

    private static final String SQL_DELETE =
            "DELETE FROM time_slots WHERE id = ?";

    private static final String SQL_UPDATE_STATUS =
            "UPDATE time_slots SET status = ? WHERE id = ?";

    private static final String SQL_COUNT_BY_STATUS =
            "SELECT COUNT(*) FROM time_slots WHERE status = ?";

    private static final String SQL_HAS_RELATED_BOOKING =
            "SELECT 1 FROM time_slots ts "
                    + "WHERE ts.id = ? AND ("
                    + "  EXISTS (SELECT 1 FROM booking_details bd WHERE bd.time_slot_id = ts.id) "
                    + "  OR EXISTS (SELECT 1 FROM booking_slot_locks bsl WHERE bsl.time_slot_id = ts.id)"
                    + ") LIMIT 1";

    private static final String SQL_HAS_RELATED_BUSINESS_DATA =
            "SELECT 1 FROM time_slots ts "
                    + "WHERE ts.id = ? AND ("
                    + "  EXISTS (SELECT 1 FROM booking_details bd WHERE bd.time_slot_id = ts.id) "
                    + "  OR EXISTS (SELECT 1 FROM booking_slot_locks bsl WHERE bsl.time_slot_id = ts.id) "
                    + "  OR EXISTS (SELECT 1 FROM pricing_rules pr WHERE pr.time_slot_id = ts.id) "
                    + "  OR EXISTS (SELECT 1 FROM field_prices fp WHERE fp.time_slot_id = ts.id)"
                    + ") LIMIT 1";

    public List<TimeSlot> findAll() throws SQLException {
        List<TimeSlot> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public TimeSlot findById(int id) throws SQLException {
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

    public List<TimeSlot> findAllActive() throws SQLException {
        List<TimeSlot> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL_ACTIVE);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<TimeSlot> search(String keyword, String status, int offset, int limit) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildWhereClause(keyword, status, params);
        String sql = BASE_SELECT + whereClause + " ORDER BY start_time ASC, end_time ASC LIMIT ? OFFSET ?";

        List<TimeSlot> list = new ArrayList<>();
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

    public int count(String keyword, String status) throws SQLException {
        List<Object> params = new ArrayList<>();
        String whereClause = buildWhereClause(keyword, status, params);
        String sql = "SELECT COUNT(*) FROM time_slots" + whereClause;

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

    public int insert(TimeSlot slot) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, slot.getName());
            ps.setTime(2, Time.valueOf(slot.getStartTime()));
            ps.setTime(3, Time.valueOf(slot.getEndTime()));
            ps.setString(4, slot.getStatus());

            int affected = ps.executeUpdate();
            if (affected == 0) {
                return 0;
            }
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int generatedId = keys.getInt(1);
                    slot.setId(generatedId);
                    return generatedId;
                }
            }
            return affected;
        }
    }

    public boolean update(TimeSlot slot) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE)) {
            ps.setString(1, slot.getName());
            ps.setTime(2, Time.valueOf(slot.getStartTime()));
            ps.setTime(3, Time.valueOf(slot.getEndTime()));
            ps.setString(4, slot.getStatus());
            ps.setInt(5, slot.getId());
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
     * Kiểm tra trùng chính xác cặp giờ bắt đầu và kết thúc.
     */
    public boolean existsExactTimeRange(LocalTime startTime, LocalTime endTime, Integer excludeId) throws SQLException {
        String sql = excludeId == null
                ? "SELECT 1 FROM time_slots WHERE start_time = ? AND end_time = ? LIMIT 1"
                : "SELECT 1 FROM time_slots WHERE start_time = ? AND end_time = ? AND id <> ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setTime(1, Time.valueOf(startTime));
            ps.setTime(2, Time.valueOf(endTime));
            if (excludeId != null) {
                ps.setInt(3, excludeId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Kiểm tra khung giờ mới [startTime, endTime) có bị trùng hoặc chồng lấn với bất kỳ khung giờ nào hiện có hay không.
     * Công thức chồng lấn chuẩn: existing.start_time < newEndTime AND existing.end_time > newStartTime.
     */
    public boolean existsOverlappingSlot(LocalTime startTime, LocalTime endTime, Integer excludeId) throws SQLException {
        String sql = excludeId == null
                ? "SELECT 1 FROM time_slots WHERE start_time < ? AND end_time > ? LIMIT 1"
                : "SELECT 1 FROM time_slots WHERE start_time < ? AND end_time > ? AND id <> ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setTime(1, Time.valueOf(endTime));
            ps.setTime(2, Time.valueOf(startTime));
            if (excludeId != null) {
                ps.setInt(3, excludeId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean existsByName(String name, Integer excludeId) throws SQLException {
        if (name == null || name.isBlank()) {
            return false;
        }
        String sql = excludeId == null
                ? "SELECT 1 FROM time_slots WHERE LOWER(name) = LOWER(?) LIMIT 1"
                : "SELECT 1 FROM time_slots WHERE LOWER(name) = LOWER(?) AND id <> ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name.trim());
            if (excludeId != null) {
                ps.setInt(2, excludeId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Kiểm tra khung giờ đã từng được sử dụng trong đơn đặt sân hoặc khóa lịch đặt sân hay chưa.
     */
    public boolean hasRelatedBooking(int timeSlotId) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_HAS_RELATED_BOOKING)) {
            ps.setInt(1, timeSlotId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Kiểm tra khung giờ đã phát sinh bất kỳ dữ liệu nghiệp vụ nào (đặt sân, khóa lịch hoặc bảng giá).
     */
    public boolean hasRelatedBusinessData(int timeSlotId) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_HAS_RELATED_BUSINESS_DATA)) {
            ps.setInt(1, timeSlotId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private String buildWhereClause(String keyword, String status, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE 1=1");
        if (keyword != null && !keyword.isBlank()) {
            String pattern = "%" + escapeLike(keyword.trim()) + "%";
            where.append(" AND (name LIKE ? ESCAPE '\\\\' "
                    + "OR TIME_FORMAT(start_time, '%H:%i') LIKE ? ESCAPE '\\\\' "
                    + "OR TIME_FORMAT(end_time, '%H:%i') LIKE ? ESCAPE '\\\\')");
            params.add(pattern);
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

    private TimeSlot mapRow(ResultSet rs) throws SQLException {
        TimeSlot slot = new TimeSlot();
        slot.setId(rs.getInt("id"));
        slot.setName(rs.getString("name"));
        Time start = rs.getTime("start_time");
        if (start != null) {
            slot.setStartTime(start.toLocalTime());
        }
        Time end = rs.getTime("end_time");
        if (end != null) {
            slot.setEndTime(end.toLocalTime());
        }
        slot.setStatus(rs.getString("status"));

        Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            slot.setCreatedAt(createdTs.toLocalDateTime());
        }
        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            slot.setUpdatedAt(updatedTs.toLocalDateTime());
        }
        return slot;
    }
}
