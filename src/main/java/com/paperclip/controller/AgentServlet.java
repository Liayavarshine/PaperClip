package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.AgentDAO;
import com.paperclip.dao.TaskDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.AgentActivity;
import com.paperclip.model.Task;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * Controller for AI Agent lifecycle management, hierarchy view, and budget controls.
 */
@WebServlet("/agents")
public class AgentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final AgentDAO agentDAO = new AgentDAO();
    private final TaskDAO taskDAO = new TaskDAO();
    private final AgentActivityDAO activityDAO = new AgentActivityDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "new":
                showNewForm(request, response);
                break;
            case "edit":
                showEditForm(request, response);
                break;
            case "view":
                showAgentDetails(request, response);
                break;
            case "toggle":
                toggleAgentStatus(request, response);
                break;
            case "reset-budget":
                resetAgentBudget(request, response);
                break;
            case "delete":
                deleteAgent(request, response);
                break;
            case "list":
            default:
                listAgents(request, response);
                break;
        }
    }

    private void listAgents(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Agent> agents = agentDAO.findAllAgents();
        List<Agent> hierarchy = agentDAO.getOrgHierarchy();

        request.setAttribute("agents", agents);
        request.setAttribute("hierarchy", hierarchy);
        request.getRequestDispatcher("/WEB-INF/views/agents.jsp").forward(request, response);
    }

    private void showNewForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Agent> potentialParents = agentDAO.findAllAgents();
        request.setAttribute("potentialParents", potentialParents);
        request.setAttribute("agent", new Agent());
        request.setAttribute("isEdit", false);
        request.getRequestDispatcher("/WEB-INF/views/agent-form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/agents");
            return;
        }
        int agentId = Integer.parseInt(idStr);
        Agent agent = agentDAO.findById(agentId);
        if (agent == null) {
            response.sendRedirect(request.getContextPath() + "/agents?error=not_found");
            return;
        }
        List<Agent> potentialParents = agentDAO.findAllAgents();
        request.setAttribute("potentialParents", potentialParents);
        request.setAttribute("agent", agent);
        request.setAttribute("isEdit", true);
        request.getRequestDispatcher("/WEB-INF/views/agent-form.jsp").forward(request, response);
    }

    private void showAgentDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/agents");
            return;
        }
        int agentId = Integer.parseInt(idStr);
        Agent agent = agentDAO.findById(agentId);
        if (agent == null) {
            response.sendRedirect(request.getContextPath() + "/agents?error=not_found");
            return;
        }

        List<Task> agentTasks = taskDAO.findTasks(null, null, agentId);
        List<AgentActivity> activities = activityDAO.findAllActivities(agentId, null);

        request.setAttribute("agent", agent);
        request.setAttribute("agentTasks", agentTasks);
        request.setAttribute("activities", activities);
        request.getRequestDispatcher("/WEB-INF/views/agent-details.jsp").forward(request, response);
    }

    private void toggleAgentStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            int agentId = Integer.parseInt(idStr);
            agentDAO.toggleStatus(agentId);
            activityDAO.logActivity(new AgentActivity(agentId, null, "Agent Status Toggled", "Info",
                    "Agent status toggled", BigDecimal.ZERO));
        }
        response.sendRedirect(request.getContextPath() + "/agents?msg=status_updated");
    }

    private void resetAgentBudget(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            int agentId = Integer.parseInt(idStr);
            agentDAO.resetBudget(agentId);
            activityDAO.logActivity(new AgentActivity(agentId, null, "Budget Reset", "Success",
                    "Agent used budget reset to ₹0.00", BigDecimal.ZERO));
        }
        response.sendRedirect(request.getContextPath() + "/agents?msg=budget_reset");
    }

    private void deleteAgent(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            int agentId = Integer.parseInt(idStr);
            agentDAO.deleteAgent(agentId);
            activityDAO.logActivity(new AgentActivity(null, null, "Agent Deleted", "Warning",
                    "Agent ID " + agentId + " removed from organization", BigDecimal.ZERO));
        }
        response.sendRedirect(request.getContextPath() + "/agents?msg=agent_deleted");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("agentId");
        String name = request.getParameter("name");
        String role = request.getParameter("role");
        String description = request.getParameter("description");
        String aiProvider = request.getParameter("aiProvider");
        String aiModel = request.getParameter("aiModel");
        String status = request.getParameter("status");
        String monthlyBudgetStr = request.getParameter("monthlyBudget");
        String parentAgentIdStr = request.getParameter("parentAgentId");
        String systemPrompt = request.getParameter("systemPrompt");
        String avatarColor = request.getParameter("avatarColor");

        if (name == null || name.trim().isEmpty() || role == null || role.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Agent Name and Role are required.");
            showNewForm(request, response);
            return;
        }

        Agent agent = new Agent();
        boolean isEdit = (idStr != null && !idStr.trim().isEmpty());
        if (isEdit) {
            agent.setAgentId(Integer.parseInt(idStr.trim()));
        }

        agent.setName(name.trim());
        agent.setRole(role.trim());
        agent.setDescription(description != null ? description.trim() : "");
        agent.setAiProvider(aiProvider != null ? aiProvider.trim() : "Google Gemini");
        agent.setAiModel(aiModel != null ? aiModel.trim() : "gemini-1.5-flash");
        agent.setStatus(status != null ? status.trim() : "ACTIVE");

        try {
            agent.setMonthlyBudget(new BigDecimal(monthlyBudgetStr != null ? monthlyBudgetStr.trim() : "100.00"));
        } catch (Exception e) {
            agent.setMonthlyBudget(new BigDecimal("100.00"));
        }

        if (parentAgentIdStr != null && !parentAgentIdStr.trim().isEmpty() && !parentAgentIdStr.equals("0")) {
            agent.setParentAgentId(Integer.parseInt(parentAgentIdStr.trim()));
        } else {
            agent.setParentAgentId(null);
        }

        agent.setSystemPrompt(systemPrompt != null ? systemPrompt.trim() : "");
        agent.setAvatarColor(avatarColor != null && !avatarColor.trim().isEmpty() ? avatarColor.trim() : "#4f46e5");

        boolean success;
        if (isEdit) {
            success = agentDAO.updateAgent(agent);
            activityDAO.logActivity(new AgentActivity(agent.getAgentId(), null, "Agent Updated", "Success",
                    "Agent " + agent.getName() + " profile updated", BigDecimal.ZERO));
        } else {
            success = agentDAO.createAgent(agent);
            activityDAO.logActivity(new AgentActivity(agent.getAgentId(), null, "Agent Created", "Success",
                    "New Agent " + agent.getName() + " onboarded to organization", BigDecimal.ZERO));
        }

        if (success) {
            response.sendRedirect(request.getContextPath() + "/agents?msg=saved");
        } else {
            request.setAttribute("errorMessage", "Failed to save agent details.");
            if (isEdit) {
                showEditForm(request, response);
            } else {
                showNewForm(request, response);
            }
        }
    }
}
