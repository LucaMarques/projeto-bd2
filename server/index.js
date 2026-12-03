import express from 'express';
import { randomBytes, timingSafeEqual } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { pool } from './db.js';
import { queries } from './catalog.js';

export const app = express();
app.disable('x-powered-by');
app.use(express.json({limit:'32kb'}));
app.use((req,res,next) => {
  res.setHeader('X-Content-Type-Options','nosniff');
  res.setHeader('Content-Security-Policy',"default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'");
  next();
});
const sessions = new Map();
const safeUser = `SELECT u.codigo_usuario,u.nome_usuario,u.email_usuario,EXISTS(SELECT 1 FROM competicao c WHERE c.codigo_usuario=u.codigo_usuario) AS lider FROM usuario u`;
app.get('/api/health', async (req,res) => { const {rows}=await pool.query('SELECT current_date AS today, current_database() AS database, version() AS version'); res.json(rows[0]); });
app.get('/api/users',async(req,res)=>res.json({rows:(await pool.query(safeUser+' ORDER BY nome_usuario')).rows}));
app.post('/api/session',async(req,res)=>{
  if(req.headers.origin && req.headers.origin!==`http://${req.headers.host}`) return res.status(403).json({error:'Origem não permitida.'});
  const user=(await pool.query(safeUser+' WHERE u.codigo_usuario=$1',[id(req.body.userId)])).rows[0];
  if(!user) return res.status(404).json({error:'Usuário não encontrado.'});
  const old=parseCookie(req); if(old) sessions.delete(old);
  const token=randomBytes(32).toString('hex'), csrf=randomBytes(24).toString('hex');
  for(const [key,value] of sessions) if(value.expires<Date.now()) sessions.delete(key);
  sessions.set(token,{user,csrf,expires:Date.now()+12*3600000});
  res.cookie('habitarena',token,{httpOnly:true,sameSite:'strict',maxAge:12*3600000,path:'/'});
  res.json({user,csrf});
});
function parseCookie(req) { return req.headers.cookie?.split(';').map(s=>s.trim()).find(s=>s.startsWith('habitarena='))?.slice(11); }
app.use('/api',(req,res,next)=>{
  const session=sessions.get(parseCookie(req));
  if(!session || session.expires<Date.now()) return res.status(401).json({error:'Selecione um usuário para iniciar a demonstração.'});
  req.session=session; req.user=session.user;
  if(!['GET','HEAD'].includes(req.method)) {
    const given=Buffer.from(req.headers['x-csrf-token']||''); const expected=Buffer.from(session.csrf);
    if(given.length!==expected.length || !timingSafeEqual(given,expected)) return res.status(403).json({error:'Sessão inválida. Entre novamente.'});
  }
  next();
});
app.get('/api/session',(req,res)=>res.json({user:req.user,csrf:req.session.csrf}));
app.delete('/api/session',(req,res)=>{sessions.delete(parseCookie(req));res.clearCookie('habitarena');res.json({ok:true});});
function id(value) { const n=Number(value); if(!Number.isSafeInteger(n)||n<=0) throw Object.assign(new Error('Código inválido.'),{status:400}); return n; }
function text(value,max) { if(typeof value!=='string'||!value.trim()||value.length>max) throw Object.assign(new Error(`Informe um texto de 1 a ${max} caracteres.`),{status:400}); return value.trim(); }
function integer(value) {const n=Number(value);if(!Number.isSafeInteger(n)||n<0)throw Object.assign(new Error('Informe um inteiro não negativo.'),{status:400});return n;}
function date(value){if(typeof value!=='string'||!/^\d{4}-\d{2}-\d{2}$/.test(value))throw Object.assign(new Error('Data inválida.'),{status:400});return value;}
async function leader(client,user,competition) { const {rowCount}=await client.query('SELECT 1 FROM competicao WHERE codigo_competicao=$1 AND codigo_usuario=$2',[id(competition),user.codigo_usuario]); if(!rowCount)throw Object.assign(new Error('Apenas o líder desta competição pode realizar esta operação.'),{status:403}); }
async function member(client,user,competition) { const {rowCount}=await client.query('SELECT 1 FROM competicao c LEFT JOIN participacao p ON p.codigo_competicao=c.codigo_competicao AND p.codigo_usuario=$2 WHERE c.codigo_competicao=$1 AND (c.codigo_usuario=$2 OR p.codigo_usuario IS NOT NULL)',[id(competition),user.codigo_usuario]); if(!rowCount)throw Object.assign(new Error('Você não participa desta competição.'),{status:403}); }
async function execute(req,res,sql,params,action) {
  const client=await pool.connect(), notices=[], start=performance.now();
  let routineError;
  const listen = notice => {
    notices.push(notice.message);
    if (notice.severity === 'NOTICE' && notice.code && notice.code !== '00000') {
      routineError = notice;
    }
  };
  client.on('notice',listen);
  try {
    await client.query('BEGIN');
    const result=await action(client);
    if (routineError) throw routineError;
    await client.query('COMMIT');
    res.json({rows:result.rows||[],effects:result.effects||{},sql,params,notices,durationMs:Math.round((performance.now()-start)*100)/100});
  } catch(e) { await client.query('ROLLBACK'); res.status(e.status||400).json({error:e.message,code:e.code,sql,params,notices}); }
  finally {client.removeListener('notice',listen);client.release();}
}
app.get('/api/overview',async(req,res)=>{
  const uid=req.user.codigo_usuario;
  const results=await Promise.all([
    pool.query('SELECT current_date AS today'),
    pool.query(`SELECT c.*,u.nome_usuario AS lider_nome,EXISTS(SELECT 1 FROM participacao p WHERE p.codigo_competicao=c.codigo_competicao AND p.codigo_usuario=$1) participante,EXISTS(SELECT 1 FROM participacao p WHERE p.codigo_competicao=c.codigo_competicao AND p.codigo_usuario=$1 AND p.status_de_participacao) ativo,(SELECT count(*)::integer FROM habito h WHERE h.codigo_competicao=c.codigo_competicao) habitos,(SELECT count(*)::integer FROM participacao p WHERE p.codigo_competicao=c.codigo_competicao AND p.status_de_participacao) participantes FROM competicao c JOIN usuario u ON u.codigo_usuario=c.codigo_usuario ORDER BY (CURRENT_DATE BETWEEN c.data_inicio AND c.data_fim) DESC,c.codigo_competicao`,[uid]),
    pool.query('SELECT * FROM desempenho_participanteV WHERE "Código do usuário"=$1',[uid]),
    pool.query('SELECT n.*,r.data_criacao,c.nome_competicao FROM recebimento r JOIN notificacao n USING(codigo_notificacao) JOIN competicao c USING(codigo_competicao) WHERE r.codigo_usuario=$1 ORDER BY n.codigo_notificacao DESC',[uid]),
    pool.query('SELECT cd.*,u.nome_usuario,c.nome_competicao,j.descricao_justificativa FROM controle_diario cd JOIN usuario u USING(codigo_usuario) JOIN competicao c USING(codigo_competicao) LEFT JOIN justificativa j USING(codigo_controle_diario) WHERE cd.codigo_usuario=$1 ORDER BY cd.data DESC,cd.codigo_controle_diario DESC',[uid]),
    pool.query('SELECT * FROM habito ORDER BY codigo_habito')
  ]);
  res.json({user:req.user,today:results[0].rows[0].today,competitions:results[1].rows,performance:results[2].rows,notifications:results[3].rows,activity:results[4].rows,habits:results[5].rows});
});
app.get('/api/competitions/:id',async(req,res)=>{
  const cid=id(req.params.id); await member(pool,req.user,cid);
  const r=await Promise.all([
    pool.query('SELECT * FROM competicao WHERE codigo_competicao=$1',[cid]),
    pool.query('SELECT h.*,l.nome_livro,l.horas_lidas,e.horas_exercitadas FROM habito h LEFT JOIN leitura l USING(codigo_habito) LEFT JOIN exercicio e USING(codigo_habito) WHERE codigo_competicao=$1 ORDER BY codigo_habito',[cid]),
    pool.query('SELECT p.*,u.nome_usuario FROM participacao p JOIN usuario u USING(codigo_usuario) WHERE codigo_competicao=$1 ORDER BY u.nome_usuario',[cid]),
    pool.query('SELECT cd.*,u.nome_usuario FROM controle_diario cd JOIN usuario u USING(codigo_usuario) WHERE codigo_competicao=$1 ORDER BY data DESC',[cid]),
    pool.query('SELECT * FROM desempenho_participanteV WHERE "Código da competição"=$1 ORDER BY "Pontuação final" DESC,"Código do usuário"',[cid])
  ]);res.json({competition:r[0].rows[0],habits:r[1].rows,participants:r[2].rows,controls:r[3].rows,ranking:r[4].rows});
});
app.get('/api/catalog',async(req,res)=>{
  const {rows}=await pool.query(`SELECT viewname AS name,'view' AS type,definition FROM pg_views WHERE schemaname='public' UNION ALL SELECT p.proname,CASE p.prokind WHEN 'p' THEN 'procedure' ELSE 'function' END,pg_get_functiondef(p.oid) FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public' AND p.prokind IN ('f','p') UNION ALL SELECT t.tgname,'trigger',pg_get_triggerdef(t.oid) FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace WHERE NOT t.tgisinternal AND n.nspname='public' ORDER BY type,name`);
  res.json({queries,objects:rows});
});
app.post('/api/query',async(req,res)=>{
  const entry=queries.find(q=>q.id===req.body.id);if(!entry)return res.status(400).json({error:'Consulta não permitida.'});
  const params=entry.kind==='function'?[id(req.body.userId||req.user.codigo_usuario),id(req.body.competitionId)]:[];
  await execute(req,res,entry.sql,params,async c=>{
    await c.query('SET TRANSACTION READ ONLY');
    if(params.length){await member(c,req.user,params[1]);if(params[0]!==req.user.codigo_usuario)await leader(c,req.user,params[1]);}
    return c.query(entry.sql,params);
  });
});
app.post('/api/daily',async(req,res)=>{
  const b=req.body, params=[req.user.codigo_usuario,id(b.competitionId),date(b.date),text(b.description,100),b.habits,b.image?text(b.image,255):null];
  if(!Array.isArray(b.habits)||b.habits.length>200||b.habits.some(v=>!Number.isSafeInteger(v)||v<1))return res.status(400).json({error:'Selecione uma lista válida de hábitos.'});
  const sql='CALL registrar_controle_diario($1::integer,$2::integer,$3::date,$4::text,$5::integer[],$6::text)';
  await execute(req,res,sql,params,async c=>{
    // Serialize same-competition writes so evidence belongs to this transaction.
    await c.query('SELECT pg_advisory_xact_lock($1)',[params[1]]);
    const before=(await c.query('SELECT COALESCE(max(codigo_notificacao),0) id FROM notificacao')).rows[0].id;
    await c.query(sql,params);
    const rows=(await c.query('SELECT * FROM controle_diario WHERE codigo_usuario=$1 AND codigo_competicao=$2 AND data=$3',[params[0],params[1],params[2]])).rows;
    const notifications=(await c.query('SELECT * FROM notificacao WHERE codigo_notificacao>$1 AND codigo_competicao=$2 ORDER BY codigo_notificacao',[before,params[1]])).rows;
    const recipients=(await c.query('SELECT r.codigo_notificacao,u.codigo_usuario,u.nome_usuario FROM recebimento r JOIN usuario u USING(codigo_usuario) WHERE r.codigo_notificacao=ANY($1::integer[])',[notifications.map(n=>n.codigo_notificacao)])).rows;
    return {rows,effects:{notifications,recipients}};
  });
});
app.post('/api/competitions',async(req,res)=>{
  const b=req.body, params=[text(b.name,50),integer(b.retroactive),date(b.start),date(b.end),integer(b.penalty),req.user.codigo_usuario];
  const sql='INSERT INTO competicao(nome_competicao,limite_registro_retroativo,data_inicio,data_fim,regras_penalidade,codigo_usuario) VALUES($1,$2,$3,$4,$5,$6) RETURNING *';
  await execute(req,res,sql,params,async c=>{
    const result=await c.query(sql,params);
    await c.query('INSERT INTO participacao VALUES($1,$2,TRUE,GREATEST(CURRENT_DATE,$3::date))',[req.user.codigo_usuario,result.rows[0].codigo_competicao,b.start]);
    // A participant becomes a leader by owning a competition; no separate SQL role is invented.
    req.session.user={...req.user,lider:true};return result;
  });
});
app.post('/api/habits',async(req,res)=>{
  const b=req.body, params=[text(b.name,50),text(b.description,100),id(b.competitionId)];
  const sql='INSERT INTO habito(nome_habito,descricao_habito,codigo_competicao) VALUES($1,$2,$3) RETURNING *';
  await execute(req,res,sql,params,async c=>{await leader(c,req.user,params[2]);return c.query(sql,params);});
});
app.patch('/api/habits/:id',async(req,res)=>{
  const params=[text(req.body.name,50),text(req.body.description,100),id(req.params.id)],sql='UPDATE habito SET nome_habito=$1,descricao_habito=$2 WHERE codigo_habito=$3 RETURNING *';
  await execute(req,res,sql,params,async c=>{
    const habit=(await c.query('SELECT * FROM habito WHERE codigo_habito=$1 FOR UPDATE',[params[2]])).rows[0];
    if(!habit)throw Object.assign(new Error('Hábito não encontrado.'),{status:404});
    await leader(c,req.user,habit.codigo_competicao);
    const before=(await c.query('SELECT COALESCE(max(codigo_log),0) id FROM log_habito')).rows[0].id;
    const result=await c.query(sql,params);
    return {...result,effects:{audit:(await c.query('SELECT * FROM log_habito WHERE codigo_habito=$1 AND codigo_log>$2',[params[2],before])).rows}};
  });
});
app.post('/api/participants',async(req,res)=>{
  const b=req.body,params=[id(b.userId),id(b.competitionId),b.active];if(typeof b.active!=='boolean')return res.status(400).json({error:'Informe o status da participação.'});
  const sql='INSERT INTO participacao(codigo_usuario,codigo_competicao,status_de_participacao,data_entrada) VALUES($1,$2,$3,CURRENT_DATE) ON CONFLICT(codigo_usuario,codigo_competicao) DO UPDATE SET status_de_participacao=EXCLUDED.status_de_participacao RETURNING *';
  await execute(req,res,sql,params,async c=>{await leader(c,req.user,params[1]);return c.query(sql,params);});
});
app.post('/api/readings',async(req,res)=>{
  const b=req.body,params=[id(b.habitId),text(b.book,50),Number(b.hours)];if(!Number.isFinite(params[2]))return res.status(400).json({error:'Horas inválidas.'});
  const sql='INSERT INTO leituraV ("Código hábito","Nome do livro","Horas lidas") VALUES($1,$2,$3)';
  await execute(req,res,sql,params,async c=>{
    const h=(await c.query('SELECT codigo_competicao FROM habito WHERE codigo_habito=$1',[params[0]])).rows[0];
    if(!h)throw new Error('Hábito inexistente.');await leader(c,req.user,h.codigo_competicao);
    await c.query('SET LOCAL ROLE coordenador_competicao');await c.query(sql,params);await c.query('RESET ROLE');
    return c.query('SELECT * FROM leituraV WHERE "Código hábito"=$1',[params[0]]);
  });
});
app.post('/api/notify',async(req,res)=>{
  const b=req.body,params=[text(b.description,100),id(b.competitionId),id(b.userId)],sql='CALL enviar_notificacao($1::varchar,$2::integer,$3::integer)';
  await execute(req,res,sql,params,async c=>{
    await leader(c,req.user,params[1]);await c.query('SELECT pg_advisory_xact_lock($1)',[params[1]]);
    const before=(await c.query('SELECT COALESCE(max(codigo_notificacao),0) id FROM notificacao')).rows[0].id;
    await c.query(sql,params);
    return c.query('SELECT n.* FROM notificacao n JOIN recebimento r USING(codigo_notificacao) WHERE n.codigo_notificacao>$1 AND n.codigo_competicao=$2 AND r.codigo_usuario=$3',[before,params[1],params[2]]);
  });
});
app.post('/api/justifications',async(req,res)=>{
  const params=[text(req.body.description,100),id(req.body.controlId)],sql='INSERT INTO justificativa(descricao_justificativa,codigo_controle_diario) VALUES($1,$2) RETURNING *';
  await execute(req,res,sql,params,async c=>{
    if(!(await c.query('SELECT 1 FROM controle_diario WHERE codigo_controle_diario=$1 AND codigo_usuario=$2',[params[1],req.user.codigo_usuario])).rowCount)throw Object.assign(new Error('Você só pode justificar seus próprios registros.'),{status:403});
    return c.query(sql,params);
  });
});
app.get('/api/audit',async(req,res)=>res.json({rows:(await pool.query('SELECT l.* FROM log_habito l WHERE EXISTS(SELECT 1 FROM competicao c WHERE c.codigo_usuario=$1 AND c.codigo_competicao IN (l.competicao_antiga,l.competicao_nova)) ORDER BY codigo_log DESC',[req.user.codigo_usuario])).rows}));
app.use('/api',(req,res)=>res.status(404).json({error:'Operação não encontrada.'}));
app.use(express.static(fileURLToPath(new URL('../public',import.meta.url))));
app.use((err,req,res,next)=>{console.error(err.message);res.status(err.status||500).json({error:err.status?err.message:'Não foi possível consultar o banco. Verifique a conexão e a carga.',code:err.code});});
if(process.env.NODE_ENV!=='test'){
  const port=Number(process.env.PORT||3000);
  app.listen(port,'127.0.0.1',()=>console.log(`HabitArena: http://127.0.0.1:${port}`));
}
