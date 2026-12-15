# Tài Liệu Chức Năng Quản Lý Sân Bóng (Prompt 07)

## 1. Mô tả chức năng

Chức năng **Quản lý sân bóng** cung cấp luồng quản trị và tra cứu mặt sân đồng bộ trên cả ba phân hệ của hệ thống **Football Arena**:

- **Quản trị viên (`ADMIN`):** Quản lý toàn diện danh sách sân bóng (xem thống kê KPI, tìm kiếm theo mã/tên sân, lọc theo loại sân và trạng thái, phân trang `10` bản ghi/trang, xem chi tiết, thêm mới, chỉnh sửa, tải lên/thay thế hình ảnh lưu bên ngoài WAR, thay đổi trạng thái vận hành và xóa sân chưa phát sinh dữ liệu nghiệp vụ).
- **Nhân viên (`STAFF`):** Tra cứu danh sách sân bóng toàn hệ thống (bao gồm cả sân đang hoạt động, đang bảo trì và ngừng hoạt động), tìm kiếm, lọc, phân trang `10` bản ghi/trang và xem chi tiết phục vụ vận hành ca trực (chỉ đọc, không có quyền thay đổi dữ liệu).
- **Khách hàng (`CUSTOMER`) & Khách chưa đăng nhập (`GUEST`):** Xem tối đa `6` sân bóng nổi bật trên Trang chủ (`/home`), tìm kiếm theo tên sân, lọc theo loại sân đang hoạt động với bố cục thẻ Bootstrap Card (`9` sân/trang) tại `/fields` và xem chi tiết sân công khai tại `/fields/detail?id=...` (chỉ hiển thị sân `ACTIVE` thuộc loại sân `ACTIVE`).

---

## 2. Cấu trúc bảng `football_fields`

Hệ thống kế thừa bảng `football_fields` đã thiết kế ở Prompt 02 và bổ sung migration `database/migrations/20261215_prompt07_football_fields.sql`:

| Tên cột | Kiểu dữ liệu | Ràng buộc / Mặc định | Ý nghĩa |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Khóa chính định danh sân bóng |
| `field_type_id` | `INT` | `NOT NULL`, `FOREIGN KEY -> field_types(id)` (`ON DELETE RESTRICT`) | Loại sân bóng |
| `field_code` | `VARCHAR(30)` | `NOT NULL`, `UNIQUE` (`uk_football_fields_code`) | Mã sân bóng (chuẩn hóa chữ in hoa, 2–20 ký tự) |
| `name` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` (`uk_football_fields_name`) | Tên sân bóng (hỗ trợ tiếng Việt, không trùng) |
| `location` | `VARCHAR(255)` | `DEFAULT NULL` | Vị trí khu vực sân (tùy chọn) |
| `description` | `TEXT` | `DEFAULT NULL` | Mô tả mặt sân (tối đa 2000 ký tự) |
| `image_url` | `VARCHAR(255)` | `DEFAULT NULL` | Tên tệp UUID ảnh tải lên hoặc `NULL` (dùng ảnh mặc định) |
| `base_price` | `DECIMAL(12,2)` | `NOT NULL DEFAULT 0.00`, `CHECK (base_price >= 0)` | Giá cơ bản (sẽ quản lý chi tiết ở Prompt 08) |
| `status` | `ENUM('ACTIVE','MAINTENANCE','INACTIVE')` | `NOT NULL DEFAULT 'ACTIVE'` | Trạng thái vận hành mặt sân |
| `created_at` | `DATETIME` | `NOT NULL DEFAULT CURRENT_TIMESTAMP` | Thời điểm tạo bản ghi |
| `updated_at` | `DATETIME` | `NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Thời điểm cập nhật gần nhất |

**Chỉ mục (Indexes):**
- `uk_football_fields_code (field_code)`
- `uk_football_fields_name (name)`
- `idx_football_fields_type (field_type_id)`
- `idx_football_fields_status (status)`
- `idx_football_fields_type_status (field_type_id, status)`
- `idx_football_fields_name (name)`

---

## 3. Quan hệ giữa sân bóng và loại sân (`field_types`)

- Quan hệ **Nhiều – Một (`N - 1`)**: Mỗi sân bóng (`football_fields.field_type_id`) bắt buộc tham chiếu đến một loại sân hợp lệ (`field_types.id`) với `ON DELETE RESTRICT`.
- **Khi thêm sân mới:** Chỉ cho phép chọn loại sân có trạng thái `ACTIVE`.
- **Khi chỉnh sửa sân:** Không cho phép chuyển sân sang một loại sân đang `INACTIVE`. Nếu sân cũ trước đó đang thuộc một loại sân đã bị chuyển sang `INACTIVE`, hệ thống vẫn cho phép giữ nguyên loại sân hiện tại.
- **Trên giao diện công khai (`/home`, `/fields`, `/fields/detail`):** Truy vấn SQL kiểm tra đồng thời `f.status = 'ACTIVE' AND ft.status = 'ACTIVE'`. Nếu loại sân bị chuyển sang `INACTIVE`, các sân thuộc loại đó tự động ẩn khỏi danh sách công khai mà không bị mất dữ liệu.

