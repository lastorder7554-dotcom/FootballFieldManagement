# FootballFieldManagement – Website Quản Lý Sân Bóng (Football Arena)

## 1. Giới thiệu dự án

**FootballFieldManagement** (tên nhận diện giao diện: **Football Arena** – *"Đặt sân dễ dàng – Thỏa sức đam mê."*) là đồ án **Ứng dụng Java phát triển Website quản lý sân bóng**, được phát triển bằng công nghệ Java Web thuần (**Java Servlet/JSP**, **JSTL**, **JDBC**, **Maven**, **Bootstrap 5**) theo kiến trúc **MVC kết hợp DAO**.

Hệ thống được phân chia thành ba phân hệ người dùng rõ ràng:

- **Khách hàng (Customer):** Xem trang chủ, tìm kiếm và xem danh sách sân bóng, xem chi tiết sân, kiểm tra khung giờ trống, đặt sân trực tuyến, quản lý lịch sử đặt sân, đăng ký/đăng nhập và gửi liên hệ.
- **Nhân viên (Staff):** Theo dõi tổng quan ca trực, danh sách sân bóng, lịch đặt sân trong ngày, tiếp nhận/xác nhận đơn đặt sân và quản lý thanh toán.
- **Quản trị viên (Admin):** Theo dõi bảng điều khiển thống kê, quản lý loại sân, sân bóng, khung giờ, bảng giá, đơn đặt sân, thanh toán, khách hàng, nhân viên, tài khoản và báo cáo doanh thu.

---

## 2. Công nghệ sử dụng

| Thành phần | Công nghệ / Phiên bản |
| :--- | :--- |
| **Ngôn ngữ & Nền tảng** | Java SE 17 (JDK 17) |
| **Công nghệ Web Backend** | Java Servlet 4.0 (`javax.servlet`), JSP, JSTL 1.2 |
| **Kiến trúc phần mềm** | MVC (Model - View - Controller) kết hợp DAO |
| **Giao diện Frontend** | HTML5, CSS3 (CSS Variables), JavaScript thuần, Bootstrap 5.3, Bootstrap Icons, Chart.js |
| **Bảo mật mật khẩu** | BCrypt (`org.mindrot:jbcrypt:0.4`) |
| **Kết nối & Cơ sở dữ liệu** | JDBC thuần, MariaDB Connector/J 3.3.3, MariaDB 10.11.16 (XAMPP) |
| **Web Server / Container** | Apache Tomcat 9.0.125 |
| **Quản lý dự án & Đóng gói** | Apache Maven (Packaging: `war`, Encoding: `UTF-8`) |

---

## 3. Hệ thống Giao diện & Cấu trúc JSP / CSS / JS

### 3.1. Mô tả ba nhóm giao diện đã xây dựng

1. **Giao diện Khách hàng (`customer` & `auth`):**
   - **Trang chủ (`/home`):** Hero Section với hình minh họa `banner.svg`, form tìm kiếm sân nhanh (tự động giới hạn từ ngày hiện tại trở đi), 3 loại sân bóng (5, 7, 11 người), danh sách sân nổi bật (dữ liệu minh họa có ghi chú), quy trình đặt sân 4 bước, ưu điểm dịch vụ và khu vực kêu gọi hành động (CTA).
   - **Danh sách sân bóng (`/fields`):** Breadcrumb, thanh tìm kiếm theo tên sân, bộ lọc loại sân, khoảng giá, trạng thái hoạt động, sắp xếp theo giá, lưới thẻ sân bóng, phân trang mẫu và giao diện khi không có dữ liệu (*Empty State*).
   - **Liên hệ (`/contact`):** Giới thiệu hệ thống, thông tin hỗ trợ & giờ hoạt động dự kiến (`06:00 – 22:00`) cùng biểu mẫu liên hệ có kiểm tra dữ liệu đầu vào.
   - **Đăng nhập (`/login`) & Đăng ký (`/register`):** Thiết kế gọn gàng, hỗ trợ nút hiện/ẩn mật khẩu, kiểm tra khớp mật khẩu xác nhận, gửi qua phương thức `POST`, không cho phép chọn vai trò hoặc đăng ký tài khoản Admin/Staff.
