<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Danh sách sân bóng" scope="request" />
<c:set var="pageCss" value="customer" scope="request" />
<c:set var="activeMenu" value="fields" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/common/head.jsp" />
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Header Khách hàng -->
    <jsp:include page="/WEB-INF/views/common/customer-header.jsp" />

    <!-- Tiêu đề trang & Breadcrumb -->
    <section class="page-banner-header">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/breadcrumb.jsp">
                <jsp:param name="breadcrumbCurrent" value="Danh sách sân bóng" />
            </jsp:include>
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mt-2">
                <div>
                    <h1 class="h3 fw-bold mb-1">Danh sách sân bóng</h1>
                    <p class="text-muted-custom small mb-0">
                        Tra cứu các sân bóng 5, 7 và 11 người theo mức giá cơ bản và trạng thái hoạt động
                    </p>
                </div>
                <button type="button"
                        id="btnToggleEmptyFieldsState"
                        class="btn btn-outline-secondary btn-sm align-self-start align-self-md-center">
                    <i class="bi bi-inbox me-1"></i> Xem thử trạng thái trống
                </button>
            </div>
        </div>
    </section>

    <main class="flex-grow-1 py-4">
        <div class="container">
            <jsp:include page="/WEB-INF/views/common/alert.jsp" />

            <!-- Ghi chú dữ liệu minh họa -->
            <div class="demo-notice-bar mb-4 d-flex align-items-center gap-2">
                <i class="bi bi-info-circle-fill flex-shrink-0"></i>
                <span>
                    <strong>Ghi chú giao diện mẫu:</strong> Trang đang hiển thị bố cục bộ lọc, thẻ sân bóng, phân trang
                    và giao diện khi không có dữ liệu bằng <em>dữ liệu minh họa</em>. Chức năng truy vấn lọc &amp; phân trang từ CSDL sẽ triển khai ở bước sau.
                </span>
            </div>

            <!-- Thanh tìm kiếm, bộ lọc và sắp xếp -->
            <div class="fa-card p-3 p-md-4 mb-4">
                <form action="${pageContext.request.contextPath}/fields"
                      method="get"
                      data-ui-pending-form="Tìm kiếm, lọc và sắp xếp danh sách sân bóng"
                      novalidate>
                    <div class="row g-3 align-items-end">
                        <div class="col-12 col-md-6 col-lg-3">
                            <label for="searchFieldName" class="form-label">Tìm theo tên sân</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                                <input type="text"
                                       id="searchFieldName"
                                       name="keyword"
                                       class="form-control"
                                       placeholder="Ví dụ: Sân 5A, Sân 7B...">
                            </div>
                        </div>

                        <div class="col-6 col-md-3 col-lg-2">
                            <label for="filterFieldType" class="form-label">Loại sân</label>
                            <select id="filterFieldType" name="fieldType" class="form-select">
                                <option value="">Tất cả loại sân</option>
                                <option value="5">Sân bóng 5 người</option>
                                <option value="7">Sân bóng 7 người</option>
                                <option value="11">Sân bóng 11 người</option>
                            </select>
                        </div>

                        <div class="col-6 col-md-3 col-lg-2">
                            <label for="filterPriceRange" class="form-label">Khoảng giá cơ bản</label>
                            <select id="filterPriceRange" name="priceRange" class="form-select">
                                <option value="">Tất cả mức giá</option>
                                <option value="under200">Dưới 200.000đ/giờ</option>
                                <option value="200to500">200.000đ – 500.000đ/giờ</option>
                                <option value="above500">Trên 500.000đ/giờ</option>
                            </select>
                        </div>

                        <div class="col-6 col-md-4 col-lg-2">
                            <label for="filterFieldStatus" class="form-label">Trạng thái sân</label>
                            <select id="filterFieldStatus" name="status" class="form-select">
                                <option value="">Tất cả trạng thái</option>
                                <option value="ACTIVE">Đang hoạt động</option>
                                <option value="MAINTENANCE">Bảo trì</option>
                                <option value="INACTIVE">Ngừng hoạt động</option>
                            </select>
                        </div>

                        <div class="col-6 col-md-4 col-lg-2">
                            <label for="sortFieldPrice" class="form-label">Sắp xếp theo giá</label>
                            <select id="sortFieldPrice" name="sort" class="form-select">
                                <option value="default">Mặc định</option>
                                <option value="price_asc">Giá: Thấp đến cao</option>
                                <option value="price_desc">Giá: Cao đến thấp</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-4 col-lg-1 d-grid">
                            <button type="submit" class="btn btn-brand" aria-label="Áp dụng bộ lọc sân bóng">
                                Lọc
                            </button>
                        </div>
                    </div>
                    <div data-pending-feedback></div>
                </form>
            </div>

            <!-- Danh sách thẻ sân bóng minh họa -->
            <div id="fieldsCardGridContainer">
                <div class="row g-4">
                    <!-- Sân 1 -->
                    <div class="col-12 col-md-6 col-lg-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 5A - Khu A (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân bóng 5 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h2 class="h5 fw-bold mb-1">Sân 5A - Khu A</h2>
                                <p class="small text-muted-custom mb-2">
                                    <i class="bi bi-geo-alt me-1"></i>Khu A - Gần cổng chính (Dữ liệu minh họa)
                                </p>
                                <p class="small text-secondary flex-grow-1 mb-3">
                                    Mặt cỏ nhân tạo sợi cao, hệ thống thoát nước nhanh và đèn pha LED phục vụ ca tối.
                                </p>
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá thuê cơ bản</span>
                                        <span class="field-price-text">180.000đ/giờ</span>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="#" data-pending-feature="Xem chi tiết sân 5A" class="btn btn-brand-outline btn-sm">Chi tiết</a>
                                        <a href="#" data-pending-feature="Đặt sân 5A" class="btn btn-brand btn-sm">Đặt sân</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Sân 2 -->
                    <div class="col-12 col-md-6 col-lg-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 5C - Khu B (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân bóng 5 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h2 class="h5 fw-bold mb-1">Sân 5C - Khu B</h2>
                                <p class="small text-muted-custom mb-2">
                                    <i class="bi bi-geo-alt me-1"></i>Khu B - Dãy phía Đông (Dữ liệu minh họa)
                                </p>
                                <p class="small text-secondary flex-grow-1 mb-3">
                                    Sân 5 người có khu vực ghế nghỉ có mái che rộng rãi cho cầu thủ dự bị.
                                </p>
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá thuê cơ bản</span>
                                        <span class="field-price-text">200.000đ/giờ</span>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="#" data-pending-feature="Xem chi tiết sân 5C" class="btn btn-brand-outline btn-sm">Chi tiết</a>
                                        <a href="#" data-pending-feature="Đặt sân 5C" class="btn btn-brand btn-sm">Đặt sân</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Sân 3 -->
                    <div class="col-12 col-md-6 col-lg-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 7A - Khu Trung Tâm (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân bóng 7 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h2 class="h5 fw-bold mb-1">Sân 7A - Khu Trung Tâm</h2>
                                <p class="small text-muted-custom mb-2">
                                    <i class="bi bi-geo-alt me-1"></i>Khu Trung Tâm - Sân số 1 (Dữ liệu minh họa)
                                </p>
                                <p class="small text-secondary flex-grow-1 mb-3">
                                    Sân 7 người kích thước chuẩn phong trào, lưới chắn cao 8m và đèn chiếu sáng công suất cao.
                                </p>
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá thuê cơ bản</span>
                                        <span class="field-price-text">350.000đ/giờ</span>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="#" data-pending-feature="Xem chi tiết sân 7A" class="btn btn-brand-outline btn-sm">Chi tiết</a>
                                        <a href="#" data-pending-feature="Đặt sân 7A" class="btn btn-brand btn-sm">Đặt sân</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Sân 4 -->
                    <div class="col-12 col-md-6 col-lg-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 7C - Khu C (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân bóng 7 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h2 class="h5 fw-bold mb-1">Sân 7C - Khu C</h2>
                                <p class="small text-muted-custom mb-2">
                                    <i class="bi bi-geo-alt me-1"></i>Khu C - Cạnh bãi đỗ xe (Dữ liệu minh họa)
                                </p>
                                <p class="small text-secondary flex-grow-1 mb-3">
                                    Sân 7 người thuận tiện di chuyển, mức giá hợp lý cho sinh viên và đội bóng lớp.
                                </p>
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá thuê cơ bản</span>
                                        <span class="field-price-text">320.000đ/giờ</span>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="#" data-pending-feature="Xem chi tiết sân 7C" class="btn btn-brand-outline btn-sm">Chi tiết</a>
                                        <a href="#" data-pending-feature="Đặt sân 7C" class="btn btn-brand btn-sm">Đặt sân</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Sân 5 (Bảo trì) -->
                    <div class="col-12 col-md-6 col-lg-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 5D - Khu B (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân bóng 5 người</span>
                                    <span class="status-badge status-field-maintenance">
                                        <i class="bi bi-tools"></i>Bảo trì
                                    </span>
                                </div>
                                <h2 class="h5 fw-bold mb-1">Sân 5D - Khu B</h2>
                                <p class="small text-muted-custom mb-2">
                                    <i class="bi bi-geo-alt me-1"></i>Khu B - Cuối dãy phía Đông (Dữ liệu minh họa)
                                </p>
                                <p class="small text-secondary flex-grow-1 mb-3">
                                    Đang thực hiện bảo dưỡng hạt cao su mặt cỏ và kiểm tra định kỳ hệ thống chiếu sáng.
                                </p>
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá thuê cơ bản</span>
                                        <span class="field-price-text">160.000đ/giờ</span>
                                    </div>
                                    <a href="#" data-pending-feature="Xem chi tiết sân 5D" class="btn btn-brand-outline btn-sm">Chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Sân 6 (Minh họa trạng thái Ngừng hoạt động / Sân 11) -->
                    <div class="col-12 col-md-6 col-lg-4">
                        <div class="fa-card fa-card-hover h-100 d-flex flex-column">
                            <img src="${pageContext.request.contextPath}/assets/images/field-placeholder.svg"
                                 alt="Sân 11 Tiêu Chuẩn (Minh họa)"
                                 class="field-card-thumb">
                            <div class="p-4 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="field-type-badge">Sân bóng 11 người</span>
                                    <span class="status-badge status-field-active">
                                        <i class="bi bi-check-circle-fill"></i>Đang hoạt động
                                    </span>
                                </div>
                                <h2 class="h5 fw-bold mb-1">Sân 11 Tiêu Chuẩn</h2>
                                <p class="small text-muted-custom mb-2">
                                    <i class="bi bi-geo-alt me-1"></i>Khu Sân Lớn Trung Tâm (Dữ liệu minh họa)
                                </p>
                                <p class="small text-secondary flex-grow-1 mb-3">
                                    Sân thi đấu 11 người có khu kỹ thuật hai đội và khán đài theo dõi giải phong trào.
                                </p>
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                    <div>
                                        <span class="d-block text-muted-custom" style="font-size: 0.75rem;">Giá thuê cơ bản</span>
                                        <span class="field-price-text">700.000đ/giờ</span>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="#" data-pending-feature="Xem chi tiết sân 11" class="btn btn-brand-outline btn-sm">Chi tiết</a>
                                        <a href="#" data-pending-feature="Đặt sân 11" class="btn btn-brand btn-sm">Đặt sân</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Khu vực phân trang mẫu (không tạo liên kết lỗi 404) -->
                <nav aria-label="Phân trang danh sách sân bóng" class="mt-5">
                    <ul class="pagination justify-content-center mb-0">
                        <li class="page-item disabled">
                            <span class="page-link" aria-label="Trang trước">&laquo; Trước</span>
                        </li>
                        <li class="page-item active" aria-current="page">
                            <span class="page-link bg-success border-success">1</span>
                        </li>
                        <li class="page-item">
                            <a class="page-link text-dark" href="#" data-pending-feature="Chuyển sang trang 2 danh sách sân">2</a>
                        </li>
                        <li class="page-item">
                            <a class="page-link text-dark" href="#" data-pending-feature="Chuyển trang tiếp theo danh sách sân">Sau &raquo;</a>
                        </li>
                    </ul>
                </nav>
            </div>

            <!-- Giao diện khi không có dữ liệu (Empty State) -->
            <div id="fieldsEmptyStateContainer" class="empty-state-box d-none">
                <div class="empty-state-icon">
                    <i class="bi bi-search"></i>
                </div>
                <h2 class="h5 fw-bold mb-2">Không tìm thấy sân bóng phù hợp</h2>
                <p class="text-muted-custom small mb-3 mx-auto" style="max-width: 460px;">
                    Hiện không có sân bóng nào khớp với tiêu chí tìm kiếm hoặc bộ lọc đã chọn.
                    Vui lòng điều chỉnh lại loại sân, khoảng giá hoặc trạng thái hoạt động.
                </p>
                <a href="${pageContext.request.contextPath}/fields" class="btn btn-brand btn-sm px-4">
                    <i class="bi bi-arrow-counterclockwise me-1"></i>Đặt lại bộ lọc
                </a>
            </div>
        </div>
    </main>

    <!-- Footer Khách hàng -->
    <jsp:include page="/WEB-INF/views/common/customer-footer.jsp" />

    <!-- Scripts dùng chung -->
    <jsp:include page="/WEB-INF/views/common/scripts.jsp" />
</body>
</html>
