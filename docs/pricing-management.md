# Tài Liệu Quản Lý Khung Giờ Và Giá Thuê Sân Bóng (Prompt 08)

## 1. Mô tả chức năng

Mô-đun **Quản lý khung giờ và giá thuê sân bóng** xây dựng danh mục ca hoạt động trong ngày và bảng giá thuê chuẩn theo từng loại sân bóng:

- **Quản lý khung giờ (`/admin/time-slots` – chỉ `ADMIN`):**
  - Hiển thị danh sách khung giờ sắp xếp theo giờ bắt đầu tăng dần (`start_time ASC`), thời lượng tính tự động theo phút, tìm kiếm, lọc trạng thái và phân trang `10` bản ghi/trang.
  - Thêm mới, chỉnh sửa, đổi trạng thái (`ACTIVE` / `INACTIVE`) và xóa khung giờ chưa phát sinh dữ liệu nghiệp vụ.
  - Kiểm tra chặt chẽ `start_time < end_time` trong cùng một ngày, chống trùng lặp và chống chồng lấn khoảng thời gian (`existing.start_time < newEndTime AND existing.end_time > newStartTime`).
  - Khóa chỉnh sửa mốc thời gian đối với các khung giờ đã phát sinh đơn đặt sân nhằm bảo toàn lịch sử đặt sân.
- **Quản lý bảng giá thuê sân (`/admin/pricing` – chỉ `ADMIN`):**
  - Quản lý cấu hình đơn giá thuê (`BigDecimal`, `> 0 VNĐ`) cho từng tổ hợp `(Loại sân, Khung giờ, Loại ngày WEEKDAY/WEEKEND)`.
  - Hỗ trợ tìm kiếm, lọc kết hợp theo Loại sân, Khung giờ, Loại ngày, Trạng thái, phân trang `10` bản ghi/trang, định dạng tiền Việt Nam (`250.000 đ`).
  - Cung cấp các phương thức nghiệp vụ dùng chung trong `PricingService` cho **Prompt 09 – Prompt 10**: xác định loại ngày từ `LocalDate`, tra cứu đơn giá hợp lệ đang hoạt động và tính tổng tiền nhiều khung giờ bằng `BigDecimal`.
- **Tích hợp giao diện Khách hàng & Nhân viên:**
  - Hiển thị giá tham khảo thực tế từ CSDL (`"Từ 150.000 đ/giờ"`, hoặc `"Chưa cập nhật giá"` nếu chưa có bảng giá hoạt động) trên Trang chủ (`/home`) và Danh sách sân (`/fields`).
  - Hiển thị bảng giá chi tiết theo **Ngày thường (Thứ 2 – Thứ 6)** và **Cuối tuần (Thứ 7 & Chủ Nhật)** trên trang Chi tiết sân công khai (`/fields/detail?id=...`) và trang Chi tiết sân chế độ chỉ đọc của Nhân viên (`/staff/fields?action=detail&id=...`).

---

## 2. Thiết kế cơ sở dữ liệu & Migration SQL

### 2.1. Bảng `time_slots`
- Các cột: `id`, `name`, `start_time` (`TIME`), `end_time` (`TIME`), `status` (`ENUM('ACTIVE','INACTIVE')`), `created_at`, `updated_at`.
- Ràng buộc: `uk_time_slots_range UNIQUE (start_time, end_time)`, `chk_time_slots_valid_range CHECK (end_time > start_time)`.
- Dữ liệu mẫu: 16 khung giờ 60 phút liên tiếp từ `06:00 – 07:00` đến `21:00 – 22:00`.

### 2.2. Bảng `pricing_rules`
- Các cột:
  - `id`: `INT AUTO_INCREMENT PRIMARY KEY`
  - `field_type_id`: `INT NOT NULL` (`FOREIGN KEY -> field_types(id) ON DELETE RESTRICT`)
  - `time_slot_id`: `INT NOT NULL` (`FOREIGN KEY -> time_slots(id) ON DELETE RESTRICT`)
  - `day_type`: `ENUM('WEEKDAY', 'WEEKEND') NOT NULL`
  - `price`: `DECIMAL(12,2) NOT NULL` (`CHECK (price > 0)`)
  - `status`: `ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE'`
  - `created_at`, `updated_at`: `DATETIME`
