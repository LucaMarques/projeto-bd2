import pg from 'pg';
pg.types.setTypeParser(1082, value => value);
export const pool = new pg.Pool({
  host: process.env.PGHOST || '127.0.0.1', port: Number(process.env.PGPORT || 5432),
  database: process.env.PGDATABASE || 'habitos', user: process.env.PGUSER || 'habitos',
  password: process.env.PGPASSWORD || 'habitos_local', max: 10,
  connectionTimeoutMillis: 5000, options: '-c timezone=America/Sao_Paulo -c statement_timeout=10000'
});
