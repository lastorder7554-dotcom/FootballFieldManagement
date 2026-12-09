package com.football.util;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Tiện ích quản lý thông báo một lần (Flash Message) qua HttpSession khi sử dụng Post-Redirect-Get.
 * Tích hợp trực tiếp với WEB-INF/views/common/alert.jsp và chỉ hiển thị duy nhất một lần.
 */
public final class FlashMessageUtil {

    public static final String FLASH_SUCCESS_KEY = "flashSuccess";
    public static final String FLASH_ERROR_KEY = "flashError";
    public static final String FLASH_WARNING_KEY = "flashWarning";
    public static final String FLASH_INFO_KEY = "flashInfo";

    private FlashMessageUtil() {
    }

    public static void setSuccess(HttpServletRequest request, String message) {
        setFlash(request, FLASH_SUCCESS_KEY, message);
    }

    public static void setError(HttpServletRequest request, String message) {
        setFlash(request, FLASH_ERROR_KEY, message);
    }

    public static void setWarning(HttpServletRequest request, String message) {
        setFlash(request, FLASH_WARNING_KEY, message);
    }

    public static void setInfo(HttpServletRequest request, String message) {
        setFlash(request, FLASH_INFO_KEY, message);
    }

    /**
     * Lấy một loại thông báo flash từ Session và xóa ngay khỏi Session để không lưu vô thời hạn.
     */
    public static String consumeMessage(HttpServletRequest request, String flashKey) {
        if (request == null || flashKey == null) {
            return null;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        Object value = session.getAttribute(flashKey);
        if (value != null) {
            session.removeAttribute(flashKey);
            return value.toString();
        }
        return null;
    }

    /**
     * Đưa toàn bộ thông báo flash hiện có từ Session sang request attribute cho common/alert.jsp
     * và lập tức xóa khỏi Session.
     */
    public static void consumeAllToRequest(HttpServletRequest request) {
        moveIfAbsent(request, FLASH_SUCCESS_KEY, "successMessage");
        moveIfAbsent(request, FLASH_ERROR_KEY, "errorMessage");
        moveIfAbsent(request, FLASH_WARNING_KEY, "warningMessage");
        moveIfAbsent(request, FLASH_INFO_KEY, "infoMessage");
    }

    private static void moveIfAbsent(HttpServletRequest request, String sessionKey, String requestAttr) {
        String msg = consumeMessage(request, sessionKey);
        if (msg != null && request.getAttribute(requestAttr) == null) {
            request.setAttribute(requestAttr, msg);
        }
    }

    private static void setFlash(HttpServletRequest request, String key, String message) {
        if (request == null || message == null || message.isBlank()) {
            return;
        }
        HttpSession session = request.getSession(true);
        session.setAttribute(key, message);
    }
}
