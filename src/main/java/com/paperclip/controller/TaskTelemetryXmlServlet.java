package com.paperclip.controller;

import com.paperclip.dao.TaskDAO;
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
import java.io.PrintWriter;
import java.time.Instant;
import java.util.List;

/**
 * RESTful XML Endpoint delivering project tasks in XML format.
 * Consumed by AJAX for live task board filtering and XML exports.
 */
@WebServlet("/api/xml/tasks")
public class TaskTelemetryXmlServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final TaskDAO taskDAO = new TaskDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/xml;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache");

        try {
            String statusParam = request.getParameter("status");
            String projParam = request.getParameter("projectId");
            Integer projectId = (projParam != null && !projParam.isEmpty()) ? Integer.parseInt(projParam) : null;

            List<Task> tasks = taskDAO.findTasks(projectId, statusParam, null);

            Document doc = XmlUtil.createDocument();
            Element root = doc.createElement("taskList");
            root.setAttribute("count", String.valueOf(tasks.size()));
            root.setAttribute("timestamp", Instant.now().toString());
            doc.appendChild(root);

            for (Task t : tasks) {
                Element taskEl = doc.createElement("task");
                taskEl.setAttribute("id", String.valueOf(t.getTaskId()));
                taskEl.setAttribute("priority", t.getPriority());
                taskEl.setAttribute("status", t.getStatus());

                XmlUtil.appendChildElement(doc, taskEl, "title", t.getTitle());
                XmlUtil.appendChildElement(doc, taskEl, "description", t.getDescription());
                XmlUtil.appendChildElement(doc, taskEl, "projectName", t.getProjectName());
                XmlUtil.appendChildElement(doc, taskEl, "assignedAgentName", t.getAssignedAgentName() != null ? t.getAssignedAgentName() : "Unassigned");
                XmlUtil.appendChildElement(doc, taskEl, "assignedAgentRole", t.getAssignedAgentRole() != null ? t.getAssignedAgentRole() : "");
                XmlUtil.appendChildElement(doc, taskEl, "createdAt", String.valueOf(t.getCreatedAt()));

                root.appendChild(taskEl);
            }

            PrintWriter out = response.getWriter();
            out.write(XmlUtil.documentToString(doc));
            out.flush();

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("<error><message>" + e.getMessage() + "</message></error>");
        }
    }
}
