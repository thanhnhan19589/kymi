const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 3000;
const INDEX_PATH = path.join(__dirname, 'index.html');
const SCHEMA_PATH = path.join(__dirname, 'schema.sql');
const DATA_DIR = path.join(__dirname, 'data');
const LOCAL_DB_PATH = path.join(DATA_DIR, 'kymi_db.json');

let pgPool = null;

async function initDatabase() {
  if (process.env.DATABASE_URL) {
    try {
      const { Pool } = require('pg');
      pgPool = new Pool({
        connectionString: process.env.DATABASE_URL,
        ssl: process.env.DATABASE_URL.includes('localhost') ? false : { rejectUnauthorized: false }
      });
      const schemaSql = fs.readFileSync(SCHEMA_PATH, 'utf8');
      await pgPool.query(schemaSql);
      console.log('[DB] Đã kết nối PostgreSQL thành công và khởi tạo schema 12 bảng.');
      return;
    } catch (err) {
      console.error('[DB] Lỗi kết nối PostgreSQL, chuyển sang lưu trữ File DB cục bộ:', err.message);
      pgPool = null;
    }
  }
  if (!fs.existsSync(DATA_DIR)) fs.mkdirSync(DATA_DIR, { recursive: true });
  console.log('[DB] Đang chạy chế độ File Database cục bộ tại:', LOCAL_DB_PATH);
}

async function readAppState() {
  if (pgPool) {
    const res = await pgPool.query('SELECT state_json FROM kymi_app_state WHERE id = 1');
    if (res.rows.length > 0) {
      return JSON.parse(res.rows[0].state_json);
    }
    return null;
  }
  if (fs.existsSync(LOCAL_DB_PATH)) {
    const raw = fs.readFileSync(LOCAL_DB_PATH, 'utf8');
    return JSON.parse(raw);
  }
  return null;
}

async function saveAppState(stateObj) {
  const serialized = JSON.stringify(stateObj);
  if (pgPool) {
    await pgPool.query(
      `INSERT INTO kymi_app_state (id, state_json, updated_at)
       VALUES (1, $1, CURRENT_TIMESTAMP)
       ON CONFLICT (id) DO UPDATE SET state_json = EXCLUDED.state_json, updated_at = CURRENT_TIMESTAMP`,
      [serialized]
    );
    return;
  }
  if (!fs.existsSync(DATA_DIR)) fs.mkdirSync(DATA_DIR, { recursive: true });
  fs.writeFileSync(LOCAL_DB_PATH, serialized, 'utf8');
}

function sendJson(res, statusCode, payload) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*'
  });
  res.end(JSON.stringify(payload));
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type'
    });
    return res.end();
  }

  if (req.url === '/api/health' && req.method === 'GET') {
    return sendJson(res, 200, { ok: true, database: pgPool ? 'postgresql' : 'local_json_db' });
  }

  if (req.url === '/api/state' && req.method === 'GET') {
    try {
      const state = await readAppState();
      return sendJson(res, 200, { ok: true, state });
    } catch (err) {
      return sendJson(res, 500, { ok: false, error: err.message });
    }
  }

  if (req.url === '/api/state' && req.method === 'POST') {
    let body = '';
    req.on('data', chunk => {
      body += chunk;
      if (body.length > 15 * 1024 * 1024) req.destroy();
    });
    req.on('end', async () => {
      try {
        const parsed = JSON.parse(body);
        await saveAppState(parsed);
        return sendJson(res, 200, { ok: true });
      } catch (err) {
        return sendJson(res, 400, { ok: false, error: err.message });
      }
    });
    return;
  }

  fs.readFile(INDEX_PATH, (err, data) => {
    if (err) {
      res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' });
      return res.end('Lỗi đọc file index.html');
    }
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(data);
  });
});

initDatabase().then(() => {
  server.listen(PORT, '0.0.0.0', () => {
    console.log(`KYMI Hotel Server + Database running on port ${PORT}`);
  });
});
