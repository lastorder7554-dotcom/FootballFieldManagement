package com.football.service;

import com.football.dao.TimeSlotDAO;
import com.football.model.TimeSlot;
import java.sql.SQLException;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Tầng nghiệp vụ xử lý Quản lý khung giờ hoạt động (/admin/time-slots).
 * Kiểm soát chặt chẽ điều kiện giờ bắt đầu < giờ kết thúc trong cùng ngày,
 * chống trùng lặp, chống chồng lấn và bảo vệ lịch sử đặt sân.
 */
public class TimeSlotService {

    public static final int PAGE_SIZE = 10;
    public static final String STATUS_ACTIVE = "ACTIVE";
    public static final String STATUS_INACTIVE = "INACTIVE";

    public static final String MSG_DELETE_IN_USE =
            "Không thể xóa khung giờ vì đã phát sinh dữ liệu nghiệp vụ (đơn đặt sân hoặc bảng giá). Bạn có thể chuyển khung giờ sang trạng thái ngừng sử dụng.";

    public static final String MSG_TIME_LOCKED_BY_BOOKING =
            "Không thể thay đổi giờ bắt đầu hoặc giờ kết thúc của khung giờ đã phát sinh đơn đặt sân để không làm sai lệch lịch sử đặt sân.";

    private final TimeSlotDAO timeSlotDAO;

    public TimeSlotService() {
        this.timeSlotDAO = new TimeSlotDAO();
    }

    public static class TimeSlotPageResult {

        private final List<TimeSlot> items;
        private final int currentPage;
        private final int pageSize;
        private final int totalItems;
        private final int totalPages;
        private final int offset;
        private final int totalAll;
        private final int totalActive;
        private final int totalInactive;
        private final String keyword;
        private final String status;

        public TimeSlotPageResult(List<TimeSlot> items, int currentPage, int pageSize,
                                  int totalItems, int totalPages, int offset,
                                  int totalAll, int totalActive, int totalInactive,
                                  String keyword, String status) {
            this.items = items != null ? Collections.unmodifiableList(items) : Collections.emptyList();
            this.currentPage = currentPage;
            this.pageSize = pageSize;
            this.totalItems = totalItems;
            this.totalPages = totalPages;
            this.offset = offset;
            this.totalAll = totalAll;
            this.totalActive = totalActive;
            this.totalInactive = totalInactive;
            this.keyword = keyword;
            this.status = status;
        }

        public List<TimeSlot> getItems() {
            return items;
        }

        public int getCurrentPage() {
            return currentPage;
        }

        public int getPageSize() {
            return pageSize;
        }

        public int getTotalItems() {
            return totalItems;
        }

        public int getTotalPages() {
            return totalPages;
        }

        public int getOffset() {
            return offset;
        }

        public int getTotalAll() {
            return totalAll;
        }

        public int getTotalActive() {
            return totalActive;
        }

        public int getTotalInactive() {
            return totalInactive;
        }

        public String getKeyword() {
            return keyword;
        }

        public String getStatus() {
            return status;
        }
    }

    public static class SaveResult {

        private final boolean success;
        private final boolean notFound;
        private final String generalError;
        private final Map<String, String> fieldErrors;

        private SaveResult(boolean success, boolean notFound, String generalError, Map<String, String> fieldErrors) {
            this.success = success;
            this.notFound = notFound;
            this.generalError = generalError;
            this.fieldErrors = fieldErrors != null
                    ? Collections.unmodifiableMap(fieldErrors)
                    : Collections.emptyMap();
        }

        public static SaveResult ok() {
            return new SaveResult(true, false, null, Collections.emptyMap());
        }

        public static SaveResult invalidFields(Map<String, String> errors) {
            return new SaveResult(false, false, "Vui lòng kiểm tra lại các thông tin khung giờ chưa hợp lệ.", errors);
        }

        public static SaveResult notFound(String message) {
            return new SaveResult(false, true, message, Collections.emptyMap());
        }

        public static SaveResult systemError(String message) {
            return new SaveResult(false, false, message, Collections.emptyMap());
        }

        public boolean isSuccess() {
            return success;
        }

        public boolean isNotFound() {
            return notFound;
        }

        public String getGeneralError() {
            return generalError;
        }

        public Map<String, String> getFieldErrors() {
            return fieldErrors;
        }
    }

    public static class ActionResult {

        private final boolean success;
        private final boolean notFound;
        private final String message;

        private ActionResult(boolean success, boolean notFound, String message) {
            this.success = success;
            this.notFound = notFound;
            this.message = message;
        }

        public static ActionResult ok(String message) {
            return new ActionResult(true, false, message);
        }

        public static ActionResult notFound(String message) {
            return new ActionResult(false, true, message);
        }

        public static ActionResult fail(String message) {
            return new ActionResult(false, false, message);
        }

        public boolean isSuccess() {
            return success;
        }

        public boolean isNotFound() {
            return notFound;
        }

        public String getMessage() {
            return message;
        }
    }

    public TimeSlot findById(int id) throws SQLException {
        return timeSlotDAO.findById(id);
    }