- Ràng buộc duy nhất: `uk_pricing_rules_combo UNIQUE (field_type_id, time_slot_id, day_type)`.
- Dữ liệu mẫu (96 cấu hình giá = 3 loại sân × 16 khung giờ × 2 loại ngày; giờ cao điểm `17:00 – 21:00`):
  - **Sân 5 người:** Ngày thường `150.000 đ` (cao điểm `250.000 đ`) | Cuối tuần `200.000 đ` (cao điểm `300.000 đ`).
  - **Sân 7 người:** Ngày thường `300.000 đ` (cao điểm `450.000 đ`) | Cuối tuần `350.000 đ` (cao điểm `500.000 đ`).
  - **Sân 11 người:** Ngày thường `500.000 đ` (cao điểm `700.000 đ`) | Cuối tuần `600.000 đ` (cao điểm `800.000 đ`).

### 2.3. Hướng dẫn thực thi Migration SQL khi bật XAMPP MariaDB
Tập tin migration an toàn (không xóa bảng hoặc dữ liệu cũ, chạy lại nhiều lần không trùng lặp):
`database/migrations/20261223_prompt08_time_slots_and_pricing_rules.sql`

- **Cách 1 (Dòng lệnh PowerShell sau khi bật MySQL trên XAMPP):**
  ```powershell
  cmd /c ""C:\xampp\mysql\bin\mariadb.exe" -h 127.0.0.1 -P 3306 -u root --default-character-set=utf8mb4 < "D:\JavaWorkspace\FootballFieldManagement\database\migrations\20261223_prompt08_time_slots_and_pricing_rules.sql""
  ```
- **Cách 2 (Nhập qua phpMyAdmin):**
  1. Mở `http://localhost/phpmyadmin` -> chọn cơ sở dữ liệu `quan_ly_san_bong`.
  2. Chọn tab **Import** -> **Choose File** -> chọn `database/migrations/20261223_prompt08_time_slots_and_pricing_rules.sql` (UTF-8) -> nhấn **Import / Go**.

---

## 3. Danh sách URL & Phân quyền RBAC

| URL (theo Context Path) | Phương thức | Quyền RBAC yêu cầu | Mô tả |
| :--- | :---: | :--- | :--- |
| `/admin/time-slots` | `GET` | `ADMIN` (`TIME_SLOT_VIEW`) | Danh sách, tìm kiếm, lọc và phân trang khung giờ |
| `/admin/time-slots?action=create` | `GET` | `ADMIN` (`TIME_SLOT_CREATE`) | Biểu mẫu thêm khung giờ |
| `/admin/time-slots?action=edit&id={id}` | `GET` | `ADMIN` (`TIME_SLOT_UPDATE`) | Biểu mẫu chỉnh sửa khung giờ |
| `/admin/time-slots` (`create`/`update`/`toggle-status`/`delete`) | `POST` (CSRF) | `ADMIN` (`TIME_SLOT_*`) | Thêm, sửa, đổi trạng thái và xóa khung giờ |
| `/admin/pricing` | `GET` | `ADMIN` (`PRICE_VIEW`) | Danh sách, lọc đa tiêu chí và phân trang bảng giá |
| `/admin/pricing?action=create` | `GET` | `ADMIN` (`PRICE_MANAGE`) | Biểu mẫu thêm bảng giá |
| `/admin/pricing?action=edit&id={id}` | `GET` | `ADMIN` (`PRICE_MANAGE`) | Biểu mẫu chỉnh sửa bảng giá |
| `/admin/pricing` (`create`/`update`/`toggle-status`/`delete`) | `POST` (CSRF) | `ADMIN` (`PRICE_MANAGE`) | Thêm, sửa, đổi trạng thái và xóa bảng giá |
| `/staff/fields?action=detail&id={id}` | `GET` | `STAFF` (`FIELD_VIEW` + `TIME_SLOT_VIEW` + `PRICE_VIEW`) | Xem bảng khung giờ và giá thuê của sân ở chế độ chỉ đọc |
| `/home`, `/fields`, `/fields/detail?id={id}` | `GET` | `GUEST`, `CUSTOMER` | Xem giá tham khảo `"Từ ... đ/giờ"` và bảng giá Ngày thường / Cuối tuần |

