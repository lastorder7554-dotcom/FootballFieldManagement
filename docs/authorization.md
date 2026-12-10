# Phân Quyền Người Dùng (RBAC) – Football Arena

Tài liệu này mô tả chi tiết kiến trúc phân quyền theo vai trò (**Role-Based Access Control – RBAC**) được triển khai tại **Prompt 05** của dự án `FootballFieldManagement`.

---

## 1. Mô tả các vai trò người dùng

Hệ thống định nghĩa **3 vai trò cố định** trong bảng `roles` (`RoleConstants`) và **1 trạng thái khách vãng lai** (`GUEST` – không lưu trong CSDL):

1. **`ADMIN` (Quản trị viên):**
   - Toàn quyền quản trị hệ thống, truy cập phân vùng `/admin/*`.
   - Quản lý loại sân, sân bóng, khung giờ, giá thuê, đơn đặt sân, khách hàng, tài khoản/nhân viên, trạng thái tài khoản, thanh toán, báo cáo doanh thu, thông tin cá nhân và đổi mật khẩu.
2. **`STAFF` (Nhân viên):**
   - Truy cập phân vùng `/staff/*` để vận hành ca trực tại sân.
   - Được phép xem sân bóng, khung giờ, giá thuê; kiểm tra sân trống; tạo/xem/xác nhận/cập nhật/hủy đơn đặt sân theo quy định; tra cứu & cập nhật thông tin khách hàng; xử lý thanh toán; quản lý hồ sơ cá nhân & đổi mật khẩu.
   - **Không có quyền:** Thêm/sửa/xóa sân bóng, quản lý loại sân, thay đổi bảng giá, quản lý tài khoản nhân viên, gán vai trò, xem báo cáo doanh thu tổng hợp hoặc truy cập `/admin/*`.
3. **`CUSTOMER` (Khách hàng):**
   - Sử dụng giao diện khách hàng và khu vực cá nhân `/customer/*`.
   - Xem/tìm kiếm sân, kiểm tra sân trống, đặt sân, xem và hủy đơn đặt sân **của chính mình** theo quy định, xem thanh toán đơn của chính mình, cập nhật hồ sơ cá nhân và đổi mật khẩu.
   - **Không có quyền:** Truy cập `/admin/*` hoặc `/staff/*`, xem đơn của khách hàng khác, tự xác nhận đơn hoặc tự cập nhật thanh toán/giá thuê/vai trò.
4. **`GUEST` (Khách chưa đăng nhập):**
   - Được xem trang chủ (`/home`), danh sách sân (`/fields`), liên hệ (`/contact`), đăng nhập (`/login`) và đăng ký tài khoản `CUSTOMER` (`/register`).
   - Khi truy cập các đường dẫn đặt sân hoặc tài khoản được bảo vệ, hệ thống tự động yêu cầu đăng nhập.

---

## 2. Danh sách 36 quyền nghiệp vụ & Ma trận phân quyền

Toàn bộ quyền được khai báo tập trung tại `com.football.constant.PermissionConstants` và ánh xạ bất biến trong `com.football.service.PermissionService`:

| Nhóm nghiệp vụ | Mã quyền (`PermissionConstants`) | `ADMIN` (36) | `STAFF` (15) | `CUSTOMER` (10) | `GUEST` (0) |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **Loại sân** | `FIELD_TYPE_VIEW` | ✅ | ❌ | ❌ | ❌ |
| | `FIELD_TYPE_CREATE` | ✅ | ❌ | ❌ | ❌ |
| | `FIELD_TYPE_UPDATE` | ✅ | ❌ | ❌ | ❌ |
| | `FIELD_TYPE_DELETE` | ✅ | ❌ | ❌ | ❌ |
| **Sân bóng** | `FIELD_VIEW` | ✅ | ✅ | ✅ | *(Xem công khai)* |
| | `FIELD_CREATE` | ✅ | ❌ | ❌ | ❌ |
| | `FIELD_UPDATE` | ✅ | ❌ | ❌ | ❌ |
| | `FIELD_DELETE` | ✅ | ❌ | ❌ | ❌ |
| **Khung giờ** | `TIME_SLOT_VIEW` | ✅ | ✅ | ✅ | *(Xem công khai)* |
| | `TIME_SLOT_CREATE` | ✅ | ❌ | ❌ | ❌ |
| | `TIME_SLOT_UPDATE` | ✅ | ❌ | ❌ | ❌ |
| | `TIME_SLOT_DELETE` | ✅ | ❌ | ❌ | ❌ |
| **Giá thuê** | `PRICE_VIEW` | ✅ | ✅ | ✅ | *(Xem công khai)* |
| | `PRICE_MANAGE` | ✅ | ❌ | ❌ | ❌ |
| **Đặt sân** | `BOOKING_CREATE` | ✅ | ✅ | ✅ | ❌ |
| | `BOOKING_VIEW_ALL` | ✅ | ✅ | ❌ | ❌ |
| | `BOOKING_VIEW_OWN` | ✅ | ❌ | ✅ | ❌ |
| | `BOOKING_CONFIRM` | ✅ | ✅ | ❌ | ❌ |
| | `BOOKING_CANCEL_ALL` | ✅ | ✅ | ❌ | ❌ |
| | `BOOKING_CANCEL_OWN` | ✅ | ❌ | ✅ | ❌ |
| | `BOOKING_UPDATE_STATUS` | ✅ | ✅ | ❌ | ❌ |
| **Khách hàng** | `CUSTOMER_VIEW` | ✅ | ✅ | ❌ | ❌ |
| | `CUSTOMER_UPDATE` | ✅ | ✅ | ❌ | ❌ |
| **Tài khoản** | `USER_VIEW` | ✅ | ❌ | ❌ | ❌ |
| | `USER_CREATE` | ✅ | ❌ | ❌ | ❌ |
| | `USER_UPDATE` | ✅ | ❌ | ❌ | ❌ |
| | `USER_CHANGE_STATUS` | ✅ | ❌ | ❌ | ❌ |
| | `USER_ASSIGN_ROLE` | ✅ | ❌ | ❌ | ❌ |
| **Thanh toán** | `PAYMENT_VIEW_ALL` | ✅ | ✅ | ❌ | ❌ |
| | `PAYMENT_VIEW_OWN` | ✅ | ❌ | ✅ | ❌ |
| | `PAYMENT_PROCESS` | ✅ | ✅ | ❌ | ❌ |
| **Thống kê** | `REPORT_VIEW` | ✅ | ❌ | ❌ | ❌ |
| | `REVENUE_VIEW` | ✅ | ❌ | ❌ | ❌ |
| **Cá nhân** | `PROFILE_VIEW` | ✅ | ✅ | ✅ | ❌ |
| | `PROFILE_UPDATE` | ✅ | ✅ | ✅ | ❌ |
| | `PASSWORD_CHANGE` | ✅ | ✅ | ✅ | ❌ |

