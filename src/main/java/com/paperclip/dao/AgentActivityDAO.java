package com.paperclip.dao;

import com.paperclip.model.Agent;
import com.paperclip.model.AgentActivity;
import com.paperclip.model.DashboardStats;
import com.paperclip.model.Task;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Activity Logs, Audit Trail, and Dashboard Telemetry.
 */
public class AgentActivityDAO {

    /**
     * Log a new agent or system activity.
     */
    public boolean logActivity(AgentActivity activity) {
        String sql = "INSERT INTO agent_activity (agent_id, task_id, action, status, details, cost) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            if (activity.getAgentId() != null && activity.getAgentId() > 0) {
                ps.setInt(1, activity.getAgentId());
            } else {
                ps.setNull(1, Types.INTEGER);
            }
            if (activity.getTaskId() != null && activity.getTaskId() > 0) {
                ps.setInt(2, activity.getTaskId());
            } else {
                ps.setNull(2, Types.INTEGER);
            }
            ps.setString(3, activity.getAction());
            ps.setString(4, activity.getStatus());
            ps.setString(5, activity.getDetails());
            ps.setBigDecimal(6, activity.getCost() != null ? activity.getCost() : BigDecimal.ZERO);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Retrieve recent activities.
     */
    public List<AgentActivity> findRecentActivities(int limit) {
        List<AgentActivity> list = new ArrayList<>();
        String sql = "SELECT act.activity_id, act.agent_id, act.task_id, act.action, act.status, act.details, act.cost, act.created_at, " +
                     "a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color, " +
                     "t.title AS task_title " +
                     "FROM agent_activity act " +
                     "LEFT JOIN agents a ON act.agent_id = a.agent_id " +
                     "LEFT JOIN tasks t ON act.task_id = t.task_id " +
                     "ORDER BY act.activity_id DESC LIMIT ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, limit > 0 ? limit : 10);
            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapResultSetToActivity(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Retrieve all activities with optional filters.
     */
    public List<AgentActivity> findAllActivities(Integer agentId, String statusFilter) {
        List<AgentActivity> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT act.activity_id, act.agent_id, act.task_id, act.action, act.status, act.details, act.cost, act.created_at, " +
            "a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color, " +
            "t.title AS task_title " +
            "FROM agent_activity act " +
            "LEFT JOIN agents a ON act.agent_id = a.agent_id " +
            "LEFT JOIN tasks t ON act.task_id = t.task_id WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();
        if (agentId != null && agentId > 0) {
            sql.append(" AND act.agent_id = ?");
            params.add(agentId);
        }
        if (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter)) {
            sql.append(" AND act.status = ?");
            params.add(statusFilter.trim());
        }
        sql.append(" ORDER BY act.activity_id DESC");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapResultSetToActivity(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Aggregate all dashboard KPIs and summary metrics.
     */
    public DashboardStats getDashboardStats() {
        DashboardStats stats = new DashboardStats();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();

            // 1. Agent Counts & Budgets
            String agentSql = "SELECT COUNT(*) AS total_agents, " +
                              "SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END) AS active_agents, " +
                              "COALESCE(SUM(monthly_budget), 0) AS total_budget, " +
                              "COALESCE(SUM(used_budget), 0) AS total_used_cost " +
                              "FROM agents";
            ps = conn.prepareStatement(agentSql);
            rs = ps.executeQuery();
            if (rs.next()) {
                stats.setTotalAgents(rs.getInt("total_agents"));
                stats.setActiveAgents(rs.getInt("active_agents"));
                stats.setTotalBudget(rs.getBigDecimal("total_budget"));
                stats.setTotalCostUsed(rs.getBigDecimal("total_used_cost"));
            }
            rs.close();
            ps.close();

            // 2. Project Count
            String projSql = "SELECT COUNT(*) AS total_projects FROM projects";
            ps = conn.prepareStatement(projSql);
            rs = ps.executeQuery();
            if (rs.next()) {
                stats.setTotalProjects(rs.getInt("total_projects"));
            }
            rs.close();
            ps.close();

            // 3. Task Status Breakdown
            String taskSql = "SELECT " +
                             "SUM(CASE WHEN status = 'PENDING' THEN 1 ELSE 0 END) AS pending_count, " +
                             "SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_count, " +
                             "SUM(CASE WHEN status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END) AS awaiting_count, " +
                             "SUM(CASE WHEN status IN ('ASSIGNED', 'IN_PROGRESS') THEN 1 ELSE 0 END) AS in_progress_count " +
                             "FROM tasks";
            ps = conn.prepareStatement(taskSql);
            rs = ps.executeQuery();
            if (rs.next()) {
                stats.setPendingTasks(rs.getInt("pending_count"));
                stats.setCompletedTasks(rs.getInt("completed_count"));
                stats.setAwaitingApprovalTasks(rs.getInt("awaiting_count"));
                stats.setInProgressTasks(rs.getInt("in_progress_count"));
            }
            rs.close();
            ps.close();

            // 4. Recent Activities (Limit 8)
            stats.setRecentActivities(findRecentActivities(8));

            // 5. Recent Pending Tasks (Tasks needing attention)
            TaskDAO taskDAO = new TaskDAO();
            stats.setRecentPendingTasks(taskDAO.findTasks(null, "PENDING", null));

            // 6. Agents with Budgets
            AgentDAO agentDAO = new AgentDAO();
            stats.setTopAgents(agentDAO.findAllAgents());

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }

        return stats;
    }

    private AgentActivity mapResultSetToActivity(ResultSet rs) throws SQLException {
        AgentActivity act = new AgentActivity();
        act.setActivityId(rs.getInt("activity_id"));
        int agentId = rs.getInt("agent_id");
        if (!rs.wasNull()) {
            act.setAgentId(agentId);
        }
        int taskId = rs.getInt("task_id");
        if (!rs.wasNull()) {
            act.setTaskId(taskId);
        }
        act.setAction(rs.getString("action"));
        act.setStatus(rs.getString("status"));
        act.setDetails(rs.getString("details"));
        act.setCost(rs.getBigDecimal("cost"));
        act.setCreatedAt(rs.getTimestamp("created_at"));

        act.setAgentName(rs.getString("agent_name"));
        act.setAgentRole(rs.getString("agent_role"));
        act.setAgentAvatarColor(rs.getString("agent_avatar_color"));
        act.setTaskTitle(rs.getString("task_title"));
        return act;
    }
}
