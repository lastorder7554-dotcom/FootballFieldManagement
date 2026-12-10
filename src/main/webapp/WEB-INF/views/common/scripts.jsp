<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Vùng hiển thị thông báo nổi cho các chức năng đang ở giai đoạn giao diện mẫu -->
<div id="globalPendingNoticeHost" class="position-fixed bottom-0 end-0 p-3" style="z-index: 1080; max-width: 430px;"></div>

<!-- Bootstrap 5 Bundle JS (gồm Popper) -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"
        integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz"
        crossorigin="anonymous"></script>

<!-- Thư viện Chart.js (chỉ nạp khi trang yêu cầu biểu đồ minh họa) -->
<c:if test="${includeChartJs}">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
</c:if>

<!-- JavaScript dùng chung -->
<script src="${pageContext.request.contextPath}/assets/js/main.js?v=20261210"></script>

<!-- JavaScript riêng cho phân hệ Quản trị / Nhân viên -->
<c:choose>
    <c:when test="${pageJs == 'admin'}">
        <script src="${pageContext.request.contextPath}/assets/js/admin.js?v=20261210"></script>
    </c:when>
    <c:when test="${pageJs == 'staff'}">
        <script src="${pageContext.request.contextPath}/assets/js/staff.js?v=20261210"></script>
    </c:when>
</c:choose>
