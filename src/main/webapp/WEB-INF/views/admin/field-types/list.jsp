<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản lý loại sân bóng" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="activeAdminMenu" value="fieldTypes" scope="request" />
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
                <!-- Breadcrumb & Nút thêm loại sân -->
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-3">
                    <div>
                        <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                            <jsp:param name="breadcrumbRootLabel" value="Trang quản trị" />
                            <jsp:param name="breadcrumbRootUrl" value="/admin/dashboard" />
                            <jsp:param name="breadcrumbCurrent" value="Quản lý loại sân" />
                        </jsp:include>
                        <h2 class="h4 fw-bold text-dark mt-2 mb-1">Quản lý loại sân bóng</h2>
                        <p class="text-muted-custom small mb-0">
                            Quản lý danh mục loại sân (5 người, 7 người, 11 người), số lượng cầu thủ mỗi đội và trạng thái áp dụng.
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/field-types?action=create"
                       class="btn btn-brand align-self-start align-self-md-center shadow-sm">
                        <i class="bi bi-plus-circle me-1"></i>Thêm loại sân
                    </a>
                </div>

                <!-- Thông báo thao tác (Flash Message / Request Alert) -->
                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <!-- 1. Thẻ thống kê nhanh -->
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-4">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Tổng số loại sân</div>
                                <div class="kpi-value"><c:out value="${pageData.totalAll}" /></div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-blue">
                                <i class="bi bi-diagram-3"></i>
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

                <!-- 2. Thanh tìm kiếm và lọc trạng thái -->
                <div class="fa-card p-3 p-md-4 mb-4">
                    <form action="${pageContext.request.contextPath}/admin/field-types" method="get" class="row g-3 align-items-end">
                        <div class="col-12 col-md-5">
                            <label for="searchKeyword" class="form-label">Từ khóa tìm kiếm</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                                <input type="text"
                                       id="searchKeyword"
                                       name="keyword"
                                       value="<c:out value='${pageData.keyword}' />"
                                       class="form-control"
                                       placeholder="Nhập tên loại sân hoặc mô tả...">
                            </div>
                        </div>

                        <div class="col-12 col-md-3">
                            <label for="filterStatus" class="form-label">Trạng thái</label>
                            <select id="filterStatus" name="status" class="form-select">
                                <option value="" ${empty pageData.status ? 'selected' : ''}>Tất cả</option>
                                <option value="ACTIVE" ${pageData.status == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động</option>
                                <option value="INACTIVE" ${pageData.status == 'INACTIVE' ? 'selected' : ''}>Ngừng hoạt động</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-4 d-flex flex-wrap gap-2">
                            <button type="submit" class="btn btn-brand px-4">
                                <i class="bi bi-search me-1"></i>Tìm kiếm
                            </button>
                            <a href="${pageContext.request.contextPath}/admin/field-types"
                               class="btn btn-outline-secondary px-3">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Đặt lại
                            </a>
                        </div>
                    </form>
                </div>

                <!-- 3. Bảng danh sách loại sân bóng -->
                <div class="fa-card overflow-hidden">
                    <div class="p-3 p-md-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                        <div class="fw-bold text-dark">Danh sách loại sân</div>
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
                                <p class="fw-semibold text-dark mb-2">Không tìm thấy loại sân phù hợp.</p>
                                <p class="text-muted-custom small mb-3">
                                    Vui lòng thử lại với từ khóa khác hoặc đặt lại bộ lọc tìm kiếm.
                                </p>
                                <a href="${pageContext.request.contextPath}/admin/field-types"
                                   class="btn btn-brand-outline btn-sm px-3">
                                    Xem toàn bộ danh sách
                                </a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table fa-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 64px;">STT</th>
                                            <th>Tên loại sân</th>
                                            <th class="text-center" style="width: 170px;">Số cầu thủ mỗi đội</th>
                                            <th>Mô tả</th>
                                            <th style="width: 165px;">Trạng thái</th>
                                            <th style="width: 165px;">Ngày tạo</th>
                                            <th class="text-end" style="width: 220px;">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${pageData.items}" varStatus="loop">
                                            <tr>
                                                <td class="text-muted-custom fw-semibold">
                                                    <c:out value="${pageData.offset + loop.index + 1}" />
                                                </td>
                                                <td class="fw-bold text-dark">
                                                    <c:out value="${item.name}" />
                                                </td>
                                                <td class="text-center">
                                                    <span class="field-type-badge">
                                                        <c:out value="${item.playerCount}" /> người
                                                    </span>
                                                </td>
                                                <td class="text-secondary" style="max-width: 320px;">
                                                    <c:choose>
                                                        <c:when test="${not empty item.description}">
                                                            <c:out value="${item.description}" />
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-muted fst-italic">Chưa có mô tả</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${item.status == 'ACTIVE'}">
                                                            <span class="status-badge status-field-active">
                                                                <i class="bi bi-check-circle-fill"></i>Đang hoạt động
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
                                                    <a href="${pageContext.request.contextPath}/admin/field-types?action=edit&amp;id=${item.id}"
                                                       class="btn btn-sm btn-outline-primary me-1"
                                                       title="Chỉnh sửa loại sân"
                                                       aria-label="Chỉnh sửa ${item.name}">
                                                        <i class="bi bi-pencil-square"></i> Sửa
                                                    </a>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-warning me-1"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#toggleStatusModal"
                                                            data-ft-id="${item.id}"
                                                            data-ft-name="<c:out value='${item.name}' />"
                                                            data-ft-status="${item.status}"
                                                            title="Thay đổi trạng thái"
                                                            aria-label="Thay đổi trạng thái ${item.name}">
                                                        <i class="bi bi-arrow-repeat"></i> Trạng thái
                                                    </button>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-danger"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#deleteFieldTypeModal"
                                                            data-ft-id="${item.id}"
                                                            data-ft-name="<c:out value='${item.name}' />"
                                                            title="Xóa loại sân"
                                                            aria-label="Xóa ${item.name}">
                                                        <i class="bi bi-trash"></i> Xóa
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <!-- 4. Phân trang giữ lại bộ lọc -->
                            <c:if test="${pageData.totalPages > 1}">
                                <nav aria-label="Phân trang loại sân bóng" class="p-3 border-top bg-light">
                                    <ul class="pagination justify-content-center mb-0">
                                        <!-- Trang trước -->
                                        <c:choose>
                                            <c:when test="${pageData.currentPage > 1}">
                                                <c:url var="prevUrl" value="/admin/field-types">
                                                    <c:param name="page" value="${pageData.currentPage - 1}" />
                                                    <c:if test="${not empty pageData.keyword}">
                                                        <c:param name="keyword" value="${pageData.keyword}" />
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

                                        <!-- Các số trang -->
                                        <c:forEach var="p" begin="1" end="${pageData.totalPages}">
                                            <c:url var="pageUrl" value="/admin/field-types">
                                                <c:param name="page" value="${p}" />
                                                <c:if test="${not empty pageData.keyword}">
                                                    <c:param name="keyword" value="${pageData.keyword}" />
                                                </c:if>
                                                <c:if test="${not empty pageData.status}">
                                                    <c:param name="status" value="${pageData.status}" />
                                                </c:if>
                                            </c:url>
                                            <li class="page-item ${p == pageData.currentPage ? 'active' : ''}">
                                                <a class="page-link ${p == pageData.currentPage ? 'bg-success border-success text-white' : 'text-dark'}"
                                                   href="${pageUrl}">
                                                    <c:out value="${p}" />
                                                </a>
                                            </li>
                                        </c:forEach>

                                        <!-- Trang sau -->
                                        <c:choose>
                                            <c:when test="${pageData.currentPage < pageData.totalPages}">
                                                <c:url var="nextUrl" value="/admin/field-types">
                                                    <c:param name="page" value="${pageData.currentPage + 1}" />
                                                    <c:if test="${not empty pageData.keyword}">
                                                        <c:param name="keyword" value="${pageData.keyword}" />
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

    <!-- Bootstrap Modal xác nhận xóa loại sân -->
    <div class="modal fade" id="deleteFieldTypeModal" tabindex="-1" aria-labelledby="deleteModalTitle" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <form action="${pageContext.request.contextPath}/admin/field-types" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" id="deleteFieldTypeId" name="id" value="">

                    <div class="modal-header border-bottom">
                        <h5 class="modal-title fw-bold text-danger" id="deleteModalTitle">
                            <i class="bi bi-exclamation-triangle-fill me-2"></i>Xác nhận xóa loại sân
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2">
                            Loại sân đang chọn: <strong id="deleteFieldTypeName" class="text-dark"></strong>
                        </p>
                        <p class="text-secondary small mb-0">
                            Bạn có chắc chắn muốn xóa loại sân này không? Thao tác này không thể hoàn tác.
                        </p>
                    </div>
                    <div class="modal-footer border-top">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-danger">Xác nhận xóa</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Bootstrap Modal xác nhận thay đổi trạng thái -->
    <div class="modal fade" id="toggleStatusModal" tabindex="-1" aria-labelledby="toggleModalTitle" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <form action="${pageContext.request.contextPath}/admin/field-types" method="post">
                    <input type="hidden" name="action" value="toggle-status">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" id="toggleFieldTypeId" name="id" value="">

                    <div class="modal-header border-bottom">
                        <h5 class="modal-title fw-bold text-green-dark" id="toggleModalTitle">
                            <i class="bi bi-arrow-repeat me-2"></i>Xác nhận thay đổi trạng thái
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2">
                            Bạn có chắc chắn muốn chuyển loại sân <strong id="toggleFieldTypeName" class="text-dark"></strong>
                            sang trạng thái <strong id="toggleFieldTypeTargetStatus" class="text-green-dark"></strong>?
                        </p>
                        <p class="text-muted-custom small mb-0">
                            Lưu ý: Chuyển sang Ngừng hoạt động sẽ không xóa các sân bóng hoặc lịch sử đặt sân hiện có.
                        </p>
                    </div>
                    <div class="modal-footer border-top">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-brand">Xác nhận</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
