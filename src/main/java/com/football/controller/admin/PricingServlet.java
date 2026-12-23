package com.football.controller.admin;

import com.football.constant.PermissionConstants;
import com.football.model.PricingRule;
import com.football.service.PricingService;
import com.football.service.PricingService.ActionResult;
import com.football.service.PricingService.PricingPageResult;
import com.football.service.PricingService.SaveResult;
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
 * Servlet quản lý bảng giá thuê sân bóng (/admin/pricing) dành cho Quản trị viên.
 */
@WebServlet("/admin/pricing")
public class PricingServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String BASE_PATH = "/admin/pricing";
    private static final String VIEW_LIST = "/WEB-INF/views/admin/pricing/list.jsp";
    private static final String VIEW_CREATE = "/WEB-INF/views/admin/pricing/create.jsp";
    private static final String VIEW_EDIT = "/WEB-INF/views/admin/pricing/edit.jsp";

    private final PricingService pricingService = new PricingService();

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
            if (!PermissionUtil.hasPermission(request, PermissionConstants.PRICE_VIEW)) {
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

        if (!PermissionUtil.hasPermission(request, PermissionConstants.PRICE_MANAGE)) {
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
            FlashMessageUtil.setError(request, "Thao tác không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
        }
    }

    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.PRICE_VIEW)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String keyword = request.getParameter("keyword");
        String fieldTypeId = request.getParameter("fieldTypeId");
        String timeSlotId = request.getParameter("timeSlotId");
        String dayType = request.getParameter("dayType");
        String status = request.getParameter("status");
        String page = request.getParameter("page");

        try {
            PricingPageResult pageData = pricingService.getPagedList(
                    keyword, fieldTypeId, timeSlotId, dayType, status, page);
            request.setAttribute("pageData", pageData);
            request.setAttribute("fieldTypes", pricingService.findAllFieldTypes());
            request.setAttribute("timeSlots", pricingService.findAllTimeSlots());
            request.getRequestDispatcher(VIEW_LIST).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleShowCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.PRICE_MANAGE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            loadDropdownData(request);
            request.setAttribute("formDayType", PricingService.DAY_TYPE_WEEKDAY);
            request.setAttribute("formStatus", PricingService.STATUS_ACTIVE);
            request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleShowEdit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.PRICE_MANAGE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã bảng giá không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            PricingRule rule = pricingService.findById(id);
            if (rule == null) {
                FlashMessageUtil.setError(request, "Không tìm thấy bảng giá cần chỉnh sửa.");
                response.sendRedirect(request.getContextPath() + BASE_PATH);
                return;
            }

            loadDropdownData(request);
            request.setAttribute("pricingId", rule.getId());
            request.setAttribute("formFieldTypeId", String.valueOf(rule.getFieldTypeId()));
            request.setAttribute("formTimeSlotId", String.valueOf(rule.getTimeSlotId()));
            request.setAttribute("formDayType", rule.getDayType());
            request.setAttribute("formPrice", rule.getPriceInputString());
            request.setAttribute("formStatus", rule.getStatus());
            request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String fieldTypeId = request.getParameter("fieldTypeId");
        String timeSlotId = request.getParameter("timeSlotId");
        String dayType = request.getParameter("dayType");
        String price = request.getParameter("price");
        String status = request.getParameter("status");

        SaveResult result = pricingService.createPricingRule(fieldTypeId, timeSlotId, dayType, price, status);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Thêm bảng giá thuê sân thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            loadDropdownData(request);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return;
        }
        populateFormAttributes(request, null, fieldTypeId, timeSlotId, dayType, price, status, result);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
    }

    private void handleUpdate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã bảng giá không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        String fieldTypeId = request.getParameter("fieldTypeId");
        String timeSlotId = request.getParameter("timeSlotId");
        String dayType = request.getParameter("dayType");
        String price = request.getParameter("price");
        String status = request.getParameter("status");

        SaveResult result = pricingService.updatePricingRule(id, fieldTypeId, timeSlotId, dayType, price, status);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Cập nhật bảng giá thuê sân thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }
        if (result.isNotFound()) {
            FlashMessageUtil.setError(request, result.getGeneralError());
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            loadDropdownData(request);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return;
        }
        populateFormAttributes(request, id, fieldTypeId, timeSlotId, dayType, price, status, result);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã bảng giá không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        ActionResult result = pricingService.deletePricingRule(id);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void handleToggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã bảng giá không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        ActionResult result = pricingService.toggleStatus(id);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void loadDropdownData(HttpServletRequest request) throws SQLException {
        request.setAttribute("fieldTypes", pricingService.findAllFieldTypes());
        request.setAttribute("timeSlots", pricingService.findAllTimeSlots());
    }

    private void populateFormAttributes(HttpServletRequest request, Integer id,
                                        String fieldTypeId, String timeSlotId, String dayType,
                                        String price, String status, SaveResult result) {
        if (id != null) {
            request.setAttribute("pricingId", id);
        }
        request.setAttribute("formFieldTypeId", fieldTypeId != null ? fieldTypeId.trim() : "");
        request.setAttribute("formTimeSlotId", timeSlotId != null ? timeSlotId.trim() : "");
        request.setAttribute("formDayType",
                (dayType != null && !dayType.isBlank()) ? dayType.trim() : PricingService.DAY_TYPE_WEEKDAY);
        request.setAttribute("formPrice", price != null ? price.trim() : "");
        request.setAttribute("formStatus",
                (status != null && !status.isBlank()) ? status.trim() : PricingService.STATUS_ACTIVE);
        request.setAttribute("fieldErrors", result.getFieldErrors());
        request.setAttribute("errorMessage", result.getGeneralError());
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