---

## 4. Danh sách URL

| URL (theo Context Path) | Phương thức | Đối tượng & Quyền | Chức năng |
| :--- | :---: | :--- | :--- |
| `/admin/fields` | `GET` | `ADMIN` (`FIELD_VIEW`) | Danh sách, thống kê KPI, tìm kiếm, lọc và phân trang sân bóng |
| `/admin/fields?action=detail&id={id}` | `GET` | `ADMIN` (`FIELD_VIEW`) | Xem chi tiết sân bóng (Admin) |
| `/admin/fields?action=create` | `GET` | `ADMIN` (`FIELD_CREATE`) | Biểu mẫu thêm sân bóng mới |
| `/admin/fields?action=edit&id={id}` | `GET` | `ADMIN` (`FIELD_UPDATE`) | Biểu mẫu chỉnh sửa sân bóng |
| `/admin/fields` (`action=create`) | `POST` (Multipart + CSRF) | `ADMIN` (`FIELD_CREATE`) | Lưu sân bóng mới và tải ảnh đại diện |
| `/admin/fields` (`action=update`) | `POST` (Multipart + CSRF) | `ADMIN` (`FIELD_UPDATE`) | Cập nhật thông tin sân và thay thế ảnh |
| `/admin/fields` (`action=update-status`) | `POST` (CSRF) | `ADMIN` (`FIELD_UPDATE`) | Thay đổi trạng thái sân (`ACTIVE` / `MAINTENANCE` / `INACTIVE`) |
| `/admin/fields` (`action=delete`) | `POST` (CSRF) | `ADMIN` (`FIELD_DELETE`) | Xóa vật lý sân chưa phát sinh dữ liệu nghiệp vụ |
| `/staff/fields` | `GET` | `STAFF` (`FIELD_VIEW`) | Danh sách, tìm kiếm, lọc trạng thái sân cho Nhân viên |
| `/staff/fields?action=detail&id={id}` | `GET` | `STAFF` (`FIELD_VIEW`) | Xem chi tiết sân bóng (chỉ đọc) cho Nhân viên |
| `/fields` | `GET` | `GUEST`, `CUSTOMER` | Danh sách sân công khai (`9` sân/trang, tìm kiếm & lọc loại sân) |
| `/fields/detail?id={id}` | `GET` | `GUEST`, `CUSTOMER` | Chi tiết sân công khai (trả `HTTP 404` nếu sân không công khai) |
| `/uploads/fields/{fileName}` | `GET` | Công khai (kiểm tra tên file an toàn) | Phục vụ hình ảnh sân từ thư mục lưu trữ ngoài WAR |

---

## 5. Quy trình thêm, sửa, xóa sân bóng

1. **Thêm sân bóng (`create`):**
   - Kiểm tra quyền `FIELD_CREATE` và CSRF token.
   - Chuẩn hóa mã sân (`trim` + `UPPERCASE`, 2–20 ký tự `[A-Z0-9_-]`), tên sân (2–100 ký tự), mô tả (`<= 2000` ký tự), trạng thái (`ACTIVE`/`MAINTENANCE`/`INACTIVE`).
   - Kiểm tra loại sân tồn tại và đang `ACTIVE`; kiểm tra không trùng mã sân và tên sân.
   - Nếu có tệp ảnh tải lên: kiểm tra dung lượng `<= 5 MB`, phần mở rộng (`.jpg`, `.jpeg`, `.png`, `.webp`) và chữ ký nhị phân thực tế (`JPEG`/`PNG` qua `ImageIO.read`, `WEBP` qua cấu trúc `RIFF/WEBP/VP8*`), lưu tên mới bằng `UUID` vào thư mục ngoài WAR. Nếu không chọn ảnh, dùng ảnh mặc định `/assets/images/fields/default-field.jpg`.
   - Áp dụng mô hình **Post/Redirect/Get (PRG)** kèm thông báo `"Thêm sân bóng thành công."`.
