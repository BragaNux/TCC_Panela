// Apuração do teste de usabilidade do Panela (seção "Método de Validação"
// do TCC). Lê o registro das sessões (CSV separado por ";", como o Excel em
// português salva) e gera resultados.md + resultados.json com:
//   - SUS por participante (Brooke, 1996) e do grupo: média, mediana, desvio
//     padrão, mínimo e máximo, com a nota da escala de Sauro e Lewis (2016);
//   - cada tarefa: concluiu sem ajuda / com ajuda / não concluiu, se atingiu
//     o critério de 80% sem ajuda, tempo (mediana e média de quem concluiu)
//     e erros;
//   - itens A a D (percepção): mediana e frequência de cada ponto;
//   - respostas abertas e observações listadas por participante, pra análise
//     temática manual.
//
//   node apurar.mjs                         (usa registro-sessoes.csv)
//   node apurar.mjs exemplo/registro-exemplo.csv exemplo
//
// Não arredonda pra cima nem descarta ninguém: participante com SUS
// incompleto entra nas tarefas, mas fica fora da média do SUS (e o relatório
// diz isso).

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const AQUI = path.dirname(fileURLToPath(import.meta.url));
const entrada = path.resolve(AQUI, process.argv[2] ?? "registro-sessoes.csv");
const saida = path.resolve(AQUI, process.argv[3] ?? ".");
const TAREFAS = ["T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8"];
const NOMES = {
  T1: "Entrar no app", T2: "Criar uma panela", T3: "Planejar antes de gastar", T4: "Lançar despesa dividida",
  T5: "Consultar o saldo", T6: "Resumo por IA", T7: "Pagar pelo Pix", T8: "Cadastrar chave Pix",
};
const PERCEPCAO = {
  A: "Transparência (quem pagou o quê e quanto cada um deve)",
  B: "Coordenação sem conversas paralelas",
  C: "Clareza das responsabilidades",
  D: "Menos desconforto para cobrar e ser cobrado",
};
const CRITERIO = 0.8; // tarefa bem-sucedida: >= 80% concluem sem ajuda (Método)

// ------------------------------------------------------------------- CSV

function lerCsv(texto) {
  const linhas = [];
  let campo = "", linha = [], aspas = false;
  const t = texto.replace(/^﻿/, "");
  for (let i = 0; i < t.length; i++) {
    const c = t[i];
    if (aspas) {
      if (c === '"' && t[i + 1] === '"') { campo += '"'; i++; }
      else if (c === '"') aspas = false;
      else campo += c;
    } else if (c === '"') aspas = true;
    else if (c === ";") { linha.push(campo); campo = ""; }
    else if (c === "\n" || c === "\r") {
      if (c === "\r" && t[i + 1] === "\n") i++;
      linha.push(campo); campo = "";
      if (linha.some((x) => x.trim() !== "")) linhas.push(linha);
      linha = [];
    } else campo += c;
  }
  if (campo !== "" || linha.length) { linha.push(campo); if (linha.some((x) => x.trim() !== "")) linhas.push(linha); }
  const [cab, ...resto] = linhas;
  // Linha com mais ou menos campos que o cabeçalho (um ";" fora de aspas numa
  // nota, por exemplo) desloca as colunas e embaralha o resultado: para aqui.
  const torta = resto.filter((l) => l.length !== cab.length);
  if (torta.length) throw new Error(`Colunas erradas no registro: ${torta.map((l) => `${l[0]} (${l.length} de ${cab.length})`).join(", ")}`);
  return resto.map((l) => Object.fromEntries(cab.map((k, i) => [k.trim(), (l[i] ?? "").trim()])));
}

const num = (s) => {
  if (s === undefined || s === null || String(s).trim() === "") return null;
  const n = Number(String(s).replace(",", "."));
  return Number.isFinite(n) ? n : null;
};

// ---------------------------------------------------------- Estatísticas

const media = (xs) => xs.reduce((a, b) => a + b, 0) / xs.length;
const mediana = (xs) => {
  const s = [...xs].sort((a, b) => a - b);
  const m = Math.floor(s.length / 2);
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
};
const desvio = (xs) => (xs.length < 2 ? 0 : Math.sqrt(xs.reduce((a, x) => a + (x - media(xs)) ** 2, 0) / (xs.length - 1)));
const f1 = (x) => x.toFixed(1).replace(".", ",");
const pct = (x) => `${Math.round(x * 100)}%`;

