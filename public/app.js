'use strict';

const $ = (selector, root = document) => root.querySelector(selector);
const app = $('#app');
const dialog = $('#evidence');
const state = { user: null, csrf: '', users: [], overview: null, detail: null, catalog: null, audit: null, selected: '', route: 'overview', result: null, queryId: '', busy: false, epoch: 0, error: null };
const routes = [['overview', 'Visão geral'], ['competitions', 'Competições'], ['daily', 'Registrar dia'], ['ranking', 'Ranking'], ['notifications', 'Notificações'], ['sql', 'Laboratório SQL'], ['management', 'Gestão'], ['audit', 'Auditoria'], ['history', 'Histórico']];
const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const json = value => JSON.stringify(value ?? null, null, 2);
const same = (a, b) => a != null && b != null && String(a) === String(b);
const list = value => Array.isArray(value) ? value : [];
const dateOnly = value => String(value ?? '').slice(0, 10);
const date = value => { const d = dateOnly(value); return /^\d{4}-\d{2}-\d{2}$/.test(d) ? d.split('-').reverse().join('/') : '—'; };
const number = value => value == null || value === '' || !Number.isFinite(Number(value)) ? '—' : Number(value).toLocaleString('pt-BR', { maximumFractionDigits: 2 });
const empty = message => `<div class="empty">${esc(message)}</div>`;
const logo = () => `<span class="brand"><svg viewBox="0 0 86 50" fill="currentColor" aria-hidden="true"><path d="M2 9h6v32H2zm9 6h8v20h-8zm11 7h19v6H22zm22-7h8v20h-8zm11-6h6v32h-6z"/><path d="m62 41 8-32h6l8 32h-7l-1.5-7h-5L69 41zm9.5-13h2.5L73 21z"/></svg><span>HABITARENA<small>DISCIPLINA EM MOVIMENTO</small></span></span>`;
const competition = () => list(state.overview?.competitions).find(c => same(c.codigo_competicao, state.selected));
const leader = (c = competition()) => Boolean(c && same(c.codigo_usuario, state.user?.codigo_usuario));
const owned = () => list(state.overview?.competitions).filter(c => leader(c));
const habits = () => state.detail ? list(state.detail.habits) : list(state.overview?.habits).filter(h => same(h.codigo_competicao, state.selected));
const performance = () => list(state.overview?.performance).find(p => same(p['Código do usuário'], state.user?.codigo_usuario) && same(p['Código da competição'], state.selected));
const currentControls = () => state.detail ? list(state.detail.controls) : list(state.overview?.activity).filter(c => same(c.codigo_competicao, state.selected));
const safeUrl = value => { try { const u = new URL(value); return ['http:', 'https:'].includes(u.protocol) ? esc(u.href) : ''; } catch { return ''; } };

