package com.football.service;

import com.football.dao.FieldTypeDAO;
import com.football.dao.PricingRuleDAO;
import com.football.dao.TimeSlotDAO;
import com.football.model.FieldType;
import com.football.model.FootballField;
import com.football.model.PricingRule;
import com.football.model.TimeSlot;
import com.football.util.CurrencyUtil;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.SQLException;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Tầng nghiệp vụ xử lý Quản lý bảng giá thuê sân (/admin/pricing) và cung cấp các phương thức
 * tra cứu giá / tính tổng tiền nhiều khung giờ bằng BigDecimal dùng chung cho Prompt 09 & Prompt 10.
 */
public class PricingService {

    public static final int PAGE_SIZE = 10;
    public static final String STATUS_ACTIVE = "ACTIVE";
    public static final String STATUS_INACTIVE = "INACTIVE";
    public static final String DAY_TYPE_WEEKDAY = "WEEKDAY";
    public static final String DAY_TYPE_WEEKEND = "WEEKEND";

    private static final BigDecimal MAX_ALLOWED_PRICE = new BigDecimal("9999999999.99");

    private final PricingRuleDAO pricingRuleDAO;
    private final FieldTypeDAO fieldTypeDAO;
    private final TimeSlotDAO timeSlotDAO;

    public PricingService() {
        this.pricingRuleDAO = new PricingRuleDAO();
        this.fieldTypeDAO = new FieldTypeDAO();
        this.timeSlotDAO = new TimeSlotDAO();
    }

    /**
     * Kết quả phân trang danh sách bảng giá dành cho Admin.
     */
    public static class PricingPageResult {

        private final List<PricingRule> items;
        private final int currentPage;
        private final int pageSize;
        private final int totalItems;
        private final int totalPages;
        private final int offset;
        private final int totalAll;
        private final int totalActive;
        private final int totalInactive;
        private final String keyword;
        private final Integer fieldTypeId;
        private final Integer timeSlotId;
        private final String dayType;
        private final String status;

        public PricingPageResult(List<PricingRule> items, int currentPage, int pageSize,
                                 int totalItems, int totalPages, int offset,
                                 int totalAll, int totalActive, int totalInactive,
                                 String keyword, Integer fieldTypeId, Integer timeSlotId,
                                 String dayType, String status) {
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
            this.fieldTypeId = fieldTypeId;
            this.timeSlotId = timeSlotId;
            this.dayType = dayType;
            this.status = status;
        }

        public List<PricingRule> getItems() {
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

        public Integer getFieldTypeId() {
            return fieldTypeId;
        }

        public Integer getTimeSlotId() {
            return timeSlotId;
        }

        public String getDayType() {
            return dayType;
        }

        public String getStatus() {
            return status;
        }
    }

    /**
     * Một dòng ma trận giá theo khung giờ (Ngày thường & Cuối tuần) hiển thị trên trang chi tiết sân.
     */
    public static class SlotPricingRow {

        private final TimeSlot timeSlot;
        private final BigDecimal weekdayPrice;
        private final BigDecimal weekendPrice;

        public SlotPricingRow(TimeSlot timeSlot, BigDecimal weekdayPrice, BigDecimal weekendPrice) {
            this.timeSlot = timeSlot;
            this.weekdayPrice = weekdayPrice;
            this.weekendPrice = weekendPrice;
        }

        public TimeSlot getTimeSlot() {
            return timeSlot;
        }

        public BigDecimal getWeekdayPrice() {
            return weekdayPrice;
        }

        public BigDecimal getWeekendPrice() {
            return weekendPrice;
        }

        public String getWeekdayPriceFormatted() {
            return weekdayPrice != null ? CurrencyUtil.formatVnd(weekdayPrice) : "Chưa cập nhật giá";
        }

        public String getWeekendPriceFormatted() {
            return weekendPrice != null ? CurrencyUtil.formatVnd(weekendPrice) : "Chưa cập nhật giá";
        }
    }

    /**
     * Tổng hợp bảng giá công khai của một loại sân bóng phục vụ giao diện chi tiết sân.
     */
    public static class FieldPricingSchedule {