2. **Giao diện Quản trị viên (`admin/dashboard.jsp`):**
   - Sidebar màu xanh lá đậm (`#166534`) phân nhóm rõ ràng (Tổng quan, Quản lý sân bóng, Quản lý đặt sân, Quản lý người dùng, Báo cáo, Tài khoản), hỗ trợ thu gọn trên máy tính và trượt Offcanvas trên điện thoại.
   - Bảng điều khiển gồm 4 thẻ thống kê KPI, khu vực thao tác nhanh, 2 biểu đồ minh họa bằng Chart.js (Doanh thu 7 ngày & Trạng thái đơn đặt sân) và bảng đơn đặt sân gần đây hỗ trợ cuộn ngang trên màn hình nhỏ.
3. **Giao diện Nhân viên (`staff/dashboard.jsp`):**
   - Sidebar chỉ hiển thị các chức năng vận hành của nhân viên trực sân (ẩn các menu cấu hình bảng giá, quản lý nhân sự/tài khoản của Admin).
   - Bảng điều khiển gồm 4 thẻ thống kê ca trực, danh sách lịch đặt sân trong ngày có nút lọc nhanh theo trạng thái và bảng danh sách đơn cần xử lý.
4. **Các trang thông báo lỗi (`error/403.jsp`, `404.jsp`, `500.jsp`):**
   - Đồng bộ nhận diện thương hiệu tiếng Việt, cấu hình trong `web.xml`, có nút quay về trang chủ và tuyệt đối không lộ stack trace hay đường dẫn nội bộ.

### 3.2. Cấu trúc thư mục giao diện (`src/main/webapp`)

```text
src/main/webapp/
├── assets/
│   ├── css/
│   │   ├── style.css                   # CSS Variables, nút bấm, thẻ, bảng, chuẩn hóa badge trạng thái
│   │   ├── customer.css                # Navbar, Hero, tìm kiếm nhanh, thẻ sân, footer khách hàng
│   │   ├── admin.css                   # Khung bố cục quản trị, sidebar, topbar, thẻ KPI, biểu đồ
│   │   ├── staff.css                   # Tùy chỉnh lịch trực sân dành riêng cho nhân viên
│   │   ├── auth.css                    # Bố cục trang đăng nhập, đăng ký và nút hiện/ẩn mật khẩu
│   │   └── responsive.css              # Tối ưu hiển thị cho Desktop, Tablet và Mobile
│   ├── js/
│   │   ├── main.js                     # Hiện/ẩn mật khẩu, ngày tối thiểu, kiểm tra form, thông báo mẫu
│   │   ├── admin.js                    # Thu gọn sidebar, offcanvas mobile và biểu đồ Chart.js
│   │   └── staff.js                    # Điều khiển sidebar nhân viên và lọc nhanh lịch ca trực
│   └── images/
│       ├── logo.svg                    # Biểu trưng thương hiệu Football Arena
│       ├── banner.svg                  # Minh họa sân bóng trên Hero Section trang chủ
│       ├── field-placeholder.svg       # Ảnh đại diện mặc định cho thẻ sân bóng
│       └── avatar-default.svg          # Ảnh đại diện người dùng mặc định
├── WEB-INF/
│   ├── views/
│   │   ├── common/                     # 12 thành phần JSP tái sử dụng (head, scripts, alert, breadcrumb,
│   │   │                               # customer-header/footer, admin-header/sidebar/footer, staff-*)
│   │   ├── customer/
│   │   │   ├── fields.jsp              # Giao diện danh sách & bộ lọc sân bóng
│   │   │   └── contact.jsp             # Giao diện liên hệ hỗ trợ
│   │   ├── admin/
│   │   │   └── dashboard.jsp           # Giao diện bảng điều khiển Quản trị viên
│   │   ├── staff/
│   │   │   └── dashboard.jsp           # Giao diện tổng quan Nhân viên
│   │   ├── auth/
│   │   │   ├── login.jsp               # Giao diện Đăng nhập
│   │   │   └── register.jsp            # Giao diện Đăng ký khách hàng
│   │   ├── error/
│   │   │   ├── 403.jsp                 # Không có quyền truy cập
│   │   │   ├── 404.jsp                 # Không tìm thấy trang
│   │   │   └── 500.jsp                 # Lỗi hệ thống
│   │   ├── home.jsp                    # Giao diện Trang chủ hoàn chỉnh
│   │   └── database-test.jsp           # Giao diện kiểm tra kết nối MariaDB (Local)
│   └── web.xml                         # Cấu hình Servlet 4.0, welcome-file và error-page
└── index.jsp                           # Chuyển hướng tự động tới /home
```

