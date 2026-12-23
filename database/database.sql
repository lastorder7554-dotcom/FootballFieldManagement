-- ============================================================================
-- DỰ ÁN: FootballFieldManagement - Website Quản Lý Sân Bóng
-- TẬP TIN: database/database.sql (Tổng hợp đồng bộ từ schema.sql + seed.sql)
-- ============================================================================

-- ============================================================================
-- DỰ ÁN: FootballFieldManagement - Website Quản Lý Sân Bóng
-- TẬP TIN: database/schema.sql
-- MÔ TẢ: Khởi tạo cơ sở dữ liệu quan_ly_san_bong và 10 bảng dữ liệu nghiệp vụ
-- HỆ QUẢN TRỊ CSDL: MariaDB 10.11+ (InnoDB, utf8mb4_unicode_ci)
-- LƯU Ý: Script an toàn, không chứa DROP DATABASE / DROP TABLE, có thể chạy lại.
-- ============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

CREATE DATABASE IF NOT EXISTS quan_ly_san_bong
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE quan_ly_san_bong;

-- ----------------------------------------------------------------------------
-- 1. Bảng roles - Vai trò người dùng
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS roles (
    id INT NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255) DEFAULT NULL,
    CONSTRAINT pk_roles PRIMARY KEY (id),
    CONSTRAINT uk_roles_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. Bảng users - Tài khoản người dùng
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id INT NOT NULL AUTO_INCREMENT,
    role_id INT NOT NULL,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) DEFAULT NULL,
    phone VARCHAR(20) DEFAULT NULL,
    address VARCHAR(255) DEFAULT NULL,
    avatar VARCHAR(255) DEFAULT NULL,
    status ENUM('ACTIVE', 'INACTIVE', 'LOCKED') NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_users PRIMARY KEY (id),
    CONSTRAINT uk_users_username UNIQUE (username),
    CONSTRAINT uk_users_email UNIQUE (email),
    CONSTRAINT fk_users_role FOREIGN KEY (role_id)
        REFERENCES roles (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    INDEX idx_users_role_id (role_id),
    INDEX idx_users_status (status),
    INDEX idx_users_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. Bảng field_types - Loại sân bóng
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS field_types (
    id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    player_count INT NOT NULL,
    description TEXT DEFAULT NULL,
    status ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_field_types PRIMARY KEY (id),
    CONSTRAINT uk_field_types_name UNIQUE (name),
    CONSTRAINT chk_field_types_player_count CHECK (player_count > 0),
    INDEX idx_field_types_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. Bảng football_fields - Danh sách sân bóng
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS football_fields (
    id INT NOT NULL AUTO_INCREMENT,
    field_type_id INT NOT NULL,
    field_code VARCHAR(30) NOT NULL,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(255) DEFAULT NULL,
    description TEXT DEFAULT NULL,
    image_url VARCHAR(255) DEFAULT NULL,
    base_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    status ENUM('ACTIVE', 'MAINTENANCE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_football_fields PRIMARY KEY (id),
    CONSTRAINT uk_football_fields_code UNIQUE (field_code),
    CONSTRAINT uk_football_fields_name UNIQUE (name),
    CONSTRAINT fk_football_fields_type FOREIGN KEY (field_type_id)
        REFERENCES field_types (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_football_fields_base_price CHECK (base_price >= 0),
    INDEX idx_football_fields_type (field_type_id),
    INDEX idx_football_fields_status (status),
    INDEX idx_football_fields_type_status (field_type_id, status),
    INDEX idx_football_fields_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. Bảng time_slots - Khung giờ hoạt động
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS time_slots (
    id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_time_slots PRIMARY KEY (id),
    CONSTRAINT uk_time_slots_range UNIQUE (start_time, end_time),
    CONSTRAINT chk_time_slots_valid_range CHECK (end_time > start_time),
    INDEX idx_time_slots_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. Bảng field_prices - Bảng giá thuê theo sân, khung giờ và loại ngày
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS field_prices (
    id INT NOT NULL AUTO_INCREMENT,
    field_id INT NOT NULL,
    time_slot_id INT NOT NULL,
    day_type ENUM('WEEKDAY', 'WEEKEND') NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    status ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_field_prices PRIMARY KEY (id),
    CONSTRAINT uk_field_prices_slot_day UNIQUE (field_id, time_slot_id, day_type),
    CONSTRAINT fk_field_prices_field FOREIGN KEY (field_id)
        REFERENCES football_fields (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_field_prices_slot FOREIGN KEY (time_slot_id)
        REFERENCES time_slots (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_field_prices_price CHECK (price >= 0),
    INDEX idx_field_prices_slot (time_slot_id),
    INDEX idx_field_prices_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6b. Bảng pricing_rules - Bảng giá thuê chuẩn theo loại sân, khung giờ & loại ngày (Prompt 08)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pricing_rules (
    id INT NOT NULL AUTO_INCREMENT,
    field_type_id INT NOT NULL,
    time_slot_id INT NOT NULL,
    day_type ENUM('WEEKDAY', 'WEEKEND') NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    status ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_pricing_rules PRIMARY KEY (id),
    CONSTRAINT uk_pricing_rules_combo UNIQUE (field_type_id, time_slot_id, day_type),
    CONSTRAINT fk_pricing_rules_field_type FOREIGN KEY (field_type_id)
        REFERENCES field_types (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_pricing_rules_time_slot FOREIGN KEY (time_slot_id)
        REFERENCES time_slots (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_pricing_rules_price CHECK (price > 0),
    INDEX idx_pricing_rules_field_type (field_type_id),
    INDEX idx_pricing_rules_time_slot (time_slot_id),
    INDEX idx_pricing_rules_day_status (day_type, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 7. Bảng bookings - Đơn đặt sân
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bookings (
    id INT NOT NULL AUTO_INCREMENT,
    booking_code VARCHAR(30) NOT NULL,
    customer_id INT NOT NULL,
    confirmed_by INT DEFAULT NULL,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    status ENUM('PENDING', 'CONFIRMED', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    note TEXT DEFAULT NULL,
    cancel_reason VARCHAR(255) DEFAULT NULL,
    confirmed_at DATETIME DEFAULT NULL,
    cancelled_at DATETIME DEFAULT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_bookings PRIMARY KEY (id),
    CONSTRAINT uk_bookings_code UNIQUE (booking_code),
    CONSTRAINT fk_bookings_customer FOREIGN KEY (customer_id)
        REFERENCES users (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_bookings_confirmed_by FOREIGN KEY (confirmed_by)
        REFERENCES users (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_bookings_total_amount CHECK (total_amount >= 0),
    INDEX idx_bookings_customer (customer_id),
    INDEX idx_bookings_confirmed_by (confirmed_by),
    INDEX idx_bookings_status (status),
    INDEX idx_bookings_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 8. Bảng booking_details - Chi tiết từng khung giờ đặt sân (lưu lịch sử giá & giờ)
--    Lưu ý: Không đặt UNIQUE (field_id, booking_date, time_slot_id) trên bảng này
--    để cho phép đặt lại khung giờ sau khi đơn cũ đã CANCELLED; việc khóa trùng
--    đồng thời được kiểm soát chặt chẽ qua bảng booking_slot_locks.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS booking_details (
    id INT NOT NULL AUTO_INCREMENT,
    booking_id INT NOT NULL,
    field_id INT NOT NULL,
    time_slot_id INT NOT NULL,
    booking_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_booking_details PRIMARY KEY (id),
    CONSTRAINT fk_booking_details_booking FOREIGN KEY (booking_id)
        REFERENCES bookings (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_booking_details_field FOREIGN KEY (field_id)
        REFERENCES football_fields (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_booking_details_slot FOREIGN KEY (time_slot_id)
        REFERENCES time_slots (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_booking_details_time CHECK (end_time > start_time),
    CONSTRAINT chk_booking_details_unit_price CHECK (unit_price >= 0),
    INDEX idx_booking_details_schedule (field_id, booking_date, time_slot_id),
    INDEX idx_booking_details_date (booking_date),
    INDEX idx_booking_details_booking (booking_id),
    INDEX idx_booking_details_slot (time_slot_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 9. Bảng booking_slot_locks - Khóa lịch đặt sân chống đặt trùng đồng thời
--    Các đơn PENDING và CONFIRMED giữ bản ghi khóa tại bảng này.
--    Khi đơn chuyển sang CANCELLED, xóa khóa tại bảng này để giải phóng sân.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS booking_slot_locks (
    id INT NOT NULL AUTO_INCREMENT,
    booking_detail_id INT NOT NULL,
    field_id INT NOT NULL,
    booking_date DATE NOT NULL,
    time_slot_id INT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_booking_slot_locks PRIMARY KEY (id),
    CONSTRAINT uk_booking_slot_locks_detail UNIQUE (booking_detail_id),
    CONSTRAINT uk_booking_slot_locks_schedule UNIQUE (field_id, booking_date, time_slot_id),
    CONSTRAINT fk_booking_slot_locks_detail FOREIGN KEY (booking_detail_id)
        REFERENCES booking_details (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_booking_slot_locks_field FOREIGN KEY (field_id)
        REFERENCES football_fields (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_booking_slot_locks_slot FOREIGN KEY (time_slot_id)
        REFERENCES time_slots (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    INDEX idx_booking_slot_locks_date (booking_date),
    INDEX idx_booking_slot_locks_slot (time_slot_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 10. Bảng payments - Giao dịch thanh toán (hỗ trợ đặt cọc & thanh toán nhiều đợt)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS payments (
    id INT NOT NULL AUTO_INCREMENT,
    booking_id INT NOT NULL,
    payment_code VARCHAR(30) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_method ENUM('CASH', 'BANK_TRANSFER') NOT NULL,
    status ENUM('PENDING', 'PAID', 'FAILED', 'REFUNDED') NOT NULL DEFAULT 'PENDING',
    received_by INT DEFAULT NULL,
    transaction_reference VARCHAR(100) DEFAULT NULL,
    paid_at DATETIME DEFAULT NULL,
    note TEXT DEFAULT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_payments PRIMARY KEY (id),
    CONSTRAINT uk_payments_code UNIQUE (payment_code),
    CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id)
        REFERENCES bookings (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_payments_received_by FOREIGN KEY (received_by)
        REFERENCES users (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_payments_amount CHECK (amount > 0),
    INDEX idx_payments_booking (booking_id),
    INDEX idx_payments_received_by (received_by),
    INDEX idx_payments_status (status),
    INDEX idx_payments_paid_at (paid_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================================
-- DỰ ÁN: FootballFieldManagement - Website Quản Lý Sân Bóng
-- TẬP TIN: database/seed.sql
-- MÔ TẢ: Dữ liệu mẫu tiếng Việt phục vụ kiểm thử (Idempotent - chạy lại an toàn)
-- LƯU Ý BẢO MẬT: Toàn bộ mật khẩu được băm bằng BCrypt thực tế (cost=10).
--                Chỉ sử dụng tài khoản mẫu trong môi trường phát triển/kiểm thử.
-- ============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

USE quan_ly_san_bong;

-- ----------------------------------------------------------------------------
-- 1. Dữ liệu mặc định bảng roles (3 vai trò)
-- ----------------------------------------------------------------------------
INSERT INTO roles (code, name, description)
SELECT 'ADMIN', 'Quản trị viên', 'Quản trị toàn bộ hệ thống, tài khoản, sân bóng, bảng giá và thống kê doanh thu'
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE code = 'ADMIN');

INSERT INTO roles (code, name, description)
SELECT 'STAFF', 'Nhân viên', 'Tiếp nhận, xác nhận đơn đặt sân, kiểm tra lịch sân và ghi nhận thanh toán'
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE code = 'STAFF');

INSERT INTO roles (code, name, description)
SELECT 'CUSTOMER', 'Khách hàng', 'Tìm kiếm sân trống, đặt sân trực tuyến, theo dõi lịch sử và quản lý hồ sơ cá nhân'
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE code = 'CUSTOMER');

-- ----------------------------------------------------------------------------
-- 2. Dữ liệu mẫu bảng users (1 Admin, 2 Nhân viên, 5 Khách hàng - dữ liệu giả lập)
--    Mật khẩu thử nghiệm (đã băm bằng org.mindrot.jbcrypt.BCrypt cost=10):
--      - admin       : Admin@123
--      - staff01..02 : Staff@123
--      - khachhang01..05 : Customer@123
-- ----------------------------------------------------------------------------
INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'admin', '$2a$10$fHO54iId/FJ2VW6oOSPzTO2FMabM5GJprKX7rnWQ9RjY1Ao9GKXMG',
       'Quản trị viên Hệ thống', 'admin@football-demo.local', '0900000001',
       'Khu đô thị Đại học, Quận Cầu Giấy, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'ADMIN'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'admin');

INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'staff01', '$2a$10$6nKeDtwB5w3IDiYwIDoD7OCnCW547Wl3TYUKM.flkSCSa/qA/heO2',
       'Nhân viên Trực sân Ca Sáng', 'staff01@football-demo.local', '0900000002',
       'Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'STAFF'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'staff01');

INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'staff02', '$2a$10$ZwXuST03Raswb984WOY5x.s4/2Ud1Py/GuOnGSU1623lXpMUNXdGm',
       'Nhân viên Trực sân Ca Tối', 'staff02@football-demo.local', '0900000003',
       'Phường Mỹ Đình, Quận Nam Từ Liêm, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'STAFF'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'staff02');

INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'khachhang01', '$2a$10$YI2oiAKENTobLKRcd1uffuWKB8L2ErJ3VVdWDUm1BfxiR7NQLwvaS',
       'Khách hàng Thử nghiệm 01', 'khach01@football-demo.local', '0900000101',
       'Quận Cầu Giấy, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'CUSTOMER'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'khachhang01');

INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'khachhang02', '$2a$10$MbM0yvjB2VaZmFYNkyxpaup0cKXF2.uK7qvtkSrmmBxP8l6mvhrBa',
       'Khách hàng Thử nghiệm 02', 'khach02@football-demo.local', '0900000102',
       'Quận Đống Đa, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'CUSTOMER'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'khachhang02');

INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'khachhang03', '$2a$10$VRTVxGXuKzAWIZojn7jBremEDVZfOrotNXtBgLAhvwkSsPeINvHNS',
       'Khách hàng Thử nghiệm 03', 'khach03@football-demo.local', '0900000103',
       'Quận Thanh Xuân, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'CUSTOMER'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'khachhang03');

INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'khachhang04', '$2a$10$Q5myyYkVMpIwjDPSHsDa4uPQ6StWCH7Kncz37FQm9L5KFQJwwSZMS',
       'Khách hàng Thử nghiệm 04', 'khach04@football-demo.local', '0900000104',
       'Quận Bắc Từ Liêm, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'CUSTOMER'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'khachhang04');

INSERT INTO users (role_id, username, password_hash, full_name, email, phone, address, status)
SELECT r.id, 'khachhang05', '$2a$10$E/Vbh6bImphyftw/y42O6OKo7facczYg30IH2kxd0z4kKGPlyMY4i',
       'Khách hàng Thử nghiệm 05', 'khach05@football-demo.local', '0900000105',
       'Quận Hoàng Mai, Hà Nội', 'ACTIVE'
FROM roles r
WHERE r.code = 'CUSTOMER'
  AND NOT EXISTS (SELECT 1 FROM users WHERE username = 'khachhang05');

-- ----------------------------------------------------------------------------
-- 3. Dữ liệu mẫu bảng field_types (3 loại sân bóng)
-- ----------------------------------------------------------------------------
INSERT INTO field_types (name, player_count, description, status)
SELECT 'Sân bóng 5 người', 5, 'Sân cỏ nhân tạo mini kích thước 20m x 40m, phù hợp giao hữu nhóm nhỏ và tập luyện kỹ thuật.', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM field_types WHERE name = 'Sân bóng 5 người');

INSERT INTO field_types (name, player_count, description, status)
SELECT 'Sân bóng 7 người', 7, 'Sân cỏ nhân tạo tiêu chuẩn phong trào kích thước 30m x 50m, hệ thống đèn LED chiếu sáng ban đêm.', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM field_types WHERE name = 'Sân bóng 7 người');

INSERT INTO field_types (name, player_count, description, status)
SELECT 'Sân bóng 11 người', 11, 'Sân bóng tiêu chuẩn thi đấu phong trào lớn và giải sinh viên, có khán đài và khu kỹ thuật.', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM field_types WHERE name = 'Sân bóng 11 người');

-- ----------------------------------------------------------------------------
-- 4. Dữ liệu mẫu bảng football_fields (8 sân bóng)
-- ----------------------------------------------------------------------------
INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN5-01', 'Sân 5A - Khu A', 'Khu A - Gần cổng chính', 'Mặt cỏ nhân tạo mới thay, thoát nước nhanh, đèn LED chống chói.', '/assets/images/field-5a.jpg', 180000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 5 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN5-01');

INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN5-02', 'Sân 5B - Khu A', 'Khu A - Cạnh căn tin', 'Sân thoáng mát, lưới chắn bóng cao 8m an toàn.', '/assets/images/field-5b.jpg', 180000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 5 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN5-02');

INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN5-03', 'Sân 5C - Khu B', 'Khu B - Dãy phía Đông', 'Sân cỏ nhân tạo tiêu chuẩn, có ghế nghỉ có mái che cho đội dự bị.', '/assets/images/field-5c.jpg', 200000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 5 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN5-03');

INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN5-04', 'Sân 5D - Khu B', 'Khu B - Cuối dãy phía Đông', 'Đang bảo dưỡng định kỳ mặt cỏ và bảo trì hệ thống đèn pha.', '/assets/images/field-5d.jpg', 160000.00, 'MAINTENANCE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 5 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN5-04');

INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN7-01', 'Sân 7A - Khu Trung Tâm', 'Khu Trung Tâm - Sân số 1', 'Sân 7 người chất lượng cao, cỏ dày êm chân, thích hợp đá giải nội bộ.', '/assets/images/field-7a.jpg', 350000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 7 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN7-01');

INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN7-02', 'Sân 7B - Khu Trung Tâm', 'Khu Trung Tâm - Sân số 2', 'Sân 7 người rộng rãi, hệ thống chiếu sáng công suất cao cho khung giờ tối.', '/assets/images/field-7b.jpg', 350000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 7 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN7-02');

INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN7-03', 'Sân 7C - Khu C', 'Khu C - Cạnh bãi đỗ xe', 'Sân 7 người giá ưu đãi cho sinh viên và câu lạc bộ phong trào.', '/assets/images/field-7c.jpg', 320000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 7 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN7-03');

INSERT INTO football_fields (field_type_id, field_code, name, location, description, image_url, base_price, status)
SELECT ft.id, 'SAN11-01', 'Sân 11 Tiêu Chuẩn - Khu Sân Lớn', 'Khu Sân Lớn Trung Tâm', 'Sân 11 người ghép từ cụm sân lớn, có khu vực khán đài mini và bảng điểm.', '/assets/images/field-11a.jpg', 700000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.name = 'Sân bóng 11 người'
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE field_code = 'SAN11-01');

-- Bổ sung 7 sân bóng mẫu phục vụ Quản lý sân bóng (Prompt 07) nếu chưa tồn tại
INSERT INTO football_fields (field_type_id, field_code, name, description, image_url, base_price, status)
SELECT ft.id, 'S001', 'Sân A1',
       'Sân bóng 5 người cỏ nhân tạo tiêu chuẩn, hệ thống thoát nước tốt và đèn LED chiếu sáng buổi tối.',
       NULL, 180000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.player_count = 5
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE UPPER(field_code) = 'S001' OR LOWER(name) = LOWER('Sân A1'))
ORDER BY ft.id ASC
LIMIT 1;

INSERT INTO football_fields (field_type_id, field_code, name, description, image_url, base_price, status)
SELECT ft.id, 'S002', 'Sân A2',
       'Sân bóng 5 người mặt cỏ êm chân, lưới chắn bóng cao an toàn, khu vực nghỉ có mái che.',
       NULL, 180000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.player_count = 5
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE UPPER(field_code) = 'S002' OR LOWER(name) = LOWER('Sân A2'))
ORDER BY ft.id ASC
LIMIT 1;

INSERT INTO football_fields (field_type_id, field_code, name, description, image_url, base_price, status)
SELECT ft.id, 'S003', 'Sân A3',
       'Sân bóng 5 người đang bảo dưỡng định kỳ mặt cỏ nhân tạo và kiểm tra hệ thống chiếu sáng.',
       NULL, 180000.00, 'MAINTENANCE'
FROM field_types ft
WHERE ft.player_count = 5
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE UPPER(field_code) = 'S003' OR LOWER(name) = LOWER('Sân A3'))
ORDER BY ft.id ASC
LIMIT 1;

INSERT INTO football_fields (field_type_id, field_code, name, description, image_url, base_price, status)
SELECT ft.id, 'S004', 'Sân B1',
       'Sân bóng 7 người kích thước tiêu chuẩn phong trào, phù hợp thi đấu giao hữu câu lạc bộ.',
       NULL, 350000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.player_count = 7
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE UPPER(field_code) = 'S004' OR LOWER(name) = LOWER('Sân B1'))
ORDER BY ft.id ASC
LIMIT 1;

INSERT INTO football_fields (field_type_id, field_code, name, description, image_url, base_price, status)
SELECT ft.id, 'S005', 'Sân B2',
       'Sân bóng 7 người rộng thoáng, hệ thống đèn pha công suất cao phục vụ khung giờ tối.',
       NULL, 350000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.player_count = 7
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE UPPER(field_code) = 'S005' OR LOWER(name) = LOWER('Sân B2'))
ORDER BY ft.id ASC
LIMIT 1;

INSERT INTO football_fields (field_type_id, field_code, name, description, image_url, base_price, status)
SELECT ft.id, 'S006', 'Sân C1',
       'Sân bóng 11 người tiêu chuẩn thi đấu giải sinh viên và giao hữu doanh nghiệp, có khu kỹ thuật.',
       NULL, 700000.00, 'ACTIVE'
FROM field_types ft
WHERE ft.player_count = 11
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE UPPER(field_code) = 'S006' OR LOWER(name) = LOWER('Sân C1'))
ORDER BY ft.id ASC
LIMIT 1;

INSERT INTO football_fields (field_type_id, field_code, name, description, image_url, base_price, status)
SELECT ft.id, 'S007', 'Sân C2',
       'Sân bóng 11 người dự phòng hiện đang tạm ngừng khai thác đặt lịch công khai.',
       NULL, 700000.00, 'INACTIVE'
FROM field_types ft
WHERE ft.player_count = 11
  AND NOT EXISTS (SELECT 1 FROM football_fields WHERE UPPER(field_code) = 'S007' OR LOWER(name) = LOWER('Sân C2'))
ORDER BY ft.id ASC
LIMIT 1;

-- ----------------------------------------------------------------------------
-- 5. Dữ liệu mẫu bảng time_slots (16 khung giờ 60 phút từ 06:00 đến 22:00)
-- ----------------------------------------------------------------------------
INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 01 (06:00 - 07:00)', '06:00:00', '07:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '06:00:00' AND end_time = '07:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 02 (07:00 - 08:00)', '07:00:00', '08:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '07:00:00' AND end_time = '08:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 03 (08:00 - 09:00)', '08:00:00', '09:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '08:00:00' AND end_time = '09:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 04 (09:00 - 10:00)', '09:00:00', '10:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '09:00:00' AND end_time = '10:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 05 (10:00 - 11:00)', '10:00:00', '11:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '10:00:00' AND end_time = '11:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 06 (11:00 - 12:00)', '11:00:00', '12:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '11:00:00' AND end_time = '12:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 07 (12:00 - 13:00)', '12:00:00', '13:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '12:00:00' AND end_time = '13:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 08 (13:00 - 14:00)', '13:00:00', '14:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '13:00:00' AND end_time = '14:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 09 (14:00 - 15:00)', '14:00:00', '15:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '14:00:00' AND end_time = '15:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 10 (15:00 - 16:00)', '15:00:00', '16:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '15:00:00' AND end_time = '16:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 11 (16:00 - 17:00)', '16:00:00', '17:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '16:00:00' AND end_time = '17:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 12 (17:00 - 18:00)', '17:00:00', '18:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '17:00:00' AND end_time = '18:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 13 (18:00 - 19:00)', '18:00:00', '19:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '18:00:00' AND end_time = '19:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 14 (19:00 - 20:00)', '19:00:00', '20:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '19:00:00' AND end_time = '20:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 15 (20:00 - 21:00)', '20:00:00', '21:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '20:00:00' AND end_time = '21:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 16 (21:00 - 22:00)', '21:00:00', '22:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time = '21:00:00' AND end_time = '22:00:00');

-- ----------------------------------------------------------------------------
-- 6. Dữ liệu mẫu bảng field_prices (Bảng giá ngày thường WEEKDAY & cuối tuần WEEKEND)
--    Các khung giờ trưa (09:00-16:00) ngày thường nếu không khai báo riêng sẽ dùng
--    base_price của sân. Giá giờ vàng buổi tối (17:00-21:00) và cuối tuần có mức riêng:
--      - Sân 5 người : 150.000 - 300.000 VNĐ/giờ
--      - Sân 7 người : 300.000 - 500.000 VNĐ/giờ
--      - Sân 11 người: 600.000 - 1.000.000 VNĐ/giờ
-- ----------------------------------------------------------------------------

-- 6.1. Giá khung giờ sáng sớm (06:00 - 09:00) cho các sân đang hoạt động
INSERT INTO field_prices (field_id, time_slot_id, day_type, price, status)
SELECT f.id, ts.id, 'WEEKDAY',
       CASE
           WHEN f.field_code LIKE 'SAN5-%'  THEN 150000.00
           WHEN f.field_code LIKE 'SAN7-%'  THEN 300000.00
           WHEN f.field_code LIKE 'SAN11-%' THEN 600000.00
       END,
       'ACTIVE'
FROM football_fields f
CROSS JOIN time_slots ts
WHERE f.status = 'ACTIVE'
  AND ts.start_time >= '06:00:00' AND ts.start_time < '09:00:00'
  AND NOT EXISTS (
      SELECT 1 FROM field_prices fp
      WHERE fp.field_id = f.id AND fp.time_slot_id = ts.id AND fp.day_type = 'WEEKDAY'
  );

INSERT INTO field_prices (field_id, time_slot_id, day_type, price, status)
SELECT f.id, ts.id, 'WEEKEND',
       CASE
           WHEN f.field_code LIKE 'SAN5-%'  THEN 200000.00
           WHEN f.field_code LIKE 'SAN7-%'  THEN 380000.00
           WHEN f.field_code LIKE 'SAN11-%' THEN 750000.00
       END,
       'ACTIVE'
FROM football_fields f
CROSS JOIN time_slots ts
WHERE f.status = 'ACTIVE'
  AND ts.start_time >= '06:00:00' AND ts.start_time < '09:00:00'
  AND NOT EXISTS (
      SELECT 1 FROM field_prices fp
      WHERE fp.field_id = f.id AND fp.time_slot_id = ts.id AND fp.day_type = 'WEEKEND'
  );

-- 6.2. Giá khung giờ chiều & giờ vàng buổi tối (16:00 - 22:00) ngày thường (WEEKDAY)
INSERT INTO field_prices (field_id, time_slot_id, day_type, price, status)
SELECT f.id, ts.id, 'WEEKDAY',
       CASE
           WHEN f.field_code IN ('SAN5-01', 'SAN5-02') AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 250000.00
           WHEN f.field_code = 'SAN5-03'               AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 260000.00
           WHEN f.field_code LIKE 'SAN5-%'                                                                  THEN 210000.00
           WHEN f.field_code IN ('SAN7-01', 'SAN7-02') AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 450000.00
           WHEN f.field_code = 'SAN7-03'               AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 420000.00
           WHEN f.field_code LIKE 'SAN7-%'                                                                  THEN 360000.00
           WHEN f.field_code = 'SAN11-01'              AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 900000.00
           ELSE 800000.00
       END,
       'ACTIVE'
FROM football_fields f
CROSS JOIN time_slots ts
WHERE f.status = 'ACTIVE'
  AND ts.start_time >= '16:00:00' AND ts.start_time <= '21:00:00'
  AND NOT EXISTS (
      SELECT 1 FROM field_prices fp
      WHERE fp.field_id = f.id AND fp.time_slot_id = ts.id AND fp.day_type = 'WEEKDAY'
  );

-- 6.3. Giá khung giờ chiều & giờ vàng buổi tối (16:00 - 22:00) cuối tuần (WEEKEND)
INSERT INTO field_prices (field_id, time_slot_id, day_type, price, status)
SELECT f.id, ts.id, 'WEEKEND',
       CASE
           WHEN f.field_code IN ('SAN5-01', 'SAN5-02') AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 280000.00
           WHEN f.field_code = 'SAN5-03'               AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 300000.00
           WHEN f.field_code LIKE 'SAN5-%'                                                                  THEN 240000.00
           WHEN f.field_code = 'SAN7-01'               AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 500000.00
           WHEN f.field_code = 'SAN7-02'               AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 480000.00
           WHEN f.field_code = 'SAN7-03'               AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 450000.00
           WHEN f.field_code LIKE 'SAN7-%'                                                                  THEN 400000.00
           WHEN f.field_code = 'SAN11-01'              AND ts.start_time BETWEEN '17:00:00' AND '20:00:00' THEN 950000.00
           ELSE 850000.00
       END,
       'ACTIVE'
FROM football_fields f
CROSS JOIN time_slots ts
WHERE f.status = 'ACTIVE'
  AND ts.start_time >= '16:00:00' AND ts.start_time <= '21:00:00'
  AND NOT EXISTS (
      SELECT 1 FROM field_prices fp
      WHERE fp.field_id = f.id AND fp.time_slot_id = ts.id AND fp.day_type = 'WEEKEND'
  );

-- ----------------------------------------------------------------------------
-- 6b. Dữ liệu mẫu bảng pricing_rules theo Loại sân, Khung giờ & Loại ngày (Prompt 08)
--     Giờ cao điểm mẫu: 17:00 - 21:00
-- ----------------------------------------------------------------------------
INSERT INTO pricing_rules (field_type_id, time_slot_id, day_type, price, status)
SELECT ft.id,
       ts.id,
       'WEEKDAY',
       CASE
           WHEN ft.player_count = 5 AND ts.start_time >= '17:00:00' AND ts.end_time <= '21:00:00' THEN 250000.00
           WHEN ft.player_count = 5 THEN 150000.00
           WHEN ft.player_count = 7 AND ts.start_time >= '17:00:00' AND ts.end_time <= '21:00:00' THEN 450000.00
           WHEN ft.player_count = 7 THEN 300000.00
           WHEN ft.player_count = 11 AND ts.start_time >= '17:00:00' AND ts.end_time <= '21:00:00' THEN 700000.00
           ELSE 500000.00
       END,
       'ACTIVE'
FROM field_types ft
CROSS JOIN time_slots ts
WHERE ft.player_count IN (5, 7, 11)
  AND NOT EXISTS (
      SELECT 1 FROM pricing_rules pr
      WHERE pr.field_type_id = ft.id
        AND pr.time_slot_id = ts.id
        AND pr.day_type = 'WEEKDAY'
  );

INSERT INTO pricing_rules (field_type_id, time_slot_id, day_type, price, status)
SELECT ft.id,
       ts.id,
       'WEEKEND',
       CASE
           WHEN ft.player_count = 5 AND ts.start_time >= '17:00:00' AND ts.end_time <= '21:00:00' THEN 300000.00
           WHEN ft.player_count = 5 THEN 200000.00
           WHEN ft.player_count = 7 AND ts.start_time >= '17:00:00' AND ts.end_time <= '21:00:00' THEN 500000.00
           WHEN ft.player_count = 7 THEN 350000.00
           WHEN ft.player_count = 11 AND ts.start_time >= '17:00:00' AND ts.end_time <= '21:00:00' THEN 800000.00
           ELSE 600000.00
       END,
       'ACTIVE'
FROM field_types ft
CROSS JOIN time_slots ts
WHERE ft.player_count IN (5, 7, 11)
  AND NOT EXISTS (
      SELECT 1 FROM pricing_rules pr
      WHERE pr.field_type_id = ft.id
        AND pr.time_slot_id = ts.id
        AND pr.day_type = 'WEEKEND'
  );

-- ----------------------------------------------------------------------------
-- 7. Dữ liệu mẫu bảng bookings (6 đơn đặt sân với đủ 4 trạng thái)
--    Tổng tiền khớp chính xác 100% với tổng unit_price trong booking_details.
-- ----------------------------------------------------------------------------

-- Đơn 1: COMPLETED (2 ca tối ngày thường sân SAN5-01 = 250.000 + 250.000 = 500.000)
INSERT INTO bookings (booking_code, customer_id, confirmed_by, total_amount, status, note, confirmed_at, created_at)
SELECT 'BK2026120001', c.id, s.id, 500000.00, 'COMPLETED',
       'Đặt sân giao hữu câu lạc bộ sinh viên khoa CNTT (2 tiếng liên tiếp)',
       '2026-12-03 10:15:00', '2026-12-03 09:45:00'
FROM users c
JOIN users s ON s.username = 'staff01'
WHERE c.username = 'khachhang01'
  AND NOT EXISTS (SELECT 1 FROM bookings WHERE booking_code = 'BK2026120001');

-- Đơn 2: COMPLETED (1 ca tối cuối tuần sân SAN7-01 = 500.000)
INSERT INTO bookings (booking_code, customer_id, confirmed_by, total_amount, status, note, confirmed_at, created_at)
SELECT 'BK2026120002', c.id, s.id, 500000.00, 'COMPLETED',
       'Đội bóng lớp K67 đặt sân cuối tuần, mượn thêm áo bib phân đội',
       '2026-12-04 14:20:00', '2026-12-04 13:50:00'
FROM users c
JOIN users s ON s.username = 'staff02'
WHERE c.username = 'khachhang02'
  AND NOT EXISTS (SELECT 1 FROM bookings WHERE booking_code = 'BK2026120002');

-- Đơn 3: CONFIRMED (2 ca tối cuối tuần sân SAN7-02 = 480.000 + 480.000 = 960.000)
INSERT INTO bookings (booking_code, customer_id, confirmed_by, total_amount, status, note, confirmed_at, created_at)
SELECT 'BK2026120003', c.id, s.id, 960000.00, 'CONFIRMED',
       'Đặt 2 khung giờ tối thứ Bảy tổ chức vòng bảng giải mini',
       '2026-12-08 16:00:00', '2026-12-08 15:10:00'
FROM users c
JOIN users s ON s.username = 'staff01'
WHERE c.username = 'khachhang03'
  AND NOT EXISTS (SELECT 1 FROM bookings WHERE booking_code = 'BK2026120003');

-- Đơn 4: CONFIRMED (2 ca chiều tối Chủ nhật sân SAN11-01 = 850.000 + 950.000 = 1.800.000)
INSERT INTO bookings (booking_code, customer_id, confirmed_by, total_amount, status, note, confirmed_at, created_at)
SELECT 'BK2026120004', c.id, a.id, 1800000.00, 'CONFIRMED',
       'Trận chung kết giao hữu liên chi đoàn trên sân 11 người',
       '2026-12-09 09:30:00', '2026-12-09 08:45:00'
FROM users c
JOIN users a ON a.username = 'admin'
WHERE c.username = 'khachhang04'
  AND NOT EXISTS (SELECT 1 FROM bookings WHERE booking_code = 'BK2026120004');

-- Đơn 5: PENDING (1 ca tối thứ Hai sân SAN5-02 = 250.000, đang chờ nhân viên xác nhận)
INSERT INTO bookings (booking_code, customer_id, confirmed_by, total_amount, status, note, created_at)
SELECT 'BK2026120005', c.id, NULL, 250000.00, 'PENDING',
       'Nhờ sân chuẩn bị sẵn 2 quả bóng thi đấu tiêu chuẩn số 4',
       '2026-12-09 19:20:00'
FROM users c
WHERE c.username = 'khachhang05'
  AND NOT EXISTS (SELECT 1 FROM bookings WHERE booking_code = 'BK2026120005');

-- Đơn 6: CANCELLED (1 ca tối thứ Sáu sân SAN5-03 = 260.000, đã hủy và giải phóng khóa lịch)
INSERT INTO bookings (booking_code, customer_id, confirmed_by, total_amount, status, note, cancel_reason, cancelled_at, created_at)
SELECT 'BK2026120006', c.id, NULL, 260000.00, 'CANCELLED',
       'Đặt sân tập thể lực cuối tuần',
       'Khách hàng báo hủy lịch trước 48 giờ theo đúng quy định hoàn cọc',
       '2026-12-09 11:00:00', '2026-12-07 20:00:00'
FROM users c
WHERE c.username = 'khachhang01'
  AND NOT EXISTS (SELECT 1 FROM bookings WHERE booking_code = 'BK2026120006');

-- ----------------------------------------------------------------------------
-- 8. Dữ liệu mẫu bảng booking_details (9 dòng chi tiết đặt sân, không trùng lịch)
-- ----------------------------------------------------------------------------

-- Chi tiết BK2026120001 (2 ca ngày 2026-12-04 trên SAN5-01)
INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-04', ts.start_time, ts.end_time, 250000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN5-01'
JOIN time_slots ts ON ts.start_time = '17:00:00'
WHERE b.booking_code = 'BK2026120001'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-04'
  );

INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-04', ts.start_time, ts.end_time, 250000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN5-01'
JOIN time_slots ts ON ts.start_time = '18:00:00'
WHERE b.booking_code = 'BK2026120001'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-04'
  );

-- Chi tiết BK2026120002 (1 ca Chủ nhật 2026-12-06 trên SAN7-01)
INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-06', ts.start_time, ts.end_time, 500000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN7-01'
JOIN time_slots ts ON ts.start_time = '18:00:00'
WHERE b.booking_code = 'BK2026120002'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-06'
  );

-- Chi tiết BK2026120003 (2 ca thứ Bảy 2026-12-12 trên SAN7-02)
INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-12', ts.start_time, ts.end_time, 480000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN7-02'
JOIN time_slots ts ON ts.start_time = '17:00:00'
WHERE b.booking_code = 'BK2026120003'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-12'
  );

INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-12', ts.start_time, ts.end_time, 480000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN7-02'
JOIN time_slots ts ON ts.start_time = '18:00:00'
WHERE b.booking_code = 'BK2026120003'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-12'
  );

-- Chi tiết BK2026120004 (2 ca Chủ nhật 2026-12-13 trên SAN11-01)
INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-13', ts.start_time, ts.end_time, 850000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN11-01'
JOIN time_slots ts ON ts.start_time = '16:00:00'
WHERE b.booking_code = 'BK2026120004'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-13'
  );

INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-13', ts.start_time, ts.end_time, 950000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN11-01'
JOIN time_slots ts ON ts.start_time = '17:00:00'
WHERE b.booking_code = 'BK2026120004'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-13'
  );

-- Chi tiết BK2026120005 (1 ca thứ Hai 2026-12-14 trên SAN5-02)
INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-14', ts.start_time, ts.end_time, 250000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN5-02'
JOIN time_slots ts ON ts.start_time = '19:00:00'
WHERE b.booking_code = 'BK2026120005'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-14'
  );

-- Chi tiết BK2026120006 (1 ca thứ Sáu 2026-12-11 trên SAN5-03 - đơn đã CANCELLED)
INSERT INTO booking_details (booking_id, field_id, time_slot_id, booking_date, start_time, end_time, unit_price)
SELECT b.id, f.id, ts.id, '2026-12-11', ts.start_time, ts.end_time, 260000.00
FROM bookings b
JOIN football_fields f ON f.field_code = 'SAN5-03'
JOIN time_slots ts ON ts.start_time = '20:00:00'
WHERE b.booking_code = 'BK2026120006'
  AND NOT EXISTS (
      SELECT 1 FROM booking_details bd
      WHERE bd.booking_id = b.id AND bd.field_id = f.id AND bd.time_slot_id = ts.id AND bd.booking_date = '2026-12-11'
  );

-- ----------------------------------------------------------------------------
-- 9. Dữ liệu mẫu bảng booking_slot_locks (5 khóa lịch cho các đơn PENDING & CONFIRMED)
--    Lưu ý: Đơn CANCELLED không giữ khóa lịch để giải phóng sân cho khách khác đặt.
-- ----------------------------------------------------------------------------
INSERT INTO booking_slot_locks (booking_detail_id, field_id, booking_date, time_slot_id)
SELECT bd.id, bd.field_id, bd.booking_date, bd.time_slot_id
FROM booking_details bd
JOIN bookings b ON b.id = bd.booking_id
WHERE b.status IN ('PENDING', 'CONFIRMED')
  AND NOT EXISTS (
      SELECT 1 FROM booking_slot_locks bsl
      WHERE bsl.booking_detail_id = bd.id
  );

-- ----------------------------------------------------------------------------
-- 10. Dữ liệu mẫu bảng payments (8 giao dịch thanh toán: đủ tiền, cọc + phần còn lại, chờ duyệt, lỗi, hoàn tiền)
-- ----------------------------------------------------------------------------

-- Thanh toán toàn bộ tiền mặt cho BK2026120001
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120001', 500000.00, 'CASH', 'PAID', s.id, NULL, '2026-12-04 19:05:00',
       'Thanh toán toàn bộ tiền sân bằng tiền mặt tại quầy sau trận đấu'
FROM bookings b
JOIN users s ON s.username = 'staff01'
WHERE b.booking_code = 'BK2026120001'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120001');

-- Thanh toán đợt 1 (tiền cọc chuyển khoản) cho BK2026120002
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120002', 200000.00, 'BANK_TRANSFER', 'PAID', s.id, 'FT26340001289', '2026-12-04 14:15:00',
       'Chuyển khoản đặt cọc giữ sân cuối tuần'
FROM bookings b
JOIN users s ON s.username = 'staff02'
WHERE b.booking_code = 'BK2026120002'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120002');

-- Thanh toán đợt 2 (phần tiền còn lại bằng tiền mặt) cho BK2026120002
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120003', 300000.00, 'CASH', 'PAID', s.id, NULL, '2026-12-06 19:10:00',
       'Thanh toán phần tiền sân còn lại tại quầy'
FROM bookings b
JOIN users s ON s.username = 'staff02'
WHERE b.booking_code = 'BK2026120002'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120003');

-- Thanh toán tiền cọc chuyển khoản cho BK2026120003 (CONFIRMED)
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120004', 300000.00, 'BANK_TRANSFER', 'PAID', s.id, 'FT26342008451', '2026-12-08 15:55:00',
       'Đặt cọc giữ 2 ca sân tối thứ Bảy'
FROM bookings b
JOIN users s ON s.username = 'staff01'
WHERE b.booking_code = 'BK2026120003'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120004');

-- Thanh toán tiền cọc 50% cho BK2026120004 (CONFIRMED sân 11 người)
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120005', 900000.00, 'BANK_TRANSFER', 'PAID', a.id, 'FT26343009912', '2026-12-09 09:20:00',
       'Đặt cọc 50% chi phí thuê sân 11 người'
FROM bookings b
JOIN users a ON a.username = 'admin'
WHERE b.booking_code = 'BK2026120004'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120005');

-- Giao dịch lỗi (FAILED - không được tính vào doanh thu) cho BK2026120005
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120006', 100000.00, 'BANK_TRANSFER', 'FAILED', NULL, 'ERR26343011200', NULL,
       'Khách nhập sai nội dung đối soát lần đầu, giao dịch không hợp lệ'
FROM bookings b
WHERE b.booking_code = 'BK2026120005'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120006');

-- Giao dịch chờ xác nhận (PENDING) cho BK2026120005
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120007', 100000.00, 'BANK_TRANSFER', 'PENDING', NULL, 'FT26343011588', NULL,
       'Khách hàng đã báo chuyển khoản cọc, chờ nhân viên kiểm tra sao kê'
FROM bookings b
WHERE b.booking_code = 'BK2026120005'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120007');

-- Giao dịch hoàn tiền cọc (REFUNDED) cho đơn đã hủy BK2026120006
INSERT INTO payments (booking_id, payment_code, amount, payment_method, status, received_by, transaction_reference, paid_at, note)
SELECT b.id, 'PAY2026120008', 100000.00, 'BANK_TRANSFER', 'REFUNDED', s.id, 'RF26343004110', '2026-12-09 11:15:00',
       'Hoàn trả tiền cọc do khách hủy đơn đúng quy định trước 48 giờ'
FROM bookings b
JOIN users s ON s.username = 'staff01'
WHERE b.booking_code = 'BK2026120006'
  AND NOT EXISTS (SELECT 1 FROM payments WHERE payment_code = 'PAY2026120008');
