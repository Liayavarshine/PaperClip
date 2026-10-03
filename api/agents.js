const { query } = require('./db');

module.exports = async function handler(req, res) {
  const method = req.method;

  try {
    if (method === 'GET') {
      const result = await query(`
        SELECT a.agent_id, a.name, a.role, a.description, a.ai_provider, a.ai_model, 
               a.status, a.monthly_budget::float, a.used_budget::float, a.parent_agent_id, 
               a.system_prompt, a.avatar_color, a.created_at, p.name AS parent_name,
               (SELECT COUNT(*)::int FROM tasks t WHERE t.assigned_agent_id = a.agent_id) AS task_count
        FROM agents a
        LEFT JOIN agents p ON a.parent_agent_id = p.agent_id
        ORDER BY a.agent_id ASC
      `);

      const agents = result.rows.map(a => ({
        ...a,
        remainingBudget: Math.max(0, a.monthly_budget - a.used_budget),
        budgetUsagePercentage: a.monthly_budget > 0 ? Math.min(100, Math.round((a.used_budget / a.monthly_budget) * 100)) : 0,
        isBudgetExceeded: a.used_budget >= a.monthly_budget,
        isBudgetWarning: a.monthly_budget > 0 && (a.used_budget / a.monthly_budget) >= 0.8
      }));

      // Build hierarchy tree
      const map = {};
      const hierarchy = [];
      agents.forEach(a => {
        map[a.agent_id] = { ...a, directReports: [] };
      });
      agents.forEach(a => {
        if (!a.parent_agent_id || !map[a.parent_agent_id]) {
          hierarchy.push(map[a.agent_id]);
        } else {
          map[a.parent_agent_id].directReports.push(map[a.agent_id]);
        }
      });

      return res.status(200).json({ agents, hierarchy });
    }

    if (method === 'POST') {
      const { name, role, description, aiProvider, aiModel, monthlyBudget, parentAgentId, systemPrompt, avatarColor } = req.body || {};
      if (!name || !role) {
        return res.status(400).json({ error: 'Name and Role are required' });
      }

      const ins = await query(`
        INSERT INTO agents (name, role, description, ai_provider, ai_model, monthly_budget, parent_agent_id, system_prompt, avatar_color)
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
        RETURNING agent_id
      `, [
        name.trim(),
        role.trim(),
        description || '',
        aiProvider || 'Google Gemini',
        aiModel || 'gemini-1.5-flash',
        parseFloat(monthlyBudget) || 100.0,
        parentAgentId && parseInt(parentAgentId) > 0 ? parseInt(parentAgentId) : null,
        systemPrompt || '',
        avatarColor || '#4f46e5'
      ]);

      await query(`
        INSERT INTO agent_activity (agent_id, action, status, details, cost)
        VALUES ($1, 'Agent Created', 'Success', $2, 0)
      `, [ins.rows[0].agent_id, `New Agent ${name} created`]);

      return res.status(201).json({ success: true, agentId: ins.rows[0].agent_id });
    }

    if (method === 'PATCH') {
      const { agentId, action } = req.body || {};
      if (!agentId) return res.status(400).json({ error: 'agentId required' });

      if (action === 'toggle') {
        await query(`
          UPDATE agents 
          SET status = CASE WHEN status = 'ACTIVE' THEN 'INACTIVE' ELSE 'ACTIVE' END 
          WHERE agent_id = $1
        `, [agentId]);
      } else if (action === 'reset_budget') {
        await query(`UPDATE agents SET used_budget = 0.00 WHERE agent_id = $1`, [agentId]);
      }

      return res.status(200).json({ success: true });
    }

    return res.status(405).json({ error: 'Method not allowed' });

  } catch (err) {
    console.error('Agents API error:', err);
    return res.status(500).json({ error: "We're having trouble retrieving agent data right now. Please try again." });
  }
};
