package com.football.service;

import com.football.dao.AvailabilityDAO;
import com.football.dao.AvailabilityDAO.BookedInterval;
import com.football.dao.AvailabilityDAO.RawFieldSchedule;
import com.football.dao.FieldTypeDAO;
import com.football.dao.TimeSlotDAO;
import com.football.model.FieldAvailability;
import com.football.model.FieldAvailability.SlotAvailability;
import com.football.model.FieldType;
import com.football.model.FootballField;
import com.football.model.TimeSlot;
import com.football.service.PricingService.PriceCalculationResult;
import com.football.util.FileUploadUtil;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Tầng nghiệp vụ tìm kiếm sân bóng còn trống và dựng lịch sân theo ngày.
 * Sử dụng nhất quán múi giờ Asia/Ho_Chi_Minh, giới hạn đặt trước tối đa 30 ngày
 * và tái sử dụng trực tiếp PricingService từ Prompt 08 (không sao chép logic tính giá).
 */
public class AvailabilityService {

    public static final ZoneId VIETNAM_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    public static final int MAX_ADVANCE_DAYS = 30;
    private static final DateTimeFormatter DATE_DISPLAY_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm");

    private final AvailabilityDAO availabilityDAO;
    private final FieldService fieldService;
    private final FieldTypeDAO fieldTypeDAO;
    private final TimeSlotDAO timeSlotDAO;
    private final PricingService pricingService;
    private final Clock clock;

    public AvailabilityService() {
        this(Clock.system(VIETNAM_ZONE));
    }

    public AvailabilityService(Clock clock) {
        this.availabilityDAO = new AvailabilityDAO();
        this.fieldService = new FieldService();
        this.fieldTypeDAO = new FieldTypeDAO();
        this.timeSlotDAO = new TimeSlotDAO();
        this.pricingService = new PricingService();
        this.clock = clock != null ? clock : Clock.system(VIETNAM_ZONE);
    }

    public LocalDate getToday() {
        return LocalDate.now(clock);
    }

    public LocalDate getMaxAllowedDate() {
        return getToday().plusDays(MAX_ADVANCE_DAYS);
    }

    public LocalTime getCurrentTime() {
        return LocalTime.now(clock);
    }

    /**
     * Kết quả tìm kiếm sân trống theo ngày, loại sân, khung giờ liên tiếp và tên sân.
     */
    public static class SearchAvailabilityResult {

        private final boolean valid;
        private final boolean searched;
        private final String errorMessage;
        private final Map<String, String> fieldErrors;
        private final LocalDate bookingDate;
        private final Integer fieldTypeId;
        private final Integer startSlotId;
        private final Integer endSlotId;
        private final String keyword;
        private final String dayType;
        private final List<TimeSlot> selectedSlots;
        private final List<FieldAvailability> results;

        public SearchAvailabilityResult(boolean valid, boolean searched, String errorMessage,
                                        Map<String, String> fieldErrors, LocalDate bookingDate,
                                        Integer fieldTypeId, Integer startSlotId, Integer endSlotId,
                                        String keyword, String dayType, List<TimeSlot> selectedSlots,
                                        List<FieldAvailability> results) {
            this.valid = valid;
            this.searched = searched;
            this.errorMessage = errorMessage;
            this.fieldErrors = fieldErrors != null
                    ? Collections.unmodifiableMap(fieldErrors)
                    : Collections.emptyMap();
            this.bookingDate = bookingDate;
            this.fieldTypeId = fieldTypeId;
            this.startSlotId = startSlotId;
            this.endSlotId = endSlotId;
            this.keyword = keyword != null ? keyword : "";
            this.dayType = dayType;
            this.selectedSlots = selectedSlots != null
                    ? Collections.unmodifiableList(selectedSlots)
                    : Collections.emptyList();
            this.results = results != null
                    ? Collections.unmodifiableList(results)
                    : Collections.emptyList();
        }

        public boolean isValid() {
            return valid;
        }

        public boolean isSearched() {
            return searched;
        }

        public String getErrorMessage() {
            return errorMessage;
        }

        public Map<String, String> getFieldErrors() {
            return fieldErrors;
        }

        public LocalDate getBookingDate() {
            return bookingDate;
        }

        public String getBookingDateIso() {
            return bookingDate != null ? bookingDate.toString() : "";
        }

        public String getBookingDateFormatted() {
            return bookingDate != null ? bookingDate.format(DATE_DISPLAY_FMT) : "";
        }

        public Integer getFieldTypeId() {
            return fieldTypeId;
        }

        public Integer getStartSlotId() {
            return startSlotId;
        }

