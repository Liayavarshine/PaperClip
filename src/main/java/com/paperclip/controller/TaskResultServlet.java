package com.paperclip.controller;

import com.paperclip.dao.AgentDAO;
import com.paperclip.dao.TaskDAO;
import com.paperclip.dao.TaskResultDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.Task;
import com.paperclip.model.TaskResult;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Controller for displaying AI-generated results, token usage, cost, and quick review actions.
 */
@WebServlet("/task-result")
public class TaskResultServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final TaskResultDAO resultDAO = new TaskResultDAO();
    private final TaskDAO taskDAO = new TaskDAO();
    private final AgentDAO agentDAO = new AgentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String resultIdStr = request.getParameter("resultId");
        String taskIdStr = request.getParameter("taskId");

        TaskResult taskResult = null;

        if (resultIdStr != null && !resultIdStr.trim().isEmpty()) {
            taskResult = resultDAO.findById(Integer.parseInt(resultIdStr.trim()));
        } else if (taskIdStr != null && !taskIdStr.trim().isEmpty()) {
            taskResult = resultDAO.findLatestByTaskId(Integer.parseInt(taskIdStr.trim()));
        }

        if (taskResult == null) {
            response.sendRedirect(request.getContextPath() + "/tasks?error=result_not_found");
            return;
        }

        Task task = taskDAO.findById(taskResult.getTaskId());
        Agent agent = agentDAO.findById(taskResult.getAgentId());

        request.setAttribute("taskResult", taskResult);
        request.setAttribute("task", task);
        request.setAttribute("agent", agent);

        request.getRequestDispatcher("/WEB-INF/views/task-result.jsp").forward(request, response);
    }
}