> **Cách đổi tên thương hiệu:** Tên thương hiệu `Football Arena` và khẩu hiệu được khai báo tập trung tại một vị trí duy nhất ở đầu tập tin `src/main/webapp/WEB-INF/views/common/head.jsp` (`brandName`, `brandSlogan`).

---

## 4. Xác thực & Phân quyền người dùng RBAC (Prompt 04 – 05)

### 4.1. Danh sách URL & Phân vùng bảo vệ

| Đường dẫn (theo Context Path) | Phương thức | Quyền truy cập | Mô tả |
| :--- | :--- | :--- | :--- |
| `/`, `/home` | GET | Công khai | Trang chủ Football Arena (hiển thị tối đa 6 sân nổi bật kèm giá tham khảo từ CSDL) |
| `/fields`, `/fields/detail` | GET | Công khai | Danh sách sân công khai (`9` sân/trang) & chi tiết sân kèm bảng giá Ngày thường / Cuối tuần |
| `/uploads/fields/*` | GET | Công khai | Phục vụ hình ảnh sân bóng từ thư mục ngoài WAR (`D:/FootballFieldManagement/uploads/fields`) |
| `/contact` | GET | Công khai | Trang liên hệ hỗ trợ |
| `/login` | GET, POST | Công khai | Đăng nhập (POST kèm CSRF token) |
| `/register` | GET, POST | Công khai | Đăng ký khách hàng (luôn là `CUSTOMER`) |
| `/logout` | POST | Đã đăng nhập | Đăng xuất (GET không có tác dụng, cần CSRF token) |
| `/admin/*` (`/admin/dashboard`, `/admin/field-types`, `/admin/fields`, `/admin/time-slots`, `/admin/pricing`) | GET, POST | Chỉ `ADMIN` | Phân vùng Quản trị viên (Bảng điều khiển, Loại sân, Sân bóng, Khung giờ & Bảng giá thuê) |
| `/staff/*` (`/staff/dashboard`, `/staff/fields`) | GET, POST | Chỉ `STAFF` | Phân vùng Nhân viên vận hành sân (Tổng quan & Tra cứu sân bóng, khung giờ, giá thuê chỉ đọc) |
| `/customer/*` | GET, POST | Chỉ `CUSTOMER` | Khu vực đơn đặt sân & lịch sử của khách hàng |
| `/booking/*`, `/profile/*`, `/change-password` | GET, POST | Đã đăng nhập (theo quyền RBAC) | Đặt sân, hồ sơ cá nhân & đổi mật khẩu (chuẩn bị cho bước sau) |
| `/database-test` | GET | Chỉ localhost, bật bằng cấu hình | Kiểm tra kết nối CSDL |

Cơ chế xem trước giao diện `/ui-preview` của Prompt 03 **đã được gỡ bỏ hoàn toàn** (truy cập sẽ trả về 404).

### 4.2. Vai trò, Ma trận quyền RBAC và Điều hướng

| Vai trò (`RoleConstants`) | Điều hướng mặc định | Số quyền (`PermissionConstants`) | Phạm vi chính |
| :--- | :--- | :---: | :--- |
| `ADMIN` | `/admin/dashboard` | **36 / 36** | Toàn quyền hệ thống, cấu hình sân/giá, tài khoản & thống kê doanh thu |
| `STAFF` | `/staff/dashboard` | **15 / 36** | Vận hành lịch sân, tạo/xác nhận/hủy đơn, khách hàng & xử lý thanh toán |
| `CUSTOMER` | `/home` | **10 / 36** | Xem sân/giá, đặt sân, xem/hủy đơn của chính mình & hồ sơ cá nhân |

- Vai trò và trạng thái tài khoản (`ACTIVE`) được `AuthenticationFilter` đối chiếu trực tiếp với MariaDB trên mỗi request bảo vệ: tài khoản bị chuyển sang `LOCKED`/`INACTIVE` sẽ bị thu hồi phiên ngay lập tức; vai trò bị thay đổi trong CSDL sẽ được đồng bộ tức thời mà không giữ quyền cũ.
- Người dùng đã đăng nhập nhưng truy cập trái phân vùng/thiếu quyền nhận mã **HTTP 403** (`WEB-INF/views/error/403.jsp`).

