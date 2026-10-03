package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.AgentDAO;
import com.paperclip.dao.TaskDAO;
import com.paperclip.dao.TaskResultDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.AgentActivity;
import com.paperclip.model.Task;
import com.paperclip.model.TaskResult;
import com.paperclip.service.AIService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;

/**
 * Controller executing AI Agents on tasks with budget protection and telemetry logging.
 */
@WebServlet("/run-agent")
public class AIAgentExecutionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final TaskDAO taskDAO = new TaskDAO();
    private final AgentDAO agentDAO = new AgentDAO();
    private final TaskResultDAO resultDAO = new TaskResultDAO();
    private final AgentActivityDAO activityDAO = new AgentActivityDAO();
    private final AIService aiService = new AIService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processExecution(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processExecution(request, response);
    }

    private void processExecution(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String taskIdStr = request.getParameter("taskId");
        if (taskIdStr == null || taskIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/tasks?error=missing_task_id");
            return;
        }

        int taskId;
        try {
            taskId = Integer.parseInt(taskIdStr.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/tasks?error=invalid_task_id");
            return;
        }

        Task task = taskDAO.findById(taskId);
        if (task == null) {
            response.sendRedirect(request.getContextPath() + "/tasks?error=task_not_found");
            return;
        }

        if (task.getAssignedAgentId() == null || task.getAssignedAgentId() <= 0) {
            response.sendRedirect(request.getContextPath() + "/tasks?action=edit&id=" + taskId + "&error=no_agent_assigned");
            return;
        }

        Agent agent = agentDAO.findById(task.getAssignedAgentId());
        if (agent == null) {
            response.sendRedirect(request.getContextPath() + "/tasks?action=view&id=" + taskId + "&error=agent_not_found");
            return;
        }

        // 1. Check if agent is active
        if (!"ACTIVE".equalsIgnoreCase(agent.getStatus())) {
            response.sendRedirect(request.getContextPath() + "/tasks?action=view&id=" + taskId + "&error=agent_inactive");
            return;
        }

        // 2. Cost Monitoring & Budget Safeguard (Feature 8)
        if (agent.isBudgetExceeded()) {
            // Log budget limit violation attempt
            activityDAO.logActivity(new AgentActivity(
                    agent.getAgentId(),
                    task.getTaskId(),
                    "Budget Limit Blocked",
                    "Blocked",
                    "Execution halted: Agent '" + agent.getName() + "' exhausted monthly budget (Used: ₹" +
                    agent.getUsedBudget() + " / Budget: ₹" + agent.getMonthlyBudget() + ")",
                    BigDecimal.ZERO
            ));

            response.sendRedirect(request.getContextPath() + "/tasks?action=view&id=" + taskId +
                    "&error=budget_exceeded&agentName=" + java.net.URLEncoder.encode(agent.getName(), java.nio.charset.StandardCharsets.UTF_8));
            return;
        }

        // 3. Mark task In Progress temporarily
        taskDAO.updateTaskStatus(taskId, "IN_PROGRESS");

        try {
            // 4. Run AI Agent via AIService
            AIService.AIResponse aiResponse = aiService.executeTask(agent, task);

            // 5. Store Result in task_results
            TaskResult taskResult = new TaskResult();
            taskResult.setTaskId(taskId);
            taskResult.setAgentId(agent.getAgentId());
            taskResult.setPromptSent(aiResponse.getPromptSent());
            taskResult.setResultContent(aiResponse.getContent());
            taskResult.setTokensUsed(aiResponse.getTokensUsed());
            taskResult.setExecutionCost(aiResponse.getCost());
            taskResult.setAiModelUsed(aiResponse.getModelUsed());

            resultDAO.createResult(taskResult);

            // 6. Deduct/Track budget on Agent
            agentDAO.addUsedBudget(agent.getAgentId(), aiResponse.getCost());

            // 7. Update Task Status to AWAITING_APPROVAL (Human Review required)
            taskDAO.updateTaskStatus(taskId, "AWAITING_APPROVAL");

            // 8. Log telemetry in agent_activity
            activityDAO.logActivity(new AgentActivity(
                    agent.getAgentId(),
                    task.getTaskId(),
                    "AI Task Executed",
                    "Success",
                    agent.getName() + " (" + agent.getRole() + ") generated output using " + aiResponse.getModelUsed() +
                    " (" + aiResponse.getTokensUsed() + " tokens)",
                    aiResponse.getCost()
            ));

            // 9. Redirect to task result view
            response.sendRedirect(request.getContextPath() + "/task-result?resultId=" + taskResult.getResultId() +
                    "&isLive=" + aiResponse.isLiveApi() + "&msg=execution_success");

        } catch (Exception e) {
            e.printStackTrace();
            taskDAO.updateTaskStatus(taskId, "PENDING");
            activityDAO.logActivity(new AgentActivity(
                    agent.getAgentId(),
                    task.getTaskId(),
                    "AI Execution Failed",
                    "Failed",
                    "Error executing agent: " + e.getMessage(),
                    BigDecimal.ZERO
            ));

            response.sendRedirect(request.getContextPath() + "/tasks?action=view&id=" + taskId +
                    "&error=" + java.net.URLEncoder.encode("We encountered an issue while running this task. Please try again.", java.nio.charset.StandardCharsets.UTF_8));
        }
    }
}
