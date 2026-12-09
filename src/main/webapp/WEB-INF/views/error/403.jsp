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
                <h1 class="h4 fw-bold mb-2">Không có quyền truy cập</h1>
                <p class="text-muted-custom small mb-4">
                    Tài khoản hiện tại của bạn không được cấp quyền truy cập vào khu vực này.
                    Vui lòng đăng nhập bằng tài khoản phù hợp hoặc quay về trang chủ.
                </p>
                <div class="d-flex flex-wrap justify-content-center gap-2">
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-brand px-4">
                        <i class="bi bi-house-door me-1"></i>Quay lại trang chủ
                    </a>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-brand-outline px-4">
                        Đăng nhập
                    </a>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