// Escala de notas curvada de Sauro e Lewis (2016). Conferir os limites com
// a tabela do livro antes de citar.
const GRAUS = [
  [84.1, "A+"], [80.8, "A"], [78.9, "A-"], [77.2, "B+"], [74.1, "B"], [72.6, "B-"],
  [71.1, "C+"], [65.0, "C"], [62.7, "C-"], [51.7, "D"], [0, "F"],
];
const grau = (sus) => GRAUS.find(([min]) => sus >= min)[1];

/** SUS de Brooke (1996): ímpares = resposta - 1; pares = 5 - resposta; soma x 2,5. */
function sus(r) {
  const vals = Array.from({ length: 10 }, (_, i) => num(r[`SUS${i + 1}`]));
  if (vals.some((v) => v === null || v < 1 || v > 5)) return null;
  return vals.reduce((acc, v, i) => acc + (i % 2 === 0 ? v - 1 : 5 - v), 0) * 2.5;
}

// ------------------------------------------------------------- Apuração

if (!fs.existsSync(entrada)) {
  console.error(`Não achei ${entrada}`);
  process.exit(1);
}
// Linhas só com o código (participante ainda sem sessão) ficam de fora.
const registros = lerCsv(fs.readFileSync(entrada, "utf8")).filter((r) => r.participante && TAREFAS.some((t) => r[t]));
if (registros.length === 0) {
  console.error("O registro não tem nenhum participante preenchido.");
  process.exit(1);
}

const porParticipante = registros.map((r) => ({ id: r.participante, sus: sus(r) }));
const susValidos = porParticipante.filter((p) => p.sus !== null).map((p) => p.sus);

const tarefas = TAREFAS.map((t) => {
  const st = registros.map((r) => (r[t] || "").toUpperCase());
  const n = st.filter((s) => ["S", "A", "N"].includes(s)).length;
  const s = st.filter((x) => x === "S").length;
  const a = st.filter((x) => x === "A").length;
  const nn = st.filter((x) => x === "N").length;
  const tempos = registros.filter((r) => ["S", "A"].includes((r[t] || "").toUpperCase())).map((r) => num(r[`${t}_tempo`])).filter((x) => x !== null);
  const erros = registros.map((r) => num(r[`${t}_erros`])).filter((x) => x !== null);
  return {
    tarefa: t, nome: NOMES[t], n, semAjuda: s, comAjuda: a, naoConcluiu: nn,
    taxaSemAjuda: n ? s / n : 0, atingiuCriterio: n ? s / n >= CRITERIO : false,
    nTempos: tempos.length, tempoMediana: tempos.length ? mediana(tempos) : null, tempoMedia: tempos.length ? media(tempos) : null,
    errosTotal: erros.reduce((x, y) => x + y, 0), errosMedia: erros.length ? media(erros) : null,
    notas: registros.map((r) => [r.participante, r[`${t}_notas`]]).filter(([, v]) => v),
  };
});

const percepcao = Object.entries(PERCEPCAO).map(([k, desc]) => {
  const vals = registros.map((r) => num(r[k])).filter((v) => v !== null && v >= 1 && v <= 5);
  const freq = [1, 2, 3, 4, 5].map((p) => vals.filter((v) => v === p).length);
  return { item: k, desc, n: vals.length, mediana: vals.length ? mediana(vals) : null, freq, concordam: vals.filter((v) => v >= 4).length };
});

const resumoSus = susValidos.length ? {
  n: susValidos.length, media: media(susValidos), mediana: mediana(susValidos), desvio: desvio(susValidos),
  min: Math.min(...susValidos), max: Math.max(...susValidos), grau: grau(media(susValidos)),
  acimaDe68: susValidos.filter((v) => v > 68).length,
} : null;

// ------------------------------------------------------------- Relatório

let md = `# Resultados do teste de usabilidade\n\n`;
if (/exemplo/i.test(entrada)) {
  md += `> **EXEMPLO FICTÍCIO.** Dados inventados só para testar a apuração. Não são resultados do Panela e não devem ser citados.\n\n`;
}
md += `Apurado de \`${path.basename(entrada)}\` em ${new Date().toLocaleString("pt-BR", { timeZone: "America/Sao_Paulo" })} por \`apurar.mjs\`. `;
md += `${registros.length} participante(s). Critérios definidos antes da aplicação (Método): tarefa bem-sucedida com ao menos 80% de conclusão sem ajuda; SUS lido contra a média de referência de 68 pontos e a escala de notas de Sauro e Lewis (2016).\n\n`;

