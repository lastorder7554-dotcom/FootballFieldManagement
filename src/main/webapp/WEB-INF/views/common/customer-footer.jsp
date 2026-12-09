<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Chân trang Khách hàng (Customer Footer) -->
<footer class="fa-customer-footer">
    <div class="container">
        <div class="row g-4">
            <!-- 1. Giới thiệu Football Arena -->
            <div class="col-12 col-lg-4">
                <div class="d-flex align-items-center gap-2 mb-3">
                    <img src="${pageContext.request.contextPath}/assets/images/logo.svg"
                         alt="Logo ${brandName}"
                         width="38" height="38">
                    <div>
                        <h5 class="mb-0"><c:out value="${brandName}" /></h5>
                        <span class="small text-secondary"><c:out value="${brandSlogan}" /></span>
                    </div>
                </div>
                <p class="small mb-3">
                    Nền tảng hỗ trợ tra cứu thông tin sân bóng cỏ nhân tạo, theo dõi khung giờ hoạt động
                    và đặt lịch thi đấu trực tuyến dành cho cộng đồng yêu bóng đá phong trào.
                </p>
            </div>

            <!-- 2. Liên kết nhanh -->
            <div class="col-6 col-md-4 col-lg-2">
                <h6 class="mb-3">Liên kết nhanh</h6>
                <ul class="fa-footer-links">
                    <li><a href="${pageContext.request.contextPath}/home">Trang chủ</a></li>
                    <li><a href="${pageContext.request.contextPath}/fields">Danh sách sân bóng</a></li>
                    <li><a href="${pageContext.request.contextPath}/contact">Liên hệ hỗ trợ</a></li>
                    <c:if test="${empty sessionScope.authUser}">
                        <li><a href="${pageContext.request.contextPath}/login">Đăng nhập</a></li>
                        <li><a href="${pageContext.request.contextPath}/register">Đăng ký tài khoản</a></li>
                    </c:if>
                </ul>
            </div>

            <!-- 3. Thông tin hỗ trợ (thông tin minh họa học tập, không dùng thông tin người thật) -->
            <div class="col-6 col-md-4 col-lg-3">
                <h6 class="mb-3">Thông tin hỗ trợ</h6>
                <ul class="fa-footer-links small">
                    <li class="mb-2">
                        <i class="bi bi-geo-alt text-success me-2"></i>
                        <span>Địa điểm: Đang cập nhật (Khu liên hợp thể thao mẫu)</span>
                    </li>
                    <li class="mb-2">
                        <i class="bi bi-telephone text-success me-2"></i>
                        <span>Tổng đài hỗ trợ: Đang cập nhật</span>
                    </li>
                    <li>
                        <i class="bi bi-envelope text-success me-2"></i>
                        <span>Email: support@football-arena.example</span>
                    </li>
                </ul>
            </div>

            <!-- 4. Giờ hoạt động -->
            <div class="col-12 col-md-4 col-lg-3">
                <h6 class="mb-3">Giờ hoạt động</h6>
                <div class="p-3 rounded-3" style="background-color: rgba(255, 255, 255, 0.05);">
                    <div class="d-flex justify-content-between small mb-1">
                        <span>Thứ Hai – Thứ Sáu:</span>
                        <strong class="text-white">06:00 – 22:00</strong>
                    </div>
                    <div class="d-flex justify-content-between small mb-2">
                        <span>Thứ Bảy – Chủ Nhật:</span>
                        <strong class="text-white">06:00 – 22:00</strong>
                    </div>
                    <div class="small text-secondary border-top border-secondary border-opacity-25 pt-2">
                        Mỗi ca tiêu chuẩn kéo dài 60 phút.
                    </div>
                </div>
            </div>
        </div>

        <!-- Thông tin bản quyền & Tiện ích kiểm tra CSDL Local (nếu bật) -->
        <div class="fa-footer-bottom d-flex flex-column flex-md-row justify-content-between align-items-center gap-2">
            <div>
                &copy; 2026 <strong><c:out value="${brandName}" /></strong> (Dự án <code>FootballFieldManagement</code>).
                Phát triển bằng Java Servlet/JSP &amp; Bootstrap 5.
            </div>
            <c:if test="${dbTestEnabled}">
                <div>
                    <a href="${pageContext.request.contextPath}/database-test" class="text-secondary small">
                        <i class="bi bi-database-check me-1"></i>Kiểm tra CSDL (Local)
                    </a>
                </div>
            </c:if>
        </div>
    </div>
</footer>
