<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Chi tiết sân bóng - ${field.name}" scope="request" />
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
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-3">
                    <div>
                        <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                            <jsp:param name="breadcrumbRootLabel" value="Trang quản trị" />
                            <jsp:param name="breadcrumbRootUrl" value="/admin/dashboard" />
                            <jsp:param name="breadcrumbParentLabel" value="Quản lý sân bóng" />
                            <jsp:param name="breadcrumbParentUrl" value="/admin/fields" />
                            <jsp:param name="breadcrumbCurrent" value="Chi tiết sân bóng" />
                        </jsp:include>
                        <h2 class="h4 fw-bold text-dark mt-2 mb-0"><c:out value="${field.name}" /></h2>
                    </div>
                    <div class="d-flex flex-wrap gap-2">
                        <a href="${pageContext.request.contextPath}/fields/availability?fieldId=${field.id}"
                           class="btn btn-brand-outline">
                            <i class="bi bi-calendar3 me-1"></i>Xem lịch sân
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/fields?action=edit&amp;id=${field.id}"
                           class="btn btn-brand">
                            <i class="bi bi-pencil-square me-1"></i>Chỉnh sửa sân
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/fields"
                           class="btn btn-outline-secondary">
                            <i class="bi bi-arrow-left me-1"></i>Quay lại danh sách
                        </a>
                    </div>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <div class="row g-4">
                    <div class="col-12 col-lg-5">
                        <div class="fa-card overflow-hidden">
                            <img src="${pageContext.request.contextPath}${field.displayImagePath}"
                                 alt="Hình ảnh <c:out value='${field.name}' />"
                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/images/fields/default-field.jpg';"
                                 class="w-100"
                                 style="height: 290px; object-fit: cover;">
                            <div class="p-3 bg-light border-top d-flex justify-content-between align-items-center">
                                <span class="small text-muted-custom">Mã định danh sân</span>
                                <span class="badge bg-white text-dark border fw-bold px-2 py-1">
                                    <c:out value="${field.code}" />
                                </span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-lg-7">
                        <div class="fa-card p-4 h-100">
                            <h3 class="h6 fw-bold text-uppercase text-muted-custom mb-3">Thông tin chi tiết sân bóng</h3>

                            <div class="row g-3 mb-3 pb-3 border-bottom">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Mã sân bóng</div>
                                <div class="col-sm-8 fw-bold text-dark"><c:out value="${field.code}" /></div>
                            </div>

                            <div class="row g-3 mb-3 pb-3 border-bottom">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Tên sân bóng</div>
                                <div class="col-sm-8 fw-bold text-dark"><c:out value="${field.name}" /></div>
                            </div>

                            <div class="row g-3 mb-3 pb-3 border-bottom">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Loại sân</div>
                                <div class="col-sm-8">
                                    <span class="field-type-badge"><c:out value="${field.fieldTypeName}" /></span>
                                    <c:if test="${field.fieldTypeStatus == 'INACTIVE'}">
                                        <span class="badge bg-secondary ms-1">Loại sân đang ngừng hoạt động</span>
                                    </c:if>
                                </div>
                            </div>

                            <div class="row g-3 mb-3 pb-3 border-bottom">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Số cầu thủ mỗi đội</div>
                                <div class="col-sm-8 fw-semibold">
                                    <i class="bi bi-people-fill text-success me-1"></i>
                                    <c:out value="${field.playerCount}" /> cầu thủ / đội
                                </div>
                            </div>

                            <div class="row g-3 mb-3 pb-3 border-bottom">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Trạng thái hoạt động</div>
                                <div class="col-sm-8">
                                    <c:choose>
                                        <c:when test="${field.status == 'ACTIVE'}">
                                            <span class="status-badge status-field-active">
                                                <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                            </span>
                                        </c:when>
                                        <c:when test="${field.status == 'MAINTENANCE'}">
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
                                </div>
                            </div>

                            <div class="row g-3 mb-3 pb-3 border-bottom">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Mô tả sân bóng</div>
                                <div class="col-sm-8 text-secondary">
                                    <c:choose>
                                        <c:when test="${not empty field.description}">
                                            <c:out value="${field.description}" />
                                        </c:when>
                                        <c:otherwise>
                                            <span class="fst-italic text-muted">Chưa có mô tả chi tiết cho sân bóng này.</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>

                            <div class="row g-3 mb-2">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Ngày tạo</div>
                                <div class="col-sm-8 small text-dark"><c:out value="${field.createdAtFormatted}" /></div>
                            </div>

                            <div class="row g-3">
                                <div class="col-sm-4 text-muted-custom small fw-semibold">Cập nhật gần nhất</div>
                                <div class="col-sm-8 small text-dark"><c:out value="${field.updatedAtFormatted}" /></div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>

            <jsp:include page="/WEB-INF/views/common/admin-footer.jsp" />
        </div>
    </div>

    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
