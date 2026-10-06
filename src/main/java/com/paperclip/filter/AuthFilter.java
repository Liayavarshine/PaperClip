package com.paperclip.filter;

import com.paperclip.util.CookieUtil;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Authentication and User State Filter.
 * Enforces session authentication for all protected resources.
 */
@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String path = request.getRequestURI().substring(request.getContextPath().length());

        // Allow static assets, API endpoints, login, register, and logout
        if (path.startsWith("/assets/") || 
            path.startsWith("/api/") ||
            path.equals("/login") || 
            path.equals("/register") || 
            path.equals("/logout") || 
            path.equals("/index.jsp") || 
            path.equals("/favicon.ico")) {
            
            // Still propagate theme cookie if present
            applyThemePreference(request);
            chain.doFilter(req, res);
            return;
        }

        // Check authentication state in HttpSession
        HttpSession session = request.getSession(false);
        boolean isLoggedIn = (session != null && session.getAttribute("user") != null);

        if (!isLoggedIn) {
            // Unauthenticated user -> redirect to login
            response.sendRedirect(request.getContextPath() + "/login?msg=auth_required");
            return;
        }

        // Apply UI theme preference from Cookie
        applyThemePreference(request);

        chain.doFilter(req, res);
    }

    private void applyThemePreference(HttpServletRequest request) {
        String themeCookie = CookieUtil.getCookieValue(request, CookieUtil.COOKIE_THEME_PREFERENCE);
        if (themeCookie != null && !themeCookie.trim().isEmpty()) {
            request.setAttribute("currentTheme", themeCookie.trim());
        } else {
            request.setAttribute("currentTheme", "dark"); // Modern Paperclip dark theme by default
        }
    }

    @Override
    public void destroy() {
    }
}
