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
