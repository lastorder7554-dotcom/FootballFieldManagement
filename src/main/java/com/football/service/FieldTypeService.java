package com.football.service;

import com.football.dao.FieldTypeDAO;
import com.football.model.FieldType;
import java.sql.SQLException;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Tầng nghiệp vụ xử lý Quản lý loại sân bóng (tìm kiếm, phân trang, validate, CRUD, đổi trạng thái).
 */
public class FieldTypeService {

    public static final int PAGE_SIZE = 10;
    public static final String STATUS_ACTIVE = "ACTIVE";
    public static final String STATUS_INACTIVE = "INACTIVE";
    public static final String MSG_IN_USE =
            "Không thể xóa loại sân vì đang có sân bóng sử dụng. Bạn có thể chuyển loại sân sang trạng thái ngừng hoạt động.";

    private final FieldTypeDAO fieldTypeDAO;

    public FieldTypeService() {
        this.fieldTypeDAO = new FieldTypeDAO();
    }

    /**
     * Kết quả danh sách loại sân có phân trang và số liệu thống kê tổng quan.
     */
    public static class FieldTypePageResult {

        private final List<FieldType> items;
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

        public FieldTypePageResult(List<FieldType> items, int currentPage, int pageSize,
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

        public List<FieldType> getItems() {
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

    /**
     * Kết quả thao tác thêm mới hoặc cập nhật loại sân.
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
            return new SaveResult(false, false, "Vui lòng kiểm tra lại các thông tin loại sân chưa hợp lệ.", errors);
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
     * Kết quả thao tác xóa hoặc thay đổi trạng thái loại sân.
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

    public FieldType findById(int id) throws SQLException {
        return fieldTypeDAO.findById(id);
    }

    public List<FieldType> findAllActive() throws SQLException {
        return fieldTypeDAO.findAllActive();
    }

    public FieldTypePageResult getPagedList(String rawKeyword, String rawStatus, String rawPage) throws SQLException {
        String keyword = rawKeyword != null ? rawKeyword.trim() : "";
        String status = normalizeFilterStatus(rawStatus);

        int totalItems = fieldTypeDAO.count(keyword, status);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));

        int currentPage = parsePage(rawPage);
        if (currentPage > totalPages) {
            currentPage = totalPages;
        }
        int offset = (currentPage - 1) * PAGE_SIZE;

        List<FieldType> items = fieldTypeDAO.search(keyword, status, offset, PAGE_SIZE);
        int totalAll = fieldTypeDAO.count(null, null);
        int totalActive = fieldTypeDAO.count(null, STATUS_ACTIVE);
        int totalInactive = fieldTypeDAO.count(null, STATUS_INACTIVE);

        return new FieldTypePageResult(
                items, currentPage, PAGE_SIZE, totalItems, totalPages, offset,
                totalAll, totalActive, totalInactive, keyword, status);
    }

    public SaveResult createFieldType(String rawName, String rawPlayerCount, String rawDescription, String rawStatus) {
        Map<String, String> errors = new LinkedHashMap<>();
        FieldType validated = validateAndBuild(rawName, rawPlayerCount, rawDescription, rawStatus, errors);
        if (!errors.isEmpty()) {
            return SaveResult.invalidFields(errors);
        }

        try {
            if (fieldTypeDAO.existsByName(validated.getName())) {
                errors.put("name", "Tên loại sân này đã tồn tại. Vui lòng nhập tên khác.");
                return SaveResult.invalidFields(errors);
            }
            fieldTypeDAO.insert(validated);
            return SaveResult.ok();
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                errors.put("name", "Tên loại sân này đã tồn tại trong hệ thống.");
                return SaveResult.invalidFields(errors);
            }
            return SaveResult.systemError("Không thể thêm loại sân bóng do lỗi kết nối cơ sở dữ liệu.");
        }
    }

    public SaveResult updateFieldType(int id, String rawName, String rawPlayerCount,
                                      String rawDescription, String rawStatus) {
        try {
            FieldType existing = fieldTypeDAO.findById(id);
            if (existing == null) {
                return SaveResult.notFound("Không tìm thấy loại sân bóng cần cập nhật.");
            }

            Map<String, String> errors = new LinkedHashMap<>();
            FieldType validated = validateAndBuild(rawName, rawPlayerCount, rawDescription, rawStatus, errors);
            if (!errors.isEmpty()) {
                return SaveResult.invalidFields(errors);
            }

            if (fieldTypeDAO.existsByNameExceptId(validated.getName(), id)) {
                errors.put("name", "Tên loại sân này đã trùng với một loại sân khác.");
                return SaveResult.invalidFields(errors);
            }

            validated.setId(id);
            fieldTypeDAO.update(validated);
            return SaveResult.ok();
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                Map<String, String> dupErr = new LinkedHashMap<>();
                dupErr.put("name", "Tên loại sân này đã trùng với một loại sân khác.");
                return SaveResult.invalidFields(dupErr);
            }
            return SaveResult.systemError("Không thể cập nhật loại sân bóng do lỗi kết nối cơ sở dữ liệu.");
        }
    }

    public ActionResult deleteFieldType(int id) {
        try {
            FieldType existing = fieldTypeDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy loại sân bóng cần xóa.");
            }

            if (fieldTypeDAO.isUsedByField(id)) {
                return ActionResult.fail(MSG_IN_USE);
            }

            boolean deleted = fieldTypeDAO.delete(id);
            if (!deleted) {
                return ActionResult.notFound("Không tìm thấy loại sân bóng cần xóa.");
            }
            return ActionResult.ok("Xóa loại sân bóng thành công.");
        } catch (SQLException e) {
            // Mã lỗi 1451 trên MariaDB/MySQL: vi phạm ràng buộc khóa ngoại RESTRICT
            if (e.getErrorCode() == 1451 || "23000".equals(e.getSQLState())) {
                return ActionResult.fail(MSG_IN_USE);
            }
            return ActionResult.fail("Không thể xóa loại sân bóng do lỗi cơ sở dữ liệu.");
        }
    }

    public ActionResult toggleStatus(int id) {
        try {
            FieldType existing = fieldTypeDAO.findById(id);
            if (existing == null) {
                return ActionResult.notFound("Không tìm thấy loại sân bóng cần cập nhật trạng thái.");
            }

            String currentStatus = existing.getStatus();
            String targetStatus = STATUS_ACTIVE.equals(currentStatus) ? STATUS_INACTIVE : STATUS_ACTIVE;
            fieldTypeDAO.updateStatus(id, targetStatus);
            return ActionResult.ok("Cập nhật trạng thái loại sân thành công.");
        } catch (SQLException e) {
            return ActionResult.fail("Không thể cập nhật trạng thái loại sân do lỗi cơ sở dữ liệu.");
        }
    }

    private FieldType validateAndBuild(String rawName, String rawPlayerCount, String rawDescription,
                                       String rawStatus, Map<String, String> errors) {
        String name = rawName != null ? rawName.trim().replaceAll("\\s+", " ") : "";
        if (name.isEmpty()) {
            errors.put("name", "Tên loại sân không được để trống.");
        } else if (name.length() < 2 || name.length() > 100) {
            errors.put("name", "Tên loại sân phải có độ dài từ 2 đến 100 ký tự.");
        }

        Integer playerCount = null;
        String playerCountStr = rawPlayerCount != null ? rawPlayerCount.trim() : "";
        if (playerCountStr.isEmpty()) {
            errors.put("playerCount", "Số cầu thủ mỗi đội không được để trống.");
        } else if (!playerCountStr.matches("^-?\\d+$")) {
            errors.put("playerCount", "Số cầu thủ mỗi đội phải là số nguyên hợp lệ.");
        } else {
            try {
                int parsed = Integer.parseInt(playerCountStr);
                if (parsed < 1 || parsed > 22) {
                    errors.put("playerCount", "Số cầu thủ mỗi đội phải nằm trong khoảng từ 1 đến 22.");
                } else {
                    playerCount = parsed;
                }
            } catch (NumberFormatException e) {
                errors.put("playerCount", "Số cầu thủ mỗi đội không hợp lệ.");
            }
        }

        String description = null;
        if (rawDescription != null) {
            String trimmedDesc = rawDescription.trim();
            if (trimmedDesc.length() > 1000) {
                errors.put("description", "Mô tả không được vượt quá 1000 ký tự.");
            } else if (!trimmedDesc.isEmpty()) {
                description = trimmedDesc;
            }
        }

        String status = rawStatus != null ? rawStatus.trim() : "";
        if (!STATUS_ACTIVE.equals(status) && !STATUS_INACTIVE.equals(status)) {
            errors.put("status", "Trạng thái chỉ chấp nhận Đang hoạt động (ACTIVE) hoặc Ngừng hoạt động (INACTIVE).");
        }

        FieldType ft = new FieldType();
        ft.setName(name);
        ft.setPlayerCount(playerCount);
        ft.setDescription(description);
        ft.setStatus(status);
        return ft;
    }

    private String normalizeFilterStatus(String rawStatus) {
        if (rawStatus == null) {
            return "";
        }
        String trimmed = rawStatus.trim();
        if (STATUS_ACTIVE.equals(trimmed) || STATUS_INACTIVE.equals(trimmed)) {
            return trimmed;
        }
        return "";
    }

    private int parsePage(String rawPage) {
        if (rawPage == null || rawPage.isBlank()) {
            return 1;
        }
        try {
            int p = Integer.parseInt(rawPage.trim());
            return p >= 1 ? p : 1;
        } catch (NumberFormatException e) {
            return 1;
        }
    }
}
