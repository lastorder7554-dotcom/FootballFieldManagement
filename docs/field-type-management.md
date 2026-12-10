# Quản Lý Loại Sân Bóng – Football Arena

Tài liệu đặc tả chức năng **Quản lý loại sân bóng** thuộc phân hệ Quản trị viên (`ADMIN`), triển khai tại **Prompt 06** của dự án `FootballFieldManagement`.

---

## 1. Mô tả chức năng

Chức năng cho phép Quản trị viên quản lý danh mục các loại sân bóng (ví dụ: Sân bóng 5 người, Sân bóng 7 người, Sân bóng 11 người) làm nền tảng phân loại sân bóng, khung giờ và bảng giá ở các giai đoạn tiếp theo:

- Xem danh sách loại sân theo trang (tối đa **10 bản ghi/trang**, sắp xếp mới nhất trước bằng `ORDER BY id DESC`) kèm 3 thẻ thống kê (Tổng số, Đang hoạt động, Ngừng hoạt động).
- Tìm kiếm theo tên loại sân hoặc mô tả (không phân biệt hoa thường nhờ collation `utf8mb4_unicode_ci`) và lọc theo trạng thái (`Tất cả`, `Đang hoạt động`, `Ngừng hoạt động`), giữ nguyên điều kiện khi chuyển trang.
- Thêm mới loại sân bóng (`create.jsp`) với kiểm tra dữ liệu đầu vào hai lớp (Client UX + Server Validation).
- Chỉnh sửa thông tin loại sân (`edit.jsp`), không cho phép sửa mã ID và cho phép giữ nguyên tên cũ hoặc đổi sang tên chưa trùng.
- Chuyển đổi trạng thái nhanh (`ACTIVE` ↔ `INACTIVE`) qua hộp thoại xác nhận Bootstrap Modal.
- Xóa loại sân bóng qua hộp thoại xác nhận Bootstrap Modal, bảo vệ toàn vẹn dữ liệu khi loại sân đang được sân bóng sử dụng.

---

## 2. Cấu trúc dữ liệu (`field_types`)

Sử dụng bảng `field_types` đã được khởi tạo ở Prompt 02 (không phát sinh SQL migration mới):