md += `## SUS\n\n| Participante | SUS | Nota |\n| :-- | --: | :-: |\n`;
for (const p of porParticipante) md += `| ${p.id} | ${p.sus === null ? "incompleto" : f1(p.sus)} | ${p.sus === null ? "-" : grau(p.sus)} |\n`;
if (resumoSus) {
  md += `\n**Grupo (n = ${resumoSus.n}):** média ${f1(resumoSus.media)} (nota ${resumoSus.grau}), mediana ${f1(resumoSus.mediana)}, desvio padrão ${f1(resumoSus.desvio)}, mínimo ${f1(resumoSus.min)}, máximo ${f1(resumoSus.max)}. `;
  md += `${resumoSus.acimaDe68} de ${resumoSus.n} acima de 68. `;
  md += `Com amostra pequena, a média é sensível a um único participante: leia junto com os valores individuais, de forma descritiva, sem generalização estatística.\n`;
}
const incompletos = porParticipante.filter((p) => p.sus === null).map((p) => p.id);
if (incompletos.length) md += `\nSUS incompleto (fora da média): ${incompletos.join(", ")}.\n`;

md += `\n## Tarefas\n\n| Tarefa | Sem ajuda | Com ajuda | Não concluiu | Taxa sem ajuda | Critério (80%) | Tempo mediano (s) | Erros (total) |\n| :-- | --: | --: | --: | --: | :-: | --: | --: |\n`;
for (const t of tarefas) {
  md += `| ${t.tarefa} ${t.nome} | ${t.semAjuda} | ${t.comAjuda} | ${t.naoConcluiu} | ${pct(t.taxaSemAjuda)} | ${t.atingiuCriterio ? "atingiu" : "**não atingiu**"} | ${t.tempoMediana === null ? "-" : `${Math.round(t.tempoMediana)} (n = ${t.nTempos})`} | ${t.errosTotal} |\n`;
}
const naoAtingiram = tarefas.filter((t) => !t.atingiuCriterio).map((t) => t.tarefa);
md += `\n${tarefas.length - naoAtingiram.length} de ${tarefas.length} tarefas atingiram o critério.${naoAtingiram.length ? ` Abaixo do critério: ${naoAtingiram.join(", ")}.` : ""}\n`;

md += `\n## Percepção sobre coordenação financeira (1 a 5)\n\n| Item | Mediana | Concordam (4 ou 5) | Frequência 1 / 2 / 3 / 4 / 5 |\n| :-- | :-: | :-: | :-: |\n`;
for (const p of percepcao) md += `| ${p.item}. ${p.desc} | ${p.mediana === null ? "-" : String(p.mediana).replace(".", ",")} | ${p.concordam} de ${p.n} | ${p.freq.join(" / ")} |\n`;
md += `\nItens de elaboração própria, sem validação psicométrica, de caráter exploratório.\n`;

md += `\n## Dúvidas e erros anotados por tarefa\n\n`;
for (const t of tarefas) {
  if (!t.notas.length) continue;
  md += `**${t.tarefa} ${t.nome}**\n\n`;
  for (const [p, n] of t.notas) md += `- ${p}: ${n}\n`;
  md += `\n`;
}

md += `## Respostas abertas (para análise temática)\n\n`;
for (const [campo, titulo] of [["ajudou", "O que mais ajudou"], ["confundiu", "O que mais confundiu ou incomodou"], ["mudaria", "O que mudaria ou acrescentaria"], ["observacoes", "Observações do moderador"]]) {
  const itens = registros.filter((r) => r[campo]).map((r) => `- ${r.participante}: ${r[campo]}`);
  if (itens.length) md += `**${titulo}**\n\n${itens.join("\n")}\n\n`;
}

fs.mkdirSync(saida, { recursive: true });
fs.writeFileSync(path.join(saida, "resultados.md"), md);
fs.writeFileSync(path.join(saida, "resultados.json"), JSON.stringify({ arquivo: path.basename(entrada), sus: { porParticipante, grupo: resumoSus }, tarefas, percepcao }, null, 2));
console.log(md);