2. **Chỉnh sửa sân bóng (`update`):**
   - Kiểm tra quyền `FIELD_UPDATE`, CSRF token và sự tồn tại của bản ghi.
   - Kiểm tra trùng mã sân và tên sân ngoại trừ chính `id` đang sửa.
   - Nếu chuyển trạng thái sang `MAINTENANCE` hoặc `INACTIVE`, kiểm tra bảng `bookings` + `booking_details` để từ chối nếu còn đơn đặt sân `PENDING`/`CONFIRMED` trong tương lai.
   - Nếu không chọn ảnh mới: giữ nguyên ảnh cũ. Nếu chọn ảnh mới: lưu ảnh mới trước, cập nhật CSDL thành công rồi mới xóa ảnh upload cũ (không bao giờ xóa ảnh mặc định); nếu CSDL lỗi thì tự động dọn ảnh mới vừa lưu.
3. **Xóa sân bóng (`delete`):**
   - Chỉ thực hiện qua `POST` kèm CSRF token và quyền `FIELD_DELETE` thông qua hộp thoại xác nhận Bootstrap Modal.
   - Kiểm tra dữ liệu tham chiếu tại `booking_details`, `booking_slot_locks` và `field_prices`. Nếu đã phát sinh dữ liệu nghiệp vụ, từ chối xóa vật lý với thông báo:
     `"Không thể xóa sân bóng vì sân đã phát sinh dữ liệu nghiệp vụ. Vui lòng chuyển sân sang trạng thái ngừng hoạt động."`
   - Nếu chưa phát sinh dữ liệu nghiệp vụ, xóa bản ghi CSDL và dọn tệp ảnh upload tương ứng.

---

## 6. Quy định trạng thái sân bóng

- **`ACTIVE` (Đang hoạt động):** Hiển thị công khai trên `/home`, `/fields`, `/fields/detail` (khi loại sân cũng `ACTIVE`); sẵn sàng cho nghiệp vụ kiểm tra khung giờ trống và đặt sân.
- **`MAINTENANCE` (Đang bảo trì):** Chỉ hiển thị trong phân hệ `ADMIN` và `STAFF`; ẩn khỏi giao diện khách hàng (truy cập trực tiếp `/fields/detail?id=...` trả `HTTP 404`); không tự động hủy các đơn hiện có.
- **`INACTIVE` (Ngừng hoạt động):** Ẩn khỏi danh sách công khai, không nhận đặt sân mới nhưng bảo toàn toàn bộ lịch sử đặt sân và thanh toán; `ADMIN` có thể kích hoạt lại sang `ACTIVE`.
- Hệ thống **không** dùng trạng thái `BOOKED` cố định trên bảng sân bóng vì tình trạng trống/đã đặt phụ thuộc vào từng ngày và khung giờ.

---

## 7. Hướng dẫn cấu hình thư mục upload hình ảnh

Thư mục lưu trữ ảnh được tách hoàn toàn khỏi thư mục `target/` và thư mục triển khai WAR của Tomcat/Eclipse để không bị mất ảnh khi chạy `mvn clean package` hoặc redeploy WAR.

Thứ tự ưu tiên đọc cấu hình trong `FileUploadUtil.getUploadDirectory()`:
1. Tham số JVM: `-Dapp.upload.fields.dir=D:/FootballFieldManagement/uploads/fields`
2. Biến môi trường hệ điều hành: `APP_FIELD_UPLOAD_DIR`
3. Thuộc tính trong `src/main/resources/database.properties`:
   ```properties
   app.upload.fields.dir=D:/FootballFieldManagement/uploads/fields
   ```
4. Giá trị mặc định khi không khai báo: `D:/FootballFieldManagement/uploads/fields`

---

## 8. Quy định phân quyền

| Vai trò | Quyền trong `PermissionService` | Phạm vi thao tác sân bóng |
| :--- | :--- | :--- |
| `ADMIN` | `FIELD_VIEW`, `FIELD_CREATE`, `FIELD_UPDATE`, `FIELD_DELETE` | Toàn quyền xem, thêm, sửa, xóa, đổi trạng thái và tải ảnh tại `/admin/fields` |
| `STAFF` | `FIELD_VIEW` | Chỉ xem danh sách, lọc và xem chi tiết tại `/staff/fields`; mọi `POST` nhận `HTTP 403` |
| `CUSTOMER` | `FIELD_VIEW` | Xem danh sách & chi tiết sân công khai tại `/fields`, `/fields/detail`; vào `/admin/fields` nhận `HTTP 403` |
| `GUEST` | Không có phiên đăng nhập | Xem `/home`, `/fields`, `/fields/detail`; vào `/admin/fields` hoặc `/staff/fields` chuyển hướng `/login` |

---

## 9. Kết quả kiểm thử (`TC01 – TC35`)

Đã thực thi kiểm thử tích hợp trực tiếp trên **JDK 17 + MariaDB 10.11.16 + Apache Tomcat 9.0.125 + Trình duyệt thực tế**:

