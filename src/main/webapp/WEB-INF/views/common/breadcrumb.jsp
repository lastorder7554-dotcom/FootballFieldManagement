<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Thành phần Breadcrumb tái sử dụng.
    Tham số truyền qua requestScope hoặc jsp:param:
      - breadcrumbRootLabel (mặc định: "Trang chủ")
      - breadcrumbRootUrl   (mặc định: "/home")
      - breadcrumbParentLabel, breadcrumbParentUrl (tùy chọn cấp giữa)
      - breadcrumbCurrent   (tên trang hiện tại)
--%>
<c:set var="rootLabel" value="${not empty param.breadcrumbRootLabel ? param.breadcrumbRootLabel : (not empty breadcrumbRootLabel ? breadcrumbRootLabel : 'Trang chủ')}" />
<c:set var="rootUrl" value="${not empty param.breadcrumbRootUrl ? param.breadcrumbRootUrl : (not empty breadcrumbRootUrl ? breadcrumbRootUrl : '/home')}" />
<c:set var="parentLabel" value="${not empty param.breadcrumbParentLabel ? param.breadcrumbParentLabel : breadcrumbParentLabel}" />
<c:set var="parentUrl" value="${not empty param.breadcrumbParentUrl ? param.breadcrumbParentUrl : breadcrumbParentUrl}" />
<c:set var="currentLabel" value="${not empty param.breadcrumbCurrent ? param.breadcrumbCurrent : breadcrumbCurrent}" />

<nav aria-label="Đường dẫn điều hướng" class="fa-breadcrumb">
    <ol class="breadcrumb mb-0">
        <li class="breadcrumb-item">
            <a href="${pageContext.request.contextPath}${rootUrl}">
                <i class="bi bi-house-door me-1"></i><c:out value="${rootLabel}" />
            </a>
        </li>
        <c:if test="${not empty parentLabel}">
            <li class="breadcrumb-item">
                <c:choose>
                    <c:when test="${not empty parentUrl}">
                        <a href="${pageContext.request.contextPath}${parentUrl}">
                            <c:out value="${parentLabel}" />
                        </a>
                    </c:when>
                    <c:otherwise>
                        <c:out value="${parentLabel}" />
                    </c:otherwise>
                </c:choose>
            </li>
        </c:if>
        <c:if test="${not empty currentLabel}">
            <li class="breadcrumb-item active" aria-current="page">
                <c:out value="${currentLabel}" />
            </li>
        </c:if>
    </ol>
</nav>
