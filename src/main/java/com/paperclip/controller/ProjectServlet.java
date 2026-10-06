package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.ProjectDAO;
import com.paperclip.dao.TaskDAO;
import com.paperclip.model.AgentActivity;
import com.paperclip.model.Project;
import com.paperclip.model.Task;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.util.List;

/**
 * Controller for Projects and Organizational Goal management.
 */
@WebServlet("/projects")
public class ProjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final ProjectDAO projectDAO = new ProjectDAO();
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
                request.setAttribute("project", new Project());
                request.setAttribute("isEdit", false);
                request.getRequestDispatcher("/WEB-INF/views/project-form.jsp").forward(request, response);
                break;
            case "edit":
                showEditForm(request, response);
                break;
            case "view":
                showProjectDetails(request, response);
                break;
            case "delete":
                deleteProject(request, response);
                break;
            case "list":
            default:
                listProjects(request, response);
                break;
        }
    }

    private void listProjects(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer sessionUserId = (Integer) request.getSession().getAttribute("userId");
        String scope = request.getParameter("scope");
        List<Project> projects;
        if ("my".equalsIgnoreCase(scope) && sessionUserId != null) {
            projects = projectDAO.findProjectsByUserId(sessionUserId);
        } else {
            projects = projectDAO.findAllProjects();
        }
        request.setAttribute("projects", projects);
        request.setAttribute("currentScope", (scope != null ? scope : "all"));
        request.getRequestDispatcher("/WEB-INF/views/projects.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/projects");
            return;
        }
        int projectId = Integer.parseInt(idStr);
        Project project = projectDAO.findById(projectId);
        if (project == null) {
            response.sendRedirect(request.getContextPath() + "/projects?error=not_found");
            return;
        }
        request.setAttribute("project", project);
        request.setAttribute("isEdit", true);
        request.getRequestDispatcher("/WEB-INF/views/project-form.jsp").forward(request, response);
    }

    private void showProjectDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/projects");
            return;
        }
        int projectId = Integer.parseInt(idStr);
        Project project = projectDAO.findById(projectId);
        if (project == null) {
            response.sendRedirect(request.getContextPath() + "/projects?error=not_found");
            return;
        }
        List<Task> tasks = taskDAO.findTasks(projectId, null, null);
        request.setAttribute("project", project);
        request.setAttribute("tasks", tasks);
        request.getRequestDispatcher("/WEB-INF/views/project-details.jsp").forward(request, response);
    }

    private void deleteProject(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            int projectId = Integer.parseInt(idStr);
            projectDAO.deleteProject(projectId);
            activityDAO.logActivity(new AgentActivity(null, null, "Project Deleted", "Warning",
                    "Project ID " + projectId + " removed", BigDecimal.ZERO));
        }
        response.sendRedirect(request.getContextPath() + "/projects?msg=project_deleted");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("projectId");
        String name = request.getParameter("name");
        String goal = request.getParameter("goal");
        String description = request.getParameter("description");
        String status = request.getParameter("status");
        String startDateStr = request.getParameter("startDate");
        String targetDateStr = request.getParameter("targetDate");

        if (name == null || name.trim().isEmpty() || goal == null || goal.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Project Name and Goal Definition are required.");
            request.setAttribute("project", new Project());
            request.getRequestDispatcher("/WEB-INF/views/project-form.jsp").forward(request, response);
            return;
        }

        Project project = new Project();
        boolean isEdit = (idStr != null && !idStr.trim().isEmpty());
        if (isEdit) {
            project.setProjectId(Integer.parseInt(idStr.trim()));
        }

        project.setName(name.trim());
        project.setGoal(goal.trim());
        project.setDescription(description != null ? description.trim() : "");
        project.setStatus(status != null ? status.trim() : "IN_PROGRESS");

        if (startDateStr != null && !startDateStr.trim().isEmpty()) {
            try {
                project.setStartDate(Date.valueOf(startDateStr.trim()));
            } catch (Exception ignored) {
            }
        }
        if (targetDateStr != null && !targetDateStr.trim().isEmpty()) {
            try {
                project.setTargetDate(Date.valueOf(targetDateStr.trim()));
            } catch (Exception ignored) {
            }
        }

        Integer sessionUserId = (Integer) request.getSession().getAttribute("userId");
        if (!isEdit && sessionUserId != null) {
            project.setUserId(sessionUserId);
        }

        boolean success;
        if (isEdit) {
            success = projectDAO.updateProject(project);
            activityDAO.logActivity(new AgentActivity(null, null, "Project Updated", "Success",
                    "Project '" + project.getName() + "' updated", BigDecimal.ZERO));
        } else {
            success = projectDAO.createProject(project);
            activityDAO.logActivity(new AgentActivity(null, null, "Project Created", "Success",
                    "New Goal defined: " + project.getName(), BigDecimal.ZERO));
        }

        if (success) {
            response.sendRedirect(request.getContextPath() + "/projects?msg=saved");
        } else {
            request.setAttribute("errorMessage", "Failed to save project.");
            request.setAttribute("project", project);
            request.setAttribute("isEdit", isEdit);
            request.getRequestDispatcher("/WEB-INF/views/project-form.jsp").forward(request, response);
        }
    }
}
