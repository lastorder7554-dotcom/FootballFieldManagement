<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="403 - Không có quyền truy cập" scope="request" />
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
                <div class="empty-state-icon mx-auto" style="background-color: #FEF3C7; color: #B45309;">
                    <i class="bi bi-shield-lock-fill"></i>
                </div>
                <div class="error-code-badge">403</div>
                <h1 class="h4 fw-bold mb-2">Bạn không có quyền truy cập chức năng này.</h1>
                <p class="text-muted-custom small mb-4">
                    Vai trò tài khoản hiện tại của bạn không được cấp quyền sử dụng khu vực hoặc thao tác vừa yêu cầu.
                </p>

                <div class="d-flex flex-wrap justify-content-center gap-2">
                    <c:choose>
                        <c:when test="${not empty sessionScope.authUser and sessionScope.authUser.roleCode == 'ADMIN'}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-brand px-4">
                                <i class="bi bi-speedometer2 me-1"></i>Về Bảng điều khiển Admin
                            </a>
                            <a href="${pageContext.request.contextPath}/home" class="btn btn-brand-outline px-4">
                                Về trang chủ
                            </a>
                        </c:when>
                        <c:when test="${not empty sessionScope.authUser and sessionScope.authUser.roleCode == 'STAFF'}">
                            <a href="${pageContext.request.contextPath}/staff/dashboard" class="btn btn-brand px-4">
                                <i class="bi bi-grid-1x2 me-1"></i>Về Bảng điều khiển Nhân viên
                            </a>
                            <a href="${pageContext.request.contextPath}/home" class="btn btn-brand-outline px-4">
                                Về trang chủ
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/home" class="btn btn-brand px-4">
                                <i class="bi bi-house-door me-1"></i>Quay về trang chủ
                            </a>
                            <c:if test="${empty sessionScope.authUser}">
                                <a href="${pageContext.request.contextPath}/login" class="btn btn-brand-outline px-4">
                                    Đăng nhập
                                </a>
                            </c:if>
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