| Tên cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Mã loại sân |
| `name` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE (uk_field_types_name)` | Tên loại sân |
| `player_count` | `INT` | `NOT NULL`, `CHECK (player_count > 0)` | Số cầu thủ mỗi đội (Server giới hạn `1..22`) |
| `description` | `TEXT` | `NULL` | Mô tả chi tiết (tối đa `1000` ký tự) |
| `status` | `ENUM('ACTIVE','INACTIVE')` | `NOT NULL`, `DEFAULT 'ACTIVE'` | Trạng thái áp dụng |
| `created_at` | `DATETIME` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Thời điểm tạo |
| `updated_at` | `DATETIME` | `NOT NULL`, `ON UPDATE CURRENT_TIMESTAMP` | Thời điểm cập nhật |

- **Liên kết khóa ngoại:** Bảng `football_fields` tham chiếu `field_types.id` qua `fk_football_fields_type` với quy tắc `ON DELETE RESTRICT ON UPDATE CASCADE`.

---

## 3. Danh sách URL

| Đường dẫn (theo Context Path) | Phương thức | Action | Quyền yêu cầu | Chức năng |
| :--- | :---: | :--- | :--- | :--- |
| `/admin/field-types` | `GET` | *(mặc định / `list`)* | `FIELD_TYPE_VIEW` | Xem danh sách, tìm kiếm, lọc & phân trang |
| `/admin/field-types?action=create` | `GET` | `create` | `FIELD_TYPE_CREATE` | Hiển thị form thêm loại sân |
| `/admin/field-types?action=edit&id={id}` | `GET` | `edit` | `FIELD_TYPE_UPDATE` | Hiển thị form chỉnh sửa loại sân |
| `/admin/field-types` | `POST` | `action=create` | `FIELD_TYPE_CREATE` | Xử lý thêm loại sân (kèm `csrfToken`) |
| `/admin/field-types` | `POST` | `action=update` | `FIELD_TYPE_UPDATE` | Xử lý cập nhật loại sân (kèm `csrfToken`) |
| `/admin/field-types` | `POST` | `action=toggle-status` | `FIELD_TYPE_UPDATE` | Đảo trạng thái `ACTIVE` ↔ `INACTIVE` (kèm `csrfToken`) |
| `/admin/field-types` | `POST` | `action=delete` | `FIELD_TYPE_DELETE` | Xóa loại sân chưa sử dụng (kèm `csrfToken`) |

---

## 4. Quy trình Thêm, Sửa, Xóa & Đổi trạng thái

1. **Thêm mới (`POST action=create`):**
   - Kiểm tra CSRF token (`CsrfUtil.isValid`).
   - Kiểm tra quyền `FIELD_TYPE_CREATE`.
   - `FieldTypeService` chuẩn hóa `name` (trim & gộp khoảng trắng, `2..100` ký tự), kiểm tra `playerCount` là số nguyên trong khoảng `1..22`, `description <= 1000` ký tự, `status` thuộc `ACTIVE`/`INACTIVE`.
   - Kiểm tra trùng tên không phân biệt hoa thường (`existsByName`) và bắt lỗi `1062` từ `uk_field_types_name`.
   - Thành công: dùng mô hình Post/Redirect/Get về `/admin/field-types` kèm thông báo `"Thêm loại sân bóng thành công."`. Thất bại: giữ nguyên dữ liệu đã nhập và hiển thị lỗi từng trường.
2. **Chỉnh sửa (`POST action=update`):**
   - Kiểm tra CSRF, quyền `FIELD_TYPE_UPDATE` và tồn tại của `id` trong CSDL.
   - Cho phép giữ nguyên tên hiện tại (`existsByNameExceptId`), từ chối nếu trùng với loại sân khác.
   - Thành công: chuyển hướng kèm thông báo `"Cập nhật loại sân bóng thành công."`.
3. **Xóa (`POST action=delete`):**
   - Kiểm tra CSRF, quyền `FIELD_TYPE_DELETE` và tồn tại của `id`.
   - Kiểm tra `fieldTypeDAO.isUsedByField(id)` (cùng bẫy lỗi khóa ngoại `1451`): nếu đang có sân bóng tham chiếu, từ chối xóa và thông báo:
     `"Không thể xóa loại sân vì đang có sân bóng sử dụng. Bạn có thể chuyển loại sân sang trạng thái ngừng hoạt động."`
   - Nếu chưa được sử dụng: thực hiện xóa bản ghi và thông báo `"Xóa loại sân bóng thành công."`.

---

## 5. Quy định trạng thái

- **`ACTIVE` (Đang hoạt động – Nhãn xanh lá):** Loại sân đang được áp dụng bình thường.
- **`INACTIVE` (Ngừng hoạt động – Nhãn xám):**
  - Không xóa sân bóng hiện có thuộc loại sân này.
  - Không ảnh hưởng đến lịch sử đặt sân trước đó.
  - Không tự động đổi trạng thái các sân bóng hiện có.
  - Sẽ không được phép chọn khi tạo sân bóng mới ở giai đoạn triển khai Quản lý sân bóng (Prompt 07).
- Thao tác đảo trạng thái luôn đọc trạng thái thực tế từ CSDL (`toggleStatus`) thay vì tin tưởng giá trị gửi từ Client.

---

## 6. Quy định phân quyền

- Khu vực `/admin/field-types` được bảo vệ hai lớp bởi `AuthenticationFilter` → `AuthorizationFilter` (`/admin/*` chỉ cho phép `ADMIN`) và kiểm tra chi tiết từng quyền tại `FieldTypeServlet` qua `PermissionUtil.hasPermission(...)`:
  - `FIELD_TYPE_VIEW`, `FIELD_TYPE_CREATE`, `FIELD_TYPE_UPDATE`, `FIELD_TYPE_DELETE`.
- Người chưa đăng nhập bị chuyển hướng về `/login`.
- `STAFF`, `CUSTOMER` hoặc `ADMIN` thiếu quyền / gửi sai `csrfToken` nhận mã **HTTP 403**.

---

## 7. Kết quả kiểm thử (`TC01` – `TC25`)

Toàn bộ 25 kịch bản kiểm thử đã được kiểm chứng trên **JDK 17**, **MariaDB 10.11.16** và **Apache Tomcat 9.0.125**:

- **Kiểm thử tích hợp trình duyệt thực tế (`TC01`–`TC22`, `TC24`, `TC25`):** Đạt **24/24** kịch bản (xem danh sách, thống kê, thêm hợp lệ tiếng Việt có dấu, bắt lỗi trùng tên/rỗng/số cầu thủ `0`/số thập phân `5.5`, sửa giữ nguyên tên/trùng tên khác, đổi trạng thái `ACTIVE` ↔ `INACTIVE` qua Modal, từ chối xóa loại sân đang có sân sử dụng, xóa thành công loại sân chưa sử dụng, tìm kiếm, tìm kiếm rỗng, lọc trạng thái, kết hợp tìm kiếm + lọc, ID `99999` không tồn tại, chặn `STAFF`/`CUSTOMER` `403`, chuyển hướng chưa đăng nhập về `/login`, kiểm tra hồi quy `/home`, `/fields`, `/admin/dashboard` với `0` lỗi Console).
- **Kiểm thử Service/DAO trực tiếp với MariaDB (`FieldTypeTestRunner`):** Đạt toàn bộ các ca kiểm thử biên bao gồm `TC06` (chữ/thập phân) và `TC18` (phân trang `15` bản ghi -> `2` trang `10 + 5`, giữ bộ lọc, xử lý số trang không hợp lệ `"abc"` về trang `1`).
- **Kiểm thử bảo vệ CSRF (`TC23`):** Được xác minh qua kiểm tra mã nguồn (`FieldTypeServlet.doPost` gọi `CsrfUtil.isValid(request)` ở dòng đầu tiên và trả `HTTP 403`) kết hợp kiểm thử đơn vị `CsrfUtil.isValid(null) == false` *(ghi chú: trình duyệt tự động không hỗ trợ chạy script giả mạo POST trực tiếp do chính sách bảo mật môi trường kiểm thử).*

---

## 8. Các hạn chế hiện tại

- Các chức năng liên kết từ danh mục này như Quản lý sân bóng (tại Prompt 07 sẽ sử dụng `fieldTypeService.findAllActive()` để ẩn loại sân `INACTIVE` khi tạo sân mới), Khung giờ, Giá thuê vẫn đang ở trạng thái *Chưa triển khai*.
- Toàn bộ dữ liệu kiểm thử tạm đã được dọn sạch, CSDL giữ nguyên 3 loại sân mẫu ban đầu (`Sân bóng 5 người`, `Sân bóng 7 người`, `Sân bóng 11 người`).
