package com.football.filter;

import com.football.config.SecurityConfig;
import com.football.constant.RoleConstants;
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
 * Filter kiểm tra xác thực người dùng đối với toàn bộ khu vực yêu cầu đăng nhập:
 * /admin/*, /staff/*, /customer/*, /booking/*, /profile, /profile/*, /change-password.
 * Đồng thời đối chiếu CSDL để đảm bảo tài khoản còn ACTIVE và đồng bộ lại vai trò mới nhất (TC11, TC12).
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

        // Thiết lập Cache-Control: no-store cho toàn bộ các trang cần bảo vệ
        httpResponse.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        httpResponse.setHeader("Pragma", "no-cache");
        httpResponse.setDateHeader("Expires", 0L);

        String loginPath = SecurityConfig.sanitizeInternalPath("/login", "/login");

        AuthUser sessionUser = SessionUtil.getCurrentUser(httpRequest);
        if (sessionUser == null) {
            FlashMessageUtil.setWarning(httpRequest, "Vui lòng đăng nhập để tiếp tục truy cập chức năng này.");
            httpResponse.sendRedirect(httpRequest.getContextPath() + loginPath);
            return;
        }

        try {
            // Truy vấn CSDL kiểm tra tài khoản còn tồn tại, còn ACTIVE và lấy roleCode hiện tại
            AuthUser verifiedUser = authService.verifyActiveSessionUser(sessionUser.getId());
            if (verifiedUser == null || !RoleConstants.isValidRole(verifiedUser.getRoleCode())) {
                SessionUtil.logout(httpRequest);
                FlashMessageUtil.setError(
                        httpRequest,
                        "Phiên làm việc đã kết thúc do tài khoản không còn ở trạng thái hoạt động hợp lệ.");
                httpResponse.sendRedirect(httpRequest.getContextPath() + loginPath);
                return;
            }

            // Đồng bộ vai trò mới nhất từ CSDL vào Session để không bao giờ giữ lại quyền cũ (TC12)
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
