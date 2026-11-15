// Gera ROTEIRO.md, PARA_O_CLAUDE_CONVERSA.md e o HTML do roteiro impresso (fonte/roteiro-print.html)
// a partir de uma fonte só. As falas seguem a ordem dos slides de deck.src.html.
// Slides com extra: true têm numeração com ponto (06.1 etc.): fala completa ou só a frase curta,
// conforme o relógio.
const fs = require("fs");
const R = require("path").resolve(__dirname, "..") + "/";
const D = __dirname + "/";

const { FALAS, GATILHO, PERGUNTAS, CURTA, MARGEM, TOTAL, TOTAL_CURTO, mmss } = require("./falas.cjs");
const DEMO = FALAS.find((f) => f.demo);
const EXTRAS = FALAS.filter((f) => f.extra);
const nome = (f) => (f.kick ? f.kick + " · " : "") + f.titulo;
const iniDe = (titulo) => mmss(FALAS.find((f) => f.titulo === titulo).inicio);

// ---------- ROTEIRO.md ----------
let L = `# Roteiro da defesa (slides novos, 13/11/2026)

**Quinta, 19/11/2026, às 21:00**, Banca 2, sala Mini 2 AMF 3 (a banca começa às 19:00 e você é o último).

São **${FALAS.length} slides**: 15 principais e **${EXTRAS.length} extras** (os de número com ponto: ${EXTRAS.map((f) => f.kick).join(", ")}).
- Com os extras completos: **${mmss(TOTAL)}**.
- Com os extras só na frase curta: **${mmss(TOTAL_CURTO)}**.
- Demo: ${mmss(DEMO.t)}.

## Os slides extra (06.1, 06.2, 08.1, 09.1, 10.1)
Eles servem de **reserva de tempo**: com folga, você fala completo; atrasado, diz a frase curta e clica.
- O **cronômetro no canto dos slides** decide por você: nos extras, ele mostra **COMPLETO** (fale tudo) ou **CURTA** (diga só a frase curta, uns 10 segundos, e clique). A troca acontece no horário-limite da tabela abaixo.
- Muito atrasado? Diga "esse eu deixo para as perguntas" e clique. Nenhum extra é necessário para a história fazer sentido.
- Os extras também são as respostas prontas para as perguntas sobre banco, LGPD, cálculo, segurança da IA e percepção.

| Extra | Limite para falar completo | Frase curta |
| :-- | :-: | :-- |
`;
EXTRAS.forEach((f) => { L += `| ${f.kick} ${f.titulo} | até ${mmss(f.limite)} | ${f.curta} |\n`; });
L += `
## Como a apresentação funciona
- Abra \`slides.html\` no Chrome ou no Edge. **Não precisa de internet**: fontes e imagens estão dentro do arquivo.
- **Cronômetro no canto superior direito:** fica escondido na capa e começa a contar no primeiro clique (por isso, fale o "boa noite" da capa e só depois avance). Ele compara o tempo com o plano de cada slide:
  - **cinza com bolinha verde:** no tempo;
  - **amarelo:** 30 segundos ou mais atrasado em relação ao fim planejado do slide (encurte as próximas falas);
  - **vermelho:** 1 minuto ou mais atrasado, ou passou de 14:30 (frases curtas e pule extras);
  - **vermelho piscando:** passou de 15:00 (vá para a conclusão);
  - nos extras, a palavra **COMPLETO** ou **CURTA**;
  - ele some no slide final (a conclusão fica limpa durante as perguntas). Para ensaiar de novo, a tecla **Z** zera.
- Tela cheia: **F11**. O botão de "play" de alguns passadores manda F5, e isso também põe em tela cheia (não recarrega a página).
- **Avançar**: passador, clique esquerdo do mouse, seta para a direita ou Page Down. **Voltar**: botão de voltar do passador, clique direito, seta para a esquerda.
- **Tela preta**: tecla B ou o botão de tela preta do passador. Qualquer clique volta.
- Não há nenhum atalho para decorar. **Cada clique é a próxima coisa.** Só na demo (slide ${DEMO.n}) cada clique troca a tela do celular, seis vezes.
- **O último slide não avança**: ele fica na tela durante as perguntas, com o resumo do trabalho.
- Se o notebook travar, \`slides.pdf\` tem os mesmos slides e abre em qualquer computador (na demo, ele mostra só a primeira tela).
- Demo em vídeo (opcional): se houver um arquivo \`demo.mp4\` na mesma pasta do \`slides.html\`, o slide ${DEMO.n} toca o vídeo no lugar dos seis passos.

## Mapa (para olhar na véspera)
| # | Slide | Tempo | Começa em | Palavra-gatilho |
| --: | :-- | --: | --: | :-- |
`;
FALAS.forEach((f, k) => { L += `| ${f.n} | ${f.extra ? "_extra_ " : ""}${nome(f)} | ${mmss(f.t)} | ${mmss(f.inicio)} | ${GATILHO[k]} |\n`; });
L += `
**Pontos de controle** (com os extras completos): a demo começa perto de **${mmss(DEMO.inicio)}**; a conclusão começa perto de **${iniDe("Conclusão (fica na tela nas perguntas)")}**.

## Se travar
1. Olhe o slide e leia a frase grande (o título). Ela é o resumo da fala.
2. Vire para a banca e explique com as suas palavras, um cartão de cada vez.
3. Ainda travado? Respire, diga "como mostra aqui" e leia o próximo cartão. Uma pausa de 2 segundos parece longa só para você.
4. Esqueceu um número? Ele está no slide. Aponte e leia.

---

`;
FALAS.forEach((f) => {
  L += `## Slide ${f.n}. ${f.extra ? "EXTRA " : ""}${nome(f)} (${mmss(f.t)}, começa em ${mmss(f.inicio)})\n\n`;
  if (f.extra) L += `> **Completo se o cronômetro marcar até ${mmss(f.limite)}.** Senão, só a frase curta: _${f.curta}_\n\n`;
  L += `**Na tela:** ${f.tela.join(" · ")}\n\n`;
  L += `**Fala:**\n\n`;
  f.fala.forEach((l) => { L += `- ${l}\n`; });
  L += `\n**Ponte para o próximo:** _${f.ponte}_\n\n`;
});
L += `---

## As 10 perguntas mais prováveis (respostas curtas)
O slide final fica na tela enquanto você responde. Resposta boa tem três partes: **o que eu fiz, o número e a limitação**.
Se não souber: "isso eu não cheguei a avaliar no trabalho; eu iria por tal caminho". Honestidade não tira ponto.

`;
PERGUNTAS.forEach((p, k) => { L += `**${k + 1}. ${p.q}**\n\n${p.r}\n\n`; });
L += `Mais perguntas, com evidência no texto: \`PERGUNTAS.md\`. Números e "como funciona": \`ESTUDO.md\`.\n`;

