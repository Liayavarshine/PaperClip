/**
 * Local Development Server for Paperclip AI Orchestrator
 * Serves static frontend from /public and executes serverless API handlers from /api.
 * Allows running the complete application locally with: node server.js
 */

const http = require('http');
const fs = require('fs');
const path = require('path');
const url = require('url');

const PORT = process.env.PORT || 3000;
const PUBLIC_DIR = path.join(__dirname, 'public');

// MIME types for static assets
const MIME_TYPES = {
  '.html': 'text/html; charset=UTF-8',
  '.css': 'text/css; charset=UTF-8',
  '.js': 'application/javascript; charset=UTF-8',
  '.json': 'application/json; charset=UTF-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.xml': 'application/xml; charset=UTF-8'
};

// Route rewrites matching vercel.json
const REWRITES = {
  '/api/xml/agents': './api/agents.js',
  '/api/xml/tasks': './api/tasks.js',
  '/api/ajax/run-agent': './api/run-agent.js',
  '/api/register': './api/login.js',
  '/api/logout': './api/login.js',
};

const server = http.createServer(async (req, res) => {
  const parsedUrl = url.parse(req.url, true);
  let pathname = parsedUrl.pathname;

  // Enable CORS for local testing
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PATCH, PUT, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization, Accept');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  // 1. API Route Handling (/api/*)
  if (pathname.startsWith('/api/')) {
    let handlerPath = REWRITES[pathname];
    if (!handlerPath) {
      const apiFile = pathname.replace('/api/', '');
      handlerPath = path.join(__dirname, 'api', `${apiFile}.js`);
    } else {
      handlerPath = path.join(__dirname, handlerPath);
    }

    if (fs.existsSync(handlerPath)) {
      try {
        // Collect request body
        let body = '';
        for await (const chunk of req) {
          body += chunk;
        }

        let parsedBody = {};
        if (body) {
          try {
            parsedBody = JSON.parse(body);
          } catch (e) {
            parsedBody = body;
          }
        }

        // Attach express-like helpers for serverless handlers
        req.query = parsedUrl.query || {};
        req.body = parsedBody;

        res.status = function (statusCode) {
          this.statusCode = statusCode;
          return this;
        };

        res.json = function (data) {
          this.setHeader('Content-Type', 'application/json; charset=UTF-8');
          this.end(JSON.stringify(data));
        };

        res.send = function (data) {
          this.end(data);
        };

        // Load handler and execute
        const handler = require(handlerPath);
        await handler(req, res);
        return;
      } catch (err) {
        console.error(`API Error on ${pathname}:`, err);
        res.writeHead(500, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: err.message || 'Internal Server Error' }));
        return;
      }
    } else {
      res.writeHead(404, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: `API route ${pathname} not found` }));
      return;
    }
  }

  // 2. Static File Handling (/public/*)
  if (pathname === '/' || pathname === '') {
    pathname = '/dashboard.html';
  }

  let filePath = path.join(PUBLIC_DIR, pathname);

  // If path doesn't have an extension, try appending .html
  if (!path.extname(filePath)) {
    if (fs.existsSync(filePath + '.html')) {
      filePath += '.html';
    }
  }

  // Serve static file if exists
  if (fs.existsSync(filePath) && fs.statSync(filePath).isFile()) {
    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';
    res.writeHead(200, { 'Content-Type': contentType });
    fs.createReadStream(filePath).pipe(res);
    return;
  }

  // Fallback 404 for static files
  res.writeHead(404, { 'Content-Type': 'text/html; charset=UTF-8' });
  res.end(`<h3>404 Not Found</h3><p>The requested file <code>${pathname}</code> was not found.</p>`);
});

server.listen(PORT, () => {
  console.log('================================================================');
  console.log(`🚀 Paperclip AI Server running at: http://localhost:${PORT}`);
  console.log(`📊 Dashboard:   http://localhost:${PORT}/dashboard.html`);
  console.log(`🤖 AI Agents:   http://localhost:${PORT}/agents.html`);
  console.log(`🎯 Projects:    http://localhost:${PORT}/projects.html`);
  console.log(`📋 Task Board:  http://localhost:${PORT}/tasks.html`);
  console.log(`🛡️ Approvals:   http://localhost:${PORT}/approvals.html`);
  console.log(`📡 XML Hub:     http://localhost:${PORT}/xml-center.html`);
  console.log('================================================================');
});
