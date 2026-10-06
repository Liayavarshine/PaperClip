const { query } = require('./db');

module.exports = async function handler(req, res) {
  const method = req.method;

  try {
    if (method === 'GET') {
      const result = await query(`SELECT setting_key, setting_value FROM system_settings`);
      const settings = {};
      result.rows.forEach(r => {
        settings[r.setting_key] = r.setting_value;
      });
      return res.status(200).json({ settings });
    }

    if (method === 'POST') {
      const { geminiApiKey, costPer1k, orgName, action } = req.body || {};

      if (action === 'reset_all_budgets') {
        await query(`UPDATE agents SET used_budget = 0.00`);
        return res.status(200).json({ success: true, message: 'All agent budgets reset to ₹0.00' });
      }

      if (req.body && req.body.groqApiKey !== undefined) {
        await query(`
          INSERT INTO system_settings (setting_key, setting_value)
          VALUES ('GROQ_API_KEY', $1)
          ON CONFLICT (setting_key) DO UPDATE SET setting_value = EXCLUDED.setting_value
        `, [req.body.groqApiKey.trim()]);
      }

      if (geminiApiKey !== undefined) {
        await query(`
          INSERT INTO system_settings (setting_key, setting_value)
          VALUES ('GEMINI_API_KEY', $1)
          ON CONFLICT (setting_key) DO UPDATE SET setting_value = EXCLUDED.setting_value
        `, [geminiApiKey.trim()]);
      }

      if (costPer1k) {
        await query(`
          INSERT INTO system_settings (setting_key, setting_value)
          VALUES ('COST_PER_1K_TOKENS', $1)
          ON CONFLICT (setting_key) DO UPDATE SET setting_value = EXCLUDED.setting_value
        `, [costPer1k.trim()]);
      }

      if (orgName) {
        await query(`
          INSERT INTO system_settings (setting_key, setting_value)
          VALUES ('ORGANIZATION_NAME', $1)
          ON CONFLICT (setting_key) DO UPDATE SET setting_value = EXCLUDED.setting_value
        `, [orgName.trim()]);
      }

      return res.status(200).json({ success: true });
    }

    return res.status(405).json({ error: 'Method not allowed' });
  } catch (err) {
    console.error('Settings API error:', err);
    return res.status(500).json({ error: "We're having trouble updating your preferences right now. Please try again." });
  }
};
