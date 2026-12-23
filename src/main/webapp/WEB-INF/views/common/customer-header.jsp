<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Thanh điều hướng Khách hàng (Customer Header) -->
<header class="sticky-top">
    <nav class="navbar navbar-expand-lg fa-customer-navbar shadow-sm" aria-label="Điều hướng chính">
        <div class="container">
            <!-- Logo & Tên thương hiệu -->
            <a class="navbar-brand d-flex align-items-center gap-2 py-1"
               href="${pageContext.request.contextPath}/home">
                <img src="${pageContext.request.contextPath}/assets/images/logo.svg"
                     alt="Logo ${brandName}"
                     class="fa-brand-logo">
                <div>
                    <span class="fa-brand-title"><c:out value="${brandName}" /></span>
                    <span class="fa-brand-slogan d-none d-xxl-block"><c:out value="${brandSlogan}" /></span>
                </div>
            </a>

            <!-- Nút mở menu thu gọn trên điện thoại -->
            <button class="navbar-toggler border-0 shadow-none"
                    type="button"
                    data-bs-toggle="collapse"
                    data-bs-target="#customerMainNavbar"
                    aria-controls="customerMainNavbar"
                    aria-expanded="false"
                    aria-label="Mở hoặc đóng menu điều hướng">
                <span class="navbar-toggler-icon"></span>
            </button>

            <div class="collapse navbar-collapse" id="customerMainNavbar">
                <ul class="navbar-nav mx-auto mb-2 mb-lg-0 gap-lg-1 mt-3 mt-lg-0 text-nowrap">
                    <li class="nav-item">
                        <a class="nav-link ${activeMenu == 'home' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}/home">
                            Trang chủ
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${activeMenu == 'fields' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}/fields">
                            Danh sách sân
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${activeMenu == 'search' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}/fields/search">
                            Tìm sân trống
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link"
                           href="#"
                           data-pending-feature="Đặt sân trực tuyến">
                            Đặt sân
                        </a>
                    </li>
                    <c:if test="${not empty sessionScope.authUser and sessionScope.authUser.roleCode == 'CUSTOMER'}">
                        <li class="nav-item">
                            <a class="nav-link"
                               href="#"
                               data-pending-feature="Lịch sử đặt sân của tôi">
                                Lịch sử đặt sân
                            </a>
                        </li>
                    </c:if>
                    <li class="nav-item">
                        <a class="nav-link ${activeMenu == 'contact' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}/contact">
                            Liên hệ
                        </a>
                    </li>
                </ul>

                <!-- Khu vực Tài khoản & Điều hướng theo phiên đăng nhập thực tế (sessionScope.authUser) -->
                <div class="d-flex flex-wrap flex-lg-nowrap align-items-center gap-2 pb-2 pb-lg-0 text-nowrap">
                    <c:choose>
                        <c:when test="${not empty sessionScope.authUser}">
                            <!-- Nếu ADMIN hoặc STAFF đang xem giao diện công khai thì hiển thị nút quay về Dashboard tương ứng -->
                            <c:if test="${sessionScope.authUser.roleCode == 'ADMIN'}">
                                <a href="${pageContext.request.contextPath}/admin/dashboard"
                                   class="btn btn-brand-outline btn-sm px-3">
                                    <i class="bi bi-speedometer2 me-1"></i>Về Dashboard Admin
                                </a>
                            </c:if>
                            <c:if test="${sessionScope.authUser.roleCode == 'STAFF'}">
                                <a href="${pageContext.request.contextPath}/staff/dashboard"
                                   class="btn btn-brand-outline btn-sm px-3">
                                    <i class="bi bi-person-workspace me-1"></i>Về Dashboard Staff
                                </a>
                            </c:if>

                            <!-- Menu tài khoản người dùng đang đăng nhập -->
                            <div class="dropdown">
                                <button class="btn btn-light border dropdown-toggle d-flex align-items-center gap-2 py-1 px-2"
                                        type="button"
                                        data-bs-toggle="dropdown"
                                        aria-expanded="false">
                                    <c:set var="userAvatarUrl"
                                           value="${not empty sessionScope.authUser.avatar ? sessionScope.authUser.avatar : '/assets/images/avatar-default.svg'}" />
                                    <img src="${pageContext.request.contextPath}${userAvatarUrl}"
                                         alt="Ảnh đại diện người dùng"
                                         width="28" height="28" class="rounded-circle">
                                    <span class="fw-semibold small text-dark">
                                        <c:out value="${sessionScope.authUser.fullName}" />
                                    </span>
                                </button>
                                <ul class="dropdown-menu dropdown-menu-end shadow-sm">
                                    <li class="px-3 py-2 border-bottom">
                                        <div class="fw-bold small text-dark">
                                            <c:out value="${sessionScope.authUser.fullName}" />
                                        </div>
                                        <div class="text-muted" style="font-size: 0.76rem;">
                                            @<c:out value="${sessionScope.authUser.username}" /> &bull;
                                            <c:out value="${sessionScope.authUser.roleDisplayName}" />
                                        </div>
                                    </li>

                                    <c:if test="${sessionScope.authUser.roleCode == 'ADMIN'}">
                                        <li>
                                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/dashboard">
                                                <i class="bi bi-speedometer2 me-2"></i>Bảng điều khiển Quản trị
                                            </a>
                                        </li>
                                    </c:if>
                                    <c:if test="${sessionScope.authUser.roleCode == 'STAFF'}">
                                        <li>
                                            <a class="dropdown-item" href="${pageContext.request.contextPath}/staff/dashboard">
                                                <i class="bi bi-grid-1x2 me-2"></i>Bảng điều khiển Nhân viên
                                            </a>
                                        </li>
                                    </c:if>

                                    <c:if test="${sessionScope.authUser.roleCode == 'CUSTOMER'}">
                                        <li>
                                            <a class="dropdown-item" href="#" data-pending-feature="Lịch sử đặt sân của tôi">
                                                <i class="bi bi-clock-history me-2"></i>Lịch sử đặt sân
                                            </a>
                                        </li>
                                    </c:if>
                                    <li>
                                        <a class="dropdown-item" href="#" data-pending-feature="Thông tin cá nhân">
                                            <i class="bi bi-person me-2"></i>Thông tin cá nhân
                                        </a>
                                    </li>
                                    <li>
                                        <a class="dropdown-item" href="#" data-pending-feature="Đổi mật khẩu">
                                            <i class="bi bi-key me-2"></i>Đổi mật khẩu
                                        </a>
                                    </li>
                                    <li><hr class="dropdown-divider"></li>
                                    <li>
                                        <form action="${pageContext.request.contextPath}/logout" method="post" class="m-0">
                                            <input type="hidden"
                                                   name="csrfToken"
                                                   value="<c:out value='${not empty csrfToken ? csrfToken : sessionScope.CSRF_TOKEN}' />">
                                            <button type="submit" class="dropdown-item text-danger fw-medium">
                                                <i class="bi bi-box-arrow-right me-2"></i>Đăng xuất
                                            </button>
                                        </form>
                                    </li>
                                </ul>
                            </div>
                        </c:when>

                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/login"
                               class="btn btn-link text-decoration-none fw-semibold text-dark px-2 ${activeMenu == 'login' ? 'text-green-primary' : ''}">
                                Đăng nhập
                            </a>
                            <a href="${pageContext.request.contextPath}/register"
                               class="btn btn-brand-outline btn-sm px-3">
                                Đăng ký
                            </a>
                        </c:otherwise>
                    </c:choose>

                    <a href="#"
                       data-pending-feature="Đặt sân nhanh"
                       class="btn btn-brand btn-sm px-3 d-inline-flex align-items-center gap-1 shadow-sm">
                        <i class="bi bi-calendar2-check"></i>
                        <span>Đặt sân ngay</span>
                    </a>
                </div>
            </div>
        </div>
    </nav>
</header>
