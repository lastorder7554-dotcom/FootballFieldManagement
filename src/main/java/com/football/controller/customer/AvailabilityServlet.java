package com.football.controller.customer;

import com.football.config.DBConnection;
import com.football.model.AuthUser;
import com.football.service.AuthService;
import com.football.service.AvailabilityService;
import com.football.service.AvailabilityService.FieldScheduleResult;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.PermissionUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet hiển thị lịch trạng thái từng khung giờ theo ngày của một sân bóng (/fields/availability).
 * Khách hàng và Khách vãng lai chỉ xem được sân ACTIVE thuộc loại sân ACTIVE;
 * Quản trị viên và Nhân viên có thể xem lịch phục vụ quản lý. Không hiển thị dữ liệu cá nhân người đặt.
 */
@WebServlet("/fields/availability")
public class AvailabilityServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String VIEW_AVAILABILITY = "/WEB-INF/views/customer/fields/availability.jsp";

    private final AvailabilityService availabilityService = new AvailabilityService();
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        refreshSessionIfLoggedIn(request);
        FlashMessageUtil.consumeAllToRequest(request);
        request.setAttribute("dbTestEnabled", DBConnection.isDatabaseTestEnabled());

        String rawFieldId = request.getParameter("fieldId");
        if (rawFieldId == null || rawFieldId.isBlank()) {
            rawFieldId = request.getParameter("id");
        }
        Integer fieldId = parsePositiveId(rawFieldId);
        if (fieldId == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String rawDate = request.getParameter("date");
        boolean allowManagementView = PermissionUtil.isAdmin(request) || PermissionUtil.isStaff(request);

        try {
            FieldScheduleResult scheduleResult =
                    availabilityService.getFieldDailySchedule(fieldId, rawDate, allowManagementView);
            if (scheduleResult.isNotFound()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            request.setAttribute("todayIso", availabilityService.getToday().toString());
            request.setAttribute("maxDateIso", availabilityService.getMaxAllowedDate().toString());
            request.setAttribute("maxAdvanceDays", AvailabilityService.MAX_ADVANCE_DAYS);
            request.setAttribute("scheduleResult", scheduleResult);
            request.setAttribute("managementView", allowManagementView);

            request.getRequestDispatcher(VIEW_AVAILABILITY).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void refreshSessionIfLoggedIn(HttpServletRequest request) {
        AuthUser sessionUser = SessionUtil.getCurrentUser(request);
        if (sessionUser == null) {
            return;
        }
        try {
            AuthUser activeUser = authService.verifyActiveSessionUser(sessionUser.getId());
            if (activeUser == null) {
                SessionUtil.logout(request);
            } else {
                request.getSession(false).setAttribute(SessionUtil.AUTH_USER_KEY, activeUser);
                CsrfUtil.getOrCreateToken(request);
            }
        } catch (SQLException ignored) {
            CsrfUtil.getOrCreateToken(request);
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