        public Integer getEndSlotId() {
            return endSlotId;
        }

        public String getKeyword() {
            return keyword;
        }

        public String getDayType() {
            return dayType;
        }

        public String getDayTypeLabel() {
            if ("WEEKEND".equals(dayType)) {
                return "Cuối tuần (Thứ 7 - CN)";
            }
            if ("WEEKDAY".equals(dayType)) {
                return "Ngày thường (Thứ 2 - Thứ 6)";
            }
            return "";
        }

        public List<TimeSlot> getSelectedSlots() {
            return selectedSlots;
        }

        public String getSelectedTimeRangeFormatted() {
            if (selectedSlots.isEmpty()) {
                return "";
            }
            LocalTime start = selectedSlots.get(0).getStartTime();
            LocalTime end = selectedSlots.get(selectedSlots.size() - 1).getEndTime();
            return start.format(TIME_FMT) + " - " + end.format(TIME_FMT);
        }

        public List<FieldAvailability> getResults() {
            return results;
        }
    }

    /**
     * Kết quả lịch chi tiết từng khung giờ theo ngày của một sân bóng.
     */
    public static class FieldScheduleResult {

        private final boolean valid;
        private final boolean notFound;
        private final String errorMessage;
        private final FootballField field;
        private final LocalDate bookingDate;
        private final String dayType;
        private final List<SlotAvailability> slots;
        private final int availableCount;
        private final int bookedCount;
        private final int unavailableCount;
        private final int noPriceCount;
        private final boolean fieldBookable;

        public FieldScheduleResult(boolean valid, boolean notFound, String errorMessage,
                                   FootballField field, LocalDate bookingDate, String dayType,
                                   List<SlotAvailability> slots, int availableCount, int bookedCount,
                                   int unavailableCount, int noPriceCount, boolean fieldBookable) {
            this.valid = valid;
            this.notFound = notFound;
            this.errorMessage = errorMessage;
            this.field = field;
            this.bookingDate = bookingDate;
            this.dayType = dayType;
            this.slots = slots != null ? Collections.unmodifiableList(slots) : Collections.emptyList();
            this.availableCount = availableCount;
            this.bookedCount = bookedCount;
            this.unavailableCount = unavailableCount;
            this.noPriceCount = noPriceCount;
            this.fieldBookable = fieldBookable;
        }

        public static FieldScheduleResult notFound(String message) {
            return new FieldScheduleResult(false, true, message, null, null, null,
                    Collections.emptyList(), 0, 0, 0, 0, false);
        }

        public boolean isValid() {
            return valid;
        }

        public boolean isNotFound() {
            return notFound;
        }

        public String getErrorMessage() {
            return errorMessage;
        }

        public FootballField getField() {
            return field;
        }

        public LocalDate getBookingDate() {
            return bookingDate;
        }

        public String getBookingDateIso() {
            return bookingDate != null ? bookingDate.toString() : "";
        }

        public String getBookingDateFormatted() {
            return bookingDate != null ? bookingDate.format(DATE_DISPLAY_FMT) : "";
        }

        public String getDayType() {
            return dayType;
        }

        public String getDayTypeLabel() {
            if ("WEEKEND".equals(dayType)) {
                return "Cuối tuần (Thứ 7 - CN)";
            }
            if ("WEEKDAY".equals(dayType)) {
                return "Ngày thường (Thứ 2 - Thứ 6)";
            }
            return "";
        }

        public List<SlotAvailability> getSlots() {
            return slots;
        }

        public int getAvailableCount() {
            return availableCount;
        }

        public int getBookedCount() {
            return bookedCount;
        }

        public int getUnavailableCount() {
            return unavailableCount;
        }

        public int getNoPriceCount() {
            return noPriceCount;
        }

        public boolean isFieldBookable() {
            return fieldBookable;
        }
    }

