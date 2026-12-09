<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng ký tài khoản" scope="request" />
<c:set var="pageCss" value="auth" scope="request" />
<c:set var="activeMenu" value="register" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body>

    <main class="auth-page-wrapper">
        <div class="auth-card auth-card-register">
            <!-- Đầu trang: Logo & Tiêu đề -->
            <div class="text-center mb-4">
                <a href="${pageContext.request.contextPath}/home" class="d-inline-block text-decoration-none">
                    <img src="${pageContext.request.contextPath}/assets/images/logo.svg"
                         alt="Logo ${brandName}"
                         class="auth-logo-img">
                </a>
                <h1 class="auth-title mb-1">Đăng ký tài khoản</h1>
                <p class="text-muted-custom small mb-0">
                    Tạo tài khoản Khách hàng trên <strong><c:out value="${brandName}" /></strong> để đặt lịch sân bóng trực tuyến
                </p>
            </div>

            <!-- Khu vực hiển thị lỗi tổng quát hoặc thông báo hệ thống -->
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <!-- Form Đăng ký Khách hàng (POST, có CSRF token, không có trường chọn vai trò hay trạng thái) -->
            <form action="${pageContext.request.contextPath}/register"
                  method="post"
                  data-client-validate="true"
                  novalidate>

                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">

                <div class="row g-3">
                    <!-- Họ và tên -->
                    <div class="col-12 col-md-6">
                        <label for="registerFullName" class="form-label">
                            Họ và tên <span class="text-danger">*</span>
                        </label>
                        <input type="text"
                               id="registerFullName"
                               name="fullName"
                               value="<c:out value='${formFullName}' />"
                               class="form-control ${not empty fieldErrors.fullName ? 'is-invalid' : ''}"
                               placeholder="Nhập họ và tên (2–100 ký tự)"
                               minlength="2"
                               maxlength="100"
                               autocomplete="name"
                               required>
                        <div class="invalid-feedback">
                            <c:out value="${not empty fieldErrors.fullName ? fieldErrors.fullName : 'Vui lòng nhập họ và tên hợp lệ (2–100 ký tự).'}" />
                        </div>
                    </div>

                    <!-- Tên đăng nhập -->
                    <div class="col-12 col-md-6">
                        <label for="registerUsername" class="form-label">
                            Tên đăng nhập <span class="text-danger">*</span>
                        </label>
                        <input type="text"
                               id="registerUsername"
                               name="username"
                               value="<c:out value='${formUsername}' />"
                               class="form-control ${not empty fieldErrors.username ? 'is-invalid' : ''}"
                               placeholder="4–30 ký tự chữ, số hoặc _"
                               pattern="[A-Za-z0-9_]{4,30}"
                               maxlength="30"
                               autocomplete="username"
                               required>
                        <div class="invalid-feedback">
                            <c:out value="${not empty fieldErrors.username ? fieldErrors.username : 'Tên đăng nhập gồm 4–30 ký tự chữ cái không dấu, chữ số hoặc dấu gạch dưới (_).'}" />
                        </div>
                    </div>

                    <!-- Email -->
                    <div class="col-12 col-md-6">
                        <label for="registerEmail" class="form-label">
                            Email <span class="text-danger">*</span>
                        </label>
                        <input type="email"
                               id="registerEmail"
                               name="email"
                               value="<c:out value='${formEmail}' />"
                               class="form-control ${not empty fieldErrors.email ? 'is-invalid' : ''}"
                               placeholder="tenban@example.com"
                               maxlength="100"
                               autocomplete="email"
                               required>
                        <div class="invalid-feedback">
                            <c:out value="${not empty fieldErrors.email ? fieldErrors.email : 'Vui lòng nhập địa chỉ email hợp lệ.'}" />
                        </div>
                    </div>

                    <!-- Số điện thoại -->
                    <div class="col-12 col-md-6">
                        <label for="registerPhone" class="form-label">
                            Số điện thoại <span class="text-danger">*</span>
                        </label>
                        <input type="tel"
                               id="registerPhone"
                               name="phone"
                               value="<c:out value='${formPhone}' />"
                               class="form-control ${not empty fieldErrors.phone ? 'is-invalid' : ''}"
                               placeholder="Ví dụ: 0912345678"
                               pattern="0[235789][0-9]{8,9}"
                               maxlength="11"
                               autocomplete="tel"
                               required>
                        <div class="invalid-feedback">
                            <c:out value="${not empty fieldErrors.phone ? fieldErrors.phone : 'Vui lòng nhập số điện thoại Việt Nam hợp lệ (10–11 chữ số).'}" />
                        </div>
                    </div>

                    <!-- Mật khẩu (không bao giờ giữ lại khi lỗi) -->
                    <div class="col-12 col-md-6">
                        <label for="registerPassword" class="form-label">
                            Mật khẩu <span class="text-danger">*</span>
                        </label>
                        <div class="input-group password-input-group has-validation">
                            <input type="password"
                                   id="registerPassword"
                                   name="password"
                                   class="form-control ${not empty fieldErrors.password ? 'is-invalid' : ''}"
                                   placeholder="Tối thiểu 8 ký tự"
                                   minlength="8"
                                   autocomplete="new-password"
                                   required>
                            <button type="button"
                                    class="btn-toggle-password"
                                    data-toggle-password="#registerPassword"
                                    aria-label="Hiện mật khẩu">
                                <i class="bi bi-eye"></i>
                            </button>
                            <div class="invalid-feedback">
                                <c:out value="${not empty fieldErrors.password ? fieldErrors.password : 'Mật khẩu phải có tối thiểu 8 ký tự và không trùng tên đăng nhập.'}" />
                            </div>
                        </div>
                    </div>

                    <!-- Xác nhận mật khẩu (không bao giờ giữ lại khi lỗi) -->
                    <div class="col-12 col-md-6">
                        <label for="registerConfirmPassword" class="form-label">
                            Xác nhận mật khẩu <span class="text-danger">*</span>
                        </label>
                        <div class="input-group password-input-group has-validation">
                            <input type="password"
                                   id="registerConfirmPassword"
                                   name="confirmPassword"
                                   class="form-control ${not empty fieldErrors.confirmPassword ? 'is-invalid' : ''}"
                                   placeholder="Nhập lại mật khẩu"
                                   minlength="8"
                                   autocomplete="new-password"
                                   required>
                            <button type="button"
                                    class="btn-toggle-password"
                                    data-toggle-password="#registerConfirmPassword"
                                    aria-label="Hiện mật khẩu xác nhận">
                                <i class="bi bi-eye"></i>
                            </button>
                            <div class="invalid-feedback">
                                <c:out value="${not empty fieldErrors.confirmPassword ? fieldErrors.confirmPassword : 'Mật khẩu xác nhận phải khớp với mật khẩu đã nhập.'}" />
                            </div>
                        </div>
                    </div>

                    <div class="col-12 pt-2 d-grid">
                        <button type="submit" class="btn btn-brand py-2">
                            <i class="bi bi-person-plus me-2"></i>Đăng ký tài khoản
                        </button>
                    </div>
                </div>
            </form>

            <!-- Liên kết Đăng nhập & Quay lại trang chủ -->
            <div class="text-center border-top pt-3 mt-4">
                <p class="small text-muted-custom mb-2">
                    Đã có tài khoản?
                    <a href="${pageContext.request.contextPath}/login" class="fw-semibold">Đăng nhập tại đây</a>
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