### 4.3. Tài khoản thử nghiệm (chỉ dùng khi phát triển)

| Vai trò | Tên đăng nhập | Mật khẩu |
| :--- | :--- | :--- |
| ADMIN | `admin` | `Admin@123` |
| STAFF | `staff01`, `staff02` | `Staff@123` |
| CUSTOMER | `khachhang01` … `khachhang05` | `Customer@123` |

> Không dùng các tài khoản và mật khẩu này khi triển khai thực tế.

### 4.4. Tóm tắt cơ chế bảo mật

- **BCrypt:** `PasswordUtil` băm mật khẩu với work factor 12; từ chối mật khẩu quá 72 byte UTF-8 (không cắt ngắn). Các tài khoản mẫu cũ dùng cost 10 vẫn xác thực bình thường.
- **HttpSession:** thuộc tính `authUser` (đối tượng `AuthUser`, không chứa mật khẩu/hash); đổi Session ID khi đăng nhập (chống Session Fixation); hết hạn sau 30 phút; cookie `HttpOnly`, chỉ dùng cookie để theo dõi phiên.
- **CSRF:** token ngẫu nhiên (`SecureRandom`) lưu trong Session, bắt buộc trong form đăng nhập, đăng ký, đăng xuất; sai token trả HTTP 403.
- **RBAC hai lớp (`web.xml` + `PermissionService`):** `EncodingFilter` → `AuthenticationFilter` → `AuthorizationFilter` (`SecurityConfig`), kết hợp `PermissionUtil` kiểm tra quyền nghiệp vụ và quyền sở hữu tài nguyên (`isResourceOwner`) tại Servlet/Service.
- **Khác:** `PreparedStatement` cho mọi truy vấn, `c:out` khi hiển thị dữ liệu, `Cache-Control: no-store` cho trang bảo vệ, chống Open Redirect (`SecurityConfig.sanitizeInternalPath`), giới hạn đăng nhập sai (6 lần/5 phút theo IP + tên đăng nhập).

Chi tiết luồng xác thực xem [docs/authentication.md](docs/authentication.md), ma trận phân quyền RBAC xem [docs/authorization.md](docs/authorization.md), đặc tả Quản lý loại sân bóng xem [docs/field-type-management.md](docs/field-type-management.md), đặc tả Quản lý sân bóng xem [docs/field-management.md](docs/field-management.md) và đặc tả Quản lý khung giờ & bảng giá xem [docs/pricing-management.md](docs/pricing-management.md).

### 4.5. Kết quả kiểm thử (đã chạy thực tế)

- **Prompt 04 (Xác thực):** **30/30** kịch bản `TC01–TC30` đạt trên Tomcat 9 và MariaDB.
- **Prompt 05 (Phân quyền RBAC):** **20/20** kịch bản `TC01–TC20` đạt (gồm kiểm thử trình duyệt thực tế cho `TC01–TC18` và kiểm thử đơn vị Java 17 cho `TC19–TC20`).
- **Prompt 06 (Quản lý loại sân bóng – `/admin/field-types`):** Đã hoàn thành CRUD đầy đủ, tìm kiếm theo từ khóa, lọc trạng thái, phân trang `10` bản ghi/trang, đổi trạng thái và bảo vệ xóa khi đang được sân bóng sử dụng; đạt kiểm thử tích hợp trình duyệt + Tomcat 9 + MariaDB (`TC01–TC25`).
- **Prompt 07 (Quản lý sân bóng – `/admin/fields`, `/staff/fields`, `/fields`):** **35/35** kịch bản `TC01–TC35` đạt trên JDK 17 + Tomcat 9.0.125 + MariaDB 10.11.16 + Trình duyệt thực tế.
- **Prompt 08 (Quản lý khung giờ & Bảng giá thuê sân – `/admin/time-slots`, `/admin/pricing`):** Biên dịch thành công **55 file Java** (`mvn clean package`) và **40/40 file JSP** qua trình biên dịch Jasper `JspC` của Tomcat 9 (`0` lỗi); đạt **6/6** kiểm thử đơn vị & bảo mật (`UT01–UT06`: định dạng tiền `BigDecimal`, chống khung giờ ngược/qua đêm, chống giá `<= 0`, phân loại `WEEKDAY`/`WEEKEND` từ `LocalDate`, phân quyền `STAFF` chỉ đọc và kiểm tra CSRF `HTTP 403`). File migration `database/migrations/20261223_prompt08_time_slots_and_pricing_rules.sql` đã sẵn sàng để thực thi khi bật MariaDB trên XAMPP.

