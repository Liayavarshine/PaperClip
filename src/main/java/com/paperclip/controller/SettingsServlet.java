package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.AgentDAO;
import com.paperclip.dao.SystemSettingDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.AgentActivity;
import com.paperclip.util.CookieUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * Controller for managing AI configuration, Token Billing rates, and UI Cookie preferences.
 */
@WebServlet("/settings")
public class SettingsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final SystemSettingDAO settingDAO = new SystemSettingDAO();
    private final AgentDAO agentDAO = new AgentDAO();
    private final AgentActivityDAO activityDAO = new AgentActivityDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        // Fast theme toggle via GET (e.g., from top navbar)
        if ("toggle-theme".equalsIgnoreCase(action)) {
            String currentTheme = CookieUtil.getCookieValue(request, CookieUtil.COOKIE_THEME_PREFERENCE);
            String newTheme = "light".equalsIgnoreCase(currentTheme) ? "dark" : "light";
            CookieUtil.setCookie(response, CookieUtil.COOKIE_THEME_PREFERENCE, newTheme, 365 * 24 * 60 * 60, request.getContextPath());
            
            String referer = request.getHeader("Referer");
            if (referer != null && !referer.isEmpty()) {
                response.sendRedirect(referer);
            } else {
                response.sendRedirect(request.getContextPath() + "/dashboard");
            }
            return;
        }

        Map<String, String> settings = settingDAO.getAllSettings();
        String currentTheme = CookieUtil.getCookieValue(request, CookieUtil.COOKIE_THEME_PREFERENCE);
        if (currentTheme == null) currentTheme = "dark";

        request.setAttribute("settings", settings);
        request.setAttribute("currentTheme", currentTheme);
        request.getRequestDispatcher("/WEB-INF/views/settings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("save_settings".equalsIgnoreCase(action)) {
            String groqApiKey = request.getParameter("groqApiKey");
            String geminiApiKey = request.getParameter("geminiApiKey");
            String costPer1k = request.getParameter("costPer1k");
            String orgName = request.getParameter("orgName");
            String theme = request.getParameter("theme");

            if (groqApiKey != null) {
                settingDAO.updateSetting("GROQ_API_KEY", groqApiKey.trim());
            }
            if (geminiApiKey != null) {
                settingDAO.updateSetting("GEMINI_API_KEY", geminiApiKey.trim());
            }
            if (costPer1k != null && !costPer1k.trim().isEmpty()) {
                settingDAO.updateSetting("COST_PER_1K_TOKENS", costPer1k.trim());
            }
            if (orgName != null && !orgName.trim().isEmpty()) {
                settingDAO.updateSetting("ORGANIZATION_NAME", orgName.trim());
            }
            if (theme != null && !theme.trim().isEmpty()) {
                CookieUtil.setCookie(response, CookieUtil.COOKIE_THEME_PREFERENCE, theme.trim(), 365 * 24 * 60 * 60, request.getContextPath());
            }

            activityDAO.logActivity(new AgentActivity(null, null, "Settings Updated", "Info",
                    "System settings and AI parameters updated", BigDecimal.ZERO));

            response.sendRedirect(request.getContextPath() + "/settings?msg=settings_saved");
        } else if ("reset_all_budgets".equalsIgnoreCase(action)) {
            List<Agent> agents = agentDAO.findAllAgents();
            for (Agent a : agents) {
                agentDAO.resetBudget(a.getAgentId());
            }
            activityDAO.logActivity(new AgentActivity(null, null, "All Budgets Reset", "Success",
                    "Reset used budgets for all agents to ₹0.00", BigDecimal.ZERO));
            response.sendRedirect(request.getContextPath() + "/settings?msg=budgets_reset");
        } else {
            response.sendRedirect(request.getContextPath() + "/settings");
        }
    }
}
