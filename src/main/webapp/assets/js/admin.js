/**
 * Football Arena - Tập tin JavaScript Quản trị viên (admin.js)
 * Xử lý: Thu gọn/mở rộng Sidebar trên Desktop, Offcanvas trên Mobile,
 * và khởi tạo biểu đồ minh họa Chart.js trên Admin Dashboard.
 */
document.addEventListener("DOMContentLoaded", function () {
    const wrapper = document.getElementById("mgmtWrapper");
    const toggleBtn = document.getElementById("btnToggleSidebar");
    const backdrop = document.getElementById("mgmtSidebarBackdrop");
    const closeMobileBtn = document.getElementById("btnCloseSidebarMobile");

    // 1. Điều khiển đóng/mở Sidebar
    if (wrapper && toggleBtn) {
        toggleBtn.addEventListener("click", function () {
            if (window.innerWidth >= 992) {
                wrapper.classList.toggle("sidebar-collapsed");
            } else {
                wrapper.classList.toggle("mobile-sidebar-open");
            }
        });
    }

    function closeMobileSidebar() {
        if (wrapper) {
            wrapper.classList.remove("mobile-sidebar-open");
        }
    }

    if (backdrop) {
        backdrop.addEventListener("click", closeMobileSidebar);
    }
    if (closeMobileBtn) {
        closeMobileBtn.addEventListener("click", closeMobileSidebar);
    }

    document.addEventListener("keydown", function (event) {
        if (event.key === "Escape") {
            closeMobileSidebar();
        }
    });

    // 2. Khởi tạo biểu đồ minh họa (nếu trang có tải thư viện Chart.js và có thẻ canvas)
    if (typeof window.Chart !== "undefined") {
        const revenueCanvas = document.getElementById("adminRevenueChart");
        if (revenueCanvas) {
            new window.Chart(revenueCanvas, {
                type: "bar",
                data: {
                    labels: ["T2", "T3", "T4", "T5", "T6", "T7", "CN"],
                    datasets: [{
                        label: "Doanh thu minh họa (nghìn VNĐ)",
                        data: [1450, 1680, 1520, 1950, 2400, 3650, 3820],
                        backgroundColor: "#16A34A",
                        borderRadius: 6,
                        maxBarThickness: 38
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            display: true,
                            position: "bottom"
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }

        const statusCanvas = document.getElementById("adminBookingStatusChart");
        if (statusCanvas) {
            new window.Chart(statusCanvas, {
                type: "doughnut",
                data: {
                    labels: ["Chờ xác nhận", "Đã xác nhận", "Đã hoàn thành", "Đã hủy"],
                    datasets: [{
                        data: [4, 9, 18, 2],
                        backgroundColor: ["#F59E0B", "#2563EB", "#16A34A", "#DC2626"],
                        borderWidth: 2,
                        borderColor: "#FFFFFF"
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    cutout: "64%",
                    plugins: {
                        legend: {
                            position: "bottom"
                        }
                    }
                }
            });
        }
    }
});
