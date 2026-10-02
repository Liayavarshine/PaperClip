package com.paperclip.controller;

import com.paperclip.dao.UserDAO;
import com.paperclip.model.User;
import com.paperclip.util.CookieUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Controller for user authentication and "Remember Me" cookie management.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // If already logged in, send to dashboard
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Check for remembered username from Cookie
        String rememberedUser = CookieUtil.getCookieValue(request, CookieUtil.COOKIE_REMEMBER_USERNAME);
        if (rememberedUser != null && !rememberedUser.trim().isEmpty()) {
            request.setAttribute("rememberedUsername", rememberedUser);
            request.setAttribute("isRemembered", true);
        }

        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String rememberMe = request.getParameter("rememberMe");

        if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Please provide both username and password.");
            request.setAttribute("rememberedUsername", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.authenticate(username.trim(), password);

        if (user != null) {
            // Setup Session
            HttpSession session = request.getSession(true);
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getUserId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("fullName", user.getFullName());
            session.setAttribute("userRole", user.getRole());

            // Handle Remember Me Cookie (stores ONLY username, never passwords)
            if ("on".equalsIgnoreCase(rememberMe) || "true".equalsIgnoreCase(rememberMe)) {
                // 30 days cookie
                CookieUtil.setCookie(response, CookieUtil.COOKIE_REMEMBER_USERNAME, user.getUsername(), 30 * 24 * 60 * 60, request.getContextPath());
            } else {
                CookieUtil.deleteCookie(response, CookieUtil.COOKIE_REMEMBER_USERNAME, request.getContextPath());
            }

            response.sendRedirect(request.getContextPath() + "/dashboard");
        } else {
            request.setAttribute("errorMessage", "Invalid username or password. (Demo: admin / admin123)");
            request.setAttribute("rememberedUsername", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}
