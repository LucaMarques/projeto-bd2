import { test, after } from 'node:test';
import assert from 'node:assert/strict';
import { pool } from '../server/db.js';
import { queries } from '../server/catalog.js';
after(async()=>pool.end());
async function rollback(fn) {const c=await pool.connect();try{await c.query('BEGIN');await fn(c);}finally{await c.query('ROLLBACK');c.release();}}
async function fixture(c) {
  const uid=(await c.query("INSERT INTO usuario(nome_usuario,email_usuario,senha_usuario) VALUES('Teste HabitArena',$1,'demo') RETURNING codigo_usuario",['teste-'+Date.now()+'-'+Math.random()+'@local.test'])).rows[0].codigo_usuario;
  const cid=(await c.query("INSERT INTO competicao(nome_competicao,limite_registro_retroativo,data_inicio,data_fim,regras_penalidade,codigo_usuario) VALUES('Teste rollback',2,CURRENT_DATE-5,CURRENT_DATE+5,1,$1) RETURNING codigo_competicao",[uid])).rows[0].codigo_competicao;
  await c.query('INSERT INTO participacao VALUES($1,$2,TRUE,CURRENT_DATE-5)',[uid,cid]);
  const hid=(await c.query("INSERT INTO habito(nome_habito,descricao_habito,codigo_competicao) VALUES('Hábito teste','Descrição teste',$1) RETURNING codigo_habito",[cid])).rows[0].codigo_habito;
  return {uid,cid,hid};
}
test('procedure registra, funções calculam, trigger notifica e auditoria guarda antes/depois',()=>rollback(async c=>{
  const {uid,cid,hid}=await fixture(c);
  await c.query("CALL registrar_controle_diario($1::integer,$2::integer,CURRENT_DATE,'Teste integração',ARRAY[$3::integer])",[uid,cid,hid]);
  const row=(await c.query('SELECT * FROM controle_diario WHERE codigo_usuario=$1',[uid])).rows[0];
  assert.equal(row.status,true);assert.equal(row.pontos_participante,10);
  const recipients=(await c.query('SELECT r.* FROM recebimento r JOIN notificacao n USING(codigo_notificacao) WHERE n.codigo_competicao=$1',[cid])).rows;
  assert.equal(recipients.length,1);assert.equal(recipients[0].codigo_usuario,uid);
  const f=(await c.query('SELECT calcular_pontuacao_competicao($1,$2) p,calcular_pontos_perdidos_competicao($1,$2) l,calcular_percentual_cumprimento($1,$2) c',[uid,cid])).rows[0];
  assert.equal(f.p,10);assert.equal(Number(f.l),0);assert.equal(Number(f.c),100);
  await c.query("UPDATE habito SET nome_habito='Novo nome' WHERE codigo_habito=$1",[hid]);
  const log=(await c.query('SELECT * FROM log_habito WHERE codigo_habito=$1',[hid])).rows[0];
  assert.equal(log.nome_antigo,'Hábito teste');assert.equal(log.nome_novo,'Novo nome');
}));
test('trigger rejeita data futura e nenhuma gravação parcial sobrevive',()=>rollback(async c=>{
  const {uid,cid,hid}=await fixture(c);
  const notices = [];
  const capture = notice => notices.push(notice);
  c.on('notice', capture);
  try {
    await c.query("CALL registrar_controle_diario($1::integer,$2::integer,CURRENT_DATE+1,'Data futura',ARRAY[$3::integer])",[uid,cid,hid]);
  } finally {
    c.removeListener('notice', capture);
  }
  assert.ok(notices.some(n => n.code === 'P0001' && /futura/.test(n.message)));
  assert.equal((await c.query('SELECT * FROM controle_diario WHERE codigo_usuario=$1',[uid])).rowCount,0);
  assert.equal((await c.query('SELECT * FROM notificacao WHERE codigo_competicao=$1',[cid])).rowCount,0);
}));
test('view de leitura aceita INSERT pela role e rejeita horas zero pelo CHECK OPTION',()=>rollback(async c=>{
  const {hid}=await fixture(c);
  await c.query('SAVEPOINT invalid');await c.query('SET LOCAL ROLE coordenador_competicao');
  await assert.rejects(c.query('INSERT INTO leituraV VALUES($1,$2,0)',[hid,'Livro teste']),/check option/i);
  await c.query('ROLLBACK TO SAVEPOINT invalid');await c.query('SET LOCAL ROLE coordenador_competicao');
  await c.query('INSERT INTO leituraV VALUES($1,$2,1)',[hid,'Livro teste']);await c.query('RESET ROLE');
  assert.equal((await c.query('SELECT * FROM leitura WHERE codigo_habito=$1',[hid])).rowCount,1);
}));
test('todas as consultas do catálogo executam no banco real',()=>rollback(async c=>{
  for(const q of queries) {
    const result=await c.query(q.sql,q.kind==='function'?[5,5]:[]);
    assert.ok(Array.isArray(result.rows),q.id);
  }
}));