### 4.6. Chức năng chưa triển khai

- Quên mật khẩu, OTP, đăng nhập mạng xã hội, xác thực hai yếu tố.
- Triển khai kiểm tra lịch trống & đặt sân trực tuyến, quản lý đơn đặt sân, thanh toán, quản lý tài khoản, chỉnh sửa hồ sơ cá nhân/đổi mật khẩu và thống kê doanh thu thực tế ở các prompt tiếp theo.

## 5. Thiết kế Cơ sở dữ liệu (`quan_ly_san_bong`) & Kết nối JDBC

### 5.1. Sơ đồ quan hệ giữa các bảng (ERD)

```mermaid
erDiagram
    roles ||--o{ users : "phan_quyen (role_id)"
    field_types ||--o{ football_fields : "phan_loai (field_type_id)"
    football_fields ||--o{ field_prices : "gia_theo_san (field_id)"
    time_slots ||--o{ field_prices : "gia_theo_ca (time_slot_id)"
    users ||--o{ bookings : "khach_dat (customer_id)"
    users ||--o{ bookings : "nhan_vien_duyet (confirmed_by)"
    bookings ||--|{ booking_details : "chi_tiet_ca (booking_id)"
    football_fields ||--o{ booking_details : "san_duoc_dat (field_id)"
    time_slots ||--o{ booking_details : "khung_gio_dat (time_slot_id)"
    booking_details ||--o| booking_slot_locks : "giu_khoa_lich (booking_detail_id)"
    football_fields ||--o{ booking_slot_locks : "khoa_san (field_id)"
    time_slots ||--o{ booking_slot_locks : "khoa_ca (time_slot_id)"
    bookings ||--o{ payments : "thanh_toan (booking_id)"
    users ||--o{ payments : "nguoi_thu (received_by)"
```

### 5.2. Tóm tắt 10 bảng dữ liệu
1. `roles` – Vai trò (`ADMIN`, `STAFF`, `CUSTOMER`).
2. `users` – Tài khoản người dùng (mật khẩu băm **BCrypt**).
3. `field_types` – Loại sân bóng (5, 7, 11 người).
4. `football_fields` – Danh sách sân bóng (`ACTIVE`, `MAINTENANCE`, `INACTIVE`).
5. `time_slots` – 16 khung giờ tiêu chuẩn 60 phút (`06:00 – 22:00`).
6. `field_prices` – Giá thuê theo sân, khung giờ và loại ngày (`WEEKDAY`, `WEEKEND`).
7. `bookings` – Đơn đặt sân (`PENDING`, `CONFIRMED`, `COMPLETED`, `CANCELLED`).
8. `booking_details` – Chi tiết từng ca đặt sân (lưu lịch sử đơn giá và giờ đặt).
9. `booking_slot_locks` – Khóa lịch chống đặt trùng đồng thời cho các đơn đang giữ chỗ.
10. `payments` – Giao dịch thanh toán (`CASH`, `BANK_TRANSFER`; trạng thái `PENDING`, `PAID`, `FAILED`, `REFUNDED`).

### 5.3. Khởi tạo CSDL & Cấu hình JDBC
- **Khởi động XAMPP:** Mở `XAMPP Control Panel` -> nhấn **Start** tại dòng **MySQL** (MariaDB cổng `3306`).
- **Tạo database bằng dòng lệnh (hoặc Import `database/database.sql` qua phpMyAdmin):**
  ```powershell
  cmd /c ""C:\xampp\mysql\bin\mariadb.exe" -h 127.0.0.1 -P 3306 -u root --default-character-set=utf8mb4 < "D:\JavaWorkspace\FootballFieldManagement\database\database.sql""
  ```
