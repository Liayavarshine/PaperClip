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
 * Controller for user self-registration and instant session initialization.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // If already logged in, redirect to dashboard
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        request.getRequestDispatcher("/login.jsp?tab=register").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");

        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            fullName == null || fullName.trim().isEmpty() ||
            email == null || email.trim().isEmpty()) {
            request.setAttribute("errorMessage", "All registration fields are required.");
            request.setAttribute("activeTab", "register");
            request.setAttribute("regUsername", username);
            request.setAttribute("regFullName", fullName);
            request.setAttribute("regEmail", email);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        if (password.length() < 6) {
            request.setAttribute("errorMessage", "Password must be at least 6 characters long.");
            request.setAttribute("activeTab", "register");
            request.setAttribute("regUsername", username);
            request.setAttribute("regFullName", fullName);
            request.setAttribute("regEmail", email);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        String cleanUsername = username.trim().toLowerCase();
        String cleanEmail = email.trim().toLowerCase();

        // Check if username already exists
        if (userDAO.findByUsername(cleanUsername) != null) {
            request.setAttribute("errorMessage", "This username is already taken. Please choose another one.");
            request.setAttribute("activeTab", "register");
            request.setAttribute("regFullName", fullName);
            request.setAttribute("regEmail", email);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        User newUser = new User();
        newUser.setUsername(cleanUsername);
        newUser.setPassword(password); // Will be hashed inside UserDAO.createUser
        newUser.setFullName(fullName.trim());
        newUser.setEmail(cleanEmail);
        newUser.setRole("USER");

        boolean created = userDAO.createUser(newUser);

        if (created) {
            // Automatically log in newly registered user
            HttpSession session = request.getSession(true);
            session.setAttribute("user", newUser);
            session.setAttribute("userId", newUser.getUserId());
            session.setAttribute("username", newUser.getUsername());
            session.setAttribute("fullName", newUser.getFullName());
            session.setAttribute("userRole", newUser.getRole());

            CookieUtil.setCookie(response, CookieUtil.COOKIE_REMEMBER_USERNAME, newUser.getUsername(), 30 * 24 * 60 * 60, request.getContextPath());
            response.sendRedirect(request.getContextPath() + "/dashboard?msg=account_created");
        } else {
            request.setAttribute("errorMessage", "We couldn't create your account right now. Please try again.");
            request.setAttribute("activeTab", "register");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}
