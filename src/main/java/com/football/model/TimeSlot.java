package com.football.model;

import java.time.Duration;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;

/**
 * Thực thể ánh xạ bảng time_slots (Khung giờ hoạt động).
 */
public class TimeSlot {

    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm");
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private Integer id;
    private String name;
    private LocalTime startTime;
    private LocalTime endTime;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public TimeSlot() {
    }

    public TimeSlot(Integer id, String name, LocalTime startTime, LocalTime endTime,
                    String status, LocalDateTime createdAt, LocalDateTime updatedAt) {
        this.id = id;
        this.name = name;
        this.startTime = startTime;
        this.endTime = endTime;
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

    public long getDurationMinutes() {
        if (startTime == null || endTime == null || !endTime.isAfter(startTime)) {
            return 0L;
        }
        return Duration.between(startTime, endTime).toMinutes();
    }

    public String getCreatedAtFormatted() {
        return createdAt != null ? createdAt.format(DATETIME_FMT) : "";
    }

    public String getUpdatedAtFormatted() {
        return updatedAt != null ? updatedAt.format(DATETIME_FMT) : "";
    }

    @Override
    public String toString() {
        return "TimeSlot{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", startTime=" + startTime +
                ", endTime=" + endTime +
                ", status='" + status + '\'' +
                '}';
    }
}
