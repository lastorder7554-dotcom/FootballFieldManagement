<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Trang chủ" scope="request" />
<c:set var="pageCss" value="customer" scope="request" />
<c:set var="activeMenu" value="home" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Header Khách hàng -->
    <jsp:include page="/WEB-INF/views/common/customer-header.jsp" />

    <main class="flex-grow-1">
        <!-- 9.1. Banner chính (Hero Section) -->
        <section class="fa-hero-section">
            <div class="container">
                <div class="row align-items-center g-4 g-lg-5">
                    <div class="col-12 col-lg-6">
                        <div class="fa-hero-tag mb-3">
                            <i class="bi bi-trophy-fill"></i>
                            <span><c:out value="${brandName}" /> &bull; <c:out value="${brandSlogan}" /></span>
                        </div>
                        <h1 class="fa-hero-title mb-3">
                            Tìm sân bóng phù hợp với bạn
                        </h1>
                        <p class="fa-hero-desc mb-4">
                            Tra cứu thông tin sân cỏ nhân tạo 5, 7 và 11 người, xem bảng giá minh bạch theo khung giờ
                            và chủ động lên lịch thi đấu cho đội bóng của bạn.
                        </p>
                        <div class="d-flex flex-wrap justify-content-center justify-content-lg-start gap-3">
                            <a href="${pageContext.request.contextPath}/fields"
                               class="btn btn-brand btn-lg px-4 shadow-sm">
                                <i class="bi bi-grid-3x3-gap me-2"></i>Xem danh sách sân
                            </a>
                            <a href="#"
                               data-pending-feature="Đặt sân trực tuyến"
                               class="btn btn-light btn-lg px-4 fw-semibold text-green-dark">
                                <i class="bi bi-calendar2-plus me-2"></i>Đặt sân ngay
                            </a>
                        </div>
                    </div>

                    <div class="col-12 col-lg-6 text-center">
                        <img src="${pageContext.request.contextPath}/assets/images/banner.svg"
                             alt="Minh họa sơ đồ mặt sân bóng đá Football Arena"
                             class="fa-hero-banner-img">
                    </div>
                </div>
            </div>
        </section>

        <!-- 9.2. Khu vực tìm kiếm sân nhanh -->
        <section class="quick-search-wrapper mb-5" aria-label="Tìm kiếm sân bóng nhanh">
            <div class="container">
                <div class="quick-search-card">
                    <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                    <form action="${pageContext.request.contextPath}/fields"
                          method="get"
                          data-ui-pending-form="Kiểm tra khung giờ sân trống"
                          novalidate>
                        <div class="row g-3 align-items-end">
                            <div class="col-12 col-md-4 col-lg-3">
                                <label for="quickFieldType" class="form-label">
                                    <i class="bi bi-dribbble text-green-primary me-1"></i>Loại sân
                                </label>
                                <select id="quickFieldType" name="fieldType" class="form-select" required>
                                    <option value="5">Sân 5 người</option>
                                    <option value="7">Sân 7 người</option>
                                    <option value="11">Sân 11 người</option>
                                </select>
                            </div>

                            <div class="col-12 col-md-4 col-lg-3">
                                <label for="quickBookingDate" class="form-label">
                                    <i class="bi bi-calendar-event text-green-primary me-1"></i>Ngày đặt sân
                                </label>
                                <input type="date"
                                       id="quickBookingDate"
                                       name="bookingDate"
                                       class="form-control"
                                       data-min-today="true"
                                       required>
                                <div class="invalid-feedback">Vui lòng chọn ngày đặt sân từ hôm nay trở đi.</div>
                            </div>

                            <div class="col-12 col-md-4 col-lg-4">
                                <label for="quickTimeSlot" class="form-label">
                                    <i class="bi bi-clock text-green-primary me-1"></i>Khung giờ dự kiến
                                </label>
                                <select id="quickTimeSlot" name="timeSlot" class="form-select" required>
                                    <option value="06:00-07:00">Ca sáng: 06:00 - 07:00</option>
                                    <option value="07:00-08:00">Ca sáng: 07:00 - 08:00</option>
                                    <option value="16:00-17:00">Ca chiều: 16:00 - 17:00</option>
                                    <option value="17:00-18:00" selected>Giờ vàng: 17:00 - 18:00</option>
                                    <option value="18:00-19:00">Giờ vàng: 18:00 - 19:00</option>
                                    <option value="19:00-20:00">Giờ vàng: 19:00 - 20:00</option>
                                    <option value="20:00-21:00">Ca tối: 20:00 - 21:00</option>
                                    <option value="21:00-22:00">Ca tối: 21:00 - 22:00</option>
                                </select>
                            </div>

                            <div class="col-12 col-lg-2 d-grid">
                                <button type="submit" class="btn btn-brand py-2">
                                    <i class="bi bi-search me-1"></i>Tìm sân
                                </button>
                            </div>
                        </div>
                        <div data-pending-feedback></div>
                    </form>
                </div>
            </div>
        </section>

        <!-- 9.3. Khu vực loại sân bóng -->
        <section class="py-4 mb-4">
            <div class="container">
                <div class="text-center mb-4">
                    <span class="section-eyebrow">Hệ thống mặt sân</span>
                    <h2 class="section-heading">Các loại sân bóng phục vụ</h2>
                    <p class="text-muted-custom mb-0">Đáp ứng nhu cầu tập luyện nhóm nhỏ, giao hữu phong trào và giải đấu sinh viên</p>
                </div>

                <div class="row g-4">
                    <div class="col-12 col-md-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Hình minh họa Sân bóng 5 người"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <h3 class="h5 fw-bold mb-0">Sân bóng 5 người</h3>
                                    <span class="field-type-badge"><i class="bi bi-people-fill me-1"></i>5 vs 5</span>
                                </div>
                                <p class="text-muted-custom small flex-grow-1 mb-3">
                                    Kích thước tiêu chuẩn sân mini, cỏ nhân tạo êm chân, phù hợp rèn kỹ thuật và giao hữu nhóm đồng nghiệp, bạn học.
                                </p>
                                <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand-outline w-100">
                                    Xem sân 5 người
                                </a>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-md-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Hình minh họa Sân bóng 7 người"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <h3 class="h5 fw-bold mb-0">Sân bóng 7 người</h3>
                                    <span class="field-type-badge"><i class="bi bi-people-fill me-1"></i>7 vs 7</span>
                                </div>
                                <p class="text-muted-custom small flex-grow-1 mb-3">
                                    Mặt sân rộng thoáng kèm hệ thống đèn LED chiếu sáng buổi tối, lựa chọn phổ biến cho các câu lạc bộ phong trào.
                                </p>
                                <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand-outline w-100">
                                    Xem sân 7 người
                                </a>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-md-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Hình minh họa Sân bóng 11 người"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <h3 class="h5 fw-bold mb-0">Sân bóng 11 người</h3>
                                    <span class="field-type-badge"><i class="bi bi-people-fill me-1"></i>11 vs 11</span>
                                </div>
                                <p class="text-muted-custom small flex-grow-1 mb-3">
                                    Sân lớn ghép cụm tiêu chuẩn dành cho giải đấu liên khoa, giao hữu doanh nghiệp và các trận cầu quy mô đầy đủ.
                                </p>
                                <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand-outline w-100">
                                    Xem sân 11 người
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 9.4. Khu vực sân bóng nổi bật (Dữ liệu minh họa có ghi chú rõ ràng) -->
        <section class="py-5 bg-white border-top border-bottom">
            <div class="container">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-3 gap-3">
                    <div>
                        <span class="section-eyebrow">Gợi ý sân bóng</span>
                        <h2 class="section-heading mb-1">Sân bóng nổi bật</h2>
                        <p class="text-muted-custom mb-0">Thông tin giá thuê cơ bản và trạng thái vận hành của mặt sân</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand-outline">
                        Xem tất cả sân <i class="bi bi-arrow-right ms-1"></i>
                    </a>
                </div>

                <div class="demo-notice-bar mb-4 d-flex align-items-center gap-2">
                    <i class="bi bi-info-circle-fill flex-shrink-0"></i>
                    <span>
                        <strong>Ghi chú dữ liệu minh họa:</strong> Danh sách sân dưới đây là dữ liệu mẫu phục vụ trình diễn bố cục giao diện.
                        Tình trạng khung giờ trống thực tế sẽ được kiểm tra theo ngày và ca đặt sân ở các bước tiếp theo.
                    </span>
                </div>

                <div class="row g-4">
                    <!-- Card sân mẫu 1 -->
                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 5A - Khu A (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-3 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân 5 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h3 class="h6 fw-bold mb-1">Sân 5A - Khu A</h3>
                                <p class="small text-muted-custom mb-3">
                                    <i class="bi bi-geo-alt me-1"></i>Khu A - Gần cổng chính (Minh họa)
                                </p>
                                <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá cơ bản từ</span>
                                        <span class="field-price-text">180.000đ/giờ</span>
                                    </div>
                                    <a href="#" data-pending-feature="Xem chi tiết sân bóng" class="btn btn-brand btn-sm">
                                        Xem chi tiết
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Card sân mẫu 2 -->
                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 7A - Khu Trung Tâm (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-3 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân 7 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h3 class="h6 fw-bold mb-1">Sân 7A - Khu Trung Tâm</h3>
                                <p class="small text-muted-custom mb-3">
                                    <i class="bi bi-geo-alt me-1"></i>Khu Trung Tâm - Sân số 1 (Minh họa)
                                </p>
                                <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá cơ bản từ</span>
                                        <span class="field-price-text">350.000đ/giờ</span>
                                    </div>
                                    <a href="#" data-pending-feature="Xem chi tiết sân bóng" class="btn btn-brand btn-sm">
                                        Xem chi tiết
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Card sân mẫu 3 -->
                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 11 Tiêu Chuẩn (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-3 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân 11 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h3 class="h6 fw-bold mb-1">Sân 11 Tiêu Chuẩn</h3>
                                <p class="small text-muted-custom mb-3">
                                    <i class="bi bi-geo-alt me-1"></i>Khu Sân Lớn Trung Tâm (Minh họa)
                                </p>
                                <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá cơ bản từ</span>
                                        <span class="field-price-text">700.000đ/giờ</span>
                                    </div>
                                    <a href="#" data-pending-feature="Xem chi tiết sân bóng" class="btn btn-brand btn-sm">
                                        Xem chi tiết
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Card sân mẫu 4 (Trạng thái Bảo trì) -->
                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 5D - Khu B (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-3 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân 5 người</span>
                                    <span class="status-badge status-field-maintenance">
                                        <i class="bi bi-tools"></i>Bảo trì
                                    </span>
                                </div>
                                <h3 class="h6 fw-bold mb-1">Sân 5D - Khu B</h3>
                                <p class="small text-muted-custom mb-3">
                                    <i class="bi bi-geo-alt me-1"></i>Khu B - Dãy phía Đông (Minh họa)
                                </p>
                                <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá cơ bản từ</span>
                                        <span class="field-price-text">160.000đ/giờ</span>
                                    </div>
                                    <a href="#" data-pending-feature="Xem chi tiết sân bóng" class="btn btn-brand-outline btn-sm">
                                        Xem chi tiết
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 9.5. Khu vực hướng dẫn đặt sân (4 bước) -->
        <section class="py-5">
            <div class="container">
                <div class="text-center mb-4">
                    <span class="section-eyebrow">Quy trình đơn giản</span>
                    <h2 class="section-heading">Hướng dẫn đặt sân 4 bước</h2>
                    <p class="text-muted-custom mb-0">Các bước thao tác dự kiến giúp khách hàng đặt lịch nhanh chóng và rõ ràng</p>
                </div>

                <div class="row g-4">
                    <div class="col-12 col-sm-6 col-lg-3">
                        <div class="fa-card booking-step-card">
                            <div class="booking-step-icon">
                                <i class="bi bi-search"></i>
                                <span class="booking-step-num">1</span>
                            </div>
                            <h3 class="h6 fw-bold">Tìm kiếm sân bóng</h3>
                            <p class="small text-muted-custom mb-0">
                                Lựa chọn loại sân 5, 7 hoặc 11 người phù hợp với số lượng thành viên đội bóng.
                            </p>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-3">
                        <div class="fa-card booking-step-card">
                            <div class="booking-step-icon">
                                <i class="bi bi-calendar2-week"></i>
                                <span class="booking-step-num">2</span>
                            </div>
                            <h3 class="h6 fw-bold">Chọn ngày và khung giờ</h3>
                            <p class="small text-muted-custom mb-0">
                                Kiểm tra các ca hoạt động từ 06:00 đến 22:00 và mức giá thuê tương ứng.
                            </p>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-3">
                        <div class="fa-card booking-step-card">
                            <div class="booking-step-icon">
                                <i class="bi bi-clipboard2-check"></i>
                                <span class="booking-step-num">3</span>
                            </div>
                            <h3 class="h6 fw-bold">Xác nhận thông tin đặt sân</h3>
                            <p class="small text-muted-custom mb-0">
                                Kiểm tra lại ngày thi đấu, tổng chi phí và ghi chú yêu cầu trước khi gửi đơn.
                            </p>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-3">
                        <div class="fa-card booking-step-card">
                            <div class="booking-step-icon">
                                <i class="bi bi-shield-check"></i>
                                <span class="booking-step-num">4</span>
                            </div>
                            <h3 class="h6 fw-bold">Thanh toán và nhận xác nhận</h3>
                            <p class="small text-muted-custom mb-0">
                                Nhân viên đối soát, xác nhận giữ lịch sân và cập nhật trạng thái đơn rõ ràng.
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 9.6. Khu vực ưu điểm dịch vụ -->
        <section class="py-5 bg-white border-top">
            <div class="container">
                <div class="text-center mb-4">
                    <span class="section-eyebrow">Trải nghiệm người dùng</span>
                    <h2 class="section-heading">Ưu điểm của hệ thống</h2>
                </div>

                <div class="row g-4">
                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card p-4 h-100 d-flex align-items-start gap-3">
                            <div class="advantage-icon"><i class="bi bi-laptop"></i></div>
                            <div>
                                <h3 class="h6 fw-bold mb-1">Đặt sân thuận tiện</h3>
                                <p class="small text-muted-custom mb-0">
                                    Giao diện trực quan trên cả máy tính và điện thoại, dễ dàng tra cứu khung giờ.
                                </p>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card p-4 h-100 d-flex align-items-start gap-3">
                            <div class="advantage-icon"><i class="bi bi-cash-stack"></i></div>
                            <div>
                                <h3 class="h6 fw-bold mb-1">Giá thuê rõ ràng</h3>
                                <p class="small text-muted-custom mb-0">
                                    Hiển thị minh bạch đơn giá theo loại sân, khung giờ sáng/tối và ngày cuối tuần.
                                </p>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card p-4 h-100 d-flex align-items-start gap-3">
                            <div class="advantage-icon"><i class="bi bi-calendar-check"></i></div>
                            <div>
                                <h3 class="h6 fw-bold mb-1">Quản lý lịch đặt sân</h3>
                                <p class="small text-muted-custom mb-0">
                                    Theo dõi trạng thái đơn đặt sân, lịch sử thi đấu và cơ chế khóa ca chống trùng lịch.
                                </p>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-md-6 col-lg-3">
                        <div class="fa-card p-4 h-100 d-flex align-items-start gap-3">
                            <div class="advantage-icon"><i class="bi bi-headset"></i></div>
                            <div>
                                <h3 class="h6 fw-bold mb-1">Hỗ trợ khách hàng</h3>
                                <p class="small text-muted-custom mb-0">
                                    Đội ngũ nhân viên trực sân tiếp nhận xác nhận đơn và hỗ trợ điều chỉnh theo quy định.
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 9.7. Khu vực kêu gọi hành động (CTA) -->
        <section class="py-5">
            <div class="container">
                <div class="fa-cta-box text-center shadow-sm">
                    <h2 class="h3 fw-bold mb-2">Sẵn sàng cho trận đấu tiếp theo?</h2>
                    <p class="mb-4 text-light opacity-75">
                        Khám phá danh sách các mặt sân bóng của <c:out value="${brandName}" /> và chọn sân phù hợp cho đội của bạn.
                    </p>
                    <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand btn-lg px-4">
                        <i class="bi bi-arrow-right-circle me-2"></i>Xem danh sách sân bóng
                    </a>
                </div>
            </div>
        </section>
    </main>

    <!-- Footer Khách hàng -->
    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />

    <!-- Scripts dùng chung -->
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
