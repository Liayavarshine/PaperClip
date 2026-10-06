const { query, getAuthUser } = require('./db');

module.exports = async function handler(req, res) {
  const method = req.method;
  const auth = getAuthUser(req);

  try {
    if (method === 'GET') {
      const scope = req.query.scope || (auth.userId ? 'my' : 'all');
      const targetUserId = req.query.userId ? parseInt(req.query.userId) : null;

      // 1. Fetch total counts for badges
      let myCount = 0;
      let allCount = 0;

      const countsRes = await query(`
        SELECT 
          COUNT(*)::int AS total_all,
          SUM(CASE WHEN user_id = $1 THEN 1 ELSE 0 END)::int AS total_my
        FROM projects
      `, [auth.userId || 0]);

      if (countsRes.rows.length > 0) {
        allCount = countsRes.rows[0].total_all || 0;
        myCount = countsRes.rows[0].total_my || 0;
      }

      // If user has 0 personal projects but there are organization projects,
      // and scope wasn't explicitly set to 'my', default to 'all' so they don't see an empty screen initially
      let activeScope = scope;
      if (!req.query.scope && myCount === 0 && allCount > 0) {
        activeScope = 'all';
      }

      // 2. Build Query
      let whereClause = '';
      const params = [];

      if (targetUserId) {
        params.push(targetUserId);
        whereClause = `WHERE p.user_id = $${params.length}`;
      } else if (activeScope === 'my' && auth.userId) {
        params.push(auth.userId);
        whereClause = `WHERE p.user_id = $${params.length}`;
      }

      const sql = `
        SELECT 
          p.project_id, p.name, p.goal, p.description, p.status, p.start_date, p.target_date, p.created_at, p.user_id,
          COALESCE(u.full_name, 'System Administrator') AS owner_name,
          COALESCE(u.username, 'admin') AS owner_username,
          COUNT(t.task_id)::int AS total_tasks,
          SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END)::int AS completed_tasks,
          SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END)::int AS awaiting_tasks
        FROM projects p
        LEFT JOIN users u ON p.user_id = u.user_id
        LEFT JOIN tasks t ON p.project_id = t.project_id
        ${whereClause}
        GROUP BY p.project_id, u.full_name, u.username
        ORDER BY p.project_id DESC
      `;

      const result = await query(sql, params);

      const projects = result.rows.map(p => ({
        ...p,
        isOwner: auth.userId ? p.user_id === auth.userId : false,
        progressPercentage: p.total_tasks > 0 ? Math.round((p.completed_tasks / p.total_tasks) * 100) : 0
      }));

      return res.status(200).json({
        projects,
        activeScope,
        currentUser: {
          userId: auth.userId,
          userName: auth.userName,
          userRole: auth.userRole,
          isAdmin: auth.isAdmin
        },
        counts: {
          myProjects: myCount,
          allProjects: allCount
        }
      });
    }

    if (method === 'POST') {
      const { name, goal, description, status, startDate, targetDate } = req.body || {};
      if (!name || !goal) {
        return res.status(400).json({ error: 'Project name and Goal are required' });
      }

      const creatorId = auth.userId || (req.body && req.body.userId ? parseInt(req.body.userId) : 1);

      const ins = await query(`
        INSERT INTO projects (name, goal, description, status, start_date, target_date, user_id)
        VALUES ($1, $2, $3, $4, $5, $6, $7)
        RETURNING project_id
      `, [name.trim(), goal.trim(), description || '', status || 'IN_PROGRESS', startDate || null, targetDate || null, creatorId]);

      const newProjectId = ins.rows[0].project_id;

      // Log activity
      try {
        await query(`
          INSERT INTO agent_activity (action, status, details, cost)
          VALUES ('Project Created', 'Success', $1, 0)
        `, [`Project '${name.trim()}' created by ${auth.userName || 'User'}`]);
      } catch (e) {
        // Non-critical
      }

      return res.status(201).json({
        success: true,
        projectId: newProjectId,
        userId: creatorId,
        message: 'Project created successfully'
      });
    }

    if (method === 'DELETE') {
      const idStr = req.query.id || (req.body && req.body.projectId);
      if (!idStr) {
        return res.status(400).json({ error: 'Project ID is required' });
      }
      const projectId = parseInt(idStr);

      // Verify ownership or admin rights
      const projCheck = await query('SELECT user_id, name FROM projects WHERE project_id = $1', [projectId]);
      if (projCheck.rows.length === 0) {
        return res.status(404).json({ error: 'Project not found' });
      }

      const targetProj = projCheck.rows[0];
      if (!auth.isAdmin && targetProj.user_id && auth.userId && targetProj.user_id !== auth.userId) {
        return res.status(403).json({ error: 'You only have permission to delete your own projects.' });
      }

      await query('DELETE FROM projects WHERE project_id = $1', [projectId]);

      try {
        await query(`
          INSERT INTO agent_activity (action, status, details, cost)
          VALUES ('Project Deleted', 'Warning', $1, 0)
        `, [`Project '${targetProj.name}' (ID: ${projectId}) deleted by ${auth.userName || 'User'}`]);
      } catch (e) {}

      return res.status(200).json({ success: true, message: 'Project deleted successfully' });
    }

    return res.status(405).json({ error: 'Method not allowed' });
  } catch (err) {
    console.error('Projects API error:', err);
    return res.status(500).json({ error: "We're having trouble retrieving project data right now. Please try again." });
  }
};
