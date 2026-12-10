<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Chỉnh sửa loại sân bóng" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="activeAdminMenu" value="fieldTypes" scope="request" />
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
                        <jsp:param name="breadcrumbParentLabel" value="Quản lý loại sân" />
                        <jsp:param name="breadcrumbParentUrl" value="/admin/field-types" />
                        <jsp:param name="breadcrumbCurrent" value="Chỉnh sửa loại sân bóng" />
                    </jsp:include>
                    <h2 class="h4 fw-bold text-dark mt-2 mb-1">Chỉnh sửa loại sân bóng</h2>
                    <p class="text-muted-custom small mb-0">
                        Cập nhật tên, số lượng cầu thủ mỗi đội, mô tả hoặc trạng thái của loại sân bóng.
                    </p>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <div class="row">
                    <div class="col-12 col-lg-8">
                        <div class="fa-card p-4 p-md-5">
                            <form action="${pageContext.request.contextPath}/admin/field-types"
                                  method="post"
                                  data-admin-validate="true"
                                  novalidate>
                                <input type="hidden" name="action" value="update">
                                <input type="hidden" name="id" value="<c:out value='${fieldTypeId}' />">
                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">

                                <div class="mb-3">
                                    <label for="ftIdReadonly" class="form-label">Mã loại sân</label>
                                    <input type="text"
                                           id="ftIdReadonly"
                                           value="#<c:out value='${fieldTypeId}' />"
                                           class="form-control bg-light"
                                           readonly
                                           disabled>
                                </div>

                                <div class="mb-3">
                                    <label for="ftName" class="form-label">
                                        Tên loại sân <span class="text-danger">*</span>
                                    </label>
                                    <input type="text"
                                           id="ftName"
                                           name="name"
                                           value="<c:out value='${formName}' />"
                                           class="form-control ${not empty fieldErrors.name ? 'is-invalid' : ''}"
                                           placeholder="Ví dụ: Sân bóng 5 người"
                                           minlength="2"
                                           maxlength="100"
                                           required>
                                    <div class="invalid-feedback">
                                        <c:out value="${not empty fieldErrors.name ? fieldErrors.name : 'Tên loại sân phải từ 2 đến 100 ký tự.'}" />
                                    </div>
                                </div>

                                <div class="row g-3 mb-3">
                                    <div class="col-12 col-md-6">
                                        <label for="ftPlayerCount" class="form-label">
                                            Số cầu thủ mỗi đội <span class="text-danger">*</span>
                                        </label>
                                        <input type="number"
                                               id="ftPlayerCount"
                                               name="playerCount"
                                               value="<c:out value='${formPlayerCount}' />"
                                               class="form-control ${not empty fieldErrors.playerCount ? 'is-invalid' : ''}"
                                               placeholder="Ví dụ: 5"
                                               min="1"
                                               max="22"
                                               step="1"
                                               required>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.playerCount ? fieldErrors.playerCount : 'Số cầu thủ phải là số nguyên từ 1 đến 22.'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-6">
                                        <label for="ftStatus" class="form-label">
                                            Trạng thái <span class="text-danger">*</span>
                                        </label>
                                        <select id="ftStatus"
                                                name="status"
                                                class="form-select ${not empty fieldErrors.status ? 'is-invalid' : ''}"
                                                required>
                                            <option value="ACTIVE" ${formStatus == 'ACTIVE' ? 'selected' : ''}>
                                                Đang hoạt động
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
                                    <label for="ftDescription" class="form-label">Mô tả</label>
                                    <textarea id="ftDescription"
                                              name="description"
                                              rows="4"
                                              maxlength="1000"
                                              class="form-control ${not empty fieldErrors.description ? 'is-invalid' : ''}"
                                              placeholder="Nhập mô tả về loại sân bóng."><c:out value="${formDescription}" /></textarea>
                                    <div class="invalid-feedback">
                                        <c:out value="${not empty fieldErrors.description ? fieldErrors.description : 'Mô tả tối đa 1000 ký tự.'}" />
                                    </div>
                                </div>

                                <div class="d-flex flex-wrap gap-2 pt-2 border-top">
                                    <button type="submit" class="btn btn-brand px-4">
                                        <i class="bi bi-save me-1"></i>Lưu thay đổi
                                    </button>
                                    <a href="${pageContext.request.contextPath}/admin/field-types"
                                       class="btn btn-outline-secondary px-4">
                                        Hủy bỏ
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
