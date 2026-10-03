const { query } = require('./db');

module.exports = async function handler(req, res) {
  try {
    const result = await query(`
      SELECT t.task_id, t.title, t.description, t.priority, t.status, p.name AS project_name, a.name AS agent_name
      FROM tasks t
      JOIN projects p ON t.project_id = p.project_id
      LEFT JOIN agents a ON t.assigned_agent_id = a.agent_id
      ORDER BY t.task_id DESC
    `);

    let xml = `<?xml version="1.0" encoding="UTF-8"?>
<taskList count="${result.rows.length}" timestamp="${new Date().toISOString()}">`;

    for (const t of result.rows) {
      xml += `
  <task id="${t.task_id}" priority="${t.priority}" status="${t.status}">
    <title>${escapeXml(t.title)}</title>
    <description>${escapeXml(t.description)}</description>
    <projectName>${escapeXml(t.project_name)}</projectName>
    <assignedAgentName>${escapeXml(t.agent_name || 'Unassigned')}</assignedAgentName>
  </task>`;
    }

    xml += `
</taskList>`;

    res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
    return res.status(200).send(xml);

  } catch (err) {
    console.error('XML Tasks error:', err);
    res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
    return res.status(500).send(`<error><message>We're having trouble retrieving task data right now. Please try again.</message></error>`);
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