    /**
     * Tìm kiếm danh sách sân bóng còn trống theo ngày, loại sân, khoảng khung giờ liên tiếp và tên sân.
     */
    public SearchAvailabilityResult searchAvailableFields(String rawDate, String rawFieldTypeId,
                                                          String rawStartSlotId, String rawEndSlotId,
                                                          String rawKeyword) throws SQLException {
        Map<String, String> errors = new LinkedHashMap<>();
        String keyword = rawKeyword != null ? rawKeyword.trim() : "";
        Integer fieldTypeId = parsePositiveIntOrNull(rawFieldTypeId);
        Integer startSlotId = parsePositiveIntOrNull(rawStartSlotId);
        Integer endSlotId = parsePositiveIntOrNull(rawEndSlotId);

        LocalDate today = getToday();
        LocalDate maxDate = getMaxAllowedDate();

        // 1. Kiểm tra ngày đặt sân (mặc định là ngày hiện tại Asia/Ho_Chi_Minh)
        LocalDate bookingDate = parseAndValidateDate(rawDate, today, maxDate, errors);

        // Nếu người dùng mới mở trang /fields/search mà chưa chọn khung giờ -> tự chọn khung giờ gần nhất sắp tới
        boolean explicitSearch = (rawDate != null && !rawDate.isBlank())
                || (rawStartSlotId != null && !rawStartSlotId.isBlank())
                || (rawEndSlotId != null && !rawEndSlotId.isBlank())
                || (rawFieldTypeId != null && !rawFieldTypeId.isBlank())
                || !keyword.isEmpty();

        List<TimeSlot> activeSlots = timeSlotDAO.findAllActive();
        if (activeSlots.isEmpty()) {
            return new SearchAvailabilityResult(
                    false, explicitSearch,
                    "Hệ thống hiện chưa có khung giờ hoạt động nào.",
                    errors, bookingDate != null ? bookingDate : today,
                    fieldTypeId, startSlotId, endSlotId, keyword, null,
                    Collections.emptyList(), Collections.emptyList());
        }

        if (!explicitSearch && startSlotId == null) {
            TimeSlot suggested = pickNextAvailableSlot(activeSlots, bookingDate != null ? bookingDate : today);
            if (suggested != null) {
                startSlotId = suggested.getId();
                endSlotId = suggested.getId();
            } else {
                // Nếu hôm nay đã qua khung giờ cuối cùng (sau 21:00), gợi ý ngày mai ca đầu tiên
                bookingDate = today.plusDays(1);
                startSlotId = activeSlots.get(0).getId();
                endSlotId = activeSlots.get(0).getId();
            }
        }

        if (endSlotId == null && startSlotId != null) {
            endSlotId = startSlotId;
        }

        // 2. Kiểm tra loại sân (nếu có lọc)
        if (rawFieldTypeId != null && !rawFieldTypeId.isBlank()) {
            if (fieldTypeId == null) {
                errors.put("fieldTypeId", "Loại sân được chọn không hợp lệ.");
            } else {
                FieldType ft = fieldTypeDAO.findById(fieldTypeId);
                if (ft == null || !FieldTypeService.STATUS_ACTIVE.equals(ft.getStatus())) {
                    errors.put("fieldTypeId", "Loại sân được chọn không tồn tại hoặc đang ngừng hoạt động.");
                }
            }
        }

        // 3. Kiểm tra khung giờ bắt đầu, kết thúc và tính liên tiếp
        List<TimeSlot> selectedSlots = resolveContiguousActiveSlots(activeSlots, startSlotId, endSlotId, errors);

        // 4. Kiểm tra thời gian đã qua trong ngày hiện tại
        if (bookingDate != null && !selectedSlots.isEmpty()) {
            LocalTime requestedStart = selectedSlots.get(0).getStartTime();
            if (bookingDate.equals(today) && !requestedStart.isAfter(getCurrentTime())) {
                errors.put("startSlotId",
                        "Khung giờ bạn chọn đã qua thời điểm hiện tại. Vui lòng chọn khung giờ muộn hơn hoặc ngày khác.");
            }
        }

        if (!errors.isEmpty()) {
            String firstError = errors.values().iterator().next();
            return new SearchAvailabilityResult(
                    false, true, firstError, errors,
                    bookingDate != null ? bookingDate : today,
                    fieldTypeId, startSlotId, endSlotId, keyword,
                    bookingDate != null ? pricingService.resolveDayType(bookingDate) : null,
                    selectedSlots, Collections.emptyList());
        }

        // 5. Truy vấn sân trống từ AvailabilityDAO (đã lọc ACTIVE và không trùng lịch)
        LocalTime requestedStart = selectedSlots.get(0).getStartTime();
        LocalTime requestedEnd = selectedSlots.get(selectedSlots.size() - 1).getEndTime();
        String dayType = pricingService.resolveDayType(bookingDate);

        List<FootballField> candidateFields = availabilityDAO.findAvailableFields(
                bookingDate, requestedStart, requestedEnd, fieldTypeId, keyword);

        List<Integer> selectedSlotIds = new ArrayList<>();
        for (TimeSlot s : selectedSlots) {
            selectedSlotIds.add(s.getId());
        }

        // 6. Tái sử dụng PricingService kiểm tra bảng giá hợp lệ và tính tổng tiền dự kiến
        List<FieldAvailability> availableList = new ArrayList<>();
        for (FootballField field : candidateFields) {
            PriceCalculationResult quote = pricingService.calculateTotalAmount(
                    field.getFieldTypeId(), bookingDate, selectedSlotIds);
            if (!quote.isValid()) {
                // Theo mục 4: sân không có bảng giá hợp lệ cho khung giờ yêu cầu không được xem là có thể đặt
                continue;
            }
            field.setDisplayImagePath(FileUploadUtil.resolveDisplayImagePath(field.getImageUrl()));
            availableList.add(new FieldAvailability(
                    field, bookingDate, requestedStart, requestedEnd,
                    dayType, selectedSlots, quote.getTotalAmount(), true));
        }

        return new SearchAvailabilityResult(
                true, true, null, Collections.emptyMap(),
                bookingDate, fieldTypeId, startSlotId, endSlotId,
                keyword, dayType, selectedSlots, availableList);
    }

