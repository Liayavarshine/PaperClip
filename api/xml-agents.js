const { query } = require('./db');

module.exports = async function handler(req, res) {
  try {
    const agentStats = await query(`
      SELECT 
        COUNT(*)::int AS total_agents,
        SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END)::int AS active_agents,
        COALESCE(SUM(monthly_budget), 0)::float AS total_budget,
        COALESCE(SUM(used_budget), 0)::float AS total_used_cost
      FROM agents
    `);

    const result = await query(`
      SELECT a.agent_id, a.name, a.role, a.status, a.monthly_budget::float, a.used_budget::float,
             a.ai_provider, a.ai_model, p.name AS parent_name
      FROM agents a
      LEFT JOIN agents p ON a.parent_agent_id = p.agent_id
      ORDER BY a.agent_id ASC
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
      <name>${escapeXml(a.name)}</name>
      <role>${escapeXml(a.role)}</role>
      <aiProvider>${escapeXml(a.ai_provider || 'Google Gemini')}</aiProvider>
      <aiModel>${escapeXml(a.ai_model || 'gemini-1.5-flash')}</aiModel>
      <monthlyBudget>${a.monthly_budget.toFixed(2)}</monthlyBudget>
      <usedBudget>${a.used_budget.toFixed(2)}</usedBudget>
      <remainingBudget>${rem.toFixed(2)}</remainingBudget>
      <usagePercentage>${pct}</usagePercentage>
      <isBudgetExceeded>${isExceeded}</isBudgetExceeded>
      <parentAgentName>${escapeXml(a.parent_name || 'Root')}</parentAgentName>
    </agent>`;
    }

    xml += `
  </agents>
</organization>`;

    res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
    return res.status(200).send(xml);

  } catch (err) {
    console.error('XML Agents error:', err);
    res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
    return res.status(500).send(`<error><message>We're having trouble retrieving organization data right now. Please try again.</message></error>`);
  }
};

function escapeXml(unsafe) {
  if (!unsafe) return '';
  return String(unsafe).replace(/[<>&'"]/g, c => {
    switch (c) {
      case '<': return '&lt;';
      case '>': return '&gt;';
      case '&': return '&amp;';
      case '\'': return '&apos;';
      case '"': return '&quot;';
    }
  });
}
