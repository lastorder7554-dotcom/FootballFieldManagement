package com.football.service;

import com.football.dao.FieldDAO;
import com.football.dao.FieldTypeDAO;
import com.football.model.FieldType;
import com.football.model.FootballField;
import com.football.util.FileUploadUtil;
import com.football.util.FileUploadUtil.UploadResult;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;
import javax.servlet.http.Part;

/**
 * Tầng nghiệp vụ xử lý Quản lý sân bóng dành cho Admin, Staff và giao diện công khai Khách hàng.
 */
public class FieldService {

    public static final int ADMIN_PAGE_SIZE = 10;
    public static final int PUBLIC_PAGE_SIZE = 9;

    public static final String STATUS_ACTIVE = "ACTIVE";
    public static final String STATUS_MAINTENANCE = "MAINTENANCE";
    public static final String STATUS_INACTIVE = "INACTIVE";

    public static final String MSG_DELETE_HAS_DATA =
            "Không thể xóa sân bóng vì sân đã phát sinh dữ liệu nghiệp vụ. Vui lòng chuyển sân sang trạng thái ngừng hoạt động.";

    public static final String MSG_FUTURE_BOOKING_CONFLICT =
            "Không thể chuyển sân bóng sang trạng thái Bảo trì hoặc Ngừng hoạt động vì sân vẫn còn đơn đặt sân đang có hiệu lực trong tương lai. Vui lòng xử lý các đơn liên quan trước.";

    private static final Pattern CODE_PATTERN = Pattern.compile("^[A-Z0-9_-]{2,20}$");

    private final FieldDAO fieldDAO;
    private final FieldTypeDAO fieldTypeDAO;

    public FieldService() {
        this.fieldDAO = new FieldDAO();
        this.fieldTypeDAO = new FieldTypeDAO();
    }

    /**
     * Kết quả phân trang danh sách sân bóng kèm thống kê tổng quan.
     */
    public static class FieldPageResult {

        private final List<FootballField> items;
        private final int currentPage;
        private final int pageSize;
        private final int totalItems;
        private final int totalPages;
        private final int offset;
        private final int totalAll;
        private final int totalActive;
        private final int totalMaintenance;
        private final int totalInactive;
        private final String keyword;
        private final Integer fieldTypeId;
        private final String status;

        public FieldPageResult(List<FootballField> items, int currentPage, int pageSize,
                               int totalItems, int totalPages, int offset,
                               int totalAll, int totalActive, int totalMaintenance, int totalInactive,
                               String keyword, Integer fieldTypeId, String status) {
            this.items = items != null ? Collections.unmodifiableList(items) : Collections.emptyList();
            this.currentPage = currentPage;
            this.pageSize = pageSize;
            this.totalItems = totalItems;
            this.totalPages = totalPages;
            this.offset = offset;
            this.totalAll = totalAll;
            this.totalActive = totalActive;
            this.totalMaintenance = totalMaintenance;
            this.totalInactive = totalInactive;
            this.keyword = keyword;
            this.fieldTypeId = fieldTypeId;
            this.status = status;
        }

        public List<FootballField> getItems() {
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

        public int getTotalMaintenance() {
            return totalMaintenance;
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

        public String getStatus() {
            return status;
        }
    }

    /**
     * Kết quả lưu (thêm mới hoặc cập nhật) sân bóng.
     */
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
            return new SaveResult(false, false, "Vui lòng kiểm tra lại các thông tin sân bóng chưa hợp lệ.", errors);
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

    /**
     * Kết quả thao tác xóa hoặc cập nhật trạng thái sân bóng.
     */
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

    public FootballField findById(int id) throws SQLException {
        return enrichDisplayImage(fieldDAO.findById(id));
    }

    public FootballField findPublicById(int id) throws SQLException {
        return enrichDisplayImage(fieldDAO.findPublicById(id));
    }

    public List<FootballField> getFeaturedPublicFields(int limit) throws SQLException {
        List<FootballField> items = fieldDAO.findFeaturedPublic(limit);
        for (FootballField item : items) {
            enrichDisplayImage(item);
        }
        return items;
    }

    public List<FieldType> findAllFieldTypes() throws SQLException {
        return fieldTypeDAO.findAll();
    }

    public List<FieldType> findAllActiveFieldTypes() throws SQLException {
        return fieldTypeDAO.findAllActive();
    }

    /**
     * Danh sách sân bóng phân trang dành cho Admin và Staff (10 bản ghi/trang).
     */
    public FieldPageResult getManagementPagedList(String rawKeyword, String rawFieldTypeId,
                                                  String rawStatus, String rawPage) throws SQLException {
        String keyword = rawKeyword != null ? rawKeyword.trim() : "";
        Integer fieldTypeId = parsePositiveIntOrNull(rawFieldTypeId);
        String status = normalizeFilterStatus(rawStatus);

        int totalItems = fieldDAO.count(keyword, fieldTypeId, status);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / ADMIN_PAGE_SIZE));

