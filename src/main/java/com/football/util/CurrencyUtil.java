package com.football.util;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.util.Locale;

/**
 * Tiện ích định dạng tiền tệ Việt Nam từ BigDecimal (tuyệt đối không sử dụng float/double).
 */
public final class CurrencyUtil {

    private CurrencyUtil() {
    }

    /**
     * Định dạng số tiền VNĐ phân tách hàng nghìn bằng dấu chấm, ví dụ: "250.000 đ".
     */
    public static String formatVnd(BigDecimal amount) {
        if (amount == null) {
            return "";
        }
        DecimalFormatSymbols symbols = new DecimalFormatSymbols(Locale.ROOT);
        symbols.setGroupingSeparator('.');
        symbols.setDecimalSeparator(',');

        BigDecimal stripped = amount.stripTrailingZeros();
        boolean hasFraction = stripped.scale() > 0;
        DecimalFormat df = new DecimalFormat(hasFraction ? "#,##0.##" : "#,##0", symbols);
        BigDecimal rounded = hasFraction
                ? amount.setScale(2, RoundingMode.HALF_UP)
                : amount.setScale(0, RoundingMode.HALF_UP);
        return df.format(rounded) + " đ";
    }

    /**
     * Định dạng chuỗi số thuần không dấu phân cách để điền lại vào ô input form khi chỉnh sửa.
     */
    public static String toPlainInputString(BigDecimal amount) {
        if (amount == null) {
            return "";
        }
        BigDecimal stripped = amount.stripTrailingZeros();
        if (stripped.scale() <= 0) {
            return amount.setScale(0, RoundingMode.HALF_UP).toPlainString();
        }
        return stripped.toPlainString();
    }
}
