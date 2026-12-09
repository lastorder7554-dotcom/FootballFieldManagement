<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Thành phần hiển thị thông báo (hỗ trợ cả requestScope và flash message từ sessionScope) --%>

<c:set var="resolvedSuccess" value="${not empty successMessage ? successMessage : sessionScope.flashSuccess}" />
<c:set var="resolvedError" value="${not empty errorMessage ? errorMessage : sessionScope.flashError}" />
<c:set var="resolvedWarning" value="${not empty warningMessage ? warningMessage : sessionScope.flashWarning}" />
<c:set var="resolvedInfo" value="${not empty infoMessage ? infoMessage : sessionScope.flashInfo}" />

<c:if test="${not empty resolvedSuccess}">
    <div class="alert alert-success alert-dismissible fade show fa-alert d-flex align-items-center gap-2" role="alert">
        <i class="bi bi-check-circle-fill flex-shrink-0"></i>
        <div><c:out value="${resolvedSuccess}" /></div>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng thông báo"></button>
    </div>
    <c:remove var="flashSuccess" scope="session" />
</c:if>

<c:if test="${not empty resolvedError}">
    <div class="alert alert-danger alert-dismissible fade show fa-alert d-flex align-items-center gap-2" role="alert">
        <i class="bi bi-exclamation-octagon-fill flex-shrink-0"></i>
        <div><c:out value="${resolvedError}" /></div>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng thông báo"></button>
    </div>
    <c:remove var="flashError" scope="session" />
</c:if>

<c:if test="${not empty resolvedWarning}">
    <div class="alert alert-warning alert-dismissible fade show fa-alert d-flex align-items-center gap-2" role="alert">
        <i class="bi bi-exclamation-triangle-fill flex-shrink-0"></i>
        <div><c:out value="${resolvedWarning}" /></div>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng thông báo"></button>
    </div>
    <c:remove var="flashWarning" scope="session" />
</c:if>

<c:if test="${not empty resolvedInfo}">
    <div class="alert alert-info alert-dismissible fade show fa-alert d-flex align-items-center gap-2" role="alert">
        <i class="bi bi-info-circle-fill flex-shrink-0"></i>
        <div><c:out value="${resolvedInfo}" /></div>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng thông báo"></button>
    </div>
    <c:remove var="flashInfo" scope="session" />
</c:if>
