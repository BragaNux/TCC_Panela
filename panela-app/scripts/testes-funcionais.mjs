// Testes funcionais da API do Panela (seção "Método de Validação do
// Sistema" do TCC): roda os fluxos críticos contra a API local e compara
// cada resultado com o valor esperado, calculado à mão no próprio teste.
//
//   node scripts/teste-usabilidade.mjs reset   (opcional: API no panela_teste)
//   node scripts/testes-funcionais.mjs
//
// Cria usuários e panelas novos a cada execução (e-mails com o id da
// rodada), então não depende do cenário do teste de usabilidade nem o
// altera. Gera avaliacao/testes-funcionais/relatorio.md e resultados.json.
//
// Parte A: os fluxos do Método (autenticação, grupo, participantes,
// planejamento, despesa, saldos, saldo consolidado, relatório, resumo por
// IA) e os recursos novos (alertas, categoria, notificações, encerramento,
// busca de local). Parte B: permissões, o que alguém de fora da panela NÃO
// deve conseguir fazer.

import { execSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const API = process.env.PANELA_API ?? "http://localhost:8080";
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..", "..");
const OUT = path.join(ROOT, "avaliacao", "testes-funcionais");
const RUN = new Date().toISOString().replace(/\D/g, "").slice(0, 14);
const SENHA = "teste123";

// ---------------------------------------------------------------- HTTP

async function req(method, p, token, body) {
  const r = await fetch(API + p, {
    method,
    headers: {
      ...(body === undefined ? {} : { "Content-Type": "application/json" }),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const type = r.headers.get("content-type") ?? "";
  let data;
  if (type.includes("application/pdf")) data = Buffer.from(await r.arrayBuffer());
  else {
    const text = await r.text();
    try { data = text ? JSON.parse(text) : null; } catch { data = text; }
  }
  return { status: r.status, data, type };
}

/** Igual a [req], mas falha a execução se a resposta não for 2xx (passo de preparação). */
async function ok(method, p, token, body) {
  const r = await req(method, p, token, body);
  if (r.status < 200 || r.status >= 300) {
    throw new Error(`${method} ${p} -> ${r.status} ${typeof r.data === "string" ? r.data : JSON.stringify(r.data)}`.slice(0, 300));
  }
  return r.data;
}

// ------------------------------------------------------------- Registro

const casos = [];

/**
 * Um caso de teste: [fn] recebe `check(descrição, condição, evidência)`.
 * Exceção = o caso falha com a mensagem como evidência; os outros seguem.
 */
async function caso(id, parte, fluxo, titulo, fn) {
  const t0 = Date.now();
  const checks = [];
  const check = (desc, cond, evid = "") => checks.push({ desc, ok: Boolean(cond), evid: String(evid) });
  try {
    await fn(check);
  } catch (e) {
    checks.push({ desc: "execução sem erro", ok: false, evid: String(e.message ?? e).slice(0, 300) });
  }
  const passou = checks.length > 0 && checks.every((c) => c.ok);
  casos.push({ id, parte, fluxo, titulo, checks, passou, ms: Date.now() - t0 });
  console.log(`${passou ? "PASSOU" : "FALHOU"}  ${id}  ${titulo}`);
  for (const c of checks.filter((c) => !c.ok)) console.log(`        x ${c.desc}: ${c.evid}`);
}

const eq = (a, b) => Math.abs(Number(a) - Number(b)) < 0.005;
const brl = (v) => `R$ ${Number(v).toFixed(2).replace(".", ",")}`;

// --------------------------------------------------------------- Pessoas

const email = (nome) => `ft${RUN}-${nome}@panela.test`;
const pessoas = {};

async function registrar(nome, chavePix = null) {
  const r = await ok("POST", "/api/auth/register", null, { nome, email: email(nome.split(" ")[0].toLowerCase()), password: SENHA, chavePix, aceitouTermos: true, versaoTermos: "2026-10-29" });
  pessoas[nome.split(" ")[0].toLowerCase()] = { id: r.user.id, nome, token: r.token, email: email(nome.split(" ")[0].toLowerCase()) };
  // Desde 05/11 a IA exige consentimento próprio (LGPD, art. 33, VIII); o
  // FT-10 confere a recusa sem ele.
  await ok("POST", "/api/ai/consent", r.token);
  return pessoas[nome.split(" ")[0].toLowerCase()];
}

async function amigos(a, b) {
  const pedido = await ok("POST", "/api/friends/send-request", a.token, { receiverEmail: b.email });
  await ok("PUT", `/api/friends/requests/${pedido.id}/accept`, b.token);
}

// As mensagens usam espaço inseparável depois de "R$"; normaliza pra comparar.
async function notifs(p) {
  const lista = (await ok("GET", "/api/notifications", p.token)) ?? [];
  return lista.map((n) => ({ ...n, message: (n.message ?? "").replace(/ /g, " ") }));
}

async function despesa(quem, grupoId, descricao, valor, extra = {}) {
  return req("POST", "/api/expenses", quem.token, { groupId: grupoId, descricao, valor, pagadorNome: quem.nome, ...extra });
}

const fixo = (pares) => pares.map(([p, v]) => ({ userId: p.id, mode: "FixedAmount", shareValue: v }));

// ================================================================ PARTE A

let G, G2, G3; // panela principal, panela da pizza, panela dos alertas
let e1, eGelo; // despesas usadas depois
let itens = {};

async function parteA() {
  await caso("FT-01", "A", "Autenticação", "Cadastro, login e acesso a área protegida", async (check) => {
    const ana = await registrar("Ana Prado", "ana.pix@panela.test");
    check("cadastro devolve token", ana.token?.length > 20, `token com ${ana.token?.length} caracteres`);
    const login = await req("POST", "/api/auth/login", null, { email: ana.email, password: SENHA });
    check("login correto devolve token", login.status === 200 && login.data?.token, `HTTP ${login.status}`);
    const errado = await req("POST", "/api/auth/login", null, { email: ana.email, password: "senha-errada" });
    check("senha errada é recusada (401)", errado.status === 401, `HTTP ${errado.status}`);
    const dup = await req("POST", "/api/auth/register", null, { nome: "Outra", email: ana.email, password: SENHA, aceitouTermos: true, versaoTermos: "2026-10-29" });
    check("e-mail repetido é recusado", dup.status === 400 || dup.status === 409, `HTTP ${dup.status}`);
    const semAceite = await req("POST", "/api/auth/register", null, { nome: "Sem Aceite", email: email("semaceite"), password: SENHA });
    check("sem aceitar os Termos (LGPD) a conta não é criada", semAceite.status === 400, `HTTP ${semAceite.status}`);
    const semToken = await req("GET", "/api/groups", null);
    check("rota protegida sem token = 401", semToken.status === 401, `HTTP ${semToken.status}`);
    const comToken = await req("GET", "/api/groups", ana.token);
    check("rota protegida com token = 200", comToken.status === 200, `HTTP ${comToken.status}`);
  });

  // Os demais participantes da rodada.
  const beto = await registrar("Beto Lima");
  const caio = await registrar("Caio Reis");
  await registrar("Duda Melo"); // de fora: não é amiga nem membro
  const { ana } = pessoas;
  await amigos(ana, beto);
  await amigos(ana, caio);

  await caso("FT-02", "A", "Criação de grupo", "Criar panela, convidar e aceitar", async (check) => {
    G = await ok("POST", "/api/groups", ana.token, { nome: `Churrasco FT ${RUN}`, descricao: "Churrasco no sábado, 3 pessoas.", membrosUserIds: [beto.id, caio.id] });
    check("panela criada com id", G?.id, G?.id);
    const lista = await ok("GET", "/api/groups", ana.token);
    check("aparece na lista de quem criou", lista.some((g) => g.id === G.id), `${lista.length} panelas na lista`);
    const convite = (await notifs(beto)).find((n) => n.type === "group_invite" && n.groupId === G.id);
    check("convidado recebe a notificação de convite", convite, convite?.message ?? "nenhuma");
    let membros = await ok("GET", `/api/groups/${G.id}/members`, ana.token);
    const pend = membros.find((m) => m.userId === beto.id);
    check("convidado fica pendente (status 0) até aceitar", pend?.status === 0, `status ${pend?.status}`);
    await ok("POST", `/api/groups/${G.id}/invite/accept`, beto.token);
    await ok("POST", `/api/groups/${G.id}/invite/accept`, caio.token);
    membros = await ok("GET", `/api/groups/${G.id}/members`, ana.token);
    check("após aceitar, os 3 são membros ativos", membros.filter((m) => m.status === 1).length === 3, `${membros.filter((m) => m.status === 1).length} ativos`);
  });

  await caso("FT-03", "A", "Inclusão de participantes", "Convidado pendente não entra no rateio", async (check) => {
    const { duda } = pessoas;
    const r = await req("POST", `/api/groups/${G.id}/members`, ana.token, { userId: duda.id });
    check("membro adiciona convidado", r.status === 200, `HTTP ${r.status}`);
    const membros = await ok("GET", `/api/groups/${G.id}/members`, ana.token);
    check("convidado aparece como pendente", membros.find((m) => m.userId === duda.id)?.status === 0, "status 0");
    // Despesa com divisão automática enquanto Duda está pendente.
    const d = await despesa(ana, G.id, "Carvão", 30);
    check("despesa com divisão automática criada", d.status === 200, `HTTP ${d.status}`);
    const lista = await ok("GET", `/api/expenses/group/${G.id}`, ana.token);
    const carvao = lista.find((e) => e.id === d.data.id);
    check("rateio só entre os 3 ativos (pendente fora)", carvao?.participantesCount === 3, `${carvao?.participantesCount} participantes`);
    await ok("POST", `/api/groups/${G.id}/invite/decline`, duda.token);
    const depois = await ok("GET", `/api/groups/${G.id}/members`, ana.token);
    check("convite recusado sai da lista", !depois.some((m) => m.userId === duda.id), `${depois.length} membros`);
    // O carvão atrapalharia as contas esperadas do FT-06: sai.
    await ok("DELETE", `/api/expenses/${d.data.id}`, ana.token);
  });

  await caso("FT-04", "A", "Planejamento prévio", "Evento, orçamento e reservas com progresso", async (check) => {
    const plano = await ok("PUT", `/api/groups/${G.id}/plan`, ana.token, { dataPrevista: "2026-11-07T21:00:00Z", local: "Sítio do Léo, Santa Maria", orcamentoTotal: 600 });
    check("evento salvo (local e orçamento)", plano.plano?.local?.startsWith("Sítio") && eq(plano.plano?.orcamentoTotal, 600), `${plano.plano?.local}, ${brl(plano.plano?.orcamentoTotal)}`);
    const carne = await ok("POST", `/api/groups/${G.id}/plan/items`, ana.token, { descricao: "Carne", categoria: "comida", valorPrevisto: 300, responsavelUserId: ana.id });
    const bebidas = await ok("POST", `/api/groups/${G.id}/plan/items`, ana.token, { descricao: "Bebidas", categoria: "bebida", valorPrevisto: 150, responsavelUserId: beto.id });
    await ok("POST", `/api/groups/${G.id}/plan/items/bulk`, ana.token, { itens: [
      { descricao: "Pão de alho", categoria: "comida", valorPrevisto: 40, responsavelUserId: null },
      { descricao: "Gelo", categoria: "bebida", valorPrevisto: 20, responsavelUserId: caio.id },
    ] });
    itens = { carne, bebidas };
    const snap = await ok("GET", `/api/groups/${G.id}/plan`, beto.token);
    check("membro vê as 4 reservas", snap.itens?.length === 4, `${snap.itens?.length} reservas`);
    check("soma das reservas = R$ 510,00", eq(snap.progresso?.somaItens, 510), brl(snap.progresso?.somaItens));
    check("responsável registrado na reserva", snap.itens.find((i) => i.id === bebidas.id)?.responsavelUserId === beto.id, "Bebidas: Beto");
    const invalida = await req("POST", `/api/groups/${G.id}/plan/items`, ana.token, { descricao: "X", categoria: "naoexiste", valorPrevisto: 10, responsavelUserId: null });
    check("categoria fora da lista é recusada", invalida.status === 400, `HTTP ${invalida.status}`);
  });

  await caso("FT-05", "A", "Cadastro de despesa", "Divisões igual, valor fixo e só de quem pagou; validações", async (check) => {
    const r1 = await despesa(ana, G.id, "Picanha e linguiça", 300, { itemPlanejadoId: itens.carne.id, categoria: "comida" });
    e1 = r1.data;
    check("divisão automática igual (Ana paga R$ 300)", r1.status === 200, `HTTP ${r1.status}`);
    const r2 = await despesa(beto, G.id, "Cerveja", 90, { itemPlanejadoId: itens.bebidas.id, splits: fixo([[ana, 30], [beto, 30], [caio, 30]]) });
    check("valor fixo 30 + 30 + 30 (Beto paga R$ 90)", r2.status === 200, `HTTP ${r2.status}`);
    const r3 = await despesa(caio, G.id, "Gelo", 50, { splits: fixo([[caio, 50], [ana, 0]]) });
    eGelo = r3.data;
    check("só de quem pagou (Caio 100%, Ana 0%)", r3.status === 200, `HTTP ${r3.status}`);
    const lista = await ok("GET", `/api/expenses/group/${G.id}`, ana.token);
    const gelo = lista.find((e) => e.id === eGelo.id);
    check("cota de 0% não conta como participação", gelo?.participantesCount === 1, `${gelo?.participantesCount} participante(s)`);
    const pic = lista.find((e) => e.id === e1.id);
    check("categoria e reserva gravadas na despesa", pic?.categoria === "comida" && pic?.itemPlanejadoId === itens.carne.id, `${pic?.categoria}, reserva ${pic?.itemPlanejadoId ? "vinculada" : "não"}`);
    const zero = await despesa(ana, G.id, "Nada", 0);
    check("valor zero é recusado", zero.status === 400, `HTTP ${zero.status}`);
    const fora = await despesa(ana, G.id, "Com estranho", 20, { splits: fixo([[pessoas.duda, 20]]) });
    check("cota para quem não é membro é recusada", fora.status === 400, `HTTP ${fora.status}`);
    const zeros = await despesa(ana, G.id, "Só zeros", 20, { splits: fixo([[beto, 0]]) });
    check("divisão só com cotas zeradas é recusada", zeros.status === 400, `HTTP ${zeros.status}`);
  });

  await caso("FT-06", "A", "Cálculo de saldos", "Saldos e acerto mínimo conferidos à mão", async (check) => {
    // E1: Ana 300 / 3 = 100 cada  -> Ana +200, Beto -100, Caio -100
    // E2: Beto 90 / 30 cada        -> Ana +170, Beto -40,  Caio -130
    // E3: Caio 50 só dele          -> nada muda
    const saldos = await ok("GET", `/api/reports/group/${G.id}/balances`, ana.token);
    check("Ana: +R$ 170,00", eq(saldos[ana.id], 170), brl(saldos[ana.id]));
    check("Beto: -R$ 40,00", eq(saldos[beto.id], -40), brl(saldos[beto.id]));
    check("Caio: -R$ 130,00", eq(saldos[caio.id], -130), brl(saldos[caio.id]));
    const soma = Object.values(saldos).reduce((a, b) => a + b, 0);
    check("soma dos saldos = 0", eq(soma, 0), brl(soma));
    const ts = await ok("GET", `/api/reports/group/${G.id}/simplified-transactions`, ana.token);
    const desc = ts.map((t) => `${t.devedorId === caio.id ? "Caio" : "Beto"}->Ana ${brl(t.valor)}`).join("; ");
    check("acerto em 2 transferências (o mínimo)", ts.length === 2, desc);
    check("Caio paga R$ 130,00 e Beto R$ 40,00 para Ana", ts.some((t) => t.devedorId === caio.id && t.credorId === ana.id && eq(t.valor, 130)) && ts.some((t) => t.devedorId === beto.id && t.credorId === ana.id && eq(t.valor, 40)), desc);
  });

  await caso("FT-07", "A", "Cálculo de saldos", "Divisão automática fecha no centavo (R$ 100 entre 3)", async (check) => {
    G2 = await ok("POST", "/api/groups", ana.token, { nome: `Pizza FT ${RUN}`, descricao: "", membrosUserIds: [beto.id, caio.id] });
    await ok("POST", `/api/groups/${G2.id}/invite/accept`, beto.token);
    await ok("POST", `/api/groups/${G2.id}/invite/accept`, caio.token);
    const r = await despesa(ana, G2.id, "Pizza", 100);
    check("despesa criada", r.status === 200, `HTTP ${r.status}`);
    const saldos = await ok("GET", `/api/reports/group/${G2.id}/balances`, ana.token);
    const soma = Object.values(saldos).reduce((a, b) => a + b, 0);
    check("soma dos saldos = 0 (nenhum centavo some)", eq(soma, 0), `${Object.values(saldos).map(brl).join(" / ")} (soma ${brl(soma)})`);
    check("quem pagou recebe R$ 66,66 ou R$ 66,67", eq(saldos[ana.id], 66.66) || eq(saldos[ana.id], 66.67), brl(saldos[ana.id]));
  });

  await caso("FT-08", "A", "Visualização de saldo", "Saldo consolidado do Início soma todas as panelas", async (check) => {
    const me = await ok("GET", "/api/reports/me/summary", caio.token);
    // Churrasco -130 + pizza -33,33 (ou -33,34)
    check("Caio deve R$ 163,33 no total (±1 centavo)", Math.abs(me.saldoLiquido + 163.33) <= 0.011, brl(me.saldoLiquido));
    check("uma pendência por panela, com o id da panela", me.pendencias?.length === 2 && me.pendencias.every((p) => p.groupId), `${me.pendencias?.length} pendências`);
    const anaMe = await ok("GET", "/api/reports/me/summary", ana.token);
    const betoMe = await ok("GET", "/api/reports/me/summary", beto.token);
    // Ana pagou nas duas panelas: recebe exatamente o que Beto e Caio devem.
    check("Ana recebe o que Beto e Caio devem somados", eq(anaMe.saldoLiquido, -(me.saldoLiquido + betoMe.saldoLiquido)), `${brl(anaMe.saldoLiquido)} = ${brl(-me.saldoLiquido)} + ${brl(-betoMe.saldoLiquido)}`);
  });

  await caso("FT-09", "A", "Geração de relatório", "Relatório em PDF e resumo financeiro", async (check) => {
    const pdf = await req("GET", `/api/reports/group/${G.id}/pdf`, beto.token);
    check("PDF gerado para membro (200)", pdf.status === 200, `HTTP ${pdf.status}`);
    check("arquivo é PDF de verdade (%PDF)", Buffer.isBuffer(pdf.data) && pdf.data.subarray(0, 4).toString() === "%PDF", `${pdf.type}, ${pdf.data?.length} bytes`);
    if (Buffer.isBuffer(pdf.data)) fs.writeFileSync(path.join(OUT, "relatorio-exemplo.pdf"), pdf.data);
    const resumo = await ok("GET", `/api/reports/group/${G.id}/summary`, ana.token);
    check("resumo traz as transferências com nomes", resumo.transacoesSimplificadas?.every((t) => t.devedorNome && t.credorNome), `${resumo.transacoesSimplificadas?.length} transferências`);
  });

  await caso("FT-10", "A", "Resumo por IA", "Resumo em linguagem natural do grupo", async (check) => {
    await ok("DELETE", "/api/ai/consent", beto.token);
    const sem = await req("GET", `/api/ai/group/${G.id}/summary`, beto.token);
    check("sem consentimento para a IA = 428", sem.status === 428 && sem.data?.code === "consentimento_ia", `HTTP ${sem.status}`);
    await ok("POST", "/api/ai/consent", beto.token);
    const r = await req("GET", `/api/ai/group/${G.id}/summary`, beto.token);
    const texto = r.data?.summary ?? "";
    check("resposta 200 com texto", r.status === 200 && texto.length > 30, `${texto.length} caracteres`);
    check("não é mensagem de erro da IA", !/^erro|não foi possível/i.test(texto), texto.slice(0, 80));
    check("cita pessoas do grupo", ["Ana", "Beto", "Caio"].some((n) => texto.includes(n)), texto.slice(0, 160));
    resumoIa = texto;
  });

  await caso("FT-11", "A", "Planejamento prévio", "Alerta de orçamento em 80% e ao passar de 100%", async (check) => {
    G3 = await ok("POST", "/api/groups", ana.token, { nome: `Alertas FT ${RUN}`, descricao: "", membrosUserIds: [beto.id] });
    await ok("POST", `/api/groups/${G3.id}/invite/accept`, beto.token);
    await ok("PUT", `/api/groups/${G3.id}/plan`, ana.token, { dataPrevista: null, local: null, orcamentoTotal: 1000 });
    const beb = await ok("POST", `/api/groups/${G3.id}/plan/items`, ana.token, { descricao: "Bebidas", categoria: "bebida", valorPrevisto: 100, responsavelUserId: null });
    const alertas = async () => (await notifs(beto)).filter((n) => n.type === "budget_alert" && n.groupId === G3.id);
    await despesa(ana, G3.id, "Cerveja", 85, { itemPlanejadoId: beb.id });
    let a = await alertas();
    check("85% da reserva: 1 alerta", a.length === 1 && a[0].message.includes("chegou a 85%"), a[0]?.message ?? "nenhum");
    await despesa(beto, G3.id, "Refri", 20, { itemPlanejadoId: beb.id });
    a = await alertas();
    check("passou de 100%: novo alerta de estouro", a.length === 2 && a.some((n) => n.message.includes("passou do previsto")), `${a.length} alertas`);
    await despesa(ana, G3.id, "Gelo", 5, { itemPlanejadoId: beb.id });
    a = await alertas();
    check("acima do limite não repete o aviso", a.length === 2, `${a.length} alertas`);
    const acerto = await despesa(beto, G3.id, "Acerto Pix → Ana Prado", 300, { itemPlanejadoId: beb.id, splits: fixo([[ana, 300]]) });
    check("acerto via Pix não conta como gasto (sem alerta novo)", acerto.status === 200 && (await alertas()).length === 2, `${(await alertas()).length} alertas`);
  });

  await caso("FT-12", "A", "Cadastro de despesa", "Categoria: reserva, valor inválido e IA", async (check) => {
    const r = await despesa(ana, G3.id, "Salgadinhos", 10, { categoria: "xyz" });
    check("categoria inválida sem reserva fica vazia", r.status === 200 && r.data.categoria === null, `categoria ${r.data?.categoria}`);
    const g = await ok("GET", `/api/groups/${G3.id}/plan`, ana.token);
    const r2 = await despesa(ana, G3.id, "Água", 4, { categoria: "xyz", itemPlanejadoId: g.itens[0].id });
    check("categoria inválida com reserva herda a da reserva", r2.data?.categoria === "bebida", `categoria ${r2.data?.categoria}`);
    const ia = await req("POST", `/api/ai/group/${G.id}/categorize`, ana.token, { descricao: "Posto Shell" });
    check("IA classifica \"Posto Shell\" como transporte", ia.status === 200 && ia.data?.categoria === "transporte", `HTTP ${ia.status}, ${ia.data?.categoria ?? ia.data?.message}`);
  });

  await caso("FT-13", "A", "Cadastro de despesa", "Notificação só para quem entrou na divisão", async (check) => {
    const doBeto = await notifs(beto);
    const pic = doBeto.find((n) => n.type === "new_expense" && n.groupId === G.id && n.message.includes("Picanha"));
    check("Beto é avisado da picanha com a cota dele (R$ 100,00)", pic && eq(pic.valor, 100), pic ? `${pic.message} | ${brl(pic.valor)}` : "nenhuma");
    const gelo = doBeto.find((n) => n.type === "new_expense" && n.groupId === G.id && n.message.includes("Gelo"));
    check("Beto não é avisado do gelo (despesa só do Caio)", !gelo, gelo?.message ?? "nenhuma");
    const daAna = await notifs(ana);
    check("quem pagou não recebe aviso da própria despesa", !daAna.some((n) => n.type === "new_expense" && n.message.includes("Picanha")), "ok");
  });

  await caso("FT-14", "A", "Encerramento", "Encerrar: regras, resumo de fechamento e acerto depois", async (check) => {
    const naoCriador = await req("PUT", `/api/groups/${G.id}/finalize`, beto.token);
    check("quem não criou não encerra (403)", naoCriador.status === 403, `HTTP ${naoCriador.status}`);
    const vazia = await ok("POST", "/api/groups", ana.token, { nome: `Vazia FT ${RUN}`, descricao: "", membrosUserIds: [] });
    const semDespesa = await req("PUT", `/api/groups/${vazia.id}/finalize`, ana.token);
    check("panela sem despesa não encerra (400)", semDespesa.status === 400, `HTTP ${semDespesa.status}`);
    const fim = await req("PUT", `/api/groups/${G.id}/finalize`, ana.token);
    check("criador encerra (200)", fim.status === 200 && fim.data?.finalizado === true, `HTTP ${fim.status}`);
    const res = (await notifs(beto)).find((n) => n.type === "group_finalized" && n.groupId === G.id);
    check("Beto recebe o resumo com total, parte e saldo", res?.message.includes("Gasto total de R$ 440,00") && res.message.includes("ainda deve") && eq(res.valor, -40), res ? `${res.message} | ${brl(res.valor)}` : "nenhum");
    const nova = await despesa(ana, G.id, "Sobremesa", 30);
    check("panela encerrada não aceita gasto novo (400)", nova.status === 400, `HTTP ${nova.status}`);
    const apagar = await req("DELETE", `/api/expenses/${e1.id}`, ana.token);
    check("panela encerrada não deixa apagar gasto (400)", apagar.status === 400, `HTTP ${apagar.status}`);
    const antes = await ok("GET", "/api/reports/me/summary", caio.token);
    check("dívida da panela encerrada continua no saldo do Início", antes.pendencias.some((p) => p.groupId === G.id && eq(p.valor, 130)), `${antes.pendencias.length} pendências`);
    const acerto = await despesa(caio, G.id, "Acerto Pix → Ana Prado", 130, { splits: fixo([[ana, 130]]) });
    check("acerto via Pix é aceito na panela encerrada", acerto.status === 200, `HTTP ${acerto.status}`);
    const depois = await ok("GET", "/api/reports/me/summary", caio.token);
    check("depois do acerto, a pendência some", !depois.pendencias.some((p) => p.groupId === G.id), `${depois.pendencias.length} pendência(s)`);
  });

  await caso("FT-15", "A", "Planejamento prévio", "Busca de local (OpenStreetMap)", async (check) => {
    const r = await req("GET", `/api/places/search?q=${encodeURIComponent("parque farroupilha porto alegre")}`, ana.token);
    check("responde 200 com sugestões", r.status === 200 && Array.isArray(r.data) && r.data.length > 0, `${r.data?.length ?? 0} sugestões`);
    check("primeira sugestão traz nome e texto pra preencher", r.data?.[0]?.nome && r.data?.[0]?.texto, r.data?.[0]?.texto ?? "-");
    const curto = await req("GET", "/api/places/search?q=ab", ana.token);
    check("menos de 3 letras não consulta (lista vazia)", curto.status === 200 && curto.data.length === 0, `${curto.data?.length}`);
  });
}

let resumoIa = "";

// ================================================================ PARTE B

async function parteB() {
  const { ana, beto, duda } = pessoas;
  // Panela aberta só pra testar o que alguém de fora consegue fazer.
  const P = await ok("POST", "/api/groups", ana.token, { nome: `Privada FT ${RUN}`, descricao: "", membrosUserIds: [beto.id] });
  await ok("POST", `/api/groups/${P.id}/invite/accept`, beto.token);
  const d = await despesa(ana, P.id, "Mercado", 60);
  const despId = d.data.id;

  const negado = (s) => s === 403 || s === 404;
  const leitura = [
    ["detalhes da panela", "GET", `/api/groups/${P.id}`],
    ["membros (e-mail e chave Pix)", "GET", `/api/groups/${P.id}/members`],
    ["lista de despesas", "GET", `/api/expenses/group/${P.id}`],
    ["saldos", "GET", `/api/reports/group/${P.id}/balances`],
    ["transferências sugeridas", "GET", `/api/reports/group/${P.id}/simplified-transactions`],
    ["relatório em PDF", "GET", `/api/reports/group/${P.id}/pdf`],
    ["rateio (rota antiga)", "GET", `/api/rateio/group/${P.id}`],
    ["planejamento", "GET", `/api/groups/${P.id}/plan`],
    ["resumo por IA", "GET", `/api/ai/group/${P.id}/summary`],
  ];
  await caso("PB-01", "B", "Permissões", "Quem não é membro não lê dados da panela", async (check) => {
    for (const [nome, m, p] of leitura) {
      const r = await req(m, p, duda.token);
      check(`bloqueado: ${nome}`, negado(r.status), `HTTP ${r.status}`);
    }
  });

  await caso("PB-02", "B", "Permissões", "Quem não é membro não altera a panela", async (check) => {
    const renomear = await req("PUT", `/api/groups/${P.id}`, duda.token, { nome: "Invadida", descricao: "" });
    check("bloqueado: renomear a panela", negado(renomear.status), `HTTP ${renomear.status}`);
    const lancar = await despesa(duda, P.id, "Intrusa", 10);
    check("bloqueado: lançar despesa", negado(lancar.status) || lancar.status === 400, `HTTP ${lancar.status}`);
    const apagarDesp = await req("DELETE", `/api/expenses/${despId}`, duda.token);
    const aindaExiste = (await ok("GET", `/api/expenses/group/${P.id}`, ana.token)).some((e) => e.id === despId);
    check("bloqueado: apagar despesa de outra panela", aindaExiste, `HTTP ${apagarDesp.status}`);
    const plano = await req("PUT", `/api/groups/${P.id}/plan`, duda.token, { dataPrevista: null, local: "x", orcamentoTotal: 1 });
    check("bloqueado: alterar o planejamento", negado(plano.status), `HTTP ${plano.status}`);
    const fim = await req("PUT", `/api/groups/${P.id}/finalize`, duda.token);
    check("bloqueado: encerrar a panela", negado(fim.status), `HTTP ${fim.status}`);
  });

  // Cada teste de "entrar" ou "excluir" usa uma panela nova: se o buraco
  // existir, ele não contamina os outros testes.
  const nova = async (nome) => {
    const g = await ok("POST", "/api/groups", ana.token, { nome: `${nome} FT ${RUN}`, descricao: "", membrosUserIds: [beto.id] });
    await ok("POST", `/api/groups/${g.id}/invite/accept`, beto.token);
    return g;
  };

  await caso("PB-03", "B", "Permissões", "Ninguém entra numa panela sem convite", async (check) => {
    const g1 = await nova("Entrar");
    const entrar = await req("POST", `/api/groups/${g1.id}/join`, duda.token);
    const m1 = await ok("GET", `/api/groups/${g1.id}/members`, ana.token);
    check("bloqueado: entrar direto como membro", !m1.some((m) => m.userId === duda.id && m.status === 1), `HTTP ${entrar.status}, ${m1.filter((m) => m.status === 1).length} ativos`);
    const g2 = await nova("Convidar");
    const convidar = await req("POST", `/api/groups/${g2.id}/members`, duda.token, { userId: duda.id });
    const m2 = await ok("GET", `/api/groups/${g2.id}/members`, ana.token);
    check("bloqueado: se convidar para a panela", !m2.some((m) => m.userId === duda.id), `HTTP ${convidar.status}, ${m2.length} membros`);
  });

  await caso("PB-04", "B", "Permissões", "Só quem criou exclui a panela", async (check) => {
    const g1 = await nova("Excluir1");
    const r1 = await req("DELETE", `/api/groups/${g1.id}`, duda.token);
    check("bloqueado: quem não é membro excluir", (await ok("GET", "/api/groups", ana.token)).some((g) => g.id === g1.id), `HTTP ${r1.status}`);
    const g2 = await nova("Excluir2");
    const r2 = await req("DELETE", `/api/groups/${g2.id}`, beto.token);
    check("bloqueado: membro que não criou excluir", (await ok("GET", "/api/groups", ana.token)).some((g) => g.id === g2.id), `HTTP ${r2.status}`);
    const r3 = await req("DELETE", `/api/groups/${g2.id}`, ana.token);
    check("quem criou consegue excluir", r3.status === 204, `HTTP ${r3.status}`);
  });

  await caso("PB-05", "B", "Permissões", "Rotas de diagnóstico não ficam abertas", async (check) => {
    // Endereço inválido de propósito: se a rota estiver aberta, não manda nada a ninguém.
    const smtp = await req("GET", "/api/auth/smtp-test?email=ninguem@example.invalid", null);
    check("bloqueado sem login: teste de envio de e-mail", smtp.status === 401 || smtp.status === 403 || smtp.status === 404, `HTTP ${smtp.status}`);
    const schema = await req("GET", "/api/db/schema-check", null);
    check("bloqueado sem login: checagem do banco", schema.status === 401 || schema.status === 403 || schema.status === 404, `HTTP ${schema.status}`);
  });
}

// ============================================================== Relatório

function commit() {
  try { return execSync("git rev-parse --short HEAD", { cwd: ROOT }).toString().trim(); } catch { return "?"; }
}

function escreverRelatorio(inicio) {
  fs.mkdirSync(OUT, { recursive: true });
  const total = casos.length;
  const ok_ = casos.filter((c) => c.passou).length;
  const checks = casos.flatMap((c) => c.checks);
  const porParte = (p) => casos.filter((c) => c.parte === p);
  const linha = (c) => `| ${c.id} | ${c.fluxo} | ${c.titulo} | ${c.passou ? "passou" : "**falhou**"} | ${c.checks.filter((k) => k.ok).length}/${c.checks.length} |`;

  let md = `# Testes funcionais da API do Panela\n\n`;
  md += `Execução de ${inicio.toLocaleString("pt-BR", { timeZone: "America/Sao_Paulo" })} (rodada \`${RUN}\`), API em \`${API}\`, código no commit \`${commit()}\`. `;
  md += `Gerado por \`panela-app/scripts/testes-funcionais.mjs\`; cada verificação compara a resposta da API com um valor esperado calculado à mão no script.\n\n`;
  md += `**Resultado:** ${ok_} de ${total} casos passaram; ${checks.filter((k) => k.ok).length} de ${checks.length} verificações.\n\n`;
  md += `## Parte A: fluxos críticos e recursos\n\n| Caso | Fluxo | O que verifica | Resultado | Verificações |\n| :-- | :-- | :-- | :-- | :-- |\n`;
  md += porParte("A").map(linha).join("\n") + "\n\n";
  md += `## Parte B: permissões (o que quem não é membro não pode fazer)\n\n| Caso | Fluxo | O que verifica | Resultado | Verificações |\n| :-- | :-- | :-- | :-- | :-- |\n`;
  md += porParte("B").map(linha).join("\n") + "\n\n";
  md += `## Detalhe de cada verificação\n\n`;
  for (const c of casos) {
    md += `### ${c.id}: ${c.titulo} (${c.passou ? "passou" : "falhou"}, ${c.ms} ms)\n\n`;
    for (const k of c.checks) md += `- ${k.ok ? "[ok]" : "[FALHOU]"} ${k.desc}${k.evid ? `: ${k.evid}` : ""}\n`;
    md += "\n";
  }
  if (resumoIa) md += `## Resumo gerado pela IA no FT-10 (evidência)\n\n> ${resumoIa.replace(/\n+/g, " ")}\n\n`;
  md += `O PDF gerado no FT-09 fica em \`relatorio-exemplo.pdf\`, nesta pasta.\n`;

  fs.writeFileSync(path.join(OUT, "relatorio.md"), md);
  fs.writeFileSync(path.join(OUT, "resultados.json"), JSON.stringify({ rodada: RUN, api: API, commit: commit(), quando: inicio.toISOString(), casos }, null, 2));
  console.log(`\n${ok_}/${total} casos passaram. Relatório: ${path.relative(ROOT, path.join(OUT, "relatorio.md"))}`);
}

const inicio = new Date();
fs.mkdirSync(OUT, { recursive: true });
try {
  await parteA();
  await parteB();
} catch (e) {
  console.error("Execução interrompida:", e.message);
}
escreverRelatorio(inicio);
process.exitCode = casos.every((c) => c.passou) ? 0 : 1;
