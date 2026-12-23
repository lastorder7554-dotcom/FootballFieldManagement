package com.football.controller;

import com.football.config.DBConnection;
import com.football.model.AuthUser;
import com.football.model.FieldType;
import com.football.model.FootballField;
import com.football.model.TimeSlot;
import com.football.service.AuthService;
import com.football.service.AvailabilityService;
import com.football.service.FieldService;
import com.football.service.PricingService;
import com.football.service.TimeSlotService;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet điều hướng trang chủ (/home) của Website quản lý sân bóng Football Arena.
 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final int FEATURED_FIELD_LIMIT = 6;

    private final AuthService authService = new AuthService();
    private final FieldService fieldService = new FieldService();
    private final PricingService pricingService = new PricingService();
    private final TimeSlotService timeSlotService = new TimeSlotService();
    private final AvailabilityService availabilityService = new AvailabilityService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        refreshSessionIfLoggedIn(request);
        FlashMessageUtil.consumeAllToRequest(request);
        request.setAttribute("dbTestEnabled", DBConnection.isDatabaseTestEnabled());

        List<FootballField> featuredFields = Collections.emptyList();
        List<FieldType> activeFieldTypes = Collections.emptyList();
        List<TimeSlot> activeTimeSlots = Collections.emptyList();
        try {
            featuredFields = fieldService.getFeaturedPublicFields(FEATURED_FIELD_LIMIT);
            pricingService.enrichMinPricesForFields(featuredFields);
            activeFieldTypes = fieldService.findAllActiveFieldTypes();
            activeTimeSlots = timeSlotService.findAllActive();
        } catch (SQLException ignored) {
            // Nếu CSDL tạm thời chưa khởi động, trang chủ vẫn hiển thị bố cục chung kèm trạng thái danh sách rỗng
        }

        request.setAttribute("featuredFields", featuredFields);
        request.setAttribute("activeFieldTypes", activeFieldTypes);
        request.setAttribute("activeTimeSlots", activeTimeSlots);
        request.setAttribute("todayIso", availabilityService.getToday().toString());
        request.setAttribute("maxDateIso", availabilityService.getMaxAllowedDate().toString());

        request.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(request, response);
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
