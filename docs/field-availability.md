# Tài Liệu Tìm Kiếm Và Kiểm Tra Sân Trống (Prompt 09)

## 1. Mô tả chức năng

Mô-đun **Tìm kiếm và Kiểm tra sân trống** cung cấp khả năng tra cứu tình trạng sân trống theo thời gian thực dựa trên dữ liệu thực tế từ MariaDB (`football_fields`, `field_types`, `time_slots`, `pricing_rules`, `bookings`, `booking_details`):

- **Tìm kiếm sân trống (`/fields/search`):** Cho phép chọn ngày đá bóng (mặc định hôm nay theo múi giờ `Asia/Ho_Chi_Minh`, giới hạn trước tối đa `30` ngày), loại sân, khung giờ bắt đầu, khung giờ kết thúc (nhiều ca liên tiếp) và tên sân (tùy chọn).
- **Xem lịch sân theo ngày (`/fields/availability?fieldId=...&date=YYYY-MM-DD`):** Hiển thị toàn bộ khung giờ của một sân trong ngày đã chọn kèm đơn giá thực tế và 4 nhóm màu trạng thái:
  - **Xanh lá:** Còn trống (`AVAILABLE`) – hiển thị giá thuê từ `PricingService`.
  - **Đỏ:** Đã được đặt (`BOOKED`) – không cho chọn và tuyệt đối không lộ thông tin cá nhân người đặt.
  - **Xám:** Đã qua giờ (`PAST`) hoặc Ngừng sử dụng (`INACTIVE`).
  - **Vàng:** Chưa có bảng giá (`NO_PRICE`).
- **Tích hợp trang chủ & chi tiết sân:** Khu vực tìm kiếm nhanh trên `/home` chuyển thẳng sang `/fields/search`; trang `/fields/detail`, `/staff/fields` và `/admin/fields` đều tích hợp nút xem lịch sân theo ngày.

---

## 2. Quy tắc kiểm tra sân trống & chống trùng lịch

Một sân chỉ được xem là có thể đặt khi đồng thời thỏa mãn 6 điều kiện:
1. Sân có trạng thái `ACTIVE`.
2. Loại sân có trạng thái `ACTIVE`.
3. Khung giờ có trạng thái `ACTIVE` (nếu chọn nhiều khung giờ thì bắt buộc liên tiếp, không bị gián đoạn ở giữa).
4. Có cấu hình bảng giá hợp lệ đang `ACTIVE` trong `pricing_rules` (tái sử dụng trực tiếp `PricingService.calculateTotalAmount(...)` và `PricingService.getApplicablePrice(...)` từ Prompt 08).
5. Ngày và thời gian bắt đầu chưa diễn ra theo múi giờ `Asia/Ho_Chi_Minh`, không vượt quá `30` ngày kể từ hôm nay.
6. Không có đơn đặt sân giữ lịch (`PENDING`, `CONFIRMED`, `IN_PROGRESS`) trùng khoảng thời gian:
   `existingStart < requestedEnd AND existingEnd > requestedStart`
   - Hai khung giờ liền kề (`17:00 – 18:00` và `18:00 – 19:00`) **không** trùng lịch.
   - Hai khoảng thời gian chồng lấn (`17:00 – 18:00` và `17:30 – 18:30`) **trùng lịch**.
   - Các đơn `CANCELLED` hoặc `REJECTED` **không** giữ lịch.
   - Hệ thống **không** dùng trạng thái `BOOKED` cố định trên bảng sân bóng.

> **Lưu ý cho Prompt 10:** Kết quả tìm kiếm phản ánh tình trạng tại thời điểm truy vấn. Khi ghi đơn đặt sân ở Prompt 10, cần gọi lại `AvailabilityService.hasBookingConflict(...)` bên trong giao dịch JDBC (kết hợp khóa `booking_slot_locks`) để chống đặt trùng đồng thời.

---

## 3. Migration SQL & Chỉ mục

File migration: `database/migrations/20261223_prompt09_availability_indexes.sql` (đã thực thi an toàn trên `quan_ly_san_bong`):
- `idx_booking_details_field_date_time (field_id, booking_date, start_time, end_time)` trên bảng `booking_details`.
- `idx_bookings_status_id (status, id)` trên bảng `bookings`.

---

## 4. Danh sách URL & Phân quyền

| URL | Phương thức | Quyền truy cập | Chức năng |
| :--- | :---: | :--- | :--- |
| `/fields/search` | `GET` | `GUEST`, `CUSTOMER`, `STAFF`, `ADMIN` | Tìm kiếm sân còn trống theo ngày, loại sân, khung giờ liên tiếp & tên sân |
| `/fields/availability?fieldId={id}&date={YYYY-MM-DD}` | `GET` | `GUEST`, `CUSTOMER` (chỉ sân `ACTIVE`); `STAFF`, `ADMIN` (xem cả sân bảo trì/ngừng HĐ) | Xem lịch trạng thái từng khung giờ trong ngày của sân |

---

## 5. Kết quả Build & Kiểm thử thực tế

- **Maven Build (`mvn clean package`):** **BUILD SUCCESS** (`60` file Java JDK 17, `0` lỗi, `0` `jakarta.servlet`).
- **Biên dịch JSP (`Tomcat 9 Jasper JspC`):** **42/42 file JSP** biên dịch thành `.class` với **0 lỗi**.
- **Kiểm thử tích hợp MariaDB (17 kịch bản mục 14 – `14/14` test group PASS):**
  - Tìm sân trống thành công, lọc theo loại sân, tìm theo tên sân, không có kết quả.
  - Từ chối ngày trong quá khứ và ngày vượt quá 30 ngày.
  - Loại sân `MAINTENANCE` và `INACTIVE` khỏi tìm kiếm & lịch công khai (`HTTP 404`), trong khi `STAFF`/`ADMIN` vẫn xem được lịch quản lý.
  - Phân biệt đúng khung giờ đã qua (`PAST`), chưa có giá (`NO_PRICE`), đã đặt (`BOOKED`), hai khung giờ liền kề hợp lệ, hai khoảng thời gian chồng lấn xung đột (`17:30–18:30` vs `17:00–18:00`), đơn `CANCELLED` không giữ lịch.
  - Tính đúng tổng tiền 2 ca liên tiếp ngày thường (`500.000 đ`) và cuối tuần (`600.000 đ`) qua `PricingService`.
  - Xử lý ID âm/không tồn tại/không hợp lệ trả `HTTP 404`.
- **Kiểm thử giao diện trực tiếp trên Tomcat 9 + Trình duyệt:** **5/5 nhóm kịch bản PASS** (`/home` quick search → `/fields/search` → `/fields/availability` → `/fields/detail` → `/admin/time-slots` & `/admin/pricing`). Toàn bộ dữ liệu kiểm thử tạm đã được dọn sạch.
