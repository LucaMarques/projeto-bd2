import { pool } from '../server/db.js';
try {
  console.table((await pool.query("SELECT current_date, version(), to_regclass('public.usuario') AS tabela")).rows);
  console.table((await pool.query("SELECT table_name FROM information_schema.tables WHERE table_schema='public' ORDER BY table_name")).rows);
} finally { await pool.end(); }
