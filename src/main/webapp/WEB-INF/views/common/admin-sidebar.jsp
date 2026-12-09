<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Lớp nền mờ Offcanvas trên điện thoại -->
<div id="mgmtSidebarBackdrop" class="mgmt-sidebar-backdrop"></div>

<!-- Thanh bên Quản trị viên (Admin Sidebar) -->
<aside class="mgmt-sidebar" aria-label="Menu quản trị viên">
    <div class="mgmt-sidebar-brand justify-content-between">
        <a href="${pageContext.request.contextPath}/admin/dashboard" class="d-flex align-items-center gap-2 text-decoration-none">
            <img src="${pageContext.request.contextPath}/assets/images/logo.svg"
                 alt="Logo ${brandName}"
                 class="mgmt-sidebar-logo">
            <div class="mgmt-brand-text">
                <span class="mgmt-sidebar-title"><c:out value="${brandName}" /></span>
                <span class="mgmt-sidebar-subtitle">Phân hệ Quản trị viên</span>
            </div>
        </a>
        <button type="button"
                id="btnCloseSidebarMobile"
                class="btn btn-sm text-white d-lg-none"
                aria-label="Đóng menu quản trị">
            <i class="bi bi-x-lg"></i>
        </button>
    </div>

    <nav class="mgmt-sidebar-nav">
        <!-- TỔNG QUAN -->
        <div class="mgmt-nav-group-title">TỔNG QUAN</div>
        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="mgmt-nav-link ${activeAdminMenu == 'dashboard' ? 'active' : ''}">
            <i class="bi bi-speedometer2"></i>
            <span class="mgmt-nav-text">Bảng điều khiển</span>
        </a>

        <!-- QUẢN LÝ SÂN BÓNG -->
        <div class="mgmt-nav-group-title">QUẢN LÝ SÂN BÓNG</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý loại sân bóng">
            <i class="bi bi-diagram-3"></i>
            <span class="mgmt-nav-text">Loại sân bóng</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý sân bóng">
            <i class="bi bi-dribbble"></i>
            <span class="mgmt-nav-text">Sân bóng</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý khung giờ">
            <i class="bi bi-clock"></i>
            <span class="mgmt-nav-text">Khung giờ</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý bảng giá">
            <i class="bi bi-tags"></i>
            <span class="mgmt-nav-text">Bảng giá</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>

        <!-- QUẢN LÝ ĐẶT SÂN -->
        <div class="mgmt-nav-group-title">QUẢN LÝ ĐẶT SÂN</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý đơn đặt sân">
            <i class="bi bi-journal-check"></i>
            <span class="mgmt-nav-text">Đơn đặt sân</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý lịch đặt sân">
            <i class="bi bi-calendar3"></i>
            <span class="mgmt-nav-text">Lịch đặt sân</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý thanh toán">
            <i class="bi bi-credit-card-2-front"></i>
            <span class="mgmt-nav-text">Thanh toán</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>

        <!-- QUẢN LÝ NGƯỜI DÙNG -->
        <div class="mgmt-nav-group-title">QUẢN LÝ NGƯỜI DÙNG</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý khách hàng">
            <i class="bi bi-people"></i>
            <span class="mgmt-nav-text">Khách hàng</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý nhân viên">
            <i class="bi bi-person-badge"></i>
            <span class="mgmt-nav-text">Nhân viên</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý tài khoản">
            <i class="bi bi-shield-lock"></i>
            <span class="mgmt-nav-text">Tài khoản</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>

        <!-- BÁO CÁO -->
        <div class="mgmt-nav-group-title">BÁO CÁO</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Thống kê doanh thu">
            <i class="bi bi-bar-chart-line"></i>
            <span class="mgmt-nav-text">Thống kê doanh thu</span>
            <span class="mgmt-soon-pill">Sắp có</span>
        </a>

        <!-- TÀI KHOẢN -->
        <div class="mgmt-nav-group-title">TÀI KHOẢN</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Thông tin cá nhân quản trị viên">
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
