<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Liên hệ" scope="request" />
<c:set var="pageCss" value="customer" scope="request" />
<c:set var="activeMenu" value="contact" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Header Khách hàng -->
    <jsp:include page="/WEB-INF/views/common/customer-header.jsp" />

    <!-- Tiêu đề trang & Breadcrumb -->
    <section class="page-banner-header">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                <jsp:param name="breadcrumbCurrent" value="Liên hệ" />
            </jsp:include>
            <h1 class="h3 fw-bold mt-2 mb-1">Liên hệ &amp; Hỗ trợ</h1>
            <p class="text-muted-custom small mb-0">
                Giải đáp thắc mắc về quy định đặt sân, bảng giá khung giờ và hỗ trợ tổ chức giải phong trào
            </p>
        </div>
    </section>

    <main class="flex-grow-1 py-5">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <div class="row g-4">
                <!-- Cột trái: Giới thiệu, thông tin hỗ trợ đang cập nhật & giờ hoạt động -->
                <div class="col-12 col-lg-5">
                    <div class="fa-card p-4 h-100">
                        <span class="section-eyebrow">Về hệ thống</span>
                        <h2 class="h4 fw-bold mb-3"><c:out value="${brandName}" /></h2>
                        <p class="text-muted-custom small mb-4">
                            <strong><c:out value="${brandName}" /></strong> là hệ thống quản lý và đặt lịch sân bóng cỏ nhân tạo
                            phục vụ đồ án học phần phát triển ứng dụng Java Web, hướng tới trải nghiệm đặt sân rõ ràng,
                            thuận tiện cho khách hàng và dễ dàng vận hành cho nhân viên trực sân.
                        </p>

                        <div class="border-top pt-3 mb-4">
                            <h3 class="h6 fw-bold mb-3">Thông tin hỗ trợ (Đang cập nhật)</h3>
                            <div class="d-flex align-items-start gap-3 mb-3">
                                <div class="advantage-icon"><i class="bi bi-geo-alt"></i></div>
                                <div>
                                    <div class="fw-semibold small">Địa điểm cụm sân</div>
                                    <div class="text-muted-custom small">Đang cập nhật (Khu liên hợp thể thao minh họa đồ án)</div>
                                </div>
                            </div>

                            <div class="d-flex align-items-start gap-3 mb-3">
                                <div class="advantage-icon"><i class="bi bi-telephone"></i></div>
                                <div>
                                    <div class="fw-semibold small">Điện thoại trực bàn sân</div>
                                    <div class="text-muted-custom small">Đang cập nhật</div>
                                </div>
                            </div>

                            <div class="d-flex align-items-start gap-3">
                                <div class="advantage-icon"><i class="bi bi-envelope"></i></div>
                                <div>
                                    <div class="fw-semibold small">Hòm thư hỗ trợ</div>
                                    <div class="text-muted-custom small">support@football-arena.example (Minh họa)</div>
                                </div>
                            </div>
                        </div>

                        <div class="p-3 rounded-3 bg-green-soft border border-success-subtle">
                            <h3 class="h6 fw-bold text-green-dark mb-2">
                                <i class="bi bi-clock-history me-1"></i>Giờ hoạt động dự kiến
                            </h3>
                            <div class="d-flex justify-content-between small mb-1">
                                <span>Ngày thường (Thứ Hai – Thứ Sáu):</span>
                                <strong>06:00 – 22:00</strong>
                            </div>
                            <div class="d-flex justify-content-between small">
                                <span>Cuối tuần (Thứ Bảy – Chủ Nhật):</span>
                                <strong>06:00 – 22:00</strong>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Cột phải: Form gửi thông tin liên hệ -->
                <div class="col-12 col-lg-7">
                    <div class="fa-card p-4 p-md-5">
                        <h2 class="h4 fw-bold mb-1">Gửi tin nhắn cho chúng tôi</h2>
                        <p class="text-muted-custom small mb-4">
                            Điền các thông tin bên dưới. Lưu ý: ở giai đoạn giao diện hiện tại, biểu mẫu chưa lưu vào cơ sở dữ liệu hoặc gửi email thực tế.
                        </p>

                        <form action="${pageContext.request.contextPath}/contact"
                              method="post"
                              data-ui-pending-form="Gửi biểu mẫu liên hệ"
                              novalidate>
                            <div class="row g-3">
                                <div class="col-12 col-md-6">
                                    <label for="contactFullName" class="form-label">
                                        Họ và tên <span class="text-danger">*</span>
                                    </label>
                                    <input type="text"
                                           id="contactFullName"
                                           name="fullName"
                                           class="form-control"
                                           placeholder="Nhập họ và tên của bạn"
                                           required>
                                    <div class="invalid-feedback">Vui lòng nhập họ và tên.</div>
                                </div>

                                <div class="col-12 col-md-6">
                                    <label for="contactPhone" class="form-label">
                                        Số điện thoại <span class="text-danger">*</span>
                                    </label>
                                    <input type="tel"
                                           id="contactPhone"
                                           name="phone"
                                           class="form-control"
                                           placeholder="Ví dụ: 0900000123"
                                           pattern="[0-9]{9,15}"
                                           required>
                                    <div class="invalid-feedback">Vui lòng nhập số điện thoại hợp lệ (9–15 chữ số).</div>
                                </div>

                                <div class="col-12">
                                    <label for="contactEmail" class="form-label">
                                        Địa chỉ Email <span class="text-danger">*</span>
                                    </label>
                                    <input type="email"
                                           id="contactEmail"
                                           name="email"
                                           class="form-control"
                                           placeholder="tenban@example.com"
                                           required>
                                    <div class="invalid-feedback">Vui lòng nhập địa chỉ email hợp lệ.</div>
                                </div>

                                <div class="col-12">
                                    <label for="contactSubject" class="form-label">
                                        Tiêu đề liên hệ <span class="text-danger">*</span>
                                    </label>
                                    <input type="text"
                                           id="contactSubject"
                                           name="subject"
                                           class="form-control"
                                           placeholder="Ví dụ: Tư vấn thuê sân tổ chức giải sinh viên"
                                           required>
                                    <div class="invalid-feedback">Vui lòng nhập tiêu đề liên hệ.</div>
                                </div>

                                <div class="col-12">
                                    <label for="contactMessage" class="form-label">
                                        Nội dung chi tiết <span class="text-danger">*</span>
                                    </label>
                                    <textarea id="contactMessage"
                                              name="message"
                                              rows="4"
                                              class="form-control"
                                              placeholder="Mô tả rõ yêu cầu hoặc câu hỏi của bạn..."
                                              required></textarea>
                                    <div class="invalid-feedback">Vui lòng nhập nội dung liên hệ.</div>
                                </div>

                                <div class="col-12 pt-2">
                                    <button type="submit" class="btn btn-brand px-4 py-2">
                                        <i class="bi bi-send me-2"></i>Gửi thông tin liên hệ
                                    </button>
                                </div>
                            </div>

                            <div data-pending-feedback></div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- Footer Khách hàng -->
    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />

    <!-- Scripts dùng chung -->
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
