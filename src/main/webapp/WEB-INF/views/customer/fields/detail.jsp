<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="${field.name}" scope="request" />
<c:set var="pageCss" value="customer" scope="request" />
<c:set var="activeMenu" value="fields" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body class="d-flex flex-column min-vh-100">

    <jsp:include page="/WEB-INF/views/common/customer-header.jsp" />

    <section class="page-banner-header">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                <jsp:param name="breadcrumbParentLabel" value="Danh sách sân bóng" />
                <jsp:param name="breadcrumbParentUrl" value="/fields" />
                <jsp:param name="breadcrumbCurrent" value="${field.name}" />
            </jsp:include>
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mt-2">
                <div>
                    <h1 class="h3 fw-bold mb-1"><c:out value="${field.name}" /></h1>
                    <div class="d-flex flex-wrap align-items-center gap-2 mt-2">
                        <span class="field-type-badge"><c:out value="${field.fieldTypeName}" /></span>
                        <span class="status-badge status-field-active">
                            <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                        </span>
                    </div>
                </div>
                <a href="${pageContext.request.contextPath}/fields"
                   class="btn btn-outline-secondary align-self-start align-self-md-center">
                    <i class="bi bi-arrow-left me-1"></i>Quay lại danh sách sân
                </a>
            </div>
        </div>
    </section>

    <main class="flex-grow-1 py-4">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <div class="row g-4">
                <!-- Cột trái: Hình ảnh, mô tả và bảng giá theo ngày thường / cuối tuần -->
                <div class="col-12 col-lg-8">
                    <div class="fa-card overflow-hidden mb-4">
                        <img src="${pageContext.request.contextPath}${field.displayImagePath}"
                             alt="Hình ảnh sân <c:out value='${field.name}' />"
                             onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/images/fields/default-field.jpg';"
                             class="w-100"
                             style="max-height: 430px; object-fit: cover;">
                    </div>

                    <div class="fa-card p-4 mb-4">
                        <h2 class="h5 fw-bold text-dark mb-3">Giới thiệu mặt sân</h2>
                        <p class="text-secondary mb-0" style="line-height: 1.7;">
                            <c:choose>
                                <c:when test="${not empty field.description}">
                                    <c:out value="${field.description}" />
                                </c:when>
                                <c:otherwise>
                                    Sân bóng tiêu chuẩn tại <c:out value="${brandName}" />, được trang bị mặt cỏ nhân tạo êm chân,
                                    hệ thống thoát nước và đèn pha chiếu sáng phục vụ các trận đấu tập luyện và giao hữu phong trào.
                                </c:otherwise>
                            </c:choose>
                        </p>
                    </div>

                    <!-- Bảng giá thuê theo ngày thường và cuối tuần (Dữ liệu thực tế từ bảng pricing_rules) -->
                    <div class="fa-card overflow-hidden">
                        <div class="p-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <div>
                                <h2 class="h5 fw-bold text-dark mb-1">Bảng giá thuê theo khung giờ</h2>
                                <p class="small text-muted-custom mb-0">
                                    Áp dụng cho <c:out value="${field.fieldTypeName}" /> theo Ngày thường (Thứ 2 – Thứ 6) và Cuối tuần (Thứ 7 &amp; Chủ Nhật)
                                </p>
                            </div>
                        </div>

                        <c:choose>
                            <c:when test="${empty pricingSchedule or not pricingSchedule.hasPricing}">
                                <div class="p-4 text-center text-muted-custom">
                                    <i class="bi bi-tag fs-3 d-block mb-2 text-secondary"></i>
                                    <span class="fw-semibold text-dark">Chưa cập nhật giá</span>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table fa-table mb-0">
                                        <thead>
                                            <tr>
                                                <th>Khung giờ</th>
                                                <th>Thời gian</th>
                                                <th class="text-end">Ngày thường (T2 - T6)</th>
                                                <th class="text-end">Cuối tuần (T7 - CN)</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="row" items="${pricingSchedule.rows}">
                                                <tr>
                                                    <td class="fw-semibold text-dark">
                                                        <c:out value="${row.timeSlot.name}" />
                                                    </td>
                                                    <td>
                                                        <span class="badge bg-light text-dark border px-2 py-1">
                                                            <i class="bi bi-clock me-1 text-success"></i><c:out value="${row.timeSlot.timeRangeFormatted}" />
                                                        </span>
                                                    </td>
                                                    <td class="text-end fw-semibold text-dark">
                                                        <c:out value="${row.weekdayPriceFormatted}" />
                                                    </td>
                                                    <td class="text-end fw-bold text-green-dark">
                                                        <c:out value="${row.weekendPriceFormatted}" />
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <!-- Cột phải: Thông số kỹ thuật, giá tham khảo & khung đặt sân -->
                <div class="col-12 col-lg-4">
                    <div class="fa-card p-4 mb-4">
                        <h2 class="h5 fw-bold text-dark mb-3">Thông tin kỹ thuật</h2>

                        <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                            <span class="text-muted-custom small">Tên sân</span>
                            <span class="fw-bold text-dark"><c:out value="${field.name}" /></span>
                        </div>

                        <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                            <span class="text-muted-custom small">Loại sân</span>
                            <span class="fw-semibold text-dark"><c:out value="${field.fieldTypeName}" /></span>
                        </div>

                        <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                            <span class="text-muted-custom small">Số cầu thủ mỗi đội</span>
                            <span class="fw-semibold text-dark">
                                <i class="bi bi-people-fill text-success me-1"></i>
                                <c:out value="${field.playerCount}" /> người / đội
                            </span>
                        </div>

                        <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                            <span class="text-muted-custom small">Giá thuê tham khảo</span>
                            <c:choose>
                                <c:when test="${not empty pricingSchedule and pricingSchedule.hasPricing}">
                                    <span class="field-price-text">Từ <c:out value="${pricingSchedule.minPriceFormatted}" />/giờ</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="fw-semibold text-secondary">Chưa cập nhật giá</span>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="d-flex justify-content-between align-items-center pt-2">
                            <span class="text-muted-custom small">Tình trạng khai thác</span>
                            <span class="status-badge status-field-active">
                                <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                            </span>
                        </div>
                    </div>

                    <div class="fa-card p-4">
                        <h3 class="h6 fw-bold text-dark mb-2">Kiểm tra lịch sân trống theo ngày</h3>
                        <p class="small text-muted-custom mb-3">
                            Chọn ngày để xem chi tiết khung giờ còn trống, khung giờ đã đặt và đơn giá tương ứng.
                        </p>

                        <form action="${pageContext.request.contextPath}/fields/availability" method="get" class="mb-3">
                            <input type="hidden" name="fieldId" value="${field.id}">
                            <div class="mb-2">
                                <label for="detailCheckDate" class="form-label small">Ngày đá bóng</label>
                                <input type="date"
                                       id="detailCheckDate"
                                       name="date"
                                       value="${todayIso}"
                                       min="${todayIso}"
                                       max="${maxDateIso}"
                                       class="form-control"
                                       required>
                            </div>
                            <button type="submit" class="btn btn-brand w-100">
                                <i class="bi bi-calendar3 me-1"></i>Xem lịch sân theo ngày
                            </button>
                        </form>

                        <button type="button" class="btn btn-brand-outline w-100 mb-2" disabled aria-disabled="true">
                            <i class="bi bi-calendar-check me-1"></i>Đặt sân trực tuyến (Đang hoàn thiện)
                        </button>
                        <a href="${pageContext.request.contextPath}/fields" class="btn btn-outline-secondary w-100">
                            <i class="bi bi-grid me-1"></i>Xem các sân bóng khác
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
