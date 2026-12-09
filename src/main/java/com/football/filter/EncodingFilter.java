package com.football.filter;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;

/**
 * Filter thiết lập bảng mã UTF-8 cho toàn bộ request và response động.
 * Được khai báo ở vị trí đầu tiên trong web.xml để đảm bảo tiếng Việt không bị lỗi font
 * trước khi bất kỳ Filter hay Servlet nào đọc tham số form.
 */
public class EncodingFilter implements Filter {

    private static final String UTF_8 = "UTF-8";

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding(UTF_8);

        if (request instanceof HttpServletRequest) {
            HttpServletRequest httpRequest = (HttpServletRequest) request;
            String contextPath = httpRequest.getContextPath();
            String requestUri = httpRequest.getRequestURI();
            String relativePath = requestUri.substring(contextPath.length());

            // Không can thiệp vào tài nguyên tĩnh trong /assets/* để giữ nguyên MIME type gốc của Tomcat
            if (!relativePath.startsWith("/assets/")) {
                response.setCharacterEncoding(UTF_8);
            }
        } else {
            response.setCharacterEncoding(UTF_8);
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
