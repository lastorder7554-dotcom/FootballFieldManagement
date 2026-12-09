package com.football.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Thực thể ánh xạ bảng football_fields (Sân bóng).
 */
public class FootballField {

    private Integer id;
    private Integer fieldTypeId;
    private String fieldCode;
    private String name;
    private String location;
    private String description;
    private String imageUrl;
    private BigDecimal basePrice;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public FootballField() {
    }

    public FootballField(Integer id, Integer fieldTypeId, String fieldCode, String name,
                         String location, String description, String imageUrl,
                         BigDecimal basePrice, String status,
                         LocalDateTime createdAt, LocalDateTime updatedAt) {
        this.id = id;
        this.fieldTypeId = fieldTypeId;
        this.fieldCode = fieldCode;
        this.name = name;
        this.location = location;
        this.description = description;
        this.imageUrl = imageUrl;
        this.basePrice = basePrice;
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

    public String getFieldCode() {
        return fieldCode;
    }

    public void setFieldCode(String fieldCode) {
        this.fieldCode = fieldCode;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public BigDecimal getBasePrice() {
        return basePrice;
    }

    public void setBasePrice(BigDecimal basePrice) {
        this.basePrice = basePrice;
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
        return "FootballField{" +
                "id=" + id +
                ", fieldTypeId=" + fieldTypeId +
                ", fieldCode='" + fieldCode + '\'' +
                ", name='" + name + '\'' +
                ", location='" + location + '\'' +
                ", basePrice=" + basePrice +
                ", status='" + status + '\'' +
                '}';
    }
}
