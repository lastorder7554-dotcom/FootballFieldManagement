<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kiểm tra kết nối cơ sở dữ liệu - FootballFieldManagement</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet"
          integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH"
          crossorigin="anonymous">
    <!-- Custom CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="d-flex flex-column min-vh-100 bg-light">

    <!-- Thanh điều hướng -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-green-primary shadow-sm">
        <div class="container">
            <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
               href="${pageContext.request.contextPath}/home">
                <span class="brand-badge">⚽</span>
                <span>Website quản lý sân bóng</span>
            </a>
            <div class="ms-auto">
                <a href="${pageContext.request.contextPath}/home" class="btn btn-outline-light btn-sm px-3">
                    &larr; Quay lại trang chủ
                </a>
            </div>
        </div>
    </nav>

    <!-- Nội dung chính -->
    <main class="flex-grow-1 py-5">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-lg-8">
                    <div class="card border-0 shadow-sm rounded-4 overflow-hidden">
                        <div class="card-header bg-white border-bottom py-4 px-4 px-md-5">
                            <span class="badge bg-success-subtle text-success px-3 py-2 rounded-pill mb-2">
                                Công cụ kiểm thử môi trường Local
                            </span>
                            <h1 class="h3 fw-bold text-green-dark mb-1">
                                Kiểm tra kết nối cơ sở dữ liệu
                            </h1>
                            <p class="text-muted small mb-0">
                                Xác minh trạng thái kết nối JDBC giữa ứng dụng Java Web và hệ quản trị MariaDB (XAMPP)
                            </p>
                        </div>

                        <div class="card-body p-4 p-md-5 bg-white">
                            <c:choose>
                                <c:when test="${not empty testResult and testResult.connected}">
                                    <!-- Thông báo kết nối thành công -->
                                    <div class="alert alert-success d-flex align-items-center gap-3 rounded-3 p-3 mb-4" role="alert">
                                        <span class="fs-3">✅</span>
                                        <div>
                                            <div class="fw-bold fs-5">Kết nối cơ sở dữ liệu MariaDB thành công</div>
                                            <div class="small">
                                                Truy vấn kiểm tra qua JDBC và <code>PreparedStatement</code> hoạt động ổn định.
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Thông số cơ sở dữ liệu -->
                                    <div class="row g-3 mb-4">
                                        <div class="col-12 col-sm-6">
                                            <div class="p-3 rounded-3 bg-green-soft h-100 border border-success-subtle">
                                                <div class="text-secondary small">Trạng thái kết nối</div>
                                                <div class="fw-bold text-success fs-5 mt-1">Thành công (Đang hoạt động)</div>
                                            </div>
                                        </div>

                                        <div class="col-12 col-sm-6">
                                            <div class="p-3 rounded-3 bg-green-soft h-100 border border-success-subtle">
                                                <div class="text-secondary small">Tên cơ sở dữ liệu</div>
                                                <div class="fw-bold text-dark fs-5 mt-1">
                                                    <code><c:out value="${testResult.databaseName}" /></code>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="col-12 col-sm-6">
                                            <div class="p-3 rounded-3 bg-light h-100 border">
                                                <div class="text-secondary small">Số lượng bảng nghiệp vụ</div>
                                                <div class="fw-bold text-green-dark fs-4 mt-1">
                                                    <c:out value="${testResult.tableCount}" /> bảng
                                                </div>
                                            </div>
                                        </div>

                                        <div class="col-12 col-sm-6">
                                            <div class="p-3 rounded-3 bg-light h-100 border">
                                                <div class="text-secondary small">Số lượng vai trò người dùng (<code>roles</code>)</div>
                                                <div class="fw-bold text-green-dark fs-4 mt-1">
                                                    <c:out value="${testResult.roleCount}" /> vai trò
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </c:when>

                                <c:otherwise>
                                    <!-- Thông báo kết nối thất bại -->
                                    <div class="alert alert-danger d-flex align-items-center gap-3 rounded-3 p-3 mb-4" role="alert">
                                        <span class="fs-3">⚠️</span>
                                        <div>
                                            <div class="fw-bold fs-5">Trạng thái kết nối: Thất bại</div>
                                            <div class="small">
                                                <c:out value="${not empty testResult ? testResult.message : 'Không thể thực hiện kiểm tra kết nối cơ sở dữ liệu.'}" />
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Hướng dẫn khắc phục nhanh (không lộ thông tin nhạy cảm) -->
                                    <div class="card border-warning-subtle bg-warning-subtle bg-opacity-25 rounded-3 mb-4">
                                        <div class="card-body p-3 p-md-4">
                                            <h2 class="h6 fw-bold text-dark mb-2">Hướng dẫn kiểm tra và khắc phục:</h2>
                                            <ul class="small text-secondary mb-0 ps-3">
                                                <li class="mb-1">Mở <strong>XAMPP Control Panel</strong> và đảm bảo dịch vụ <strong>MySQL (MariaDB)</strong> đang ở trạng thái <em>Running</em>.</li>
                                                <li class="mb-1">Kiểm tra cổng kết nối thực tế của MariaDB (ví dụ <code>3306</code>) khớp với cấu hình JDBC.</li>
                                                <li class="mb-1">Đảm bảo cơ sở dữ liệu <code>quan_ly_san_bong</code> đã được khởi tạo từ file <code>database/database.sql</code>.</li>
                                                <li>Kiểm tra tập tin <code>src/main/resources/database.properties</code> hoặc các biến môi trường <code>DB_URL</code>, <code>DB_USERNAME</code>, <code>DB_PASSWORD</code>.</li>
                                            </ul>
                                        </div>
                                    </div>
                                </c:otherwise>
                            </c:choose>

                            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pt-3 border-top">
                                <a href="${pageContext.request.contextPath}/home" class="btn btn-success px-4">
                                    &larr; Quay lại trang chủ
                                </a>
                                <a href="${pageContext.request.contextPath}/database-test" class="btn btn-outline-success px-4">
                                    Kiểm tra lại kết nối
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- Chân trang -->
    <footer class="footer-section py-4 mt-auto border-top bg-white">
        <div class="container text-center text-secondary small">
            <strong>FootballFieldManagement</strong> &mdash; Kiểm tra kết nối JDBC &amp; MariaDB (Chế độ phát triển Local)
        </div>
    </footer>

    <!-- Bootstrap 5 Bundle JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"
            integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz"
            crossorigin="anonymous"></script>
</body>
</html>
