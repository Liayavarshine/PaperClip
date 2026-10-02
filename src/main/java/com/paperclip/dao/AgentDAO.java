package com.paperclip.dao;

import com.paperclip.model.Agent;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Data Access Object for AI Agent management and Organization Hierarchy.
 */
public class AgentDAO {

    /**
     * Retrieve all agents with parent agent names and task counts.
     */
    public List<Agent> findAllAgents() {
        List<Agent> agents = new ArrayList<>();
        String sql = "SELECT a.agent_id, a.name, a.role, a.description, a.ai_provider, a.ai_model, " +
                     "a.status, a.monthly_budget, a.used_budget, a.parent_agent_id, a.system_prompt, " +
                     "a.avatar_color, a.created_at, p.name AS parent_name, " +
                     "(SELECT COUNT(*) FROM tasks t WHERE t.assigned_agent_id = a.agent_id) AS task_count " +
                     "FROM agents a " +
                     "LEFT JOIN agents p ON a.parent_agent_id = p.agent_id " +
                     "ORDER BY a.agent_id ASC";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Agent agent = mapResultSetToAgent(rs);
                agent.setParentAgentName(rs.getString("parent_name"));
                agent.setAssignedTasksCount(rs.getInt("task_count"));
                agents.add(agent);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return agents;
    }

    /**
     * Retrieve active agents available for task assignment.
     */
    public List<Agent> findActiveAgents() {
        List<Agent> agents = new ArrayList<>();
        String sql = "SELECT a.agent_id, a.name, a.role, a.description, a.ai_provider, a.ai_model, " +
                     "a.status, a.monthly_budget, a.used_budget, a.parent_agent_id, a.system_prompt, " +
                     "a.avatar_color, a.created_at, p.name AS parent_name, " +
                     "(SELECT COUNT(*) FROM tasks t WHERE t.assigned_agent_id = a.agent_id) AS task_count " +
                     "FROM agents a " +
                     "LEFT JOIN agents p ON a.parent_agent_id = p.agent_id " +
                     "WHERE a.status = 'ACTIVE' " +
                     "ORDER BY a.name ASC";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Agent agent = mapResultSetToAgent(rs);
                agent.setParentAgentName(rs.getString("parent_name"));
                agent.setAssignedTasksCount(rs.getInt("task_count"));
                agents.add(agent);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return agents;
    }