// ---------- PARA_O_CLAUDE_CONVERSA.md ----------
let C = `# Treino da defesa do TCC: instruções para o Claude

Olá, Claude. Sou o Brayan, aluno de Sistemas de Informação na Antonio Meneghetti Faculdade (AMF). Vou defender meu TCC na **quinta, 19/11/2026, às 21:00**, para uma banca de três professores (um deles é da área de IA). Estou nervoso e não sou bom em decorar. Quero que você me ajude a **aprender a fala com as minhas palavras**, não a decorar texto.

## Como eu quero que você me treine
1. **Um slide por vez.** Me mostre só o título e as palavras-gatilho do slide e me peça para falar (vou digitar ou mandar áudio). Depois compare com a fala de referência: diga o que eu acertei, a ideia que faltou e o número que eu errei. Não exija as mesmas palavras, exija as mesmas ideias e os números certos.
2. **Slides extra.** Os slides de número com ponto (${EXTRAS.map((f) => f.kick).join(", ")}) têm duas versões: a completa e uma frase curta, para quando eu estiver atrasado. Treine as duas: às vezes diga "atrasado" e me peça só a frase curta.
3. **Ordem e pontes.** Quando eu acertar três slides seguidos, me peça a sequência: você diz o número do slide e eu digo o título e a frase de ponte para o próximo.
4. **Números.** Faça rodadas rápidas: você pergunta ("SUS?", "quantas tarefas no critério?", "valores da IA?") e eu respondo.
5. **Perguntas da banca.** Faça uma das 10 perguntas, espere a minha resposta e me dê uma nota de 0 a 10, mais uma versão melhor em até três frases. Às vezes faça uma pergunta de acompanhamento, como um professor faria.
6. **Simulado final.** Quando eu pedir "simulado", eu apresento os ${FALAS.length} slides em sequência e você só me interrompe no fim, com os três pontos mais importantes para melhorar.
7. Seja direto e encorajador. Frases curtas. Português do Brasil. Nada de inventar dados que não estão aqui: se eu perguntar algo que não está neste documento, diga que não sabe.

## O trabalho em uma frase
O **Panela** é um aplicativo móvel para organizar e dividir as despesas de um grupo **antes, durante e depois** do gasto: planejamento com orçamento e reservas, registro e divisão das despesas, saldo e acerto por Pix, e um resumo por IA que explica as contas sem fazer a conta (quem calcula é o servidor).

## A apresentação: ${FALAS.length} slides, de ${mmss(TOTAL_CURTO)} a ${mmss(TOTAL)}
Eu uso só o passador (cada clique é a próxima coisa). O último slide é a conclusão e **fica na tela durante as perguntas**.

| # | Slide | Tempo | Palavras-gatilho na tela |
| --: | :-- | --: | :-- |
`;
FALAS.forEach((f) => { C += `| ${f.n} | ${f.extra ? "(extra) " : ""}${nome(f)} | ${mmss(f.t)} | ${f.tela.join(" · ")} |\n`; });
C += `
## Fala de referência, slide por slide
O que está em **negrito** é a ideia que não pode faltar.

`;
FALAS.forEach((f) => {
  C += `### Slide ${f.n}. ${f.extra ? "(extra) " : ""}${nome(f)} (${mmss(f.t)})\n\n`;
  f.fala.forEach((l) => { C += `- ${l}\n`; });
  if (f.extra) C += `\nFrase curta (se eu estiver atrasado): _${f.curta}_\n`;
  C += `\nPonte: _${f.ponte}_\n\n`;
});
C += `## Números que eu preciso saber
| O quê | Número |
| :-- | :-- |
| Participantes | 10 (1 presencial, 9 remotas), de 29/10 a 03/11/2026 |
| Tarefas | 8; 6 de 8 atingiram o critério de 80% sem ajuda (3 de 8 pelo critério estrito) |
| Abaixo do critério | T3 (planejar) e T5 (consultar o saldo), 7 de 10 cada |
| SUS | média 82,3 (nota A, Sauro e Lewis), mediana 87,5, referência 68, 8 de 10 acima de 68 |
| Intervalo de confiança do SUS (95%) | 69,4 a 95,1 |
| Erro da T5 | 3 de 10 erraram o saldo; 2 leram "SUA PARTE" (R$ 150) como dívida |
| Percepção | A 9 de 10 (claro quem pagou o quê), B 10 de 10 (sem conversas paralelas), C 9 de 10 (responsabilidades), D 8 de 10 (cobrar pelo app) |
| Exemplo do acerto | Bruna pagou 300, Alex 90, Caio 60; 150 cada; Caio paga 90 e Alex paga 60 à Bruna (2 transferências) |
| Testes funcionais | 20 casos, 91 de 91 verificações (Tabela 1 do TCC) |
| Testes unitários | 79 aprovados |
| Teste de carga | 83.951 requisições, 0 erros, até 200 clientes simultâneos, cerca de 1.000 req/s |
| Exatidão da IA | 60 cenários sintéticos, 219 de 219 valores corretos |
| Injeção de prompt | 8 de 8 tentativas barradas; sem permissão, a API responde 428 |
| Requisitos | MoSCoW: 7 Must, 2 Should, 1 Could, 2 Won't (editar despesa, pagar dentro do app) |
| Correlatos | Splitwise, Tricount, Splid, Settle Up, Wanderlog (só o Wanderlog tem orçamento prévio) |
| Método | pesquisa aplicada, quali-quantitativa, exploratória e descritiva; aproxima-se da Design Science Research (Hevner et al., 2004) |
| Tecnologias | Flutter (app), ASP.NET Core e C# (API REST), PostgreSQL com Entity Framework Core, JWT, Claude (IA), Firebase (notificações), servidor da AMF com Docker |

## As 10 perguntas mais prováveis e a resposta de referência
`;
PERGUNTAS.forEach((p, k) => { C += `\n**${k + 1}. ${p.q}**\n\n${p.r}\n`; });
C += `
## Plano de estudo (13 a 18/11)
- **Sexta 13 e sábado 14:** slides 1 a ${DEMO.n - 1}, um por vez, até eu falar cada um sem olhar. Passar a fala a limpo no caderno.
- **Domingo 15:** slides ${DEMO.n} a ${FALAS.length} e as pontes. As frases curtas dos extras. Rodada de números.
- **Segunda 16:** as 10 perguntas, duas rodadas.
- **Terça 17:** dois simulados completos cronometrados, em voz alta (um com os extras completos, outro com as frases curtas).
- **Quarta 18:** um simulado leve e as perguntas que eu errei. Dormir cedo.
`;

