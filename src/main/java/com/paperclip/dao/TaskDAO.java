package com.paperclip.dao;

import com.paperclip.model.Task;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Tasks assigned to AI Agents.
 */
public class TaskDAO {

    /**
     * Retrieve all tasks with optional filters.
     */
    public List<Task> findTasks(Integer projectId, String statusFilter, Integer agentId) {
        List<Task> tasks = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT t.task_id, t.title, t.description, t.project_id, t.assigned_agent_id, t.priority, t.status, " +
            "t.created_at, t.completed_at, p.name AS project_name, p.goal AS project_goal, " +
            "a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color, " +
            "a.monthly_budget AS agent_monthly_budget, a.used_budget AS agent_used_budget, " +
            "(SELECT r.result_id FROM task_results r WHERE r.task_id = t.task_id ORDER BY r.result_id DESC LIMIT 1) AS latest_result_id " +
            "FROM tasks t " +
            "JOIN projects p ON t.project_id = p.project_id " +
            "LEFT JOIN agents a ON t.assigned_agent_id = a.agent_id WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();

        if (projectId != null && projectId > 0) {
            sql.append(" AND t.project_id = ?");
            params.add(projectId);
        }
        if (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter)) {
            sql.append(" AND t.status = ?");
            params.add(statusFilter.trim());
        }
        if (agentId != null && agentId > 0) {
            sql.append(" AND t.assigned_agent_id = ?");
            params.add(agentId);
        }

        sql.append(" ORDER BY (CASE t.priority WHEN 'URGENT' THEN 1 WHEN 'HIGH' THEN 2 WHEN 'MEDIUM' THEN 3 WHEN 'LOW' THEN 4 ELSE 5 END), t.task_id DESC");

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
                tasks.add(mapResultSetToTask(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return tasks;
    }

    /**
     * Find task by ID.
     */
    public Task findById(int taskId) {
        String sql = "SELECT t.task_id, t.title, t.description, t.project_id, t.assigned_agent_id, t.priority, t.status, " +
                     "t.created_at, t.completed_at, p.name AS project_name, p.goal AS project_goal, " +
                     "a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color, " +
                     "a.monthly_budget AS agent_monthly_budget, a.used_budget AS agent_used_budget, " +
                     "(SELECT r.result_id FROM task_results r WHERE r.task_id = t.task_id ORDER BY r.result_id DESC LIMIT 1) AS latest_result_id " +
                     "FROM tasks t " +
                     "JOIN projects p ON t.project_id = p.project_id " +
                     "LEFT JOIN agents a ON t.assigned_agent_id = a.agent_id " +
                     "WHERE t.task_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, taskId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapResultSetToTask(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Create a new Task.
     */
    public boolean createTask(Task task) {
        String sql = "INSERT INTO tasks (title, description, project_id, assigned_agent_id, priority, status) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, task.getTitle());
            ps.setString(2, task.getDescription());
            ps.setInt(3, task.getProjectId());
            if (task.getAssignedAgentId() != null && task.getAssignedAgentId() > 0) {
                ps.setInt(4, task.getAssignedAgentId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, task.getPriority());
            ps.setString(6, task.getStatus() != null ? task.getStatus() : "PENDING");

            int affected = ps.executeUpdate();
            if (affected > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    task.setTaskId(rs.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return false;
    }

    /**
     * Update an existing Task.
     */
    public boolean updateTask(Task task) {
        String sql = "UPDATE tasks SET title = ?, description = ?, project_id = ?, assigned_agent_id = ?, " +
                     "priority = ?, status = ? WHERE task_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, task.getTitle());
            ps.setString(2, task.getDescription());
            ps.setInt(3, task.getProjectId());
            if (task.getAssignedAgentId() != null && task.getAssignedAgentId() > 0) {
                ps.setInt(4, task.getAssignedAgentId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, task.getPriority());
            ps.setString(6, task.getStatus());
            ps.setInt(7, task.getTaskId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Update task status (and completed_at timestamp if completed).
     */
    public boolean updateTaskStatus(int taskId, String status) {
        String sql = "COMPLETED".equalsIgnoreCase(status)
            ? "UPDATE tasks SET status = ?, completed_at = CURRENT_TIMESTAMP WHERE task_id = ?"
            : "UPDATE tasks SET status = ? WHERE task_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, taskId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Delete a task by ID.
     */
    public boolean deleteTask(int taskId) {
        String sql = "DELETE FROM tasks WHERE task_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, taskId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Retrieve tasks awaiting human review.
     */
    public List<Task> findTasksAwaitingApproval() {
        return findTasks(null, "AWAITING_APPROVAL", null);
    }

    private Task mapResultSetToTask(ResultSet rs) throws SQLException {
        Task task = new Task();
        task.setTaskId(rs.getInt("task_id"));
        task.setTitle(rs.getString("title"));
        task.setDescription(rs.getString("description"));
        task.setProjectId(rs.getInt("project_id"));
        int agentId = rs.getInt("assigned_agent_id");
        if (!rs.wasNull()) {
            task.setAssignedAgentId(agentId);
        }
        task.setPriority(rs.getString("priority"));
        task.setStatus(rs.getString("status"));
        task.setCreatedAt(rs.getTimestamp("created_at"));
        task.setCompletedAt(rs.getTimestamp("completed_at"));

        task.setProjectName(rs.getString("project_name"));
        task.setProjectGoal(rs.getString("project_goal"));
        task.setAssignedAgentName(rs.getString("agent_name"));
        task.setAssignedAgentRole(rs.getString("agent_role"));
        task.setAssignedAgentAvatarColor(rs.getString("agent_avatar_color"));
        task.setAssignedAgentMonthlyBudget(rs.getBigDecimal("agent_monthly_budget"));
        task.setAssignedAgentUsedBudget(rs.getBigDecimal("agent_used_budget"));

        int resId = rs.getInt("latest_result_id");
        if (!rs.wasNull()) {
            task.setLatestResultId(resId);
        }
        return task;
    }
}
