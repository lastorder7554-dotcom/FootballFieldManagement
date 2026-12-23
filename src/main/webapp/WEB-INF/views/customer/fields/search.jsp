<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Tìm sân bóng phù hợp" scope="request" />
<c:set var="pageCss" value="customer" scope="request" />
<c:set var="activeMenu" value="search" scope="request" />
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
                <jsp:param name="breadcrumbCurrent" value="Tìm sân trống" />
            </jsp:include>
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mt-2">
                <div>
                    <h1 class="h3 fw-bold mb-1">Tìm sân bóng phù hợp</h1>
                    <p class="text-muted-custom small mb-0">
                        Kiểm tra sân trống theo thời gian thực dựa trên ngày đá bóng, loại sân và các khung giờ liên tiếp (đặt trước tối đa <c:out value="${maxAdvanceDays}" /> ngày).
                    </p>
                </div>
                <a href="${pageContext.request.contextPath}/fields" class="btn btn-outline-secondary btn-sm align-self-start align-self-md-center">
                    <i class="bi bi-grid me-1"></i>Xem toàn bộ sân
                </a>
            </div>
        </div>
    </section>

    <main class="flex-grow-1 py-4">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <!-- Bộ lọc tìm kiếm sân trống -->
            <div class="fa-card p-3 p-md-4 mb-4">
                <form action="${pageContext.request.contextPath}/fields/search" method="get" class="row g-3 align-items-end">
                    <div class="col-12 col-sm-6 col-lg-2">
                        <label for="searchDate" class="form-label">
                            Ngày đá bóng <span class="text-danger">*</span>
                        </label>
                        <input type="date"
                               id="searchDate"
                               name="date"
                               value="<c:out value='${searchResult.bookingDateIso}' />"
                               min="${todayIso}"
                               max="${maxDateIso}"
                               class="form-control ${not empty searchResult.fieldErrors.date ? 'is-invalid' : ''}"
                               required>
                        <c:if test="${not empty searchResult.fieldErrors.date}">
                            <div class="invalid-feedback"><c:out value="${searchResult.fieldErrors.date}" /></div>
                        </c:if>
                    </div>

                    <div class="col-12 col-sm-6 col-lg-2">
                        <label for="searchFieldType" class="form-label">Loại sân</label>
                        <select id="searchFieldType"
                                name="fieldTypeId"
                                class="form-select ${not empty searchResult.fieldErrors.fieldTypeId ? 'is-invalid' : ''}">
                            <option value="">Tất cả loại sân</option>
                            <c:forEach var="ft" items="${activeFieldTypes}">
                                <option value="${ft.id}" ${searchResult.fieldTypeId == ft.id ? 'selected' : ''}>
                                    <c:out value="${ft.name}" />
                                </option>
                            </c:forEach>
                        </select>
                        <c:if test="${not empty searchResult.fieldErrors.fieldTypeId}">
                            <div class="invalid-feedback"><c:out value="${searchResult.fieldErrors.fieldTypeId}" /></div>
                        </c:if>
                    </div>

                    <div class="col-6 col-lg-2">
                        <label for="searchStartSlot" class="form-label">
                            Khung giờ bắt đầu <span class="text-danger">*</span>
                        </label>
                        <select id="searchStartSlot"
                                name="startSlotId"
                                class="form-select ${not empty searchResult.fieldErrors.startSlotId ? 'is-invalid' : ''}"
                                required>
                            <option value="">-- Chọn ca bắt đầu --</option>
                            <c:forEach var="ts" items="${activeTimeSlots}">
                                <option value="${ts.id}" ${searchResult.startSlotId == ts.id ? 'selected' : ''}>
                                    <c:out value="${ts.timeRangeFormatted}" />
                                </option>
                            </c:forEach>
                        </select>
                        <c:if test="${not empty searchResult.fieldErrors.startSlotId}">
                            <div class="invalid-feedback"><c:out value="${searchResult.fieldErrors.startSlotId}" /></div>
                        </c:if>
                    </div>

                    <div class="col-6 col-lg-2">
                        <label for="searchEndSlot" class="form-label">Khung giờ kết thúc</label>
                        <select id="searchEndSlot"
                                name="endSlotId"
                                class="form-select ${not empty searchResult.fieldErrors.endSlotId ? 'is-invalid' : ''}">
                            <option value="">Cùng ca bắt đầu</option>
                            <c:forEach var="ts" items="${activeTimeSlots}">
                                <option value="${ts.id}" ${searchResult.endSlotId == ts.id ? 'selected' : ''}>
                                    <c:out value="${ts.timeRangeFormatted}" />
                                </option>
                            </c:forEach>
                        </select>
                        <c:if test="${not empty searchResult.fieldErrors.endSlotId}">
                            <div class="invalid-feedback"><c:out value="${searchResult.fieldErrors.endSlotId}" /></div>
                        </c:if>
                    </div>

                    <div class="col-12 col-md-6 col-lg-2">
                        <label for="searchKeyword" class="form-label">Tên sân (tùy chọn)</label>
                        <input type="text"
                               id="searchKeyword"
                               name="keyword"
                               value="<c:out value='${searchResult.keyword}' />"
                               class="form-control"
                               placeholder="Ví dụ: Sân A1...">
                    </div>

                    <div class="col-12 col-md-6 col-lg-2 d-flex flex-wrap gap-2">
                        <button type="submit" class="btn btn-brand flex-grow-1">
                            <i class="bi bi-search me-1"></i>Tìm sân trống
                        </button>
                        <a href="${pageContext.request.contextPath}/fields/search"
                           class="btn btn-outline-secondary"
                           title="Đặt lại bộ lọc">
                            <i class="bi bi-arrow-counterclockwise"></i> Đặt lại
                        </a>
                    </div>
                </form>
            </div>

            <!-- Thông báo lỗi kiểm tra đầu vào phía Server -->
            <c:if test="${not searchResult.valid and not empty searchResult.errorMessage}">
                <div class="alert alert-danger fa-alert d-flex align-items-center gap-2 mb-4" role="alert">
                    <i class="bi bi-exclamation-octagon-fill flex-shrink-0"></i>
                    <span><c:out value="${searchResult.errorMessage}" /></span>
                </div>
            </c:if>

            <!-- Kết quả tìm kiếm sân còn trống -->
            <c:if test="${searchResult.valid}">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <div class="small text-secondary">
                        Ngày <strong><c:out value="${searchResult.bookingDateFormatted}" /></strong>
                        (<c:out value="${searchResult.dayTypeLabel}" />) &bull;
                        Khung giờ: <strong><c:out value="${searchResult.selectedTimeRangeFormatted}" /></strong>
                    </div>
                    <div class="small fw-semibold text-green-dark">
                        Tìm thấy <strong><c:out value="${searchResult.results.size()}" /></strong> sân còn trống
                    </div>
                </div>

                <c:choose>
                    <c:when test="${empty searchResult.results}">
                        <div class="empty-state-box">
                            <div class="empty-state-icon">
                                <i class="bi bi-calendar-x"></i>
                            </div>
                            <h2 class="h5 fw-bold text-dark mb-2">Không có sân bóng trống phù hợp yêu cầu.</h2>
                            <p class="text-muted-custom small mb-3">
                                Tất cả các sân thỏa điều kiện đã có người đặt, đang bảo trì hoặc chưa cập nhật bảng giá cho khung giờ này.
                                Hãy thử chọn khung giờ khác hoặc ngày khác.
                            </p>
                            <a href="${pageContext.request.contextPath}/fields/search" class="btn btn-brand-outline px-4">
                                Thử khung giờ khác
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="row g-4">
                            <c:forEach var="item" items="${searchResult.results}">
                                <div class="col-12 col-md-6 col-lg-4">
                                    <div class="fa-card fa-card-hover h-100 d-flex flex-column overflow-hidden">
                                        <a href="${pageContext.request.contextPath}/fields/detail?id=${item.field.id}"
                                           class="text-decoration-none">
                                            <img src="${pageContext.request.contextPath}${item.field.displayImagePath}"
                                                 alt="<c:out value='${item.field.name}' />"
                                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/images/fields/default-field.jpg';"
                                                 class="field-card-thumb">
                                        </a>
                                        <div class="p-4 d-flex flex-column flex-grow-1">
                                            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                                                <span class="field-type-badge">
                                                    <c:out value="${item.field.fieldTypeName}" />
                                                </span>
                                                <span class="status-badge status-field-active">
                                                    <i class="bi bi-check-circle-fill"></i>Còn trống
                                                </span>
                                            </div>

                                            <h2 class="h5 fw-bold text-dark mb-2">
                                                <a href="${pageContext.request.contextPath}/fields/detail?id=${item.field.id}"
                                                   class="text-decoration-none text-dark">
                                                    <c:out value="${item.field.name}" />
                                                </a>
                                            </h2>

                                            <div class="small text-secondary mb-3">
                                                <div class="mb-1">
                                                    <i class="bi bi-clock text-success me-1"></i>
                                                    Khung giờ: <strong><c:out value="${item.timeRangeFormatted}" /></strong>
                                                    (<c:out value="${item.slotCount}" /> ca)
                                                </div>
                                                <div>
                                                    <i class="bi bi-cash-stack text-success me-1"></i>
                                                    Tổng giá dự kiến:
                                                    <span class="field-price-text ms-1">
                                                        <c:out value="${item.estimatedTotalPriceFormatted}" />
                                                    </span>
                                                </div>
                                            </div>

                                            <div class="mt-auto pt-3 border-top d-flex flex-column gap-2">
                                                <div class="d-flex gap-2">
                                                    <a href="${pageContext.request.contextPath}/fields/availability?fieldId=${item.field.id}&amp;date=${item.bookingDateIso}"
                                                       class="btn btn-brand-outline btn-sm flex-grow-1">
                                                        <i class="bi bi-calendar3 me-1"></i>Xem lịch sân
                                                    </a>
                                                    <a href="${pageContext.request.contextPath}/fields/detail?id=${item.field.id}"
                                                       class="btn btn-outline-secondary btn-sm flex-grow-1">
                                                        Xem chi tiết
                                                    </a>
                                                </div>
                                                <button type="button"
                                                        class="btn btn-brand btn-sm w-100"
                                                        disabled
                                                        aria-disabled="true"
                                                        title="Chức năng đặt sân sẽ được kích hoạt ở Prompt 10">
                                                    <i class="bi bi-calendar-check me-1"></i>Đặt sân (Sẽ mở ở bước tiếp theo)
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>

                        <p class="small text-muted-custom text-center mt-4 mb-0">
                            <i class="bi bi-info-circle me-1"></i>
                            Tình trạng sân trống phản ánh dữ liệu thực tế tại thời điểm tra cứu và sẽ được hệ thống xác nhận lại trước khi ghi đơn đặt sân.
                        </p>
                    </c:otherwise>
                </c:choose>
            </c:if>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