    public List<TimeSlot> findAll() throws SQLException {
        return timeSlotDAO.findAll();
    }

    public List<TimeSlot> findAllActive() throws SQLException {
        return timeSlotDAO.findAllActive();
    }

    public boolean hasRelatedBooking(int id) throws SQLException {
        return timeSlotDAO.hasRelatedBooking(id);
    }

    public TimeSlotPageResult getPagedList(String rawKeyword, String rawStatus, String rawPage) throws SQLException {
        String keyword = rawKeyword != null ? rawKeyword.trim() : "";
        String status = normalizeFilterStatus(rawStatus);

        int totalItems = timeSlotDAO.count(keyword, status);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));

        int currentPage = parsePage(rawPage);
        if (currentPage > totalPages) {
            currentPage = totalPages;
        }
        int offset = (currentPage - 1) * PAGE_SIZE;

        List<TimeSlot> items = timeSlotDAO.search(keyword, status, offset, PAGE_SIZE);
        int totalActive = timeSlotDAO.countByStatus(STATUS_ACTIVE);
        int totalInactive = timeSlotDAO.countByStatus(STATUS_INACTIVE);
        int totalAll = totalActive + totalInactive;

        return new TimeSlotPageResult(
                items, currentPage, PAGE_SIZE, totalItems, totalPages, offset,
                totalAll, totalActive, totalInactive, keyword, status);
    }

    public SaveResult createTimeSlot(String rawName, String rawStartTime, String rawEndTime, String rawStatus) {
        Map<String, String> errors = new LinkedHashMap<>();
        TimeSlot candidate = validateAndBuild(rawName, rawStartTime, rawEndTime, rawStatus, errors);
        if (!errors.isEmpty()) {
            return SaveResult.invalidFields(errors);
        }

        try {
            if (timeSlotDAO.existsByName(candidate.getName(), null)) {
                errors.put("name", "Tên khung giờ này đã tồn tại. Vui lòng nhập tên khác.");
                return SaveResult.invalidFields(errors);
            }
            if (timeSlotDAO.existsExactTimeRange(candidate.getStartTime(), candidate.getEndTime(), null)) {
                errors.put("startTime", "Khung giờ có thời gian bắt đầu và kết thúc này đã tồn tại.");
                return SaveResult.invalidFields(errors);
            }
            if (timeSlotDAO.existsOverlappingSlot(candidate.getStartTime(), candidate.getEndTime(), null)) {
                errors.put("startTime", "Khung giờ bị chồng lấn với một khung giờ khác trong hệ thống.");
                return SaveResult.invalidFields(errors);
            }

            timeSlotDAO.insert(candidate);
            return SaveResult.ok();
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                errors.put("startTime", "Khung giờ này đã tồn tại trong hệ thống.");
                return SaveResult.invalidFields(errors);
            }
            return SaveResult.systemError("Không thể thêm khung giờ do lỗi cơ sở dữ liệu.");
        }
    }

    public SaveResult updateTimeSlot(int id, String rawName, String rawStartTime, String rawEndTime, String rawStatus) {
        if (id <= 0) {
            return SaveResult.notFound("Mã khung giờ không hợp lệ.");
        }

        TimeSlot existing;
        try {
            existing = timeSlotDAO.findById(id);
            if (existing == null) {
                return SaveResult.notFound("Không tìm thấy khung giờ cần chỉnh sửa.");
            }
        } catch (SQLException e) {
            return SaveResult.systemError("Không thể tải thông tin khung giờ hiện tại.");
        }

        Map<String, String> errors = new LinkedHashMap<>();
        TimeSlot candidate = validateAndBuild(rawName, rawStartTime, rawEndTime, rawStatus, errors);
        if (!errors.isEmpty()) {
            return SaveResult.invalidFields(errors);
        }

        try {
            boolean timeChanged = !candidate.getStartTime().equals(existing.getStartTime())
                    || !candidate.getEndTime().equals(existing.getEndTime());
            if (timeChanged && timeSlotDAO.hasRelatedBooking(id)) {
                errors.put("startTime", MSG_TIME_LOCKED_BY_BOOKING);
                return SaveResult.invalidFields(errors);
            }

            if (timeSlotDAO.existsByName(candidate.getName(), id)) {
                errors.put("name", "Tên khung giờ này đã trùng với khung giờ khác.");
                return SaveResult.invalidFields(errors);
            }
            if (timeSlotDAO.existsExactTimeRange(candidate.getStartTime(), candidate.getEndTime(), id)) {
                errors.put("startTime", "Khung giờ có thời gian bắt đầu và kết thúc này đã tồn tại.");
                return SaveResult.invalidFields(errors);
            }
            if (timeSlotDAO.existsOverlappingSlot(candidate.getStartTime(), candidate.getEndTime(), id)) {
                errors.put("startTime", "Khung giờ sau chỉnh sửa bị chồng lấn với một khung giờ khác.");
                return SaveResult.invalidFields(errors);
            }

            candidate.setId(id);
            boolean updated = timeSlotDAO.update(candidate);
            if (!updated) {
                return SaveResult.notFound("Khung giờ không còn tồn tại để cập nhật.");
            }
            return SaveResult.ok();
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                errors.put("startTime", "Khung giờ này đã trùng với khung giờ khác.");
                return SaveResult.invalidFields(errors);
            }
            return SaveResult.systemError("Không thể cập nhật khung giờ do lỗi cơ sở dữ liệu.");
        }
    }

    public ActionResult deleteTimeSlot(int id) {
        if (id <= 0) {
            return ActionResult.notFound("Mã khung giờ không hợp lệ.");
        }
        try {
            TimeSlot existing = timeSlotDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy khung giờ cần xóa.");
            }

            if (timeSlotDAO.hasRelatedBooking(id) || timeSlotDAO.hasRelatedBusinessData(id)) {
                return ActionResult.fail(MSG_DELETE_IN_USE);
            }

            boolean deleted = timeSlotDAO.delete(id);
            if (!deleted) {
                return ActionResult.notFound("Khung giờ không còn tồn tại.");
            }
            return ActionResult.ok("Xóa khung giờ thành công.");
        } catch (SQLException e) {
            if (e.getErrorCode() == 1451 || "23000".equals(e.getSQLState())) {
                return ActionResult.fail(MSG_DELETE_IN_USE);
            }
            return ActionResult.fail("Không thể xóa khung giờ do lỗi cơ sở dữ liệu.");
        }
    }

    public ActionResult toggleStatus(int id) {
        if (id <= 0) {
            return ActionResult.notFound("Mã khung giờ không hợp lệ.");
        }
        try {
            TimeSlot existing = timeSlotDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy khung giờ cần thay đổi trạng thái.");
            }
            String nextStatus = STATUS_ACTIVE.equals(existing.getStatus()) ? STATUS_INACTIVE : STATUS_ACTIVE;
            timeSlotDAO.updateStatus(id, nextStatus);
            return ActionResult.ok("Cập nhật trạng thái khung giờ thành công.");
        } catch (SQLException e) {
            return ActionResult.fail("Không thể cập nhật trạng thái khung giờ do lỗi cơ sở dữ liệu.");
        }
    }

    private TimeSlot validateAndBuild(String rawName, String rawStartTime, String rawEndTime,
                                      String rawStatus, Map<String, String> errors) {
        String name = rawName != null ? rawName.trim().replaceAll("\\s+", " ") : "";
        if (name.isEmpty()) {
            errors.put("name", "Vui lòng nhập tên khung giờ.");
        } else if (name.length() < 2 || name.length() > 100) {
            errors.put("name", "Tên khung giờ phải từ 2 đến 100 ký tự.");
        }

        LocalTime startTime = parseStrictTime(rawStartTime, "startTime", "Vui lòng nhập giờ bắt đầu hợp lệ (HH:mm).", errors);
        LocalTime endTime = parseStrictTime(rawEndTime, "endTime", "Vui lòng nhập giờ kết thúc hợp lệ (HH:mm).", errors);

        if (startTime != null && endTime != null) {
            if (!startTime.isBefore(endTime)) {
                errors.put("endTime", "Giờ kết thúc phải lớn hơn giờ bắt đầu và khung giờ không được vượt qua ngày hôm sau.");
            }
        }

        String status = normalizeStrictStatus(rawStatus);
        if (status == null) {
            errors.put("status", "Trạng thái khung giờ chỉ chấp nhận Đang sử dụng hoặc Ngừng sử dụng.");
        }

        TimeSlot slot = new TimeSlot();
        slot.setName(name);
        slot.setStartTime(startTime);
        slot.setEndTime(endTime);
        slot.setStatus(status);
        return slot;
    }

    private LocalTime parseStrictTime(String raw, String fieldKey, String invalidMsg, Map<String, String> errors) {
        if (raw == null || raw.isBlank()) {
            errors.put(fieldKey, invalidMsg);
            return null;
        }
        String trimmed = raw.trim();
        if (trimmed.startsWith("24:")) {
            errors.put(fieldKey, "Khung giờ không được vượt qua mốc cuối ngày (23:59).");
            return null;
        }
        try {
            LocalTime parsed = LocalTime.parse(trimmed);
            return parsed.withSecond(0).withNano(0);
        } catch (DateTimeParseException e) {
            errors.put(fieldKey, invalidMsg);
            return null;
        }
    }

    private String normalizeFilterStatus(String rawStatus) {
        String strict = normalizeStrictStatus(rawStatus);
        return strict != null ? strict : "";
    }

    private String normalizeStrictStatus(String rawStatus) {
        if (rawStatus == null) {
            return null;
        }
        String trimmed = rawStatus.trim().toUpperCase(Locale.ROOT);
        if (STATUS_ACTIVE.equals(trimmed) || STATUS_INACTIVE.equals(trimmed)) {
            return trimmed;
        }
        return null;
    }

    private int parsePage(String rawPage) {
        if (rawPage == null || rawPage.isBlank()) {
            return 1;
        }
        try {
            return Math.max(1, Integer.parseInt(rawPage.trim()));
        } catch (NumberFormatException e) {
            return 1;
        }
    }
}
