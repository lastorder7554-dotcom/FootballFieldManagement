# Hướng Dẫn Cơ Sở Dữ Liệu – `quan_ly_san_bong`

Thư mục `database/` lưu trữ toàn bộ tập lệnh khởi tạo cấu trúc cơ sở dữ liệu và dữ liệu mẫu tiếng Việt cho dự án **FootballFieldManagement** trên hệ quản trị **MariaDB 10.11+ (XAMPP)**.

---

## 1. Danh sách tập tin trong thư mục `database/`

| Tập tin | Vai trò |
| :--- | :--- |
| `schema.sql` | Tạo cơ sở dữ liệu `quan_ly_san_bong`, 10 bảng dữ liệu (`InnoDB`, `utf8mb4_unicode_ci`), khóa chính, khóa ngoại (`ON DELETE RESTRICT`), ràng buộc `UNIQUE`, `CHECK` và các `INDEX` tối ưu truy vấn. |
| `seed.sql` | Chèn dữ liệu mẫu tiếng Việt phục vụ kiểm thử (3 vai trò, 8 tài khoản băm mật khẩu BCrypt thực tế, 3 loại sân, 8 sân bóng, 16 khung giờ, bảng giá ngày thường/cuối tuần, 6 đơn đặt sân, 9 chi tiết đặt sân, 5 khóa lịch và 8 giao dịch thanh toán). |
| `database.sql` | File tổng hợp đồng bộ 100% từ `schema.sql` + `seed.sql`, dùng để nhập trực tiếp một lần qua **phpMyAdmin** hoặc dòng lệnh `mariadb.exe` / `mysql.exe`. |
| `README.md` | Tài liệu hướng dẫn tạo, nhập, kiểm tra cơ sở dữ liệu và danh sách tài khoản thử nghiệm. |

> **Đặc tính an toàn:** Toàn bộ các file SQL **không chứa** `DROP DATABASE` hoặc `DROP TABLE`, sử dụng `CREATE DATABASE IF NOT EXISTS`, `CREATE TABLE IF NOT EXISTS` và `INSERT ... SELECT ... WHERE NOT EXISTS (...)` nên có thể chạy lại nhiều lần mà không mất dữ liệu cũ hay sinh bản ghi mẫu trùng lặp.

---

## 2. Cách nhập cơ sở dữ liệu

### Cách 1: Nhập bằng dòng lệnh MariaDB trong XAMPP (Khuyên dùng – Nhanh và chuẩn UTF-8)

1. Mở **XAMPP Control Panel**, nhấn **Start** tại dòng **MySQL** (MariaDB).
2. Mở **PowerShell** hoặc **Command Prompt** tại thư mục gốc dự án `D:\JavaWorkspace\FootballFieldManagement` và chạy:

```powershell
cmd /c ""C:\xampp\mysql\bin\mariadb.exe" -h 127.0.0.1 -P 3306 -u root --default-character-set=utf8mb4 < "D:\JavaWorkspace\FootballFieldManagement\database\database.sql""
```

*(Thay `3306` bằng cổng thực tế của MariaDB nếu máy bạn cấu hình cổng khác, và thêm `-p` nếu tài khoản `root` của bạn có đặt mật khẩu).*

### Cách 2: Nhập trực tiếp qua giao diện phpMyAdmin

1. Trong **XAMPP Control Panel**, bật cả **Apache** và **MySQL**, sau đó nhấn nút **Admin** ở dòng MySQL (hoặc mở `http://localhost/phpmyadmin`).
2. Trên thanh menu trên cùng của phpMyAdmin, chọn tab **Import** (Nhập).
3. Tại mục **File to import**, nhấn **Choose File** và chọn file:
   `D:\JavaWorkspace\FootballFieldManagement\database\database.sql`
4. Kiểm tra mục **Character set of the file** là `utf-8`, định dạng **SQL**.
5. Nhấn nút **Import** (hoặc **Go**) ở cuối trang để thực thi.

---

## 3. Tài khoản người dùng mẫu phục vụ kiểm thử

