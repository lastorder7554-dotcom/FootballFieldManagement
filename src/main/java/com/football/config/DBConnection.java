package com.football.config;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Lớp quản lý cấu hình và cung cấp kết nối JDBC thuần tới cơ sở dữ liệu MariaDB.
 * Mỗi lời gọi {@link #getConnection()} mở một kết nối mới để DAO đóng an toàn qua try-with-resources.
 */
public final class DBConnection {

    private static final String PROPERTIES_FILE = "database.properties";
    private static final String DEFAULT_DRIVER = "org.mariadb.jdbc.Driver";

    private static final Properties FILE_PROPERTIES = loadPropertiesFromFile();

    static {
        String driverClass = resolveConfig("DB_DRIVER", "db.driver", DEFAULT_DRIVER);
        try {
            Class.forName(driverClass);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(
                    "Không tìm thấy JDBC Driver cho MariaDB (" + driverClass + "). Vui lòng kiểm tra cấu hình Maven.");
        }
    }

    private DBConnection() {
        // Ngăn khởi tạo đối tượng tiện ích
    }

    /**
     * Tạo và trả về một kết nối JDBC mới đến cơ sở dữ liệu MariaDB.
     * Thứ tự ưu tiên đọc cấu hình: Biến môi trường (DB_URL, DB_USERNAME, DB_PASSWORD) -> file database.properties.
     *
     * @return đối tượng {@link Connection} mới
     * @throws SQLException nếu cấu hình thiếu hoặc không thể kết nối đến MariaDB
     */
    public static Connection getConnection() throws SQLException {
        String url = resolveConfig("DB_URL", "db.url", null);
        String username = resolveConfig("DB_USERNAME", "db.username", null);
        String password = resolveConfig("DB_PASSWORD", "db.password", "");

        if (url == null || url.isBlank()) {
            throw new SQLException(
                    "Thiếu cấu hình đường dẫn kết nối CSDL (db.url hoặc biến môi trường DB_URL).");
        }
        if (username == null || username.isBlank()) {
            throw new SQLException(
                    "Thiếu cấu hình tài khoản CSDL (db.username hoặc biến môi trường DB_USERNAME).");
        }

        try {
            return DriverManager.getConnection(url.trim(), username.trim(), password);
        } catch (SQLException e) {
            // Không bao giờ đưa mật khẩu vào thông báo ngoại lệ
            throw new SQLException(
                    "Không thể kết nối đến cơ sở dữ liệu MariaDB với tài khoản '" + username.trim()
                            + "'. Vui lòng kiểm tra dịch vụ MariaDB/XAMPP, cổng kết nối và quyền truy cập.",
                    e.getSQLState(),
                    e.getErrorCode());
        }
    }

    /**
     * Kiểm tra tính năng kiểm tra kết nối (/database-test) có được bật hay không.
     * Có thể tắt khi triển khai thực tế bằng biến môi trường APP_DB_TEST_ENABLED=false
     * hoặc thuộc tính app.db.test.enabled=false trong database.properties.
     *
     * @return true nếu cho phép kiểm tra kết nối
     */
    public static boolean isDatabaseTestEnabled() {
        String enabled = resolveConfig("APP_DB_TEST_ENABLED", "app.db.test.enabled", "false");
        return Boolean.parseBoolean(enabled.trim());
    }

    private static Properties loadPropertiesFromFile() {
        Properties props = new Properties();
        ClassLoader classLoader = Thread.currentThread().getContextClassLoader();
        if (classLoader == null) {
            classLoader = DBConnection.class.getClassLoader();
        }

        try (InputStream input = classLoader.getResourceAsStream(PROPERTIES_FILE)) {
            if (input != null) {
                props.load(input);
            }
        } catch (IOException e) {
            // Nếu không đọc được file, hệ thống vẫn tiếp tục thử đọc từ biến môi trường khi gọi getConnection()
        }
        return props;
    }

    private static String resolveConfig(String envKey, String propKey, String defaultValue) {
        String envValue = System.getenv(envKey);
        if (envValue != null && !envValue.isBlank()) {
            return envValue;
        }
        // Cho phép biến môi trường mật khẩu rỗng nếu người dùng chủ động cấu hình DB_USERNAME kèm DB_PASSWORD=""
        if ("DB_PASSWORD".equals(envKey) && envValue != null && System.getenv("DB_USERNAME") != null) {
            return envValue;
        }

        String propValue = FILE_PROPERTIES.getProperty(propKey);
        if (propValue != null) {
            return propValue;
        }
        return defaultValue;
    }
}
