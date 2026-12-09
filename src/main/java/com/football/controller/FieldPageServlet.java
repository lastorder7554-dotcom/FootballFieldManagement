package com.football.controller;

import com.football.config.DBConnection;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet điều hướng trang Danh sách sân bóng (/fields).
 */
@WebServlet("/fields")
public class FieldPageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        if (SessionUtil.isLoggedIn(request)) {
            CsrfUtil.getOrCreateToken(request);
        }
        FlashMessageUtil.consumeAllToRequest(request);
        request.setAttribute("dbTestEnabled", DBConnection.isDatabaseTestEnabled());

        request.getRequestDispatcher("/WEB-INF/views/customer/fields.jsp").forward(request, response);
    }
}