        int currentPage = parsePage(rawPage);
        if (currentPage > totalPages) {
            currentPage = totalPages;
        }
        int offset = (currentPage - 1) * ADMIN_PAGE_SIZE;

        List<FootballField> items = fieldDAO.search(keyword, fieldTypeId, status, offset, ADMIN_PAGE_SIZE);
        for (FootballField item : items) {
            enrichDisplayImage(item);
        }

        int totalActive = fieldDAO.countByStatus(STATUS_ACTIVE);
        int totalMaintenance = fieldDAO.countByStatus(STATUS_MAINTENANCE);
        int totalInactive = fieldDAO.countByStatus(STATUS_INACTIVE);
        int totalAll = totalActive + totalMaintenance + totalInactive;

        return new FieldPageResult(
                items, currentPage, ADMIN_PAGE_SIZE, totalItems, totalPages, offset,
                totalAll, totalActive, totalMaintenance, totalInactive,
                keyword, fieldTypeId, status);
    }

    /**
     * Danh sách sân bóng công khai dành cho Khách hàng và Khách chưa đăng nhập (9 sân/trang).
     * Chỉ lấy sân ACTIVE thuộc loại sân ACTIVE.
     */
    public FieldPageResult getPublicPagedList(String rawKeyword, String rawFieldTypeId, String rawPage)
            throws SQLException {
        String keyword = rawKeyword != null ? rawKeyword.trim() : "";
        Integer fieldTypeId = parsePositiveIntOrNull(rawFieldTypeId);

        int totalItems = fieldDAO.countPublic(keyword, fieldTypeId);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PUBLIC_PAGE_SIZE));

        int currentPage = parsePage(rawPage);
        if (currentPage > totalPages) {
            currentPage = totalPages;
        }
        int offset = (currentPage - 1) * PUBLIC_PAGE_SIZE;

        List<FootballField> items = fieldDAO.searchPublic(keyword, fieldTypeId, offset, PUBLIC_PAGE_SIZE);
        for (FootballField item : items) {
            enrichDisplayImage(item);
        }

        return new FieldPageResult(
                items, currentPage, PUBLIC_PAGE_SIZE, totalItems, totalPages, offset,
                totalItems, totalItems, 0, 0,
                keyword, fieldTypeId, STATUS_ACTIVE);
    }

    /**
     * Nghiệp vụ thêm mới sân bóng (hỗ trợ tải ảnh tùy chọn).
     */
    public SaveResult createField(String rawCode, String rawName, String rawFieldTypeId,
                                  String rawDescription, String rawStatus, Part imagePart) {
        Map<String, String> errors = new LinkedHashMap<>();
        FootballField candidate = validateTextInputs(rawCode, rawName, rawFieldTypeId, rawDescription, rawStatus, errors);

        // Kiểm tra trước định dạng/dung lượng ảnh nếu người dùng có chọn ảnh, nhưng chỉ ghi xuống đĩa khi dữ liệu chữ hợp lệ
        boolean hasUpload = FileUploadUtil.hasUploadedFile(imagePart);
        if (!errors.isEmpty()) {
            if (hasUpload && imagePart.getSize() > FileUploadUtil.MAX_IMAGE_BYTES) {
                errors.put("image", "Dung lượng hình ảnh không được vượt quá 5 MB.");
            }
            return SaveResult.invalidFields(errors);
        }

        String newlySavedImageName = null;
        try {
            // 1. Kiểm tra loại sân phải tồn tại và đang ACTIVE khi tạo mới
            FieldType selectedType = fieldTypeDAO.findById(candidate.getFieldTypeId());
            if (selectedType == null) {
                errors.put("fieldTypeId", "Loại sân bóng được chọn không tồn tại trong hệ thống.");
            } else if (!FieldTypeService.STATUS_ACTIVE.equals(selectedType.getStatus())) {
                errors.put("fieldTypeId", "Không thể thêm sân mới thuộc loại sân đang ngừng hoạt động.");
            }

            // 2. Kiểm tra trùng mã sân và tên sân
            if (fieldDAO.existsByCode(candidate.getFieldCode())) {
                errors.put("code", "Mã sân bóng này đã tồn tại. Vui lòng nhập mã sân khác.");
            }
            if (fieldDAO.existsByName(candidate.getName())) {
                errors.put("name", "Tên sân bóng này đã tồn tại. Vui lòng nhập tên sân khác.");
            }

            if (!errors.isEmpty()) {
                return SaveResult.invalidFields(errors);
            }

            // 3. Kiểm tra và lưu hình ảnh (nếu có)
            UploadResult uploadResult = FileUploadUtil.validateAndSaveFieldImage(imagePart);
            if (!uploadResult.isSuccess()) {
                errors.put("image", uploadResult.getErrorMessage());
                return SaveResult.invalidFields(errors);
            }
            if (!uploadResult.isEmpty()) {
                newlySavedImageName = uploadResult.getStoredFileName();
                candidate.setImageUrl(newlySavedImageName);
            }

            candidate.setBasePrice(BigDecimal.ZERO);
            fieldDAO.insert(candidate);
            return SaveResult.ok();

        } catch (SQLException e) {
            if (newlySavedImageName != null) {
                FileUploadUtil.deleteUploadedFileQuietly(newlySavedImageName);
            }
            return mapDuplicateOrSystemError(e, errors, "Không thể thêm sân bóng do lỗi cơ sở dữ liệu.");
        }
    }

    /**
     * Nghiệp vụ cập nhật thông tin sân bóng, quản lý thay thế hình ảnh và kiểm tra đơn đặt tương lai.
     */
    public SaveResult updateField(int id, String rawCode, String rawName, String rawFieldTypeId,
                                  String rawDescription, String rawStatus, Part imagePart) {
        if (id <= 0) {
            return SaveResult.notFound("Mã định danh sân bóng không hợp lệ.");
        }

        FootballField existing;
        try {
            existing = fieldDAO.findById(id);
            if (existing == null) {
                return SaveResult.notFound("Không tìm thấy sân bóng cần chỉnh sửa.");
            }
        } catch (SQLException e) {
            return SaveResult.systemError("Không thể tải thông tin sân bóng hiện tại từ cơ sở dữ liệu.");
        }

        Map<String, String> errors = new LinkedHashMap<>();
        FootballField candidate = validateTextInputs(rawCode, rawName, rawFieldTypeId, rawDescription, rawStatus, errors);
        boolean hasUpload = FileUploadUtil.hasUploadedFile(imagePart);
        if (!errors.isEmpty()) {
            if (hasUpload && imagePart.getSize() > FileUploadUtil.MAX_IMAGE_BYTES) {
                errors.put("image", "Dung lượng hình ảnh không được vượt quá 5 MB.");
            }
            return SaveResult.invalidFields(errors);
        }

        String newlySavedImageName = null;
        try {
            // 1. Kiểm tra loại sân: cho phép giữ nguyên loại sân hiện tại nếu sân cũ đang thuộc loại sân INACTIVE,
            //    nhưng tuyệt đối không cho phép chuyển sân sang một loại sân INACTIVE khác
            FieldType selectedType = fieldTypeDAO.findById(candidate.getFieldTypeId());
            if (selectedType == null) {
                errors.put("fieldTypeId", "Loại sân bóng được chọn không tồn tại trong hệ thống.");
            } else if (!FieldTypeService.STATUS_ACTIVE.equals(selectedType.getStatus())
                    && !candidate.getFieldTypeId().equals(existing.getFieldTypeId())) {
                errors.put("fieldTypeId", "Không được chuyển sân bóng sang loại sân đang ngừng hoạt động.");
            }

            // 2. Kiểm tra trùng mã sân và tên sân (loại trừ chính bản ghi hiện tại)
            if (fieldDAO.existsByCodeExceptId(candidate.getFieldCode(), id)) {
                errors.put("code", "Mã sân bóng này đã thuộc về một sân khác.");
            }
            if (fieldDAO.existsByNameExceptId(candidate.getName(), id)) {
                errors.put("name", "Tên sân bóng này đã thuộc về một sân khác.");
            }

            // 3. Nếu chuyển trạng thái sang MAINTENANCE hoặc INACTIVE, kiểm tra đơn đặt sân tương lai đang hiệu lực
            if ((STATUS_MAINTENANCE.equals(candidate.getStatus()) || STATUS_INACTIVE.equals(candidate.getStatus()))
                    && !candidate.getStatus().equals(existing.getStatus())
                    && fieldDAO.hasActiveFutureBookings(id)) {
                errors.put("status", MSG_FUTURE_BOOKING_CONFLICT);
            }

            if (!errors.isEmpty()) {
                return SaveResult.invalidFields(errors);
            }

            // 4. Xử lý hình ảnh: giữ ảnh cũ nếu không chọn ảnh mới; nếu chọn ảnh mới thì lưu ảnh mới trước
            String previousImage = existing.getImageUrl();
            UploadResult uploadResult = FileUploadUtil.validateAndSaveFieldImage(imagePart);
            if (!uploadResult.isSuccess()) {
                errors.put("image", uploadResult.getErrorMessage());
                return SaveResult.invalidFields(errors);
            }
            if (uploadResult.isEmpty()) {
                candidate.setImageUrl(previousImage);
            } else {
                newlySavedImageName = uploadResult.getStoredFileName();
                candidate.setImageUrl(newlySavedImageName);
            }

            candidate.setId(id);
            boolean updated = fieldDAO.update(candidate);
            if (!updated) {
                if (newlySavedImageName != null) {
                    FileUploadUtil.deleteUploadedFileQuietly(newlySavedImageName);
                }
                return SaveResult.notFound("Sân bóng không còn tồn tại để cập nhật.");
            }

            // Chỉ xóa ảnh cũ sau khi cập nhật database thành công (và không bao giờ xóa ảnh mặc định)
            if (newlySavedImageName != null && previousImage != null && !previousImage.equals(newlySavedImageName)) {
                FileUploadUtil.deleteUploadedFileQuietly(previousImage);
            }
            return SaveResult.ok();

        } catch (SQLException e) {
            if (newlySavedImageName != null) {
                FileUploadUtil.deleteUploadedFileQuietly(newlySavedImageName);
            }
            return mapDuplicateOrSystemError(e, errors, "Không thể cập nhật thông tin sân bóng do lỗi cơ sở dữ liệu.");
        }
    }

    /**
     * Nghiệp vụ thay đổi nhanh trạng thái sân bóng (ACTIVE / MAINTENANCE / INACTIVE).
     */
    public ActionResult updateStatus(int id, String rawStatus) {
        if (id <= 0) {
            return ActionResult.notFound("Mã sân bóng không hợp lệ.");
        }
        String targetStatus = normalizeStrictStatus(rawStatus);
        if (targetStatus == null) {
            return ActionResult.fail("Trạng thái sân bóng được chọn không hợp lệ.");
        }

        try {
            FootballField existing = fieldDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy sân bóng cần thay đổi trạng thái.");
            }
            if (targetStatus.equals(existing.getStatus())) {
                return ActionResult.ok("Cập nhật trạng thái sân bóng thành công.");
            }

            if ((STATUS_MAINTENANCE.equals(targetStatus) || STATUS_INACTIVE.equals(targetStatus))
                    && fieldDAO.hasActiveFutureBookings(id)) {
                return ActionResult.fail(MSG_FUTURE_BOOKING_CONFLICT);
            }

            boolean updated = fieldDAO.updateStatus(id, targetStatus);
            if (!updated) {
                return ActionResult.notFound("Không thể cập nhật trạng thái vì sân bóng không còn tồn tại.");
            }
            return ActionResult.ok("Cập nhật trạng thái sân bóng thành công.");
        } catch (SQLException e) {
            return ActionResult.fail("Đã xảy ra lỗi khi cập nhật trạng thái sân bóng.");
        }
    }

    /**
     * Nghiệp vụ xóa sân bóng: chỉ cho phép xóa vật lý nếu sân chưa phát sinh bất kỳ dữ liệu nghiệp vụ nào.
     */
    public ActionResult deleteField(int id) {
        if (id <= 0) {
            return ActionResult.notFound("Mã sân bóng không hợp lệ.");
        }

        try {
            FootballField existing = fieldDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy sân bóng cần xóa.");
            }

            if (fieldDAO.hasBooking(id) || fieldDAO.hasRelatedBusinessData(id)) {
                return ActionResult.fail(MSG_DELETE_HAS_DATA);
            }

            boolean deleted = fieldDAO.delete(id);
            if (!deleted) {
                return ActionResult.notFound("Sân bóng không còn tồn tại.");
            }

            FileUploadUtil.deleteUploadedFileQuietly(existing.getImageUrl());
            return ActionResult.ok("Xóa sân bóng thành công.");

        } catch (SQLException e) {
            if (e.getErrorCode() == 1451 || "23000".equals(e.getSQLState())) {
                return ActionResult.fail(MSG_DELETE_HAS_DATA);
            }
            return ActionResult.fail("Không thể xóa sân bóng do lỗi cơ sở dữ liệu.");
        }
    }

    private FootballField validateTextInputs(String rawCode, String rawName, String rawFieldTypeId,
                                             String rawDescription, String rawStatus, Map<String, String> errors) {
        String code = rawCode != null ? rawCode.trim().toUpperCase(Locale.ROOT) : "";
        if (code.isEmpty()) {
            errors.put("code", "Vui lòng nhập mã sân bóng.");
        } else if (code.length() < 2 || code.length() > 20) {
            errors.put("code", "Mã sân bóng phải có độ dài từ 2 đến 20 ký tự.");
        } else if (!CODE_PATTERN.matcher(code).matches()) {
            errors.put("code", "Mã sân bóng chỉ được chứa chữ cái không dấu, chữ số, dấu gạch ngang (-) và gạch dưới (_).");
        }

        String name = rawName != null ? rawName.trim() : "";
        if (name.isEmpty()) {
            errors.put("name", "Vui lòng nhập tên sân bóng.");
        } else if (name.length() < 2 || name.length() > 100) {
            errors.put("name", "Tên sân bóng phải có độ dài từ 2 đến 100 ký tự.");
        }

        Integer fieldTypeId = parsePositiveIntOrNull(rawFieldTypeId);
        if (fieldTypeId == null) {
            errors.put("fieldTypeId", "Vui lòng chọn loại sân bóng.");
        }

        String description = rawDescription != null ? rawDescription.trim() : "";
        if (description.length() > 2000) {
            errors.put("description", "Mô tả sân bóng không được vượt quá 2000 ký tự.");
        }

        String status = normalizeStrictStatus(rawStatus);
        if (status == null) {
            errors.put("status", "Trạng thái sân bóng chỉ chấp nhận Đang hoạt động, Đang bảo trì hoặc Ngừng hoạt động.");
        }

        FootballField field = new FootballField();
        field.setFieldCode(code);
        field.setName(name);
        field.setFieldTypeId(fieldTypeId);
        field.setDescription(description.isEmpty() ? null : description);
        field.setStatus(status);
        return field;
    }

    private SaveResult mapDuplicateOrSystemError(SQLException e, Map<String, String> errors, String fallbackMsg) {
        if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
            String msg = e.getMessage() != null ? e.getMessage().toLowerCase(Locale.ROOT) : "";
            if (msg.contains("uk_football_fields_code") || msg.contains("field_code")) {
                errors.put("code", "Mã sân bóng này đã tồn tại trong hệ thống.");
                return SaveResult.invalidFields(errors);
            }
            if (msg.contains("uk_football_fields_name") || msg.contains("name")) {
                errors.put("name", "Tên sân bóng này đã tồn tại trong hệ thống.");
                return SaveResult.invalidFields(errors);
            }
            return SaveResult.systemError("Dữ liệu sân bóng bị trùng lặp hoặc không thỏa mãn ràng buộc hệ thống.");
        }
        return SaveResult.systemError(fallbackMsg);
    }

    private FootballField enrichDisplayImage(FootballField field) {
        if (field != null) {
            field.setDisplayImagePath(FileUploadUtil.resolveDisplayImagePath(field.getImageUrl()));
        }
        return field;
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
        if (STATUS_ACTIVE.equals(trimmed)
                || STATUS_MAINTENANCE.equals(trimmed)
                || STATUS_INACTIVE.equals(trimmed)) {
            return trimmed;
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
            int parsed = Integer.parseInt(rawPage.trim());
            return Math.max(1, parsed);
        } catch (NumberFormatException e) {
            return 1;
        }
    }
}
