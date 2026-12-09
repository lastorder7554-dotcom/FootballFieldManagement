# Luồng xác thực – Football Arena

## 1. Thành phần

| Lớp | Vai trò |
| :--- | :--- |
| `LoginServlet`, `RegisterServlet`, `LogoutServlet` | Nhận request, kiểm tra CSRF, gọi `AuthService`, điều hướng |
| `AuthService` | Nghiệp vụ đăng ký / đăng nhập, giới hạn đăng nhập sai |
| `UserDAO`, `RoleDAO` | Truy vấn JDBC (`PreparedStatement`) bảng `users`, `roles` |
| `PasswordUtil` | BCrypt (cost 12), kiểm tra giới hạn 72 byte UTF-8 |
| `ValidationUtil` | Chuẩn hóa và kiểm tra dữ liệu phía Server |
| `SessionUtil`, `CsrfUtil`, `FlashMessageUtil` | Phiên đăng nhập, CSRF token, thông báo một lần |
| `EncodingFilter`, `AuthenticationFilter`, `AuthorizationFilter` | UTF-8, xác thực, phân quyền cơ bản |

## 2. Đăng ký

1. `GET /register` tạo CSRF token và hiển thị form.
2. `POST /register`: kiểm tra CSRF (sai → 403) → chuẩn hóa → kiểm tra họ tên, username (4–30 ký tự `A-Za-z0-9_`), email, số điện thoại VN, mật khẩu (≥ 8 ký tự, ≤ 72 byte, khác username), xác nhận mật khẩu.
3. Kiểm tra trùng username/email (không phân biệt hoa thường); lỗi trùng đồng thời từ ràng buộc `UNIQUE` (mã 1062) cũng được chuyển thành lỗi từng trường.
4. Băm BCrypt, `INSERT ... SELECT` lấy `role_id` từ `roles` có `code = 'CUSTOMER'` ngay trong SQL; mọi tham số `role`, `role_id`, `status` do client gửi đều bị bỏ qua.
5. Thành công: flash message và chuyển tới `/login` (không tự đăng nhập). Thất bại: hiển thị lỗi theo trường, giữ lại dữ liệu không nhạy cảm, không giữ mật khẩu.

## 3. Đăng nhập

1. `POST /login` kiểm tra CSRF, gọi `AuthService.login`.
2. Tìm tài khoản kèm vai trò (JOIN `roles`), xác minh BCrypt. Sai tên hoặc sai mật khẩu → cùng một thông báo: "Tên đăng nhập hoặc mật khẩu không chính xác." (username không tồn tại vẫn chạy một lần BCrypt giả để hạn chế dò tài khoản theo thời gian).
3. Chỉ sau khi mật khẩu đúng mới kiểm tra trạng thái: `LOCKED` / `INACTIVE` bị từ chối kèm thông báo riêng.
4. Thành công: `SessionUtil.login` đổi Session ID, đặt timeout 30 phút, lưu `AuthUser`, xoay CSRF token; chuyển hướng theo vai trò bằng `sendRedirect` (đích cố định phía Server, không nhận URL từ người dùng).
5. Giới hạn đăng nhập sai: 6 lần trong 5 phút theo cặp IP + username → tạm chặn 1 phút (lưu trong bộ nhớ, không khóa tài khoản trong CSDL; mất khi khởi động lại Tomcat).

## 4. Bảo vệ khu vực quản trị

`AuthenticationFilter` (áp dụng `/admin/*`, `/staff/*`, `/customer/*`): chưa đăng nhập → `/login`; có phiên nhưng tài khoản bị khóa/ngừng/xóa → hủy phiên và về `/login`; đồng thời làm mới thông tin vai trò từ CSDL. `AuthorizationFilter` chạy sau: sai vai trò → HTTP 403 (`error/403.jsp`). Servlet dashboard kiểm tra lại vai trò một lần nữa.

## 5. Đăng xuất

Chỉ `POST /logout` kèm CSRF token hợp lệ mới hủy phiên (`invalidate`) rồi chuyển tới `/login?logout=1`. `GET /logout` không đăng xuất.

## 6. Cấu hình liên quan

- `web.xml`: thứ tự filter, `session-timeout` 30, cookie `HttpOnly`, tracking mode `COOKIE`. Khi triển khai HTTPS nên thêm `<secure>true</secure>` vào `cookie-config` (không bật trên localhost HTTP vì phiên sẽ không hoạt động).
- Trang `/database-test` mặc định tắt: đặt `app.db.test.enabled=true` trong `database.properties` khi phát triển.

## 7. Hạn chế đã biết

- Bộ đếm đăng nhập sai nằm trong bộ nhớ một tiến trình Tomcat.
- Kiểm tra `/customer/*` hiện chưa có trang thực; khu vực này sẽ dùng khi triển khai chức năng khách hàng.
- Ma trận phân quyền đầy đủ thuộc Prompt 05.
