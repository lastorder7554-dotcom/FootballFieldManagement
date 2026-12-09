package com.football.model;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * Thực thể ánh xạ bảng booking_details (Chi tiết khung giờ đặt sân).
 */
public class BookingDetail {

    private Integer id;
    private Integer bookingId;
    private Integer fieldId;
    private Integer timeSlotId;
    private LocalDate bookingDate;
    private LocalTime startTime;
    private LocalTime endTime;
    private BigDecimal unitPrice;
    private LocalDateTime createdAt;

    public BookingDetail() {
    }

    public BookingDetail(Integer id, Integer bookingId, Integer fieldId, Integer timeSlotId,
                         LocalDate bookingDate, LocalTime startTime, LocalTime endTime,
                         BigDecimal unitPrice, LocalDateTime createdAt) {
        this.id = id;
        this.bookingId = bookingId;
        this.fieldId = fieldId;
        this.timeSlotId = timeSlotId;
        this.bookingDate = bookingDate;
        this.startTime = startTime;
        this.endTime = endTime;
        this.unitPrice = unitPrice;
        this.createdAt = createdAt;
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getBookingId() {
        return bookingId;
    }

    public void setBookingId(Integer bookingId) {
        this.bookingId = bookingId;
    }

    public Integer getFieldId() {
        return fieldId;
    }

    public void setFieldId(Integer fieldId) {
        this.fieldId = fieldId;
    }

    public Integer getTimeSlotId() {
        return timeSlotId;
    }

    public void setTimeSlotId(Integer timeSlotId) {
        this.timeSlotId = timeSlotId;
    }

    public LocalDate getBookingDate() {
        return bookingDate;
    }

    public void setBookingDate(LocalDate bookingDate) {
        this.bookingDate = bookingDate;
    }

    public LocalTime getStartTime() {
        return startTime;
    }

    public void setStartTime(LocalTime startTime) {
        this.startTime = startTime;
    }

    public LocalTime getEndTime() {
        return endTime;
    }

    public void setEndTime(LocalTime endTime) {
        this.endTime = endTime;
    }

    public BigDecimal getUnitPrice() {
        return unitPrice;
    }

    public void setUnitPrice(BigDecimal unitPrice) {
        this.unitPrice = unitPrice;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    @Override
    public String toString() {
        return "BookingDetail{" +
                "id=" + id +
                ", bookingId=" + bookingId +
                ", fieldId=" + fieldId +
                ", timeSlotId=" + timeSlotId +
                ", bookingDate=" + bookingDate +
                ", startTime=" + startTime +
                ", endTime=" + endTime +
                ", unitPrice=" + unitPrice +
                '}';
    }
}
