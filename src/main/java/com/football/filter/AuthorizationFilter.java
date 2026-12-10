package com.football.filter;

import com.football.config.SecurityConfig;
import com.football.constant.PermissionConstants;
import com.football.model.AuthUser;
import com.football.util.PermissionUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Filter kiểm soát phân quyền truy cập theo vai trò và quyền nghiệp vụ (RBAC) ở phía Server.
 * Thực thi ngay sau AuthenticationFilter đối với cả phương thức GET, POST và các phương thức HTTP khác.
 * Người dùng đã đăng nhập nhưng không đủ quyền sẽ nhận mã HTTP 403 (không chuyển hướng về /login).
 */
public class AuthorizationFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        AuthUser currentUser = SessionUtil.getCurrentUser(httpRequest);
        if (currentUser == null) {
            String loginPath = SecurityConfig.sanitizeInternalPath("/login", "/login");
            httpResponse.sendRedirect(httpRequest.getContextPath() + loginPath);
            return;
        }

        String contextPath = httpRequest.getContextPath();
        String rawRelativePath = httpRequest.getRequestURI().substring(contextPath.length());
        String normalizedPath = normalizeRelativePath(rawRelativePath);

        // 1. Kiểm tra quyền truy cập phân vùng URL theo vai trò (Mặc định từ chối nếu không khớp)
        boolean zoneAuthorized = SecurityConfig.isAuthorizedForPath(normalizedPath, currentUser.getRoleCode());
        if (!zoneAuthorized) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // 2. Kiểm tra bổ sung quyền nghiệp vụ nền tảng đối với các điểm cuối dùng chung nhiều vai trò
        if (normalizedPath.equals(SecurityConfig.PROFILE_PATH)
                || normalizedPath.startsWith(SecurityConfig.PROFILE_PATH + "/")) {
            if (!PermissionUtil.hasPermission(httpRequest, PermissionConstants.PROFILE_VIEW)) {
                httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
        } else if (normalizedPath.equals(SecurityConfig.CHANGE_PASSWORD_PATH)) {
            if (!PermissionUtil.hasPermission(httpRequest, PermissionConstants.PASSWORD_CHANGE)) {
                httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
        } else if (normalizedPath.equals(SecurityConfig.BOOKING_PREFIX)
                || normalizedPath.startsWith(SecurityConfig.BOOKING_PREFIX + "/")) {
            if (!PermissionUtil.hasPermission(httpRequest, PermissionConstants.BOOKING_CREATE)) {
                httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
        }

        chain.doFilter(request, response);
    }

    private String normalizeRelativePath(String path) {
        if (path == null || path.isEmpty()) {
            return "/";
        }
        String cleaned = path.replaceAll("/{2,}", "/");
        if (cleaned.length() > 1 && cleaned.endsWith("/")) {
            cleaned = cleaned.substring(0, cleaned.length() - 1);
        }
        return cleaned;
    }

    @Override
    public void destroy() {
    }
}
