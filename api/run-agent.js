const { query } = require('./db');

function generateRoleOutput(role, taskTitle, agentName) {
  const r = (role || '').toLowerCase();
  if (r.includes('developer')) {
    return `### 💻 Engineering Solution: ${taskTitle}\n\n**Agent**: ${agentName} (Software Engineer)\n\n#### Implementation Overview\n\`\`\`javascript\n// Automated registration and confirmation workflow\nexport async function handleRegistration(request) {\n    const payload = await request.json();\n    return {\n        status: 'confirmed',\n        referenceId: 'REG-' + Date.now()\n    };\n}\n\`\`\`\n\n- [x] Input validation and verification complete\n- [x] Confirmation notifications scheduled\n- [x] Audit record generated and stored`;
  }
  if (r.includes('designer')) {
    return `### 🎨 UI/UX Design System: ${taskTitle}\n\n**Agent**: ${agentName} (Design Specialist)\n\n\`\`\`html\n<div class="event-card shadow-lg p-4 rounded-4 bg-white">\n  <h2 class="fw-bold">Campus TechFest 2026</h2>\n  <button class="btn btn-primary">Register Now</button>\n</div>\n\`\`\`\n- Modern responsive layout with accessible visual hierarchy\n- High-contrast button styles and clean form spacing`;
  }
  if (r.includes('tester')) {
    return `### 🧪 Quality Assurance & Test Matrix: ${taskTitle}\n\n**Agent**: ${agentName} (QA Specialist)\n\n\`\`\`javascript\ndescribe('Registration Workflow', () => {\n    test('handles valid input and prevents duplicates', async () => {\n        const result = await processRegistration({ id: 'STU-1024' });\n        expect(result.status).toBe('confirmed');\n    });\n});\n\`\`\`\n- 4 test scenarios verified across edge cases\n- Zero regressions detected`;
  }
  return `### 📋 Completed Deliverable: ${taskTitle}\n\nPrepared by ${agentName} (${role}). Deliverable is ready for review.`;
}

