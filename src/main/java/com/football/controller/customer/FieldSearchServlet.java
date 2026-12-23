package com.football.controller.customer;

import com.football.config.DBConnection;
import com.football.model.AuthUser;
import com.football.service.AuthService;
import com.football.service.AvailabilityService;
import com.football.service.AvailabilityService.SearchAvailabilityResult;
import com.football.service.FieldService;
import com.football.service.TimeSlotService;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet tìm kiếm sân bóng còn trống theo ngày, loại sân, khung giờ liên tiếp và tên sân (/fields/search).
 * Cho phép Khách chưa đăng nhập (GUEST), Khách hàng (CUSTOMER), Nhân viên và Quản trị viên truy cập.
 */
@WebServlet("/fields/search")
public class FieldSearchServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String VIEW_SEARCH = "/WEB-INF/views/customer/fields/search.jsp";

    private final AvailabilityService availabilityService = new AvailabilityService();
    private final FieldService fieldService = new FieldService();
    private final TimeSlotService timeSlotService = new TimeSlotService();
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        refreshSessionIfLoggedIn(request);
        FlashMessageUtil.consumeAllToRequest(request);
        request.setAttribute("dbTestEnabled", DBConnection.isDatabaseTestEnabled());

        String rawDate = request.getParameter("date");
        if (rawDate == null || rawDate.isBlank()) {
            rawDate = request.getParameter("bookingDate");
        }
        String rawFieldTypeId = request.getParameter("fieldTypeId");
        String rawStartSlotId = request.getParameter("startSlotId");
        if (rawStartSlotId == null || rawStartSlotId.isBlank()) {
            rawStartSlotId = request.getParameter("timeSlotId");
        }
        String rawEndSlotId = request.getParameter("endSlotId");
        String rawKeyword = request.getParameter("keyword");

        try {
            SearchAvailabilityResult searchResult = availabilityService.searchAvailableFields(
                    rawDate, rawFieldTypeId, rawStartSlotId, rawEndSlotId, rawKeyword);

            request.setAttribute("todayIso", availabilityService.getToday().toString());
            request.setAttribute("maxDateIso", availabilityService.getMaxAllowedDate().toString());
            request.setAttribute("maxAdvanceDays", AvailabilityService.MAX_ADVANCE_DAYS);
            request.setAttribute("activeFieldTypes", fieldService.findAllActiveFieldTypes());
            request.setAttribute("activeTimeSlots", timeSlotService.findAllActive());
            request.setAttribute("searchResult", searchResult);

            request.getRequestDispatcher(VIEW_SEARCH).forward(request, response);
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
}
