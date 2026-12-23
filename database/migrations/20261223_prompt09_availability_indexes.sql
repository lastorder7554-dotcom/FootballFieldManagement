-- ============================================================================
-- DỰ ÁN: FootballFieldManagement - Website Quản Lý Sân Bóng (Football Arena)
-- TẬP TIN: database/migrations/20261223_prompt09_availability_indexes.sql
-- MÔ TẢ: Bổ sung chỉ mục tối ưu truy vấn kiểm tra sân trống theo ngày & khoảng giờ
--        (Idempotent - không xóa bảng hay dữ liệu hiện có).
-- ============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

USE quan_ly_san_bong;

-- Chỉ mục kết hợp hỗ trợ kiểm tra chồng lấn thời gian (field_id, booking_date, start_time, end_time)
CREATE INDEX IF NOT EXISTS idx_booking_details_field_date_time
    ON booking_details (field_id, booking_date, start_time, end_time);

-- Chỉ mục hỗ trợ lọc nhanh các đơn đang giữ lịch theo trạng thái
CREATE INDEX IF NOT EXISTS idx_bookings_status_id
    ON bookings (status, id);
