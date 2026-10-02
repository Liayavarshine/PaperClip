package com.paperclip.util;

import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.net.URLDecoder;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * Utility class for managing HTTP Cookies (Remember Me, Theme, UI preferences).
 * Strictly avoids storing sensitive information like passwords.
 */
public class CookieUtil {

    public static final String COOKIE_REMEMBER_USERNAME = "remember_username";
    public static final String COOKIE_THEME_PREFERENCE = "paperclip_theme";
    public static final String COOKIE_SIDEBAR_COLLAPSED = "paperclip_sidebar_collapsed";

    /**
     * Retrieve a cookie's decoded value by name.
     */
    public static String getCookieValue(HttpServletRequest request, String name) {
        if (request == null || request.getCookies() == null || name == null) {
            return null;
        }
        for (Cookie cookie : request.getCookies()) {
            if (name.equals(cookie.getName())) {
                try {
                    return URLDecoder.decode(cookie.getValue(), StandardCharsets.UTF_8);
                } catch (Exception e) {
                    return cookie.getValue();
                }
            }
        }
        return null;
    }

    /**
     * Store a cookie with URL-encoding, path, and maxAge.
     */
    public static void setCookie(HttpServletResponse response, String name, String value, int maxAgeSeconds, String path) {
        if (response == null || name == null) {
            return;
        }
        try {
            String encodedValue = (value != null) ? URLEncoder.encode(value, StandardCharsets.UTF_8) : "";
            Cookie cookie = new Cookie(name, encodedValue);
            cookie.setMaxAge(maxAgeSeconds);
            cookie.setPath(path != null ? path : "/");
            cookie.setHttpOnly(false); // Accessible for theme switcher JS if needed
            response.addCookie(cookie);
        } catch (Exception e) {
            // Log or ignore
        }
    }

    /**
     * Delete an existing cookie by setting maxAge to 0.
     */
    public static void deleteCookie(HttpServletResponse response, String name, String path) {
        if (response == null || name == null) {
            return;
        }
        Cookie cookie = new Cookie(name, "");
        cookie.setMaxAge(0);
        cookie.setPath(path != null ? path : "/");
        response.addCookie(cookie);
    }
}
