<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Lịch sân - ${scheduleResult.field.name}" scope="request" />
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
                <jsp:param name="breadcrumbCurrent" value="Lịch sân: ${scheduleResult.field.name}" />
            </jsp:include>
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mt-2">
                <div>
                    <h1 class="h3 fw-bold mb-1">
                        Lịch sân: <c:out value="${scheduleResult.field.name}" />
                    </h1>
                    <div class="d-flex flex-wrap align-items-center gap-2 mt-2">
                        <span class="field-type-badge"><c:out value="${scheduleResult.field.fieldTypeName}" /></span>
                        <span class="badge bg-light text-dark border px-2 py-1">
                            <i class="bi bi-calendar-event text-success me-1"></i>
                            <c:out value="${scheduleResult.bookingDateFormatted}" /> &bull;
                            <c:out value="${scheduleResult.dayTypeLabel}" />
                        </span>
                    </div>
                </div>
                <div class="d-flex flex-wrap gap-2">
                    <a href="${pageContext.request.contextPath}/fields/search?date=${scheduleResult.bookingDateIso}&amp;fieldTypeId=${scheduleResult.field.fieldTypeId}"
                       class="btn btn-brand-outline btn-sm">
                        <i class="bi bi-search me-1"></i>Tìm sân trống khác
                    </a>
                    <c:choose>
                        <c:when test="${scheduleResult.fieldBookable}">
                            <a href="${pageContext.request.contextPath}/fields/detail?id=${scheduleResult.field.id}"
                               class="btn btn-outline-secondary btn-sm">
                                <i class="bi bi-arrow-left me-1"></i>Chi tiết sân
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/fields"
                               class="btn btn-outline-secondary btn-sm">
                                <i class="bi bi-arrow-left me-1"></i>Danh sách sân
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </section>

    <main class="flex-grow-1 py-4">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <!-- Cảnh báo cho Admin/Staff nếu sân hiện đang bảo trì hoặc ngừng hoạt động -->
            <c:if test="${not scheduleResult.fieldBookable}">
                <div class="alert alert-warning fa-alert d-flex align-items-center gap-2 mb-4" role="alert">
                    <i class="bi bi-exclamation-triangle-fill flex-shrink-0"></i>
                    <span>
                        Sân này hiện không ở trạng thái <strong>Đang hoạt động</strong> (hoặc loại sân đang ngừng hoạt động) nên không mở đặt sân công khai.
                    </span>
                </div>
            </c:if>

            <!-- Bộ chọn ngày xem lịch -->
            <div class="fa-card p-3 p-md-4 mb-4">
                <form action="${pageContext.request.contextPath}/fields/availability" method="get" class="row g-3 align-items-end">
                    <input type="hidden" name="fieldId" value="${scheduleResult.field.id}">

                    <div class="col-12 col-sm-6 col-md-4">
                        <label for="availDateInput" class="form-label">Chọn ngày xem lịch</label>
                        <input type="date"
                               id="availDateInput"
                               name="date"
                               value="<c:out value='${scheduleResult.bookingDateIso}' />"
                               min="${todayIso}"
                               max="${maxDateIso}"
                               class="form-control"
                               required>
                    </div>

                    <div class="col-12 col-sm-6 col-md-3">
                        <button type="submit" class="btn btn-brand w-100">
                            <i class="bi bi-calendar-check me-1"></i>Kiểm tra lịch sân
                        </button>
                    </div>

                    <!-- Chú thích 4 màu trạng thái khung giờ -->
                    <div class="col-12 col-md-5 d-flex flex-wrap justify-content-md-end gap-2">
                        <span class="status-badge status-field-active">
                            <i class="bi bi-check-circle-fill"></i>Còn trống (<c:out value="${scheduleResult.availableCount}" />)
                        </span>
                        <span class="status-badge status-booking-cancelled">
                            <i class="bi bi-x-circle-fill"></i>Đã đặt (<c:out value="${scheduleResult.bookedCount}" />)
                        </span>
                        <span class="status-badge status-field-inactive">
                            <i class="bi bi-clock-history"></i>Đã qua / Ngừng (<c:out value="${scheduleResult.unavailableCount}" />)
                        </span>
                        <span class="status-badge status-field-maintenance">
                            <i class="bi bi-tag"></i>Chưa có giá (<c:out value="${scheduleResult.noPriceCount}" />)
                        </span>
                    </div>
                </form>
            </div>

            <!-- Thông báo lỗi nếu ngày vượt quá giới hạn hoặc ở quá khứ -->
            <c:if test="${not scheduleResult.valid and not empty scheduleResult.errorMessage}">
                <div class="alert alert-danger fa-alert d-flex align-items-center gap-2 mb-4" role="alert">
                    <i class="bi bi-exclamation-octagon-fill flex-shrink-0"></i>
                    <span><c:out value="${scheduleResult.errorMessage}" /></span>
                </div>
            </c:if>

            <!-- Danh sách khung giờ theo ngày -->
            <c:if test="${scheduleResult.valid}">
                <c:choose>
                    <c:when test="${empty scheduleResult.slots}">
                        <div class="empty-state-box">
                            <div class="empty-state-icon">
                                <i class="bi bi-clock"></i>
                            </div>
                            <p class="fw-semibold text-dark mb-0">Hệ thống chưa có khung giờ nào để hiển thị.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="row g-3">
                            <c:forEach var="slotItem" items="${scheduleResult.slots}">
                                <div class="col-12 col-sm-6 col-md-4 col-lg-3">
                                    <c:choose>
                                        <c:when test="${slotItem.available}">
                                            <div class="fa-card p-3 h-100 d-flex flex-column"
                                                 style="border-left: 4px solid #16A34A; background-color: #FFFFFF;">
                                                <div class="d-flex justify-content-between align-items-center mb-2">
                                                    <span class="fw-bold text-dark">
                                                        <i class="bi bi-clock text-success me-1"></i>
                                                        <c:out value="${slotItem.timeSlot.timeRangeFormatted}" />
                                                    </span>
                                                    <span class="status-badge status-field-active">Còn trống</span>
                                                </div>
                                                <div class="small text-muted-custom mb-2">
                                                    <c:out value="${slotItem.timeSlot.name}" />
                                                </div>
                                                <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center">
                                                    <span class="field-price-text">
                                                        <c:out value="${slotItem.priceFormatted}" />
                                                    </span>
                                                    <button type="button"
                                                            class="btn btn-brand btn-sm py-0 px-2"
                                                            disabled
                                                            aria-disabled="true"
                                                            title="Chức năng đặt sân sẽ được kích hoạt ở Prompt 10">
                                                        Đặt sân
                                                    </button>
                                                </div>
                                            </div>
                                        </c:when>

                                        <c:when test="${slotItem.booked}">
                                            <div class="fa-card p-3 h-100 d-flex flex-column opacity-75"
                                                 style="border-left: 4px solid #DC2626; background-color: #FEF2F2;">
                                                <div class="d-flex justify-content-between align-items-center mb-2">
                                                    <span class="fw-bold text-dark">
                                                        <i class="bi bi-lock-fill text-danger me-1"></i>
                                                        <c:out value="${slotItem.timeSlot.timeRangeFormatted}" />
                                                    </span>
                                                    <span class="status-badge status-booking-cancelled">Đã được đặt</span>
                                                </div>
                                                <div class="small text-muted-custom mb-2">
                                                    <c:out value="${slotItem.timeSlot.name}" />
                                                </div>
                                                <div class="mt-auto pt-2 border-top small text-danger fw-semibold">
                                                    Khung giờ không khả dụng
                                                </div>
                                            </div>
                                        </c:when>

                                        <c:when test="${slotItem.noPrice}">
                                            <div class="fa-card p-3 h-100 d-flex flex-column"
                                                 style="border-left: 4px solid #F59E0B; background-color: #FFFBEB;">
                                                <div class="d-flex justify-content-between align-items-center mb-2">
                                                    <span class="fw-bold text-dark">
                                                        <i class="bi bi-tag text-warning me-1"></i>
                                                        <c:out value="${slotItem.timeSlot.timeRangeFormatted}" />
                                                    </span>
                                                    <span class="status-badge status-field-maintenance">Chưa có bảng giá</span>
                                                </div>
                                                <div class="small text-muted-custom mb-2">
                                                    <c:out value="${slotItem.timeSlot.name}" />
                                                </div>
                                                <div class="mt-auto pt-2 border-top small text-secondary">
                                                    Chưa mở đặt cho khung giờ này
                                                </div>
                                            </div>
                                        </c:when>

                                        <c:otherwise>
                                            <div class="fa-card p-3 h-100 d-flex flex-column opacity-75"
                                                 style="border-left: 4px solid #94A3B8; background-color: #F8FAFC;">
                                                <div class="d-flex justify-content-between align-items-center mb-2">
                                                    <span class="fw-semibold text-secondary">
                                                        <i class="bi bi-clock-history me-1"></i>
                                                        <c:out value="${slotItem.timeSlot.timeRangeFormatted}" />
                                                    </span>
                                                    <span class="status-badge status-field-inactive">
                                                        <c:out value="${slotItem.statusLabel}" />
                                                    </span>
                                                </div>
                                                <div class="small text-muted-custom mb-2">
                                                    <c:out value="${slotItem.timeSlot.name}" />
                                                </div>
                                                <div class="mt-auto pt-2 border-top small text-muted">
                                                    Không thể chọn
                                                </div>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </c:if>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
