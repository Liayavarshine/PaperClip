const { query } = require('./db');

module.exports = async function handler(req, res) {
  const method = req.method;

  try {
    if (method === 'GET') {
      const result = await query(`
        SELECT 
          p.project_id, p.name, p.goal, p.description, p.status, p.start_date, p.target_date, p.created_at,
          COUNT(t.task_id)::int AS total_tasks,
          SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END)::int AS completed_tasks,
          SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END)::int AS awaiting_tasks
        FROM projects p
        LEFT JOIN tasks t ON p.project_id = t.project_id
        GROUP BY p.project_id
        ORDER BY p.project_id DESC
      `);

      const projects = result.rows.map(p => ({
        ...p,
        progressPercentage: p.total_tasks > 0 ? Math.round((p.completed_tasks / p.total_tasks) * 100) : 0
      }));

      return res.status(200).json({ projects });
    }

    if (method === 'POST') {
      const { name, goal, description, status, startDate, targetDate } = req.body || {};
      if (!name || !goal) {
        return res.status(400).json({ error: 'Project name and Goal are required' });
      }

      const ins = await query(`
        INSERT INTO projects (name, goal, description, status, start_date, target_date)
        VALUES ($1, $2, $3, $4, $5, $6)
        RETURNING project_id
      `, [name.trim(), goal.trim(), description || '', status || 'IN_PROGRESS', startDate || null, targetDate || null]);

      return res.status(201).json({ success: true, projectId: ins.rows[0].project_id });
    }

    return res.status(405).json({ error: 'Method not allowed' });
  } catch (err) {
    console.error('Projects API error:', err);
    return res.status(500).json({ error: "We're having trouble retrieving project data right now. Please try again." });
  }
};