    /**
     * Dựng lịch trạng thái toàn bộ khung giờ trong ngày của một sân bóng cụ thể.
     *
     * @param fieldId             ID sân bóng
     * @param rawDate             chuỗi ngày YYYY-MM-DD (nếu rỗng mặc định hôm nay)
     * @param allowManagementView true cho Admin/Staff (xem được cả sân bảo trì/ngừng HĐ), false cho Khách hàng/Guest
     */
    public FieldScheduleResult getFieldDailySchedule(int fieldId, String rawDate, boolean allowManagementView)
            throws SQLException {
        if (fieldId <= 0) {
            return FieldScheduleResult.notFound("Mã sân bóng không hợp lệ.");
        }

        FootballField field = allowManagementView
                ? fieldService.findById(fieldId)
                : fieldService.findPublicById(fieldId);
        if (field == null) {
            return FieldScheduleResult.notFound("Không tìm thấy sân bóng hoặc sân hiện không phục vụ công khai.");
        }

        LocalDate today = getToday();
        LocalDate maxDate = getMaxAllowedDate();
        Map<String, String> dateErrors = new LinkedHashMap<>();
        LocalDate bookingDate = parseAndValidateDate(rawDate, today, maxDate, dateErrors);

        boolean fieldBookable = FieldService.STATUS_ACTIVE.equals(field.getStatus())
                && FieldTypeService.STATUS_ACTIVE.equals(field.getFieldTypeStatus());

        if (!dateErrors.isEmpty()) {
            return new FieldScheduleResult(
                    false, false, dateErrors.values().iterator().next(),
                    field, today, pricingService.resolveDayType(today),
                    Collections.emptyList(), 0, 0, 0, 0, fieldBookable);
        }

        String dayType = pricingService.resolveDayType(bookingDate);
        RawFieldSchedule rawSchedule = availabilityDAO.findFieldSchedule(fieldId, bookingDate);
        List<BookedInterval> bookedIntervals = rawSchedule.getBookedIntervals();
        LocalTime nowTime = getCurrentTime();

        List<SlotAvailability> slotStatuses = new ArrayList<>();
        int availableCount = 0;
        int bookedCount = 0;
        int unavailableCount = 0;
        int noPriceCount = 0;

        for (TimeSlot slot : rawSchedule.getAllTimeSlots()) {
            // 1. Khung giờ ngừng sử dụng
            if (!TimeSlotService.STATUS_ACTIVE.equals(slot.getStatus())) {
                slotStatuses.add(new SlotAvailability(slot, SlotAvailability.STATUS_INACTIVE, null, false));
                unavailableCount++;
                continue;
            }

            // 2. Kiểm tra xung đột lịch đặt sân (existingStart < slot.end AND existingEnd > slot.start)
            boolean isBooked = false;
            for (BookedInterval booked : bookedIntervals) {
                if (booked.overlaps(slot.getStartTime(), slot.getEndTime())) {
                    isBooked = true;
                    break;
                }
            }
            if (isBooked) {
                slotStatuses.add(new SlotAvailability(slot, SlotAvailability.STATUS_BOOKED, null, false));
                bookedCount++;
                continue;
            }

            // 3. Kiểm tra khung giờ đã qua trên ngày hiện tại
            if (bookingDate.equals(today) && !slot.getStartTime().isAfter(nowTime)) {
                slotStatuses.add(new SlotAvailability(slot, SlotAvailability.STATUS_PAST, null, false));
                unavailableCount++;
                continue;
            }

            // 4. Tra cứu bảng giá hợp lệ từ PricingService (Prompt 08)
            BigDecimal price = pricingService.getApplicablePrice(field.getFieldTypeId(), slot.getId(), bookingDate);
            if (price == null) {
                slotStatuses.add(new SlotAvailability(slot, SlotAvailability.STATUS_NO_PRICE, null, false));
                noPriceCount++;
                continue;
            }

            // 5. Khung giờ còn trống và có bảng giá hợp lệ
            slotStatuses.add(new SlotAvailability(slot, SlotAvailability.STATUS_AVAILABLE, price, fieldBookable));
            availableCount++;
        }

        return new FieldScheduleResult(
                true, false, null, field, bookingDate, dayType,
                slotStatuses, availableCount, bookedCount, unavailableCount, noPriceCount, fieldBookable);
    }

