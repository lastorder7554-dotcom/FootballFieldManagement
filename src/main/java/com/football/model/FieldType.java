package com.football.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Thực thể ánh xạ bảng field_types (Loại sân bóng).
 */
public class FieldType {

    private static final DateTimeFormatter DISPLAY_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private Integer id;
    private String name;
    private Integer playerCount;
    private String description;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public FieldType() {
    }

    public FieldType(Integer id, String name, Integer playerCount, String description,
                     String status, LocalDateTime createdAt, LocalDateTime updatedAt) {
        this.id = id;
        this.name = name;
        this.playerCount = playerCount;
        this.description = description;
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

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public Integer getPlayerCount() {
        return playerCount;
    }

    public void setPlayerCount(Integer playerCount) {
        this.playerCount = playerCount;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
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

    /**
     * Định dạng ngày tạo thân thiện cho JSTL EL (tránh lỗi fmt:formatDate với LocalDateTime).
     */
    public String getCreatedAtFormatted() {
        return createdAt != null ? createdAt.format(DISPLAY_FMT) : "";
    }

    /**
     * Định dạng ngày cập nhật thân thiện cho JSTL EL.
     */
    public String getUpdatedAtFormatted() {
        return updatedAt != null ? updatedAt.format(DISPLAY_FMT) : "";
    }

    @Override
    public String toString() {
        return "FieldType{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", playerCount=" + playerCount +
                ", status='" + status + '\'' +
                ", createdAt=" + createdAt +
                ", updatedAt=" + updatedAt +
                '}';
    }
}
