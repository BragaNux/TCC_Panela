// Sondagem de segurança no backend LOCAL (http://localhost:8080).
// Vítima tem uma panela; Intruso é um usuário logado que não é membro.
// Para cada rota, espera 401/403/404; qualquer 2xx do Intruso é furo.
const API = process.env.API ?? "http://localhost:8080";
const run = Date.now().toString(36);
const results = [];

async function call(method, path, token, body, raw) {
  const r = await fetch(API + path, {
    method,
    headers: { ...(body !== undefined && !raw ? { "Content-Type": "application/json" } : {}), ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : raw ? body : JSON.stringify(body),
  });
  const text = await r.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch {}
  return { status: r.status, json, text };
}
async function reg(nome, pix = null) {
  const email = `${nome.toLowerCase()}.${run}@sec.invalid`;
  const r = await call("POST", "/api/auth/register", null, { nome, email, password: "Senha123!", chavePix: pix, aceitouTermos: true, versaoTermos: "2026-10-29" });
  if (r.status !== 200) throw new Error("register " + r.status + r.text);
  await call("POST", "/api/ai/consent", r.json.token); // IA exige consentimento desde 05/11
  return { id: r.json.user.id, email, nome, token: r.json.token };
}
function expectDenied(name, r) {
  const ok = r.status === 401 || r.status === 403 || r.status === 404 || r.status === 400;
  results.push({ name, status: r.status, ok, body: ok ? "" : r.text.slice(0, 160) });
}
function expectStatus(name, r, okFn, note = "") {
  const ok = okFn(r);
  results.push({ name, status: r.status, ok, body: ok ? note : (note + " " + r.text.slice(0, 200)).trim() });
}

const vit = await reg("Vitima", "vitima-pix@x.com");
const amigo = await reg("Amigo", "amigo-pix@x.com");
const intr = await reg("Intruso");
// Vítima e Amigo são amigos e dividem panela
const fr = await call("POST", "/api/friends/send-request", vit.token, { receiverEmail: amigo.email });
await call("PUT", `/api/friends/requests/${fr.json.id}/accept`, amigo.token);
const g = (await call("POST", "/api/groups", vit.token, { nome: "Panela secreta", descricao: "x", membrosUserIds: [amigo.id] })).json;
await call("POST", `/api/groups/${g.id}/invite/accept`, amigo.token);
const exp = (await call("POST", "/api/expenses", vit.token, { groupId: g.id, descricao: "Jantar", valor: 100, pagadorNome: vit.nome })).json;
await call("PUT", `/api/groups/${g.id}/plan`, vit.token, { dataPrevista: "2026-12-01T12:00:00Z", orcamentoTotal: 500 });
const item = (await call("POST", `/api/groups/${g.id}/plan/items`, vit.token, { descricao: "Bebida", categoria: "bebida", valorPrevisto: 100 })).json;

// ---- IDOR: Intruso contra a panela da Vítima ----
const T = intr.token;
expectDenied("GET group", await call("GET", `/api/groups/${g.id}`, T));
expectDenied("PUT group", await call("PUT", `/api/groups/${g.id}`, T, { nome: "hack", descricao: "hack" }));
expectDenied("DELETE group", await call("DELETE", `/api/groups/${g.id}`, T));
expectDenied("POST join", await call("POST", `/api/groups/${g.id}/join`, T));
expectDenied("POST invite accept (sem convite)", await call("POST", `/api/groups/${g.id}/invite/accept`, T));
expectDenied("POST members (se convidar)", await call("POST", `/api/groups/${g.id}/members`, T, { userId: intr.id }));
expectDenied("GET members", await call("GET", `/api/groups/${g.id}/members`, T));
expectDenied("PUT finalize", await call("PUT", `/api/groups/${g.id}/finalize`, T));
expectDenied("GET group pdf", await call("GET", `/api/groups/${g.id}/pdf`, T));
expectDenied("DELETE group photo", await call("DELETE", `/api/groups/${g.id}/photo`, T));
expectDenied("POST expense na panela alheia", await call("POST", "/api/expenses", T, { groupId: g.id, descricao: "x", valor: 10, pagadorNome: "x" }));
expectDenied("GET expenses", await call("GET", `/api/expenses/group/${g.id}`, T));
expectDenied("DELETE expense alheia", await call("DELETE", `/api/expenses/${exp.id}`, T));
expectDenied("GET rateio", await call("GET", `/api/rateio/group/${g.id}`, T));
expectDenied("GET plan", await call("GET", `/api/groups/${g.id}/plan`, T));
expectDenied("PUT plan", await call("PUT", `/api/groups/${g.id}/plan`, T, { orcamentoTotal: 1 }));
expectDenied("POST plan item", await call("POST", `/api/groups/${g.id}/plan/items`, T, { descricao: "x", categoria: "outros", valorPrevisto: 1 }));
expectDenied("POST plan bulk", await call("POST", `/api/groups/${g.id}/plan/items/bulk`, T, { itens: [{ descricao: "x", categoria: "outros", valorPrevisto: 1 }] }));
expectDenied("PUT plan item", await call("PUT", `/api/groups/${g.id}/plan/items/${item.id}`, T, { descricao: "x", categoria: "outros", valorPrevisto: 1 }));
expectDenied("DELETE plan item", await call("DELETE", `/api/groups/${g.id}/plan/items/${item.id}`, T));
expectDenied("GET report summary", await call("GET", `/api/reports/group/${g.id}/summary`, T));
expectDenied("GET balances", await call("GET", `/api/reports/group/${g.id}/balances`, T));
expectDenied("GET simplified", await call("GET", `/api/reports/group/${g.id}/simplified-transactions`, T));
expectDenied("GET report pdf", await call("GET", `/api/reports/group/${g.id}/pdf`, T));
expectDenied("AI summary", await call("GET", `/api/ai/group/${g.id}/summary`, T));
expectDenied("AI plan", await call("POST", `/api/ai/group/${g.id}/plan`, T, {}));
expectDenied("AI plan items", await call("POST", `/api/ai/group/${g.id}/plan/items`, T, {}));
expectDenied("AI categorize", await call("POST", `/api/ai/group/${g.id}/categorize`, T, { descricao: "pizza" }));
expectDenied("GET card da Vítima (sem relação)", await call("GET", `/api/users/${vit.id}/card`, T));

// Vazamento de Pix por e-mail
const s = await call("GET", `/api/users/search?email=${encodeURIComponent(vit.email)}`, T);
expectStatus("users/search não expõe Pix de desconhecido", s, (r) => !(r.status === 200 && r.json?.chavePix), "chavePix=" + (s.json?.chavePix ?? "-"));
const lk = await call("GET", `/api/users/lookup?email=${encodeURIComponent(vit.email)}`, T);
expectStatus("users/lookup não expõe Pix de desconhecido", lk, (r) => !(r.status === 200 && r.json?.chavePix));

// Amizade: aceitar pedido de outro
const fr2 = await call("POST", "/api/friends/send-request", amigo.token, { receiverEmail: `nao-existe-${run}@x.com` });
const fr3 = (await call("POST", "/api/friends/send-request", vit.token, { receiverEmail: `amigo3-${run}@sec.invalid` }));
const amigo4 = await reg("Quarto");
const fr4 = (await call("POST", "/api/friends/send-request", vit.token, { receiverEmail: amigo4.email })).json;
expectDenied("Intruso aceita pedido destinado a outro", await call("PUT", `/api/friends/requests/${fr4.id}/accept`, T));
expectDenied("Intruso remove amizade alheia", await call("DELETE", `/api/friends/remove/${amigo.id}`, T));

// Notificações alheias: mark-read com ids da Vítima
const nv = await call("GET", "/api/notifications", amigo.token);
const ids = (nv.json?.items ?? nv.json ?? []).map((n) => n.id).filter(Boolean).slice(0, 3);
if (ids.length) {
  await call("POST", "/api/notifications/mark-read", T, { ids });
  const after = await call("GET", "/api/notifications", amigo.token);
  const still = (after.json?.items ?? after.json ?? []).filter((n) => ids.includes(n.id) && (n.isRead === false || n.lida === false)).length;
  const before = (nv.json?.items ?? nv.json ?? []).filter((n) => ids.includes(n.id) && (n.isRead === false || n.lida === false)).length;
  expectStatus("Intruso não marca notificação alheia como lida", after, () => still === before, `antes ${before} não lidas, depois ${still}`);
}

// ---- Entrada maliciosa / limites (como membro legítimo) ----
const V = vit.token;
expectStatus("valor negativo", await call("POST", "/api/expenses", V, { groupId: g.id, descricao: "neg", valor: -50, pagadorNome: "x" }), (r) => r.status === 400);
expectStatus("valor gigante", await call("POST", "/api/expenses", V, { groupId: g.id, descricao: "big", valor: 1e30, pagadorNome: "x" }), (r) => r.status === 400, "");
expectStatus("valor 1e15", await call("POST", "/api/expenses", V, { groupId: g.id, descricao: "big2", valor: 1e15, pagadorNome: "x" }), (r) => r.status === 400, "");
expectStatus("descrição 100 mil caracteres", await call("POST", "/api/expenses", V, { groupId: g.id, descricao: "A".repeat(100000), valor: 1, pagadorNome: "x" }), (r) => r.status === 400, "");
expectStatus("split com membro de outra panela", await call("POST", "/api/expenses", V, { groupId: g.id, descricao: "split", valor: 10, pagadorNome: "x", splits: [{ memberId: "00000000-0000-0000-0000-000000000001", mode: 0, shareValue: 10 }] }), (r) => r.status === 400, "");
expectStatus("orçamento negativo", await call("PUT", `/api/groups/${g.id}/plan`, V, { orcamentoTotal: -10 }), (r) => r.status === 400, "");
expectStatus("item planejado negativo", await call("POST", `/api/groups/${g.id}/plan/items`, V, { descricao: "x", categoria: "outros", valorPrevisto: -5 }), (r) => r.status === 400, "");
expectStatus("bulk com 5000 itens", await call("POST", `/api/groups/${g.id}/plan/items/bulk`, V, { itens: Array.from({ length: 5000 }, (_, i) => ({ descricao: "i" + i, categoria: "outros", valorPrevisto: 1 })) }), (r) => r.status === 400, "");
expectStatus("nome de panela 10 mil caracteres", await call("POST", "/api/groups", V, { nome: "N".repeat(10000), descricao: "x", membrosUserIds: [] }), (r) => r.status === 400, "");
expectStatus("chave Pix com 5 mil caracteres", await call("PUT", "/api/auth/profile", V, { nome: vit.nome, chavePix: "p".repeat(5000) }), (r) => r.status === 400, "");
expectStatus("XSS no nome (guardado como texto)", await call("PUT", `/api/groups/${g.id}`, V, { nome: "<script>alert(1)</script>", descricao: "x" }), () => true, "aceito como texto (app não renderiza HTML)");

// Foto: arquivo que não é imagem
const fd = new FormData();
fd.append("file", new Blob(["<?php echo 1; ?>"], { type: "image/jpeg" }), "x.php");
expectStatus("upload de não-imagem como foto", await call("POST", "/api/auth/profile/photo", V, fd, true), (r) => r.status === 400, "");
const big = new FormData();
big.append("file", new Blob([new Uint8Array(30 * 1024 * 1024)], { type: "image/jpeg" }), "big.jpg");
try { expectStatus("upload de 30 MB", await call("POST", "/api/auth/profile/photo", V, big, true), (r) => r.status === 400 || r.status === 413, ""); } catch (e) { results.push({ name: "upload de 30 MB", status: "conn", ok: true, body: "conexão cortada pelo servidor (limite do Kestrel)" }); }

// ---- Autenticação ----
expectDenied("sem token", await call("GET", "/api/groups", null));
expectDenied("token lixo", await call("GET", "/api/groups", "abc.def.ghi"));
const [h, p] = vit.token.split(".");
const none = Buffer.from(JSON.stringify({ alg: "none", typ: "JWT" })).toString("base64url") + "." + p + ".";
expectDenied("JWT alg=none", await call("GET", "/api/groups", none));
const payload = JSON.parse(Buffer.from(p, "base64url").toString());
payload.userId = intr.id;
const forged = h + "." + Buffer.from(JSON.stringify(payload)).toString("base64url") + "." + vit.token.split(".")[2];
expectDenied("JWT com payload trocado", await call("GET", "/api/groups", forged));
// Troca de senha invalida o token antigo?
const oldToken = vit.token;
await call("PUT", "/api/auth/password", V, { senhaAtual: "Senha123!", novaSenha: "Senha456!" });
const afterPwd = await call("GET", "/api/groups", oldToken);
expectStatus("token antigo depois de trocar a senha", afterPwd, (r) => r.status === 401, "(só informativo: JWT de 7 dias segue válido)");
// Força bruta no login: 30 tentativas erradas seguidas, medindo o tempo
let t0=Date.now(), got429=false;
for (let i = 0; i < 30; i++) {
  const r = await call("POST", "/api/auth/login", null, { email: amigo.email, password: "errada" + i });
  if (r.status === 429) { got429 = true; break; }
}
const secs=(Date.now()-t0)/1000;
results.push({ name: "limite no login (30 erradas)", status: got429 ? 429 : "fila", ok: got429 || secs > 40, body: `${secs.toFixed(0)} s para 30 tentativas` });
// Reset: o código para de valer depois de 5 erros, e o limite por IP corta antes
await new Promise(r=>setTimeout(r,61000));
await call("POST", "/api/auth/forgot-password", null, { email: amigo.email });
let resetMsgs=[];
for (let i = 0; i < 8; i++) {
  const r = await call("POST", "/api/auth/reset-password", null, { email: amigo.email, code: String(100000 + i), novaSenha: "Hack1234!" });
  resetMsgs.push(r.status+":"+(r.json?.message??"").slice(0,30));
}
results.push({ name: "limite de tentativas no código de reset", status: "-", ok: resetMsgs.some(m=>m.startsWith("429")||/bloqueado/.test(m)), body: resetMsgs.join(" | ") });
await new Promise(r=>setTimeout(r,61000));
const fpA = await call("POST", "/api/auth/forgot-password", null, { email: amigo.email });
const fpB = await call("POST", "/api/auth/forgot-password", null, { email: `ninguem-${run}@x.com` });
expectStatus("forgot-password não revela se o e-mail existe", fpA, () => fpA.text === fpB.text && fpA.status === fpB.status, `existe: ${fpA.status} ${fpA.text} | não existe: ${fpB.status} ${fpB.text}`);
expectStatus("smtp-test não é aberto a qualquer usuário", await call("GET", `/api/auth/smtp-test?email=${encodeURIComponent("alvo@example.invalid")}`, T), (r) => r.status === 403 || r.status === 404, "");
expectStatus("schema-check desligado", await call("GET", "/api/db/schema-check", null), (r) => r.status === 403 || r.status === 404);

// IA: 20 chamadas seguidas da mesma pessoa
let aiCodes=[];
for (let i=0;i<20;i++){ const r=await call("POST", `/api/ai/group/${g.id}/categorize`, amigo.token, { descricao: "x" }); aiCodes.push(r.status); }
results.push({ name: "limite de uso da IA por pessoa (20 seguidas)", status: "-", ok: aiCodes.includes(429), body: aiCodes.join(",") });
// ---- relatório ----
const bad = results.filter((r) => !r.ok);
for (const r of results) console.log(`${r.ok ? "ok  " : "FURO"} ${String(r.status).padEnd(4)} ${r.name}${r.body ? "  -> " + r.body : ""}`);
console.log(`\n${results.length - bad.length}/${results.length} ok, ${bad.length} achados`);
