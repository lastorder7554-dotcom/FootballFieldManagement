<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Danh sách sân bóng - Nhân viên" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="staff" scope="request" />
<c:set var="activeStaffMenu" value="fields" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body>

    <div id="mgmtWrapper" class="mgmt-wrapper">
        <jsp:include page="/WEB-INF/views/common/staff-sidebar.jsp" />

        <div class="mgmt-main">
            <jsp:include page="/WEB-INF/views/common/staff-header.jsp" />

            <main class="mgmt-content">
                <div class="mb-3">
                    <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                        <jsp:param name="breadcrumbRootLabel" value="Tổng quan nhân viên" />
                        <jsp:param name="breadcrumbRootUrl" value="/staff/dashboard" />
                        <jsp:param name="breadcrumbCurrent" value="Danh sách sân bóng" />
                    </jsp:include>
                    <h2 class="h4 fw-bold text-dark mt-2 mb-1">Danh sách sân bóng</h2>
                    <p class="text-muted-custom small mb-0">
                        Tra cứu thông tin mặt sân và tình trạng vận hành thực tế (Đang hoạt động, Đang bảo trì, Ngừng hoạt động) để hỗ trợ khách hàng.
                    </p>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <!-- 1. Thống kê nhanh tình trạng sân -->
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

                <!-- 2. Thanh tìm kiếm và lọc -->
                <div class="fa-card p-3 p-md-4 mb-4">
                    <form action="${pageContext.request.contextPath}/staff/fields" method="get" class="row g-3 align-items-end">
                        <div class="col-12 col-md-4">
                            <label for="staffKeyword" class="form-label">Mã sân hoặc tên sân</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                                <input type="text"
                                       id="staffKeyword"
                                       name="keyword"
                                       value="<c:out value='${pageData.keyword}' />"
                                       class="form-control"
                                       placeholder="Nhập mã sân hoặc tên sân...">
                            </div>
                        </div>

                        <div class="col-12 col-sm-6 col-md-3">
                            <label for="staffFieldTypeId" class="form-label">Loại sân</label>
                            <select id="staffFieldTypeId" name="fieldTypeId" class="form-select">
                                <option value="">Tất cả loại sân</option>
                                <c:forEach var="ft" items="${fieldTypes}">
                                    <option value="${ft.id}" ${pageData.fieldTypeId == ft.id ? 'selected' : ''}>
                                        <c:out value="${ft.name}" />
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-12 col-sm-6 col-md-2">
                            <label for="staffStatus" class="form-label">Trạng thái</label>
                            <select id="staffStatus" name="status" class="form-select">
                                <option value="" ${empty pageData.status ? 'selected' : ''}>Tất cả</option>
                                <option value="ACTIVE" ${pageData.status == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động</option>
                                <option value="MAINTENANCE" ${pageData.status == 'MAINTENANCE' ? 'selected' : ''}>Đang bảo trì</option>
                                <option value="INACTIVE" ${pageData.status == 'INACTIVE' ? 'selected' : ''}>Ngừng hoạt động</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-3 d-flex flex-wrap gap-2">
                            <button type="submit" class="btn btn-brand px-3">
                                <i class="bi bi-search me-1"></i>Tìm kiếm
                            </button>
                            <a href="${pageContext.request.contextPath}/staff/fields"
                               class="btn btn-outline-secondary px-3">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Đặt lại
                            </a>
                        </div>
                    </form>
                </div>

                <!-- 3. Bảng danh sách sân bóng (Chỉ đọc cho Nhân viên) -->
                <div class="fa-card overflow-hidden">
                    <div class="p-3 p-md-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                        <div class="fw-bold text-dark">Danh sách mặt sân toàn hệ thống</div>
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
                                <a href="${pageContext.request.contextPath}/staff/fields"
                                   class="btn btn-brand-outline btn-sm px-3">
                                    Xem tất cả sân bóng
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
                                            <th style="width: 170px;">Trạng thái</th>
                                            <th class="text-end" style="width: 150px;">Thao tác</th>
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
                                                    <c:out value="${item.name}" />
                                                </td>
                                                <td>
                                                    <span class="field-type-badge">
                                                        <c:out value="${item.fieldTypeName}" />
                                                    </span>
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
                                                <td class="text-end">
                                                    <a href="${pageContext.request.contextPath}/staff/fields?action=detail&amp;id=${item.id}"
                                                       class="btn btn-sm btn-brand-outline">
                                                        <i class="bi bi-eye me-1"></i>Xem chi tiết
                                                    </a>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <c:if test="${pageData.totalPages > 1}">
                                <nav aria-label="Phân trang sân bóng nhân viên" class="p-3 border-top bg-light">
                                    <ul class="pagination justify-content-center mb-0">
                                        <c:choose>
                                            <c:when test="${pageData.currentPage > 1}">
                                                <c:url var="prevUrl" value="/staff/fields">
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
                                            <c:url var="pageUrl" value="/staff/fields">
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
                                                <c:url var="nextUrl" value="/staff/fields">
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

            <jsp:include page="/WEB-INF/views/common/staff-footer.jsp" />
        </div>
    </div>

    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