Tất cả mật khẩu mẫu trong `seed.sql` đã được băm bằng thuật toán **BCrypt thực tế** (`org.mindrot:jbcrypt:0.4`, cost = `10`).

| Nhóm vai trò | Tên đăng nhập (`username`) | Mật khẩu thử nghiệm | Họ tên hiển thị (Giả lập) | Trạng thái |
| :--- | :--- | :--- | :--- | :--- |
| **ADMIN** | `admin` | `Admin@123` | Quản trị viên Hệ thống | `ACTIVE` |
| **STAFF** | `staff01` | `Staff@123` | Nhân viên Trực sân Ca Sáng | `ACTIVE` |
| **STAFF** | `staff02` | `Staff@123` | Nhân viên Trực sân Ca Tối | `ACTIVE` |
| **CUSTOMER** | `khachhang01` | `Customer@123` | Khách hàng Thử nghiệm 01 | `ACTIVE` |
| **CUSTOMER** | `khachhang02` | `Customer@123` | Khách hàng Thử nghiệm 02 | `ACTIVE` |
| **CUSTOMER** | `khachhang03` | `Customer@123` | Khách hàng Thử nghiệm 03 | `ACTIVE` |
| **CUSTOMER** | `khachhang04` | `Customer@123` | Khách hàng Thử nghiệm 04 | `ACTIVE` |
| **CUSTOMER** | `khachhang05` | `Customer@123` | Khách hàng Thử nghiệm 05 | `ACTIVE` |

- **Cách tạo/đổi mật khẩu thử nghiệm mới:** Sử dụng phương thức `BCrypt.hashpw(plainPassword, BCrypt.gensalt(10))` từ thư viện `org.mindrot.jbcrypt.BCrypt` trong Java để sinh chuỗi hash `$2a$10$...` rồi cập nhật vào cột `password_hash`.
- **Cảnh báo bảo mật:** Các tài khoản và mật khẩu trên chỉ dùng cho môi trường học tập và kiểm thử cục bộ (local). **Tuyệt đối không** sử dụng mật khẩu thử nghiệm này khi triển khai hệ thống lên môi trường thực tế (production).

---

## 4. Các câu lệnh SQL kiểm tra nhanh sau khi khởi tạo

Chạy các truy vấn sau trong tab **SQL** của phpMyAdmin hoặc `mariadb.exe` để đối chiếu dữ liệu:

```sql
USE quan_ly_san_bong;

-- 1. Kiểm tra danh sách 10 bảng trong cơ sở dữ liệu
SHOW TABLES;

-- 2. Thống kê số lượng bản ghi của từng bảng
SELECT 'roles' AS table_name, COUNT(*) AS total_rows FROM roles
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'field_types', COUNT(*) FROM field_types
UNION ALL SELECT 'football_fields', COUNT(*) FROM football_fields
UNION ALL SELECT 'time_slots', COUNT(*) FROM time_slots
UNION ALL SELECT 'field_prices', COUNT(*) FROM field_prices
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL SELECT 'booking_details', COUNT(*) FROM booking_details
UNION ALL SELECT 'booking_slot_locks', COUNT(*) FROM booking_slot_locks
UNION ALL SELECT 'payments', COUNT(*) FROM payments;

-- 3. Kiểm tra khớp tổng tiền đơn đặt sân với chi tiết đặt sân (kết quả phải rỗng = 0 dòng lệch)
SELECT b.booking_code, b.total_amount, COALESCE(SUM(bd.unit_price), 0) AS detail_sum
FROM bookings b
LEFT JOIN booking_details bd ON bd.booking_id = b.id
GROUP BY b.id, b.booking_code, b.total_amount
HAVING b.total_amount <> COALESCE(SUM(bd.unit_price), 0);

-- 4. Kiểm tra không có khóa lịch đặt sân bị trùng (kết quả phải rỗng = 0 dòng trùng)
SELECT field_id, booking_date, time_slot_id, COUNT(*) AS lock_count
FROM booking_slot_locks
GROUP BY field_id, booking_date, time_slot_id
HAVING COUNT(*) > 1;
```
