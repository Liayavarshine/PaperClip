package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.AgentDAO;
import com.paperclip.dao.ProjectDAO;
import com.paperclip.dao.TaskDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.AgentActivity;
import com.paperclip.model.Project;
import com.paperclip.model.Task;
import com.paperclip.util.XmlUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.w3c.dom.Document;
import org.w3c.dom.Element;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * Controller for the AJAX & XML Exploration Hub and XML Data Importer.
 */
@WebServlet("/xml-center")
public class XmlCenterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final TaskDAO taskDAO = new TaskDAO();
    private final ProjectDAO projectDAO = new ProjectDAO();
    private final AgentDAO agentDAO = new AgentDAO();
    private final AgentActivityDAO activityDAO = new AgentActivityDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Project> projects = projectDAO.findAllProjects();
        List<Agent> agents = agentDAO.findAllAgents();
        List<Task> tasks = taskDAO.findTasks(null, null, null);

        request.setAttribute("projects", projects);
        request.setAttribute("agents", agents);
        request.setAttribute("tasks", tasks);

        request.getRequestDispatcher("/WEB-INF/views/xml-center.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("import_xml".equalsIgnoreCase(action)) {
            String xmlPayload = request.getParameter("xmlPayload");
            if (xmlPayload == null || xmlPayload.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Please provide task data to import.");
                doGet(request, response);
                return;
            }

            try {
                // Parse XML using standard Java DOM DocumentBuilder
                Document doc = XmlUtil.parseXml(xmlPayload.trim());
                Element root = doc.getDocumentElement();

                String title = XmlUtil.getElementText(root, "title", null);
                String description = XmlUtil.getElementText(root, "description", null);
                String projIdStr = XmlUtil.getElementText(root, "projectId", "1");
                String agentIdStr = XmlUtil.getElementText(root, "assignedAgentId", "0");
                String priority = XmlUtil.getElementText(root, "priority", "MEDIUM");

                if (title == null || title.isEmpty() || description == null || description.isEmpty()) {
                    request.setAttribute("errorMessage", "Please ensure both a title and description are provided.");
                    doGet(request, response);
                    return;
                }

                Task task = new Task();
                task.setTitle(title);
                task.setDescription(description);
                task.setProjectId(Integer.parseInt(projIdStr));
                int agentId = Integer.parseInt(agentIdStr);
                task.setAssignedAgentId(agentId > 0 ? agentId : null);
                task.setPriority(priority);
                task.setStatus(agentId > 0 ? "ASSIGNED" : "PENDING");

                taskDAO.createTask(task);

                activityDAO.logActivity(new AgentActivity(
                        task.getAssignedAgentId(),
                        task.getTaskId(),
                        "Task Imported",
                        "Success",
                        "Task '" + task.getTitle() + "' successfully imported",
                        BigDecimal.ZERO
                ));

                response.sendRedirect(request.getContextPath() + "/xml-center?msg=xml_imported&taskId=" + task.getTaskId());

            } catch (Exception e) {
                e.printStackTrace();
                request.setAttribute("errorMessage", "We couldn't process this information. Please check the format and try again.");
                doGet(request, response);
            }
        } else {
            doGet(request, response);
        }
    }
}
