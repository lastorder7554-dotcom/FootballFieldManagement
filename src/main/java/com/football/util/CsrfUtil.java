package com.football.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Tiện ích khởi tạo và kiểm tra CSRF Token chống giả mạo yêu cầu liên trang cho các biểu mẫu POST.
 * Không ghi token ra Console và không đính kèm token trên URL.
 */
public final class CsrfUtil {

    public static final String SESSION_TOKEN_KEY = "CSRF_TOKEN";
    public static final String REQUEST_PARAM_NAME = "csrfToken";
    private static final int TOKEN_BYTE_LENGTH = 32;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private CsrfUtil() {
    }

    /**
     * Lấy CSRF token hiện có trong Session hoặc khởi tạo mới nếu chưa tồn tại,
     * đồng thời gắn vào request attribute "csrfToken" để JSP render trường ẩn.
     */
    public static String getOrCreateToken(HttpServletRequest request) {
        HttpSession session = request.getSession(true);
        String token = (String) session.getAttribute(SESSION_TOKEN_KEY);
        if (token == null || token.isBlank()) {
            token = generateNewToken();
            session.setAttribute(SESSION_TOKEN_KEY, token);
        }
        request.setAttribute(REQUEST_PARAM_NAME, token);
        return token;
    }

    /**
     * Tạo mới hoàn toàn CSRF token sau khi thay đổi trạng thái phiên đăng nhập.
     */
    public static String rotateToken(HttpSession session) {
        String newToken = generateNewToken();
        if (session != null) {
            session.setAttribute(SESSION_TOKEN_KEY, newToken);
        }
        return newToken;
    }

    /**
     * Kiểm tra tính hợp lệ của CSRF token gửi lên trong request POST bằng phép so sánh hằng thời gian.
     */
    public static boolean isValid(HttpServletRequest request) {
        if (request == null) {
            return false;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return false;
        }
        String sessionToken = (String) session.getAttribute(SESSION_TOKEN_KEY);
        String submittedToken = request.getParameter(REQUEST_PARAM_NAME);
        if (sessionToken == null || sessionToken.isBlank()
                || submittedToken == null || submittedToken.isBlank()) {
            return false;
        }

        byte[] expectedBytes = sessionToken.getBytes(StandardCharsets.UTF_8);
        byte[] actualBytes = submittedToken.getBytes(StandardCharsets.UTF_8);
        return MessageDigest.isEqual(expectedBytes, actualBytes);
    }

    private static String generateNewToken() {
        byte[] randomBytes = new byte[TOKEN_BYTE_LENGTH];
        SECURE_RANDOM.nextBytes(randomBytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(randomBytes);
    }
}
