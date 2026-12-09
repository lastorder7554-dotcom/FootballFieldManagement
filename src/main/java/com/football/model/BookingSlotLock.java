package com.football.model;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Thực thể ánh xạ bảng booking_slot_locks (Khóa lịch đặt sân chống đặt trùng đồng thời).
 */
public class BookingSlotLock {

    private Integer id;
    private Integer bookingDetailId;
    private Integer fieldId;
    private LocalDate bookingDate;
    private Integer timeSlotId;
    private LocalDateTime createdAt;

    public BookingSlotLock() {
    }

    public BookingSlotLock(Integer id, Integer bookingDetailId, Integer fieldId,
                           LocalDate bookingDate, Integer timeSlotId, LocalDateTime createdAt) {
        this.id = id;
        this.bookingDetailId = bookingDetailId;
        this.fieldId = fieldId;
        this.bookingDate = bookingDate;
        this.timeSlotId = timeSlotId;
        this.createdAt = createdAt;
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getBookingDetailId() {
        return bookingDetailId;
    }

    public void setBookingDetailId(Integer bookingDetailId) {
        this.bookingDetailId = bookingDetailId;
    }

    public Integer getFieldId() {
        return fieldId;
    }

    public void setFieldId(Integer fieldId) {
        this.fieldId = fieldId;
    }

    public LocalDate getBookingDate() {
        return bookingDate;
    }

    public void setBookingDate(LocalDate bookingDate) {
        this.bookingDate = bookingDate;
    }

    public Integer getTimeSlotId() {
        return timeSlotId;
    }

    public void setTimeSlotId(Integer timeSlotId) {
        this.timeSlotId = timeSlotId;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    @Override
    public String toString() {
        return "BookingSlotLock{" +
                "id=" + id +
                ", bookingDetailId=" + bookingDetailId +
                ", fieldId=" + fieldId +
                ", bookingDate=" + bookingDate +
                ", timeSlotId=" + timeSlotId +
                ", createdAt=" + createdAt +
                '}';
    }
}
