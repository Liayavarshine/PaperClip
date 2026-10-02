package com.paperclip.dao;

import com.paperclip.model.TaskResult;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for storing and fetching AI Agent execution results.
 */
public class TaskResultDAO {

    /**
     * Store new AI task execution output.
     */
    public boolean createResult(TaskResult result) {
        String sql = "INSERT INTO task_results (task_id, agent_id, prompt_sent, result_content, tokens_used, execution_cost, ai_model_used) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, result.getTaskId());
            ps.setInt(2, result.getAgentId());
            ps.setString(3, result.getPromptSent());
            ps.setString(4, result.getResultContent());
            ps.setInt(5, result.getTokensUsed());
            ps.setBigDecimal(6, result.getExecutionCost());
            ps.setString(7, result.getAiModelUsed());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    result.setResultId(rs.getInt(1));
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
     * Find task result by result ID.
     */
    public TaskResult findById(int resultId) {
        String sql = "SELECT r.result_id, r.task_id, r.agent_id, r.prompt_sent, r.result_content, " +
                     "r.tokens_used, r.execution_cost, r.ai_model_used, r.created_at, " +
                     "t.title AS task_title, t.priority AS task_priority, " +
                     "a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color, " +
                     "app.action AS approval_action, app.feedback_comments AS approval_feedback " +
                     "FROM task_results r " +
                     "JOIN tasks t ON r.task_id = t.task_id " +
                     "JOIN agents a ON r.agent_id = a.agent_id " +
                     "LEFT JOIN approvals app ON app.result_id = r.result_id " +
                     "WHERE r.result_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, resultId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapResultSetToTaskResult(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Find latest result for a given task ID.
     */
    public TaskResult findLatestByTaskId(int taskId) {
        String sql = "SELECT r.result_id, r.task_id, r.agent_id, r.prompt_sent, r.result_content, " +
                     "r.tokens_used, r.execution_cost, r.ai_model_used, r.created_at, " +
                     "t.title AS task_title, t.priority AS task_priority, " +
                     "a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color, " +
                     "app.action AS approval_action, app.feedback_comments AS approval_feedback " +
                     "FROM task_results r " +
                     "JOIN tasks t ON r.task_id = t.task_id " +
                     "JOIN agents a ON r.agent_id = a.agent_id " +
                     "LEFT JOIN approvals app ON app.result_id = r.result_id " +
                     "WHERE r.task_id = ? " +
                     "ORDER BY r.result_id DESC LIMIT 1";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, taskId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapResultSetToTaskResult(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Find all execution attempts for a given task.
     */
    public List<TaskResult> findAllByTaskId(int taskId) {
        List<TaskResult> list = new ArrayList<>();
        String sql = "SELECT r.result_id, r.task_id, r.agent_id, r.prompt_sent, r.result_content, " +
                     "r.tokens_used, r.execution_cost, r.ai_model_used, r.created_at, " +
                     "t.title AS task_title, t.priority AS task_priority, " +
                     "a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color, " +
                     "app.action AS approval_action, app.feedback_comments AS approval_feedback " +
                     "FROM task_results r " +
                     "JOIN tasks t ON r.task_id = t.task_id " +
                     "JOIN agents a ON r.agent_id = a.agent_id " +
                     "LEFT JOIN approvals app ON app.result_id = r.result_id " +
                     "WHERE r.task_id = ? " +
                     "ORDER BY r.result_id DESC";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, taskId);
            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapResultSetToTaskResult(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return list;
    }

    private TaskResult mapResultSetToTaskResult(ResultSet rs) throws SQLException {
        TaskResult r = new TaskResult();
        r.setResultId(rs.getInt("result_id"));
        r.setTaskId(rs.getInt("task_id"));
        r.setAgentId(rs.getInt("agent_id"));
        r.setPromptSent(rs.getString("prompt_sent"));
        r.setResultContent(rs.getString("result_content"));
        r.setTokensUsed(rs.getInt("tokens_used"));
        r.setExecutionCost(rs.getBigDecimal("execution_cost"));
        r.setAiModelUsed(rs.getString("ai_model_used"));
        r.setCreatedAt(rs.getTimestamp("created_at"));

        r.setTaskTitle(rs.getString("task_title"));
        r.setTaskPriority(rs.getString("task_priority"));
        r.setAgentName(rs.getString("agent_name"));
        r.setAgentRole(rs.getString("agent_role"));
        r.setAgentAvatarColor(rs.getString("agent_avatar_color"));
        r.setApprovalAction(rs.getString("approval_action"));
        r.setApprovalFeedback(rs.getString("approval_feedback"));
        return r;
    }
}