---

## 4. Các phương thức `PricingService` dùng chung cho Prompt 09 & Prompt 10

- `resolveDayType(LocalDate bookingDate)`: Trả về `"WEEKEND"` (Thứ 7, Chủ Nhật) hoặc `"WEEKDAY"` (Thứ 2 – Thứ 6).
- `getApplicablePricingRule(int fieldTypeId, int timeSlotId, LocalDate bookingDate)`: Trả về `PricingRule` chỉ khi cả bảng giá, loại sân và khung giờ đều đang `ACTIVE`.
- `getApplicablePrice(int fieldTypeId, int timeSlotId, LocalDate bookingDate)`: Trả về `BigDecimal` đơn giá hợp lệ hoặc `null` (nếu `null`, hệ thống không cho phép đặt sân ở khung giờ đó).
- `isPricingActive(int fieldTypeId, int timeSlotId, LocalDate bookingDate)`: Kiểm tra khung giờ có bảng giá hợp lệ hay không.
- `calculateTotalAmount(int fieldTypeId, LocalDate bookingDate, Collection<Integer> timeSlotIds)`: Tính tổng tiền nhiều khung giờ bằng `BigDecimal` thuần, chống trùng khung giờ trong cùng một lượt tính và từ chối nếu bất kỳ khung giờ nào thiếu giá hợp lệ.

---

## 5. Kết quả Build & Kiểm thử

- **Biên dịch & đóng gói Maven (`mvn clean package`):** **THÀNH CÔNG** (`55` file Java biên dịch chuẩn JDK 17, `0` lỗi, `0` import `jakarta.servlet`, tạo gói `target/FootballFieldManagement.war`).
- **Biên dịch kiểm tra toàn bộ JSP (`org.apache.jasper.JspC` của Tomcat 9.0.125):** **40/40 file JSP** biên dịch thành Servlet `.class` với **0 lỗi**.
- **Kiểm thử đơn vị & bảo mật Java 17 (`UT01 – UT06` – đã chạy thực tế):**
  - `UT01` (Định dạng tiền tệ `BigDecimal` `250.000 đ`): **PASS**
  - `UT02` (Từ chối giờ kết thúc nhỏ hơn giờ bắt đầu, qua đêm hoặc mốc `24:00`): **PASS**
  - `UT03` (Từ chối giá thuê `<= 0` hoặc số âm): **PASS**
  - `UT04` (Xác định đúng `WEEKDAY` cho Thứ 2 – Thứ 6 và `WEEKEND` cho Thứ 7 – Chủ Nhật từ `LocalDate`): **PASS**
  - `UT05` (`STAFF` chỉ có quyền xem, bị chặn hoàn toàn quyền thêm/sửa/xóa khung giờ & bảng giá): **PASS**
  - `UT06` (`POST /admin/time-slots` và `POST /admin/pricing` thiếu CSRF token bị từ chối `HTTP 403`): **PASS**
- **Ghi chú về kiểm thử CSDL trực tiếp:** Tại thời điểm chạy build, dịch vụ MariaDB trong XAMPP (`127.0.0.1:3306`) đang tắt nên chưa tự động chạy migration trực tiếp lên MariaDB. Sau khi bật **MySQL** trong **XAMPP Control Panel**, hãy nhập file `database/migrations/20261223_prompt08_time_slots_and_pricing_rules.sql` theo hướng dẫn ở Mục `2.3` để nạp bảng `pricing_rules` và 96 mức giá mẫu.