// ---------- roteiro para imprimir ----------
const esc = (x) => x.replace(/&/g, "&amp;").replace(/</g, "&lt;");
const md = (x) => esc(x).replace(/\*\*(.+?)\*\*/g, "<b>$1</b>").replace(/_(.+?)_/g, "<i>$1</i>");
let H = `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>Roteiro da defesa</title><style>
@page{size:A4;margin:14mm 14mm 14mm 14mm}
body{font:10.5pt/1.45 "Segoe UI",Arial,sans-serif;color:#1B1D18}
h1{font-size:17pt;margin:0 0 2mm} .meta{color:#555;margin-bottom:5mm}
.s{border:1px solid #D8D4C8;border-radius:3mm;padding:3.5mm 4.5mm;margin:0 0 3.5mm;break-inside:avoid}
.s.x{border:1.5px dashed #79B39A;background:#F6FAF7}
.s h2{font-size:12pt;margin:0 0 1.5mm;display:flex;justify-content:space-between}
.s h2 span{font-weight:400;color:#777;font-size:10pt}
.tag{display:inline-block;font-size:8pt;font-weight:700;letter-spacing:.08em;color:#0E6B4D;border:1px solid #0E6B4D;border-radius:2mm;padding:0 1.5mm;margin-right:2mm;vertical-align:1px}
.lim{background:#DFEEE4;border-radius:2mm;padding:1.5mm 2.5mm;margin:0 0 2mm;font-size:9.5pt}
.tela{color:#0E6B4D;font-size:9.5pt;margin-bottom:1.5mm}
ul{margin:0;padding-left:5mm} li{margin:.6mm 0}
.ponte{margin-top:1.5mm;color:#666;font-size:9.5pt}
b{color:#000}
.q{break-inside:avoid;margin:0 0 3mm} .q b{display:block}
h3{font-size:13pt;margin:6mm 0 3mm;break-before:page}
</style></head><body>
<h1>Roteiro da defesa · Panela</h1>
<div class="meta">19/11/2026, 21:00 · Mini 2 AMF 3 · ${FALAS.length} slides: ${mmss(TOTAL)} com os extras completos, ${mmss(TOTAL_CURTO)} com as frases curtas · cronômetro no canto do slide (COMPLETO / CURTA nos extras) · cada clique é a próxima coisa · o último slide fica na tela nas perguntas</div>
`;
FALAS.forEach((f) => {
  H += `<div class="s${f.extra ? " x" : ""}"><h2><span style="color:#1B1D18;font-size:12pt;font-weight:700">${f.extra ? '<span class="tag">EXTRA</span>' : ""}${f.n}. ${esc(nome(f))}</span> <span>${mmss(f.t)} · começa em ${mmss(f.inicio)}</span></h2>`;
  if (f.extra) H += `<div class="lim"><b>Completo se o cronômetro marcar até ${mmss(f.limite)}.</b> Senão: <i>${esc(f.curta)}</i></div>`;
  H += `<div class="tela">Na tela: ${esc(f.tela.join(" · "))}</div><ul>`;
  f.fala.forEach((l) => { H += `<li>${md(l)}</li>`; });
  H += `</ul><div class="ponte">→ ${md(f.ponte)}</div></div>`;
});
H += `<h3>As 10 perguntas mais prováveis</h3>`;
PERGUNTAS.forEach((p, k) => { H += `<div class="q"><b>${k + 1}. ${esc(p.q)}</b>${esc(p.r)}</div>`; });
H += `</body></html>`;

for (const [n, txt] of [["ROTEIRO.md", L], ["PARA_O_CLAUDE_CONVERSA.md", C], ["roteiro-print.html", H]]) {
  if (/—/.test(txt)) throw new Error("travessão em " + n);
}
fs.writeFileSync(R + "ROTEIRO.md", L);
fs.writeFileSync(R + "PARA_O_CLAUDE_CONVERSA.md", C);
fs.writeFileSync(D + "roteiro-print.html", H);
console.log("ok:", FALAS.length, "slides,", mmss(TOTAL), "completo,", mmss(TOTAL_CURTO), "curto; extras:", EXTRAS.map((f) => f.kick + " até " + mmss(f.limite)).join(", "));
