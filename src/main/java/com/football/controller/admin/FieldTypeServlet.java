package com.football.controller.admin;

import com.football.constant.PermissionConstants;
import com.football.model.FieldType;
import com.football.service.FieldTypeService;
import com.football.service.FieldTypeService.ActionResult;
import com.football.service.FieldTypeService.FieldTypePageResult;
import com.football.service.FieldTypeService.SaveResult;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.PermissionUtil;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet quản lý loại sân bóng (/admin/field-types) dành cho Quản trị viên.
 * Kiểm tra phân quyền RBAC trên mọi thao tác GET/POST và xác thực CSRF token cho mọi yêu cầu POST.
 */
@WebServlet("/admin/field-types")
public class FieldTypeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String BASE_PATH = "/admin/field-types";
    private static final String VIEW_LIST = "/WEB-INF/views/admin/field-types/list.jsp";
    private static final String VIEW_CREATE = "/WEB-INF/views/admin/field-types/create.jsp";
    private static final String VIEW_EDIT = "/WEB-INF/views/admin/field-types/edit.jsp";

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
        } else {
            if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_VIEW)) {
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

        if (!CsrfUtil.isValid(request)) {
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
        } else if ("toggle-status".equals(action)) {
            handleToggleStatus(request, response);
        } else {
            if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_VIEW)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            FlashMessageUtil.setError(request, "Thao tác không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
        }
    }

    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_VIEW)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String page = request.getParameter("page");

        try {
            FieldTypePageResult pageData = fieldTypeService.getPagedList(keyword, status, page);
            request.setAttribute("pageData", pageData);
            request.getRequestDispatcher(VIEW_LIST).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleShowCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_CREATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        request.setAttribute("formStatus", FieldTypeService.STATUS_ACTIVE);
        request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
    }

    private void handleShowEdit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã loại sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            FieldType ft = fieldTypeService.findById(id);
            if (ft == null) {
                FlashMessageUtil.setError(request, "Không tìm thấy loại sân bóng theo yêu cầu.");
                response.sendRedirect(request.getContextPath() + BASE_PATH);
                return;
            }

            request.setAttribute("fieldTypeId", ft.getId());
            request.setAttribute("formName", ft.getName());
            request.setAttribute("formPlayerCount", String.valueOf(ft.getPlayerCount()));
            request.setAttribute("formDescription", ft.getDescription() != null ? ft.getDescription() : "");
            request.setAttribute("formStatus", ft.getStatus());
            request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_CREATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String name = request.getParameter("name");
        String playerCount = request.getParameter("playerCount");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        SaveResult result = fieldTypeService.createFieldType(name, playerCount, description, status);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Thêm loại sân bóng thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        populateFormAttributes(request, null, name, playerCount, description, status, result);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
    }

    private void handleUpdate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã loại sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        String name = request.getParameter("name");
        String playerCount = request.getParameter("playerCount");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        SaveResult result = fieldTypeService.updateFieldType(id, name, playerCount, description, status);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Cập nhật loại sân bóng thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }
        if (result.isNotFound()) {
            FlashMessageUtil.setError(request, result.getGeneralError());
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        populateFormAttributes(request, id, name, playerCount, description, status, result);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_DELETE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã loại sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        ActionResult result = fieldTypeService.deleteFieldType(id);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void handleToggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_TYPE_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã loại sân bóng không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        ActionResult result = fieldTypeService.toggleStatus(id);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void populateFormAttributes(HttpServletRequest request, Integer id,
                                        String name, String playerCount, String description,
                                        String status, SaveResult result) {
        if (id != null) {
            request.setAttribute("fieldTypeId", id);
        }
        request.setAttribute("errorMessage", result.getGeneralError());
        request.setAttribute("fieldErrors", result.getFieldErrors());
        request.setAttribute("formName", name != null ? name.trim() : "");
        request.setAttribute("formPlayerCount", playerCount != null ? playerCount.trim() : "");
        request.setAttribute("formDescription", description != null ? description.trim() : "");
        request.setAttribute("formStatus",
                FieldTypeService.STATUS_INACTIVE.equals(status)
                        ? FieldTypeService.STATUS_INACTIVE
                        : FieldTypeService.STATUS_ACTIVE);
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
