package com.football.dao;

import com.football.config.DBConnection;
import com.football.model.FootballField;
import com.football.model.TimeSlot;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO truy vấn tình trạng sân trống và lịch đặt sân theo ngày, khoảng thời gian bằng JDBC thuần.
 * Quy tắc chồng lấn chuẩn: existingStart < requestedEnd AND existingEnd > requestedStart.
 * Chỉ các đơn ở trạng thái giữ lịch (PENDING, CONFIRMED, IN_PROGRESS) mới khóa lịch;
 * đơn CANCELLED / REJECTED không giữ lịch. Tuyệt đối không truy xuất thông tin cá nhân khách hàng.
 */
public class AvailabilityDAO {

    /**
     * Điều kiện trạng thái đơn giữ lịch tương thích với ENUM hiện tại của bảng bookings
     * ('PENDING','CONFIRMED','COMPLETED','CANCELLED') và mở rộng an toàn cho 'IN_PROGRESS'.
     */
    private static final String HOLDING_STATUS_CONDITION =
            "CAST(b.status AS CHAR) IN ('PENDING', 'CONFIRMED', 'IN_PROGRESS')";

    private static final String SQL_FIND_BOOKED_SLOTS =
            "SELECT bd.time_slot_id, bd.start_time, bd.end_time "
                    + "FROM booking_details bd "
                    + "INNER JOIN bookings b ON bd.booking_id = b.id "
                    + "WHERE bd.field_id = ? "
                    + "  AND bd.booking_date = ? "
                    + "  AND " + HOLDING_STATUS_CONDITION + " "
                    + "ORDER BY bd.start_time ASC, bd.end_time ASC";

    private static final String SQL_HAS_BOOKING_CONFLICT =
            "SELECT 1 "
                    + "FROM booking_details bd "
                    + "INNER JOIN bookings b ON bd.booking_id = b.id "
                    + "WHERE bd.field_id = ? "
                    + "  AND bd.booking_date = ? "
                    + "  AND " + HOLDING_STATUS_CONDITION + " "
                    + "  AND bd.start_time < ? "
                    + "  AND bd.end_time > ? "
                    + "LIMIT 1";

    private static final String SQL_FIND_AVAILABLE_SLOTS =
            "SELECT ts.id, ts.name, ts.start_time, ts.end_time, ts.status, ts.created_at, ts.updated_at "
                    + "FROM time_slots ts "
                    + "WHERE ts.status = 'ACTIVE' "
                    + "  AND NOT EXISTS ("
                    + "      SELECT 1 FROM booking_details bd "
                    + "      INNER JOIN bookings b ON bd.booking_id = b.id "
                    + "      WHERE bd.field_id = ? "
                    + "        AND bd.booking_date = ? "
                    + "        AND " + HOLDING_STATUS_CONDITION + " "
                    + "        AND bd.start_time < ts.end_time "
                    + "        AND bd.end_time > ts.start_time"
                    + "  ) "
                    + "ORDER BY ts.start_time ASC, ts.end_time ASC";

    /**
     * Khoảng thời gian đã bị giữ lịch của một sân trong ngày (không chứa thông tin cá nhân người đặt).
     */
    public static final class BookedInterval {

        private final int timeSlotId;
        private final LocalTime startTime;
        private final LocalTime endTime;

        public BookedInterval(int timeSlotId, LocalTime startTime, LocalTime endTime) {
            this.timeSlotId = timeSlotId;
            this.startTime = startTime;
            this.endTime = endTime;
        }

        public int getTimeSlotId() {
            return timeSlotId;
        }

        public LocalTime getStartTime() {
            return startTime;
        }

        public LocalTime getEndTime() {
            return endTime;
        }

        public boolean overlaps(LocalTime reqStart, LocalTime reqEnd) {
            if (startTime == null || endTime == null || reqStart == null || reqEnd == null) {
                return false;
            }
            return startTime.isBefore(reqEnd) && endTime.isAfter(reqStart);
        }
    }

    /**
     * Dữ liệu lịch thô trong ngày của một sân (danh sách tất cả khung giờ + các khoảng thời gian đã đặt).
     */
    public static final class RawFieldSchedule {

        private final List<TimeSlot> allTimeSlots;
        private final List<BookedInterval> bookedIntervals;

        public RawFieldSchedule(List<TimeSlot> allTimeSlots, List<BookedInterval> bookedIntervals) {
            this.allTimeSlots = allTimeSlots;
            this.bookedIntervals = bookedIntervals;
        }

        public List<TimeSlot> getAllTimeSlots() {
            return allTimeSlots;
        }

        public List<BookedInterval> getBookedIntervals() {
            return bookedIntervals;
        }
    }

