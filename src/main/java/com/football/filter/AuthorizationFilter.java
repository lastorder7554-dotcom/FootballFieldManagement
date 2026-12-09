package com.football.filter;

import com.football.model.AuthUser;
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
 * Filter kiểm tra phân quyền vai trò phía Server cho các khu vực được bảo vệ.
 * Thực thi ngay sau AuthenticationFilter theo thứ tự cấu hình trong web.xml.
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
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
            return;
        }

        String contextPath = httpRequest.getContextPath();
        String relativePath = httpRequest.getRequestURI().substring(contextPath.length());
        String roleCode = currentUser.getRoleCode();

        boolean authorized = false;
        if (relativePath.startsWith("/admin/") || "/admin".equals(relativePath)) {
            authorized = "ADMIN".equalsIgnoreCase(roleCode);
        } else if (relativePath.startsWith("/staff/") || "/staff".equals(relativePath)) {
            authorized = "STAFF".equalsIgnoreCase(roleCode);
        } else if (relativePath.startsWith("/customer/") || "/customer".equals(relativePath)) {
            authorized = "CUSTOMER".equalsIgnoreCase(roleCode);
        } else {
            authorized = true;
        }

        if (!authorized) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
