package com.paperclip.dao;

import com.paperclip.model.Project;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Projects and Organizational Goals.
 */
public class ProjectDAO {

    /**
     * Retrieve all projects with real-time task progress metrics.
     */
    public List<Project> findAllProjects() {
        List<Project> projects = new ArrayList<>();
        String sql = "SELECT p.project_id, p.name, p.goal, p.description, p.status, p.start_date, p.target_date, p.created_at, p.user_id, " +
                     "COALESCE(u.full_name, 'System Administrator') AS owner_name, " +
                     "COUNT(t.task_id) AS total_tasks, " +
                     "SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_tasks, " +
                     "SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END) AS awaiting_tasks, " +
                     "SUM(CASE WHEN t.status IN ('ASSIGNED', 'IN_PROGRESS') THEN 1 ELSE 0 END) AS in_progress_tasks " +
                     "FROM projects p " +
                     "LEFT JOIN users u ON p.user_id = u.user_id " +
                     "LEFT JOIN tasks t ON p.project_id = t.project_id " +
                     "GROUP BY p.project_id, u.full_name " +
                     "ORDER BY p.project_id DESC";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Project project = mapResultSetToProject(rs);
                projects.add(project);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return projects;
    }

    /**
     * Retrieve only projects created by a specific user.
     */
    public List<Project> findProjectsByUserId(int userId) {
        List<Project> projects = new ArrayList<>();
        String sql = "SELECT p.project_id, p.name, p.goal, p.description, p.status, p.start_date, p.target_date, p.created_at, p.user_id, " +
                     "COALESCE(u.full_name, 'System Administrator') AS owner_name, " +
                     "COUNT(t.task_id) AS total_tasks, " +
                     "SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_tasks, " +
                     "SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END) AS awaiting_tasks, " +
                     "SUM(CASE WHEN t.status IN ('ASSIGNED', 'IN_PROGRESS') THEN 1 ELSE 0 END) AS in_progress_tasks " +
                     "FROM projects p " +
                     "LEFT JOIN users u ON p.user_id = u.user_id " +
                     "LEFT JOIN tasks t ON p.project_id = t.project_id " +
                     "WHERE p.user_id = ? " +
                     "GROUP BY p.project_id, u.full_name " +
                     "ORDER BY p.project_id DESC";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Project project = mapResultSetToProject(rs);
                projects.add(project);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return projects;
    }

    /**
     * Find project by ID.
     */
    public Project findById(int projectId) {
        String sql = "SELECT p.project_id, p.name, p.goal, p.description, p.status, p.start_date, p.target_date, p.created_at, p.user_id, " +
                     "COALESCE(u.full_name, 'System Administrator') AS owner_name, " +
                     "COUNT(t.task_id) AS total_tasks, " +
                     "SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_tasks, " +
                     "SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END) AS awaiting_tasks, " +
                     "SUM(CASE WHEN t.status IN ('ASSIGNED', 'IN_PROGRESS') THEN 1 ELSE 0 END) AS in_progress_tasks " +
                     "FROM projects p " +
                     "LEFT JOIN users u ON p.user_id = u.user_id " +
                     "LEFT JOIN tasks t ON p.project_id = t.project_id " +
                     "WHERE p.project_id = ? " +
                     "GROUP BY p.project_id, u.full_name";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, projectId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapResultSetToProject(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Create a new Project with owner user_id.
     */
    public boolean createProject(Project project) {
        String sql = "INSERT INTO projects (name, goal, description, status, start_date, target_date, user_id) VALUES (?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, project.getName());
            ps.setString(2, project.getGoal());
            ps.setString(3, project.getDescription());
            ps.setString(4, project.getStatus() != null ? project.getStatus() : "IN_PROGRESS");
            ps.setDate(5, project.getStartDate());
            ps.setDate(6, project.getTargetDate());
            if (project.getUserId() != null) {
                ps.setInt(7, project.getUserId());
            } else {
                ps.setNull(7, java.sql.Types.INTEGER);
            }

            int affected = ps.executeUpdate();
            if (affected > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    project.setProjectId(rs.getInt(1));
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
     * Update an existing Project.
     */
    public boolean updateProject(Project project) {
        String sql = "UPDATE projects SET name = ?, goal = ?, description = ?, status = ?, start_date = ?, target_date = ? WHERE project_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, project.getName());
            ps.setString(2, project.getGoal());
            ps.setString(3, project.getDescription());
            ps.setString(4, project.getStatus());
            ps.setDate(5, project.getStartDate());
            ps.setDate(6, project.getTargetDate());
            ps.setInt(7, project.getProjectId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Delete a project by ID.
     */
    public boolean deleteProject(int projectId) {
        String sql = "DELETE FROM projects WHERE project_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, projectId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    private Project mapResultSetToProject(ResultSet rs) throws SQLException {
        Project project = new Project();
        project.setProjectId(rs.getInt("project_id"));
        project.setName(rs.getString("name"));
        project.setGoal(rs.getString("goal"));
        project.setDescription(rs.getString("description"));
        project.setStatus(rs.getString("status"));
        project.setStartDate(rs.getDate("start_date"));
        project.setTargetDate(rs.getDate("target_date"));
        project.setCreatedAt(rs.getTimestamp("created_at"));
        project.setTotalTasks(rs.getInt("total_tasks"));
        project.setCompletedTasks(rs.getInt("completed_tasks"));
        project.setAwaitingApprovalTasks(rs.getInt("awaiting_tasks"));
        project.setInProgressTasks(rs.getInt("in_progress_tasks"));
        try {
            int uid = rs.getInt("user_id");
            if (!rs.wasNull()) {
                project.setUserId(uid);
            }
        } catch (SQLException ignored) {}
        try {
            project.setOwnerName(rs.getString("owner_name"));
        } catch (SQLException ignored) {}
        return project;
    }
}
