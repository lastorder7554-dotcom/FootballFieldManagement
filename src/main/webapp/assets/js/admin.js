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

    // 3. Gắn dữ liệu vào Modal xác nhận xóa loại sân bóng
    function populateDeleteFieldTypeModal(triggerBtn) {
        if (!triggerBtn) {
            return;
        }
        const idInput = document.getElementById("deleteFieldTypeId");
        const nameLabel = document.getElementById("deleteFieldTypeName");
        if (idInput) {
            idInput.value = triggerBtn.getAttribute("data-ft-id") || "";
        }
        if (nameLabel) {
            nameLabel.textContent = triggerBtn.getAttribute("data-ft-name") || "";
        }
    }

    document.querySelectorAll('[data-bs-target="#deleteFieldTypeModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateDeleteFieldTypeModal(btn);
        });
    });

    const deleteFieldTypeModal = document.getElementById("deleteFieldTypeModal");
    if (deleteFieldTypeModal) {
        deleteFieldTypeModal.addEventListener("show.bs.modal", function (event) {
            populateDeleteFieldTypeModal(event.relatedTarget);
        });
    }

    // 4. Gắn dữ liệu vào Modal xác nhận thay đổi trạng thái loại sân bóng
    function populateToggleStatusModal(triggerBtn) {
        if (!triggerBtn) {
            return;
        }
        const idInput = document.getElementById("toggleFieldTypeId");
        const nameLabel = document.getElementById("toggleFieldTypeName");
        const targetStatusLabel = document.getElementById("toggleFieldTypeTargetStatus");
        const currentStatus = triggerBtn.getAttribute("data-ft-status") || "ACTIVE";

        if (idInput) {
            idInput.value = triggerBtn.getAttribute("data-ft-id") || "";
        }
        if (nameLabel) {
            nameLabel.textContent = triggerBtn.getAttribute("data-ft-name") || "";
        }
        if (targetStatusLabel) {
            targetStatusLabel.textContent = currentStatus === "ACTIVE"
                ? "Ngừng hoạt động"
                : "Đang hoạt động";
        }
    }

    document.querySelectorAll('[data-bs-target="#toggleStatusModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateToggleStatusModal(btn);
        });
    });

    const toggleStatusModal = document.getElementById("toggleStatusModal");
    if (toggleStatusModal) {
        toggleStatusModal.addEventListener("show.bs.modal", function (event) {
            populateToggleStatusModal(event.relatedTarget);
        });
    }

    // 5. Gắn dữ liệu vào Modal xác nhận xóa sân bóng (Prompt 07)
    function populateDeleteFieldModal(triggerBtn) {
        if (!triggerBtn) {
            return;
        }
        const idInput = document.getElementById("deleteFieldIdInput");
        const nameDisplay = document.getElementById("deleteFieldNameDisplay");
        const code = triggerBtn.getAttribute("data-field-code") || "";
        const name = triggerBtn.getAttribute("data-field-name") || "";
        if (idInput) {
            idInput.value = triggerBtn.getAttribute("data-field-id") || "";
        }
        if (nameDisplay) {
            nameDisplay.textContent = code ? (name + " (" + code + ")") : name;
        }
    }

    document.querySelectorAll('[data-bs-target="#deleteFieldModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateDeleteFieldModal(btn);
        });
    });

    const deleteFieldModal = document.getElementById("deleteFieldModal");
    if (deleteFieldModal) {
        deleteFieldModal.addEventListener("show.bs.modal", function (event) {
            populateDeleteFieldModal(event.relatedTarget);
        });
    }

    // 6. Gắn dữ liệu vào Modal thay đổi trạng thái sân bóng (Prompt 07)
    function populateUpdateFieldStatusModal(triggerBtn) {
        if (!triggerBtn) {
            return;
        }
        const idInput = document.getElementById("statusFieldIdInput");
        const nameDisplay = document.getElementById("statusFieldNameDisplay");
        const statusSelect = document.getElementById("statusFieldSelect");
        const code = triggerBtn.getAttribute("data-field-code") || "";
        const name = triggerBtn.getAttribute("data-field-name") || "";
        const currentStatus = triggerBtn.getAttribute("data-field-status") || "ACTIVE";

        if (idInput) {
            idInput.value = triggerBtn.getAttribute("data-field-id") || "";
        }
        if (nameDisplay) {
            nameDisplay.textContent = code ? (name + " (" + code + ")") : name;
        }
        if (statusSelect) {
            statusSelect.value = currentStatus;
        }
    }

    document.querySelectorAll('[data-bs-target="#updateFieldStatusModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateUpdateFieldStatusModal(btn);
        });
    });

    const updateFieldStatusModal = document.getElementById("updateFieldStatusModal");
    if (updateFieldStatusModal) {
        updateFieldStatusModal.addEventListener("show.bs.modal", function (event) {
            populateUpdateFieldStatusModal(event.relatedTarget);
        });
    }

    // 7. Xem trước hình ảnh sân bóng và kiểm tra nhanh định dạng / dung lượng 5 MB phía Client
    const fieldImageInput = document.getElementById("fieldImageInput");
    const fieldImagePreview = document.getElementById("fieldImagePreview");
    const fieldImageFeedback = document.getElementById("fieldImageClientFeedback");
    if (fieldImageInput && fieldImagePreview) {
        const defaultSrc = fieldImagePreview.getAttribute("data-default-src") || fieldImagePreview.src;
        const maxBytes = 5 * 1024 * 1024;
        const allowedExtPattern = /\.(jpg|jpeg|png|webp)$/i;
        let currentObjectUrl = null;

        fieldImageInput.addEventListener("change", function () {
            if (currentObjectUrl) {
                URL.revokeObjectURL(currentObjectUrl);
                currentObjectUrl = null;
            }
            fieldImageInput.setCustomValidity("");
            fieldImageInput.classList.remove("is-invalid");

            const file = fieldImageInput.files && fieldImageInput.files[0];
            if (!file) {
                fieldImagePreview.src = defaultSrc;
                return;
            }

            if (!allowedExtPattern.test(file.name)) {
                const msg = "Chỉ chấp nhận tệp hình ảnh định dạng JPG, JPEG, PNG hoặc WEBP.";
                fieldImageInput.setCustomValidity(msg);
                fieldImageInput.classList.add("is-invalid");
                if (fieldImageFeedback) {
                    fieldImageFeedback.textContent = msg;
                }
                fieldImagePreview.src = defaultSrc;
                return;
            }

            if (file.size > maxBytes) {
                const msg = "Dung lượng hình ảnh không được vượt quá 5 MB.";
                fieldImageInput.setCustomValidity(msg);
                fieldImageInput.classList.add("is-invalid");
                if (fieldImageFeedback) {
                    fieldImageFeedback.textContent = msg;
                }
                fieldImagePreview.src = defaultSrc;
                return;
            }

            currentObjectUrl = URL.createObjectURL(file);
            fieldImagePreview.src = currentObjectUrl;
        });
    }

    // 8. Gắn dữ liệu Modal Quản lý khung giờ (/admin/time-slots - Prompt 08)
    function populateDeleteTimeSlotModal(btn) {
        if (!btn) {
            return;
        }
        const idInput = document.getElementById("deleteTimeSlotIdInput");
        const nameEl = document.getElementById("deleteTimeSlotNameDisplay");
        if (idInput) {
            idInput.value = btn.getAttribute("data-ts-id") || "";
        }
        if (nameEl) {
            nameEl.textContent = btn.getAttribute("data-ts-name") || "";
        }
    }

    document.querySelectorAll('[data-bs-target="#deleteTimeSlotModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateDeleteTimeSlotModal(btn);
        });
    });

    const deleteTimeSlotModal = document.getElementById("deleteTimeSlotModal");
    if (deleteTimeSlotModal) {
        deleteTimeSlotModal.addEventListener("show.bs.modal", function (event) {
            populateDeleteTimeSlotModal(event.relatedTarget);
        });
    }

    function populateToggleTimeSlotModal(btn) {
        if (!btn) {
            return;
        }
        const idInput = document.getElementById("toggleTimeSlotIdInput");
        const nameEl = document.getElementById("toggleTimeSlotNameDisplay");
        const targetEl = document.getElementById("toggleTimeSlotTargetDisplay");
        const current = btn.getAttribute("data-ts-status") || "ACTIVE";
        if (idInput) {
            idInput.value = btn.getAttribute("data-ts-id") || "";
        }
        if (nameEl) {
            nameEl.textContent = btn.getAttribute("data-ts-name") || "";
        }
        if (targetEl) {
            targetEl.textContent = current === "ACTIVE" ? "Ngừng sử dụng" : "Đang sử dụng";
        }
    }

    document.querySelectorAll('[data-bs-target="#toggleTimeSlotStatusModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateToggleTimeSlotModal(btn);
        });
    });

    const toggleTimeSlotStatusModal = document.getElementById("toggleTimeSlotStatusModal");
    if (toggleTimeSlotStatusModal) {
        toggleTimeSlotStatusModal.addEventListener("show.bs.modal", function (event) {
            populateToggleTimeSlotModal(event.relatedTarget);
        });
    }

    // 9. Gắn dữ liệu Modal Quản lý bảng giá (/admin/pricing - Prompt 08)
    function populateDeletePricingModal(btn) {
        if (!btn) {
            return;
        }
        const idInput = document.getElementById("deletePricingIdInput");
        const labelEl = document.getElementById("deletePricingLabelDisplay");
        if (idInput) {
            idInput.value = btn.getAttribute("data-pr-id") || "";
        }
        if (labelEl) {
            labelEl.textContent = btn.getAttribute("data-pr-label") || "";
        }
    }

    document.querySelectorAll('[data-bs-target="#deletePricingModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateDeletePricingModal(btn);
        });
    });

    const deletePricingModal = document.getElementById("deletePricingModal");
    if (deletePricingModal) {
        deletePricingModal.addEventListener("show.bs.modal", function (event) {
            populateDeletePricingModal(event.relatedTarget);
        });
    }

    function populateTogglePricingModal(btn) {
        if (!btn) {
            return;
        }
        const idInput = document.getElementById("togglePricingIdInput");
        const labelEl = document.getElementById("togglePricingLabelDisplay");
        const targetEl = document.getElementById("togglePricingTargetDisplay");
        const current = btn.getAttribute("data-pr-status") || "ACTIVE";
        if (idInput) {
            idInput.value = btn.getAttribute("data-pr-id") || "";
        }
        if (labelEl) {
            labelEl.textContent = btn.getAttribute("data-pr-label") || "";
        }
        if (targetEl) {
            targetEl.textContent = current === "ACTIVE" ? "Ngừng áp dụng" : "Đang áp dụng";
        }
    }

    document.querySelectorAll('[data-bs-target="#togglePricingStatusModal"]').forEach(function (btn) {
        btn.addEventListener("click", function () {
            populateTogglePricingModal(btn);
        });
    });

    const togglePricingStatusModal = document.getElementById("togglePricingStatusModal");
    if (togglePricingStatusModal) {
        togglePricingStatusModal.addEventListener("show.bs.modal", function (event) {
            populateTogglePricingModal(event.relatedTarget);
        });
    }

    // 10. Hỗ trợ kiểm tra biểu mẫu phía Client cho các trang quản trị (Server luôn kiểm tra lại)
    document.querySelectorAll('form[data-admin-validate="true"]').forEach(function (form) {
        form.querySelectorAll(".form-control.is-invalid, .form-select.is-invalid").forEach(function (fieldEl) {
            fieldEl.addEventListener("input", function () {
                fieldEl.classList.remove("is-invalid");
            });
            fieldEl.addEventListener("change", function () {
                fieldEl.classList.remove("is-invalid");
            });
        });

        form.addEventListener("submit", function (event) {
            if (!form.checkValidity()) {
                event.preventDefault();
                event.stopPropagation();
                form.classList.add("was-validated");
                const firstInvalid = form.querySelector(":invalid");
                if (firstInvalid) {
                    firstInvalid.focus();
                }
            }
        });
    });
});
