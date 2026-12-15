<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản lý sân bóng" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="activeAdminMenu" value="fields" scope="request" />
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
                <!-- Breadcrumb & Nút thêm sân bóng -->
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-3">
                    <div>
                        <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                            <jsp:param name="breadcrumbRootLabel" value="Trang quản trị" />
                            <jsp:param name="breadcrumbRootUrl" value="/admin/dashboard" />
                            <jsp:param name="breadcrumbCurrent" value="Quản lý sân bóng" />
                        </jsp:include>
                        <h2 class="h4 fw-bold text-dark mt-2 mb-1">Quản lý sân bóng</h2>
                        <p class="text-muted-custom small mb-0">
                            Quản lý danh sách sân bóng, phân loại mặt sân, hình ảnh và trạng thái vận hành toàn hệ thống.
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/fields?action=create"
                       class="btn btn-brand align-self-start align-self-md-center shadow-sm">
                        <i class="bi bi-plus-circle me-1"></i>Thêm sân bóng
                    </a>
                </div>

                <!-- Thông báo thao tác -->
                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <!-- 1. Thống kê tổng quan sân bóng -->
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Tổng số sân bóng</div>
                                <div class="kpi-value"><c:out value="${pageData.totalAll}" /></div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-blue">
                                <i class="bi bi-dribbble"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-xl-3">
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

                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đang bảo trì</div>
                                <div class="kpi-value" style="color: #B45309;"><c:out value="${pageData.totalMaintenance}" /></div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-amber">
                                <i class="bi bi-tools"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-xl-3">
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

                <!-- 2. Thanh tìm kiếm và bộ lọc -->
                <div class="fa-card p-3 p-md-4 mb-4">
                    <form action="${pageContext.request.contextPath}/admin/fields" method="get" class="row g-3 align-items-end">
                        <div class="col-12 col-md-4 col-lg-4">
                            <label for="searchKeyword" class="form-label">Mã sân hoặc tên sân</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                                <input type="text"
                                       id="searchKeyword"
                                       name="keyword"
                                       value="<c:out value='${pageData.keyword}' />"
                                       class="form-control"
                                       placeholder="Ví dụ: S001, Sân A1...">
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-md-3 col-lg-3">
                            <label for="filterFieldTypeId" class="form-label">Loại sân</label>
                            <select id="filterFieldTypeId" name="fieldTypeId" class="form-select">
                                <option value="">Tất cả loại sân</option>
                                <c:forEach var="ft" items="${fieldTypes}">
                                    <option value="${ft.id}" ${pageData.fieldTypeId == ft.id ? 'selected' : ''}>
                                        <c:out value="${ft.name}" />
                                        <c:if test="${ft.status != 'ACTIVE'}"> (Ngừng HĐ)</c:if>
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-12 col-sm-6 col-md-2 col-lg-2">
                            <label for="filterStatus" class="form-label">Trạng thái</label>
                            <select id="filterStatus" name="status" class="form-select">
                                <option value="" ${empty pageData.status ? 'selected' : ''}>Tất cả</option>
                                <option value="ACTIVE" ${pageData.status == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động</option>
                                <option value="MAINTENANCE" ${pageData.status == 'MAINTENANCE' ? 'selected' : ''}>Đang bảo trì</option>
                                <option value="INACTIVE" ${pageData.status == 'INACTIVE' ? 'selected' : ''}>Ngừng hoạt động</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-3 col-lg-3 d-flex flex-wrap gap-2">
                            <button type="submit" class="btn btn-brand px-3">
                                <i class="bi bi-search me-1"></i>Tìm kiếm
                            </button>
                            <a href="${pageContext.request.contextPath}/admin/fields"
                               class="btn btn-outline-secondary px-3">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Đặt lại
                            </a>
                        </div>
                    </form>
                </div>

                <!-- 3. Bảng danh sách sân bóng -->
                <div class="fa-card overflow-hidden">
                    <div class="p-3 p-md-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                        <div class="fw-bold text-dark">Danh sách sân bóng</div>
                        <div class="small text-muted-custom">
                            Tổng số kết quả: <strong><c:out value="${pageData.totalItems}" /></strong>
                            &bull; Trang <strong><c:out value="${pageData.currentPage}" />/<c:out value="${pageData.totalPages}" /></strong>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty pageData.items}">
                            <div class="empty-state-box border-0 rounded-0">
                                <div class="empty-state-icon">
                                    <i class="bi bi-inbox"></i>
                                </div>
                                <p class="fw-semibold text-dark mb-2">Không tìm thấy sân bóng phù hợp.</p>
                                <p class="text-muted-custom small mb-3">
                                    Vui lòng thử từ khóa khác hoặc đặt lại điều kiện lọc để xem toàn bộ danh sách.
                                </p>
                                <a href="${pageContext.request.contextPath}/admin/fields"
                                   class="btn btn-brand-outline btn-sm px-3">
                                    Xem toàn bộ sân bóng
                                </a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table fa-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 56px;">STT</th>
                                            <th style="width: 96px;">Hình ảnh</th>
                                            <th style="width: 120px;">Mã sân</th>
                                            <th>Tên sân</th>
                                            <th>Loại sân</th>
                                            <th style="width: 165px;">Trạng thái</th>
                                            <th style="width: 155px;">Ngày tạo</th>
                                            <th class="text-end" style="width: 265px;">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${pageData.items}" varStatus="loop">
                                            <tr>
                                                <td class="text-muted-custom fw-semibold">
                                                    <c:out value="${pageData.offset + loop.index + 1}" />
                                                </td>
                                                <td>
                                                    <img src="${pageContext.request.contextPath}${item.displayImagePath}"
                                                         alt="Ảnh <c:out value='${item.name}' />"
                                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/images/fields/default-field.jpg';"
                                                         style="width: 72px; height: 48px; object-fit: cover; border-radius: 6px; border: 1px solid #E2E8F0;">
                                                </td>
                                                <td>
                                                    <span class="badge bg-light text-dark border fw-semibold px-2 py-1">
                                                        <c:out value="${item.code}" />
                                                    </span>
                                                </td>
                                                <td class="fw-bold text-dark">
                                                    <a href="${pageContext.request.contextPath}/admin/fields?action=detail&amp;id=${item.id}"
                                                       class="text-decoration-none text-dark">
                                                        <c:out value="${item.name}" />
                                                    </a>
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
                                                    <c:choose>
                                                        <c:when test="${item.status == 'ACTIVE'}">
                                                            <span class="status-badge status-field-active">
                                                                <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${item.status == 'MAINTENANCE'}">
                                                            <span class="status-badge status-field-maintenance">
                                                                <i class="bi bi-tools"></i>Đang bảo trì
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="status-badge status-field-inactive">
                                                                <i class="bi bi-pause-circle-fill"></i>Ngừng hoạt động
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="small text-muted-custom">
                                                    <c:out value="${item.createdAtFormatted}" />
                                                </td>
                                                <td class="text-end text-nowrap">
                                                    <a href="${pageContext.request.contextPath}/admin/fields?action=detail&amp;id=${item.id}"
                                                       class="btn btn-sm btn-outline-secondary me-1"
                                                       title="Xem chi tiết sân bóng">
                                                        <i class="bi bi-eye"></i>
                                                    </a>

                                                    <a href="${pageContext.request.contextPath}/admin/fields?action=edit&amp;id=${item.id}"
                                                       class="btn btn-sm btn-outline-primary me-1"
                                                       title="Chỉnh sửa sân bóng">
                                                        <i class="bi bi-pencil-square"></i> Sửa
                                                    </a>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-warning me-1"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#updateFieldStatusModal"
                                                            data-field-id="${item.id}"
                                                            data-field-code="<c:out value='${item.code}' />"
                                                            data-field-name="<c:out value='${item.name}' />"
                                                            data-field-status="${item.status}"
                                                            title="Thay đổi trạng thái sân bóng">
                                                        <i class="bi bi-arrow-repeat"></i> Trạng thái
                                                    </button>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-danger"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#deleteFieldModal"
                                                            data-field-id="${item.id}"
                                                            data-field-code="<c:out value='${item.code}' />"
                                                            data-field-name="<c:out value='${item.name}' />"
                                                            title="Xóa sân bóng">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <!-- 4. Phân trang giữ nguyên bộ lọc -->
                            <c:if test="${pageData.totalPages > 1}">
                                <nav aria-label="Phân trang sân bóng" class="p-3 border-top bg-light">
                                    <ul class="pagination justify-content-center mb-0">
                                        <c:choose>
                                            <c:when test="${pageData.currentPage > 1}">
                                                <c:url var="prevUrl" value="/admin/fields">
                                                    <c:param name="page" value="${pageData.currentPage - 1}" />
                                                    <c:if test="${not empty pageData.keyword}">
                                                        <c:param name="keyword" value="${pageData.keyword}" />
                                                    </c:if>
                                                    <c:if test="${not empty pageData.fieldTypeId}">
                                                        <c:param name="fieldTypeId" value="${pageData.fieldTypeId}" />
                                                    </c:if>
                                                    <c:if test="${not empty pageData.status}">
                                                        <c:param name="status" value="${pageData.status}" />
                                                    </c:if>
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
                                            <c:url var="pageUrl" value="/admin/fields">
                                                <c:param name="page" value="${p}" />
                                                <c:if test="${not empty pageData.keyword}">
                                                    <c:param name="keyword" value="${pageData.keyword}" />
                                                </c:if>
                                                <c:if test="${not empty pageData.fieldTypeId}">
                                                    <c:param name="fieldTypeId" value="${pageData.fieldTypeId}" />
                                                </c:if>
                                                <c:if test="${not empty pageData.status}">
                                                    <c:param name="status" value="${pageData.status}" />
                                                </c:if>
                                            </c:url>
                                            <li class="page-item ${p == pageData.currentPage ? 'active' : ''}">
                                                <a class="page-link ${p == pageData.currentPage ? 'bg-success border-success text-white' : 'text-dark'}"
                                                   href="${pageUrl}">${p}</a>
                                            </li>
                                        </c:forEach>

                                        <c:choose>
                                            <c:when test="${pageData.currentPage < pageData.totalPages}">
                                                <c:url var="nextUrl" value="/admin/fields">
                                                    <c:param name="page" value="${pageData.currentPage + 1}" />
                                                    <c:if test="${not empty pageData.keyword}">
                                                        <c:param name="keyword" value="${pageData.keyword}" />
                                                    </c:if>
                                                    <c:if test="${not empty pageData.fieldTypeId}">
                                                        <c:param name="fieldTypeId" value="${pageData.fieldTypeId}" />
                                                    </c:if>
                                                    <c:if test="${not empty pageData.status}">
                                                        <c:param name="status" value="${pageData.status}" />
                                                    </c:if>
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

    <!-- Modal thay đổi trạng thái sân bóng -->
    <div class="modal fade" id="updateFieldStatusModal" tabindex="-1" aria-labelledby="updateFieldStatusModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/fields" method="post">
                    <input type="hidden" name="action" value="update-status">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" name="id" id="statusFieldIdInput" value="">

                    <div class="modal-header">
                        <h5 class="modal-title fw-bold" id="updateFieldStatusModalLabel">Thay đổi trạng thái sân bóng</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-3">
                            Sân bóng đã chọn: <strong id="statusFieldNameDisplay"></strong>
                        </p>
                        <div class="mb-2">
                            <label for="statusFieldSelect" class="form-label">Trạng thái vận hành mới</label>
                            <select id="statusFieldSelect" name="status" class="form-select" required>
                                <option value="ACTIVE">Đang hoạt động (Hiển thị công khai)</option>
                                <option value="MAINTENANCE">Đang bảo trì (Tạm ngưng nhận lịch mới)</option>
                                <option value="INACTIVE">Ngừng hoạt động (Ẩn khỏi trang công khai)</option>
                            </select>
                        </div>
                        <p class="small text-muted-custom mb-0">
                            Lưu ý: Nếu sân còn đơn đặt sân đang có hiệu lực trong tương lai, hệ thống sẽ từ chối chuyển sang Bảo trì hoặc Ngừng hoạt động để bảo vệ lịch khách đã đặt.
                        </p>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-brand">Xác nhận cập nhật</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal xác nhận xóa sân bóng -->
    <div class="modal fade" id="deleteFieldModal" tabindex="-1" aria-labelledby="deleteFieldModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/fields" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" name="id" id="deleteFieldIdInput" value="">

                    <div class="modal-header">
                        <h5 class="modal-title fw-bold text-danger" id="deleteFieldModalLabel">Xác nhận xóa sân bóng</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2">
                            Bạn có chắc chắn muốn xóa sân bóng <strong id="deleteFieldNameDisplay"></strong> không?
                        </p>
                        <p class="small text-muted-custom mb-0">
                            Thao tác này không thể hoàn tác. Nếu sân đã phát sinh đơn đặt sân hoặc bảng giá, hệ thống sẽ giữ lại dữ liệu và hướng dẫn chuyển sang trạng thái Ngừng hoạt động.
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
