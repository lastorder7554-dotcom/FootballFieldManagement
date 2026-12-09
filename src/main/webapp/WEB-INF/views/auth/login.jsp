<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng nhập" scope="request" />
<c:set var="pageCss" value="auth" scope="request" />
<c:set var="activeMenu" value="login" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body>

    <main class="auth-page-wrapper">
        <div class="auth-card">
            <!-- Đầu trang: Logo & Tiêu đề -->
            <div class="text-center mb-4">
                <a href="${pageContext.request.contextPath}/home" class="d-inline-block text-decoration-none">
                    <img src="${pageContext.request.contextPath}/assets/images/logo.svg"
                         alt="Logo ${brandName}"
                         class="auth-logo-img">
                </a>
                <h1 class="auth-title mb-1">Đăng nhập</h1>
                <p class="text-muted-custom small mb-0">
                    Truy cập tài khoản <strong><c:out value="${brandName}" /></strong> để quản lý và đặt lịch sân bóng
                </p>
            </div>

            <!-- Khu vực hiển thị lỗi xác thực hoặc thông báo đăng ký/đăng xuất thành công -->
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <!-- Form Đăng nhập bằng POST kèm CSRF token ẩn -->
            <form action="${pageContext.request.contextPath}/login"
                  method="post"
                  data-client-validate="true"
                  novalidate>

                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">

                <div class="mb-3">
                    <label for="loginUsername" class="form-label">
                        Tên đăng nhập <span class="text-danger">*</span>
                    </label>
                    <div class="input-group has-validation">
                        <span class="input-group-text bg-white"><i class="bi bi-person text-muted"></i></span>
                        <input type="text"
                               id="loginUsername"
                               name="username"
                               value="<c:out value='${enteredUsername}' />"
                               class="form-control"
                               placeholder="Nhập tên đăng nhập"
                               autocomplete="username"
                               required>
                        <div class="invalid-feedback">Vui lòng nhập tên đăng nhập.</div>
                    </div>
                </div>

                <div class="mb-4">
                    <label for="loginPassword" class="form-label">
                        Mật khẩu <span class="text-danger">*</span>
                    </label>
                    <div class="input-group password-input-group has-validation">
                        <span class="input-group-text bg-white"><i class="bi bi-lock text-muted"></i></span>
                        <input type="password"
                               id="loginPassword"
                               name="password"
                               class="form-control"
                               placeholder="Nhập mật khẩu"
                               autocomplete="current-password"
                               required>
                        <button type="button"
                                class="btn-toggle-password"
                                data-toggle-password="#loginPassword"
                                aria-label="Hiện mật khẩu">
                            <i class="bi bi-eye"></i>
                        </button>
                        <div class="invalid-feedback">Vui lòng nhập mật khẩu.</div>
                    </div>
                </div>

                <div class="d-grid mb-3">
                    <button type="submit" class="btn btn-brand py-2">
                        <i class="bi bi-box-arrow-in-right me-2"></i>Đăng nhập
                    </button>
                </div>
            </form>

            <!-- Liên kết Đăng ký & Quay lại trang chủ -->
            <div class="text-center border-top pt-3 mt-4">
                <p class="small text-muted-custom mb-2">
                    Chưa có tài khoản khách hàng?
                    <a href="${pageContext.request.contextPath}/register" class="fw-semibold">Đăng ký ngay</a>
                </p>
                <a href="${pageContext.request.contextPath}/home" class="small text-secondary">
                    <i class="bi bi-arrow-left me-1"></i>Quay lại trang chủ
                </a>
            </div>
        </div>
    </main>

    <!-- Scripts dùng chung -->
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