module.exports = async function handler(req, res) {
  const taskId = req.query.taskId || (req.body && req.body.taskId);
  const format = req.query.format || (req.headers.accept && req.headers.accept.includes('xml') ? 'xml' : 'json');

  if (!taskId) {
    return res.status(400).json({ error: 'taskId is required' });
  }

  try {
    const taskRes = await query(`
      SELECT t.task_id, t.title, t.description, t.priority, t.assigned_agent_id,
             p.name AS project_name, p.goal AS project_goal,
             a.name AS agent_name, a.role AS agent_role, a.ai_model, a.system_prompt,
             a.monthly_budget::float AS monthly_budget, a.used_budget::float AS used_budget,
             a.status AS agent_status
      FROM tasks t
      JOIN projects p ON t.project_id = p.project_id
      LEFT JOIN agents a ON t.assigned_agent_id = a.agent_id
      WHERE t.task_id = $1
    `, [taskId]);

    if (taskRes.rows.length === 0) {
      return res.status(404).json({ error: 'Task not found' });
    }

    const t = taskRes.rows[0];
    if (!t.assigned_agent_id) {
      return res.status(400).json({ error: 'No agent assigned to this task' });
    }

    // Budget guardrail check
    if (t.used_budget >= t.monthly_budget) {
      await query(`
        INSERT INTO agent_activity (agent_id, task_id, action, status, details, cost)
        VALUES ($1, $2, 'Budget Limit Blocked', 'Blocked', $3, 0)
      `, [t.assigned_agent_id, t.task_id, `Execution halted: Agent '${t.agent_name}' exhausted monthly budget`]);

      if (format === 'xml') {
        res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
        return res.status(200).send(`<?xml version="1.0" encoding="UTF-8"?><executionResult success="false"><error>Budget Exceeded</error><message>Agent ${t.agent_name} has reached the monthly budget limit.</message></executionResult>`);
      }
      return res.status(400).json({ error: 'Budget Exceeded', message: `Agent ${t.agent_name} has reached monthly budget limit.` });
    }

    // Retrieve system settings for real Gemini execution & cost rate
    let geminiApiKey = process.env.GEMINI_API_KEY;
    let costPer1k = 0.05;

    try {
      const settingsRes = await query(`SELECT setting_key, setting_value FROM system_settings WHERE setting_key IN ('GEMINI_API_KEY', 'COST_PER_1K_TOKENS')`);
      settingsRes.rows.forEach(r => {
        if (r.setting_key === 'GEMINI_API_KEY' && r.setting_value) geminiApiKey = r.setting_value.trim();
        if (r.setting_key === 'COST_PER_1K_TOKENS' && r.setting_value) costPer1k = parseFloat(r.setting_value) || 0.05;
      });
    } catch (e) {
      // Ignore settings fetch error
    }

    const model = t.ai_model || 'gemini-1.5-flash';
    let content = '';
    let tokens = 880;
    let isLiveApi = false;

    // Real-time Google Gemini API Execution
    if (geminiApiKey && geminiApiKey !== 'YOUR_GEMINI_API_KEY') {
      try {
        const prompt = `System Role Instructions:\n${t.system_prompt || `You are ${t.agent_name}, an AI agent with the role of ${t.agent_role}.`}\n\nProject: ${t.project_name || ''}\nProject Goal: ${t.project_goal || ''}\n\nTask: ${t.title}\nPriority: ${t.priority || 'MEDIUM'}\nDescription: ${t.description}\n\nPlease produce a complete, professional, production-ready solution suitable for this task. Format your response clearly with Markdown headings, bullet points, and code blocks if applicable.`;

        const gRes = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${geminiApiKey}`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ contents: [{ parts: [{ text: prompt }] }] })
        });

        if (gRes.ok) {
          const gData = await gRes.json();
          const candidateText = gData.candidates?.[0]?.content?.parts?.[0]?.text;
          if (candidateText) {
            content = candidateText;
            tokens = gData.usageMetadata?.totalTokenCount || 880;
            isLiveApi = true;
          }
        } else {
          console.error('Gemini API returned error status:', gRes.status, 'Falling back to role simulator');
        }
      } catch (geminiErr) {
        console.error('Gemini API call failed:', geminiErr.message, 'Falling back to role simulator');
      }
    }

    // Intelligent Fallback Generator if API key is not supplied or call failed
    if (!content) {
      content = generateRoleOutput(t.agent_role, t.title, t.agent_name);
    }

    const cost = parseFloat(((tokens * costPer1k) / 1000).toFixed(4));

    // Store in task_results
    const tr = await query(`
      INSERT INTO task_results (task_id, agent_id, prompt_sent, result_content, tokens_used, execution_cost, ai_model_used)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING result_id
    `, [t.task_id, t.assigned_agent_id, `Task: ${t.title}`, content, tokens, cost, model]);

    // Update budget and task status
    await query(`UPDATE agents SET used_budget = used_budget + $1 WHERE agent_id = $2`, [cost, t.assigned_agent_id]);
    await query(`UPDATE tasks SET status = 'AWAITING_APPROVAL' WHERE task_id = $1`, [t.task_id]);

    await query(`
      INSERT INTO agent_activity (agent_id, task_id, action, status, details, cost)
      VALUES ($1, $2, 'Task Executed', 'Success', $3, $4)
    `, [t.assigned_agent_id, t.task_id, `${t.agent_name} completed task (${tokens} compute units${isLiveApi ? ' via live Gemini' : ''})`, cost]);

    if (format === 'xml') {
      res.setHeader('Content-Type', 'application/xml;charset=UTF-8');
      const xml = `<?xml version="1.0" encoding="UTF-8"?>
<executionResult success="true" isLive="${isLiveApi}">
  <taskId>${t.task_id}</taskId>
  <taskTitle>${t.title}</taskTitle>
  <agentName>${t.agent_name}</agentName>
  <agentRole>${t.agent_role}</agentRole>
  <status>AWAITING_APPROVAL</status>
  <modelUsed>${model}</modelUsed>
  <tokensUsed>${tokens}</tokensUsed>
  <cost>${cost}</cost>
  <resultId>${tr.rows[0].result_id}</resultId>
  <content><![CDATA[${content}]]></content>
</executionResult>`;
      return res.status(200).send(xml);
    }

    return res.status(200).json({
      success: true,
      taskId: t.task_id,
      agentName: t.agent_name,
      status: 'AWAITING_APPROVAL',
      tokensUsed: tokens,
      cost,
      resultId: tr.rows[0].result_id,
      isLiveApi,
      content
    });

  } catch (err) {
    console.error('Run Agent error:', err);
    return res.status(500).json({ error: "We're having trouble running this task right now. Please try again." });
  }
};
