<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Thanh đầu trang Nhân viên (Staff Header) -->
<header class="mgmt-topbar">
    <div class="d-flex align-items-center gap-3">
        <button type="button"
                id="btnToggleSidebar"
                class="mgmt-toggle-btn"
                aria-label="Thu gọn hoặc mở rộng menu bên">
            <i class="bi bi-list"></i>
        </button>
        <div class="d-flex align-items-center gap-2 flex-wrap">
            <h1 class="h5 fw-bold mb-0 text-dark">
                <c:out value="${not empty pageTitle ? pageTitle : 'Tổng quan Nhân viên'}" />
            </h1>
            <span class="staff-role-pill d-none d-md-inline-block">Nhân viên</span>
        </div>
    </div>

    <div class="d-flex align-items-center gap-3">
        <!-- Khu vực thông báo ca trực -->
        <div class="dropdown">
            <button class="mgmt-toggle-btn position-relative"
                    type="button"
                    data-bs-toggle="dropdown"
                    aria-expanded="false"
                    aria-label="Xem thông báo đơn mới">
                <i class="bi bi-bell"></i>
                <span class="position-absolute top-0 start-100 translate-middle p-1 bg-warning border border-light rounded-circle">
                    <span class="visually-hidden">Thông báo đơn mới</span>
                </span>
            </button>
            <div class="dropdown-menu dropdown-menu-end shadow-sm p-3" style="min-width: 280px;">
                <div class="fw-bold small text-dark mb-2">Thông báo ca trực</div>
                <div class="small text-secondary border-top pt-2">
                    Danh sách cảnh báo đơn chờ xác nhận thực tế sẽ hiển thị tại đây ở bước triển khai nghiệp vụ.
                </div>
            </div>
        </div>

        <!-- Hồ sơ Nhân viên thực tế từ HttpSession (sessionScope.authUser) -->
        <c:if test="${not empty sessionScope.authUser}">
            <div class="dropdown">
                <button class="btn btn-light border d-flex align-items-center gap-2 py-1 px-2"
                        type="button"
                        data-bs-toggle="dropdown"
                        aria-expanded="false">
                    <c:set var="staffAvatarUrl"
                           value="${not empty sessionScope.authUser.avatar ? sessionScope.authUser.avatar : '/assets/images/avatar-default.svg'}" />
                    <img src="${pageContext.request.contextPath}${staffAvatarUrl}"
                         alt="Ảnh đại diện nhân viên"
                         class="mgmt-user-avatar">
                    <div class="text-start d-none d-sm-block">
                        <div class="fw-bold small lh-sm text-dark">
                            <c:out value="${sessionScope.authUser.fullName}" />
                        </div>
                        <span class="text-muted" style="font-size: 0.72rem;">Nhân viên</span>
                    </div>
                    <i class="bi bi-chevron-down small text-secondary"></i>
                </button>
                <ul class="dropdown-menu dropdown-menu-end shadow-sm">
                    <li class="px-3 py-2 border-bottom">
                        <div class="fw-bold small text-dark"><c:out value="${sessionScope.authUser.fullName}" /></div>
                        <div class="text-muted" style="font-size: 0.75rem;">
                            @<c:out value="${sessionScope.authUser.username}" /> &bull; Nhân viên
                        </div>
                    </li>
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
                    <li>
                        <a class="dropdown-item" href="${pageContext.request.contextPath}/home">
                            <i class="bi bi-globe2 me-2"></i>Về trang chủ công khai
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
        </c:if>
    </div>
</header>
