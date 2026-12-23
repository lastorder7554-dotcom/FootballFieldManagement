<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Chỉnh sửa khung giờ" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="activeAdminMenu" value="timeSlots" scope="request" />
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
                        <jsp:param name="breadcrumbParentLabel" value="Quản lý khung giờ" />
                        <jsp:param name="breadcrumbParentUrl" value="/admin/time-slots" />
                        <jsp:param name="breadcrumbCurrent" value="Chỉnh sửa khung giờ" />
                    </jsp:include>
                    <h2 class="h4 fw-bold text-dark mt-2 mb-1">Chỉnh sửa khung giờ hoạt động</h2>
                    <p class="text-muted-custom small mb-0">
                        Cập nhật thông tin khung giờ trong danh mục hệ thống.
                    </p>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <div class="row">
                    <div class="col-12 col-lg-8">
                        <div class="fa-card p-4 p-md-5">
                            <c:if test="${timeLockedByBooking}">
                                <div class="alert alert-info fa-alert d-flex align-items-center gap-2 mb-4">
                                    <i class="bi bi-lock-fill"></i>
                                    <span>
                                        Khung giờ này đã được sử dụng trong đơn đặt sân nên mốc <strong>Giờ bắt đầu</strong> và <strong>Giờ kết thúc</strong>
                                        được khóa để bảo toàn lịch sử đặt sân. Bạn vẫn có thể đổi tên hiển thị hoặc trạng thái sử dụng.
                                    </span>
                                </div>
                            </c:if>

                            <form action="${pageContext.request.contextPath}/admin/time-slots"
                                  method="post"
                                  data-admin-validate="true"
                                  novalidate>
                                <input type="hidden" name="action" value="update">
                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}' />">
                                <input type="hidden" name="id" value="<c:out value='${timeSlotId}' />">

                                <div class="mb-3">
                                    <label for="slotName" class="form-label">
                                        Tên khung giờ <span class="text-danger">*</span>
                                    </label>
                                    <input type="text"
                                           id="slotName"
                                           name="name"
                                           value="<c:out value='${formName}' />"
                                           class="form-control ${not empty fieldErrors.name ? 'is-invalid' : ''}"
                                           minlength="2"
                                           maxlength="100"
                                           required>
                                    <div class="invalid-feedback">
                                        <c:out value="${not empty fieldErrors.name ? fieldErrors.name : 'Tên khung giờ phải từ 2 đến 100 ký tự.'}" />
                                    </div>
                                </div>

                                <div class="row g-3 mb-3">
                                    <div class="col-12 col-md-4">
                                        <label for="slotStartTime" class="form-label">
                                            Giờ bắt đầu <span class="text-danger">*</span>
                                        </label>
                                        <input type="time"
                                               id="slotStartTime"
                                               name="startTime"
                                               value="<c:out value='${formStartTime}' />"
                                               class="form-control ${not empty fieldErrors.startTime ? 'is-invalid' : ''} ${timeLockedByBooking ? 'bg-light' : ''}"
                                               ${timeLockedByBooking ? 'readonly' : ''}
                                               required>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.startTime ? fieldErrors.startTime : 'Vui lòng chọn giờ bắt đầu.'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-4">
                                        <label for="slotEndTime" class="form-label">
                                            Giờ kết thúc <span class="text-danger">*</span>
                                        </label>
                                        <input type="time"
                                               id="slotEndTime"
                                               name="endTime"
                                               value="<c:out value='${formEndTime}' />"
                                               class="form-control ${not empty fieldErrors.endTime ? 'is-invalid' : ''} ${timeLockedByBooking ? 'bg-light' : ''}"
                                               ${timeLockedByBooking ? 'readonly' : ''}
                                               required>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.endTime ? fieldErrors.endTime : 'Giờ kết thúc phải lớn hơn giờ bắt đầu.'}" />
                                        </div>
                                    </div>

                                    <div class="col-12 col-md-4">
                                        <label for="slotStatus" class="form-label">
                                            Trạng thái <span class="text-danger">*</span>
                                        </label>
                                        <select id="slotStatus"
                                                name="status"
                                                class="form-select ${not empty fieldErrors.status ? 'is-invalid' : ''}"
                                                required>
                                            <option value="ACTIVE" ${formStatus == 'ACTIVE' ? 'selected' : ''}>
                                                Đang sử dụng
                                            </option>
                                            <option value="INACTIVE" ${formStatus == 'INACTIVE' ? 'selected' : ''}>
                                                Ngừng sử dụng
                                            </option>
                                        </select>
                                        <div class="invalid-feedback">
                                            <c:out value="${not empty fieldErrors.status ? fieldErrors.status : 'Vui lòng chọn trạng thái.'}" />
                                        </div>
                                    </div>
                                </div>

                                <div class="d-flex flex-wrap gap-2 pt-3 border-top">
                                    <button type="submit" class="btn btn-brand px-4">
                                        <i class="bi bi-save me-1"></i>Lưu thay đổi
                                    </button>
                                    <a href="${pageContext.request.contextPath}/admin/time-slots"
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
