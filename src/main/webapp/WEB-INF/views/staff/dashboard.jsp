<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Tổng quan Nhân viên" scope="request" />
<c:set var="pageCss" value="staff" scope="request" />
<c:set var="pageJs" value="staff" scope="request" />
<c:set var="activeStaffMenu" value="dashboard" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body>

    <div id="mgmtWrapper" class="mgmt-wrapper">
        <!-- Sidebar Nhân viên -->
        <jsp:include page="/WEB-INF/views/common/staff-sidebar.jsp" />

        <!-- Khung nội dung chính -->
        <div class="mgmt-main">
            <!-- Header Nhân viên -->
            <jsp:include page="/WEB-INF/views/common/staff-header.jsp" />

            <!-- Nội dung Dashboard Nhân viên -->
            <main class="mgmt-content">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mb-3">
                    <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                        <jsp:param name="breadcrumbParentLabel" value="Phân hệ Nhân viên" />
                        <jsp:param name="breadcrumbCurrent" value="Tổng quan ca trực" />
                    </jsp:include>
                    <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2 align-self-start align-self-md-center">
                        <i class="bi bi-person-check-fill me-1"></i>Nhân viên trực:
                        <c:out value="${sessionScope.authUser.fullName}" />
                    </span>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <!-- Thanh ghi chú dữ liệu minh họa -->
                <div class="demo-notice-bar mb-4 d-flex align-items-center gap-2">
                    <i class="bi bi-info-circle-fill flex-shrink-0"></i>
                    <span>
                        <strong>Ghi chú vận hành:</strong>
                        Phiên làm việc đã được xác thực với vai trò <strong>STAFF</strong>. Số liệu ca sân và đơn chờ xử lý dưới đây
                        hiện đang hiển thị dữ liệu minh họa giao diện (chưa thực hiện duyệt đơn hoặc thanh toán thật).
                    </span>
                </div>

                <!-- 1. Bốn thẻ thống kê công việc trong ngày -->
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đơn đặt sân hôm nay</div>
                                <div class="kpi-value">6 đơn</div>
                                <div class="small text-muted-custom mt-1">Số liệu minh họa</div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-blue">
                                <i class="bi bi-calendar2-day"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đơn chờ xác nhận</div>
                                <div class="kpi-value">2 đơn</div>
                                <div class="small text-muted-custom mt-1">Số liệu minh họa</div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-amber">
                                <i class="bi bi-hourglass-split"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đơn đã xác nhận</div>
                                <div class="kpi-value">3 đơn</div>
                                <div class="small text-muted-custom mt-1">Số liệu minh họa</div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-blue">
                                <i class="bi bi-patch-check"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đơn đã hoàn thành</div>
                                <div class="kpi-value">1 đơn</div>
                                <div class="small text-muted-custom mt-1">Số liệu minh họa</div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-green">
                                <i class="bi bi-check2-all"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <!-- 2. Danh sách lịch đặt sân trong ngày -->
                    <div class="col-12 col-lg-5">
                        <div class="fa-card p-3 p-md-4 h-100">
                            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                                <div>
                                    <h2 class="h6 fw-bold mb-0">Lịch đặt sân trong ngày</h2>
                                    <span class="small text-muted-custom">Dữ liệu ca sân minh họa</span>
                                </div>
                                <div class="btn-group btn-group-sm" role="group" aria-label="Lọc trạng thái lịch sân mẫu">
                                    <button type="button" class="btn btn-brand" data-staff-slot-filter="ALL">Tất cả</button>
                                    <button type="button" class="btn btn-outline-secondary" data-staff-slot-filter="PENDING">Chờ duyệt</button>
                                    <button type="button" class="btn btn-outline-secondary" data-staff-slot-filter="CONFIRMED">Đã duyệt</button>
                                </div>
                            </div>

                            <div class="staff-schedule-item" data-slot-status="CONFIRMED">
                                <div>
                                    <div class="staff-schedule-time"><i class="bi bi-clock me-1"></i>17:00 – 18:00</div>
                                    <div class="fw-bold small text-dark mt-1">Sân 7B - Khu Trung Tâm</div>
                                    <div class="small text-muted-custom">Khách hàng Mẫu 03 &bull; Mã đơn BK2026120003</div>
                                </div>
                                <span class="status-badge status-booking-confirmed">
                                    <i class="bi bi-patch-check-fill"></i>Đã xác nhận
                                </span>
                            </div>

                            <div class="staff-schedule-item" data-slot-status="CONFIRMED">
                                <div>
                                    <div class="staff-schedule-time"><i class="bi bi-clock me-1"></i>18:00 – 19:00</div>
                                    <div class="fw-bold small text-dark mt-1">Sân 7B - Khu Trung Tâm</div>
                                    <div class="small text-muted-custom">Khách hàng Mẫu 03 &bull; Mã đơn BK2026120003</div>
                                </div>
                                <span class="status-badge status-booking-confirmed">
                                    <i class="bi bi-patch-check-fill"></i>Đã xác nhận
                                </span>
                            </div>

                            <div class="staff-schedule-item slot-pending" data-slot-status="PENDING">
                                <div>
                                    <div class="staff-schedule-time"><i class="bi bi-clock me-1"></i>19:00 – 20:00</div>
                                    <div class="fw-bold small text-dark mt-1">Sân 5B - Khu A</div>
                                    <div class="small text-muted-custom">Khách hàng Mẫu 05 &bull; Mã đơn BK2026120005</div>
                                </div>
                                <span class="status-badge status-booking-pending">
                                    <i class="bi bi-hourglass-split"></i>Chờ xác nhận
                                </span>
                            </div>

                            <div class="staff-schedule-item slot-pending mb-0" data-slot-status="PENDING">
                                <div>
                                    <div class="staff-schedule-time"><i class="bi bi-clock me-1"></i>20:00 – 21:00</div>
                                    <div class="fw-bold small text-dark mt-1">Sân 5A - Khu A</div>
                                    <div class="small text-muted-custom">Khách hàng Mẫu 02 &bull; Mã đơn BK2026120007</div>
                                </div>
                                <span class="status-badge status-booking-pending">
                                    <i class="bi bi-hourglass-split"></i>Chờ xác nhận
                                </span>
                            </div>
                        </div>
                    </div>

                    <!-- 3. Danh sách đơn cần xử lý -->
                    <div class="col-12 col-lg-7">
                        <div class="fa-card overflow-hidden h-100">
                            <div class="p-3 p-md-4 border-bottom d-flex justify-content-between align-items-center">
                                <div>
                                    <h2 class="h6 fw-bold mb-0">Danh sách đơn cần xử lý (Minh họa)</h2>
                                    <span class="small text-muted-custom">Tiếp nhận xác nhận đơn và kiểm tra trạng thái thanh toán</span>
                                </div>
                            </div>

                            <div class="table-responsive">
                                <table class="table fa-table">
                                    <thead>
                                        <tr>
                                            <th>Mã đơn</th>
                                            <th>Khách hàng</th>
                                            <th>Sân &amp; Ca đặt</th>
                                            <th>Thanh toán</th>
                                            <th>Trạng thái đơn</th>
                                            <th class="text-end">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td class="fw-bold">BK2026120005</td>
                                            <td>Khách hàng Mẫu 05</td>
                                            <td>
                                                <div class="fw-semibold small">Sân 5B - Khu A</div>
                                                <div class="text-muted-custom" style="font-size: 0.78rem;">14/12/2026 (19:00-20:00)</div>
                                            </td>
                                            <td>
                                                <span class="status-badge status-payment-pending">
                                                    <i class="bi bi-clock"></i>Chờ thanh toán
                                                </span>
                                            </td>
                                            <td>
                                                <span class="status-badge status-booking-pending">
                                                    <i class="bi bi-hourglass-split"></i>Chờ xác nhận
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <button type="button"
                                                        class="btn btn-brand btn-sm"
                                                        data-pending-feature="Xem & xác nhận đơn BK2026120005">
                                                    Xem đơn
                                                </button>
                                            </td>
                                        </tr>

                                        <tr>
                                            <td class="fw-bold">BK2026120003</td>
                                            <td>Khách hàng Mẫu 03</td>
                                            <td>
                                                <div class="fw-semibold small">Sân 7B - Khu Trung Tâm</div>
                                                <div class="text-muted-custom" style="font-size: 0.78rem;">12/12/2026 (17:00-19:00)</div>
                                            </td>
                                            <td>
                                                <span class="status-badge status-payment-paid">
                                                    <i class="bi bi-check-circle-fill"></i>Đã thanh toán
                                                </span>
                                            </td>
                                            <td>
                                                <span class="status-badge status-booking-confirmed">
                                                    <i class="bi bi-patch-check-fill"></i>Đã xác nhận
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <button type="button"
                                                        class="btn btn-light border btn-sm"
                                                        data-pending-feature="Cập nhật thanh toán phần còn lại đơn BK2026120003">
                                                    Chi tiết
                                                </button>
                                            </td>
                                        </tr>

                                        <tr>
                                            <td class="fw-bold">BK2026120006</td>
                                            <td>Khách hàng Mẫu 01</td>
                                            <td>
                                                <div class="fw-semibold small">Sân 5C - Khu B</div>
                                                <div class="text-muted-custom" style="font-size: 0.78rem;">11/12/2026 (20:00-21:00)</div>
                                            </td>
                                            <td>
                                                <span class="status-badge status-payment-refunded">
                                                    <i class="bi bi-arrow-return-left"></i>Đã hoàn tiền
                                                </span>
                                            </td>
                                            <td>
                                                <span class="status-badge status-booking-cancelled">
                                                    <i class="bi bi-x-circle-fill"></i>Đã hủy
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <button type="button"
                                                        class="btn btn-light border btn-sm"
                                                        data-pending-feature="Xem lịch sử hủy đơn BK2026120006">
                                                    Chi tiết
                                                </button>
                                            </td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </main>

            <!-- Footer Nhân viên -->
            <jsp:include page="/WEB-INF/views/common/staff-footer.jsp" />
        </div>
    </div>

    <!-- Scripts dùng chung + staff.js -->
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
