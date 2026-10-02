package com.paperclip.dao;

import com.paperclip.model.Approval;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Human-in-the-Loop review approvals and rejections.
 */
public class ApprovalDAO {

    /**
     * Record a new human approval or rejection decision.
     */
    public boolean createApproval(Approval approval) {
        String sql = "INSERT INTO approvals (task_id, result_id, reviewed_by, action, feedback_comments) " +
                     "VALUES (?, ?, ?, ?, ?)";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, approval.getTaskId());
            if (approval.getResultId() != null && approval.getResultId() > 0) {
                ps.setInt(2, approval.getResultId());
            } else {
                ps.setNull(2, Types.INTEGER);
            }
            if (approval.getReviewedBy() != null && approval.getReviewedBy() > 0) {
                ps.setInt(3, approval.getReviewedBy());
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            ps.setString(4, approval.getAction());
            ps.setString(5, approval.getFeedbackComments());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    approval.setApprovalId(rs.getInt(1));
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
     * Retrieve all approval logs (both APPROVED and REJECTED) with task and agent context.
     */
    public List<Approval> findAllApprovals() {
        List<Approval> approvals = new ArrayList<>();
        String sql = "SELECT app.approval_id, app.task_id, app.result_id, app.reviewed_by, app.action, " +
                     "app.feedback_comments, app.created_at, " +
                     "t.title AS task_title, a.name AS agent_name, a.role AS agent_role, " +
                     "u.full_name AS reviewer_name, r.result_content " +
                     "FROM approvals app " +
                     "JOIN tasks t ON app.task_id = t.task_id " +
                     "LEFT JOIN task_results r ON app.result_id = r.result_id " +
                     "LEFT JOIN agents a ON r.agent_id = a.agent_id " +
                     "LEFT JOIN users u ON app.reviewed_by = u.user_id " +
                     "ORDER BY app.approval_id DESC";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Approval app = new Approval();
                app.setApprovalId(rs.getInt("approval_id"));
                app.setTaskId(rs.getInt("task_id"));
                int resId = rs.getInt("result_id");
                if (!rs.wasNull()) {
                    app.setResultId(resId);
                }
                int revId = rs.getInt("reviewed_by");
                if (!rs.wasNull()) {
                    app.setReviewedBy(revId);
                }
                app.setAction(rs.getString("action"));
                app.setFeedbackComments(rs.getString("feedback_comments"));
                app.setCreatedAt(rs.getTimestamp("created_at"));

                app.setTaskTitle(rs.getString("task_title"));
                app.setAgentName(rs.getString("agent_name"));
                app.setAgentRole(rs.getString("agent_role"));
                app.setReviewerName(rs.getString("reviewer_name"));
                app.setResultContent(rs.getString("result_content"));
                approvals.add(app);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return approvals;
    }
}
