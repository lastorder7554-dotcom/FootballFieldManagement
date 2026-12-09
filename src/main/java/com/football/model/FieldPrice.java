package com.football.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Thực thể ánh xạ bảng field_prices (Giá thuê sân theo khung giờ và loại ngày).
 */
public class FieldPrice {

    private Integer id;
    private Integer fieldId;
    private Integer timeSlotId;
    private String dayType;
    private BigDecimal price;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public FieldPrice() {
    }

    public FieldPrice(Integer id, Integer fieldId, Integer timeSlotId, String dayType,
                      BigDecimal price, String status,
                      LocalDateTime createdAt, LocalDateTime updatedAt) {
        this.id = id;
        this.fieldId = fieldId;
        this.timeSlotId = timeSlotId;
        this.dayType = dayType;
        this.price = price;
        this.status = status;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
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

    public String getDayType() {
        return dayType;
    }

    public void setDayType(String dayType) {
        this.dayType = dayType;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    @Override
    public String toString() {
        return "FieldPrice{" +
                "id=" + id +
                ", fieldId=" + fieldId +
                ", timeSlotId=" + timeSlotId +
                ", dayType='" + dayType + '\'' +
                ", price=" + price +
                ", status='" + status + '\'' +
                '}';
    }
}
