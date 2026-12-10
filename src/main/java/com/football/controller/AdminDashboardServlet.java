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
 * Servlet hiển thị Bảng điều khiển Quản trị viên (/admin/dashboard).
 * Kiểm tra phân quyền hai lớp: Filter phân vùng /admin/* và PermissionUtil tại Servlet.
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        if (!PermissionUtil.isAdmin(request)
                || !PermissionUtil.hasPermission(request, PermissionConstants.REPORT_VIEW)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        AuthUser currentUser = PermissionUtil.getCurrentUser(request);
        request.setAttribute("currentAuthUser", currentUser);

        FlashMessageUtil.consumeAllToRequest(request);
        CsrfUtil.getOrCreateToken(request);

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }
}
