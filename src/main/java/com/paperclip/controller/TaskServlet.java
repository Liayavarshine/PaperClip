package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.AgentDAO;
import com.paperclip.dao.ProjectDAO;
import com.paperclip.dao.TaskDAO;
import com.paperclip.dao.TaskResultDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.AgentActivity;
import com.paperclip.model.Project;
import com.paperclip.model.Task;
import com.paperclip.model.TaskResult;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * Controller for Task creation, assignment to AI Agents, prioritization, and lifecycle management.
 */
@WebServlet("/tasks")
public class TaskServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final TaskDAO taskDAO = new TaskDAO();
    private final ProjectDAO projectDAO = new ProjectDAO();
    private final AgentDAO agentDAO = new AgentDAO();
    private final TaskResultDAO resultDAO = new TaskResultDAO();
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
                showTaskDetails(request, response);
                break;
            case "delete":
                deleteTask(request, response);
                break;
            case "list":
            default:
                listTasks(request, response);
                break;
        }
    }

    private void listTasks(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String projParam = request.getParameter("projectId");
        String statusParam = request.getParameter("status");
        String agentParam = request.getParameter("agentId");

        Integer projectId = (projParam != null && !projParam.isEmpty()) ? Integer.parseInt(projParam) : null;
        Integer agentId = (agentParam != null && !agentParam.isEmpty()) ? Integer.parseInt(agentParam) : null;

        List<Task> tasks = taskDAO.findTasks(projectId, statusParam, agentId);
        List<Project> projects = projectDAO.findAllProjects();
        List<Agent> agents = agentDAO.findAllAgents();

        request.setAttribute("tasks", tasks);
        request.setAttribute("projects", projects);
        request.setAttribute("agents", agents);
        request.setAttribute("selectedProject", projectId);
        request.setAttribute("selectedStatus", statusParam);
        request.setAttribute("selectedAgent", agentId);

        request.getRequestDispatcher("/WEB-INF/views/tasks.jsp").forward(request, response);
    }

    private void showNewForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Project> projects = projectDAO.findAllProjects();
        List<Agent> agents = agentDAO.findActiveAgents();

        String preselectedProj = request.getParameter("projectId");
        Task task = new Task();
        if (preselectedProj != null && !preselectedProj.isEmpty()) {
            task.setProjectId(Integer.parseInt(preselectedProj));
        }

        request.setAttribute("task", task);
        request.setAttribute("projects", projects);
        request.setAttribute("agents", agents);
        request.setAttribute("isEdit", false);
        request.getRequestDispatcher("/WEB-INF/views/task-form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/tasks");
            return;
        }
        int taskId = Integer.parseInt(idStr);
        Task task = taskDAO.findById(taskId);
        if (task == null) {
            response.sendRedirect(request.getContextPath() + "/tasks?error=not_found");
            return;
        }

        List<Project> projects = projectDAO.findAllProjects();
        List<Agent> agents = agentDAO.findActiveAgents();

        request.setAttribute("task", task);
        request.setAttribute("projects", projects);
        request.setAttribute("agents", agents);
        request.setAttribute("isEdit", true);
        request.getRequestDispatcher("/WEB-INF/views/task-form.jsp").forward(request, response);
    }

    private void showTaskDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/tasks");
            return;
        }
        int taskId = Integer.parseInt(idStr);
        Task task = taskDAO.findById(taskId);
        if (task == null) {
            response.sendRedirect(request.getContextPath() + "/tasks?error=not_found");
            return;
        }

        TaskResult latestResult = resultDAO.findLatestByTaskId(taskId);
        List<TaskResult> allResults = resultDAO.findAllByTaskId(taskId);

        request.setAttribute("task", task);
        request.setAttribute("latestResult", latestResult);
        request.setAttribute("allResults", allResults);

        request.getRequestDispatcher("/WEB-INF/views/task-details.jsp").forward(request, response);
    }

    private void deleteTask(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            int taskId = Integer.parseInt(idStr);
            taskDAO.deleteTask(taskId);
            activityDAO.logActivity(new AgentActivity(null, null, "Task Deleted", "Warning",
                    "Task ID " + taskId + " deleted", BigDecimal.ZERO));
        }
        response.sendRedirect(request.getContextPath() + "/tasks?msg=task_deleted");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("taskId");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String projectIdStr = request.getParameter("projectId");
        String assignedAgentIdStr = request.getParameter("assignedAgentId");
        String priority = request.getParameter("priority");
        String status = request.getParameter("status");

        if (title == null || title.trim().isEmpty() || projectIdStr == null || projectIdStr.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Task Title and Project selection are required.");
            showNewForm(request, response);
            return;
        }

        Task task = new Task();
        boolean isEdit = (idStr != null && !idStr.trim().isEmpty());
        if (isEdit) {
            task.setTaskId(Integer.parseInt(idStr.trim()));
        }

        task.setTitle(title.trim());
        task.setDescription(description != null ? description.trim() : "");
        task.setProjectId(Integer.parseInt(projectIdStr.trim()));
        task.setPriority(priority != null ? priority.trim() : "MEDIUM");

        Integer agentId = null;
        if (assignedAgentIdStr != null && !assignedAgentIdStr.trim().isEmpty() && !assignedAgentIdStr.equals("0")) {
            agentId = Integer.parseInt(assignedAgentIdStr.trim());
        }
        task.setAssignedAgentId(agentId);

        // Compute status logically
        if (status != null && !status.trim().isEmpty()) {
            task.setStatus(status.trim());
        } else {
            task.setStatus(agentId != null ? "ASSIGNED" : "PENDING");
        }

        boolean success;
        if (isEdit) {
            success = taskDAO.updateTask(task);
            activityDAO.logActivity(new AgentActivity(task.getAssignedAgentId(), task.getTaskId(), "Task Updated", "Info",
                    "Task '" + task.getTitle() + "' updated", BigDecimal.ZERO));
        } else {
            success = taskDAO.createTask(task);
            activityDAO.logActivity(new AgentActivity(task.getAssignedAgentId(), task.getTaskId(), "Task Created", "Success",
                    "Task created and assigned: " + task.getTitle(), BigDecimal.ZERO));
        }

        if (success) {
            response.sendRedirect(request.getContextPath() + "/tasks?msg=saved");
        } else {
            request.setAttribute("errorMessage", "Failed to save task.");
            if (isEdit) {
                showEditForm(request, response);
            } else {
                showNewForm(request, response);
            }
        }
    }
}
