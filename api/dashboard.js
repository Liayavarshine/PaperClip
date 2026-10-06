const { query, getAuthUser } = require('./db');

module.exports = async function handler(req, res) {
  const auth = getAuthUser(req);
  const isMemberOnly = auth.userId && !auth.isAdmin;

  try {
    // 1. Agent metrics (organization AI workforce)
    const agentStats = await query(`
      SELECT 
        COUNT(*)::int AS total_agents,
        SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END)::int AS active_agents,
        COALESCE(SUM(monthly_budget), 0)::float AS total_budget,
        COALESCE(SUM(used_budget), 0)::float AS total_used_cost
      FROM agents
    `);

    // 2. Project counts (personal vs total)
    const projStats = await query(`
      SELECT 
        COUNT(*)::int AS total_projects,
        SUM(CASE WHEN user_id = $1 THEN 1 ELSE 0 END)::int AS my_projects
      FROM projects
    `, [auth.userId || 0]);

    // 3. Task status counts (isolated to current user's projects unless admin)
    let taskStatsSql = `
      SELECT 
        SUM(CASE WHEN t.status = 'PENDING' THEN 1 ELSE 0 END)::int AS pending_count,
        SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END)::int AS completed_count,
        SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END)::int AS awaiting_count,
        SUM(CASE WHEN t.status IN ('ASSIGNED', 'IN_PROGRESS') THEN 1 ELSE 0 END)::int AS in_progress_count
      FROM tasks t
      JOIN projects p ON t.project_id = p.project_id
    `;
    const taskStatsParams = [];
    if (isMemberOnly) {
      taskStatsParams.push(auth.userId);
      taskStatsSql += ` WHERE (t.user_id = $1 OR p.user_id = $1)`;
    }
    const taskStats = await query(taskStatsSql, taskStatsParams);

    // 4. Projects with progress (isolated to current user's projects unless admin)
    let projSql = `
      SELECT 
        p.project_id, p.name, p.goal, p.description, p.status, p.start_date, p.target_date, p.user_id,
        COALESCE(u.full_name, 'System Administrator') AS owner_name,
        COUNT(t.task_id)::int AS total_tasks,
        SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END)::int AS completed_tasks,
        SUM(CASE WHEN t.status = 'AWAITING_APPROVAL' THEN 1 ELSE 0 END)::int AS awaiting_tasks
      FROM projects p
      LEFT JOIN users u ON p.user_id = u.user_id
      LEFT JOIN tasks t ON p.project_id = t.project_id
    `;
    const projParams = [];
    if (isMemberOnly) {
      projParams.push(auth.userId);
      projSql += ` WHERE p.user_id = $1`;
    }
    projSql += `
      GROUP BY p.project_id, u.full_name
      ORDER BY p.project_id DESC
    `;
    const projects = await query(projSql, projParams);

    // 5. Per-User Cost & Budget Calculation
    let totalBudget = 0;
    let usedCost = 0;

    if (isMemberOnly) {
      // Fetch user's individual allocated monthly budget
      const userBudgetRes = await query(`
        SELECT COALESCE(monthly_budget, 250.00)::float AS monthly_budget
        FROM users
        WHERE user_id = $1
      `, [auth.userId]);
      totalBudget = (userBudgetRes.rows[0] && userBudgetRes.rows[0].monthly_budget) || 250.00;

      // Calculate total cost spent strictly on this user's tasks
      const userCostRes = await query(`
        SELECT COALESCE(SUM(tr.execution_cost), 0)::float AS user_cost
        FROM task_results tr
        JOIN tasks t ON tr.task_id = t.task_id
        JOIN projects p ON t.project_id = p.project_id
        WHERE (t.user_id = $1 OR p.user_id = $1)
      `, [auth.userId]);
      usedCost = (userCostRes.rows[0] && userCostRes.rows[0].user_cost) || 0.00;
    } else {
      // Organization-wide budget for Admin
      const agRow = agentStats.rows[0] || {};
      totalBudget = agRow.total_budget || 0;
      usedCost = agRow.total_used_cost || 0;
    }

    const budgetPct = totalBudget > 0 ? Math.min(100, Math.round((usedCost / totalBudget) * 100)) : 0;

    // 6. Agent Budget Monitoring (per-user consumption for members)
    let agentsSql = '';
    const agentsParams = [];

    if (isMemberOnly) {
      agentsParams.push(auth.userId);
      agentsSql = `
        SELECT 
          a.agent_id, a.name, a.role, a.status, a.avatar_color,
          a.monthly_budget::float AS monthly_budget,
          COALESCE(user_spend.cost, 0)::float AS used_budget
        FROM agents a
        LEFT JOIN (
          SELECT t.assigned_agent_id, SUM(tr.execution_cost)::float AS cost
          FROM tasks t
          JOIN projects p ON t.project_id = p.project_id
          JOIN task_results tr ON t.task_id = tr.task_id
          WHERE (t.user_id = $1 OR p.user_id = $1)
          GROUP BY t.assigned_agent_id
        ) user_spend ON a.agent_id = user_spend.assigned_agent_id
        ORDER BY a.agent_id ASC
      `;
    } else {
      agentsSql = `
        SELECT agent_id, name, role, status, monthly_budget::float, used_budget::float, avatar_color
        FROM agents
        ORDER BY agent_id ASC
      `;
    }

    const agents = await query(agentsSql, agentsParams);

    // 7. Recent activity logs (for user's tasks or system)
    let actSql = `
      SELECT 
        act.activity_id, act.action, act.status, act.details, act.cost::float, act.created_at,
        a.name AS agent_name, a.role AS agent_role, a.avatar_color AS agent_avatar_color
      FROM agent_activity act
      LEFT JOIN agents a ON act.agent_id = a.agent_id
      LEFT JOIN tasks t ON act.task_id = t.task_id
      LEFT JOIN projects p ON t.project_id = p.project_id
    `;
    const actParams = [];
    if (isMemberOnly) {
      actParams.push(auth.userId);
      actSql += ` WHERE (t.user_id = $1 OR p.user_id = $1 OR act.task_id IS NULL)`;
    }
    actSql += `
      ORDER BY act.activity_id DESC
      LIMIT 8
    `;
    const activities = await query(actSql, actParams);

    const agRow = agentStats.rows[0] || {};
    const tkRow = taskStats.rows[0] || {};
    const pRow = projStats.rows[0] || {};
    const displayedProjectsCount = isMemberOnly ? (pRow.my_projects || 0) : (pRow.total_projects || 0);

    return res.status(200).json({
      stats: {
        totalAgents: agRow.total_agents || 0,
        activeAgents: agRow.active_agents || 0,
        totalProjects: displayedProjectsCount,
        myProjects: pRow.my_projects || 0,
        pendingTasks: tkRow.pending_count || 0,
        completedTasks: tkRow.completed_count || 0,
        awaitingApprovalTasks: tkRow.awaiting_count || 0,
        inProgressTasks: tkRow.in_progress_count || 0,
        totalBudget,
        totalCostUsed: usedCost,
        remainingBudget: Math.max(0, totalBudget - usedCost),
        budgetUsagePercentage: budgetPct
      },
      projects: projects.rows.map(p => ({
        ...p,
        isOwner: auth.userId ? p.user_id === auth.userId : false,
        progressPercentage: p.total_tasks > 0 ? Math.round((p.completed_tasks / p.total_tasks) * 100) : 0
      })),
      currentUser: {
        userId: auth.userId,
        userName: auth.userName,
        userRole: auth.userRole,
        isAdmin: auth.isAdmin
      },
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
