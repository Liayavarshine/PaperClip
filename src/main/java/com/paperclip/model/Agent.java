package com.paperclip.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * Model class representing an AI Agent in the virtual organization.
 */
public class Agent implements Serializable {
    private static final long serialVersionUID = 1L;

    private int agentId;
    private String name;
    private String role; // CEO, Project Manager, Developer, Designer, Tester, Marketing Agent
    private String description;
    private String aiProvider; // Google Gemini, OpenAI, Claude, Local LLM
    private String aiModel; // gemini-1.5-flash, gemini-2.0-flash, gpt-4o
    private String status; // ACTIVE, INACTIVE
    private BigDecimal monthlyBudget;
    private BigDecimal usedBudget;
    private Integer parentAgentId;
    private String systemPrompt;
    private String avatarColor;
    private Timestamp createdAt;

    // Transient attributes for UI presentation
    private String parentAgentName;
    private int assignedTasksCount;
    private List<Agent> directReports = new ArrayList<>();

    public Agent() {
        this.monthlyBudget = new BigDecimal("100.00");
        this.usedBudget = BigDecimal.ZERO;
        this.status = "ACTIVE";
        this.aiProvider = "Google Gemini";
        this.aiModel = "gemini-1.5-flash";
        this.avatarColor = "#4f46e5";
    }

    public int getAgentId() {
        return agentId;
    }

    public void setAgentId(int agentId) {
        this.agentId = agentId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getAiProvider() {
        return aiProvider;
    }

    public void setAiProvider(String aiProvider) {
        this.aiProvider = aiProvider;
    }

    public String getAiModel() {
        return aiModel;
    }

    public void setAiModel(String aiModel) {
        this.aiModel = aiModel;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public BigDecimal getMonthlyBudget() {
        return monthlyBudget != null ? monthlyBudget : BigDecimal.ZERO;
    }

    public void setMonthlyBudget(BigDecimal monthlyBudget) {
        this.monthlyBudget = monthlyBudget;
    }

    public BigDecimal getUsedBudget() {
        return usedBudget != null ? usedBudget : BigDecimal.ZERO;
    }

    public void setUsedBudget(BigDecimal usedBudget) {
        this.usedBudget = usedBudget;
    }

    public Integer getParentAgentId() {
        return parentAgentId;
    }

    public void setParentAgentId(Integer parentAgentId) {
        this.parentAgentId = parentAgentId;
    }

    public String getSystemPrompt() {
        return systemPrompt;
    }

    public void setSystemPrompt(String systemPrompt) {
        this.systemPrompt = systemPrompt;
    }

    public String getAvatarColor() {
        return avatarColor != null && !avatarColor.isEmpty() ? avatarColor : "#4f46e5";
    }

    public void setAvatarColor(String avatarColor) {
        this.avatarColor = avatarColor;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public String getParentAgentName() {
        return parentAgentName;
    }

    public void setParentAgentName(String parentAgentName) {
        this.parentAgentName = parentAgentName;
    }

    public int getAssignedTasksCount() {
        return assignedTasksCount;
    }

    public void setAssignedTasksCount(int assignedTasksCount) {
        this.assignedTasksCount = assignedTasksCount;
    }

    public List<Agent> getDirectReports() {
        return directReports;
    }

    public void setDirectReports(List<Agent> directReports) {
        this.directReports = directReports;
    }

    // Helper Budget Methods
    public BigDecimal getRemainingBudget() {
        BigDecimal total = getMonthlyBudget();
        BigDecimal used = getUsedBudget();
        BigDecimal rem = total.subtract(used);
        return rem.compareTo(BigDecimal.ZERO) < 0 ? BigDecimal.ZERO : rem;
    }

    public int getBudgetUsagePercentage() {
        if (monthlyBudget == null || monthlyBudget.compareTo(BigDecimal.ZERO) <= 0) {
            return 0;
        }
        BigDecimal used = getUsedBudget();
        BigDecimal pct = used.multiply(new BigDecimal("100")).divide(monthlyBudget, 0, RoundingMode.HALF_UP);
        return Math.min(100, Math.max(0, pct.intValue()));
    }

    public boolean isBudgetExceeded() {
        if (monthlyBudget == null || monthlyBudget.compareTo(BigDecimal.ZERO) <= 0) {
            return false;
        }
        return getUsedBudget().compareTo(monthlyBudget) >= 0;
    }

    public boolean isBudgetWarning() {
        return getBudgetUsagePercentage() >= 80;
    }
}
