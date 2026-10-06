const { query, getAuthUser } = require('./db');

module.exports = async function handler(req, res) {
  const method = req.method;
  const auth = getAuthUser(req);
  const isMemberOnly = auth.userId && !auth.isAdmin;

  try {
    if (method === 'GET') {
      let sql = '';
      const params = [];

      if (isMemberOnly) {
        params.push(auth.userId);
        sql = `
          SELECT a.agent_id, a.name, a.role, a.description, a.ai_provider, a.ai_model, 
                 a.status, a.monthly_budget::float,
                 COALESCE(user_spend.cost, 0)::float AS used_budget,
                 a.parent_agent_id, a.system_prompt, a.avatar_color, a.created_at, p.name AS parent_name,
                 (SELECT COUNT(*)::int FROM tasks t JOIN projects pr ON t.project_id = pr.project_id WHERE t.assigned_agent_id = a.agent_id AND (t.user_id = $1 OR pr.user_id = $1)) AS task_count
          FROM agents a
          LEFT JOIN agents p ON a.parent_agent_id = p.agent_id
          LEFT JOIN (
            SELECT t.assigned_agent_id, SUM(tr.execution_cost)::float AS cost
            FROM tasks t
            JOIN projects pr ON t.project_id = pr.project_id
            JOIN task_results tr ON t.task_id = tr.task_id
            WHERE (t.user_id = $1 OR pr.user_id = $1)
            GROUP BY t.assigned_agent_id
          ) user_spend ON a.agent_id = user_spend.assigned_agent_id
          ORDER BY a.agent_id ASC
        `;
      } else {
        sql = `
          SELECT a.agent_id, a.name, a.role, a.description, a.ai_provider, a.ai_model, 
                 a.status, a.monthly_budget::float, a.used_budget::float, a.parent_agent_id, 
                 a.system_prompt, a.avatar_color, a.created_at, p.name AS parent_name,
                 (SELECT COUNT(*)::int FROM tasks t WHERE t.assigned_agent_id = a.agent_id) AS task_count
          FROM agents a
          LEFT JOIN agents p ON a.parent_agent_id = p.agent_id
          ORDER BY a.agent_id ASC
        `;
      }

      const result = await query(sql, params);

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

      // Support XML export format
      const format = req.query.format || (req.headers.accept && req.headers.accept.includes('xml') ? 'xml' : 'json');
      if (format === 'xml') {
        const agentStats = await query(`
          SELECT 
            COUNT(*)::int AS total_agents,
            SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END)::int AS active_agents,
            COALESCE(SUM(monthly_budget), 0)::float AS total_budget,
            COALESCE(SUM(used_budget), 0)::float AS total_used_cost
          FROM agents
        `);
        const agRow = agentStats.rows[0] || {};
        const totalBudget = agRow.total_budget || 0;
        const usedCost = agRow.total_used_cost || 0;
        const remaining = Math.max(0, totalBudget - usedCost);
        const usagePct = totalBudget > 0 ? Math.round((usedCost / totalBudget) * 100) : 0;

        let xml = `<?xml version="1.0" encoding="UTF-8"?>
<organization name="AI Startup (CampusHub Innovations)" timestamp="${new Date().toISOString()}" currency="INR (₹)">
  <summary>
    <totalAgents>${agRow.total_agents || 0}</totalAgents>
    <activeAgents>${agRow.active_agents || 0}</activeAgents>
    <totalBudget>${totalBudget.toFixed(2)}</totalBudget>
    <usedBudget>${usedCost.toFixed(2)}</usedBudget>
    <remainingBudget>${remaining.toFixed(2)}</remainingBudget>
    <budgetUsagePercentage>${usagePct}</budgetUsagePercentage>
  </summary>
  <agents>`;

        for (const a of result.rows) {
          const rem = Math.max(0, a.monthly_budget - a.used_budget);
          const pct = a.monthly_budget > 0 ? Math.round((a.used_budget / a.monthly_budget) * 100) : 0;
          const isExceeded = a.used_budget >= a.monthly_budget;
          xml += `
    <agent id="${a.agent_id}" status="${a.status}">
      <name>${String(a.name || '').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</name>
      <role>${String(a.role || '').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</role>
      <aiProvider>${String(a.ai_provider || 'Groq').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</aiProvider>
      <aiModel>${String(a.ai_model || 'openai/gpt-oss-120b').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</aiModel>
      <monthlyBudget>${Number(a.monthly_budget).toFixed(2)}</monthlyBudget>
      <usedBudget>${Number(a.used_budget).toFixed(2)}</usedBudget>
      <remainingBudget>${rem.toFixed(2)}</remainingBudget>
      <usagePercentage>${pct}</usagePercentage>
      <isBudgetExceeded>${isExceeded}</isBudgetExceeded>
      <parentAgentName>${String(a.parent_name || 'Root').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</parentAgentName>
    </agent>`;
        }
        xml += `
  </agents>
</organization>`;
        res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
        return res.status(200).send(xml);
      }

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
