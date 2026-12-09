<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Bảng điều khiển Quản trị" scope="request" />
<c:set var="pageCss" value="admin" scope="request" />
<c:set var="pageJs" value="admin" scope="request" />
<c:set var="includeChartJs" value="true" scope="request" />
<c:set var="activeAdminMenu" value="dashboard" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body>

    <div id="mgmtWrapper" class="mgmt-wrapper">
        <!-- Sidebar Quản trị viên -->
        <jsp:include page="/WEB-INF/views/common/admin-sidebar.jsp" />

        <!-- Khung nội dung chính -->
        <div class="mgmt-main">
            <!-- Header Quản trị viên -->
            <jsp:include page="/WEB-INF/views/common/admin-header.jsp" />

            <!-- Nội dung Dashboard -->
            <main class="mgmt-content">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mb-3">
                    <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                        <jsp:param name="breadcrumbParentLabel" value="Quản trị hệ thống" />
                        <jsp:param name="breadcrumbCurrent" value="Bảng điều khiển" />
                    </jsp:include>
                    <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2 align-self-start align-self-md-center">
                        <i class="bi bi-shield-check me-1"></i>Đang đăng nhập:
                        <c:out value="${sessionScope.authUser.fullName}" />
                    </span>
                </div>

                <jsp:include page="/WEB-INF/views/common/alert.jsp" />

                <!-- Thanh ghi chú dữ liệu minh họa rõ ràng -->
                <div class="demo-notice-bar mb-4 d-flex align-items-center gap-2">
                    <i class="bi bi-info-circle-fill flex-shrink-0"></i>
                    <span>
                        <strong>Ghi chú số liệu thống kê:</strong>
                        Phiên làm việc đã được xác thực với vai trò <strong>ADMIN</strong>. Các chỉ số KPI, biểu đồ và danh sách đơn dưới đây
                        hiện đang hiển thị dữ liệu minh họa giao diện (chức năng truy vấn thống kê thực tế sẽ triển khai ở bước sau).
                    </span>
                </div>

                <!-- 1. Bốn thẻ thống kê tổng quan -->
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Tổng số sân bóng</div>
                                <div class="kpi-value">8 sân</div>
                                <div class="small text-muted-custom mt-1">Số liệu minh họa</div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-green">
                                <i class="bi bi-dribbble"></i>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="fa-card kpi-card d-flex align-items-center justify-content-between gap-3">
                            <div>
                                <div class="kpi-label mb-1">Đơn đặt sân hôm nay</div>
                                <div class="kpi-value">6 đơn</div>
                                <div class="small text-muted-custom mt-1">Số liệu minh họa</div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-blue">
                                <i class="bi bi-calendar2-check"></i>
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
                                <div class="kpi-label mb-1">Doanh thu hôm nay</div>
                                <div class="kpi-value">2.450.000đ</div>
                                <div class="small text-muted-custom mt-1">Số liệu minh họa</div>
                            </div>
                            <div class="kpi-icon-box kpi-icon-green">
                                <i class="bi bi-cash-coin"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 2. Khu vực thao tác nhanh -->
                <div class="fa-card p-3 p-md-4 mb-4">
                    <h2 class="h6 fw-bold mb-3">Thao tác nhanh</h2>
                    <div class="row g-3">
                        <div class="col-12 col-sm-6 col-lg-3">
                            <button type="button"
                                    class="quick-action-tile"
                                    data-pending-feature="Thêm sân bóng mới">
                                <i class="bi bi-plus-circle-fill"></i>
                                <span>Thêm sân bóng</span>
                            </button>
                        </div>
                        <div class="col-12 col-sm-6 col-lg-3">
                            <button type="button"
                                    class="quick-action-tile"
                                    data-pending-feature="Xem lịch đặt sân tổng hợp">
                                <i class="bi bi-calendar3"></i>
                                <span>Xem lịch đặt sân</span>
                            </button>
                        </div>
                        <div class="col-12 col-sm-6 col-lg-3">
                            <button type="button"
                                    class="quick-action-tile"
                                    data-pending-feature="Xem danh sách đơn chờ xác nhận">
                                <i class="bi bi-clipboard2-pulse"></i>
                                <span>Xem đơn chờ xác nhận</span>
                            </button>
                        </div>
                        <div class="col-12 col-sm-6 col-lg-3">
                            <button type="button"
                                    class="quick-action-tile"
                                    data-pending-feature="Xem báo cáo thống kê doanh thu">
                                <i class="bi bi-file-earmark-bar-graph"></i>
                                <span>Xem báo cáo</span>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- 3. Khu vực biểu đồ minh họa -->
                <div class="row g-4 mb-4">
                    <div class="col-12 col-lg-8">
                        <div class="fa-card p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <div>
                                    <h2 class="h6 fw-bold mb-0">Doanh thu trong 7 ngày</h2>
                                    <span class="small text-muted-custom">Biểu đồ minh họa giao diện (đơn vị: nghìn VNĐ)</span>
                                </div>
                                <span class="badge bg-light text-secondary border">Dữ liệu mẫu</span>
                            </div>
                            <div class="chart-container-box">
                                <canvas id="adminRevenueChart" aria-label="Biểu đồ doanh thu minh họa 7 ngày"></canvas>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-lg-4">
                        <div class="fa-card p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <div>
                                    <h2 class="h6 fw-bold mb-0">Thống kê trạng thái đơn đặt sân</h2>
                                    <span class="small text-muted-custom">Tỷ lệ đơn minh họa</span>
                                </div>
                                <span class="badge bg-light text-secondary border">Dữ liệu mẫu</span>
                            </div>
                            <div class="chart-container-box">
                                <canvas id="adminBookingStatusChart" aria-label="Biểu đồ trạng thái đơn đặt sân minh họa"></canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 4. Bảng đơn đặt sân gần đây (có thanh cuộn ngang trên điện thoại) -->
                <div class="fa-card overflow-hidden">
                    <div class="p-3 p-md-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                        <div>
                            <h2 class="h6 fw-bold mb-0">Đơn đặt sân gần đây (Dữ liệu minh họa)</h2>
                            <span class="small text-muted-custom">Minh họa chuẩn hiển thị trạng thái đơn đặt sân trên hệ thống</span>
                        </div>
                        <button type="button"
                                class="btn btn-brand-outline btn-sm"
                                data-pending-feature="Quản lý toàn bộ đơn đặt sân">
                            Xem tất cả đơn
                        </button>
                    </div>

                    <div class="table-responsive">
                        <table class="table fa-table">
                            <thead>
                                <tr>
                                    <th>Mã đơn</th>
                                    <th>Khách hàng</th>
                                    <th>Sân bóng</th>
                                    <th>Ngày đặt</th>
                                    <th>Khung giờ</th>
                                    <th>Tổng tiền</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td class="fw-bold">BK2026120005</td>
                                    <td>Khách hàng Mẫu 05</td>
                                    <td>Sân 5B - Khu A</td>
                                    <td>14/12/2026</td>
                                    <td>19:00 - 20:00</td>
                                    <td class="fw-semibold">250.000đ</td>
                                    <td>
                                        <span class="status-badge status-booking-pending">
                                            <i class="bi bi-hourglass-split"></i>Chờ xác nhận
                                        </span>
                                    </td>
                                    <td class="text-end">
                                        <button type="button"
                                                class="btn btn-sm btn-light border"
                                                data-pending-feature="Xem chi tiết đơn BK2026120005"
                                                aria-label="Xem chi tiết đơn BK2026120005">
                                            <i class="bi bi-eye me-1"></i>Chi tiết
                                        </button>
                                    </td>
                                </tr>

                                <tr>
                                    <td class="fw-bold">BK2026120004</td>
                                    <td>Khách hàng Mẫu 04</td>
                                    <td>Sân 11 Tiêu Chuẩn</td>
                                    <td>13/12/2026</td>
                                    <td>16:00 - 18:00</td>
                                    <td class="fw-semibold">1.800.000đ</td>
                                    <td>
                                        <span class="status-badge status-booking-confirmed">
                                            <i class="bi bi-patch-check-fill"></i>Đã xác nhận
                                        </span>
                                    </td>
                                    <td class="text-end">
                                        <button type="button"
                                                class="btn btn-sm btn-light border"
                                                data-pending-feature="Xem chi tiết đơn BK2026120004"
                                                aria-label="Xem chi tiết đơn BK2026120004">
                                            <i class="bi bi-eye me-1"></i>Chi tiết
                                        </button>
                                    </td>
                                </tr>

                                <tr>
                                    <td class="fw-bold">BK2026120001</td>
                                    <td>Khách hàng Mẫu 01</td>
                                    <td>Sân 5A - Khu A</td>
                                    <td>04/12/2026</td>
                                    <td>17:00 - 19:00</td>
                                    <td class="fw-semibold">500.000đ</td>
                                    <td>
                                        <span class="status-badge status-booking-completed">
                                            <i class="bi bi-check-circle-fill"></i>Đã hoàn thành
                                        </span>
                                    </td>
                                    <td class="text-end">
                                        <button type="button"
                                                class="btn btn-sm btn-light border"
                                                data-pending-feature="Xem chi tiết đơn BK2026120001"
                                                aria-label="Xem chi tiết đơn BK2026120001">
                                            <i class="bi bi-eye me-1"></i>Chi tiết
                                        </button>
                                    </td>
                                </tr>

                                <tr>
                                    <td class="fw-bold">BK2026120006</td>
                                    <td>Khách hàng Mẫu 01</td>
                                    <td>Sân 5C - Khu B</td>
                                    <td>11/12/2026</td>
                                    <td>20:00 - 21:00</td>
                                    <td class="fw-semibold">260.000đ</td>
                                    <td>
                                        <span class="status-badge status-booking-cancelled">
                                            <i class="bi bi-x-circle-fill"></i>Đã hủy
                                        </span>
                                    </td>
                                    <td class="text-end">
                                        <button type="button"
                                                class="btn btn-sm btn-light border"
                                                data-pending-feature="Xem chi tiết đơn BK2026120006"
                                                aria-label="Xem chi tiết đơn BK2026120006">
                                            <i class="bi bi-eye me-1"></i>Chi tiết
                                        </button>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </main>

            <!-- Footer Quản trị viên -->
            <jsp:include page="/WEB-INF/views/common/admin-footer.jsp" />
        </div>
    </div>

    <!-- Scripts dùng chung + Chart.js + admin.js -->
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