    /**
     * Find agent by ID.
     */
    public Agent findById(int agentId) {
        String sql = "SELECT a.agent_id, a.name, a.role, a.description, a.ai_provider, a.ai_model, " +
                     "a.status, a.monthly_budget, a.used_budget, a.parent_agent_id, a.system_prompt, " +
                     "a.avatar_color, a.created_at, p.name AS parent_name, " +
                     "(SELECT COUNT(*) FROM tasks t WHERE t.assigned_agent_id = a.agent_id) AS task_count " +
                     "FROM agents a " +
                     "LEFT JOIN agents p ON a.parent_agent_id = p.agent_id " +
                     "WHERE a.agent_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, agentId);
            rs = ps.executeQuery();

            if (rs.next()) {
                Agent agent = mapResultSetToAgent(rs);
                agent.setParentAgentName(rs.getString("parent_name"));
                agent.setAssignedTasksCount(rs.getInt("task_count"));
                return agent;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Create a new Agent.
     */
    public boolean createAgent(Agent agent) {
        String sql = "INSERT INTO agents (name, role, description, ai_provider, ai_model, status, " +
                     "monthly_budget, used_budget, parent_agent_id, system_prompt, avatar_color) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, agent.getName());
            ps.setString(2, agent.getRole());
            ps.setString(3, agent.getDescription());
            ps.setString(4, agent.getAiProvider());
            ps.setString(5, agent.getAiModel());
            ps.setString(6, agent.getStatus());
            ps.setBigDecimal(7, agent.getMonthlyBudget());
            ps.setBigDecimal(8, agent.getUsedBudget());
            if (agent.getParentAgentId() != null && agent.getParentAgentId() > 0) {
                ps.setInt(9, agent.getParentAgentId());
            } else {
                ps.setNull(9, Types.INTEGER);
            }
            ps.setString(10, agent.getSystemPrompt());
            ps.setString(11, agent.getAvatarColor());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    agent.setAgentId(rs.getInt(1));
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
     * Update an existing Agent.
     */
    public boolean updateAgent(Agent agent) {
        String sql = "UPDATE agents SET name = ?, role = ?, description = ?, ai_provider = ?, " +
                     "ai_model = ?, status = ?, monthly_budget = ?, parent_agent_id = ?, " +
                     "system_prompt = ?, avatar_color = ? WHERE agent_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, agent.getName());
            ps.setString(2, agent.getRole());
            ps.setString(3, agent.getDescription());
            ps.setString(4, agent.getAiProvider());
            ps.setString(5, agent.getAiModel());
            ps.setString(6, agent.getStatus());
            ps.setBigDecimal(7, agent.getMonthlyBudget());
            if (agent.getParentAgentId() != null && agent.getParentAgentId() > 0 && agent.getParentAgentId() != agent.getAgentId()) {
                ps.setInt(8, agent.getParentAgentId());
            } else {
                ps.setNull(8, Types.INTEGER);
            }
            ps.setString(9, agent.getSystemPrompt());
            ps.setString(10, agent.getAvatarColor());
            ps.setInt(11, agent.getAgentId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Delete an Agent by ID.
     */
    public boolean deleteAgent(int agentId) {
        String sql = "DELETE FROM agents WHERE agent_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, agentId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Toggle status between ACTIVE and INACTIVE.
     */
    public boolean toggleStatus(int agentId) {
        String sql = "UPDATE agents SET status = CASE WHEN status = 'ACTIVE' THEN 'INACTIVE' ELSE 'ACTIVE' END WHERE agent_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, agentId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Increment an agent's used budget by the given execution cost.
     */
    public boolean addUsedBudget(int agentId, BigDecimal cost) {
        if (cost == null || cost.compareTo(BigDecimal.ZERO) <= 0) {
            return true;
        }
        String sql = "UPDATE agents SET used_budget = used_budget + ? WHERE agent_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setBigDecimal(1, cost);
            ps.setInt(2, agentId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Reset used budget back to 0.00.
     */
    public boolean resetBudget(int agentId) {
        String sql = "UPDATE agents SET used_budget = 0.00 WHERE agent_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, agentId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Build organization hierarchy tree starting from top-level agents (parent_agent_id IS NULL).
     */
    public List<Agent> getOrgHierarchy() {
        List<Agent> allAgents = findAllAgents();
        Map<Integer, Agent> agentMap = new HashMap<>();
        List<Agent> rootAgents = new ArrayList<>();

        for (Agent agent : allAgents) {
            agentMap.put(agent.getAgentId(), agent);
        }

        for (Agent agent : allAgents) {
            if (agent.getParentAgentId() == null || agent.getParentAgentId() == 0 || !agentMap.containsKey(agent.getParentAgentId())) {
                rootAgents.add(agent);
            } else {
                Agent parent = agentMap.get(agent.getParentAgentId());
                if (parent != null) {
                    parent.getDirectReports().add(agent);
                }
            }
        }

        return rootAgents;
    }

    private Agent mapResultSetToAgent(ResultSet rs) throws SQLException {
        Agent agent = new Agent();
        agent.setAgentId(rs.getInt("agent_id"));
        agent.setName(rs.getString("name"));
        agent.setRole(rs.getString("role"));
        agent.setDescription(rs.getString("description"));
        agent.setAiProvider(rs.getString("ai_provider"));
        agent.setAiModel(rs.getString("ai_model"));
        agent.setStatus(rs.getString("status"));
        agent.setMonthlyBudget(rs.getBigDecimal("monthly_budget"));
        agent.setUsedBudget(rs.getBigDecimal("used_budget"));
        int parentId = rs.getInt("parent_agent_id");
        if (!rs.wasNull()) {
            agent.setParentAgentId(parentId);
        }
        agent.setSystemPrompt(rs.getString("system_prompt"));
        agent.setAvatarColor(rs.getString("avatar_color"));
        agent.setCreatedAt(rs.getTimestamp("created_at"));
        return agent;
    }
}
