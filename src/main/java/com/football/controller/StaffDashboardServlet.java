package com.football.controller;

import com.football.constant.PermissionConstants;
import com.football.model.AuthUser;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.PermissionUtil;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet hiển thị Bảng điều khiển Nhân viên (/staff/dashboard).
 * Kiểm tra phân quyền hai lớp: Filter phân vùng /staff/* và PermissionUtil tại Servlet.
 */
@WebServlet("/staff/dashboard")
public class StaffDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        if (!PermissionUtil.isStaff(request)
                || !PermissionUtil.hasPermission(request, PermissionConstants.BOOKING_VIEW_ALL)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        AuthUser currentUser = PermissionUtil.getCurrentUser(request);
        request.setAttribute("currentAuthUser", currentUser);

        FlashMessageUtil.consumeAllToRequest(request);
        CsrfUtil.getOrCreateToken(request);

        request.getRequestDispatcher("/WEB-INF/views/staff/dashboard.jsp").forward(request, response);
    }
}
