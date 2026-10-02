package com.paperclip.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Model class representing a Task assigned to an AI Agent.
 */
public class Task implements Serializable {
    private static final long serialVersionUID = 1L;

    private int taskId;
    private String title;
    private String description;
    private int projectId;
    private Integer assignedAgentId;
    private String priority; // LOW, MEDIUM, HIGH, URGENT
    private String status;   // PENDING, ASSIGNED, IN_PROGRESS, AWAITING_APPROVAL, COMPLETED, REJECTED
    private Timestamp createdAt;
    private Timestamp completedAt;

    // Transient attributes for UI presentation
    private String projectName;
    private String projectGoal;
    private String assignedAgentName;
    private String assignedAgentRole;
    private String assignedAgentAvatarColor;
    private BigDecimal assignedAgentMonthlyBudget;
    private BigDecimal assignedAgentUsedBudget;
    private Integer latestResultId;

    public Task() {
        this.priority = "MEDIUM";
        this.status = "PENDING";
    }

    public int getTaskId() {
        return taskId;
    }

    public void setTaskId(int taskId) {
        this.taskId = taskId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public int getProjectId() {
        return projectId;
    }

    public void setProjectId(int projectId) {
        this.projectId = projectId;
    }

    public Integer getAssignedAgentId() {
        return assignedAgentId;
    }

    public void setAssignedAgentId(Integer assignedAgentId) {
        this.assignedAgentId = assignedAgentId;
    }

    public String getPriority() {
        return priority != null ? priority : "MEDIUM";
    }

    public void setPriority(String priority) {
        this.priority = priority;
    }

    public String getStatus() {
        return status != null ? status : "PENDING";
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getCompletedAt() {
        return completedAt;
    }

    public void setCompletedAt(Timestamp completedAt) {
        this.completedAt = completedAt;
    }

    public String getProjectName() {
        return projectName;
    }

    public void setProjectName(String projectName) {
        this.projectName = projectName;
    }

    public String getProjectGoal() {
        return projectGoal;
    }

    public void setProjectGoal(String projectGoal) {
        this.projectGoal = projectGoal;
    }

    public String getAssignedAgentName() {
        return assignedAgentName;
    }

    public void setAssignedAgentName(String assignedAgentName) {
        this.assignedAgentName = assignedAgentName;
    }

    public String getAssignedAgentRole() {
        return assignedAgentRole;
    }

    public void setAssignedAgentRole(String assignedAgentRole) {
        this.assignedAgentRole = assignedAgentRole;
    }

    public String getAssignedAgentAvatarColor() {
        return assignedAgentAvatarColor != null ? assignedAgentAvatarColor : "#4f46e5";
    }

    public void setAssignedAgentAvatarColor(String assignedAgentAvatarColor) {
        this.assignedAgentAvatarColor = assignedAgentAvatarColor;
    }

    public BigDecimal getAssignedAgentMonthlyBudget() {
        return assignedAgentMonthlyBudget != null ? assignedAgentMonthlyBudget : BigDecimal.ZERO;
    }

    public void setAssignedAgentMonthlyBudget(BigDecimal assignedAgentMonthlyBudget) {
        this.assignedAgentMonthlyBudget = assignedAgentMonthlyBudget;
    }

    public BigDecimal getAssignedAgentUsedBudget() {
        return assignedAgentUsedBudget != null ? assignedAgentUsedBudget : BigDecimal.ZERO;
    }

    public void setAssignedAgentUsedBudget(BigDecimal assignedAgentUsedBudget) {
        this.assignedAgentUsedBudget = assignedAgentUsedBudget;
    }

    public Integer getLatestResultId() {
        return latestResultId;
    }

    public void setLatestResultId(Integer latestResultId) {
        this.latestResultId = latestResultId;
    }

    public boolean isAssignedAgentBudgetExceeded() {
        if (assignedAgentMonthlyBudget == null || assignedAgentMonthlyBudget.compareTo(BigDecimal.ZERO) <= 0) {
            return false;
        }
        return getAssignedAgentUsedBudget().compareTo(assignedAgentMonthlyBudget) >= 0;
    }
}