| Mã TC | Nội dung kiểm thử | Kết quả |
| :---: | :--- | :---: |
| `TC01` | Admin xem danh sách sân thành công (`/admin/fields`, 4 thẻ KPI + bảng + thumbnail) | **PASS** |
| `TC02` | Thêm sân với dữ liệu hợp lệ (chuẩn hóa mã sân in hoa + thông báo thành công) | **PASS** |
| `TC03` | Thêm sân có mã bị trùng bị từ chối | **PASS** |
| `TC04` | Thêm sân có tên bị trùng bị từ chối | **PASS** |
| `TC05` | Thêm sân thiếu thông tin bắt buộc hiển thị lỗi từng trường | **PASS** |
| `TC06` | Thêm sân với loại sân không tồn tại bị từ chối | **PASS** |
| `TC07` | Thêm sân với loại sân `INACTIVE` bị từ chối | **PASS** |
| `TC08` | Chỉnh sửa thông tin sân thành công | **PASS** |
| `TC09` | Chỉnh sửa sân nhưng giữ nguyên mã và tên hiện tại thành công | **PASS** |
| `TC10` | Chỉnh sửa sân và thay đổi hình ảnh (lưu ảnh mới + tự động xóa ảnh upload cũ) | **PASS** |
| `TC11` | Chỉnh sửa sân nhưng giữ nguyên hình ảnh hiện tại | **PASS** |
| `TC12` | Tải ảnh hợp lệ (`JPG`, `JPEG`, `PNG`, `WEBP`) đổi tên UUID thành công | **PASS** |
| `TC13` | Tải file không phải hình ảnh (`EXE` giả mạo `.jpg`, `SVG`) bị từ chối | **PASS** |
| `TC14` | Tải ảnh vượt quá `5 MB` bị từ chối | **PASS** |
| `TC15` | Xóa sân chưa phát sinh dữ liệu nghiệp vụ thành công | **PASS** |
| `TC16` | Xóa sân đã có dữ liệu đặt sân/bảng giá (`SAN5-01`) bị từ chối đúng thông báo | **PASS** |
| `TC17` | Chuyển sân sang `MAINTENANCE` thành công | **PASS** |
| `TC18` | Chuyển sân sang `INACTIVE` thành công | **PASS** |
| `TC19` | Kích hoạt lại sân bóng sang `ACTIVE` thành công | **PASS** |
| `TC20` | Tìm kiếm theo mã sân (`S001`) | **PASS** |
| `TC21` | Tìm kiếm theo tên sân (`Sân A1`) | **PASS** |
| `TC22` | Lọc theo loại sân | **PASS** |
| `TC23` | Lọc theo trạng thái | **PASS** |
| `TC24` | Kết hợp tìm kiếm từ khóa + loại sân + trạng thái | **PASS** |
| `TC25` | Phân trang `LIMIT`/`OFFSET` hoạt động chính xác (`10`/trang cho Admin/Staff, `9`/trang cho Customer) | **PASS** |
| `TC26` | Staff xem danh sách và chi tiết sân thành công tại `/staff/fields` | **PASS** |
| `TC27` | Staff không có nút thêm/sửa/xóa và gửi `POST /staff/fields` bị từ chối `HTTP 403` | **PASS** |
| `TC28` | Customer đã đăng nhập xem danh sách sân công khai `/fields` thành công | **PASS** |
| `TC29` | Customer/Guest không xem được sân `INACTIVE` (`id=15`) hoặc `MAINTENANCE` (`id=11`) qua URL trực tiếp (`HTTP 404`) | **PASS** |
| `TC30` | Người chưa đăng nhập (`GUEST`) xem được `/home`, `/fields`, `/fields/detail` | **PASS** |
| `TC31` | Customer truy cập `/admin/fields` nhận `HTTP 403` | **PASS** |
| `TC32` | `POST /admin/fields` thiếu CSRF token bị từ chối `HTTP 403` | **PASS** |
| `TC33` | Hình ảnh lưu ngoài WAR vẫn tồn tại nguyên vẹn sau khi chạy `mvn clean package` và redeploy Tomcat | **PASS** |
| `TC34` | Chức năng Quản lý loại sân (`/admin/field-types`) hoạt động ổn định | **PASS** |
| `TC35` | Các chức năng đăng nhập, đăng xuất và phân quyền RBAC hoạt động bình thường | **PASS** |

---

## 10. Các hạn chế còn tồn tại (theo lộ trình đồ án)

- Chưa hiển thị bảng giá thuê theo khung giờ ngày thường / cuối tuần trên trang danh sách và chi tiết sân công khai (sẽ triển khai tại **Prompt 08**).
- Nút **Đặt sân trực tuyến** trên trang chi tiết sân công khai đang ở trạng thái vô hiệu hóa chờ tích hợp chức năng kiểm tra khung giờ trống và đặt sân ở **Prompt 09 – Prompt 10**.
