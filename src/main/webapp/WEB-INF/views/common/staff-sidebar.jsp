<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Lớp nền mờ Offcanvas trên điện thoại -->
<div id="mgmtSidebarBackdrop" class="mgmt-sidebar-backdrop"></div>

<!-- Thanh bên Nhân viên (Staff Sidebar)
     Lưu ý: Quyền truy cập thực tế được bảo vệ phía Server bởi AuthenticationFilter và AuthorizationFilter. -->
<aside class="mgmt-sidebar" aria-label="Menu nhân viên trực sân">
    <div class="mgmt-sidebar-brand justify-content-between">
        <a href="${pageContext.request.contextPath}/staff/dashboard" class="d-flex align-items-center gap-2 text-decoration-none">
            <img src="${pageContext.request.contextPath}/assets/images/logo.svg"
                 alt="Logo ${brandName}"
                 class="mgmt-sidebar-logo">
            <div class="mgmt-brand-text">
                <span class="mgmt-sidebar-title"><c:out value="${brandName}" /></span>
                <span class="mgmt-sidebar-subtitle">Phân hệ Nhân viên</span>
            </div>
        </a>
        <button type="button"
                id="btnCloseSidebarMobile"
                class="btn btn-sm text-white d-lg-none"
                aria-label="Đóng menu nhân viên">
            <i class="bi bi-x-lg"></i>
        </button>
    </div>

    <nav class="mgmt-sidebar-nav">
        <div class="mgmt-nav-group-title">VẬN HÀNH SÂN BÓNG</div>
        <a href="${pageContext.request.contextPath}/staff/dashboard"
           class="mgmt-nav-link ${activeStaffMenu == 'dashboard' ? 'active' : ''}">
            <i class="bi bi-grid-1x2"></i>
            <span class="mgmt-nav-text">Tổng quan</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Danh sách sân bóng (Nhân viên)">
            <i class="bi bi-dribbble"></i>
            <span class="mgmt-nav-text">Danh sách sân bóng</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Lịch đặt sân trong ngày">
            <i class="bi bi-calendar-week"></i>
            <span class="mgmt-nav-text">Lịch đặt sân</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Tiếp nhận & xử lý đơn đặt sân">
            <i class="bi bi-clipboard2-check"></i>
            <span class="mgmt-nav-text">Đơn đặt sân</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Ghi nhận thanh toán tại quầy">
            <i class="bi bi-cash-coin"></i>
            <span class="mgmt-nav-text">Thanh toán</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>

        <div class="mgmt-nav-group-title">TÀI KHOẢN</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Thông tin cá nhân nhân viên">
            <i class="bi bi-person-circle"></i>
            <span class="mgmt-nav-text">Thông tin cá nhân</span>
        </a>
        <a href="${pageContext.request.contextPath}/home" class="mgmt-nav-link">
            <i class="bi bi-house-door"></i>
            <span class="mgmt-nav-text">Về trang khách hàng</span>
        </a>
        <form action="${pageContext.request.contextPath}/logout" method="post" class="m-0">
            <input type="hidden"
                   name="csrfToken"
                   value="<c:out value='${not empty csrfToken ? csrfToken : sessionScope.CSRF_TOKEN}' />">
            <button type="submit" class="mgmt-nav-link w-100 border-0 bg-transparent text-start">
                <i class="bi bi-box-arrow-right"></i>
                <span class="mgmt-nav-text">Đăng xuất</span>
            </button>
        </form>
    </nav>
</aside>
