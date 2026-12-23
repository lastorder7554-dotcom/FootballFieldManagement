package com.football.model;

import com.football.util.CurrencyUtil;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.List;

/**
 * Mô hình biểu diễn kết quả kiểm tra sân bóng còn trống và lịch trạng thái từng khung giờ theo ngày.
 * Tuyệt đối không chứa thông tin cá nhân của khách hàng đã đặt sân.
 */
public class FieldAvailability {

    private static final DateTimeFormatter DATE_DISPLAY_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm");

    private FootballField field;
    private LocalDate bookingDate;
    private LocalTime startTime;
    private LocalTime endTime;
    private String dayType;
    private List<TimeSlot> selectedSlots;
    private BigDecimal estimatedTotalPrice;
    private boolean available;

    public FieldAvailability() {
        this.selectedSlots = Collections.emptyList();
    }

    public FieldAvailability(FootballField field, LocalDate bookingDate,
                             LocalTime startTime, LocalTime endTime, String dayType,
                             List<TimeSlot> selectedSlots, BigDecimal estimatedTotalPrice,
                             boolean available) {
        this.field = field;
        this.bookingDate = bookingDate;
        this.startTime = startTime;
        this.endTime = endTime;
        this.dayType = dayType;
        this.selectedSlots = selectedSlots != null
                ? Collections.unmodifiableList(selectedSlots)
                : Collections.emptyList();
        this.estimatedTotalPrice = estimatedTotalPrice;
        this.available = available;
    }

    /**
     * Trạng thái chi tiết từng khung giờ trong ngày của một sân bóng.
     */
    public static class SlotAvailability {

        public static final String STATUS_AVAILABLE = "AVAILABLE";
        public static final String STATUS_BOOKED = "BOOKED";
        public static final String STATUS_PAST = "PAST";
        public static final String STATUS_INACTIVE = "INACTIVE";
        public static final String STATUS_NO_PRICE = "NO_PRICE";

        private final TimeSlot timeSlot;
        private final String status;
        private final BigDecimal price;
        private final boolean selectable;

        public SlotAvailability(TimeSlot timeSlot, String status, BigDecimal price, boolean selectable) {
            this.timeSlot = timeSlot;
            this.status = status;
            this.price = price;
            this.selectable = selectable;
        }

        public TimeSlot getTimeSlot() {
            return timeSlot;
        }

        public String getStatus() {
            return status;
        }

        public BigDecimal getPrice() {
            return price;
        }

        public boolean isSelectable() {
            return selectable;
        }

        public boolean isAvailable() {
            return STATUS_AVAILABLE.equals(status);
        }

        public boolean isBooked() {
            return STATUS_BOOKED.equals(status);
        }

        public boolean isPast() {
            return STATUS_PAST.equals(status);
        }

        public boolean isInactive() {
            return STATUS_INACTIVE.equals(status);
        }

        public boolean isNoPrice() {
            return STATUS_NO_PRICE.equals(status);
        }

        public String getPriceFormatted() {
            return price != null ? CurrencyUtil.formatVnd(price) : "Chưa có giá";
        }

        public String getStatusLabel() {
            if (STATUS_AVAILABLE.equals(status)) {
                return "Còn trống";
            }
            if (STATUS_BOOKED.equals(status)) {
                return "Đã được đặt";
            }
            if (STATUS_PAST.equals(status)) {
                return "Đã qua giờ";
            }
            if (STATUS_INACTIVE.equals(status)) {
                return "Ngừng sử dụng";
            }
            if (STATUS_NO_PRICE.equals(status)) {
                return "Chưa có bảng giá";
            }
            return status;
        }
    }

    public FootballField getField() {
        return field;
    }

    public void setField(FootballField field) {
        this.field = field;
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

    public String getDayType() {
        return dayType;
    }

    public void setDayType(String dayType) {
        this.dayType = dayType;
    }

    public List<TimeSlot> getSelectedSlots() {
        return selectedSlots;
    }

    public void setSelectedSlots(List<TimeSlot> selectedSlots) {
        this.selectedSlots = selectedSlots != null
                ? Collections.unmodifiableList(selectedSlots)
                : Collections.emptyList();
    }

    public BigDecimal getEstimatedTotalPrice() {
        return estimatedTotalPrice;
    }

    public void setEstimatedTotalPrice(BigDecimal estimatedTotalPrice) {
        this.estimatedTotalPrice = estimatedTotalPrice;
    }

    public boolean isAvailable() {
        return available;
    }

    public void setAvailable(boolean available) {
        this.available = available;
    }

    public int getSlotCount() {
        return selectedSlots != null ? selectedSlots.size() : 0;
    }

    public String getTimeRangeFormatted() {
        if (startTime == null || endTime == null) {
            return "";
        }
        return startTime.format(TIME_FMT) + " - " + endTime.format(TIME_FMT);
    }

    public String getBookingDateFormatted() {
        return bookingDate != null ? bookingDate.format(DATE_DISPLAY_FMT) : "";
    }

    public String getBookingDateIso() {
        return bookingDate != null ? bookingDate.toString() : "";
    }

    public String getEstimatedTotalPriceFormatted() {
        return CurrencyUtil.formatVnd(estimatedTotalPrice);
    }

    public String getDayTypeLabel() {
        if ("WEEKEND".equals(dayType)) {
            return "Cuối tuần";
        }
        if ("WEEKDAY".equals(dayType)) {
            return "Ngày thường";
        }
        return "";
    }
}
