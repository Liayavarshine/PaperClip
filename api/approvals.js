const { query } = require('./db');

module.exports = async function handler(req, res) {
  const method = req.method;

  try {
    if (method === 'GET') {
      // Pending tasks in AWAITING_APPROVAL
      const pending = await query(`
        SELECT 
          t.task_id, t.title, t.description, t.priority, t.status,
          p.name AS project_name, a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color,
          r.result_id, r.result_content, r.tokens_used, r.execution_cost::float
        FROM tasks t
        JOIN projects p ON t.project_id = p.project_id
        LEFT JOIN agents a ON t.assigned_agent_id = a.agent_id
        LEFT JOIN task_results r ON r.task_id = t.task_id AND r.result_id = (SELECT MAX(result_id) FROM task_results WHERE task_id = t.task_id)
        WHERE t.status = 'AWAITING_APPROVAL'
        ORDER BY t.task_id DESC
      `);

      // Historical approvals
      const history = await query(`
        SELECT 
          app.approval_id, app.task_id, app.result_id, app.action, app.feedback_comments, app.created_at,
          t.title AS task_title, a.name AS agent_name, a.role AS agent_role,
          u.full_name AS reviewer_name
        FROM approvals app
        JOIN tasks t ON app.task_id = t.task_id
        LEFT JOIN task_results r ON app.result_id = r.result_id
        LEFT JOIN agents a ON r.agent_id = a.agent_id
        LEFT JOIN users u ON app.reviewed_by = u.user_id
        ORDER BY app.approval_id DESC
      `);

      return res.status(200).json({
        pending: pending.rows,
        history: history.rows
      });
    }

    if (method === 'POST') {
      const { taskId, resultId, decision, comments, reviewerId } = req.body || {};
      if (!taskId || !decision) {
        return res.status(400).json({ error: 'taskId and decision (APPROVE/REJECT) are required' });
      }

      const isApprove = decision.toUpperCase() === 'APPROVE' || decision.toUpperCase() === 'APPROVED';
      const action = isApprove ? 'APPROVED' : 'REJECTED';
      const newStatus = isApprove ? 'COMPLETED' : 'REJECTED';

      const ins = await query(`
        INSERT INTO approvals (task_id, result_id, reviewed_by, action, feedback_comments)
        VALUES ($1, $2, $3, $4, $5)
        RETURNING approval_id
      `, [parseInt(taskId), resultId ? parseInt(resultId) : null, reviewerId ? parseInt(reviewerId) : null, action, comments || '']);

      if (isApprove) {
        await query(`UPDATE tasks SET status = 'COMPLETED', completed_at = CURRENT_TIMESTAMP WHERE task_id = $1`, [parseInt(taskId)]);
      } else {
        await query(`UPDATE tasks SET status = 'REJECTED', completed_at = NULL WHERE task_id = $1`, [parseInt(taskId)]);
      }

      // Retrieve agent_id for activity log if available
      const tRes = await query(`SELECT assigned_agent_id FROM tasks WHERE task_id = $1`, [parseInt(taskId)]);
      const agentId = (tRes.rows.length > 0) ? tRes.rows[0].assigned_agent_id : null;

      await query(`
        INSERT INTO agent_activity (agent_id, task_id, action, status, details, cost)
        VALUES ($1, $2, $3, $4, $5, 0)
      `, [agentId, parseInt(taskId), `Task ${action}`, action, comments ? `Review: ${comments}` : 'Review decision applied']);

      return res.status(200).json({ success: true, approvalId: ins.rows[0].approval_id, newStatus });
    }

    return res.status(405).json({ error: 'Method not allowed' });
  } catch (err) {
    console.error('Approvals API error:', err);
    return res.status(500).json({ error: "We're having trouble recording your review decision right now. Please try again." });
  }
};
