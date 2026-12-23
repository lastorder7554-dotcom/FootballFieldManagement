<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Thêm bảng giá thuê sân" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="activeAdminMenu" value="pricing" scope="request" />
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
                <div class="mb-3">
                    <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                        <jsp:param name="breadcrumbRootLabel" value="Trang quản trị" />
                        <jsp:param name="breadcrumbRootUrl" value="/admin/dashboard" />
                        <jsp:param name="breadcrumbParentLabel" value="Quản lý giá thuê" />
                        <jsp:param name="breadcrumbParentUrl" value="/admin/pricing" />
                        <jsp:param name="breadcrumbCurrent" value="Thêm bảng giá" />
                    </jsp:include>
                    <h2 class="h4 fw-bold text-dark mt-2 mb-1">Thêm bảng giá thuê sân</h2>
                    <p class="text-muted-custom small mb-0">
                        Mỗi tổ hợp Loại sân, Khung giờ và Loại ngày có duy nhất một đơn giá thuê (VNĐ).
                    </p>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <div class="row">
                    <div class="col-12 col-lg-8">
                        <div class="fa-card p-4 p-md-5">
                            <form action="${pageContext.request.contextPath}/admin/pricing"
                                  method="post"
                                  data-admin-validate="true"
                                  novalidate>
                                <input type="hidden" name="action" value="create">
                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">

                                <div class="row g-3 mb-3">
                                    <div class="col-12 col-md-6">
                                        <label for="prFormFieldType" class="form-label">
                                            Loại sân bóng <span class="text-danger">*</span>
                                        </label>
                                        <select id="prFormFieldType"
                                                name="fieldTypeId"
                                                class="form-select ${not empty fieldErrors.fieldTypeId ? 'is-invalid' : ''}"
                                                required>
                                            <option value="">-- Chọn loại sân --</option>
                                            <c:forEach var="ft" items="${fieldTypes}">
                                                <option value="${ft.id}" ${formFieldTypeId == ft.id.toString() ? 'selected' : ''}>
                                                    <c:out value="${ft.name}" />
                                                    <c:if test="${ft.status != 'ACTIVE'}"> (Ngừng HĐ)</c:if>
                                                </option>
                                            </c:forEach>
                                        </select>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.fieldTypeId ? fieldErrors.fieldTypeId : 'Vui lòng chọn loại sân.'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-6">
                                        <label for="prFormTimeSlot" class="form-label">
                                            Khung giờ <span class="text-danger">*</span>
                                        </label>
                                        <select id="prFormTimeSlot"
                                                name="timeSlotId"
                                                class="form-select ${not empty fieldErrors.timeSlotId ? 'is-invalid' : ''}"
                                                required>
                                            <option value="">-- Chọn khung giờ --</option>
                                            <c:forEach var="ts" items="${timeSlots}">
                                                <option value="${ts.id}" ${formTimeSlotId == ts.id.toString() ? 'selected' : ''}>
                                                    <c:out value="${ts.timeRangeFormatted}" /> - <c:out value="${ts.name}" />
                                                </option>
                                            </c:forEach>
                                        </select>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.timeSlotId ? fieldErrors.timeSlotId : 'Vui lòng chọn khung giờ.'}" />
                                        </div>
                                    </div>
                                </div>

                                <div class="row g-3 mb-4">
                                    <div class="col-12 col-md-4">
                                        <label for="prFormDayType" class="form-label">
                                            Loại ngày <span class="text-danger">*</span>
                                        </label>
                                        <select id="prFormDayType"
                                                name="dayType"
                                                class="form-select ${not empty fieldErrors.dayType ? 'is-invalid' : ''}"
                                                required>
                                            <option value="WEEKDAY" ${formDayType == 'WEEKDAY' or empty formDayType ? 'selected' : ''}>
                                                Ngày thường (Thứ 2 - Thứ 6)
                                            </option>
                                            <option value="WEEKEND" ${formDayType == 'WEEKEND' ? 'selected' : ''}>
                                                Cuối tuần (Thứ 7 - Chủ Nhật)
                                            </option>
                                        </select>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.dayType ? fieldErrors.dayType : 'Vui lòng chọn loại ngày hợp lệ.'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-4">
                                        <label for="prFormPrice" class="form-label">
                                            Giá thuê (VNĐ) <span class="text-danger">*</span>
                                        </label>
                                        <input type="number"
                                               id="prFormPrice"
                                               name="price"
                                               value="<c:out value='${formPrice}' />"
                                               class="form-control ${not empty fieldErrors.price ? 'is-invalid' : ''}"
                                               placeholder="Ví dụ: 250000"
                                               min="1"
                                               step="any"
                                               required>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.price ? fieldErrors.price : 'Giá thuê phải lớn hơn 0 VNĐ.'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-4">
                                        <label for="prFormStatus" class="form-label">
                                            Trạng thái <span class="text-danger">*</span>
                                        </label>
                                        <select id="prFormStatus"
                                                name="status"
                                                class="form-select ${not empty fieldErrors.status ? 'is-invalid' : ''}"
                                                required>
                                            <option value="ACTIVE" ${formStatus == 'ACTIVE' or empty formStatus ? 'selected' : ''}>
                                                Đang áp dụng
                                            </option>
                                            <option value="INACTIVE" ${formStatus == 'INACTIVE' ? 'selected' : ''}>
                                                Ngừng áp dụng
                                            </option>
                                        </select>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.status ? fieldErrors.status : 'Vui lòng chọn trạng thái.'}" />
                                        </div>
                                    </div>
                                </div>

                                <div class="d-flex flex-wrap gap-2 pt-3 border-top">
                                    <button type="submit" class="btn btn-brand px-4">
                                        <i class="bi bi-save me-1"></i>Lưu bảng giá
                                    </button>
                                    <a href="${pageContext.request.contextPath}/admin/pricing"
                                       class="btn btn-outline-secondary px-4">
                                        Quay lại
                                    </a>
                                </div>
                            </form>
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
