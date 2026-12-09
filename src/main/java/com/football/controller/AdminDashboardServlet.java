package com.football.controller;

import com.football.model.AuthUser;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet hiển thị Bảng điều khiển Quản trị viên (/admin/dashboard).
 * Được bảo vệ bởi AuthenticationFilter và AuthorizationFilter (chỉ cho phép vai trò ADMIN).
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        if (!SessionUtil.hasRole(request, "ADMIN")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        AuthUser currentUser = SessionUtil.getCurrentUser(request);
        request.setAttribute("currentAuthUser", currentUser);

        FlashMessageUtil.consumeAllToRequest(request);
        CsrfUtil.getOrCreateToken(request);

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }
}
