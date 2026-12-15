<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Chỉnh sửa sân bóng" scope="request" />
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
                <div class="mb-3">
                    <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                        <jsp:param name="breadcrumbRootLabel" value="Trang quản trị" />
                        <jsp:param name="breadcrumbRootUrl" value="/admin/dashboard" />
                        <jsp:param name="breadcrumbParentLabel" value="Quản lý sân bóng" />
                        <jsp:param name="breadcrumbParentUrl" value="/admin/fields" />
                        <jsp:param name="breadcrumbCurrent" value="Chỉnh sửa sân bóng" />
                    </jsp:include>
                    <h2 class="h4 fw-bold text-dark mt-2 mb-1">Chỉnh sửa sân bóng</h2>
                    <p class="text-muted-custom small mb-0">
                        Cập nhật thông tin sân bóng <strong><c:out value="${currentField.name}" /></strong> (Mã: <c:out value="${currentField.code}" />).
                    </p>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <form action="${pageContext.request.contextPath}/admin/fields"
                      method="post"
                      enctype="multipart/form-data"
                      data-admin-validate="true"
                      novalidate>
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                    <input type="hidden" name="id" value="<c:out value='${fieldId}' />">

                    <div class="row g-4">
                        <div class="col-12 col-lg-8">
                            <div class="fa-card p-4 p-md-5 h-100">
                                <div class="row g-3 mb-3">
                                    <div class="col-12 col-md-5">
                                        <label for="fieldCode" class="form-label">
                                            Mã sân bóng <span class="text-danger">*</span>
                                        </label>
                                        <input type="text"
                                               id="fieldCode"
                                               name="code"
                                               value="<c:out value='${formCode}' />"
                                               class="form-control text-uppercase ${not empty fieldErrors.code ? 'is-invalid' : ''}"
                                               minlength="2"
                                               maxlength="20"
                                               pattern="[A-Za-z0-9_-]{2,20}"
                                               required>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.code ? fieldErrors.code : 'Mã sân từ 2–20 ký tự (chữ cái không dấu, số, dấu gạch ngang hoặc gạch dưới).'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-7">
                                        <label for="fieldName" class="form-label">
                                            Tên sân bóng <span class="text-danger">*</span>
                                        </label>
                                        <input type="text"
                                               id="fieldName"
                                               name="name"
                                               value="<c:out value='${formName}' />"
                                               class="form-control ${not empty fieldErrors.name ? 'is-invalid' : ''}"
                                               minlength="2"
                                               maxlength="100"
                                               required>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.name ? fieldErrors.name : 'Tên sân bóng phải từ 2 đến 100 ký tự.'}" />
                                        </div>
                                    </div>
                                </div>

                                <div class="row g-3 mb-3">
                                    <div class="col-12 col-md-7">
                                        <label for="fieldTypeId" class="form-label">
                                            Loại sân bóng <span class="text-danger">*</span>
                                        </label>
                                        <select id="fieldTypeId"
                                                name="fieldTypeId"
                                                class="form-select ${not empty fieldErrors.fieldTypeId ? 'is-invalid' : ''}"
                                                required>
                                            <c:if test="${not empty inactiveCurrentFieldType}">
                                                <option value="${inactiveCurrentFieldType.id}"
                                                        ${formFieldTypeId == inactiveCurrentFieldType.id.toString() ? 'selected' : ''}>
                                                    <c:out value="${inactiveCurrentFieldType.name}" /> (Ngừng hoạt động - Loại sân hiện tại)
                                                </option>
                                            </c:if>
                                            <c:forEach var="ft" items="${activeFieldTypes}">
                                                <option value="${ft.id}" ${formFieldTypeId == ft.id.toString() ? 'selected' : ''}>
                                                    <c:out value="${ft.name}" /> (<c:out value="${ft.playerCount}" /> cầu thủ/đội)
                                                </option>
                                            </c:forEach>
                                        </select>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.fieldTypeId ? fieldErrors.fieldTypeId : 'Vui lòng chọn loại sân hợp lệ.'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-5">
                                        <label for="fieldStatus" class="form-label">
                                            Trạng thái vận hành <span class="text-danger">*</span>
                                        </label>
                                        <select id="fieldStatus"
                                                name="status"
                                                class="form-select ${not empty fieldErrors.status ? 'is-invalid' : ''}"
                                                required>
                                            <option value="ACTIVE" ${formStatus == 'ACTIVE' ? 'selected' : ''}>
                                                Đang hoạt động
                                            </option>
                                            <option value="MAINTENANCE" ${formStatus == 'MAINTENANCE' ? 'selected' : ''}>
                                                Đang bảo trì
                                            </option>
                                            <option value="INACTIVE" ${formStatus == 'INACTIVE' ? 'selected' : ''}>
                                                Ngừng hoạt động
                                            </option>
                                        </select>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.status ? fieldErrors.status : 'Vui lòng chọn trạng thái hợp lệ.'}" />
                                        </div>
                                    </div>
                                </div>

                                <div class="mb-4">
                                    <label for="fieldDescription" class="form-label">Mô tả sân bóng</label>
                                    <textarea id="fieldDescription"
                                              name="description"
                                              rows="5"
                                              maxlength="2000"
                                              class="form-control ${not empty fieldErrors.description ? 'is-invalid' : ''}"
                                              placeholder="Mô tả chi tiết sân bóng..."><c:out value="${formDescription}" /></textarea>
                                    <div class="invalid-feedback">
                                        <c:out value="${not empty fieldErrors.description ? fieldErrors.description : 'Mô tả tối đa 2000 ký tự.'}" />
                                    </div>
                                </div>

                                <div class="d-flex flex-wrap gap-2 pt-3 border-top">
                                    <button type="submit" class="btn btn-brand px-4">
                                        <i class="bi bi-save me-1"></i>Lưu thay đổi
                                    </button>
                                    <a href="${pageContext.request.contextPath}/admin/fields"
                                       class="btn btn-outline-secondary px-4">
                                        Hủy bỏ
                                    </a>
                                </div>
                            </div>
                        </div>

                        <!-- Hình ảnh hiện tại và tùy chọn thay thế -->
                        <div class="col-12 col-lg-4">
                            <div class="fa-card p-4">
                                <h3 class="h6 fw-bold text-dark mb-3">Hình ảnh hiện tại</h3>

                                <div class="mb-3 border rounded overflow-hidden bg-light">
                                    <img id="fieldImagePreview"
                                         src="${pageContext.request.contextPath}${currentField.displayImagePath}"
                                         data-default-src="${pageContext.request.contextPath}${currentField.displayImagePath}"
                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/images/fields/default-field.jpg';"
                                         alt="Hình ảnh sân bóng hiện tại"
                                         class="w-100"
                                         style="height: 210px; object-fit: cover;">
                                </div>

                                <c:if test="${reselectImageNotice}">
                                    <div class="alert alert-warning py-2 px-3 small mb-3">
                                        <i class="bi bi-info-circle me-1"></i>
                                        Vui lòng chọn lại tệp ảnh mới nếu bạn vẫn muốn thay đổi hình ảnh sau khi sửa lỗi nhập liệu.
                                    </div>
                                </c:if>

                                <div class="mb-2">
                                    <label for="fieldImageInput" class="form-label">Thay đổi hình ảnh mới (Tùy chọn)</label>
                                    <input type="file"
                                           id="fieldImageInput"
                                           name="imageFile"
                                           accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp"
                                           class="form-control ${not empty fieldErrors.image ? 'is-invalid' : ''}">
                                    <div id="fieldImageClientFeedback" class="invalid-feedback">
                                        <c:out value="${not empty fieldErrors.image ? fieldErrors.image : 'Chỉ chấp nhận JPG, JPEG, PNG, WEBP tối đa 5 MB.'}" />
                                    </div>
                                </div>

                                <p class="small text-muted-custom mb-0">
                                    Nếu không chọn tệp mới, hệ thống sẽ giữ nguyên hình ảnh hiện tại của sân.
                                </p>
                            </div>
                        </div>
                    </div>
                </form>
            </main>

            <jsp:include page="/WEB-INF/views/common/admin-footer.jsp" />
        </div>
    </div>

    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
