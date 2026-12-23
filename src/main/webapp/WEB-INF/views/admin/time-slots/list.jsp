<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản lý khung giờ hoạt động" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="activeAdminMenu" value="timeSlots" scope="request" />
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
                            <jsp:param name="breadcrumbCurrent" value="Quản lý khung giờ" />
                        </jsp:include>
                        <h2 class="h4 fw-bold text-dark mt-2 mb-1">Quản lý khung giờ hoạt động</h2>
                        <p class="text-muted-custom small mb-0">
                            Thiết lập các ca thuê sân trong ngày, kiểm soát không trùng lặp hoặc chồng lấn thời gian.
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/time-slots?action=create"
                       class="btn btn-brand align-self-start align-self-md-center shadow-sm">
                        <i class="bi bi-plus-circle me-1"></i>Thêm khung giờ
                    </a>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <!-- 1. Thống kê khung giờ -->
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-4">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Tổng số khung giờ</div>
                                <div class="kpi-value"><c:out value="${pageData.totalAll}" /></div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-blue">
                                <i class="bi bi-clock-history"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-4">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đang sử dụng</div>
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
                                <div class="kpi-label mb-1">Ngừng sử dụng</div>
                                <div class="kpi-value text-secondary"><c:out value="${pageData.totalInactive}" /></div>
                            </div>
                            <div class="kpi-icon-box" style="background-color: #F1F5F9; color: #475569;">
                                <i class="bi bi-pause-circle-fill"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 2. Tìm kiếm và lọc trạng thái -->
                <div class="fa-card p-3 p-md-4 mb-4">
                    <form action="${pageContext.request.contextPath}/admin/time-slots" method="get" class="row g-3 align-items-end">
                        <div class="col-12 col-md-5">
                            <label for="tsKeyword" class="form-label">Từ khóa tìm kiếm</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                                <input type="text"
                                       id="tsKeyword"
                                       name="keyword"
                                       value="<c:out value='${pageData.keyword}' />"
                                       class="form-control"
                                       placeholder="Nhập tên ca hoặc mốc giờ (ví dụ: Ca 01, 17:00)...">
                            </div>
                        </div>

                        <div class="col-12 col-md-3">
                            <label for="tsStatus" class="form-label">Trạng thái</label>
                            <select id="tsStatus" name="status" class="form-select">
                                <option value="" ${empty pageData.status ? 'selected' : ''}>Tất cả</option>
                                <option value="ACTIVE" ${pageData.status == 'ACTIVE' ? 'selected' : ''}>Đang sử dụng</option>
                                <option value="INACTIVE" ${pageData.status == 'INACTIVE' ? 'selected' : ''}>Ngừng sử dụng</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-4 d-flex flex-wrap gap-2">
                            <button type="submit" class="btn btn-brand px-4">
                                <i class="bi bi-search me-1"></i>Tìm kiếm
                            </button>
                            <a href="${pageContext.request.contextPath}/admin/time-slots"
                               class="btn btn-outline-secondary px-3">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Đặt lại
                            </a>
                        </div>
                    </form>
                </div>

                <!-- 3. Bảng danh sách khung giờ (sắp xếp theo giờ bắt đầu tăng dần) -->
                <div class="fa-card overflow-hidden">
                    <div class="p-3 p-md-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                        <div class="fw-bold text-dark">Danh sách khung giờ (sắp xếp theo giờ bắt đầu tăng dần)</div>
                        <div class="small text-muted-custom">
                            Tổng số kết quả: <strong><c:out value="${pageData.totalItems}" /></strong>
                            &bull; Trang <strong><c:out value="${pageData.currentPage}" />/<c:out value="${pageData.totalPages}" /></strong>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty pageData.items}">
                            <div class="empty-state-box border-0 rounded-0">
                                <div class="empty-state-icon">
                                    <i class="bi bi-clock"></i>
                                </div>
                                <p class="fw-semibold text-dark mb-2">Không tìm thấy khung giờ phù hợp.</p>
                                <a href="${pageContext.request.contextPath}/admin/time-slots"
                                   class="btn btn-brand-outline btn-sm px-3">
                                    Xem toàn bộ khung giờ
                                </a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table fa-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 64px;">STT</th>
                                            <th>Tên khung giờ</th>
                                            <th style="width: 140px;">Giờ bắt đầu</th>
                                            <th style="width: 140px;">Giờ kết thúc</th>
                                            <th style="width: 140px;">Thời lượng</th>
                                            <th style="width: 165px;">Trạng thái</th>
                                            <th class="text-end" style="width: 230px;">Thao tác</th>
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
                                                <td>
                                                    <span class="badge bg-light text-dark border fw-semibold px-2 py-1">
                                                        <i class="bi bi-clock me-1 text-success"></i><c:out value="${item.startTimeFormatted}" />
                                                    </span>
                                                </td>
                                                <td>
                                                    <span class="badge bg-light text-dark border fw-semibold px-2 py-1">
                                                        <i class="bi bi-clock-fill me-1 text-secondary"></i><c:out value="${item.endTimeFormatted}" />
                                                    </span>
                                                </td>
                                                <td class="fw-semibold text-secondary">
                                                    <c:out value="${item.durationMinutes}" /> phút
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${item.status == 'ACTIVE'}">
                                                            <span class="status-badge status-field-active">
                                                                <i class="bi bi-check-circle-fill"></i>Đang sử dụng
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="status-badge status-field-inactive">
                                                                <i class="bi bi-pause-circle-fill"></i>Ngừng sử dụng
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-end text-nowrap">
                                                    <a href="${pageContext.request.contextPath}/admin/time-slots?action=edit&amp;id=${item.id}"
                                                       class="btn btn-sm btn-outline-primary me-1"
                                                       title="Chỉnh sửa khung giờ">
                                                        <i class="bi bi-pencil-square"></i> Sửa
                                                    </a>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-warning me-1"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#toggleTimeSlotStatusModal"
                                                            data-ts-id="${item.id}"
                                                            data-ts-name="<c:out value='${item.name}' />"
                                                            data-ts-status="${item.status}"
                                                            title="Thay đổi trạng thái">
                                                        <i class="bi bi-arrow-repeat"></i> Trạng thái
                                                    </button>

                                                    <button type="button"
                                                            class="btn btn-sm btn-outline-danger"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#deleteTimeSlotModal"
                                                            data-ts-id="${item.id}"
                                                            data-ts-name="<c:out value='${item.name}' />"
                                                            title="Xóa khung giờ">
                                                        <i class="bi bi-trash"></i> Xóa
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <c:if test="${pageData.totalPages > 1}">
                                <nav aria-label="Phân trang khung giờ" class="p-3 border-top bg-light">
                                    <ul class="pagination justify-content-center mb-0">
                                        <c:choose>
                                            <c:when test="${pageData.currentPage > 1}">
                                                <c:url var="prevUrl" value="/admin/time-slots">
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

                                        <c:forEach begin="1" end="${pageData.totalPages}" var="p">
                                            <c:url var="pageUrl" value="/admin/time-slots">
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
                                                   href="${pageUrl}">${p}</a>
                                            </li>
                                        </c:forEach>

                                        <c:choose>
                                            <c:when test="${pageData.currentPage < pageData.totalPages}">
                                                <c:url var="nextUrl" value="/admin/time-slots">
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

    <!-- Modal thay đổi trạng thái khung giờ -->
    <div class="modal fade" id="toggleTimeSlotStatusModal" tabindex="-1" aria-labelledby="toggleTimeSlotStatusLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/time-slots" method="post">
                    <input type="hidden" name="action" value="toggle-status">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" name="id" id="toggleTimeSlotIdInput" value="">

                    <div class="modal-header">
                        <h5 class="modal-title fw-bold" id="toggleTimeSlotStatusLabel">Xác nhận thay đổi trạng thái khung giờ</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2">
                            Bạn muốn chuyển khung giờ <strong id="toggleTimeSlotNameDisplay"></strong> sang trạng thái
                            <strong id="toggleTimeSlotTargetDisplay"></strong>?
                        </p>
                        <p class="small text-muted-custom mb-0">
                            Khung giờ ngừng sử dụng sẽ không cho phép tạo đơn đặt sân mới nhưng vẫn giữ nguyên các đơn đặt sân đã tồn tại.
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

    <!-- Modal xóa khung giờ -->
    <div class="modal fade" id="deleteTimeSlotModal" tabindex="-1" aria-labelledby="deleteTimeSlotLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/time-slots" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" name="id" id="deleteTimeSlotIdInput" value="">

                    <div class="modal-header">
                        <h5 class="modal-title fw-bold text-danger" id="deleteTimeSlotLabel">Xác nhận xóa khung giờ</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2">
                            Bạn có chắc chắn muốn xóa khung giờ <strong id="deleteTimeSlotNameDisplay"></strong> không?
                        </p>
                        <p class="small text-muted-custom mb-0">
                            Nếu khung giờ đã phát sinh bảng giá hoặc đơn đặt sân, hệ thống sẽ từ chối xóa để bảo toàn dữ liệu nghiệp vụ.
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
