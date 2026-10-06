/**
 * Supabase Database & Storage Client for Vercel Serverless Functions
 * Connects directly to Supabase Cloud via Supabase JS SDK and Supabase Connection Pooler.
 */

const fs = require('fs');
const path = require('path');
const { Pool } = require('pg');
const { parse } = require('pg-connection-string');
const { createClient } = require('@supabase/supabase-js');

// Auto-load .env file if running in local environment without Vercel CLI
if (!process.env.DATABASE_URL && !process.env.SUPABASE_DB_URL) {
  try {
    const envPath = path.resolve(__dirname, '../.env');
    if (fs.existsSync(envPath)) {
      const lines = fs.readFileSync(envPath, 'utf8').split('\n');
      for (const line of lines) {
        const trimmed = line.trim();
        if (trimmed && !trimmed.startsWith('#')) {
          const idx = trimmed.indexOf('=');
          if (idx !== -1) {
            const key = trimmed.substring(0, idx).trim();
            const val = trimmed.substring(idx + 1).trim();
            if (!process.env[key]) process.env[key] = val;
          }
        }
      }
    }
  } catch (e) {
    // Ignore read error
  }
}

// 1. Supabase JS Client (for Supabase Storage, Auth, and SDK queries)
let supabaseClient = null;

function getSupabase() {
  if (!supabaseClient) {
    const supabaseUrl = process.env.SUPABASE_URL;
    const supabaseKey = process.env.SUPABASE_ANON_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY;
    if (supabaseUrl && supabaseKey) {
      supabaseClient = createClient(supabaseUrl, supabaseKey);
    }
  }
  return supabaseClient;
}

// 2. Supabase SQL Query Engine (Connection Pooler with SSL)
let pool = null;

function getDbPool() {
  if (!pool) {
    const rawConnectionString = process.env.SUPABASE_DB_URL || process.env.DATABASE_URL;

    if (!rawConnectionString) {
      throw new Error(
        'Missing Supabase Database URL! Please set SUPABASE_DB_URL or DATABASE_URL in your .env file or Vercel Environment Variables.'
      );
    }

    // Strip sslmode query parameter to prevent node pg-connection-string warning
    const cleanedUrl = rawConnectionString.replace(/[\?&]sslmode=[^&]*/g, '');

    let config = {};
    try {
      config = parse(cleanedUrl);
    } catch (e) {
      config = { connectionString: cleanedUrl };
    }

    // Supabase cloud requires SSL, but custom cert checking fails without rejectUnauthorized: false
    delete config.sslmode;
    config.ssl = { rejectUnauthorized: false };
    config.max = 10;
    config.idleTimeoutMillis = 30000;
    config.connectionTimeoutMillis = 10000;

    // Auto-translate IPv6 direct Supabase host to IPv4 connection pooler (prevents getaddrinfo ENOTFOUND on Vercel/Lambda)
    if (config.host && config.host.startsWith('db.') && config.host.endsWith('.supabase.co')) {
      const match = config.host.match(/^db\.([a-zA-Z0-9_-]+)\.supabase\.co$/);
      if (match) {
        const projectRef = match[1];
        config.host = 'aws-0-ap-northeast-1.pooler.supabase.com';
        if (config.user && !config.user.includes('.')) {
          config.user = config.user + '.' + projectRef;
        }
        config.port = config.port || 5432;
      }
    }

    pool = new Pool(config);
  }
  return pool;
}

async function query(text, params) {
  try {
    const p = getDbPool();
    const res = await p.query(text, params);
    return res;
  } catch (err) {
    console.error('Supabase query error:', err.message);
    throw err;
  }
}

function getAuthUser(req) {
  let userId = null;
  let userRole = null;
  let userName = null;

  if (req.headers && req.headers['x-user-id']) {
    const parsed = parseInt(req.headers['x-user-id']);
    if (!isNaN(parsed)) userId = parsed;
  }

  if (!userId && req.query && req.query.userId) {
    const parsed = parseInt(req.query.userId);
    if (!isNaN(parsed)) userId = parsed;
  }
  if (!userId && req.body && req.body.userId) {
    const parsed = parseInt(req.body.userId);
    if (!isNaN(parsed)) userId = parsed;
  }

  const cookieHeader = req.headers && (req.headers.cookie || req.headers.Cookie);
  if (cookieHeader) {
    const parts = cookieHeader.split(';').map(c => c.trim());
    for (const p of parts) {
      if (!userId && (p.startsWith('auth_session=') || p.startsWith('user_id='))) {
        const val = parseInt(p.split('=')[1]);
        if (!isNaN(val)) userId = val;
      }
      if (!userRole && p.startsWith('user_role=')) {
        userRole = decodeURIComponent(p.split('=')[1] || '');
      }
      if (!userName && p.startsWith('user_name=')) {
        userName = decodeURIComponent(p.split('=')[1] || '');
      }
    }
  }

  return {
    userId: isNaN(userId) ? null : userId,
    userRole: userRole || 'USER',
    userName: userName || 'User',
    isAdmin: (userRole || '').toUpperCase() === 'ADMIN'
  };
}

module.exports = {
  query,
  getDbPool,
  getSupabase,
  supabase: getSupabase(),
  getAuthUser
};
