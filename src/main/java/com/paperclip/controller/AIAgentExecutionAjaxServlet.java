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
import com.paperclip.util.XmlUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.w3c.dom.CDATASection;
import org.w3c.dom.Document;
import org.w3c.dom.Element;

import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;

/**
 * AJAX Endpoint executing AI Agents on tasks asynchronously and returning XML payload.
 * Demonstrates AJAX (Asynchronous JavaScript and XML) architecture.
 */
@WebServlet("/api/ajax/run-agent")
public class AIAgentExecutionAjaxServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final TaskDAO taskDAO = new TaskDAO();
    private final AgentDAO agentDAO = new AgentDAO();
    private final TaskResultDAO resultDAO = new TaskResultDAO();
    private final AgentActivityDAO activityDAO = new AgentActivityDAO();
    private final AIService aiService = new AIService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/xml;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache");

        String taskIdStr = request.getParameter("taskId");
        Document doc = XmlUtil.createDocument();
        Element root = doc.createElement("executionResult");
        doc.appendChild(root);

        if (taskIdStr == null || taskIdStr.trim().isEmpty()) {
            root.setAttribute("success", "false");
            XmlUtil.appendChildElement(doc, root, "error", "Missing taskId parameter");
            writeXml(response, doc);
            return;
        }

        try {
            int taskId = Integer.parseInt(taskIdStr.trim());
            Task task = taskDAO.findById(taskId);

            if (task == null) {
                root.setAttribute("success", "false");
                XmlUtil.appendChildElement(doc, root, "error", "Task not found with ID " + taskId);
                writeXml(response, doc);
                return;
            }

            if (task.getAssignedAgentId() == null || task.getAssignedAgentId() <= 0) {
                root.setAttribute("success", "false");
                XmlUtil.appendChildElement(doc, root, "error", "No agent assigned to this task");
                writeXml(response, doc);
                return;
            }

            Agent agent = agentDAO.findById(task.getAssignedAgentId());
            if (agent == null) {
                root.setAttribute("success", "false");
                XmlUtil.appendChildElement(doc, root, "error", "Assigned agent not found");
                writeXml(response, doc);
                return;
            }

            if (!"ACTIVE".equalsIgnoreCase(agent.getStatus())) {
                root.setAttribute("success", "false");
                XmlUtil.appendChildElement(doc, root, "error", "Assigned agent is currently INACTIVE");
                writeXml(response, doc);
                return;
            }

            // Budget guardrail check
            if (agent.isBudgetExceeded()) {
                activityDAO.logActivity(new AgentActivity(
                        agent.getAgentId(),
                        task.getTaskId(),
                        "Budget Limit Blocked",
                        "Blocked",
                        "AJAX Run halted: Agent '" + agent.getName() + "' exhausted monthly budget",
                        BigDecimal.ZERO
                ));

                root.setAttribute("success", "false");
                root.setAttribute("budgetExceeded", "true");
                XmlUtil.appendChildElement(doc, root, "error", "Budget Exceeded");
                XmlUtil.appendChildElement(doc, root, "message", "Agent " + agent.getName() + " has reached the monthly budget limit (₹" +
                        agent.getUsedBudget() + " / ₹" + agent.getMonthlyBudget() + ").");
                writeXml(response, doc);
                return;
            }

            // Execute AI
            taskDAO.updateTaskStatus(taskId, "IN_PROGRESS");
            AIService.AIResponse aiResp = aiService.executeTask(agent, task);

            // Store result
            TaskResult tr = new TaskResult();
            tr.setTaskId(taskId);
            tr.setAgentId(agent.getAgentId());
            tr.setPromptSent(aiResp.getPromptSent());
            tr.setResultContent(aiResp.getContent());
            tr.setTokensUsed(aiResp.getTokensUsed());
            tr.setExecutionCost(aiResp.getCost());
            tr.setAiModelUsed(aiResp.getModelUsed());
            resultDAO.createResult(tr);

            // Update budget & task status
            agentDAO.addUsedBudget(agent.getAgentId(), aiResp.getCost());
            taskDAO.updateTaskStatus(taskId, "AWAITING_APPROVAL");

            activityDAO.logActivity(new AgentActivity(
                    agent.getAgentId(),
                    taskId,
                    "AI Task Executed (AJAX)",
                    "Success",
                    agent.getName() + " generated deliverable via AJAX (" + aiResp.getTokensUsed() + " tokens)",
                    aiResp.getCost()
            ));

            // Build successful XML response
            root.setAttribute("success", "true");
            XmlUtil.appendChildElement(doc, root, "taskId", String.valueOf(taskId));
            XmlUtil.appendChildElement(doc, root, "taskTitle", task.getTitle());
            XmlUtil.appendChildElement(doc, root, "agentId", String.valueOf(agent.getAgentId()));
            XmlUtil.appendChildElement(doc, root, "agentName", agent.getName());
            XmlUtil.appendChildElement(doc, root, "agentRole", agent.getRole());
            XmlUtil.appendChildElement(doc, root, "status", "AWAITING_APPROVAL");
            XmlUtil.appendChildElement(doc, root, "modelUsed", aiResp.getModelUsed());
            XmlUtil.appendChildElement(doc, root, "tokensUsed", String.valueOf(aiResp.getTokensUsed()));
            XmlUtil.appendChildElement(doc, root, "cost", aiResp.getCost().toPlainString());
            XmlUtil.appendChildElement(doc, root, "resultId", String.valueOf(tr.getResultId()));
            XmlUtil.appendChildElement(doc, root, "isLiveApi", String.valueOf(aiResp.isLiveApi()));

            // CDATA section for raw content
            Element contentEl = doc.createElement("content");
            CDATASection cdata = doc.createCDATASection(aiResp.getContent());
            contentEl.appendChild(cdata);
            root.appendChild(contentEl);

            writeXml(response, doc);

        } catch (Exception e) {
            e.printStackTrace();
            root.setAttribute("success", "false");
            XmlUtil.appendChildElement(doc, root, "error", "Execution Failed: " + e.getMessage());
            writeXml(response, doc);
        }
    }

    private void writeXml(HttpServletResponse response, Document doc) throws IOException {
        PrintWriter out = response.getWriter();
        out.write(XmlUtil.documentToString(doc));
        out.flush();
    }
}
