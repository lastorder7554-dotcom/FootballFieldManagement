package com.football.controller;

import com.football.model.AuthUser;
import com.football.util.CsrfUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet xử lý Đăng xuất (/logout).
 * Chỉ chấp nhận phương thức POST kèm CSRF token hợp lệ; từ chối đăng xuất qua GET.
 */
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Tuyệt đối không thực hiện đăng xuất bằng GET (TC26)
        AuthUser currentUser = SessionUtil.getCurrentUser(request);
        if (currentUser != null) {
            response.sendRedirect(
                    request.getContextPath() + SessionUtil.getTargetUrlByRole(currentUser.getRoleCode()));
        } else {
            response.sendRedirect(request.getContextPath() + "/home");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");

        if (!CsrfUtil.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        SessionUtil.logout(request);
        response.sendRedirect(request.getContextPath() + "/login?logout=1");
    }
}
