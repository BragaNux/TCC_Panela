// Prepara o cenário do teste de usabilidade num banco separado (panela_teste),
// sem tocar nos dados de desenvolvimento (panela_db).
//
//   node scripts/teste-usabilidade.mjs reset    -> zera panela_teste e recria o cenário
//   node scripts/teste-usabilidade.mjs voltar   -> religa a API no banco de desenvolvimento
//
// No servidor (sem apagar nada): uma conta por participante, cada uma com os
// próprios amigos e a própria panela, então ninguém herda o que o anterior fez
// e não precisa resetar entre sessões:
//
//   PANELA_API=https://api.panela.host:9443 node scripts/teste-usabilidade.mjs servidor 6
//   -> cartões p1@panela.test ... p6@panela.test, senha teste123
//
// Rodar a partir de panela-app/, com o Docker Desktop aberto.

import { execSync } from "node:child_process";

const API = process.env.PANELA_API ?? "http://localhost:8080";
const COMPOSE = "docker compose -f docker-compose.dev.yml";
const DB_TESTE = "postgresql://postgres:postgres@postgres:5432/panela_teste";
const SENHA = "teste123";

const sh = (cmd, env = {}) =>
  execSync(cmd, { stdio: "inherit", env: { ...process.env, ...env } });

async function esperarApi() {
  for (let i = 0; i < 60; i++) {
    try {
      const r = await fetch(`${API}/api/groups`);
      if (r.status === 401) return;
    } catch {}
    await new Promise((r) => setTimeout(r, 2000));
  }
  throw new Error("A API não respondeu em 2 minutos (veja: docker logs panela-api-dev)");
}

async function chamar(metodo, caminho, token, corpo) {
  const r = await fetch(`${API}${caminho}`, {
    method: metodo,
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: corpo === undefined ? undefined : JSON.stringify(corpo),
  });
  const texto = await r.text();
  if (!r.ok) throw new Error(`${metodo} ${caminho} -> ${r.status}: ${texto}`);
  return texto ? JSON.parse(texto) : null;
}

async function registrar(nome, email, chavePix = null) {
  const r = await chamar("POST", "/api/auth/register", null, { nome, email, password: SENHA, chavePix, aceitouTermos: true, versaoTermos: "2026-10-29" });
  return { id: r.user.id, nome, email, token: r.token };
}

async function tornarAmigos(remetente, destinatario) {
  const req = await chamar("POST", "/api/friends/send-request", remetente.token, { receiverEmail: destinatario.email });
  await chamar("PUT", `/api/friends/requests/${req.id}/accept`, destinatario.token);
}

async function despesa(pagador, grupoId, descricao, valor) {
  await chamar("POST", "/api/expenses", pagador.token, {
    groupId: grupoId, descricao, valor, pagadorNome: pagador.nome,
  });
}

async function reset() {
  console.log("1/4 Recriando o banco panela_teste...");
  sh(`docker exec panela-postgres-dev psql -U postgres -q -c "DROP DATABASE IF EXISTS panela_teste WITH (FORCE);" -c "CREATE DATABASE panela_teste;"`);

  console.log("2/4 Religando a API no banco de teste (migrations rodam sozinhas)...");
  sh(`${COMPOSE} up -d api`, { DATABASE_URL: DB_TESTE });
  sh(`docker restart panela-api-dev`);
  await esperarApi();

  console.log("3/4 Criando pessoas e amizades...");
  const voce = await registrar("Alex Souza", "participante@panela.test");
  const bruna = await registrar("Bruna Lima", "bruna@panela.test", "bruna@panela.test");
  const caio = await registrar("Caio Rocha", "caio@panela.test", "caio@panela.test");
  const duda = await registrar("Duda Alves", "duda@panela.test");
  for (const amigo of [bruna, caio, duda]) await tornarAmigos(amigo, voce);
  await tornarAmigos(bruna, caio);

  console.log("4/4 Criando a panela com despesas e uma pendência...");
  const grupo = await chamar("POST", "/api/groups", bruna.token, {
    nome: "Aniversário da Bruna",
    descricao: "Festa em casa no sábado, umas 10 pessoas.",
    membrosUserIds: [voce.id, caio.id],
  });
  await chamar("POST", `/api/groups/${grupo.id}/invite/accept`, voce.token);
  await chamar("POST", `/api/groups/${grupo.id}/invite/accept`, caio.token);
  await despesa(bruna, grupo.id, "Bolo e salgados", 300);
  await despesa(caio, grupo.id, "Refrigerantes", 60);
  await chamar("POST", "/api/notifications/mark-read", voce.token, { ids: null });

  const resumo = await chamar("GET", "/api/reports/me/summary", voce.token);
  console.log(`\nPronto. Saldo do participante: R$ ${resumo.saldoLiquido} (esperado: -120).`);
  console.log("Cartão do participante: participante@panela.test / teste123");
}

/** Cenário de um participante no servidor (contas com sufixo .pN). */
async function cenarioServidor(n) {
  const email = (quem) => (quem === "p" ? `p${n}@panela.test` : `${quem}.p${n}@panela.test`);
  const voce = await registrar("Alex Souza", email("p"));
  const bruna = await registrar("Bruna Lima", email("bruna"), email("bruna"));
  const caio = await registrar("Caio Rocha", email("caio"), email("caio"));
  const duda = await registrar("Duda Alves", email("duda"));
  for (const amigo of [bruna, caio, duda]) await tornarAmigos(amigo, voce);
  await tornarAmigos(bruna, caio);

  const grupo = await chamar("POST", "/api/groups", bruna.token, {
    nome: "Aniversário da Bruna",
    descricao: "Festa em casa no sábado, umas 10 pessoas.",
    membrosUserIds: [voce.id, caio.id],
  });
  await chamar("POST", `/api/groups/${grupo.id}/invite/accept`, voce.token);
  await chamar("POST", `/api/groups/${grupo.id}/invite/accept`, caio.token);
  await despesa(bruna, grupo.id, "Bolo e salgados", 300);
  await despesa(caio, grupo.id, "Refrigerantes", 60);
  await chamar("POST", "/api/notifications/mark-read", voce.token, { ids: null });
  const resumo = await chamar("GET", "/api/reports/me/summary", voce.token);
  return { email: email("p"), saldo: resumo.saldoLiquido };
}

async function servidor(quantos) {
  if (!process.env.PANELA_API) throw new Error("Defina PANELA_API (ex.: https://api.panela.host:9443).");
  console.log(`Preparando ${quantos} participantes em ${API}...`);
  for (let n = 1; n <= quantos; n++) {
    try {
      const r = await cenarioServidor(n);
      console.log(`P${n}: ${r.email} / ${SENHA}  saldo R$ ${r.saldo} (esperado -120)`);
    } catch (e) {
      if (String(e.message).includes("já cadastrado")) console.log(`P${n}: p${n}@panela.test já existe, mantido como está.`);
      else throw e;
    }
  }
}

async function voltar() {
  console.log("Religando a API no banco de desenvolvimento (panela_db)...");
  sh(`${COMPOSE} up -d api`, { DATABASE_URL: "" });
  sh(`docker restart panela-api-dev`);
  await esperarApi();
  console.log("Pronto.");
}

const comando = process.argv[2];
if (comando === "reset") await reset();
else if (comando === "voltar") await voltar();
else if (comando === "servidor") await servidor(Number(process.argv[3] ?? 6));
else {
  console.log("Uso: node scripts/teste-usabilidade.mjs reset | voltar | servidor [N]");
  process.exit(1);
}