---

## 3. Cấu trúc Filter và Quy trình kiểm tra quyền hai lớp

Thứ tự Filter được cấu hình tường minh trong `src/main/webapp/WEB-INF/web.xml` (không dùng `@WebFilter` để tránh trùng lặp hoặc sai thứ tự):

1. **`EncodingFilter` (`/*`):** Thiết lập UTF-8 cho request và response động (không ghi đè MIME type của `/assets/*`).
2. **`AuthenticationFilter` (`/admin/*`, `/staff/*`, `/customer/*`, `/booking/*`, `/profile/*`, `/change-password`):**
   - Gắn `Cache-Control: no-store` chống lưu cache trình duyệt.
   - Kiểm tra `sessionScope.authUser`; nếu chưa đăng nhập → chuyển hướng an toàn về `/login`.
   - Đối chiếu trực tiếp với MariaDB (`AuthService.verifyActiveSessionUser`):
     - Nếu tài khoản không tồn tại, bị chuyển sang `LOCKED`/`INACTIVE` hoặc có vai trò không hợp lệ → hủy `HttpSession` ngay lập tức và chuyển về `/login`.
     - Nếu hợp lệ → **cập nhật lại `AuthUser` với vai trò mới nhất từ CSDL vào Session** để không bao giờ giữ lại quyền cũ khi vai trò bị thay đổi.
3. **`AuthorizationFilter` (cùng tập URL bảo vệ, áp dụng cho cả `GET`, `POST`...):**
   - Đối chiếu đường dẫn đã chuẩn hóa với `SecurityConfig.isAuthorizedForPath(path, roleCode)`:
     - `/admin`, `/admin/*` → chỉ `ADMIN`.
     - `/staff`, `/staff/*` → chỉ `STAFF` (`ADMIN` hoặc `CUSTOMER` đi vào vùng riêng của Staff cũng nhận `403`).
     - `/customer`, `/customer/*` → chỉ `CUSTOMER`.
     - `/booking`, `/booking/*` → tài khoản đã đăng nhập có quyền `BOOKING_CREATE`.
     - `/profile`, `/profile/*` → có quyền `PROFILE_VIEW`; `/change-password` → có quyền `PASSWORD_CHANGE`.
   - Nếu đã đăng nhập nhưng không đủ quyền → trả mã **HTTP 403** (`WEB-INF/views/error/403.jsp`), không chuyển hướng ngược về `/login`.
4. **Kiểm tra quyền chi tiết tại Servlet / Service (`PermissionUtil` & `PermissionService`):**
   - Việc phân vùng tiền tố URL tại Filter chỉ là vòng bảo vệ đầu tiên; từng Servlet/Service nghiệp vụ bắt buộc kiểm tra thêm quyền cụ thể.

---

## 4. Quy định kiểm tra quyền sở hữu dữ liệu (Resource Ownership)

Đối với các thao tác cá nhân của khách hàng (`BOOKING_VIEW_OWN`, `BOOKING_CANCEL_OWN`, `PAYMENT_VIEW_OWN`, `PROFILE_UPDATE`):

