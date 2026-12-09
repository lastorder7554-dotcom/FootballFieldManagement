package com.football.controller;

import com.football.config.DBConnection;
import com.football.model.AuthUser;
import com.football.service.AuthService;
import com.football.util.CsrfUtil;
import com.football.util.FlashMessageUtil;
import com.football.util.SessionUtil;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet điều hướng trang chủ (/home) của Website quản lý sân bóng Football Arena.
 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html; charset=UTF-8");

        refreshSessionIfLoggedIn(request);
        FlashMessageUtil.consumeAllToRequest(request);
        request.setAttribute("dbTestEnabled", DBConnection.isDatabaseTestEnabled());

        request.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(request, response);
    }

    private void refreshSessionIfLoggedIn(HttpServletRequest request) {
        AuthUser sessionUser = SessionUtil.getCurrentUser(request);
        if (sessionUser == null) {
            return;
        }
        try {
            AuthUser activeUser = authService.verifyActiveSessionUser(sessionUser.getId());
            if (activeUser == null) {
                SessionUtil.logout(request);
            } else {
                request.getSession(false).setAttribute(SessionUtil.AUTH_USER_KEY, activeUser);
                CsrfUtil.getOrCreateToken(request);
            }
        } catch (SQLException ignored) {
            CsrfUtil.getOrCreateToken(request);
        }
    }
}