    /**
     * Tìm danh sách sân bóng ACTIVE (thuộc loại sân ACTIVE) không có xung đột lịch đặt sân
     * trong ngày và khoảng thời gian [requestedStart, requestedEnd).
     */
    public List<FootballField> findAvailableFields(LocalDate bookingDate, LocalTime requestedStart,
                                                   LocalTime requestedEnd, Integer fieldTypeId,
                                                   String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT f.id, f.field_type_id, ft.name AS field_type_name, ft.player_count, "
                        + "ft.status AS field_type_status, f.field_code, f.name, f.location, "
                        + "f.description, f.image_url, f.base_price, f.status, f.created_at, f.updated_at "
                        + "FROM football_fields f "
                        + "INNER JOIN field_types ft ON f.field_type_id = ft.id "
                        + "WHERE f.status = 'ACTIVE' "
                        + "  AND ft.status = 'ACTIVE' "
                        + "  AND NOT EXISTS ("
                        + "      SELECT 1 FROM booking_details bd "
                        + "      INNER JOIN bookings b ON bd.booking_id = b.id "
                        + "      WHERE bd.field_id = f.id "
                        + "        AND bd.booking_date = ? "
                        + "        AND " + HOLDING_STATUS_CONDITION + " "
                        + "        AND bd.start_time < ? "
                        + "        AND bd.end_time > ?"
                        + "  )");

        List<Object> params = new ArrayList<>();
        params.add(Date.valueOf(bookingDate));
        params.add(Time.valueOf(requestedEnd));
        params.add(Time.valueOf(requestedStart));

        if (fieldTypeId != null && fieldTypeId > 0) {
            sql.append(" AND f.field_type_id = ?");
            params.add(fieldTypeId);
        }
        if (keyword != null && !keyword.isBlank()) {
            String pattern = "%" + escapeLike(keyword.trim()) + "%";
            sql.append(" AND f.name LIKE ? ESCAPE '\\\\'");
            params.add(pattern);
        }

        sql.append(" ORDER BY ft.player_count ASC, f.id ASC");

        List<FootballField> fields = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    fields.add(mapFieldRow(rs));
                }
            }
        }
        return fields;
    }

    /**
     * Lấy danh sách khoảng thời gian đã được đặt (đang giữ lịch) của một sân trong ngày.
     */
    public List<BookedInterval> findBookedSlots(int fieldId, LocalDate bookingDate) throws SQLException {
        List<BookedInterval> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BOOKED_SLOTS)) {
            ps.setInt(1, fieldId);
            ps.setDate(2, Date.valueOf(bookingDate));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new BookedInterval(
                            rs.getInt("time_slot_id"),
                            rs.getTime("start_time").toLocalTime(),
                            rs.getTime("end_time").toLocalTime()));
                }
            }
        }
        return list;
    }

    /**
     * Lấy danh sách khung giờ ACTIVE chưa bị đặt của một sân trong ngày.
     */
    public List<TimeSlot> findAvailableSlots(int fieldId, LocalDate bookingDate) throws SQLException {
        List<TimeSlot> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_AVAILABLE_SLOTS)) {
            ps.setInt(1, fieldId);
            ps.setDate(2, Date.valueOf(bookingDate));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTimeSlotRow(rs));
                }
            }
        }
        return list;
    }

    /**
     * Kiểm tra một sân trong ngày và khoảng thời gian yêu cầu có bị trùng/chồng lấn đơn giữ lịch hay không.
     * Quy tắc: existingStart < requestedEnd AND existingEnd > requestedStart.
     */
    public boolean hasBookingConflict(int fieldId, LocalDate bookingDate,
                                      LocalTime requestedStart, LocalTime requestedEnd) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_HAS_BOOKING_CONFLICT)) {
            ps.setInt(1, fieldId);
            ps.setDate(2, Date.valueOf(bookingDate));
            ps.setTime(3, Time.valueOf(requestedEnd));
            ps.setTime(4, Time.valueOf(requestedStart));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Lấy dữ liệu lịch tổng thể của một sân trong ngày gồm toàn bộ khung giờ và danh sách khoảng đã đặt.
     */
    public RawFieldSchedule findFieldSchedule(int fieldId, LocalDate bookingDate) throws SQLException {
        TimeSlotDAO timeSlotDAO = new TimeSlotDAO();
        List<TimeSlot> allSlots = timeSlotDAO.findAll();
        List<BookedInterval> bookedIntervals = findBookedSlots(fieldId, bookingDate);
        return new RawFieldSchedule(allSlots, bookedIntervals);
    }

    private String escapeLike(String input) {
        return input
                .replace("\\", "\\\\")
                .replace("%", "\\%")
                .replace("_", "\\_");
    }

    private FootballField mapFieldRow(ResultSet rs) throws SQLException {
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

    private TimeSlot mapTimeSlotRow(ResultSet rs) throws SQLException {
        TimeSlot slot = new TimeSlot();
        slot.setId(rs.getInt("id"));
        slot.setName(rs.getString("name"));
        slot.setStartTime(rs.getTime("start_time").toLocalTime());
        slot.setEndTime(rs.getTime("end_time").toLocalTime());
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
