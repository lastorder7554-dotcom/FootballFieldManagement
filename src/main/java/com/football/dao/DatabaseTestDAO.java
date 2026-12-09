package com.football.dao;

import com.football.config.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * DAO chỉ đọc dùng để kiểm tra trạng thái kết nối JDBC tới cơ sở dữ liệu MariaDB
 * trong giai đoạn phát triển.
 */
public class DatabaseTestDAO {

    private static final String SQL_PING = "SELECT 1";
    private static final String SQL_CURRENT_DB = "SELECT DATABASE()";
    private static final String SQL_COUNT_TABLES =
            "SELECT COUNT(*) FROM information_schema.TABLES "
                    + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE'";
    private static final String SQL_COUNT_ROLES = "SELECT COUNT(*) FROM roles";

    /**
     * Đối tượng chứa kết quả kiểm tra kết nối cơ sở dữ liệu để truyền sang tầng View (JSP).
     */
    public static class DatabaseTestResult {

        private final boolean connected;
        private final String databaseName;
        private final int tableCount;
        private final int roleCount;
        private final String message;

        public DatabaseTestResult(boolean connected, String databaseName,
                                  int tableCount, int roleCount, String message) {
            this.connected = connected;
            this.databaseName = databaseName;
            this.tableCount = tableCount;
            this.roleCount = roleCount;
            this.message = message;
        }

        public boolean isConnected() {
            return connected;
        }

        public String getDatabaseName() {
            return databaseName;
        }

        public int getTableCount() {
            return tableCount;
        }

        public int getRoleCount() {
            return roleCount;
        }

        public String getMessage() {
            return message;
        }
    }

    /**
     * Thực hiện kiểm tra kết nối MariaDB:
     * 1. SELECT 1 kiểm tra phản hồi kết nối.
     * 2. SELECT DATABASE() lấy tên cơ sở dữ liệu hiện tại.
     * 3. Đếm số bảng nghiệp vụ trong database.
     * 4. Đếm số lượng bản ghi trong bảng roles.
     *
     * @return kết quả kiểm tra {@link DatabaseTestResult}
     */
    public DatabaseTestResult checkConnection() {
        try (Connection conn = DBConnection.getConnection()) {
            // 1. Kiểm tra kết nối bằng SELECT 1
            try (PreparedStatement psPing = conn.prepareStatement(SQL_PING);
                 ResultSet rsPing = psPing.executeQuery()) {
                if (!rsPing.next() || rsPing.getInt(1) != 1) {
                    return new DatabaseTestResult(
                            false, null, 0, 0,
                            "Kết nối không phản hồi giá trị hợp lệ từ truy vấn kiểm tra.");
                }
            }

            // 2. Lấy tên cơ sở dữ liệu đang sử dụng
            String databaseName = null;
            try (PreparedStatement psDb = conn.prepareStatement(SQL_CURRENT_DB);
                 ResultSet rsDb = psDb.executeQuery()) {
                if (rsDb.next()) {
                    databaseName = rsDb.getString(1);
                }
            }

            // 3. Kiểm tra số lượng bảng nghiệp vụ
            int tableCount = 0;
            try (PreparedStatement psTables = conn.prepareStatement(SQL_COUNT_TABLES);
                 ResultSet rsTables = psTables.executeQuery()) {
                if (rsTables.next()) {
                    tableCount = rsTables.getInt(1);
                }
            }

            // 4. Kiểm tra số lượng bản ghi trong bảng roles
            int roleCount = 0;
            try (PreparedStatement psRoles = conn.prepareStatement(SQL_COUNT_ROLES);
                 ResultSet rsRoles = psRoles.executeQuery()) {
                if (rsRoles.next()) {
                    roleCount = rsRoles.getInt(1);
                }
            }

            return new DatabaseTestResult(
                    true,
                    databaseName,
                    tableCount,
                    roleCount,
                    "Kết nối cơ sở dữ liệu MariaDB thành công");

        } catch (SQLException e) {
            return new DatabaseTestResult(
                    false,
                    null,
                    0,
                    0,
                    "Không thể kết nối hoặc truy vấn cơ sở dữ liệu MariaDB. "
                            + "Vui lòng kiểm tra trạng thái XAMPP, cổng kết nối và cấu hình JDBC.");
        }
    }
}
