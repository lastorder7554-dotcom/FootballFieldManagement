package com.football.controller.admin;

import com.football.constant.PermissionConstants;
import com.football.model.FieldType;
import com.football.model.FootballField;
import com.football.service.FieldService;
import com.football.service.FieldService.ActionResult;
import com.football.service.FieldService.FieldPageResult;
import com.football.service.FieldService.SaveResult;
import com.football.service.FieldTypeService;
import com.football.util.CsrfUtil;
import com.football.util.FileUploadUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.PermissionUtil;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

/**
 * Servlet quản lý sân bóng dành cho Quản trị viên (/admin/fields).
 * Hỗ trợ CRUD, tải hình ảnh Multipart ngoài WAR, đổi trạng thái, tìm kiếm, lọc và phân trang.
 */
@WebServlet("/admin/fields")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,        // 1 MB đệm bộ nhớ trước khi ghi tạm
        maxFileSize = 15L * 1024L * 1024L,      // Trần an toàn container; giới hạn nghiệp vụ 5 MB kiểm tra tại FileUploadUtil
        maxRequestSize = 16L * 1024L * 1024L
)
public class FieldServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String BASE_PATH = "/admin/fields";
    private static final String VIEW_LIST = "/WEB-INF/views/admin/fields/list.jsp";
    private static final String VIEW_CREATE = "/WEB-INF/views/admin/fields/create.jsp";
    private static final String VIEW_EDIT = "/WEB-INF/views/admin/fields/edit.jsp";
    private static final String VIEW_DETAIL = "/WEB-INF/views/admin/fields/detail.jsp";

    private final FieldService fieldService = new FieldService();
    private final FieldTypeService fieldTypeService = new FieldTypeService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        FlashMessageUtil.consumeAllToRequest(request);
        CsrfUtil.getOrCreateToken(request);

        String action = request.getParameter("action");
        if (action == null || action.isBlank() || "list".equals(action)) {
            handleList(request, response);
        } else if ("create".equals(action)) {
            handleShowCreate(request, response);
        } else if ("edit".equals(action)) {
            handleShowEdit(request, response);
        } else if ("detail".equals(action)) {
            handleDetail(request, response);
        } else {
            if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_VIEW)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            FlashMessageUtil.setError(request, "Thao tác yêu cầu không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        boolean csrfValid;
        try {
            csrfValid = CsrfUtil.isValid(request);
        } catch (IllegalStateException ex) {
            // Vượt trần maxRequestSize của MultipartConfig
            if (!PermissionUtil.hasAnyPermission(request,
                    PermissionConstants.FIELD_CREATE, PermissionConstants.FIELD_UPDATE)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            FlashMessageUtil.setError(request, "Dung lượng hình ảnh không được vượt quá 5 MB.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        if (!csrfValid) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = request.getParameter("action");
        if ("create".equals(action)) {
            handleCreate(request, response);
        } else if ("update".equals(action)) {
            handleUpdate(request, response);
        } else if ("delete".equals(action)) {
            handleDelete(request, response);
        } else if ("update-status".equals(action)) {
            handleUpdateStatus(request, response);
        } else {
            if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_VIEW)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            FlashMessageUtil.setError(request, "Thao tác không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
        }
    }

    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_VIEW)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String keyword = request.getParameter("keyword");
        String fieldTypeId = request.getParameter("fieldTypeId");
        String status = request.getParameter("status");
        String page = request.getParameter("page");

        try {
            FieldPageResult pageData = fieldService.getManagementPagedList(keyword, fieldTypeId, status, page);
            List<FieldType> fieldTypes = fieldService.findAllFieldTypes();
            request.setAttribute("pageData", pageData);
            request.setAttribute("fieldTypes", fieldTypes);
            request.getRequestDispatcher(VIEW_LIST).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_VIEW)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã định danh sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            FootballField field = fieldService.findById(id);
            if (field == null) {
                FlashMessageUtil.setError(request, "Không tìm thấy sân bóng theo yêu cầu.");
                response.sendRedirect(request.getContextPath() + BASE_PATH);
                return;
            }
            request.setAttribute("field", field);
            request.getRequestDispatcher(VIEW_DETAIL).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleShowCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_CREATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            List<FieldType> activeFieldTypes = fieldService.findAllActiveFieldTypes();
            request.setAttribute("activeFieldTypes", activeFieldTypes);
            request.setAttribute("formStatus", FieldService.STATUS_ACTIVE);
            request.setAttribute("defaultImagePath", FileUploadUtil.DEFAULT_FIELD_IMAGE_PATH);
            request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleShowEdit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã định danh sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            FootballField field = fieldService.findById(id);
            if (field == null) {
                FlashMessageUtil.setError(request, "Không tìm thấy sân bóng cần chỉnh sửa.");
                response.sendRedirect(request.getContextPath() + BASE_PATH);
                return;
            }

            prepareEditDropdownAttributes(request, field);
            request.setAttribute("fieldId", field.getId());
            request.setAttribute("currentField", field);
            request.setAttribute("formCode", field.getFieldCode());
            request.setAttribute("formName", field.getName());
            request.setAttribute("formFieldTypeId", String.valueOf(field.getFieldTypeId()));
            request.setAttribute("formDescription", field.getDescription() != null ? field.getDescription() : "");
            request.setAttribute("formStatus", field.getStatus());
            request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_CREATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String code = request.getParameter("code");
        String name = request.getParameter("name");
        String fieldTypeId = request.getParameter("fieldTypeId");
        String description = request.getParameter("description");
        String status = request.getParameter("status");
        Part imagePart = extractImagePartSafely(request);

        SaveResult result = fieldService.createField(code, name, fieldTypeId, description, status, imagePart);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Thêm sân bóng thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            request.setAttribute("activeFieldTypes", fieldService.findAllActiveFieldTypes());
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return;
        }

        populateFormAttributes(request, null, code, name, fieldTypeId, description, status, imagePart, result);
        request.setAttribute("defaultImagePath", FileUploadUtil.DEFAULT_FIELD_IMAGE_PATH);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
    }

    private void handleUpdate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã định danh sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        String code = request.getParameter("code");
        String name = request.getParameter("name");
        String fieldTypeId = request.getParameter("fieldTypeId");
        String description = request.getParameter("description");
        String status = request.getParameter("status");
        Part imagePart = extractImagePartSafely(request);

        SaveResult result = fieldService.updateField(id, code, name, fieldTypeId, description, status, imagePart);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Cập nhật sân bóng thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }
        if (result.isNotFound()) {
            FlashMessageUtil.setError(request, result.getGeneralError());
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            FootballField existing = fieldService.findById(id);
            if (existing == null) {
                FlashMessageUtil.setError(request, "Sân bóng không còn tồn tại.");
                response.sendRedirect(request.getContextPath() + BASE_PATH);
                return;
            }
            prepareEditDropdownAttributes(request, existing);
            request.setAttribute("currentField", existing);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return;
        }

        populateFormAttributes(request, id, code, name, fieldTypeId, description, status, imagePart, result);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_DELETE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã định danh sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        ActionResult result = fieldService.deleteField(id);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void handleUpdateStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã định danh sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        String status = request.getParameter("status");
        ActionResult result = fieldService.updateStatus(id, status);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void prepareEditDropdownAttributes(HttpServletRequest request, FootballField existingField)
            throws SQLException {
        List<FieldType> activeFieldTypes = fieldService.findAllActiveFieldTypes();
        request.setAttribute("activeFieldTypes", activeFieldTypes);

        // Nếu sân cũ đang thuộc loại sân INACTIVE, nạp thêm loại sân hiện tại để Admin có thể giữ nguyên
        if (!FieldTypeService.STATUS_ACTIVE.equals(existingField.getFieldTypeStatus())) {
            FieldType currentInactiveType = fieldTypeService.findById(existingField.getFieldTypeId());
            request.setAttribute("inactiveCurrentFieldType", currentInactiveType);
        }
    }

    private void populateFormAttributes(HttpServletRequest request, Integer id,
                                        String code, String name, String fieldTypeId,
                                        String description, String status, Part imagePart,
                                        SaveResult result) {
        if (id != null) {
            request.setAttribute("fieldId", id);
        }
        request.setAttribute("formCode", code != null ? code.trim().toUpperCase() : "");
        request.setAttribute("formName", name != null ? name.trim() : "");
        request.setAttribute("formFieldTypeId", fieldTypeId != null ? fieldTypeId.trim() : "");
        request.setAttribute("formDescription", description != null ? description.trim() : "");
        request.setAttribute("formStatus",
                (status != null && !status.isBlank()) ? status.trim() : FieldService.STATUS_ACTIVE);
        request.setAttribute("fieldErrors", result.getFieldErrors());
        request.setAttribute("errorMessage", result.getGeneralError());

        if (FileUploadUtil.hasUploadedFile(imagePart) && !result.getFieldErrors().containsKey("image")) {
            request.setAttribute("reselectImageNotice", Boolean.TRUE);
        }
    }

    private Part extractImagePartSafely(HttpServletRequest request) {
        String contentType = request.getContentType();
        if (contentType == null || !contentType.toLowerCase().startsWith("multipart/")) {
            return null;
        }
        try {
            return request.getPart("imageFile");
        } catch (IOException | ServletException | IllegalStateException e) {
            return null;
        }
    }

    private Integer parsePositiveId(String rawId) {
        if (rawId == null || rawId.isBlank()) {
            return null;
        }
        try {
            int parsed = Integer.parseInt(rawId.trim());
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
