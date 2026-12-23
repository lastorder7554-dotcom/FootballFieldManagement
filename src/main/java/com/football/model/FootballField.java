package com.football.model;

import com.football.util.CurrencyUtil;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Thực thể ánh xạ bảng football_fields (Sân bóng) kèm các thuộc tính liên kết từ bảng field_types.
 */
public class FootballField {

    private static final DateTimeFormatter DISPLAY_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private Integer id;
    private Integer fieldTypeId;
    private String fieldTypeName;
    private String fieldTypeStatus;
    private Integer playerCount;
    private String fieldCode;
    private String name;
    private String location;
    private String description;
    private String imageUrl;
    private String displayImagePath;
    private BigDecimal basePrice;
    private BigDecimal minPrice;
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

    public String getFieldTypeName() {
        return fieldTypeName;
    }

    public void setFieldTypeName(String fieldTypeName) {
        this.fieldTypeName = fieldTypeName;
    }

    public String getFieldTypeStatus() {
        return fieldTypeStatus;
    }

    public void setFieldTypeStatus(String fieldTypeStatus) {
        this.fieldTypeStatus = fieldTypeStatus;
    }

    public Integer getPlayerCount() {
        return playerCount;
    }

    public void setPlayerCount(Integer playerCount) {
        this.playerCount = playerCount;
    }

    public String getFieldCode() {
        return fieldCode;
    }

    public void setFieldCode(String fieldCode) {
        this.fieldCode = fieldCode;
    }

    /**
     * Alias chuẩn hóa cho thuộc tính code trong JSP Expression Language.
     */
    public String getCode() {
        return fieldCode;
    }

    public void setCode(String code) {
        this.fieldCode = code;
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

    /**
     * Alias chuẩn hóa cho thuộc tính image trong JSP Expression Language.
     */
    public String getImage() {
        return imageUrl;
    }

    public void setImage(String image) {
        this.imageUrl = image;
    }

    public String getDisplayImagePath() {
        return displayImagePath;
    }

    public void setDisplayImagePath(String displayImagePath) {
        this.displayImagePath = displayImagePath;
    }

    public BigDecimal getBasePrice() {
        return basePrice;
    }

    public void setBasePrice(BigDecimal basePrice) {
        this.basePrice = basePrice;
    }

    public BigDecimal getMinPrice() {
        return minPrice;
    }

    public void setMinPrice(BigDecimal minPrice) {
        this.minPrice = minPrice;
    }

    public String getMinPriceFormatted() {
        return CurrencyUtil.formatVnd(minPrice);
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

    public String getCreatedAtFormatted() {
        return createdAt != null ? createdAt.format(DISPLAY_FMT) : "";
    }

    public String getUpdatedAtFormatted() {
        return updatedAt != null ? updatedAt.format(DISPLAY_FMT) : "";
    }

    @Override
    public String toString() {
        return "FootballField{" +
                "id=" + id +
                ", fieldTypeId=" + fieldTypeId +
                ", fieldTypeName='" + fieldTypeName + '\'' +
                ", fieldCode='" + fieldCode + '\'' +
                ", name='" + name + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}
