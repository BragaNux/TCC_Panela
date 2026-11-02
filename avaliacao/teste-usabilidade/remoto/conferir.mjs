// Confere no servidor da AMF o que cada participante remoto fez com a conta
// pN@panela.test (sessões pelo Google Forms, sem moderador).
//
//   node avaliacao/teste-usabilidade/remoto/conferir.mjs 2 3 4 5 6
//
// Precisa da VPN da AMF (lê o banco por SSH, só leitura). Gera
// `conferencia.md` nesta pasta. O que o banco mostra:
//   T1 entrar: primeiro registro do aparelho (push) da conta;
//   T2 panela nova com Caio e Duda (horário de criação);
//   T3 planejamento com orçamento de R$ 600 e reserva de R$ 200 (horários);
//   T4 despesa de R$ 90 no "Aniversário da Bruna" (horário);
//   T8 chave Pix alex@email.com no perfil (sem horário no banco).
// T5, T6 e T7 não deixam rastro no banco: são conferidas pelas respostas de
// verificação do Forms (valor e pessoa, frase do resumo, código Pix colado).
// Os intervalos entre os horários são estimativas do tempo das tarefas, não
// cronometragem (ver Método).

import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SSH = process.env.PANELA_SSH ?? "usuario@192.168.49.54";
const aqui = path.dirname(fileURLToPath(import.meta.url));
const numeros = process.argv.slice(2).map(Number).filter((n) => n > 0);
if (numeros.length === 0) {
  console.log("Uso: node conferir.mjs 2 3 4 ...  (números das contas pN)");
  process.exit(1);
}

function sql(query) {
  const out = execFileSync(
    "ssh",
    ["-o", "BatchMode=yes", "-o", "ConnectTimeout=10", SSH, "docker exec -i panela-postgres psql -U panela panela_db -tA"],
    { input: query, encoding: "utf8" },
  );
  return out.trim();
}

// Uma consulta por participante, devolvendo JSON.
function consulta(n) {
  const email = `p${n}@panela.test`;
  return `
with u as (select "Id", "ChavePix", "CreatedAt" from "Users" where lower("Email") = '${email}'),
login as (select min(d."CreatedAt") as em from "DeviceTokens" d join u on d."UserId" = u."Id"),
nova as (
  select g."Id", g."Nome", g."CreatedAt" from "Groups" g join u on g."CreatorId" = u."Id"
  where g."Nome" <> 'Aniversário da Bruna' order by g."CreatedAt" desc limit 1),
convidados as (
  select string_agg(x."Nome", ', ' order by x."Nome") as nomes from "Members" m
  join "Users" x on x."Id" = m."UserId" join nova on m."GroupId" = nova."Id"
  where x."Id" <> (select "Id" from u)),
plano as (select p."OrcamentoTotal", p."DataPrevista", p."AtualizadoEm" from "PlanosEvento" p join nova on p."GroupId" = nova."Id"),
reserva as (select i."ValorPrevisto", i."Descricao", i."CriadoEm" from "ItensPlanejados" i join nova on i."GroupId" = nova."Id"
  where i."ValorPrevisto" = 200 order by i."CriadoEm" limit 1),
aniv as (select g."Id" from "Groups" g join "Members" m on m."GroupId" = g."Id" join u on m."UserId" = u."Id"
  where g."Nome" = 'Aniversário da Bruna' limit 1),
despesa as (select e."Amount", e."Descricao", e."CreatedAt" from "Expenses" e join aniv on e."GroupId" = aniv."Id"
  join u on e."PayerId" = u."Id" where e."Amount" = 90 order by e."CreatedAt" limit 1),
-- Planejamento em qualquer outra panela da conta (a pessoa pode ter planejado na panela errada).
outros as (select string_agg(g."Nome" || ': orçamento ' || coalesce(p."OrcamentoTotal"::text, '-') || ', reservas '
    || coalesce((select string_agg(i."ValorPrevisto"::text, '+') from "ItensPlanejados" i where i."GroupId" = g."Id"), '-'), '; ')
  as txt from "Groups" g join "Members" m on m."GroupId" = g."Id" join u on m."UserId" = u."Id"
  left join "PlanosEvento" p on p."GroupId" = g."Id" where g."Id" not in (select "Id" from nova)
  and (p."GroupId" is not null or exists (select 1 from "ItensPlanejados" i where i."GroupId" = g."Id")))
select json_build_object(
  'outrosPlanos', (select txt from outros),
  'existe', (select count(*) from u) > 0,
  'pix', (select "ChavePix" from u),
  'login', (select em from login),
  'panela', (select "Nome" from nova), 'panelaEm', (select "CreatedAt" from nova),
  'convidados', (select nomes from convidados),
  'orcamento', (select "OrcamentoTotal" from plano), 'dataEvento', (select "DataPrevista" from plano),
  'planoEm', (select "AtualizadoEm" from plano),
  'reserva', (select "ValorPrevisto" from reserva), 'reservaNome', (select "Descricao" from reserva),
  'reservaEm', (select "CriadoEm" from reserva),
  'todasReservas', (select string_agg(i."Descricao" || ' ' || i."ValorPrevisto"::text || ' em '
    || to_char(i."CriadoEm" at time zone 'America/Sao_Paulo', 'DD/MM HH24:MI'), '; ' order by i."CriadoEm")
    from "ItensPlanejados" i join nova on i."GroupId" = nova."Id"),
  'despesa', (select "Amount" from despesa), 'despesaNome', (select "Descricao" from despesa),
  'despesaEm', (select "CreatedAt" from despesa),
  -- Todas as despesas da pessoa no Aniversário (a de R$ 90 pode ter saído com outro valor).
  'despesasAniv', (select string_agg(e."Descricao" || ' R$ ' || e."Amount"::text || ' em '
    || to_char(e."CreatedAt" at time zone 'America/Sao_Paulo', 'DD/MM HH24:MI'), '; ' order by e."CreatedAt")
    from "Expenses" e join aniv on e."GroupId" = aniv."Id" join u on e."PayerId" = u."Id"));`;
}