- **Cấu hình JDBC:** Sao chép `src/main/resources/database.properties.example` thành `src/main/resources/database.properties` (hoặc cấu hình biến môi trường `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`). Chi tiết tài khoản mẫu xem tại [database/README.md](database/README.md).

---

## 6. Hướng dẫn chạy dự án trên Eclipse và Apache Tomcat 9

1. **Cập nhật mã nguồn trong Eclipse:**
   - Mở **Eclipse Enterprise Java and Web Developers**.
   - Nhấp chuột phải vào project **FootballFieldManagement** -> chọn **Refresh** (`F5`).
   - Chọn `Maven` -> **Update Project...** (`Alt + F5`) -> tích chọn **Force Update of Snapshots/Releases** -> nhấn **OK**.
2. **Triển khai lên Tomcat 9:**
   - Mở tab **Servers** -> nhấp chuột phải vào **Tomcat v9.0 Server at localhost** (sử dụng JDK 17 tại `D:\Java\jdk-17` và Tomcat tại `D:\apache-tomcat-9.0.125`).
   - Chọn **Clean...** rồi nhấn **Restart** (hoặc **Start**).
3. **Truy cập trên trình duyệt:**
   - Trang chủ: `http://localhost:8080/FootballFieldManagement/`
   - Danh sách sân: `http://localhost:8080/FootballFieldManagement/fields`
   - Liên hệ: `http://localhost:8080/FootballFieldManagement/contact`
   - Đăng nhập / Đăng ký: `http://localhost:8080/FootballFieldManagement/login` | `/register`
   - Đăng nhập bằng tài khoản mẫu (mục 4.3) rồi vào `/admin/dashboard` hoặc `/staff/dashboard`

---

## 7. Hướng dẫn xử lý các lỗi thường gặp

- **`Access denied for user`:** Kiểm tra lại `db.username`, `db.password` trong `src/main/resources/database.properties` và quyền `GRANT` trên `quan_ly_san_bong.*`.
- **`Connection refused`:** Bật dịch vụ **MySQL** trong XAMPP Control Panel và đối chiếu đúng cổng kết nối trong `db.url`.
- **`Unknown database 'quan_ly_san_bong'`:** Thực thi file `database/database.sql` vào MariaDB.
- **`No suitable driver found`:** Kiểm tra `Properties -> Deployment Assembly` trong Eclipse đã ánh xạ `Maven Dependencies` vào `WEB-INF/lib` chưa, sau đó `Clean` và `Restart` Tomcat.
- **Cổng `8080` bị chiếm hoặc lỗi `404`:** Tắt tiến trình Tomcat chạy rời bên ngoài Eclipse; kiểm tra `Context root` là `FootballFieldManagement` và thực hiện `Clean Tomcat Work Directory`.

---

## 8. Chuyển dự án sang máy khác

**Máy mới cần có:** JDK 17, Apache Tomcat 9, Eclipse for Enterprise Java (hoặc Maven), XAMPP (MariaDB 10.11), kết nối internet (tải thư viện Maven lần đầu và Bootstrap/Chart.js/font từ CDN).

1. Giải nén thư mục dự án (không cần giữ cùng đường dẫn). Không cần copy `target/`, `.classpath`, `.project`, `.settings/`.
2. Bật **MySQL** trong XAMPP Control Panel.
3. Mở PowerShell tại thư mục dự án và chạy:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\setup-db.ps1
   ```
   Script import `database/database.sql`, tạo user `football_app` (mật khẩu ngẫu nhiên, quyền giới hạn) và ghi `src/main/resources/database.properties`. Tùy chọn: `-Port 3307`, `-RootPassword "..."`, `-BinDir "D:\xampp\mysql\bin"`, `-DryRun` (chỉ xem trước).
   *Thủ công:* import `database/database.sql` rồi sao chép `database.properties.example` thành `database.properties` và điền tài khoản/mật khẩu.
4. Eclipse: `File → Import → Existing Maven Projects` → `Maven → Update Project (Alt+F5)`.
5. Thêm **Tomcat v9.0** (JRE là JDK 17) → Add and Remove → Start.
6. Mở `http://localhost:8080/FootballFieldManagement/` và đăng nhập bằng tài khoản mẫu ở mục 4.3.

> `database.properties` chứa mật khẩu cơ sở dữ liệu của từng máy; không gửi file này cho người khác và không đưa lên Git.
