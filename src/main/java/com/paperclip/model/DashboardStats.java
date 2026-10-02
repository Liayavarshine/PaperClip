package com.paperclip.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

/**
 * Data transfer object encapsulating key performance metrics for the Dashboard.
 */
public class DashboardStats implements Serializable {
    private static final long serialVersionUID = 1L;

    private int totalAgents;
    private int activeAgents;
    private int totalProjects;
    private int pendingTasks;
    private int completedTasks;
    private int awaitingApprovalTasks;
    private int inProgressTasks;
    private BigDecimal totalBudget = BigDecimal.ZERO;
    private BigDecimal totalCostUsed = BigDecimal.ZERO;

    private List<AgentActivity> recentActivities = new ArrayList<>();
    private List<Agent> topAgents = new ArrayList<>();
    private List<Task> recentPendingTasks = new ArrayList<>();

    public DashboardStats() {
    }

    public int getTotalAgents() {
        return totalAgents;
    }

    public void setTotalAgents(int totalAgents) {
        this.totalAgents = totalAgents;
    }

    public int getActiveAgents() {
        return activeAgents;
    }

    public void setActiveAgents(int activeAgents) {
        this.activeAgents = activeAgents;
    }

    public int getTotalProjects() {
        return totalProjects;
    }

    public void setTotalProjects(int totalProjects) {
        this.totalProjects = totalProjects;
    }

    public int getPendingTasks() {
        return pendingTasks;
    }

    public void setPendingTasks(int pendingTasks) {
        this.pendingTasks = pendingTasks;
    }

    public int getCompletedTasks() {
        return completedTasks;
    }

    public void setCompletedTasks(int completedTasks) {
        this.completedTasks = completedTasks;
    }

    public int getAwaitingApprovalTasks() {
        return awaitingApprovalTasks;
    }

    public void setAwaitingApprovalTasks(int awaitingApprovalTasks) {
        this.awaitingApprovalTasks = awaitingApprovalTasks;
    }

    public int getInProgressTasks() {
        return inProgressTasks;
    }

    public void setInProgressTasks(int inProgressTasks) {
        this.inProgressTasks = inProgressTasks;
    }

    public BigDecimal getTotalBudget() {
        return totalBudget != null ? totalBudget : BigDecimal.ZERO;
    }

    public void setTotalBudget(BigDecimal totalBudget) {
        this.totalBudget = totalBudget;
    }

    public BigDecimal getTotalCostUsed() {
        return totalCostUsed != null ? totalCostUsed : BigDecimal.ZERO;
    }

    public void setTotalCostUsed(BigDecimal totalCostUsed) {
        this.totalCostUsed = totalCostUsed;
    }

    public BigDecimal getRemainingBudget() {
        BigDecimal rem = getTotalBudget().subtract(getTotalCostUsed());
        return rem.compareTo(BigDecimal.ZERO) < 0 ? BigDecimal.ZERO : rem;
    }

    public int getBudgetUsagePercentage() {
        if (totalBudget == null || totalBudget.compareTo(BigDecimal.ZERO) <= 0) {
            return 0;
        }
        BigDecimal pct = getTotalCostUsed().multiply(new BigDecimal("100")).divide(totalBudget, 0, RoundingMode.HALF_UP);
        return Math.min(100, Math.max(0, pct.intValue()));
    }

    public List<AgentActivity> getRecentActivities() {
        return recentActivities;
    }

    public void setRecentActivities(List<AgentActivity> recentActivities) {
        this.recentActivities = recentActivities;
    }

    public List<Agent> getTopAgents() {
        return topAgents;
    }

    public void setTopAgents(List<Agent> topAgents) {
        this.topAgents = topAgents;
    }

    public List<Task> getRecentPendingTasks() {
        return recentPendingTasks;
    }

    public void setRecentPendingTasks(List<Task> recentPendingTasks) {
        this.recentPendingTasks = recentPendingTasks;
    }
}