- **Nguyên tắc bắt buộc:** Chủ sở hữu tài nguyên (`customer_id` của đơn đặt sân hoặc `id` của hồ sơ) **phải được đọc từ bản ghi thực tế trong cơ sở dữ liệu**, tuyệt đối không tin tưởng tham số `userId` / `customerId` gửi từ form hoặc query string của Client.
- Sử dụng các phương thức có sẵn trong `PermissionUtil`:
  - `PermissionUtil.isResourceOwner(request, ownerIdFromDb)`
  - `PermissionUtil.canViewBooking(request, booking.getCustomerId())`
  - `PermissionUtil.canCancelBooking(request, booking.getCustomerId())`
  - `PermissionUtil.canUpdateOwnProfile(request, userFromDb.getId())`

---

## 5. Hướng dẫn tích hợp `PermissionUtil` vào các Servlet mới

Ví dụ chuẩn khi xây dựng các Servlet nghiệp vụ ở những bước tiếp theo:

```java
// Ví dụ 1: Trong Servlet thêm sân bóng mới (/admin/fields/create)
if (!PermissionUtil.hasPermission(request, PermissionConstants.FIELD_CREATE)) {
    response.sendError(HttpServletResponse.SC_FORBIDDEN);
    return;
}

// Ví dụ 2: Trong Servlet xem chi tiết đơn đặt sân
Booking booking = bookingDAO.findById(bookingId);
if (booking == null) {
    response.sendError(HttpServletResponse.SC_NOT_FOUND);
    return;
}
if (!PermissionUtil.canViewBooking(request, booking.getCustomerId())) {
    response.sendError(HttpServletResponse.SC_FORBIDDEN);
    return;
}
```

---

## 6. Kết quả kiểm thử (TC01 – TC20)

Toàn bộ 20 trường hợp kiểm thử của **Prompt 05** đã được thực thi trên JDK 17, Apache Tomcat 9.0.125 và MariaDB 10.11.16:

| Mã TC | Nội dung kiểm thử | Hình thức | Kết quả |
| :---: | :--- | :--- | :---: |
| **TC01** | Admin đăng nhập và truy cập `/admin/dashboard` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC02** | Staff đăng nhập và truy cập `/staff/dashboard` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC03** | Customer đăng nhập và truy cập `/home` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC04** | Chưa đăng nhập truy cập `/admin/dashboard` → chuyển `/login` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC05** | Chưa đăng nhập truy cập `/staff/dashboard` → chuyển `/login` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC06** | Staff truy cập `/admin/dashboard` → nhận HTTP `403` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC07** | Customer truy cập `/admin/dashboard` → nhận HTTP `403` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC08** | Customer truy cập `/staff/dashboard` → nhận HTTP `403` | Trình duyệt + Tomcat 9 | **PASS** |
| **TC09** | Admin truy cập `/staff/dashboard` → nhận HTTP `403` theo phân vùng URL | Trình duyệt + Tomcat 9 | **PASS** |
| **TC10** | Đã đăng xuất không thể truy cập lại dashboard | Trình duyệt + Tomcat 9 | **PASS** |
| **TC11** | Tài khoản bị chuyển sang `LOCKED` bị hủy phiên ngay lập tức | Trình duyệt + MariaDB | **PASS** |
| **TC12** | Vai trò đổi trong CSDL (`STAFF` → `CUSTOMER`) mất quyền cũ ngay (HTTP `403`) | Trình duyệt + MariaDB | **PASS** |
| **TC13** | Người chưa đăng nhập xem trang chủ bình thường | Trình duyệt + Tomcat 9 | **PASS** |
| **TC14** | Tài nguyên CSS, JavaScript và ảnh SVG tải bình thường (0 lỗi Console) | Trình duyệt + Tomcat 9 | **PASS** |
| **TC15** | Truy cập URL không tồn tại trả HTTP `404` tùy chỉnh tiếng Việt | Trình duyệt + Tomcat 9 | **PASS** |
| **TC16** | Menu Admin hiển thị đủ 13 chức năng đúng quyền | Trình duyệt + Tomcat 9 | **PASS** |
| **TC17** | Menu Staff ẩn hoàn toàn các mục quản trị riêng của Admin | Trình duyệt + Tomcat 9 | **PASS** |
| **TC18** | Menu Customer không hiển thị chức năng quản trị Admin/Staff | Trình duyệt + Tomcat 9 | **PASS** |
| **TC19** | `PermissionService` từ chối vai trò/quyền lạ & tập quyền bất biến | Kiểm thử đơn vị Java 17 | **PASS** |
| **TC20** | Ma trận 36 quyền, kiểm tra sở hữu & phân vùng URL khớp đặc tả | Kiểm thử đơn vị Java 17 | **PASS** |

---

## 7. Các hạn chế hiện tại (Theo đúng phạm vi Prompt 05)

- Các endpoint nghiệp vụ cụ thể cho quản lý loại sân, sân bóng, khung giờ, giá thuê, đặt sân (`/booking/*`, `/customer/*`), thanh toán và hồ sơ cá nhân (`/profile`, `/change-password`) chưa triển khai Servlet xử lý CRUD trong Prompt 05; do đó việc kiểm thử đối với các quyền nghiệp vụ tương lai hiện được kiểm chứng ở tầng `PermissionService`, `PermissionUtil` và `AuthorizationFilter`.
