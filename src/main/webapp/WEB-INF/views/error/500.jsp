<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="500 - Lỗi hệ thống" scope="request" />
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
                <div class="empty-state-icon mx-auto" style="background-color: #FEE2E2; color: #DC2626;">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                </div>
                <div class="error-code-badge" style="color: var(--color-danger);">500</div>
                <h1 class="h4 fw-bold mb-2">Đã xảy ra lỗi hệ thống</h1>
                <p class="text-muted-custom small mb-4">
                    Hệ thống tạm thời gặp sự cố trong quá trình xử lý yêu cầu. Vui lòng thử lại sau ít phút hoặc quay về trang chủ.
                </p>
                <div class="d-flex flex-wrap justify-content-center gap-2">
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-brand px-4">
                        <i class="bi bi-house-door me-1"></i>Quay lại trang chủ
                    </a>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
