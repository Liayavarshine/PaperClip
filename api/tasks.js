const { query, getAuthUser } = require('./db');

module.exports = async function handler(req, res) {
  const method = req.method;
  const auth = getAuthUser(req);

  try {
    if (method === 'GET') {
      const { projectId, status, agentId, scope } = req.query || {};

      let sql = `
        SELECT 
          t.task_id, t.title, t.description, t.project_id, t.assigned_agent_id, t.priority, t.status, 
          t.created_at, t.completed_at, t.user_id,
          p.name AS project_name, p.goal AS project_goal, p.user_id AS project_owner_id,
          a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color,
          a.monthly_budget::float AS agent_monthly_budget, a.used_budget::float AS agent_used_budget,
          COALESCE(u.full_name, 'System') AS creator_name,
          (SELECT r.result_id FROM task_results r WHERE r.task_id = t.task_id ORDER BY r.result_id DESC LIMIT 1) AS latest_result_id
        FROM tasks t
        JOIN projects p ON t.project_id = p.project_id
        LEFT JOIN agents a ON t.assigned_agent_id = a.agent_id
        LEFT JOIN users u ON t.user_id = u.user_id
        WHERE 1=1
      `;
      const params = [];

      const activeScope = req.query.scope || (auth.isAdmin ? 'all' : (auth.userId ? 'my' : 'all'));
      if (activeScope === 'my' && auth.userId) {
        params.push(auth.userId);
        sql += ` AND (t.user_id = $${params.length} OR p.user_id = $${params.length})`;
      }

      if (projectId) {
        params.push(parseInt(projectId));
        sql += ` AND t.project_id = $${params.length}`;
      }
      if (status && status !== 'ALL') {
        params.push(status);
        sql += ` AND t.status = $${params.length}`;
      }
      if (agentId) {
        params.push(parseInt(agentId));
        sql += ` AND t.assigned_agent_id = $${params.length}`;
      }

      sql += ` ORDER BY (CASE t.priority WHEN 'URGENT' THEN 1 WHEN 'HIGH' THEN 2 WHEN 'MEDIUM' THEN 3 WHEN 'LOW' THEN 4 ELSE 5 END), t.task_id DESC`;

      const result = await query(sql, params);

      const format = req.query.format || (req.headers.accept && req.headers.accept.includes('xml') ? 'xml' : 'json');
      if (format === 'xml') {
        let xml = `<?xml version="1.0" encoding="UTF-8"?>
<taskList count="${result.rows.length}" timestamp="${new Date().toISOString()}">`;
        for (const t of result.rows) {
          xml += `
  <task id="${t.task_id}" priority="${t.priority}" status="${t.status}">
    <title>${String(t.title || '').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</title>
    <description>${String(t.description || '').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</description>
    <projectName>${String(t.project_name || '').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</projectName>
    <assignedAgentName>${String(t.agent_name || 'Unassigned').replace(/[<>&'"]/g, c => ({'<':'&lt;','>':'&gt;','&':'&amp;',"'":'&apos;','"':'&quot;'}[c]))}</assignedAgentName>
  </task>`;
        }
        xml += `
</taskList>`;
        res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
        return res.status(200).send(xml);
      }

      return res.status(200).json({ tasks: result.rows });
    }

    if (method === 'POST') {
      const { title, description, projectId, assignedAgentId, priority, status } = req.body || {};
      if (!title || !projectId) {
        return res.status(400).json({ error: 'Title and Project are required' });
      }

      const agentIdVal = assignedAgentId && parseInt(assignedAgentId) > 0 ? parseInt(assignedAgentId) : null;
      const taskStatus = status || (agentIdVal ? 'ASSIGNED' : 'PENDING');
      const creatorId = auth.userId || (req.body && req.body.userId ? parseInt(req.body.userId) : null);

      const ins = await query(`
        INSERT INTO tasks (title, description, project_id, assigned_agent_id, priority, status, user_id)
        VALUES ($1, $2, $3, $4, $5, $6, $7)
        RETURNING task_id
      `, [title.trim(), description || '', parseInt(projectId), agentIdVal, priority || 'MEDIUM', taskStatus, creatorId]);

      await query(`
        INSERT INTO agent_activity (agent_id, task_id, action, status, details, cost)
        VALUES ($1, $2, 'Task Created', 'Success', $3, 0)
      `, [agentIdVal, ins.rows[0].task_id, `Task '${title}' created by ${auth.userName || 'User'}`]);

      return res.status(201).json({ success: true, taskId: ins.rows[0].task_id });
    }

    return res.status(405).json({ error: 'Method not allowed' });
  } catch (err) {
    console.error('Tasks API error:', err);
    return res.status(500).json({ error: "We're having trouble retrieving task data right now. Please try again." });
  }
};
