<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản lý bảng giá thuê sân" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="activeAdminMenu" value="pricing" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body>

    <div id="mgmtWrapper" class="mgmt-wrapper">
        <jsp:include page="/WEB-INF/views/common/admin-sidebar.jsp" />

        <div class="mgmt-main">
            <jsp:include page="/WEB-INF/views/common/admin-header.jsp" />

            <main class="mgmt-content">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-3">
                    <div>
                        <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                            <jsp:param name="breadcrumbRootLabel" value="Trang quản trị" />
                            <jsp:param name="breadcrumbRootUrl" value="/admin/dashboard" />
                            <jsp:param name="breadcrumbCurrent" value="Quản lý giá thuê" />
                        </jsp:include>
                        <h2 class="h4 fw-bold text-dark mt-2 mb-1">Quản lý bảng giá thuê sân bóng</h2>
                        <p class="text-muted-custom small mb-0">
                            Cấu hình đơn giá thuê theo tổ hợp Loại sân, Khung giờ và Loại ngày (Ngày thường / Cuối tuần).
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/pricing?action=create"
                       class="btn btn-brand align-self-start align-self-md-center shadow-sm">
                        <i class="bi bi-plus-circle me-1"></i>Thêm bảng giá
                    </a>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <!-- 1. Thống kê bảng giá -->
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-4">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Tổng cấu hình giá</div>
                                <div class="kpi-value"><c:out value="${pageData.totalAll}" /></div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-blue">
                                <i class="bi bi-tags"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-4">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đang hoạt động</div>
                                <div class="kpi-value text-green-dark"><c:out value="${pageData.totalActive}" /></div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-green">
                                <i class="bi bi-check-circle-fill"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-4">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Ngừng hoạt động</div>
                                <div class="kpi-value text-secondary"><c:out value="${pageData.totalInactive}" /></div>
                            </div>
                            <div class="kpi-icon-box" style="background-color: #F1F5F9; color: #475569;">
                                <i class="bi bi-pause-circle-fill"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 2. Thanh tìm kiếm và lọc bảng giá -->
                <div class="fa-card p-3 p-md-4 mb-4">
                    <form action="${pageContext.request.contextPath}/admin/pricing" method="get" class="row g-3 align-items-end">
                        <div class="col-12 col-md-4 col-xl-3">
                            <label for="prKeyword" class="form-label">Từ khóa</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                                <input type="text"
                                       id="prKeyword"
                                       name="keyword"
                                       value="<c:out value='${pageData.keyword}' />"
                                       class="form-control"
                                       placeholder="Tên loại sân, ca, giờ...">
                            </div>
                        </div>

                        <div class="col-6 col-md-4 col-xl-2">
                            <label for="prFieldTypeId" class="form-label">Loại sân</label>
                            <select id="prFieldTypeId" name="fieldTypeId" class="form-select">
                                <option value="">Tất cả loại sân</option>
                                <c:forEach var="ft" items="${fieldTypes}">
                                    <option value="${ft.id}" ${pageData.fieldTypeId == ft.id ? 'selected' : ''}>
                                        <c:out value="${ft.name}" />
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-6 col-md-4 col-xl-2">
                            <label for="prTimeSlotId" class="form-label">Khung giờ</label>
                            <select id="prTimeSlotId" name="timeSlotId" class="form-select">
                                <option value="">Tất cả khung giờ</option>
                                <c:forEach var="ts" items="${timeSlots}">
                                    <option value="${ts.id}" ${pageData.timeSlotId == ts.id ? 'selected' : ''}>
                                        <c:out value="${ts.timeRangeFormatted}" />
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-6 col-md-4 col-xl-2">
                            <label for="prDayType" class="form-label">Loại ngày</label>
                            <select id="prDayType" name="dayType" class="form-select">
                                <option value="" ${empty pageData.dayType ? 'selected' : ''}>Tất cả</option>
                                <option value="WEEKDAY" ${pageData.dayType == 'WEEKDAY' ? 'selected' : ''}>Ngày thường</option>
                                <option value="WEEKEND" ${pageData.dayType == 'WEEKEND' ? 'selected' : ''}>Cuối tuần</option>
                            </select>
                        </div>

                        <div class="col-6 col-md-3 col-xl-1">
                            <label for="prStatus" class="form-label">Trạng thái</label>
                            <select id="prStatus" name="status" class="form-select">
                                <option value="" ${empty pageData.status ? 'selected' : ''}>Tất cả</option>
                                <option value="ACTIVE" ${pageData.status == 'ACTIVE' ? 'selected' : ''}>Đang áp dụng</option>
                                <option value="INACTIVE" ${pageData.status == 'INACTIVE' ? 'selected' : ''}>Ngừng áp dụng</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-5 col-xl-2 d-flex flex-wrap gap-2">
                            <button type="submit" class="btn btn-brand px-3">
                                <i class="bi bi-search me-1"></i>Lọc
                            </button>
                            <a href="${pageContext.request.contextPath}/admin/pricing"
                               class="btn btn-outline-secondary px-3">
                                Đặt lại
                            </a>
                        </div>
                    </form>
                </div>

                <!-- 3. Bảng danh sách giá thuê -->
                <div class="fa-card overflow-hidden">
                    <div class="p-3 p-md-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                        <div class="fw-bold text-dark">Danh sách bảng giá thuê sân</div>
                        <div class="small text-muted-custom">
                            Tổng số kết quả: <strong><c:out value="${pageData.totalItems}" /></strong>
                            &bull; Trang <strong><c:out value="${pageData.currentPage}" />/<c:out value="${pageData.totalPages}" /></strong>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty pageData.items}">
                            <div class="empty-state-box border-0 rounded-0">
                                <div class="empty-state-icon">
                                    <i class="bi bi-tags"></i>
                                </div>
                                <p class="fw-semibold text-dark mb-2">Không tìm thấy cấu hình bảng giá phù hợp.</p>
                                <a href="${pageContext.request.contextPath}/admin/pricing"
                                   class="btn btn-brand-outline btn-sm px-3">
                                    Xem toàn bộ bảng giá
                                </a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table fa-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 60px;">STT</th>
                                            <th>Loại sân</th>
                                            <th>Khung giờ</th>
                                            <th style="width: 195px;">Loại ngày</th>
                                            <th class="text-end" style="width: 155px;">Giá thuê</th>
                                            <th style="width: 160px;">Trạng thái</th>
                                            <th class="text-end" style="width: 225px;">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${pageData.items}" varStatus="loop">
                                            <tr>
                                                <td class="text-muted-custom fw-semibold">
                                                    <c:out value="${pageData.offset + loop.index + 1}" />
                                                </td>
                                                <td>
                                                    <span class="field-type-badge">
                                                        <c:out value="${item.fieldTypeName}" />
                                                    </span>
                                                    <c:if test="${item.fieldTypeStatus == 'INACTIVE'}">
                                                        <span class="badge bg-secondary-subtle text-secondary ms-1">Loại sân ngừng HĐ</span>
                                                    </c:if>
                                                </td>
                                                <td>
                                                    <div class="fw-semibold text-dark"><c:out value="${item.timeRangeFormatted}" /></div>
                                                    <div class="small text-muted-custom"><c:out value="${item.timeSlotName}" /></div>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${item.dayType == 'WEEKEND'}">
                                                            <span class="badge bg-warning-subtle text-dark border border-warning-subtle px-2 py-1">
                                                                <i class="bi bi-calendar-event me-1"></i>Cuối tuần (T7 - CN)
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-light text-dark border px-2 py-1">
                                                                <i class="bi bi-calendar-week me-1"></i>Ngày thường (T2 - T6)
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-end fw-bold text-green-dark">
                                                    <c:out value="${item.priceFormatted}" />
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${item.status == 'ACTIVE'}">
                                                            <span class="status-badge status-field-active">
                                                                <i class="bi bi-check-circle-fill"></i>Đang áp dụng
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="status-badge status-field-inactive">
                                                                <i class="bi bi-pause-circle-fill"></i>Ngừng áp dụng
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-end text-nowrap">
                                                    <a href="${pageContext.request.contextPath}/admin/pricing?action=edit&amp;id=${item.id}"
                                                       class="btn btn-sm btn-outline-primary me-1"
                                                       title="Chỉnh sửa bảng giá">
                                                        <i class="bi bi-pencil-square"></i> Sửa
                                                    </a>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-warning me-1"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#togglePricingStatusModal"
                                                            data-pr-id="${item.id}"
                                                            data-pr-label="<c:out value='${item.fieldTypeName} - ${item.timeRangeFormatted} (${item.dayTypeLabel})' />"
                                                            data-pr-status="${item.status}"
                                                            title="Thay đổi trạng thái">
                                                        <i class="bi bi-arrow-repeat"></i> Trạng thái
                                                    </button>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-danger"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#deletePricingModal"
                                                            data-pr-id="${item.id}"
                                                            data-pr-label="<c:out value='${item.fieldTypeName} - ${item.timeRangeFormatted} (${item.dayTypeLabel})' />"
                                                            title="Xóa bảng giá">
                                                        <i class="bi bi-trash"></i> Xóa
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <c:if test="${pageData.totalPages > 1}">
                                <nav aria-label="Phân trang bảng giá" class="p-3 border-top bg-light">
                                    <ul class="pagination flex-wrap justify-content-center mb-0">
                                        <c:choose>
                                            <c:when test="${pageData.currentPage > 1}">
                                                <c:url var="prevUrl" value="/admin/pricing">
                                                    <c:param name="page" value="${pageData.currentPage - 1}" />
                                                    <c:if test="${not empty pageData.keyword}"><c:param name="keyword" value="${pageData.keyword}" /></c:if>
                                                    <c:if test="${not empty pageData.fieldTypeId}"><c:param name="fieldTypeId" value="${pageData.fieldTypeId}" /></c:if>
                                                    <c:if test="${not empty pageData.timeSlotId}"><c:param name="timeSlotId" value="${pageData.timeSlotId}" /></c:if>
                                                    <c:if test="${not empty pageData.dayType}"><c:param name="dayType" value="${pageData.dayType}" /></c:if>
                                                    <c:if test="${not empty pageData.status}"><c:param name="status" value="${pageData.status}" /></c:if>
                                                </c:url>
                                                <li class="page-item">
                                                    <a class="page-link text-dark" href="${prevUrl}">&laquo; Trang trước</a>
                                                </li>
                                            </c:when>
                                            <c:otherwise>
                                                <li class="page-item disabled">
                                                    <span class="page-link">&laquo; Trang trước</span>
                                                </li>
                                            </c:otherwise>
                                        </c:choose>

                                        <c:forEach begin="1" end="${pageData.totalPages}" var="p">
                                            <c:url var="pageUrl" value="/admin/pricing">
                                                <c:param name="page" value="${p}" />
                                                <c:if test="${not empty pageData.keyword}"><c:param name="keyword" value="${pageData.keyword}" /></c:if>
                                                <c:if test="${not empty pageData.fieldTypeId}"><c:param name="fieldTypeId" value="${pageData.fieldTypeId}" /></c:if>
                                                <c:if test="${not empty pageData.timeSlotId}"><c:param name="timeSlotId" value="${pageData.timeSlotId}" /></c:if>
                                                <c:if test="${not empty pageData.dayType}"><c:param name="dayType" value="${pageData.dayType}" /></c:if>
                                                <c:if test="${not empty pageData.status}"><c:param name="status" value="${pageData.status}" /></c:if>
                                            </c:url>
                                            <li class="page-item ${p == pageData.currentPage ? 'active' : ''}">
                                                <a class="page-link ${p == pageData.currentPage ? 'bg-success border-success text-white' : 'text-dark'}"
                                                   href="${pageUrl}">${p}</a>
                                            </li>
                                        </c:forEach>

                                        <c:choose>
                                            <c:when test="${pageData.currentPage < pageData.totalPages}">
                                                <c:url var="nextUrl" value="/admin/pricing">
                                                    <c:param name="page" value="${pageData.currentPage + 1}" />
                                                    <c:if test="${not empty pageData.keyword}"><c:param name="keyword" value="${pageData.keyword}" /></c:if>
                                                    <c:if test="${not empty pageData.fieldTypeId}"><c:param name="fieldTypeId" value="${pageData.fieldTypeId}" /></c:if>
                                                    <c:if test="${not empty pageData.timeSlotId}"><c:param name="timeSlotId" value="${pageData.timeSlotId}" /></c:if>
                                                    <c:if test="${not empty pageData.dayType}"><c:param name="dayType" value="${pageData.dayType}" /></c:if>
                                                    <c:if test="${not empty pageData.status}"><c:param name="status" value="${pageData.status}" /></c:if>
                                                </c:url>
                                                <li class="page-item">
                                                    <a class="page-link text-dark" href="${nextUrl}">Trang sau &raquo;</a>
                                                </li>
                                            </c:when>
                                            <c:otherwise>
                                                <li class="page-item disabled">
                                                    <span class="page-link">Trang sau &raquo;</span>
                                                </li>
                                            </c:otherwise>
                                        </c:choose>
                                    </ul>
                                </nav>
                            </c:if>
                        </c:otherwise>
                    </c:choose>
                </div>
            </main>

            <jsp:include page="/WEB-INF/views/common/admin-footer.jsp" />
        </div>
    </div>

    <!-- Modal thay đổi trạng thái bảng giá -->
    <div class="modal fade" id="togglePricingStatusModal" tabindex="-1" aria-labelledby="togglePricingStatusLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/pricing" method="post">
                    <input type="hidden" name="action" value="toggle-status">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" name="id" id="togglePricingIdInput" value="">

                    <div class="modal-header">
                        <h5 class="modal-title fw-bold" id="togglePricingStatusLabel">Xác nhận thay đổi trạng thái bảng giá</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2">
                            Bạn muốn chuyển cấu hình giá <strong id="togglePricingLabelDisplay"></strong> sang trạng thái
                            <strong id="togglePricingTargetDisplay"></strong>?
                        </p>
                        <p class="small text-muted-custom mb-0">
                            Khi ngừng áp dụng, khung giờ này sẽ không được phép đặt mới cho tới khi có bảng giá hoạt động trở lại.
                        </p>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-brand">Xác nhận</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal xóa bảng giá -->
    <div class="modal fade" id="deletePricingModal" tabindex="-1" aria-labelledby="deletePricingLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/pricing" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" name="id" id="deletePricingIdInput" value="">

                    <div class="modal-header">
                        <h5 class="modal-title fw-bold text-danger" id="deletePricingLabel">Xác nhận xóa bảng giá</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2">
                            Bạn có chắc chắn muốn xóa cấu hình bảng giá <strong id="deletePricingLabelDisplay"></strong> không?
                        </p>
                        <p class="small text-muted-custom mb-0">
                            Các đơn đặt sân đã tạo trước đó vẫn giữ nguyên đơn giá lịch sử và không bị ảnh hưởng.
                        </p>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-danger">Xác nhận xóa</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
