const crypto = require('crypto');
const { query } = require('./db');

function hashPassword(plain) {
  return crypto.createHash('sha256').update(plain).digest('hex');
}

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const { username, password, rememberMe } = req.body || {};

  if (!username || !password) {
    return res.status(400).json({ error: 'Username and password are required' });
  }

  try {
    const result = await query(
      'SELECT user_id, username, password, full_name, email, role FROM users WHERE username = $1',
      [username.trim()]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Invalid username or password' });
    }

    const user = result.rows[0];
    const hashed = hashPassword(password);

    if (user.password !== hashed && user.password !== password) {
      return res.status(401).json({ error: 'Invalid username or password' });
    }

    const cookies = [
      `auth_session=${user.user_id}; Path=/; HttpOnly; SameSite=Lax; Max-Age=86400`,
      `user_name=${encodeURIComponent(user.full_name)}; Path=/; SameSite=Lax; Max-Age=86400`,
      `user_role=${encodeURIComponent(user.role || 'USER')}; Path=/; SameSite=Lax; Max-Age=86400`
    ];

    if (rememberMe) {
      cookies.push(`remember_username=${encodeURIComponent(user.username)}; Path=/; SameSite=Lax; Max-Age=2592000`);
    } else {
      cookies.push(`remember_username=; Path=/; Max-Age=0`);
    }

    res.setHeader('Set-Cookie', cookies);
    return res.status(200).json({
      success: true,
      user: {
        userId: user.user_id,
        username: user.username,
        fullName: user.full_name,
        role: user.role
      }
    });

  } catch (err) {
    console.error('Login error:', err);
    return res.status(500).json({ error: "We're having trouble signing you in right now. Please try again." });
  }
};
