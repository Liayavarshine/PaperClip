module.exports = async function handler(req, res) {
  const cookies = [
    `auth_session=; Path=/; HttpOnly; SameSite=Lax; Max-Age=0`,
    `user_name=; Path=/; SameSite=Lax; Max-Age=0`,
    `user_role=; Path=/; SameSite=Lax; Max-Age=0`
  ];
  res.setHeader('Set-Cookie', cookies);
  return res.status(200).json({ success: true, message: 'Logged out successfully' });
};