        private final List<SlotPricingRow> rows;
        private final BigDecimal minPrice;

        public FieldPricingSchedule(List<SlotPricingRow> rows, BigDecimal minPrice) {
            this.rows = rows != null ? Collections.unmodifiableList(rows) : Collections.emptyList();
            this.minPrice = minPrice;
        }

        public List<SlotPricingRow> getRows() {
            return rows;
        }

        public BigDecimal getMinPrice() {
            return minPrice;
        }

        public String getMinPriceFormatted() {
            return CurrencyUtil.formatVnd(minPrice);
        }

        public boolean isHasPricing() {
            return minPrice != null && !rows.isEmpty();
        }
    }

    /**
     * Kết quả tính tổng tiền đặt sân nhiều khung giờ dùng chung cho Prompt 09 và Prompt 10.
     */
    public static class PriceCalculationResult {

        private final boolean valid;
        private final String dayType;
        private final BigDecimal totalAmount;
        private final Map<Integer, BigDecimal> slotPrices;
        private final String errorMessage;

        private PriceCalculationResult(boolean valid, String dayType, BigDecimal totalAmount,
                                       Map<Integer, BigDecimal> slotPrices, String errorMessage) {
            this.valid = valid;
            this.dayType = dayType;
            this.totalAmount = totalAmount;
            this.slotPrices = slotPrices != null
                    ? Collections.unmodifiableMap(slotPrices)
                    : Collections.emptyMap();
            this.errorMessage = errorMessage;
        }

        public static PriceCalculationResult ok(String dayType, BigDecimal totalAmount,
                                                Map<Integer, BigDecimal> slotPrices) {
            return new PriceCalculationResult(true, dayType, totalAmount, slotPrices, null);
        }

        public static PriceCalculationResult fail(String errorMessage) {
            return new PriceCalculationResult(false, null, BigDecimal.ZERO, Collections.emptyMap(), errorMessage);
        }

        public boolean isValid() {
            return valid;
        }

        public String getDayType() {
            return dayType;
        }

        public BigDecimal getTotalAmount() {
            return totalAmount;
        }

        public String getTotalAmountFormatted() {
            return CurrencyUtil.formatVnd(totalAmount);
        }

        public Map<Integer, BigDecimal> getSlotPrices() {
            return slotPrices;
        }

