/**
 * Football Arena - Tập tin JavaScript Nhân viên (staff.js)
 * Xử lý: Thu gọn/mở rộng Sidebar Nhân viên trên Desktop & Mobile,
 * và bộ lọc giao diện nhanh cho danh sách lịch sân minh họa trong ngày.
 */
document.addEventListener("DOMContentLoaded", function () {
    const wrapper = document.getElementById("mgmtWrapper");
    const toggleBtn = document.getElementById("btnToggleSidebar");
    const backdrop = document.getElementById("mgmtSidebarBackdrop");
    const closeMobileBtn = document.getElementById("btnCloseSidebarMobile");

    // 1. Điều khiển Sidebar cho giao diện Staff (không tải trùng admin.js)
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

    // 2. Lọc hiển thị nhanh trên danh sách ca đặt sân minh họa của Nhân viên
    const filterButtons = document.querySelectorAll("[data-staff-slot-filter]");
    const slotItems = document.querySelectorAll("[data-slot-status]");

    if (filterButtons.length > 0 && slotItems.length > 0) {
        filterButtons.forEach(function (btn) {
            btn.addEventListener("click", function () {
                const targetStatus = btn.getAttribute("data-staff-slot-filter");

                filterButtons.forEach(function (b) {
                    b.classList.remove("btn-brand");
                    b.classList.add("btn-outline-secondary");
                });
                btn.classList.remove("btn-outline-secondary");
                btn.classList.add("btn-brand");

                slotItems.forEach(function (item) {
                    const itemStatus = item.getAttribute("data-slot-status");
                    if (targetStatus === "ALL" || itemStatus === targetStatus) {
                        item.classList.remove("d-none");
                    } else {
                        item.classList.add("d-none");
                    }
                });
            });
        });
    }
});