    /**
     * Phương thức tiện ích dùng chung cho Prompt 10 kiểm tra nhanh xung đột trước khi ghi đơn đặt sân.
     */
    public boolean hasBookingConflict(int fieldId, LocalDate bookingDate,
                                      LocalTime requestedStart, LocalTime requestedEnd) throws SQLException {
        return availabilityDAO.hasBookingConflict(fieldId, bookingDate, requestedStart, requestedEnd);
    }

    private LocalDate parseAndValidateDate(String rawDate, LocalDate today, LocalDate maxDate,
                                           Map<String, String> errors) {
        if (rawDate == null || rawDate.isBlank()) {
            return today;
        }
        try {
            LocalDate parsed = LocalDate.parse(rawDate.trim());
            if (parsed.isBefore(today)) {
                errors.put("date", "Không thể chọn ngày trong quá khứ. Vui lòng chọn từ ngày hôm nay trở đi.");
                return parsed;
            }
            if (parsed.isAfter(maxDate)) {
                errors.put("date", "Chỉ hỗ trợ tìm kiếm và đặt sân trước tối đa " + MAX_ADVANCE_DAYS + " ngày.");
                return parsed;
            }
            return parsed;
        } catch (DateTimeParseException e) {
            errors.put("date", "Định dạng ngày đặt sân không hợp lệ (chuẩn YYYY-MM-DD).");
            return null;
        }
    }

    private List<TimeSlot> resolveContiguousActiveSlots(List<TimeSlot> activeSlots,
                                                        Integer startSlotId, Integer endSlotId,
                                                        Map<String, String> errors) {
        if (startSlotId == null) {
            errors.put("startSlotId", "Vui lòng chọn khung giờ bắt đầu.");
            return Collections.emptyList();
        }

        int startIdx = -1;
        int endIdx = -1;
        for (int i = 0; i < activeSlots.size(); i++) {
            TimeSlot s = activeSlots.get(i);
            if (startSlotId.equals(s.getId())) {
                startIdx = i;
            }
            if (endSlotId != null && endSlotId.equals(s.getId())) {
                endIdx = i;
            }
        }

        if (startIdx < 0) {
            errors.put("startSlotId", "Khung giờ bắt đầu không tồn tại hoặc đang ngừng sử dụng.");
            return Collections.emptyList();
        }
        if (endSlotId == null) {
            endIdx = startIdx;
        } else if (endIdx < 0) {
            errors.put("endSlotId", "Khung giờ kết thúc không tồn tại hoặc đang ngừng sử dụng.");
            return Collections.emptyList();
        }

        if (endIdx < startIdx) {
            errors.put("endSlotId", "Khung giờ kết thúc phải lớn hơn hoặc bằng khung giờ bắt đầu.");
            return Collections.emptyList();
        }

        List<TimeSlot> selected = new ArrayList<>();
        for (int i = startIdx; i <= endIdx; i++) {
            TimeSlot current = activeSlots.get(i);
            if (!selected.isEmpty()) {
                TimeSlot prev = selected.get(selected.size() - 1);
                if (!prev.getEndTime().equals(current.getStartTime())) {
                    errors.put("endSlotId",
                            "Các khung giờ được chọn phải liên tiếp nhau và không bị thiếu khoảng thời gian ở giữa.");
                    return Collections.emptyList();
                }
            }
            selected.add(current);
        }
        return selected;
    }

    private TimeSlot pickNextAvailableSlot(List<TimeSlot> activeSlots, LocalDate targetDate) {
        if (!targetDate.equals(getToday())) {
            return activeSlots.isEmpty() ? null : activeSlots.get(0);
        }
        LocalTime nowTime = getCurrentTime();
        for (TimeSlot slot : activeSlots) {
            if (slot.getStartTime() != null && slot.getStartTime().isAfter(nowTime)) {
                return slot;
            }
        }
        return null;
    }

    private Integer parsePositiveIntOrNull(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        try {
            int val = Integer.parseInt(raw.trim());
            return val > 0 ? val : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
