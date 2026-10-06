const crypto = require('crypto');
const { query } = require('./db');

function hashPassword(plain) {
  return crypto.createHash('sha256').update(plain).digest('hex');
}

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const { username, password, fullName, email } = req.body || {};

  // Input validation
  if (!username || !username.trim()) {
    return res.status(400).json({ error: 'Please choose a username.' });
  }
  if (!password || password.length < 6) {
    return res.status(400).json({ error: 'Password must be at least 6 characters long.' });
  }
  if (!fullName || !fullName.trim()) {
    return res.status(400).json({ error: 'Please enter your full name.' });
  }
  if (!email || !email.trim() || !email.includes('@')) {
    return res.status(400).json({ error: 'Please provide a valid email address.' });
  }

  const cleanUsername = username.trim().toLowerCase();
  const cleanEmail = email.trim().toLowerCase();
  const cleanFullName = fullName.trim();

  // Basic username format check
  if (!/^[a-zA-Z0-9_.-]{3,30}$/.test(cleanUsername)) {
    return res.status(400).json({ error: 'Username must be between 3 and 30 characters and contain only letters, numbers, hyphens, underscores, or periods.' });
  }

  try {
    // Check if username or email is already taken
    const existing = await query(
      'SELECT user_id, username, email FROM users WHERE LOWER(username) = $1 OR LOWER(email) = $2',
      [cleanUsername, cleanEmail]
    );

    if (existing.rows.length > 0) {
      const match = existing.rows[0];
      if (match.username.toLowerCase() === cleanUsername) {
        return res.status(409).json({ error: 'This username is already taken. Please choose another one.' });
      }
      return res.status(409).json({ error: 'An account with this email already exists. Please sign in instead.' });
    }

    const hashedPassword = hashPassword(password);

    // Insert new user into database
    const insertRes = await query(
      `INSERT INTO users (username, password, full_name, email, role)
       VALUES ($1, $2, $3, $4, 'USER')
       RETURNING user_id, username, full_name, email, role`,
      [cleanUsername, hashedPassword, cleanFullName, cleanEmail]
    );

    const newUser = insertRes.rows[0];

    // Auto-login session cookies
    const cookies = [
      `auth_session=${newUser.user_id}; Path=/; HttpOnly; SameSite=Lax; Max-Age=86400`,
      `user_name=${encodeURIComponent(newUser.full_name)}; Path=/; SameSite=Lax; Max-Age=86400`,
      `user_role=${encodeURIComponent(newUser.role)}; Path=/; SameSite=Lax; Max-Age=86400`,
      `remember_username=${encodeURIComponent(newUser.username)}; Path=/; SameSite=Lax; Max-Age=2592000`
    ];

    res.setHeader('Set-Cookie', cookies);
    return res.status(201).json({
      success: true,
      message: 'Account created successfully!',
      user: {
        userId: newUser.user_id,
        username: newUser.username,
        fullName: newUser.full_name,
        role: newUser.role,
        email: newUser.email
      }
    });

  } catch (err) {
    console.error('Registration error:', err);
    return res.status(500).json({ error: "We couldn't create your account right now. Please try again." });
  }
};
