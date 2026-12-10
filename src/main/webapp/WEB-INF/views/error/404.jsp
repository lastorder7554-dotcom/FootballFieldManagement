<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="404 - Không tìm thấy trang" scope="request" />
<c:set var="pageCss" value="customer" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body class="d-flex flex-column min-vh-100">

    <jsp:include page="/WEB-INF/views/common/customer-header.jsp" />

    <main class="flex-grow-1 d-flex align-items-center py-5">
        <div class="container">
            <div class="fa-card error-page-card">
                <div class="empty-state-icon mx-auto">
                    <i class="bi bi-compass"></i>
                </div>
                <div class="error-code-badge">404</div>
                <h1 class="h4 fw-bold mb-2">Không tìm thấy trang yêu cầu.</h1>
                <p class="text-muted-custom small mb-4">
                    Đường dẫn bạn vừa truy cập không tồn tại, đã được di chuyển hoặc chức năng hiện chưa được triển khai.
                </p>

                <div class="d-flex flex-wrap justify-content-center gap-2">
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-brand px-4">
                        <i class="bi bi-house-door me-1"></i>Quay về trang chủ
                    </a>
                    <c:choose>
                        <c:when test="${not empty sessionScope.authUser and sessionScope.authUser.roleCode == 'ADMIN'}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-brand-outline px-4">
                                Về Dashboard Admin
                            </a>
                        </c:when>
                        <c:when test="${not empty sessionScope.authUser and sessionScope.authUser.roleCode == 'STAFF'}">
                            <a href="${pageContext.request.contextPath}/staff/dashboard" class="btn btn-brand-outline px-4">
                                Về Dashboard Staff
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand-outline px-4">
                                Xem danh sách sân
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
