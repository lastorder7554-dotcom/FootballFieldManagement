package com.football.dao;

import com.football.config.DBConnection;
import com.football.model.Role;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO truy xuất dữ liệu bảng roles bằng JDBC thuần và PreparedStatement.
 */
public class RoleDAO {

    private static final String SQL_FIND_BY_ID =
            "SELECT id, code, name, description FROM roles WHERE id = ?";

    private static final String SQL_FIND_BY_CODE =
            "SELECT id, code, name, description FROM roles WHERE UPPER(code) = UPPER(?)";

    private static final String SQL_FIND_ALL =
            "SELECT id, code, name, description FROM roles ORDER BY id ASC";

    public Role findById(int id) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_ID)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRowToRole(rs);
                }
            }
        }
        return null;
    }

    public Role findByCode(String code) throws SQLException {
        if (code == null || code.isBlank()) {
            return null;
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_CODE)) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRowToRole(rs);
                }
            }
        }
        return null;
    }

    public List<Role> findAll() throws SQLException {
        List<Role> roles = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                roles.add(mapRowToRole(rs));
            }
        }
        return roles;
    }

    private Role mapRowToRole(ResultSet rs) throws SQLException {
        Role role = new Role();
        role.setId(rs.getInt("id"));
        role.setCode(rs.getString("code"));
        role.setName(rs.getString("name"));
        role.setDescription(rs.getString("description"));
        return role;
    }
}
