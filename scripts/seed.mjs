import { readFile } from 'node:fs/promises';
import { pool } from '../server/db.js';
const client = await pool.connect();
try {
  const { rows: [state] } = await client.query("SELECT to_regclass('public.usuario') AS existing");
  if (state.existing) {
    console.log('Banco já inicializado. Nenhum dado foi removido ou duplicado.');
    console.table((await client.query('SELECT (SELECT count(*) FROM usuario) usuarios, (SELECT count(*) FROM competicao) competicoes, (SELECT count(*) FROM habito) habitos')).rows);
  } else {
    await client.query('BEGIN');
    const files = ['01_tabelas.sql','02_inserts.sql', ...(process.argv.includes('--rich') ? ['10_carga_rica.sql'] : []), '04_indices.sql','05_views.sql','06_usuarios.sql','07_funcoes.sql','09_triggers.sql','08_procedures.sql'];
    for (const file of files) {
      let sql = await readFile(new URL('../sql/' + file, import.meta.url), 'utf8');
      // As duas chamadas de exemplo do arquivo 08 rodam depois da instalação.
      if (file === '08_procedures.sql') sql = sql.replace(/^CALL .+;\s*$/gm, '');
      await client.query(sql);
      console.log('Executado:', file);
    }
    await client.query('COMMIT');
    const example = await readFile(new URL('../sql/08_procedures.sql', import.meta.url), 'utf8');
    for (const call of example.match(/^CALL .+;\s*$/gm) || []) {
      try { await client.query(call); console.log('Demonstração:', call.trim()); }
      catch (e) { console.warn('Exemplo não executado (objetos instalados):', e.message); }
    }
    console.log(`Carga ${process.argv.includes('--rich') ? 'básica e rica' : 'básica'} concluída.`);
  }
} catch (e) {
  await client.query('ROLLBACK'); console.error(e.message); process.exitCode = 1;
} finally { client.release(); await pool.end(); }
