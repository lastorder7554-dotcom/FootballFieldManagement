package com.football.controller.customer;

import com.football.config.DBConnection;
import com.football.model.AuthUser;
import com.football.model.FieldType;
import com.football.model.FootballField;
import com.football.service.AuthService;
import com.football.service.AvailabilityService;
import com.football.service.FieldService;
import com.football.service.FieldService.FieldPageResult;
import com.football.service.PricingService;
import com.football.service.PricingService.FieldPricingSchedule;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet hiển thị danh sách sân bóng (/fields) và chi tiết sân bóng (/fields/detail)
 * cho Khách hàng đã đăng nhập và Khách vãng lai (GUEST).
 * Chỉ trả về các sân đang hoạt động (ACTIVE) thuộc loại sân đang hoạt động (ACTIVE).
 */
@WebServlet(urlPatterns = {"/fields", "/fields/detail"})
public class PublicFieldServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String VIEW_LIST = "/WEB-INF/views/customer/fields/list.jsp";
    private static final String VIEW_DETAIL = "/WEB-INF/views/customer/fields/detail.jsp";

    private final FieldService fieldService = new FieldService();
    private final PricingService pricingService = new PricingService();
    private final AvailabilityService availabilityService = new AvailabilityService();
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        refreshSessionIfLoggedIn(request);
        FlashMessageUtil.consumeAllToRequest(request);
        request.setAttribute("dbTestEnabled", DBConnection.isDatabaseTestEnabled());

        String servletPath = request.getServletPath();
        if ("/fields/detail".equals(servletPath)) {
            handleDetail(request, response);
        } else {
            handleList(request, response);
        }
    }

    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String fieldTypeId = request.getParameter("fieldTypeId");
        String page = request.getParameter("page");

        try {
            FieldPageResult pageData = fieldService.getPublicPagedList(keyword, fieldTypeId, page);
            pricingService.enrichMinPricesForFields(pageData.getItems());
            List<FieldType> activeFieldTypes = fieldService.findAllActiveFieldTypes();
            request.setAttribute("pageData", pageData);
            request.setAttribute("activeFieldTypes", activeFieldTypes);
            request.getRequestDispatcher(VIEW_LIST).forward(request, response);
        } catch (SQLException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer id = parsePositiveId(request.getParameter("id"));
        if (id == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try {
            FootballField field = fieldService.findPublicById(id);
            if (field == null) {
                // Sân không tồn tại, hoặc đang ở trạng thái MAINTENANCE / INACTIVE, hoặc loại sân INACTIVE
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            FieldPricingSchedule pricingSchedule =
                    pricingService.getPublicFieldPricingSchedule(field.getFieldTypeId());
            field.setMinPrice(pricingSchedule.getMinPrice());
            request.setAttribute("field", field);
            request.setAttribute("pricingSchedule", pricingSchedule);
            request.setAttribute("todayIso", availabilityService.getToday().toString());
            request.setAttribute("maxDateIso", availabilityService.getMaxAllowedDate().toString());
            request.getRequestDispatcher(VIEW_DETAIL).forward(request, response);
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
