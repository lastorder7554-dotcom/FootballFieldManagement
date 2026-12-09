package com.football.controller;

import com.football.config.DBConnection;
import com.football.dao.DatabaseTestDAO;
import com.football.dao.DatabaseTestDAO.DatabaseTestResult;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet kiểm tra kết nối cơ sở dữ liệu MariaDB (/database-test).
 * Chỉ cho phép truy cập trong môi trường phát triển cục bộ (localhost / 127.0.0.1 / ::1)
 * và khi cấu hình app.db.test.enabled đang được bật.
 */
@WebServlet("/database-test")
public class DatabaseTestServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final DatabaseTestDAO databaseTestDAO = new DatabaseTestDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        // Chặn truy cập nếu tính năng kiểm tra đã bị tắt bằng cấu hình hoặc truy cập từ ngoài máy local
        if (!DBConnection.isDatabaseTestEnabled() || !isLocalEnvironment(request)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        DatabaseTestResult testResult = databaseTestDAO.checkConnection();
        request.setAttribute("testResult", testResult);

        request.getRequestDispatcher("/WEB-INF/views/database-test.jsp").forward(request, response);
    }

    private boolean isLocalEnvironment(HttpServletRequest request) {
        String remoteAddr = request.getRemoteAddr();
        if (remoteAddr == null) {
            return false;
        }
        return "127.0.0.1".equals(remoteAddr)
                || "::1".equals(remoteAddr)
                || "0:0:0:0:0:0:0:1".equals(remoteAddr);
    }
}
