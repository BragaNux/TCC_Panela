// Exatidão do resumo por IA (comentário do orientador, 05/11: o FT-10 só
// confere que o resumo cita as pessoas, não se os valores estão certos).
//
// Cria N panelas com despesas aleatórias no backend LOCAL, pede o resumo e
// confere cada valor em reais citado no texto contra o cálculo do sistema
// (saldos e transferências do acerto sugerido). Um resumo é "exato" quando
// todo valor citado bate com um valor calculado (tolerância de 1 centavo) e
// não cita valor inexistente.
//
//   PANELA_API=http://<ip>:8080 node scripts/teste-exatidao-ia.mjs 10
const API = process.env.PANELA_API ?? "http://localhost:8080";
const N = Number(process.argv[2] ?? 10);
const run = Date.now().toString(36);

async function call(m, p, t, b, tent = 0) {
  const r = await fetch(API + p, {
    method: m,
    headers: { "Content-Type": "application/json", ...(t ? { Authorization: `Bearer ${t}` } : {}) },
    body: b === undefined ? undefined : JSON.stringify(b),
  });
  const text = await r.text();
  // Limite de taxa (auth 20/min por IP, IA 15/min por usuário): espera e tenta de novo.
  if (r.status === 429 && tent < 10) {
    await new Promise((ok) => setTimeout(ok, 15000));
    return call(m, p, t, b, tent + 1);
  }
  if (!r.ok) throw new Error(`${m} ${p} -> ${r.status} ${text}`);
  return text ? JSON.parse(text) : null;
}
const nomes = ["Ana Lima", "Bruno Costa", "Carla Dias", "Diego Rocha", "Elisa Prado"];
const descr = ["Mercado", "Gasolina", "Pizza", "Aluguel da casa", "Bebidas", "Carvão", "Ingressos", "Uber"];
const rnd = (a, b) => a + Math.floor(Math.random() * (b - a + 1));

async function reg(nome, i, k) {
  const r = await call("POST", "/api/auth/register", null, {
    nome, email: `ia${k}.${i}.${run}@exatidao.invalid`, password: "Senha123!", aceitouTermos: true, versaoTermos: "2026-10-29",
  });
  await call("POST", "/api/ai/consent", r.token); // IA exige consentimento desde 05/11
  return { id: r.user.id, nome, token: r.token };
}

function valores(texto) {
  // "R$ 1.234,56", "R$ 60", "R$60,00", "60 reais"
  const out = [];
  for (const m of texto.matchAll(/R\$\s?([\d.]+(?:,\d{1,2})?)|(\d+(?:,\d{1,2})?)\s+reais/g)) {
    const s = (m[1] ?? m[2]).replace(/\./g, "").replace(",", ".");
    out.push(Number(s));
  }
  return out;
}

const linhas = [];
let exatos = 0, citados = 0, certos = 0, reservas = 0, completos = 0;
for (let k = 0; k < N; k++) {
  const qtd = rnd(3, 5);
  const pessoas = [];
  for (let i = 0; i < qtd; i++) pessoas.push(await reg(nomes[i], i, k));
  const [dono, ...outros] = pessoas;
  for (const o of outros) {
    const fr = await call("POST", "/api/friends/send-request", dono.token, { receiverEmail: `ia${k}.${pessoas.indexOf(o)}.${run}@exatidao.invalid` });
    await call("PUT", `/api/friends/requests/${fr.id}/accept`, o.token);
  }
  const g = await call("POST", "/api/groups", dono.token, { nome: `Cenário ${k + 1}`, descricao: "Teste de exatidão do resumo", membrosUserIds: outros.map((o) => o.id) });
  for (const o of outros) await call("POST", `/api/groups/${g.id}/invite/accept`, o.token);
  const nDesp = rnd(2, 5);
  for (let d = 0; d < nDesp; d++) {
    const pagador = pessoas[rnd(0, qtd - 1)];
    await call("POST", "/api/expenses", pagador.token, {
      groupId: g.id, descricao: descr[rnd(0, descr.length - 1)], valor: rnd(20, 400) + rnd(0, 99) / 100, pagadorNome: pagador.nome,
    });
  }
  const saldos = await call("GET", `/api/reports/group/${g.id}/balances`, dono.token);
  const trans = await call("GET", `/api/reports/group/${g.id}/simplified-transactions`, dono.token);
  const esperados = [
    ...Object.values(saldos).map((v) => Math.abs(Number(v))),
    ...trans.map((t) => Number(t.valor)),
  ].filter((v) => v > 0.004);
  const { summary } = await call("GET", `/api/ai/group/${g.id}/summary`, dono.token);
  const cit = valores(summary);
  const ok = cit.map((v) => esperados.some((e) => Math.abs(e - v) < 0.011));
  citados += cit.length;
  certos += ok.filter(Boolean).length;
  const exato = cit.length > 0 && ok.every(Boolean);
  if (exato) exatos++;
  // Texto reserva (sem IA) começa com "Resumo:", "Recebem:" ou "Pagam:".
  const semIa = /^(Resumo:|Recebem:|Pagam:)/.test(summary.trim());
  if (semIa) reservas++;
  // Completude: toda pessoa com saldo diferente de zero aparece pelo nome?
  const comSaldo = pessoas.filter((p) => Math.abs(Number(saldos[p.id] ?? 0)) > 0.004);
  const faltando = comSaldo.filter((p) => !summary.includes(p.nome.split(" ")[0])).map((p) => p.nome);
  if (faltando.length === 0) completos++;
  linhas.push({ cenario: k + 1, pessoas: qtd, despesas: nDesp, comSaldo: comSaldo.length, citados: cit.length, corretos: ok.filter(Boolean).length, exato, semIa, faltando, esperados, resumo: summary });
  console.log(`${exato ? "EXATO" : "ERRO "} cenário ${k + 1}: ${qtd} pessoas, ${nDesp} despesas, ${ok.filter(Boolean).length}/${cit.length} valores certos${faltando.length ? `, sem citar: ${faltando.join(", ")}` : ""}${semIa ? " [SEM IA]" : ""}`);
  if (!exato) console.log(`  esperados: ${esperados.map((v) => v.toFixed(2)).join(", ")}\n  resumo: ${summary}`);
}
console.log(`\n${exatos}/${N} resumos exatos; ${certos}/${citados} valores citados corretos; ${completos}/${N} citam todos com saldo; ${reservas} sem IA.`);
const fs = await import("node:fs");
fs.writeFileSync(new URL(`../../avaliacao/ia-exatidao/${process.env.SAIDA ?? "resultados"}.json`, import.meta.url), JSON.stringify({ data: new Date().toISOString(), modelo: "claude-haiku-5-5", N, exatos, citados, certos, completos, reservas, linhas }, null, 2));
