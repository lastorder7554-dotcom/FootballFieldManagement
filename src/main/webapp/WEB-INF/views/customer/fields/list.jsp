<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Danh sách sân bóng" scope="request" />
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
                <jsp:param name="breadcrumbCurrent" value="Danh sách sân bóng" />
            </jsp:include>
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mt-2">
                <div>
                    <h1 class="h3 fw-bold mb-1">Danh sách sân bóng</h1>
                    <p class="text-muted-custom small mb-0">
                        Khám phá hệ thống các mặt sân bóng đang hoạt động phục vụ giao hữu, tập luyện và thi đấu phong trào.
                    </p>
                </div>
                <div class="small text-muted-custom">
                    Hiện có <strong><c:out value="${pageData.totalItems}" /></strong> sân bóng phù hợp
                </div>
            </div>
        </div>
    </section>

    <main class="flex-grow-1 py-4">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <!-- Thanh tìm kiếm theo tên sân & lọc theo loại sân đang hoạt động -->
            <div class="fa-card p-3 p-md-4 mb-4">
                <form action="${pageContext.request.contextPath}/fields" method="get" class="row g-3 align-items-end">
                    <div class="col-12 col-md-5 col-lg-5">
                        <label for="publicFieldKeyword" class="form-label">Tìm kiếm theo tên sân</label>
                        <div class="input-group">
                            <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                            <input type="text"
                                   id="publicFieldKeyword"
                                   name="keyword"
                                   value="<c:out value='${pageData.keyword}' />"
                                   class="form-control"
                                   placeholder="Ví dụ: Sân A1, Sân 5A, Sân 7B...">
                        </div>
                    </div>

                    <div class="col-12 col-md-4 col-lg-4">
                        <label for="publicFieldType" class="form-label">Loại sân</label>
                        <select id="publicFieldType" name="fieldTypeId" class="form-select">
                            <option value="">Tất cả loại sân đang phục vụ</option>
                            <c:forEach var="ft" items="${activeFieldTypes}">
                                <option value="${ft.id}" ${pageData.fieldTypeId == ft.id ? 'selected' : ''}>
                                    <c:out value="${ft.name}" /> (<c:out value="${ft.playerCount}" /> cầu thủ/đội)
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="col-12 col-md-3 col-lg-3 d-flex flex-wrap gap-2">
                        <button type="submit" class="btn btn-brand px-4">
                            <i class="bi bi-search me-1"></i>Tìm sân
                        </button>
                        <a href="${pageContext.request.contextPath}/fields" class="btn btn-outline-secondary px-3">
                            Đặt lại
                        </a>
                    </div>
                </form>
            </div>

            <!-- Danh sách thẻ sân bóng (Desktop: 3 sân/hàng, Tablet: 2 sân/hàng, Mobile: 1 sân/hàng) -->
            <c:choose>
                <c:when test="${empty pageData.items}">
                    <div class="empty-state-box">
                        <div class="empty-state-icon">
                            <i class="bi bi-search"></i>
                        </div>
                        <h2 class="h5 fw-bold text-dark mb-2">Không tìm thấy sân bóng phù hợp.</h2>
                        <p class="text-muted-custom small mb-3">
                            Vui lòng thử lại với tên sân khác hoặc bỏ lọc loại sân để xem tất cả các sân đang hoạt động.
                        </p>
                        <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand-outline px-4">
                            Xem tất cả sân đang hoạt động
                        </a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="row g-4">
                        <c:forEach var="item" items="${pageData.items}">
                            <div class="col-12 col-md-6 col-lg-4">
                                <div class="fa-card fa-card-hover h-100 d-flex flex-column overflow-hidden">
                                    <a href="${pageContext.request.contextPath}/fields/detail?id=${item.id}"
                                       class="text-decoration-none">
                                        <img src="${pageContext.request.contextPath}${item.displayImagePath}"
                                             alt="<c:out value='${item.name}' />"
                                             onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/images/fields/default-field.jpg';"
                                             class="field-card-thumb">
                                    </a>
                                    <div class="p-4 d-flex flex-column flex-grow-1">
                                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                                            <span class="field-type-badge">
                                                <c:out value="${item.fieldTypeName}" />
                                            </span>
                                            <span class="small text-muted-custom fw-semibold">
                                                <i class="bi bi-people-fill text-success me-1"></i>
                                                <c:out value="${item.playerCount}" /> người/đội
                                            </span>
                                        </div>

                                        <h2 class="h5 fw-bold text-dark mb-2">
                                            <a href="${pageContext.request.contextPath}/fields/detail?id=${item.id}"
                                               class="text-decoration-none text-dark">
                                                <c:out value="${item.name}" />
                                            </a>
                                        </h2>

                                        <p class="small text-secondary flex-grow-1 mb-3">
                                            <c:choose>
                                                <c:when test="${not empty item.description}">
                                                    <c:out value="${item.description}" />
                                                </c:when>
                                                <c:otherwise>
                                                    Sân cỏ nhân tạo tiêu chuẩn, hệ thống chiếu sáng và thoát nước tốt, phục vụ tập luyện và giao hữu.
                                                </c:otherwise>
                                            </c:choose>
                                        </p>

                                        <div class="pt-3 border-top d-flex justify-content-between align-items-center gap-2">
                                            <div>
                                                <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá thuê tham khảo</span>
                                                <c:choose>
                                                    <c:when test="${not empty item.minPrice}">
                                                        <span class="field-price-text">Từ <c:out value="${item.minPriceFormatted}" />/giờ</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="small text-secondary fw-semibold">Chưa cập nhật giá</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/fields/detail?id=${item.id}"
                                               class="btn btn-brand btn-sm px-3">
                                                Xem chi tiết <i class="bi bi-arrow-right ms-1"></i>
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <!-- Phân trang 9 sân / trang -->
                    <c:if test="${pageData.totalPages > 1}">
                        <nav aria-label="Phân trang danh sách sân bóng" class="mt-4 pt-2">
                            <ul class="pagination justify-content-center mb-0">
                                <c:choose>
                                    <c:when test="${pageData.currentPage > 1}">
                                        <c:url var="prevUrl" value="/fields">
                                            <c:param name="page" value="${pageData.currentPage - 1}" />
                                            <c:if test="${not empty pageData.keyword}">
                                                <c:param name="keyword" value="${pageData.keyword}" />
                                            </c:if>
                                            <c:if test="${not empty pageData.fieldTypeId}">
                                                <c:param name="fieldTypeId" value="${pageData.fieldTypeId}" />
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
                                    <c:url var="pageUrl" value="/fields">
                                        <c:param name="page" value="${p}" />
                                        <c:if test="${not empty pageData.keyword}">
                                            <c:param name="keyword" value="${pageData.keyword}" />
                                        </c:if>
                                        <c:if test="${not empty pageData.fieldTypeId}">
                                            <c:param name="fieldTypeId" value="${pageData.fieldTypeId}" />
                                        </c:if>
                                    </c:url>
                                    <li class="page-item ${p == pageData.currentPage ? 'active' : ''}">
                                        <a class="page-link ${p == pageData.currentPage ? 'bg-success border-success text-white' : 'text-dark'}"
                                           href="${pageUrl}">${p}</a>
                                    </li>
                                </c:forEach>

                                <c:choose>
                                    <c:when test="${pageData.currentPage < pageData.totalPages}">
                                        <c:url var="nextUrl" value="/fields">
                                            <c:param name="page" value="${pageData.currentPage + 1}" />
                                            <c:if test="${not empty pageData.keyword}">
                                                <c:param name="keyword" value="${pageData.keyword}" />
                                            </c:if>
                                            <c:if test="${not empty pageData.fieldTypeId}">
                                                <c:param name="fieldTypeId" value="${pageData.fieldTypeId}" />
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

    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
