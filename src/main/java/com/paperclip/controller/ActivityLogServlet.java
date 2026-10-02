package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.AgentDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.AgentActivity;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * Controller for viewing system activity logs and audit telemetry.
 */
@WebServlet("/activity-logs")
public class ActivityLogServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final AgentActivityDAO activityDAO = new AgentActivityDAO();
    private final AgentDAO agentDAO = new AgentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String agentIdParam = request.getParameter("agentId");
        String statusParam = request.getParameter("status");

        Integer agentId = (agentIdParam != null && !agentIdParam.trim().isEmpty())
                ? Integer.parseInt(agentIdParam.trim()) : null;

        List<AgentActivity> activities = activityDAO.findAllActivities(agentId, statusParam);
        List<Agent> agents = agentDAO.findAllAgents();

        request.setAttribute("activities", activities);
        request.setAttribute("agents", agents);
        request.setAttribute("selectedAgent", agentId);
        request.setAttribute("selectedStatus", statusParam);

        request.getRequestDispatcher("/WEB-INF/views/activity-logs.jsp").forward(request, response);
    }
}