class ApiError extends Error { constructor(data, status) { super(data.error || `A API retornou HTTP ${status}.`); this.data = data; this.status = status; } }
async function api(path, { method = 'GET', body } = {}) {
  try {
    const response = await fetch(path, { method, credentials: 'same-origin', headers: { Accept: 'application/json', ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}), ...(method !== 'GET' ? { 'x-csrf-token': state.csrf } : {}) }, ...(body !== undefined ? { body: JSON.stringify(body) } : {}) });
    const raw = await response.text();
    let data;
    try { data = raw ? JSON.parse(raw) : {}; } catch { throw new ApiError({ error: `Resposta inválida da API (HTTP ${response.status}). Esperado JSON.` }, response.status); }
    if (!response.ok) throw new ApiError(data, response.status);
    return data;
  } catch (error) {
    if (error instanceof ApiError) throw error;
    throw new ApiError({ error: `Não foi possível conectar à API: ${error.message}` }, 0);
  }
}
function table(rows) {
  if (!list(rows).length) return empty('Nenhum registro retornado.');
  const keys = [...new Set(rows.flatMap(row => Object.keys(row)))];
  const cell = value => typeof value === 'boolean' ? (value ? 'Sim' : 'Não') : value == null ? '—' : typeof value === 'object' ? json(value) : String(value);
  return `<div class="table-wrap" tabindex="0" role="region" aria-label="Tabela de resultados"><table><thead><tr>${keys.map(k => `<th scope="col">${esc(k)}</th>`).join('')}</tr></thead><tbody>${rows.map(row => `<tr>${keys.map(k => `<td>${esc(cell(row[k]))}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`;
}
function errorMarkup(error) { return `<div class="error" role="alert"><h2>Não foi possível concluir</h2><p>${esc(error.message)}</p>${error.data?.code ? `<p>Código: ${esc(error.data.code)}</p>` : ''}${error.data?.sql ? `<pre>${esc(error.data.sql)}</pre>` : ''}${error.data?.params ? `<pre>${esc(json(error.data.params))}</pre>` : ''}</div>`; }
function showDialog(title, body) { dialog.innerHTML = `<div class="dialog-head"><h2 id="evidence-title">${esc(title)}</h2><button class="secondary small" data-action="close-dialog" aria-label="Fechar painel">Fechar ×</button></div><div class="dialog-body">${body}</div>`; if (!dialog.open) dialog.showModal(); }
function showError(error) { showDialog('Resposta da API', errorMarkup(error)); }
function evidence(data) {
  const notices = list(data.notices);
  return `<div class="toolbar"><span class="pill">${list(data.rows).length} registro(s)</span>${data.durationMs != null ? `<span class="pill">${esc(number(data.durationMs))} ms</span>` : ''}</div><h3>SQL executado</h3><pre>${esc(data.sql || 'SQL não informado pela API.')}</pre><h3>Parâmetros</h3><pre>${esc(json(data.params))}</pre>${table(data.rows)}<h3 class="section-space">Notices</h3>${notices.length ? `<pre>${esc(notices.map(n => typeof n === 'string' ? n : json(n)).join('\n'))}</pre>` : '<p class="help">Nenhum notice retornado.</p>'}${data.effects ? `<h3 class="section-space">Efeitos da operação</h3>${Object.entries(data.effects).map(([key, value]) => `<details open><summary>${esc(({ notifications: 'Notificações geradas', recipients: 'Destinatários', audit: 'Auditoria de hábitos' })[key] || key)}</summary>${Array.isArray(value) ? table(value) : `<pre>${esc(json(value))}</pre>`}</details>`).join('')}` : ''}`;
}
function announce(message) { $('#announcer').textContent = message; }
function userOptions(selected = '') { return state.users.map(u => `<option value="${esc(u.codigo_usuario)}" ${same(selected, u.codigo_usuario) ? 'selected' : ''}>${esc(u.nome_usuario)} · ${esc(u.email_usuario)}</option>`).join(''); }
function field(name, title, type = 'text', attrs = '') { return `<div><label for="${name}">${title}</label><input id="${name}" name="${name}" type="${type}" ${attrs}></div>`; }
function area(name, title, attrs = '') { return `<div><label for="${name}">${title}</label><textarea id="${name}" name="${name}" ${attrs}></textarea></div>`; }
function picker() { return `<div class="competition-picker"><label for="competition-select">Sua arena</label><select id="competition-select" ${state.busy ? 'disabled' : ''}><option value="">Selecione uma competição</option>${list(state.overview?.competitions).filter(c => c.participante || leader(c)).map(c => `<option value="${esc(c.codigo_competicao)}" ${same(c.codigo_competicao, state.selected) ? 'selected' : ''}>${esc(c.nome_competicao)}${leader(c) ? ' · Líder' : ''}</option>`).join('')}</select></div>`; }
function login() {
  app.innerHTML = `<div class="login"><section class="login-art">${logo()}<h1>PEQUENOS<br>HÁBITOS.<br>GRANDES<br>VITÓRIAS.</h1><p>01 / CONSISTÊNCIA É O SEU MELHOR TREINO.</p></section><main id="main" class="login-content"><div class="login-box"><span class="eyebrow">Bem-vindo à arena</span><h2>Seu próximo passo<br>começa aqui.</h2><p class="muted">Acompanhe hábitos, registre sua evolução e cresça com o seu grupo.</p><div class="notice"><strong>Ambiente de demonstração.</strong> Selecione um perfil sem senha. A liderança depende de quem criou cada competição.</div>${state.error ? errorMarkup(state.error) : ''}<form data-form="session"><div><label for="userId">Perfil de usuário · demo</label><select name="userId" id="userId" required ${!state.users.length ? 'disabled' : ''}><option value="">Escolha seu perfil</option>${userOptions()}</select></div><button ${!state.users.length || state.busy ? 'disabled' : ''}>${state.busy ? 'Entrando…' : 'Entrar na arena'}</button></form><button class="text-button section-space" data-action="retry">Recarregar conexão</button></div></main></div>`;
}
function render() {
  if (!state.user) return login();
  const title = routes.find(([key]) => key === state.route)?.[1] || 'Visão geral';
  app.innerHTML = `<div class="layout"><aside class="sidebar">${logo()}<button class="menu-button secondary" data-action="menu" aria-expanded="false" aria-controls="navigation">Menu</button><div class="nav-label">Seu espaço de evolução</div><nav class="nav" id="navigation" aria-label="Navegação principal">${routes.map(([key, label], i) => `<a href="#${key}" ${key === state.route ? 'class="active" aria-current="page"' : ''}><span>${String(i + 1).padStart(2, '0')}</span>${label}</a>`).join('')}</nav><div class="sidebar-foot"><div class="edition">HÁBITO. FOCO. REPETIÇÃO.</div><div class="profile"><span class="avatar">${esc(state.user.nome_usuario?.slice(0, 2).toUpperCase())}</span><div><strong>${esc(state.user.nome_usuario)}</strong><small>${leader() ? 'Líder desta competição' : 'Participante · demo'}</small></div></div><button class="text-button" data-action="switch">Trocar perfil demo</button></div></aside><div class="workspace"><header class="topbar"><span class="eyebrow">Sua constância faz a diferença.</span><div class="top-actions"><span class="date-label">${date(state.overview?.today)}</span><span class="demo-tag">Modo demo</span><button class="secondary small" data-action="refresh" ${state.busy ? 'disabled' : ''}>Atualizar ↻</button><button class="text-button small" data-action="switch" aria-label="Trocar perfil demo">${esc(state.user.nome_usuario)}</button></div></header><main id="main" class="content" aria-busy="${state.busy}"><div class="page-heading"><div><span class="eyebrow">HABITARENA / ${String(routes.findIndex(([k]) => k === state.route) + 1).padStart(2, '0')}</span><h1>${esc(title)}<span aria-hidden="true">.</span></h1><p class="muted">${esc(subtitle())}</p></div>${picker()}</div>${state.error ? `${errorMarkup(state.error)}<button class="secondary small" data-action="refresh">Tentar novamente</button>` : ''}${state.busy ? '<div class="notice" role="status">Carregando dados da arena…</div>' : ''}${state.overview ? page() : empty('Aguardando dados da API. Use Atualizar para tentar novamente.')}<footer class="footer"><span>HabitArena © ${new Date().getFullYear()} · Disciplina em movimento</span><span>Um dia de cada vez. Um hábito de cada vez.</span></footer></main></div></div>`;
}
function subtitle() { return ({ overview: `Vamos manter o ritmo, ${state.user.nome_usuario?.split(' ')[0] || 'atleta'}.`, competitions: 'Encontre seu grupo. Construa sua consistência.', daily: 'Cada registro conta uma parte da sua evolução.', ranking: 'Consistência que aparece no placar.', notifications: 'O que está acontecendo na sua arena.', sql: 'Do hábito ao dado. Explore o banco por dentro.', management: 'Organize a próxima conquista do seu grupo.', audit: 'Transparência em cada alteração dos seus grupos.', history: 'Seu caminho, registro por registro.' })[state.route]; }
function panel(title, body, extra = '') { return `<section class="panel"><div class="panel-head"><h2>${title}</h2>${extra}</div>${body}</section>`; }
function page() {
  if (state.route === 'competitions') return competitionsPage();
  if (state.route === 'notifications') return notificationsPage();
  if (state.route === 'audit') return `<div class="notice">A API retorna apenas os logs das competições que você lidera.</div>${panel('Registro de alterações', state.audit ? table(state.audit.rows) : empty('Carregue os registros de auditoria.'))}`;
  if (state.route === 'sql') return sqlPage();
  if (state.route === 'management') return managementPage();
  if (!competition()) return empty('Selecione uma competição para continuar. Você também pode explorar Competições e o Laboratório SQL.');
  if (state.route === 'daily') return dailyPage();
  if (state.route === 'ranking') return rankingPage();
  if (state.route === 'history') return historyPage();
  return overviewPage();
}
function rankingRows(limit) {
  const rows = list(state.detail?.ranking).slice().sort((a, b) => Number(b['Pontuação final'] || 0) - Number(a['Pontuação final'] || 0));
  return (limit ? rows.slice(0, limit) : rows).map((r, i) => `<div class="row"><span class="rank">${String(i + 1).padStart(2, '0')}</span><div class="grow"><strong>${esc(r['Nome do participante'] || r.nome_usuario)}</strong><p>${number(r['Hábitos realizados'] ?? r['Quantidade de hábitos realizados'])} hábitos realizados</p></div><span class="score">${number(r['Pontuação final'])} <small>pts</small></span></div>`).join('') || empty('Ainda não há participantes no ranking.');
}
function overviewPage() {
  const c = competition(), p = performance(), controls = currentControls().filter(r => same(r.codigo_usuario, state.user.codigo_usuario));
  const done = controls.some(r => dateOnly(r.data) === state.overview.today);
  const stats = [['Pontuação final', p?.['Pontuação final'], 'Pontos na competição'], ['Cumprimento', p?.['Percentual de cumprimento'], 'Percentual de hábitos', '%'], ['Dias registrados', p?.['Dias registrados'], 'Dias de consistência'], ['Hábitos realizados', p?.['Hábitos realizados'], 'Execuções acumuladas']];
  return `<section class="hero"><div class="hero-copy"><span class="eyebrow">${esc(c.nome_competicao)} / ${done ? 'Dia registrado' : 'Seu desafio de hoje'}</span><h2>A DISCIPLINA<br>VENCE TODO DIA.</h2><p>${done ? 'Seu registro de hoje já está na arena. Continue acompanhando sua evolução.' : 'Transforme intenção em ação. Marque seus hábitos e registre mais um dia de evolução.'}</p><button data-go="${done ? 'history' : 'daily'}">${done ? 'Ver meu histórico' : 'Registrar meu dia'}</button></div><div class="hero-mark" aria-hidden="true">H/A<small>MAKE IT A HABIT</small></div></section><div class="stats">${stats.map(([label, value, caption, suffix], i) => `<article class="stat"><span class="stat-index">↗ ${String(i + 1).padStart(2, '0')}</span><span class="eyebrow">${label}</span><span class="num">${number(value)}${value != null && suffix ? suffix : ''}</span><small>${caption}</small></article>`).join('')}</div><div class="grid"><div>${panel('O plano de hoje', habits().map((h, i) => `<div class="row"><span class="badge-number">${String(i + 1).padStart(2, '0')}</span><div class="grow"><strong>${esc(h.nome_habito)}</strong><p>${esc(h.descricao_habito)}</p></div><span aria-hidden="true">↗</span></div>`).join('') || empty('Nenhum hábito cadastrado.'), `<span class="eyebrow">${habits().length} hábitos</span>`)}</div><div>${panel('Na frente da arena', rankingRows(4), '<button class="text-button small" data-go="ranking">Ver ranking</button>')}</div></div>${panel('Movimento recente', activityList(currentControls().slice(0, 5)), '<button class="text-button small" data-go="history">Meu histórico</button>')}`;
}
function activityList(rows) { return rows.map(r => `<div class="row"><div class="grow"><strong>${esc(r.nome_usuario)} <span class="muted">registrou um dia</span></strong><p>${esc(r.nome_competicao || competition()?.nome_competicao)} · ${date(r.data)} · ${esc(r.descricao_comprovacao)}</p></div><span class="score">${number(r.pontos_participante)} pts</span></div>`).join('') || empty('Nenhum registro de atividade.'); }
function competitionsPage() {
  const cards = list(state.overview.competitions).map(c => {
    const current = dateOnly(c.data_inicio) <= state.overview.today && dateOnly(c.data_fim) >= state.overview.today;
    return `<article class="competition-card"><span class="pill">${current ? 'Em andamento' : dateOnly(c.data_inicio) > state.overview.today ? 'Em breve' : 'Encerrada'}${leader(c) ? ' · Líder' : ''}</span><h2>${esc(c.nome_competicao)}</h2><p class="muted">${date(c.data_inicio)} — ${date(c.data_fim)}<br>Liderada por ${esc(c.lider_nome || '—')}</p><div class="card-meta"><span>${number(c.participantes)} participantes</span><span>${number(c.habitos)} hábitos</span></div><p class="help">${c.participante ? (c.ativo ? 'Sua participação está ativa.' : 'Sua participação está inativa.') : 'Você não participa desta competição.'}</p><button class="secondary small" data-select="${esc(c.codigo_competicao)}" ${c.participante || leader(c) ? '' : 'disabled title="Acesso restrito aos participantes e ao proprietário"'}>${c.participante || leader(c) ? 'Explorar arena' : 'Acesso restrito'}</button></article>`;
  }).join('');
  const c = competition();
  return `<div class="cards">${cards || empty('Nenhuma competição disponível.')}</div>${c ? `<div class="section-space">${panel(esc(c.nome_competicao), `<p class="muted">Registros retroativos: até ${number(c.limite_registro_retroativo)} dia(s) · Limite de hábitos não realizados: ${number(c.regras_penalidade)}</p><div class="grid equal"><div><h3>Hábitos da arena</h3>${habits().map(h => `<div class="row"><div class="grow"><strong>${esc(h.nome_habito)}</strong><p>${esc(h.descricao_habito)}</p></div>${leader() ? `<button class="secondary small" data-edit="${esc(h.codigo_habito)}">Editar</button>` : ''}</div>`).join('') || empty('Nenhum hábito.')}</div><div><h3>Ranking</h3>${rankingRows(5)}</div></div><h3 class="section-space">Participantes</h3>${table(state.detail?.participants)}`)}</div>` : ''}`;
}
function canRegister() { const c = competition(); return Boolean(c?.participante && c?.ativo && dateOnly(c.data_inicio) <= state.overview.today && dateOnly(c.data_fim) >= state.overview.today); }
function dailyPage() {
  const c = competition();
  if (!canRegister()) return `<div class="notice">O registro exige participação ativa em uma competição vigente.</div>`;
  const today = state.overview.today;
  return `<div class="grid"><section class="panel"><div class="panel-head"><h2>Coloque o dia no placar</h2><span class="pill">${date(today)}</span></div><form data-form="daily">${field('date', 'Data do registro', 'date', `required value="${esc(today)}"`)}<div><label>Quais hábitos você cumpriu?</label><p class="help">Marque apenas os hábitos realizados. Um dia com zero hábitos também pode ser registrado.</p><div class="checklist section-space">${habits().map(h => `<label class="check"><input type="checkbox" name="habits" value="${esc(h.codigo_habito)}"><span>${esc(h.nome_habito)}<small>${esc(h.descricao_habito)}</small></span></label>`).join('') || empty('Nenhum hábito cadastrado.')}</div></div>${area('description', 'Como foi seu dia?', 'required maxlength="100" placeholder="Descreva sua realização ou comprovação"')}${field('image', 'URL ou caminho da prova (opcional, sem upload)', 'text', 'maxlength="255" placeholder="https://…"')}<button ${state.busy ? 'disabled' : ''}>Confirmar registro</button></form></section><aside>${panel('Cada esforço conta.', `<p class="muted">A consistência é construída em dias reais. Registre seus hábitos com honestidade e acompanhe os resultados.</p><div class="row"><span class="help">Janela retroativa</span><strong>${number(c.limite_registro_retroativo)} dia(s)</strong></div><div class="row"><span class="help">Limite de hábitos não realizados</span><strong>${number(c.regras_penalidade)}</strong></div><p class="help section-space">10 pontos por hábito cumprido. O banco gera notificações ao finalizar. Falhas e penalidades não são automáticas no modelo atual.</p>`)}</aside></div>`;
}
function rankingPage() { return `${panel('Placar da competição', rankingRows())}${panel('Desempenho completo', table(state.detail?.ranking))}`; }
function notificationsPage() { return panel('Sua caixa de entrada', list(state.overview.notifications).map(n => `<article class="row"><span class="badge-number">↗</span><div class="grow"><strong>${esc(n.descricao_notificacao)}</strong><p>${esc(n.nome_competicao)} · ${date(n.data_criacao)}</p></div><span class="eyebrow">#${esc(n.codigo_notificacao)}</span></article>`).join('') || empty('Nenhuma notificação recebida.')); }
function historyPage() {
  const rows = currentControls().filter(c => same(c.codigo_usuario, state.user.codigo_usuario));
  return panel('Seus registros nesta arena', rows.map(r => `<article class="row"><div class="grow"><strong>${date(r.data)} · ${r.status ? 'Concluído' : 'Parcial'} ${r.registro_retroativo ? '· Retroativo' : ''}</strong><p>${esc(r.descricao_comprovacao)}</p><p>${number(r.qtd_habitos_cumpridos)} hábitos · ${number(r.pontos_participante)} pontos</p>${safeUrl(r.imagem_comprovacao) ? `<a class="proof" target="_blank" rel="noopener noreferrer" href="${safeUrl(r.imagem_comprovacao)}">Abrir comprovação</a>` : ''}</div><button class="secondary small" data-justify="${esc(r.codigo_controle_diario)}">Justificar</button></article>`).join('') || empty('Você ainda não tem registros nesta competição.'));
}
function managementPage() {
  const c = competition();
  const create = panel('Nova competição', `<p class="help">Você será o proprietário e líder da competição criada.</p><form data-form="competition">${field('name', 'Nome da competição', 'text', 'required maxlength="50"')}<div class="field-pair">${field('start', 'Início', 'date', 'required')}${field('end', 'Término', 'date', 'required')}</div><div class="field-pair">${field('retroactive', 'Dias retroativos', 'number', 'required min="0" step="1" value="0"')}${field('penalty', 'Hábitos não realizados para caracterizar falha', 'number', 'required min="0" step="1" value="0"')}</div><button>Criar competição</button></form>`);
  if (!leader()) return `<div class="notice">${c ? 'A gestão da arena selecionada é exclusiva do seu proprietário.' : 'Selecione uma competição para gerenciar.'} ${owned().length ? 'Selecione uma das competições que você lidera.' : 'Crie uma competição para liderar seu próprio grupo.'}</div>${create}`;
  return `<div class="notice">Gerenciando <strong>${esc(c.nome_competicao)}</strong> como proprietário. As permissões também são verificadas pela API.</div><div class="grid equal"><div>${create}${panel('Adicionar hábito', `<form data-form="habit">${field('name', 'Nome do hábito', 'text', 'required maxlength="50"')}${area('description', 'Descrição do hábito', 'required maxlength="100"')}<button>Adicionar hábito</button></form>`)}</div><div>${panel('Participantes', `<form data-form="participant"><div><label for="participant-user">Usuário</label><select id="participant-user" name="userId" required>${userOptions()}</select></div><div><label for="participant-active">Situação</label><select name="active" id="participant-active"><option value="true">Ativar participação</option><option value="false">Desativar participação</option></select></div><button>Salvar participação</button></form>`)}${panel('Enviar notificação', `<form data-form="notify"><div><label for="notify-user">Destinatário</label><select name="userId" id="notify-user" required><option value="">Selecione um participante</option>${list(state.detail?.participants).filter(p => p.status_de_participacao).map(p => `<option value="${esc(p.codigo_usuario)}">${esc(p.nome_usuario)}</option>`).join('')}</select></div>${area('description', 'Mensagem', 'required maxlength="100"')}<button>Enviar notificação</button></form>`)}</div></div>`;
}
function sqlPage() {
  if (!state.catalog) return empty('Catálogo indisponível. Use Atualizar para tentar novamente.');
  const queries = list(state.catalog.queries), q = queries.find(q => same(q.id, state.queryId)) || queries[0];
  return `<div class="notice">Execute consultas do catálogo da API. O SQL é visível; os parâmetros usam a arena e o usuário selecionados abaixo.</div><section class="panel"><div class="panel-head"><h2>Explore os dados</h2><span class="eyebrow">SQL LAB / POSTGRESQL</span></div><form data-form="query"><div><label for="query-id">Consulta, view ou função</label><select name="id" id="query-id" ${!queries.length ? 'disabled' : ''}>${queries.map(item => `<option value="${esc(item.id)}" ${same(item.id, q?.id) ? 'selected' : ''}>${esc(item.title)} · ${esc(item.kind)}</option>`).join('')}</select></div><div><label for="query-user">Usuário para consulta</label><select name="userId" id="query-user">${userOptions(state.user.codigo_usuario)}</select></div><p class="help">Arena: ${esc(competition()?.nome_competicao || 'Nenhuma selecionada')}. Consultas sem esses parâmetros serão tratadas pelo catálogo da API.</p><button ${!queries.length ? 'disabled' : ''}>Executar consulta</button></form><div id="query-description" class="section-space">${queryDescription(q)}</div></section>${state.result ? panel('Resultado da execução', evidence(state.result)) : ''}${leader() ? panel('Inserir pela view leituraV', `<p class="help">Inserção via leituraV sob SET LOCAL ROLE coordenador_competicao. O banco aplica o CHECK OPTION da view (horas lidas maiores que zero). Informe zero para demonstrar a rejeição pelo PostgreSQL.</p><form data-form="reading"><div><label for="habitId">Hábito da arena</label><select id="habitId" name="habitId" required><option value="">Selecione um hábito</option>${habits().map(h => `<option value="${esc(h.codigo_habito)}">${esc(h.nome_habito)}</option>`).join('')}</select></div><div class="field-pair">${field('book', 'Nome do livro', 'text', 'required maxlength="50"')}${field('hours', 'Horas lidas', 'number', 'required min="0" step="any"')}</div><button>Inserir leitura</button></form>`) : '<div class="notice">Para inserir pela view leituraV, selecione uma competição da qual você é proprietário.</div>'}${panel('Objetos do banco', list(state.catalog.objects).map(o => `<details class="object"><summary>${esc(o.name)} · ${esc(o.type)}</summary><pre>${esc(o.definition)}</pre></details>`).join('') || empty('Nenhum objeto disponibilizado.'))}`;
}
function queryDescription(q) { return q ? `<span class="pill">${esc(q.kind)}</span><p class="muted section-space">${esc(q.description)}</p><pre>${esc(q.sql)}</pre>` : empty('Catálogo sem consultas.'); }

async function load({ reset = false } = {}) {
  const epoch = ++state.epoch;
  state.busy = true; state.error = null; state.detail = null; render();
  try {
    const overview = await api('/api/overview');
    if (epoch !== state.epoch) return;
    overview.today = dateOnly(overview.today);
    state.overview = overview;
    if (overview.user) state.user = overview.user;
    const all = list(overview.competitions).filter(c => c.participante || leader(c));
    if (reset || !all.some(c => same(c.codigo_competicao, state.selected))) {
      const pick = all.find(c => c.participante && c.ativo && dateOnly(c.data_inicio) <= overview.today && dateOnly(c.data_fim) >= overview.today) || all.find(c => c.participante && c.ativo) || all.find(c => leader(c)) || all[0];
      state.selected = pick ? String(pick.codigo_competicao) : '';
    }
    const jobs = [state.selected ? api(`/api/competitions/${encodeURIComponent(state.selected)}`).then(data => { if (epoch === state.epoch) state.detail = data; }) : Promise.resolve()];
    if (state.route === 'sql') jobs.push(api('/api/catalog').then(data => { if (epoch === state.epoch) state.catalog = data; }));
    if (state.route === 'audit') jobs.push(api('/api/audit').then(data => { if (epoch === state.epoch) state.audit = data; }));
    const results = await Promise.allSettled(jobs);
    if (epoch !== state.epoch) return;
    const failure = results.find(r => r.status === 'rejected');
    if (failure) state.error = failure.reason;
  } catch (error) { if (epoch === state.epoch) state.error = error; }
  finally { if (epoch === state.epoch) { state.busy = false; render(); announce(state.error ? state.error.message : 'Dados da arena atualizados.'); } }
}
async function boot() {
  state.busy = true; state.error = null;
  const results = await Promise.allSettled([api('/api/users'), api('/api/session')]);
  state.users = results[0].status === 'fulfilled' ? list(results[0].value.rows) : [];
  if (results[1].status === 'fulfilled' && results[1].value.user) {
    state.user = results[1].value.user; state.csrf = results[1].value.csrf || ''; state.busy = false;
    await load({ reset: true });
    if (results[0].status === 'rejected') { state.error = results[0].reason; render(); }
  } else {
    state.user = null; state.busy = false;
    state.error = results[0].status === 'rejected' ? results[0].reason : results[1].status === 'rejected' && results[1].reason.status !== 401 ? results[1].reason : null;
    render();
  }
}
async function navigate(route) {
  state.route = routes.some(([key]) => key === route) ? route : 'overview';
  state.error = null;
  render();
  if (state.user && ['sql', 'audit'].includes(state.route)) await load();
}
function go(route) { if (location.hash === `#${route}`) void navigate(route); else location.hash = route; }
async function selectCompetition(id) { state.selected = String(id); state.result = null; await load(); }
function resetProfile() {
  ++state.epoch;
  Object.assign(state, { user: null, csrf: '', overview: null, detail: null, catalog: null, audit: null, selected: '', result: null, queryId: '', busy: false, error: null });
  render();
}
async function write(path, body, method, title, target) {
  const response = await api(path, { method: method || 'POST', body });
  // Keep successful evidence visible even if the subsequent refresh fails.
  await load();
  showDialog(path === '/api/notify' && !list(response.rows).length ? 'Envio não confirmado' : title || 'Operação confirmada', `${path === '/api/notify' && !list(response.rows).length ? '<div class="notice">Nenhuma notificação retornada. Confira os notices da procedure; o envio não foi confirmado.</div>' : ''}${evidence(response)}<div class="dialog-actions"><button data-evidence-go="${target || 'notifications'}">${target === 'audit' ? 'Ver auditoria' : 'Ver notificações'}</button><button class="secondary" data-action="close-dialog">Concluir</button></div>${state.error ? '<p class="help section-space">A operação foi confirmada, mas a atualização de dados falhou. Use Atualizar para tentar novamente.</p>' : ''}`);
}
document.addEventListener('submit', async event => {
  const form = event.target.closest('form[data-form]');
  if (!form) return;
  event.preventDefault();
  if (form.dataset.submitting === 'true' || state.busy) return;
  if (!form.reportValidity()) return;
  const kind = form.dataset.form, values = new FormData(form), value = key => String(values.get(key) ?? '').trim(), numeric = key => Number(value(key));
  form.dataset.submitting = 'true';
  const buttons = [...form.querySelectorAll('button')]; buttons.forEach(b => b.disabled = true);
  try {
    if (kind === 'session') {
      const data = await api('/api/session', { method: 'POST', body: { userId: numeric('userId') } });
      resetProfile(); state.user = data.user; state.csrf = data.csrf || ''; state.route = 'overview'; history.replaceState(null, '', '#overview'); await load({ reset: true }); return;
    }
    if (['habit', 'edit-habit', 'participant', 'notify', 'reading'].includes(kind) && !leader()) throw new Error('Selecione uma competição da qual você é proprietário.');
    const competitionId = Number(state.selected);
    if (kind === 'daily') {
      if (!canRegister()) throw new Error('Sua participação nesta competição não permite registrar um dia.');
      await write('/api/daily', { competitionId, date: value('date'), description: value('description'), habits: values.getAll('habits').map(Number), ...(value('image') ? { image: value('image') } : {}) }, 'POST', 'Dia registrado · evidências SQL');
    } else if (kind === 'competition') {
      if (value('end') <= value('start')) throw new Error('O término deve ser posterior ao início da competição.');
      await write('/api/competitions', { name: value('name'), start: value('start'), end: value('end'), retroactive: numeric('retroactive'), penalty: numeric('penalty') }, 'POST', 'Competição criada');
    } else if (kind === 'habit') await write('/api/habits', { competitionId, name: value('name'), description: value('description') }, 'POST', 'Hábito adicionado');
    else if (kind === 'edit-habit') {
      const h = habits().find(h => same(h.codigo_habito, form.dataset.id));
      if (!h) throw new Error('O hábito não pertence à arena selecionada.');
      await write(`/api/habits/${encodeURIComponent(form.dataset.id)}`, { name: value('name'), description: value('description') }, 'PATCH', 'Hábito atualizado · auditoria', 'audit');
    } else if (kind === 'participant') await write('/api/participants', { competitionId, userId: numeric('userId'), active: value('active') === 'true' }, 'POST', 'Participação atualizada');
    else if (kind === 'notify') await write('/api/notify', { competitionId, userId: numeric('userId'), description: value('description') }, 'POST', 'Notificação enviada');
    else if (kind === 'reading') await write('/api/readings', { habitId: numeric('habitId'), book: value('book'), hours: numeric('hours') }, 'POST', 'Leitura inserida pela view');
    else if (kind === 'justify') {
      if (!currentControls().some(c => same(c.codigo_controle_diario, form.dataset.id) && same(c.codigo_usuario, state.user.codigo_usuario))) throw new Error('Apenas seus próprios controles podem ser justificados.');
      await write('/api/justifications', { controlId: Number(form.dataset.id), description: value('description') }, 'POST', 'Justificativa registrada');
    } else if (kind === 'query') {
      state.queryId = value('id');
      state.result = await api('/api/query', { method: 'POST', body: { id: value('id'), ...(state.selected ? { competitionId } : {}), ...(value('userId') ? { userId: numeric('userId') } : {}) } });
      render(); announce('Consulta executada. Resultado disponível.');
    }
  } catch (error) { showError(error); }
  finally { form.dataset.submitting = 'false'; buttons.forEach(b => b.disabled = false); }
});
document.addEventListener('click', async event => {
  const target = event.target.closest('button');
  if (!target) return;
  try {
    if (target.dataset.action === 'close-dialog') dialog.close();
    else if (target.dataset.action === 'menu') { const open = $('.sidebar').classList.toggle('open'); target.setAttribute('aria-expanded', String(open)); }
    else if (target.dataset.action === 'switch') resetProfile();
    else if (target.dataset.action === 'retry') await boot();
    else if (target.dataset.action === 'refresh') await load();
    else if (target.dataset.go) go(target.dataset.go);
    else if (target.dataset.evidenceGo) { dialog.close(); go(target.dataset.evidenceGo); }
    else if (target.dataset.select) await selectCompetition(target.dataset.select);
    else if (target.dataset.edit && leader()) {
      const h = habits().find(h => same(h.codigo_habito, target.dataset.edit));
      if (!h) return;
      showDialog('Editar hábito', `<form data-form="edit-habit" data-id="${esc(h.codigo_habito)}">${field('name', 'Nome do hábito', 'text', `required maxlength="50" value="${esc(h.nome_habito)}"`)}<div><label for="edit-description">Descrição</label><textarea id="edit-description" name="description" required maxlength="100">${esc(h.descricao_habito)}</textarea></div><p class="help">Cada UPDATE gera um log pelo trigger do banco, mesmo sem mudança nos valores.</p><button>Salvar alteração</button></form>`);
    } else if (target.dataset.justify) {
      const control = currentControls().find(c => same(c.codigo_controle_diario, target.dataset.justify) && same(c.codigo_usuario, state.user.codigo_usuario));
      if (!control) return;
      showDialog(`Justificar registro de ${date(control.data)}`, `<form data-form="justify" data-id="${esc(control.codigo_controle_diario)}">${area('description', 'Sua justificativa', 'required maxlength="100"')}<button>Registrar justificativa</button></form>`);
    }
  } catch (error) { showError(error); }
});
document.addEventListener('change', async event => {
  try {
    if (event.target.id === 'competition-select') await selectCompetition(event.target.value);
    if (event.target.id === 'query-id') { state.queryId = event.target.value; $('#query-description').innerHTML = queryDescription(list(state.catalog?.queries).find(q => same(q.id, state.queryId))); }
  } catch (error) { showError(error); }
});
window.addEventListener('hashchange', () => { void navigate(location.hash.slice(1)); });
state.route = routes.some(([key]) => key === location.hash.slice(1)) ? location.hash.slice(1) : 'overview';
void boot().catch(error => { state.busy = false; state.error = error; render(); });
