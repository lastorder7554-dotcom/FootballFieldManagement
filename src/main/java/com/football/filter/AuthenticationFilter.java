package com.football.filter;

import com.football.model.AuthUser;
import com.football.service.AuthService;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Filter kiểm tra xác thực người dùng đối với các khu vực được bảo vệ (/admin/*, /staff/*, /customer/*).
 * Đồng thời kiểm tra tài khoản trong CSDL vẫn tồn tại và còn ở trạng thái ACTIVE.
 */
public class AuthenticationFilter implements Filter {

    private final AuthService authService = new AuthService();

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        // Chống lưu bộ nhớ đệm trình duyệt cho các trang quản trị / tài khoản cần bảo vệ
        httpResponse.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        httpResponse.setHeader("Pragma", "no-cache");
        httpResponse.setDateHeader("Expires", 0L);

        AuthUser sessionUser = SessionUtil.getCurrentUser(httpRequest);
        if (sessionUser == null) {
            FlashMessageUtil.setWarning(httpRequest, "Vui lòng đăng nhập để tiếp tục truy cập chức năng này.");
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
            return;
        }

        try {
            // Đối chiếu trực tiếp với CSDL để phát hiện ngay trường hợp tài khoản bị khóa hoặc ngừng hoạt động
            AuthUser verifiedUser = authService.verifyActiveSessionUser(sessionUser.getId());
            if (verifiedUser == null) {
                SessionUtil.logout(httpRequest);
                FlashMessageUtil.setError(
                        httpRequest,
                        "Phiên làm việc đã kết thúc do tài khoản không còn ở trạng thái hoạt động.");
                httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
                return;
            }

            // Cập nhật lại thông tin vai trò/hồ sơ mới nhất vào Session và chuẩn bị sẵn CSRF token cho form Đăng xuất
            HttpSession session = httpRequest.getSession(false);
            if (session != null) {
                session.setAttribute(SessionUtil.AUTH_USER_KEY, verifiedUser);
            }
            CsrfUtil.getOrCreateToken(httpRequest);

            chain.doFilter(request, response);

        } catch (SQLException e) {
            httpResponse.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    @Override
    public void destroy() {
    }
}