        public String getErrorMessage() {
            return errorMessage;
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
            return new SaveResult(false, false, "Vui lòng kiểm tra lại các thông tin bảng giá chưa hợp lệ.", errors);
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

    /**
     * Xác định loại ngày từ LocalDate:
     * - Thứ Bảy, Chủ Nhật -> WEEKEND
     * - Thứ Hai đến Thứ Sáu -> WEEKDAY
     */
    public String resolveDayType(LocalDate bookingDate) {
        if (bookingDate == null) {
            throw new IllegalArgumentException("Ngày đặt sân không được để trống.");
        }
        DayOfWeek dow = bookingDate.getDayOfWeek();
        if (dow == DayOfWeek.SATURDAY || dow == DayOfWeek.SUNDAY) {
            return DAY_TYPE_WEEKEND;
        }
        return DAY_TYPE_WEEKDAY;
    }

    /**
     * Lấy cấu hình bảng giá đang hoạt động cho loại sân, khung giờ và ngày đặt cụ thể.
     * Trả về null nếu không có bảng giá hợp lệ (hoặc bảng giá/loại sân/khung giờ đang INACTIVE).
     */
    public PricingRule getApplicablePricingRule(int fieldTypeId, int timeSlotId, LocalDate bookingDate)
            throws SQLException {
        if (fieldTypeId <= 0 || timeSlotId <= 0 || bookingDate == null) {
            return null;
        }
        String dayType = resolveDayType(bookingDate);
        return pricingRuleDAO.findApplicablePrice(fieldTypeId, timeSlotId, dayType);
    }

    /**
     * Lấy đơn giá thuê (BigDecimal) đang hoạt động từ CSDL theo loại sân, khung giờ và ngày đặt.
     * Trả về null nếu chưa có bảng giá hợp lệ (hệ thống không cho phép đặt sân khi giá trả về null).
     */
    public BigDecimal getApplicablePrice(int fieldTypeId, int timeSlotId, LocalDate bookingDate)
            throws SQLException {
        PricingRule rule = getApplicablePricingRule(fieldTypeId, timeSlotId, bookingDate);
        return rule != null ? rule.getPrice() : null;
    }

    /**
     * Kiểm tra một tổ hợp loại sân, khung giờ và ngày đặt có bảng giá hợp lệ đang hoạt động hay không.
     */
    public boolean isPricingActive(int fieldTypeId, int timeSlotId, LocalDate bookingDate) throws SQLException {
        return getApplicablePrice(fieldTypeId, timeSlotId, bookingDate) != null;
    }

    /**
     * Tính tổng tiền nhiều khung giờ trong cùng một ngày đặt bằng BigDecimal (dùng chung cho Prompt 09 & 10).
     * Nếu bất kỳ khung giờ nào không có bảng giá đang hoạt động, trả về trạng thái không hợp lệ.
     */
    public PriceCalculationResult calculateTotalAmount(int fieldTypeId, LocalDate bookingDate,
                                                       Collection<Integer> timeSlotIds) throws SQLException {
        if (fieldTypeId <= 0) {
            return PriceCalculationResult.fail("Loại sân không hợp lệ.");
        }
        if (bookingDate == null) {
            return PriceCalculationResult.fail("Vui lòng chọn ngày đặt sân.");
        }
        if (timeSlotIds == null || timeSlotIds.isEmpty()) {
            return PriceCalculationResult.fail("Vui lòng chọn ít nhất một khung giờ đặt sân.");
        }

        String dayType = resolveDayType(bookingDate);
        Set<Integer> distinctSlotIds = new LinkedHashSet<>();
        for (Integer slotId : timeSlotIds) {
            if (slotId == null || slotId <= 0) {
                return PriceCalculationResult.fail("Danh sách khung giờ chứa mã không hợp lệ.");
            }
            if (!distinctSlotIds.add(slotId)) {
                return PriceCalculationResult.fail("Không được chọn trùng lặp cùng một khung giờ trong một lượt tính tiền.");
            }
        }

        BigDecimal total = BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        Map<Integer, BigDecimal> unitPrices = new LinkedHashMap<>();

        for (Integer slotId : distinctSlotIds) {
            PricingRule rule = pricingRuleDAO.findApplicablePrice(fieldTypeId, slotId, dayType);
            if (rule == null || rule.getPrice() == null || rule.getPrice().compareTo(BigDecimal.ZERO) <= 0) {
                return PriceCalculationResult.fail(
                        "Khung giờ được chọn chưa có bảng giá hợp lệ đang hoạt động. Không thể đặt sân ở khung giờ này.");
            }
            BigDecimal slotPrice = rule.getPrice().setScale(2, RoundingMode.HALF_UP);
            unitPrices.put(slotId, slotPrice);
            total = total.add(slotPrice);
        }

        return PriceCalculationResult.ok(dayType, total, unitPrices);
    }

    /**
     * Gắn mức giá tham khảo thấp nhất ("Từ ... đ/giờ") vào danh sách sân bóng để hiển thị cho khách hàng.
     */
    public void enrichMinPricesForFields(List<FootballField> fields) throws SQLException {
        if (fields == null || fields.isEmpty()) {
            return;
        }
        Map<Integer, BigDecimal> minPricesByType = pricingRuleDAO.findMinActivePricesByFieldTypes();
        for (FootballField field : fields) {
            if (field != null && field.getFieldTypeId() != null) {
                field.setMinPrice(minPricesByType.get(field.getFieldTypeId()));
            }
        }
    }

    /**
     * Dựng bảng giá công khai theo từng khung giờ hoạt động (Ngày thường & Cuối tuần) cho trang chi tiết sân.
     */
    public FieldPricingSchedule getPublicFieldPricingSchedule(int fieldTypeId) throws SQLException {
        List<PricingRule> activeRules = pricingRuleDAO.findActiveByFieldType(fieldTypeId);
        if (activeRules.isEmpty()) {
            return new FieldPricingSchedule(Collections.emptyList(), null);
        }

        Map<Integer, TimeSlot> slotMap = new LinkedHashMap<>();
        Map<Integer, BigDecimal> weekdayMap = new LinkedHashMap<>();
        Map<Integer, BigDecimal> weekendMap = new LinkedHashMap<>();
        BigDecimal minPrice = null;

        for (PricingRule rule : activeRules) {
            int slotId = rule.getTimeSlotId();
            if (!slotMap.containsKey(slotId)) {
                TimeSlot ts = new TimeSlot();
                ts.setId(slotId);
                ts.setName(rule.getTimeSlotName());
                ts.setStartTime(rule.getStartTime());
                ts.setEndTime(rule.getEndTime());
                ts.setStatus(rule.getTimeSlotStatus());
                slotMap.put(slotId, ts);
            }
            if (DAY_TYPE_WEEKDAY.equals(rule.getDayType())) {
                weekdayMap.put(slotId, rule.getPrice());
            } else if (DAY_TYPE_WEEKEND.equals(rule.getDayType())) {
                weekendMap.put(slotId, rule.getPrice());
            }
            if (rule.getPrice() != null && (minPrice == null || rule.getPrice().compareTo(minPrice) < 0)) {
                minPrice = rule.getPrice();
            }
        }

        List<SlotPricingRow> rows = new ArrayList<>();
        for (Map.Entry<Integer, TimeSlot> entry : slotMap.entrySet()) {
            Integer slotId = entry.getKey();
            rows.add(new SlotPricingRow(entry.getValue(), weekdayMap.get(slotId), weekendMap.get(slotId)));
        }
        return new FieldPricingSchedule(rows, minPrice);
    }

    public PricingRule findById(int id) throws SQLException {
        return pricingRuleDAO.findById(id);
    }

    public List<FieldType> findAllFieldTypes() throws SQLException {
        return fieldTypeDAO.findAll();
    }

    public List<TimeSlot> findAllTimeSlots() throws SQLException {
        return timeSlotDAO.findAll();
    }

    public PricingPageResult getPagedList(String rawKeyword, String rawFieldTypeId, String rawTimeSlotId,
                                          String rawDayType, String rawStatus, String rawPage) throws SQLException {
        String keyword = rawKeyword != null ? rawKeyword.trim() : "";
        Integer fieldTypeId = parsePositiveIntOrNull(rawFieldTypeId);
        Integer timeSlotId = parsePositiveIntOrNull(rawTimeSlotId);
        String dayType = normalizeFilterDayType(rawDayType);
        String status = normalizeFilterStatus(rawStatus);

        int totalItems = pricingRuleDAO.count(keyword, fieldTypeId, timeSlotId, dayType, status);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));

