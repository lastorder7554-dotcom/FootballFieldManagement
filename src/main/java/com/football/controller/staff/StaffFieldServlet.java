package com.football.controller.staff;

import com.football.constant.PermissionConstants;
import com.football.model.FieldType;
import com.football.model.FootballField;
import com.football.service.FieldService;
import com.football.service.FieldService.FieldPageResult;
import com.football.service.PricingService;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.PermissionUtil;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet xem danh sách và chi tiết sân bóng dành cho Nhân viên (/staff/fields).
 * Nhân viên chỉ được xem, tìm kiếm và lọc tình trạng vận hành; mọi thao tác POST đều bị từ chối HTTP 403.
 */
@WebServlet("/staff/fields")
public class StaffFieldServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String BASE_PATH = "/staff/fields";
    private static final String VIEW_LIST = "/WEB-INF/views/staff/fields/list.jsp";
    private static final String VIEW_DETAIL = "/WEB-INF/views/staff/fields/detail.jsp";

    private final FieldService fieldService = new FieldService();
    private final PricingService pricingService = new PricingService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_VIEW)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        FlashMessageUtil.consumeAllToRequest(request);
        CsrfUtil.getOrCreateToken(request);

        String action = request.getParameter("action");
        if (action == null || action.isBlank() || "list".equals(action)) {
            handleList(request, response);
        } else if ("detail".equals(action)) {
            handleDetail(request, response);
        } else {
            FlashMessageUtil.setError(request, "Thao tác yêu cầu không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Nhân viên không có quyền thêm, sửa, xóa hoặc đổi trạng thái sân bóng
        response.sendError(HttpServletResponse.SC_FORBIDDEN);
    }

    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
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
            if (PermissionUtil.hasAllPermissions(request,
                    PermissionConstants.TIME_SLOT_VIEW, PermissionConstants.PRICE_VIEW)) {
                request.setAttribute("pricingSchedule",
                        pricingService.getPublicFieldPricingSchedule(field.getFieldTypeId()));
            }
            request.setAttribute("field", field);
            request.getRequestDispatcher(VIEW_DETAIL).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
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
