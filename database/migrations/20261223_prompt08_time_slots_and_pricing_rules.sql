-- ============================================================================
-- DỰ ÁN: FootballFieldManagement - Website Quản Lý Sân Bóng (Football Arena)
-- TẬP TIN: database/migrations/20261223_prompt08_time_slots_and_pricing_rules.sql
-- MÔ TẢ: Migration đảm bảo bảng time_slots (16 khung giờ 06:00 - 22:00) và tạo bảng
--        pricing_rules (bảng giá thuê theo loại sân, khung giờ và loại ngày WEEKDAY/WEEKEND)
--        cùng dữ liệu mẫu chuẩn Prompt 08 (Idempotent - không xóa bảng hay dữ liệu cũ).
-- ============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

USE quan_ly_san_bong;

-- 1. Đảm bảo bảng time_slots tồn tại đúng cấu trúc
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

-- 2. Đảm bảo đủ 16 khung giờ mẫu 60 phút từ 06:00 đến 22:00 (chỉ thêm nếu chưa có khung chồng lấn)
INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 01 (06:00 - 07:00)', '06:00:00', '07:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '07:00:00' AND end_time > '06:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 02 (07:00 - 08:00)', '07:00:00', '08:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '08:00:00' AND end_time > '07:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 03 (08:00 - 09:00)', '08:00:00', '09:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '09:00:00' AND end_time > '08:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 04 (09:00 - 10:00)', '09:00:00', '10:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '10:00:00' AND end_time > '09:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 05 (10:00 - 11:00)', '10:00:00', '11:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '11:00:00' AND end_time > '10:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 06 (11:00 - 12:00)', '11:00:00', '12:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '12:00:00' AND end_time > '11:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 07 (12:00 - 13:00)', '12:00:00', '13:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '13:00:00' AND end_time > '12:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 08 (13:00 - 14:00)', '13:00:00', '14:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '14:00:00' AND end_time > '13:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 09 (14:00 - 15:00)', '14:00:00', '15:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '15:00:00' AND end_time > '14:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 10 (15:00 - 16:00)', '15:00:00', '16:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '16:00:00' AND end_time > '15:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 11 (16:00 - 17:00)', '16:00:00', '17:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '17:00:00' AND end_time > '16:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 12 (17:00 - 18:00)', '17:00:00', '18:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '18:00:00' AND end_time > '17:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 13 (18:00 - 19:00)', '18:00:00', '19:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '19:00:00' AND end_time > '18:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 14 (19:00 - 20:00)', '19:00:00', '20:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '20:00:00' AND end_time > '19:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 15 (20:00 - 21:00)', '20:00:00', '21:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '21:00:00' AND end_time > '20:00:00');

INSERT INTO time_slots (name, start_time, end_time, status)
SELECT 'Ca 16 (21:00 - 22:00)', '21:00:00', '22:00:00', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM time_slots WHERE start_time < '22:00:00' AND end_time > '21:00:00');

-- 3. Tạo bảng pricing_rules (Bảng giá thuê theo loại sân, khung giờ và loại ngày)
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

-- 4. Chèn dữ liệu bảng giá mẫu Prompt 08 (Giờ cao điểm: 17:00 - 21:00; lấy ID động từ DB)
-- 4.1. Giá Ngày thường (WEEKDAY: Thứ 2 - Thứ 6)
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

-- 4.2. Giá Cuối tuần (WEEKEND: Thứ 7 & Chủ Nhật)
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
