// Teste de carga só de leitura contra a API (padrão: a VM da AMF). Usa uma
// conta de teste sem uso (p15). Degraus de concorrência; para sozinho se o
// erro passar de 5% ou o p95 passar de 5 s num degrau.
//   node scripts/teste-carga.mjs              (degraus 5,10,25,50,100; 20 s cada)
//   STEPS=200 STEP_SECONDS=15 node scripts/teste-carga.mjs
const API = process.env.API ?? "https://api.panela.host:9443";
const STEP_SECONDS = Number(process.env.STEP_SECONDS ?? 20);
const STEPS = (process.env.STEPS ?? "5,10,25,50,100").split(",").map(Number);

async function login() {
  const r = await fetch(`${API}/api/auth/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email: "p15@panela.test", password: "teste123" }),
  });
  if (!r.ok) throw new Error(`login ${r.status}`);
  return (await r.json()).token;
}

const token = await login();
const H = { Authorization: `Bearer ${token}` };
const groups = await (await fetch(`${API}/api/groups`, { headers: H })).json();
const gid = groups[0]?.id;
// Mistura parecida com abrir o app: início, lista de panelas, uma panela.
const routes = [
  ["health", "/api/health", false],
  ["me/summary", "/api/reports/me/summary", true],
  ["groups", "/api/groups", true],
  ["group", `/api/groups/${gid}`, true],
  ["expenses", `/api/expenses/group/${gid}`, true],
  ["balances", `/api/reports/group/${gid}/balances`, true],
  ["simplified", `/api/reports/group/${gid}/simplified-transactions`, true],
];

function pct(arr, p) {
  if (!arr.length) return 0;
  const s = [...arr].sort((a, b) => a - b);
  return s[Math.min(s.length - 1, Math.floor((p / 100) * s.length))];
}

const summary = [];
for (const conc of STEPS) {
  const lat = [];
  const perRoute = {};
  let errors = 0;
  let total = 0;
  const statuses = {};
  const end = Date.now() + STEP_SECONDS * 1000;
  async function worker(i) {
    let k = i;
    while (Date.now() < end) {
      const [name, path, auth] = routes[k++ % routes.length];
      const t0 = performance.now();
      try {
        const r = await fetch(API + path, { headers: auth ? H : {} });
        await r.arrayBuffer();
        statuses[r.status] = (statuses[r.status] ?? 0) + 1;
        if (r.status >= 500 || r.status === 429) errors++;
      } catch {
        errors++;
        statuses.conn = (statuses.conn ?? 0) + 1;
      }
      const ms = performance.now() - t0;
      lat.push(ms);
      (perRoute[name] ??= []).push(ms);
      total++;
    }
  }
  const t0 = Date.now();
  await Promise.all(Array.from({ length: conc }, (_, i) => worker(i)));
  const secs = (Date.now() - t0) / 1000;
  const row = {
    concorrencia: conc,
    req: total,
    rps: +(total / secs).toFixed(1),
    erros: errors,
    erroPct: +((errors / Math.max(total, 1)) * 100).toFixed(2),
    p50: Math.round(pct(lat, 50)),
    p95: Math.round(pct(lat, 95)),
    p99: Math.round(pct(lat, 99)),
    max: Math.round(Math.max(...lat)),
    statuses,
    rotaP95: Object.fromEntries(Object.entries(perRoute).map(([k, v]) => [k, Math.round(pct(v, 95))])),
  };
  summary.push(row);
  console.log(JSON.stringify(row));
  if (row.erroPct > 5 || row.p95 > 5000) {
    console.log(`PARADA: degrau ${conc} passou do limite (erro ${row.erroPct}%, p95 ${row.p95} ms).`);
    break;
  }
  await new Promise((r) => setTimeout(r, 5000)); // respiro entre degraus
}
// Depois do teste: a API continua respondendo normal?
const t = performance.now();
const h = await fetch(`${API}/api/groups`, { headers: H });
console.log(`pós-teste: /api/groups ${h.status} em ${Math.round(performance.now() - t)} ms`);
