package com.football.controller.admin;

import com.football.constant.PermissionConstants;
import com.football.model.TimeSlot;
import com.football.service.TimeSlotService;
import com.football.service.TimeSlotService.ActionResult;
import com.football.service.TimeSlotService.SaveResult;
import com.football.service.TimeSlotService.TimeSlotPageResult;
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
 * Servlet quản lý khung giờ hoạt động (/admin/time-slots) dành cho Quản trị viên.
 */
@WebServlet("/admin/time-slots")
public class TimeSlotServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String BASE_PATH = "/admin/time-slots";
    private static final String VIEW_LIST = "/WEB-INF/views/admin/time-slots/list.jsp";
    private static final String VIEW_CREATE = "/WEB-INF/views/admin/time-slots/create.jsp";
    private static final String VIEW_EDIT = "/WEB-INF/views/admin/time-slots/edit.jsp";

    private final TimeSlotService timeSlotService = new TimeSlotService();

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
            if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_VIEW)) {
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
            if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_VIEW)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            FlashMessageUtil.setError(request, "Thao tác không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
        }
    }

    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_VIEW)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String page = request.getParameter("page");

        try {
            TimeSlotPageResult pageData = timeSlotService.getPagedList(keyword, status, page);
            request.setAttribute("pageData", pageData);
            request.getRequestDispatcher(VIEW_LIST).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleShowCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_CREATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        request.setAttribute("formStatus", TimeSlotService.STATUS_ACTIVE);
        request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
    }

    private void handleShowEdit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã khung giờ không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            TimeSlot slot = timeSlotService.findById(id);
            if (slot == null) {
                FlashMessageUtil.setError(request, "Không tìm thấy khung giờ cần chỉnh sửa.");
                response.sendRedirect(request.getContextPath() + BASE_PATH);
                return;
            }

            request.setAttribute("timeSlotId", slot.getId());
            request.setAttribute("formName", slot.getName());
            request.setAttribute("formStartTime", slot.getStartTimeFormatted());
            request.setAttribute("formEndTime", slot.getEndTimeFormatted());
            request.setAttribute("formStatus", slot.getStatus());
            request.setAttribute("timeLockedByBooking", timeSlotService.hasRelatedBooking(id));
            request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_CREATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String name = request.getParameter("name");
        String startTime = request.getParameter("startTime");
        String endTime = request.getParameter("endTime");
        String status = request.getParameter("status");

        SaveResult result = timeSlotService.createTimeSlot(name, startTime, endTime, status);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Thêm khung giờ hoạt động thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        populateFormAttributes(request, null, name, startTime, endTime, status, result);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_CREATE).forward(request, response);
    }

    private void handleUpdate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã khung giờ không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        String name = request.getParameter("name");
        String startTime = request.getParameter("startTime");
        String endTime = request.getParameter("endTime");
        String status = request.getParameter("status");

        SaveResult result = timeSlotService.updateTimeSlot(id, name, startTime, endTime, status);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, "Cập nhật khung giờ hoạt động thành công.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }
        if (result.isNotFound()) {
            FlashMessageUtil.setError(request, result.getGeneralError());
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        try {
            request.setAttribute("timeLockedByBooking", timeSlotService.hasRelatedBooking(id));
        } catch (SQLException ignored) {
        }
        populateFormAttributes(request, id, name, startTime, endTime, status, result);
        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher(VIEW_EDIT).forward(request, response);
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_DELETE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã khung giờ không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        ActionResult result = timeSlotService.deleteTimeSlot(id);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void handleToggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (!PermissionUtil.hasPermission(request, PermissionConstants.TIME_SLOT_UPDATE)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            FlashMessageUtil.setError(request, "Mã khung giờ không hợp lệ.");
            response.sendRedirect(request.getContextPath() + BASE_PATH);
            return;
        }

        ActionResult result = timeSlotService.toggleStatus(id);
        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(request, result.getMessage());
        } else {
            FlashMessageUtil.setError(request, result.getMessage());
        }
        response.sendRedirect(request.getContextPath() + BASE_PATH);
    }

    private void populateFormAttributes(HttpServletRequest request, Integer id,
                                        String name, String startTime, String endTime,
                                        String status, SaveResult result) {
        if (id != null) {
            request.setAttribute("timeSlotId", id);
        }
        request.setAttribute("formName", name != null ? name.trim() : "");
        request.setAttribute("formStartTime", startTime != null ? startTime.trim() : "");
        request.setAttribute("formEndTime", endTime != null ? endTime.trim() : "");
        request.setAttribute("formStatus",
                (status != null && !status.isBlank()) ? status.trim() : TimeSlotService.STATUS_ACTIVE);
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