// O Postgres devolve "2026-10-30T00:15:28.85+00:00"; sem fuso, é UTC.
const data = (iso) => new Date(/[zZ]$|[+-]\d\d:?\d\d$/.test(iso) ? iso : iso + "Z");
const fmtHora = (iso) =>
  iso ? data(iso).toLocaleString("pt-BR", { timeZone: "America/Sao_Paulo", day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit" }) : "-";
const seg = (a, b) => (a && b ? Math.round((data(b) - data(a)) / 1000) : null);
const ok = (b) => (b ? "sim" : "não");

const linhas = [];
for (const n of numeros) {
  let r;
  try {
    r = JSON.parse(sql(consulta(n)));
  } catch (e) {
    console.error(`P${n}: não consegui consultar (${e.message.split("\n")[0]}). A VPN está ligada?`);
    process.exit(1);
  }
  if (!r.existe) {
    linhas.push({ n, texto: `P${n}: a conta p${n}@panela.test não existe no servidor.` });
    continue;
  }
  const t2 = !!r.panela && /caio/i.test(r.convidados ?? "") && /duda/i.test(r.convidados ?? "");
  const t3 = Number(r.orcamento) === 600 && Number(r.reserva) === 200;
  const t4 = Number(r.despesa) === 90;
  const t8 = (r.pix ?? "").trim().toLowerCase() === "alex@email.com";
  const ultimoT3 = [r.planoEm, r.reservaEm].filter(Boolean).sort().pop();
  linhas.push({
    n,
    texto: [
      `### P${n} (p${n}@panela.test)`,
      "",
      "| Tarefa | No banco | Concluída | Horário | Desde a anterior (s) |",
      "| :-- | :-- | :-: | :-: | --: |",
      `| T1 Entrar | primeiro aparelho registrado | ${ok(!!r.login)} | ${fmtHora(r.login)} | - |`,
      `| T2 Criar panela | ${r.panela ?? "nenhuma"}${r.convidados ? ` (${r.convidados})` : ""} | ${ok(t2)} | ${fmtHora(r.panelaEm)} | ${seg(r.login, r.panelaEm) ?? "-"} |`,
      `| T3 Planejar | orçamento ${r.orcamento ?? "-"}, reserva ${r.reserva ?? "-"}${r.reservaNome ? ` (${r.reservaNome})` : ""}${r.dataEvento ? `, data ${data(r.dataEvento).toLocaleDateString("pt-BR", { timeZone: "America/Sao_Paulo" })}` : ""} | ${ok(t3)} | ${fmtHora(ultimoT3)} | ${seg(r.panelaEm, ultimoT3) ?? "-"} |`,
      ...(r.todasReservas && Number(r.reserva) !== 200 ? [`| (reservas na panela) | ${r.todasReservas} | conferir | - | - |`] : []),
      ...(r.outrosPlanos ? [`| (T3 em outra panela) | ${r.outrosPlanos} | conferir | - | - |`] : []),
      ...(r.despesasAniv && Number(r.despesa) !== 90 ? [`| (despesas no Aniversário) | ${r.despesasAniv} | conferir | - | - |`] : []),
      `| T4 Despesa | ${r.despesa ? `R$ ${r.despesa} (${r.despesaNome})` : "nenhuma de R$ 90"} | ${ok(t4)} | ${fmtHora(r.despesaEm)} | ${seg(ultimoT3, r.despesaEm) ?? "-"} |`,
      "| T5 Saldo | (resposta no Forms) | conferir | - | - |",
      "| T6 Resumo IA | (frase colada no Forms) | conferir | - | - |",
      "| T7 Pix | (código colado no Forms) | conferir | - | - |",
      `| T8 Chave Pix | ${!r.pix ? "sem chave" : t8 ? "alex@email.com" : "outra chave (oculta: pode ser dado real)"} | ${ok(t8)} | - | - |`,
      "",
    ].join("\n"),
  });
  console.log(`P${n}: T1 ${ok(!!r.login)}, T2 ${ok(t2)}, T3 ${ok(t3)}, T4 ${ok(t4)}, T8 ${ok(t8)}`);
}

const md = [
  "# Conferência das sessões remotas no servidor",
  "",
  `Gerado em ${new Date().toLocaleString("pt-BR", { timeZone: "America/Sao_Paulo" })} por \`conferir.mjs\`.`,
  "Os horários vêm do banco (fuso de Brasília). Os intervalos são estimativas, não cronometragem:",
  "incluem o tempo de ler a tarefa no Forms e de responder às perguntas entre uma tarefa e outra.",
  "",
  ...linhas.map((l) => l.texto),
].join("\n");
fs.writeFileSync(path.join(aqui, "conferencia.md"), md);
console.log(`\nDetalhes em ${path.join(aqui, "conferencia.md")}`);
