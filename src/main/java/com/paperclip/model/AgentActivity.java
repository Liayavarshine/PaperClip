package com.paperclip.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Model class representing Activity Logs & Audit Telemetry in the system.
 */
public class AgentActivity implements Serializable {
    private static final long serialVersionUID = 1L;

    private int activityId;
    private Integer agentId;
    private Integer taskId;
    private String action;
    private String status;
    private String details;
    private BigDecimal cost;
    private Timestamp createdAt;

    // Transient attributes
    private String agentName;
    private String agentRole;
    private String agentAvatarColor;
    private String taskTitle;

    public AgentActivity() {
        this.cost = BigDecimal.ZERO;
    }

    public AgentActivity(Integer agentId, Integer taskId, String action, String status, String details, BigDecimal cost) {
        this.agentId = agentId;
        this.taskId = taskId;
        this.action = action;
        this.status = status;
        this.details = details;
        this.cost = cost != null ? cost : BigDecimal.ZERO;
    }

    public int getActivityId() {
        return activityId;
    }

    public void setActivityId(int activityId) {
        this.activityId = activityId;
    }

    public Integer getAgentId() {
        return agentId;
    }

    public void setAgentId(Integer agentId) {
        this.agentId = agentId;
    }

    public Integer getTaskId() {
        return taskId;
    }

    public void setTaskId(Integer taskId) {
        this.taskId = taskId;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getDetails() {
        return details;
    }

    public void setDetails(String details) {
        this.details = details;
    }

    public BigDecimal getCost() {
        return cost != null ? cost : BigDecimal.ZERO;
    }

    public void setCost(BigDecimal cost) {
        this.cost = cost;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public String getAgentName() {
        return agentName;
    }

    public void setAgentName(String agentName) {
        this.agentName = agentName;
    }

    public String getAgentRole() {
        return agentRole;
    }

    public void setAgentRole(String agentRole) {
        this.agentRole = agentRole;
    }

    public String getAgentAvatarColor() {
        return agentAvatarColor != null ? agentAvatarColor : "#4f46e5";
    }

    public void setAgentAvatarColor(String agentAvatarColor) {
        this.avatarColorOrFallback(agentAvatarColor);
    }

    private void avatarColorOrFallback(String color) {
        this.agentAvatarColor = (color != null && !color.isEmpty()) ? color : "#4f46e5";
    }

    public String getTaskTitle() {
        return taskTitle;
    }

    public void setTaskTitle(String taskTitle) {
        this.taskTitle = taskTitle;
    }
}
