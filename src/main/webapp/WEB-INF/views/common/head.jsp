<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Khai báo tập trung nhận diện thương hiệu để dễ dàng chỉnh sửa toàn hệ thống --%>
<c:set var="brandName" value="Football Arena" scope="request" />
<c:set var="brandSlogan" value="Đặt sân dễ dàng – Thỏa sức đam mê." scope="request" />
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${not empty pageTitle ? pageTitle : 'Trang chủ'}" /> | <c:out value="${brandName}" /></title>

<!-- Google Fonts: Be Vietnam Pro (hỗ trợ đầy đủ tiếng Việt) -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<!-- Bootstrap 5.3 CSS & Bootstrap Icons -->
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
      rel="stylesheet"
      integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH"
      crossorigin="anonymous">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"
      rel="stylesheet">

<!-- CSS nền tảng dùng chung -->
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">

<!-- CSS chuyên biệt theo từng phân hệ (không nạp trùng) -->
<c:choose>
    <c:when test="${pageCss == 'customer'}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/customer.css">
    </c:when>
    <c:when test="${pageCss == 'admin'}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
    </c:when>
    <c:when test="${pageCss == 'staff'}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff.css">
    </c:when>
    <c:when test="${pageCss == 'auth'}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/customer.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/auth.css">
    </c:when>
</c:choose>

<!-- CSS điều chỉnh Responsive cho Desktop / Tablet / Mobile -->
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/responsive.css">
