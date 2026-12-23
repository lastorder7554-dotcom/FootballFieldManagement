package com.football.model;

import com.football.util.CurrencyUtil;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;

/**
 * Thực thể ánh xạ bảng pricing_rules (Bảng giá thuê theo loại sân, khung giờ và loại ngày).
 */
public class PricingRule {

    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm");
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private Integer id;
    private Integer fieldTypeId;
    private String fieldTypeName;
    private Integer playerCount;
    private String fieldTypeStatus;
    private Integer timeSlotId;
    private String timeSlotName;
    private LocalTime startTime;
    private LocalTime endTime;
    private String timeSlotStatus;
    private String dayType;
    private BigDecimal price;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public PricingRule() {
    }

    public PricingRule(Integer id, Integer fieldTypeId, Integer timeSlotId, String dayType,
                       BigDecimal price, String status,
                       LocalDateTime createdAt, LocalDateTime updatedAt) {
        this.id = id;
        this.fieldTypeId = fieldTypeId;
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

    public Integer getFieldTypeId() {
        return fieldTypeId;
    }

    public void setFieldTypeId(Integer fieldTypeId) {
        this.fieldTypeId = fieldTypeId;
    }

    public String getFieldTypeName() {
        return fieldTypeName;
    }

    public void setFieldTypeName(String fieldTypeName) {
        this.fieldTypeName = fieldTypeName;
    }

    public Integer getPlayerCount() {
        return playerCount;
    }

    public void setPlayerCount(Integer playerCount) {
        this.playerCount = playerCount;
    }

    public String getFieldTypeStatus() {
        return fieldTypeStatus;
    }

    public void setFieldTypeStatus(String fieldTypeStatus) {
        this.fieldTypeStatus = fieldTypeStatus;
    }

    public Integer getTimeSlotId() {
        return timeSlotId;
    }

    public void setTimeSlotId(Integer timeSlotId) {
        this.timeSlotId = timeSlotId;
    }

    public String getTimeSlotName() {
        return timeSlotName;
    }

    public void setTimeSlotName(String timeSlotName) {
        this.timeSlotName = timeSlotName;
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

    public String getTimeSlotStatus() {
        return timeSlotStatus;
    }

    public void setTimeSlotStatus(String timeSlotStatus) {
        this.timeSlotStatus = timeSlotStatus;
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

    public String getPriceFormatted() {
        return CurrencyUtil.formatVnd(price);
    }

    public String getPriceInputString() {
        return CurrencyUtil.toPlainInputString(price);
    }

    public String getStartTimeFormatted() {
        return startTime != null ? startTime.format(TIME_FMT) : "";
    }

    public String getEndTimeFormatted() {
        return endTime != null ? endTime.format(TIME_FMT) : "";
    }

    public String getTimeRangeFormatted() {
        if (startTime == null || endTime == null) {
            return "";
        }
        return startTime.format(TIME_FMT) + " - " + endTime.format(TIME_FMT);
    }

    public String getDayTypeLabel() {
        if ("WEEKEND".equals(dayType)) {
            return "Cuối tuần (Thứ 7 - CN)";
        }
        if ("WEEKDAY".equals(dayType)) {
            return "Ngày thường (Thứ 2 - Thứ 6)";
        }
        return dayType != null ? dayType : "";
    }

    public String getCreatedAtFormatted() {
        return createdAt != null ? createdAt.format(DATETIME_FMT) : "";
    }

    public String getUpdatedAtFormatted() {
        return updatedAt != null ? updatedAt.format(DATETIME_FMT) : "";
    }

    @Override
    public String toString() {
        return "PricingRule{" +
                "id=" + id +
                ", fieldTypeId=" + fieldTypeId +
                ", timeSlotId=" + timeSlotId +
                ", dayType='" + dayType + '\'' +
                ", price=" + price +
                ", status='" + status + '\'' +
                '}';
    }
}
