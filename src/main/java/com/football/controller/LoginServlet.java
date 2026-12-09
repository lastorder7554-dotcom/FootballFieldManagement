package com.football.controller;

import com.football.model.AuthUser;
import com.football.service.AuthService;
import com.football.service.AuthService.LoginResult;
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
 * Servlet xử lý hiển thị giao diện và xác thực Đăng nhập (/login).
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        applyNoStoreHeaders(response);
        response.setContentType("text/html; charset=UTF-8");

        // Nếu đã đăng nhập và tài khoản còn ACTIVE thì điều hướng về trang tương ứng với vai trò
        AuthUser currentUser = SessionUtil.getCurrentUser(request);
        if (currentUser != null) {
            try {
                AuthUser activeUser = authService.verifyActiveSessionUser(currentUser.getId());
                if (activeUser != null) {
                    response.sendRedirect(
                            request.getContextPath() + SessionUtil.getTargetUrlByRole(activeUser.getRoleCode()));
                    return;
                }
            } catch (SQLException ignored) {
                // Nếu không kiểm tra được, tiếp tục hủy phiên cũ để đăng nhập lại an toàn
            }
            SessionUtil.logout(request);
        }

        if ("1".equals(request.getParameter("logout"))) {
            request.setAttribute("successMessage", "Bạn đã đăng xuất khỏi hệ thống thành công.");
        }

        FlashMessageUtil.consumeAllToRequest(request);
        CsrfUtil.getOrCreateToken(request);

        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        applyNoStoreHeaders(response);
        response.setContentType("text/html; charset=UTF-8");

        if (!CsrfUtil.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        LoginResult result = authService.login(username, password, request.getRemoteAddr());
        if (!result.isSuccess()) {
            request.setAttribute("errorMessage", result.getErrorMessage());
            request.setAttribute("enteredUsername", username != null ? username.trim() : "");
            CsrfUtil.getOrCreateToken(request);
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
            return;
        }

        AuthUser authUser = result.getAuthUser();
        SessionUtil.login(request, authUser);
        FlashMessageUtil.setSuccess(
                request,
                "Đăng nhập thành công. Xin chào " + authUser.getFullName() + "!");

        String targetPath = SessionUtil.getTargetUrlByRole(authUser.getRoleCode());
        response.sendRedirect(request.getContextPath() + targetPath);
    }

    private void applyNoStoreHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0L);
    }
}
