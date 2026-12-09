/**
 * Football Arena (FootballFieldManagement) - Tập tin JavaScript dùng chung (main.js)
 * Xử lý: hiện/ẩn mật khẩu, kiểm tra dữ liệu phía Client cho form xác thực,
 * ngày tối thiểu form đặt sân, và thông báo cho các chức năng chưa triển khai nghiệp vụ.
 * Tuyệt đối không lưu mật khẩu vào LocalStorage/SessionStorage và không giả lập xác thực.
 */
document.addEventListener("DOMContentLoaded", function () {

    // 1. Thiết lập ngày tối thiểu (hôm nay) cho các ô chọn ngày đặt sân
    const today = new Date();
    const yyyy = today.getFullYear();
    const mm = String(today.getMonth() + 1).padStart(2, "0");
    const dd = String(today.getDate()).padStart(2, "0");
    const todayIso = yyyy + "-" + mm + "-" + dd;

    document.querySelectorAll('input[type="date"][data-min-today="true"]').forEach(function (dateInput) {
        dateInput.setAttribute("min", todayIso);
        if (!dateInput.value) {
            dateInput.value = todayIso;
        }
    });

    // 2. Xử lý nút Hiện / Ẩn mật khẩu
    document.querySelectorAll("[data-toggle-password]").forEach(function (toggleBtn) {
        toggleBtn.addEventListener("click", function () {
            const targetSelector = toggleBtn.getAttribute("data-toggle-password");
            if (!targetSelector) {
                return;
            }
            const input = document.querySelector(targetSelector);
            if (!input) {
                return;
            }

            const isPassword = input.getAttribute("type") === "password";
            input.setAttribute("type", isPassword ? "text" : "password");

            const icon = toggleBtn.querySelector("i");
            if (icon) {
                icon.classList.toggle("bi-eye", !isPassword);
                icon.classList.toggle("bi-eye-slash", isPassword);
            }
            toggleBtn.setAttribute("aria-label", isPassword ? "Ẩn mật khẩu" : "Hiện mật khẩu");
        });
    });

    // 3. Kiểm tra hợp lệ phía Client hỗ trợ người dùng trên form thật (Đăng nhập / Đăng ký)
    //    Khi hợp lệ, form được gửi POST trực tiếp lên Servlet để Server kiểm tra toàn diện lần nữa.
    document.querySelectorAll('form[data-client-validate="true"]').forEach(function (form) {
        const passwordInput = form.querySelector("#registerPassword");
        const confirmInput = form.querySelector("#registerConfirmPassword");

        if (confirmInput && passwordInput) {
            confirmInput.addEventListener("input", function () {
                confirmInput.setCustomValidity("");
                confirmInput.classList.remove("is-invalid");
            });
            passwordInput.addEventListener("input", function () {
                confirmInput.setCustomValidity("");
            });
        }

        // Xóa trạng thái is-invalid của Server khi người dùng bắt đầu sửa trường đó
        form.querySelectorAll(".form-control.is-invalid").forEach(function (inputEl) {
            inputEl.addEventListener("input", function () {
                inputEl.classList.remove("is-invalid");
            });
        });

        form.addEventListener("submit", function (event) {
            if (passwordInput && confirmInput) {
                if (confirmInput.value && passwordInput.value !== confirmInput.value) {
                    confirmInput.setCustomValidity("Mật khẩu xác nhận không khớp với mật khẩu đã nhập.");
                } else {
                    confirmInput.setCustomValidity("");
                }
            }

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

    // 4. Kiểm tra form giao diện mẫu chưa triển khai xử lý backend (Tìm sân nhanh, Lọc sân, Liên hệ)
    document.querySelectorAll("form[data-ui-pending-form]").forEach(function (form) {
        form.addEventListener("submit", function (event) {
            event.preventDefault();

            if (!form.checkValidity()) {
                event.stopPropagation();
                form.classList.add("was-validated");
                const firstInvalid = form.querySelector(":invalid");
                if (firstInvalid) {
                    firstInvalid.focus();
                }
                return;
            }

            form.classList.add("was-validated");
            const featureName = form.getAttribute("data-ui-pending-form") || "Chức năng này";
            const feedbackBox = form.querySelector("[data-pending-feedback]");

            if (feedbackBox) {
                feedbackBox.innerHTML = "";
                const alertDiv = document.createElement("div");
                alertDiv.className = "alert alert-info alert-dismissible fade show fa-alert mt-3 mb-0";
                alertDiv.setAttribute("role", "alert");

                const iconEl = document.createElement("i");
                iconEl.className = "bi bi-info-circle-fill me-2";
                alertDiv.appendChild(iconEl);

                const textNode = document.createTextNode(
                    "Thông tin nhập trên giao diện hợp lệ. Chức năng xử lý nghiệp vụ \"" +
                    featureName +
                    "\" sẽ được triển khai ở giai đoạn tiếp theo (hiện chưa gửi hoặc lưu dữ liệu)."
                );
                alertDiv.appendChild(textNode);

                const closeBtn = document.createElement("button");
                closeBtn.type = "button";
                closeBtn.className = "btn-close";
                closeBtn.setAttribute("data-bs-dismiss", "alert");
                closeBtn.setAttribute("aria-label", "Đóng thông báo");
                alertDiv.appendChild(closeBtn);

                feedbackBox.appendChild(alertDiv);
            }
        });
    });

    // 5. Thông báo rõ ràng cho các nút/liên kết thuộc phân hệ sẽ triển khai ở bước sau
    const globalNoticeHost = document.getElementById("globalPendingNoticeHost");
    document.querySelectorAll("[data-pending-feature]").forEach(function (trigger) {
        trigger.addEventListener("click", function (event) {
            event.preventDefault();
            const featureTitle = trigger.getAttribute("data-pending-feature") || "Chức năng";
            showPendingNotice(featureTitle);
        });
    });

    function showPendingNotice(featureTitle) {
        let host = globalNoticeHost;
        if (!host) {
            host = document.createElement("div");
            host.id = "dynamicPendingNoticeHost";
            host.className = "position-fixed bottom-0 end-0 p-3";
            host.style.zIndex = "1080";
            host.style.maxWidth = "420px";
            document.body.appendChild(host);
        }

        host.innerHTML = "";
        const alertEl = document.createElement("div");
        alertEl.className = "alert alert-warning alert-dismissible fade show shadow-sm fa-alert mb-0";
        alertEl.setAttribute("role", "status");

        const icon = document.createElement("i");
        icon.className = "bi bi-cone-striped me-2";
        alertEl.appendChild(icon);

        const msg = document.createTextNode(
            "Chức năng \"" + featureTitle + "\" hiện đang ở giai đoạn giao diện mẫu và sẽ được triển khai nghiệp vụ ở bước tiếp theo."
        );
        alertEl.appendChild(msg);

        const closeBtn = document.createElement("button");
        closeBtn.type = "button";
        closeBtn.className = "btn-close";
        closeBtn.setAttribute("data-bs-dismiss", "alert");
        closeBtn.setAttribute("aria-label", "Đóng thông báo");
        alertEl.appendChild(closeBtn);

        host.appendChild(alertEl);
    }

    // 6. Chuyển đổi xem thử giao diện danh sách có dữ liệu / không có dữ liệu trên trang /fields
    const toggleEmptyBtn = document.getElementById("btnToggleEmptyFieldsState");
    const fieldsGridContainer = document.getElementById("fieldsCardGridContainer");
    const fieldsEmptyContainer = document.getElementById("fieldsEmptyStateContainer");

    if (toggleEmptyBtn && fieldsGridContainer && fieldsEmptyContainer) {
        toggleEmptyBtn.addEventListener("click", function () {
            const isShowingEmpty = !fieldsEmptyContainer.classList.contains("d-none");
            fieldsEmptyContainer.classList.toggle("d-none", isShowingEmpty);
            fieldsGridContainer.classList.toggle("d-none", !isShowingEmpty);
            toggleEmptyBtn.innerHTML = isShowingEmpty
                ? '<i class="bi bi-inbox me-1"></i> Xem thử trạng thái trống'
                : '<i class="bi bi-grid-3x3-gap me-1"></i> Hiển thị lại danh sách sân mẫu';
        });
    }
});
