package com.paperclip.controller;

import com.paperclip.dao.AgentActivityDAO;
import com.paperclip.dao.ApprovalDAO;
import com.paperclip.dao.TaskDAO;
import com.paperclip.dao.TaskResultDAO;
import com.paperclip.model.AgentActivity;
import com.paperclip.model.Approval;
import com.paperclip.model.Task;
import com.paperclip.model.TaskResult;
import com.paperclip.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * Controller for Human-in-the-Loop approval workflows (Approve, Reject, and Feedback comments).
 */
@WebServlet("/approvals")
public class ApprovalServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final TaskDAO taskDAO = new TaskDAO();
    private final TaskResultDAO resultDAO = new TaskResultDAO();
    private final ApprovalDAO approvalDAO = new ApprovalDAO();
    private final AgentActivityDAO activityDAO = new AgentActivityDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String view = request.getParameter("view");
        if (view == null) {
            view = "queue";
        }

        // Pending items in AWAITING_APPROVAL state
        List<Task> pendingTasks = taskDAO.findTasksAwaitingApproval();
        List<TaskResult> pendingResults = new ArrayList<>();
        for (Task t : pendingTasks) {
            TaskResult r = resultDAO.findLatestByTaskId(t.getTaskId());
            if (r != null) {
                pendingResults.add(r);
            }
        }

        // Historical approvals
        List<Approval> history = approvalDAO.findAllApprovals();

        request.setAttribute("pendingTasks", pendingTasks);
        request.setAttribute("pendingResults", pendingResults);
        request.setAttribute("history", history);
        request.setAttribute("currentView", view);

        request.getRequestDispatcher("/WEB-INF/views/approvals.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String taskIdStr = request.getParameter("taskId");
        String resultIdStr = request.getParameter("resultId");
        String decision = request.getParameter("decision"); // APPROVE or REJECT
        String comments = request.getParameter("comments");

        if (taskIdStr == null || decision == null) {
            response.sendRedirect(request.getContextPath() + "/approvals?error=missing_params");
            return;
        }

        int taskId = Integer.parseInt(taskIdStr.trim());
        Integer resultId = (resultIdStr != null && !resultIdStr.trim().isEmpty()) 
                ? Integer.parseInt(resultIdStr.trim()) : null;

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;
        Integer reviewerId = (currentUser != null) ? currentUser.getUserId() : null;

        Task task = taskDAO.findById(taskId);
        if (task == null) {
            response.sendRedirect(request.getContextPath() + "/approvals?error=task_not_found");
            return;
        }

        Approval approval = new Approval();
        approval.setTaskId(taskId);
        approval.setResultId(resultId);
        approval.setReviewedBy(reviewerId);
        approval.setFeedbackComments(comments != null ? comments.trim() : "");

        if ("APPROVE".equalsIgnoreCase(decision)) {
            approval.setAction("APPROVED");
            taskDAO.updateTaskStatus(taskId, "COMPLETED");

            activityDAO.logActivity(new AgentActivity(
                    task.getAssignedAgentId(),
                    taskId,
                    "Task Approved",
                    "Approved",
                    "Deliverable approved by " + (currentUser != null ? currentUser.getFullName() : "Admin") +
                    (comments != null && !comments.isEmpty() ? ": " + comments : ""),
                    BigDecimal.ZERO
            ));
        } else {
            approval.setAction("REJECTED");
            taskDAO.updateTaskStatus(taskId, "REJECTED");

            activityDAO.logActivity(new AgentActivity(
                    task.getAssignedAgentId(),
                    taskId,
                    "Task Rejected",
                    "Rejected",
                    "Returned for rework by " + (currentUser != null ? currentUser.getFullName() : "Admin") +
                    (comments != null && !comments.isEmpty() ? ". Reason: " + comments : ""),
                    BigDecimal.ZERO
            ));
        }

        approvalDAO.createApproval(approval);

        String redirectUrl = request.getParameter("redirectUrl");
        if (redirectUrl != null && !redirectUrl.trim().isEmpty()) {
            response.sendRedirect(redirectUrl + (redirectUrl.contains("?") ? "&" : "?") + "msg=decision_saved");
        } else {
            response.sendRedirect(request.getContextPath() + "/approvals?msg=decision_saved");
        }
    }
}