        int currentPage = parsePage(rawPage);
        if (currentPage > totalPages) {
            currentPage = totalPages;
        }
        int offset = (currentPage - 1) * PAGE_SIZE;

        List<PricingRule> items = pricingRuleDAO.search(
                keyword, fieldTypeId, timeSlotId, dayType, status, offset, PAGE_SIZE);
        int totalActive = pricingRuleDAO.countByStatus(STATUS_ACTIVE);
        int totalInactive = pricingRuleDAO.countByStatus(STATUS_INACTIVE);
        int totalAll = totalActive + totalInactive;

        return new PricingPageResult(
                items, currentPage, PAGE_SIZE, totalItems, totalPages, offset,
                totalAll, totalActive, totalInactive,
                keyword, fieldTypeId, timeSlotId, dayType, status);
    }

    public SaveResult createPricingRule(String rawFieldTypeId, String rawTimeSlotId, String rawDayType,
                                        String rawPrice, String rawStatus) {
        Map<String, String> errors = new LinkedHashMap<>();
        PricingRule candidate = validateInputs(rawFieldTypeId, rawTimeSlotId, rawDayType, rawPrice, rawStatus, errors);
        if (!errors.isEmpty()) {
            return SaveResult.invalidFields(errors);
        }

        try {
            verifyForeignEntitiesExist(candidate, errors);
            if (!errors.isEmpty()) {
                return SaveResult.invalidFields(errors);
            }

            if (pricingRuleDAO.existsDuplicateRule(
                    candidate.getFieldTypeId(), candidate.getTimeSlotId(), candidate.getDayType(), null)) {
                errors.put("dayType", "Bảng giá cho tổ hợp loại sân, khung giờ và loại ngày này đã tồn tại.");
                return SaveResult.invalidFields(errors);
            }

            pricingRuleDAO.insert(candidate);
            return SaveResult.ok();
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                errors.put("dayType", "Bảng giá cho tổ hợp loại sân, khung giờ và loại ngày này đã tồn tại.");
                return SaveResult.invalidFields(errors);
            }
            return SaveResult.systemError("Không thể thêm bảng giá do lỗi cơ sở dữ liệu.");
        }
    }

