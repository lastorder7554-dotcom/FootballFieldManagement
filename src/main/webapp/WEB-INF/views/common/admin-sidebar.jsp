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
            <span class="mgmt-nav-text">Tổng quan</span>
        </a>

        <!-- QUẢN LÝ SÂN BÓNG -->
        <div class="mgmt-nav-group-title">QUẢN LÝ SÂN BÓNG</div>
        <a href="${pageContext.request.contextPath}/admin/field-types"
           class="mgmt-nav-link ${activeAdminMenu == 'fieldTypes' ? 'active' : ''}">
            <i class="bi bi-diagram-3"></i>
            <span class="mgmt-nav-text">Quản lý loại sân</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/fields"
           class="mgmt-nav-link ${activeAdminMenu == 'fields' ? 'active' : ''}">
            <i class="bi bi-dribbble"></i>
            <span class="mgmt-nav-text">Quản lý sân bóng</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/time-slots"
           class="mgmt-nav-link ${activeAdminMenu == 'timeSlots' ? 'active' : ''}">
            <i class="bi bi-clock"></i>
            <span class="mgmt-nav-text">Quản lý khung giờ</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/pricing"
           class="mgmt-nav-link ${activeAdminMenu == 'pricing' ? 'active' : ''}">
            <i class="bi bi-tags"></i>
            <span class="mgmt-nav-text">Quản lý giá thuê</span>
        </a>

        <!-- QUẢN LÝ ĐẶT SÂN & THANH TOÁN -->
        <div class="mgmt-nav-group-title">ĐẶT SÂN &amp; THANH TOÁN</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý đặt sân">
            <i class="bi bi-journal-check"></i>
            <span class="mgmt-nav-text">Quản lý đặt sân</span>
            <span class="mgmt-soon-pill">Chưa triển khai</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý thanh toán">
            <i class="bi bi-credit-card-2-front"></i>
            <span class="mgmt-nav-text">Quản lý thanh toán</span>
            <span class="mgmt-soon-pill">Chưa triển khai</span>
        </a>

        <!-- QUẢN LÝ NGƯỜI DÙNG -->
        <div class="mgmt-nav-group-title">NGƯỜI DÙNG</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý khách hàng">
            <i class="bi bi-people"></i>
            <span class="mgmt-nav-text">Quản lý khách hàng</span>
            <span class="mgmt-soon-pill">Chưa triển khai</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Quản lý tài khoản">
            <i class="bi bi-shield-lock"></i>
            <span class="mgmt-nav-text">Quản lý tài khoản</span>
            <span class="mgmt-soon-pill">Chưa triển khai</span>
        </a>

        <!-- BÁO CÁO -->
        <div class="mgmt-nav-group-title">BÁO CÁO</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Thống kê và báo cáo doanh thu">
            <i class="bi bi-bar-chart-line"></i>
            <span class="mgmt-nav-text">Thống kê và báo cáo</span>
            <span class="mgmt-soon-pill">Chưa triển khai</span>
        </a>

        <!-- TÀI KHOẢN CÁ NHÂN -->
        <div class="mgmt-nav-group-title">TÀI KHOẢN CÁ NHÂN</div>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Thông tin cá nhân">
            <i class="bi bi-person-circle"></i>
            <span class="mgmt-nav-text">Thông tin cá nhân</span>
        </a>
        <a href="#" class="mgmt-nav-link" data-pending-feature="Đổi mật khẩu">
            <i class="bi bi-key"></i>
            <span class="mgmt-nav-text">Đổi mật khẩu</span>
        </a>
        <a href="${pageContext.request.contextPath}/home" class="mgmt-nav-link">
            <i class="bi bi-house-door"></i>
            <span class="mgmt-nav-text">Về trang chủ công khai</span>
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
