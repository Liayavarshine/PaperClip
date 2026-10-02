/**
 * Supabase Database Client for Vercel Serverless Functions
 * Supports both PostgreSQL connection pool and Supabase JS SDK.
 */

const { Pool } = require('pg');

let pool = null;

function getDbPool() {
  if (!pool) {
    const connectionString = process.env.SUPABASE_DB_URL || 
                             process.env.DATABASE_URL || 
                             'postgres://postgres:root@localhost:5432/ai_orchestrator_db';

    const isCloud = connectionString.includes('supabase.co') || connectionString.includes('pooler.supabase.com');

    pool = new Pool({
      connectionString,
      ssl: isCloud ? { rejectUnauthorized: false } : false,
      max: 10,
      idleTimeoutMillis: 30000,
      connectionTimeoutMillis: 5000,
    });
  }
  return pool;
}

async function query(text, params) {
  try {
    const p = getDbPool();
    const res = await p.query(text, params);
    return res;
  } catch (err) {
    console.error('Database query error:', err.message);
    throw err;
  }
}

module.exports = {
  query,
  getDbPool
};
