package com.football.controller;

import com.football.util.FileUploadUtil;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet phục vụ hình ảnh sân bóng lưu trữ bên ngoài WAR (/uploads/fields/*).
 * Chỉ cho phép đọc các tệp ảnh hợp lệ nằm trực tiếp bên trong thư mục upload đã cấu hình;
 * nếu tệp vật lý không tồn tại, trả về ảnh sân bóng mặc định.
 */
@WebServlet("/uploads/fields/*")
public class FieldImageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.length() <= 1 || !pathInfo.startsWith("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String requestedFileName = pathInfo.substring(1);
        if (!FileUploadUtil.isSafeUploadedFileName(requestedFileName)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Path uploadDir = FileUploadUtil.getUploadDirectory();
        Path targetFile = uploadDir.resolve(requestedFileName).normalize();
        if (!uploadDir.equals(targetFile.getParent())) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Content-Disposition", "inline");

        if (Files.isRegularFile(targetFile) && Files.isReadable(targetFile)) {
            response.setContentType(FileUploadUtil.resolveContentType(requestedFileName));
            response.setContentLengthLong(Files.size(targetFile));
            response.setHeader("Cache-Control", "public, max-age=3600");
            try (InputStream in = Files.newInputStream(targetFile);
                 OutputStream out = response.getOutputStream()) {
                in.transferTo(out);
            }
            return;
        }

        // Nếu tệp ảnh trên đĩa bị mất, hiển thị ảnh mặc định thay vì ảnh lỗi
        try (InputStream fallbackIn = getServletContext().getResourceAsStream(FileUploadUtil.DEFAULT_FIELD_IMAGE_PATH)) {
            if (fallbackIn == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            response.setContentType("image/jpeg");
            response.setHeader("Cache-Control", "no-cache");
            try (OutputStream out = response.getOutputStream()) {
                fallbackIn.transferTo(out);
            }
        }
    }
}
