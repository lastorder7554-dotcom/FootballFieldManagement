-- ============================================================================
-- DỰ ÁN: FootballFieldManagement - Website Quản Lý Sân Bóng (Football Arena)
-- TẬP TIN: database/migrations/20261215_prompt07_football_fields.sql
-- MÔ TẢ: Migration bổ sung ràng buộc UNIQUE tên sân, giá trị mặc định base_price,
--        chỉ mục tìm kiếm và dữ liệu sân mẫu Prompt 07 (Idempotent - không xóa dữ liệu cũ)
-- ============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

USE quan_ly_san_bong;

-- 1. Đảm bảo cột base_price có giá trị mặc định 0.00 khi thêm sân mới ở Prompt 07
--    (Bảng giá chi tiết sẽ được cấu hình tại Prompt 08, giữ nguyên toàn bộ giá cũ)
ALTER TABLE football_fields
    MODIFY COLUMN base_price DECIMAL(12,2) NOT NULL DEFAULT 0.00;

-- 2. Kiểm tra trùng tên sân hiện có trước khi tạo ràng buộc UNIQUE cho cột name:
--    Nếu trong dữ liệu cũ vô tình có bản ghi trùng tên, nối thêm hậu tố mã sân để không mất dữ liệu
UPDATE football_fields f1
INNER JOIN football_fields f2
    ON LOWER(f1.name) = LOWER(f2.name) AND f1.id > f2.id
SET f1.name = CONCAT(f1.name, ' (', f1.field_code, ')');

-- 3. Bổ sung ràng buộc UNIQUE cho tên sân bóng và chỉ mục kết hợp (field_type_id, status)
CREATE UNIQUE INDEX IF NOT EXISTS uk_football_fields_name
    ON football_fields (name);

CREATE INDEX IF NOT EXISTS idx_football_fields_type_status
    ON football_fields (field_type_id, status);

-- 4. Bổ sung dữ liệu sân mẫu Prompt 07 (lấy ID loại sân động từ bảng field_types, không thêm trùng)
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
