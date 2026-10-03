const { query } = require('./db');

module.exports = async function handler(req, res) {
  try {
    // 1. Agent metrics
    const agentStats = await query(`
      SELECT 
        COUNT(*)::int AS total_agents,
        SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END)::int AS active_agents,
        COALESCE(SUM(monthly_budget), 0)::float AS total_budget,
        COALESCE(SUM(used_budget), 0)::float AS total_used_cost
      FROM agents
    `);

    // 2. Project counts
    const projStats = await query(`SELECT COUNT(*)::int AS total_projects FROM projects`);

    // 3. Task status counts
    const taskStats = await query(`
      SELECT 
        SUM(CASE WHEN status = 'PENDING' THEN 1 ELSE 0 END)::int AS pending_count,
        SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END)::int AS completed_count,
        SUM(CASE WHEN status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END)::int AS awaiting_count,
        SUM(CASE WHEN status IN ('ASSIGNED', 'IN_PROGRESS') THEN 1 ELSE 0 END)::int AS in_progress_count
      FROM tasks
    `);

    // 4. Projects with progress
    const projects = await query(`
      SELECT 
        p.project_id, p.name, p.goal, p.description, p.status, p.start_date, p.target_date,
        COUNT(t.task_id)::int AS total_tasks,
        SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END)::int AS completed_tasks,
        SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END)::int AS awaiting_tasks
      FROM projects p
      LEFT JOIN tasks t ON p.project_id = t.project_id
      GROUP BY p.project_id
      ORDER BY p.project_id DESC
    `);

    // 5. Recent activity logs
    const activities = await query(`
      SELECT 
        act.activity_id, act.action, act.status, act.details, act.cost::float, act.created_at,
        a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color
      FROM agent_activity act
      LEFT JOIN agents a ON act.agent_id = a.agent_id
      ORDER BY act.activity_id DESC
      LIMIT 8
    `);

    // 6. Agents with budgets
    const agents = await query(`
      SELECT agent_id, name, role, status, monthly_budget::float, used_budget::float, avatar_color
      FROM agents
      ORDER BY agent_id ASC
    `);

    const agRow = agentStats.rows[0] || {};
    const tkRow = taskStats.rows[0] || {};

    const totalBudget = agRow.total_budget || 0;
    const usedCost = agRow.total_used_cost || 0;
    const budgetPct = totalBudget > 0 ? Math.min(100, Math.round((usedCost / totalBudget) * 100)) : 0;

    return res.status(200).json({
      stats: {
        totalAgents: agRow.total_agents || 0,
        activeAgents: agRow.active_agents || 0,
        totalProjects: (projStats.rows[0] && projStats.rows[0].total_projects) || 0,
        pendingTasks: tkRow.pending_count || 0,
        completedTasks: tkRow.completed_count || 0,
        awaitingApprovalTasks: tkRow.await_count || tkRow.awaiting_count || 0,
        inProgressTasks: tkRow.in_progress_count || 0,
        totalBudget,
        totalCostUsed: usedCost,
        remainingBudget: Math.max(0, totalBudget - usedCost),
        budgetUsagePercentage: budgetPct
      },
      projects: projects.rows.map(p => ({
        ...p,
        progressPercentage: p.total_tasks > 0 ? Math.round((p.completed_tasks / p.total_tasks) * 100) : 0
      })),
      topAgents: agents.rows.map(a => ({
        ...a,
        budgetUsagePercentage: a.monthly_budget > 0 ? Math.min(100, Math.round((a.used_budget / a.monthly_budget) * 100)) : 0,
        isBudgetExceeded: a.used_budget >= a.monthly_budget,
        isBudgetWarning: a.monthly_budget > 0 && (a.used_budget / a.monthly_budget) >= 0.8
      })),
      recentActivities: activities.rows
    });

  } catch (err) {
    console.error('Dashboard API Error:', err);
    return res.status(500).json({ error: "We're having trouble loading your dashboard metrics right now. Please try again." });
  }
};
