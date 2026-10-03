const { query } = require('./db');

module.exports = async function handler(req, res) {
  try {
    const { agentId, status } = req.query || {};

    let sql = `
      SELECT 
        act.activity_id, act.action, act.status, act.details, act.cost::float, act.created_at,
        a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color,
        t.title AS task_title
      FROM agent_activity act
      LEFT JOIN agents a ON act.agent_id = a.agent_id
      LEFT JOIN tasks t ON act.task_id = t.task_id
      WHERE 1=1
    `;
    const params = [];

    if (agentId) {
      params.push(parseInt(agentId));
      sql += ` AND act.agent_id = $${params.length}`;
    }
    if (status && status !== 'ALL') {
      params.push(status);
      sql += ` AND act.status = $${params.length}`;
    }

    sql += ` ORDER BY act.activity_id DESC`;

    const result = await query(sql, params);
    return res.status(200).json({ activities: result.rows });
  } catch (err) {
    console.error('Activity logs API error:', err);
    return res.status(500).json({ error: "We're having trouble retrieving activity logs right now. Please try again." });
  }
};