    public SaveResult updatePricingRule(int id, String rawFieldTypeId, String rawTimeSlotId, String rawDayType,
                                        String rawPrice, String rawStatus) {
        if (id <= 0) {
            return SaveResult.notFound("Mã bảng giá không hợp lệ.");
        }

        try {
            PricingRule existing = pricingRuleDAO.findById(id);
            if (existing == null) {
                return SaveResult.notFound("Không tìm thấy cấu hình bảng giá cần chỉnh sửa.");
            }
        } catch (SQLException e) {
            return SaveResult.systemError("Không thể tải cấu hình bảng giá hiện tại.");
        }

        Map<String, String> errors = new LinkedHashMap<>();
        PricingRule candidate = validateInputs(rawFieldTypeId, rawTimeSlotId, rawDayType, rawPrice, rawStatus, errors);
        if (!errors.isEmpty()) {
            return SaveResult.invalidFields(errors);
        }

        try {
            verifyForeignEntitiesExist(candidate, errors);
            if (!errors.isEmpty()) {
                return SaveResult.invalidFields(errors);
            }

            if (pricingRuleDAO.existsDuplicateRule(
                    candidate.getFieldTypeId(), candidate.getTimeSlotId(), candidate.getDayType(), id)) {
                errors.put("dayType", "Tổ hợp loại sân, khung giờ và loại ngày này đã trùng với một bảng giá khác.");
                return SaveResult.invalidFields(errors);
            }

            candidate.setId(id);
            boolean updated = pricingRuleDAO.update(candidate);
            if (!updated) {
                return SaveResult.notFound("Bảng giá không còn tồn tại để cập nhật.");
            }
            return SaveResult.ok();
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                errors.put("dayType", "Tổ hợp loại sân, khung giờ và loại ngày này đã trùng với một bảng giá khác.");
                return SaveResult.invalidFields(errors);
            }
            return SaveResult.systemError("Không thể cập nhật bảng giá do lỗi cơ sở dữ liệu.");
        }
    }

    public ActionResult deletePricingRule(int id) {
        if (id <= 0) {
            return ActionResult.notFound("Mã bảng giá không hợp lệ.");
        }
        try {
            PricingRule existing = pricingRuleDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy bảng giá cần xóa.");
            }
            boolean deleted = pricingRuleDAO.delete(id);
            if (!deleted) {
                return ActionResult.notFound("Bảng giá không còn tồn tại.");
            }
            return ActionResult.ok("Xóa cấu hình bảng giá thành công.");
        } catch (SQLException e) {
            return ActionResult.fail("Không thể xóa bảng giá do đang có ràng buộc dữ liệu liên quan.");
        }
    }

    public ActionResult toggleStatus(int id) {
        if (id <= 0) {
            return ActionResult.notFound("Mã bảng giá không hợp lệ.");
        }
        try {
            PricingRule existing = pricingRuleDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy bảng giá cần thay đổi trạng thái.");
            }
            String nextStatus = STATUS_ACTIVE.equals(existing.getStatus()) ? STATUS_INACTIVE : STATUS_ACTIVE;
            pricingRuleDAO.updateStatus(id, nextStatus);
            return ActionResult.ok("Cập nhật trạng thái bảng giá thành công.");
        } catch (SQLException e) {
            return ActionResult.fail("Không thể cập nhật trạng thái bảng giá do lỗi cơ sở dữ liệu.");
        }
    }

    private void verifyForeignEntitiesExist(PricingRule candidate, Map<String, String> errors) throws SQLException {
        FieldType ft = fieldTypeDAO.findById(candidate.getFieldTypeId());
        if (ft == null) {
            errors.put("fieldTypeId", "Loại sân bóng được chọn không tồn tại trong hệ thống.");
        }
        TimeSlot ts = timeSlotDAO.findById(candidate.getTimeSlotId());
        if (ts == null) {
            errors.put("timeSlotId", "Khung giờ được chọn không tồn tại trong hệ thống.");
        }
    }

    private PricingRule validateInputs(String rawFieldTypeId, String rawTimeSlotId, String rawDayType,
                                       String rawPrice, String rawStatus, Map<String, String> errors) {
        Integer fieldTypeId = parsePositiveIntOrNull(rawFieldTypeId);
        if (fieldTypeId == null) {
            errors.put("fieldTypeId", "Vui lòng chọn loại sân bóng.");
        }

        Integer timeSlotId = parsePositiveIntOrNull(rawTimeSlotId);
        if (timeSlotId == null) {
            errors.put("timeSlotId", "Vui lòng chọn khung giờ.");
        }

        String dayType = normalizeStrictDayType(rawDayType);
        if (dayType == null) {
            errors.put("dayType", "Loại ngày chỉ chấp nhận Ngày thường (WEEKDAY) hoặc Cuối tuần (WEEKEND).");
        }

        BigDecimal price = parseStrictPrice(rawPrice, errors);

        String status = normalizeStrictStatus(rawStatus);
        if (status == null) {
            errors.put("status", "Trạng thái bảng giá chỉ chấp nhận Đang áp dụng hoặc Ngừng áp dụng.");
        }

        PricingRule rule = new PricingRule();
        rule.setFieldTypeId(fieldTypeId);
        rule.setTimeSlotId(timeSlotId);
        rule.setDayType(dayType);
        rule.setPrice(price);
        rule.setStatus(status);
        return rule;
    }

    private BigDecimal parseStrictPrice(String rawPrice, Map<String, String> errors) {
        if (rawPrice == null || rawPrice.isBlank()) {
            errors.put("price", "Vui lòng nhập giá thuê sân bóng.");
            return null;
        }
        String trimmed = rawPrice.trim();
        try {
            BigDecimal parsed = new BigDecimal(trimmed);
            if (parsed.compareTo(BigDecimal.ZERO) <= 0) {
                errors.put("price", "Giá thuê sân bóng phải lớn hơn 0 VNĐ.");
                return null;
            }
            if (parsed.compareTo(MAX_ALLOWED_PRICE) > 0) {
                errors.put("price", "Giá thuê vượt quá giới hạn lưu trữ cho phép.");
                return null;
            }
            if (parsed.stripTrailingZeros().scale() > 2) {
                errors.put("price", "Giá thuê chỉ hỗ trợ tối đa 2 chữ số thập phân.");
                return null;
            }
            return parsed.setScale(2, RoundingMode.HALF_UP);
        } catch (NumberFormatException e) {
            errors.put("price", "Giá thuê phải là số tiền hợp lệ lớn hơn 0 (ví dụ: 250000).");
            return null;
        }
    }

    private String normalizeFilterDayType(String raw) {
        String strict = normalizeStrictDayType(raw);
        return strict != null ? strict : "";
    }

    private String normalizeStrictDayType(String raw) {
        if (raw == null) {
            return null;
        }
        String upper = raw.trim().toUpperCase(Locale.ROOT);
        if (DAY_TYPE_WEEKDAY.equals(upper) || DAY_TYPE_WEEKEND.equals(upper)) {
            return upper;
        }
        return null;
    }

    private String normalizeFilterStatus(String raw) {
        String strict = normalizeStrictStatus(raw);
        return strict != null ? strict : "";
    }

    private String normalizeStrictStatus(String raw) {
        if (raw == null) {
            return null;
        }
        String upper = raw.trim().toUpperCase(Locale.ROOT);
        if (STATUS_ACTIVE.equals(upper) || STATUS_INACTIVE.equals(upper)) {
            return upper;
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
