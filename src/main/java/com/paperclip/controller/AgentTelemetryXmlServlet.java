package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.AgentDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.DashboardStats;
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
 * RESTful XML Endpoint delivering live AI Agent Organization Telemetry.
 * Consumed asynchronously via AJAX (XMLHttpRequest) on Dashboard and Telemetry widgets.
 */
@WebServlet("/api/xml/agents")
public class AgentTelemetryXmlServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final AgentDAO agentDAO = new AgentDAO();
    private final AgentActivityDAO activityDAO = new AgentActivityDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/xml;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        try {
            DashboardStats stats = activityDAO.getDashboardStats();
            List<Agent> agents = agentDAO.findAllAgents();

            Document doc = XmlUtil.createDocument();

            // Root element: <organization>
            Element root = doc.createElement("organization");
            root.setAttribute("name", "AI Startup (CampusHub Innovations)");
            root.setAttribute("timestamp", Instant.now().toString());
            root.setAttribute("currency", "INR (₹)");
            doc.appendChild(root);

            // <summary>
            Element summary = doc.createElement("summary");
            XmlUtil.appendChildElement(doc, summary, "totalAgents", String.valueOf(stats.getTotalAgents()));
            XmlUtil.appendChildElement(doc, summary, "activeAgents", String.valueOf(stats.getActiveAgents()));
            XmlUtil.appendChildElement(doc, summary, "totalBudget", stats.getTotalBudget().toPlainString());
            XmlUtil.appendChildElement(doc, summary, "usedBudget", stats.getTotalCostUsed().toPlainString());
            XmlUtil.appendChildElement(doc, summary, "remainingBudget", stats.getRemainingBudget().toPlainString());
            XmlUtil.appendChildElement(doc, summary, "budgetUsagePercentage", String.valueOf(stats.getBudgetUsagePercentage()));
            root.appendChild(summary);

            // <agents>
            Element agentsElement = doc.createElement("agents");
            for (Agent agent : agents) {
                Element agentEl = doc.createElement("agent");
                agentEl.setAttribute("id", String.valueOf(agent.getAgentId()));
                agentEl.setAttribute("status", agent.getStatus());

                XmlUtil.appendChildElement(doc, agentEl, "name", agent.getName());
                XmlUtil.appendChildElement(doc, agentEl, "role", agent.getRole());
                XmlUtil.appendChildElement(doc, agentEl, "aiProvider", agent.getAiProvider());
                XmlUtil.appendChildElement(doc, agentEl, "aiModel", agent.getAiModel());
                XmlUtil.appendChildElement(doc, agentEl, "monthlyBudget", agent.getMonthlyBudget().toPlainString());
                XmlUtil.appendChildElement(doc, agentEl, "usedBudget", agent.getUsedBudget().toPlainString());
                XmlUtil.appendChildElement(doc, agentEl, "remainingBudget", agent.getRemainingBudget().toPlainString());
                XmlUtil.appendChildElement(doc, agentEl, "usagePercentage", String.valueOf(agent.getBudgetUsagePercentage()));
                XmlUtil.appendChildElement(doc, agentEl, "isBudgetExceeded", String.valueOf(agent.isBudgetExceeded()));
                XmlUtil.appendChildElement(doc, agentEl, "isBudgetWarning", String.valueOf(agent.isBudgetWarning()));
                XmlUtil.appendChildElement(doc, agentEl, "assignedTasksCount", String.valueOf(agent.getAssignedTasksCount()));
                XmlUtil.appendChildElement(doc, agentEl, "parentAgentName", agent.getParentAgentName() != null ? agent.getParentAgentName() : "Root");

                agentsElement.appendChild(agentEl);
            }
            root.appendChild(agentsElement);

            String xmlOutput = XmlUtil.documentToString(doc);

            PrintWriter out = response.getWriter();
            out.write(xmlOutput);
            out.flush();

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("<error><message>" + e.getMessage() + "</message></error>");
        }
    }
}
