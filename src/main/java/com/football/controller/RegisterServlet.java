package com.football.controller;

import com.football.model.AuthUser;
import com.football.service.AuthService;
import com.football.service.AuthService.RegistrationResult;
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
 * Servlet xử lý đăng ký tài khoản Khách hàng (/register).
 * Mọi tài khoản đăng ký qua đường dẫn này luôn có vai trò CUSTOMER ở phía Server.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        applyNoStoreHeaders(response);
        response.setContentType("text/html; charset=UTF-8");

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
                // Nếu phiên không hợp lệ thì đăng xuất và cho phép mở trang đăng ký
            }
            SessionUtil.logout(request);
        }

        FlashMessageUtil.consumeAllToRequest(request);
        CsrfUtil.getOrCreateToken(request);

        request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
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

        String fullName = request.getParameter("fullName");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        RegistrationResult result = authService.registerCustomer(
                fullName, username, email, phone, password, confirmPassword);

        if (result.isSuccess()) {
            FlashMessageUtil.setSuccess(
                    request,
                    "Đăng ký tài khoản thành công. Vui lòng đăng nhập để tiếp tục.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Giữ lại các dữ liệu không nhạy cảm để người dùng sửa nhanh (tuyệt đối không giữ lại mật khẩu)
        request.setAttribute("errorMessage", result.getGeneralError());
        request.setAttribute("fieldErrors", result.getFieldErrors());
        request.setAttribute("formFullName", fullName != null ? fullName.trim() : "");
        request.setAttribute("formUsername", username != null ? username.trim() : "");
        request.setAttribute("formEmail", email != null ? email.trim() : "");
        request.setAttribute("formPhone", phone != null ? phone.trim() : "");

        CsrfUtil.getOrCreateToken(request);
        request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
    }

    private void applyNoStoreHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0L);
    }
}
