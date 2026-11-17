// Gera, a partir de falas.cjs:
//   ../ROTEIRO.md                 a fala de cada slide, as perguntas e como decorar
//   ../PARA_O_CLAUDE_CONVERSA.md  instruções para treinar com o Claude no modo conversa
//   roteiro-print.html            vira ../ROTEIRO.pdf
//   cola-print.html               vira ../COLA.pdf (a cola de mão, frente e verso)
// Slides com extra: true têm numeração com ponto (06.1 etc.): fala completa ou só a frase curta,
// conforme o cronômetro do slide.
const fs = require("fs");
const R = require("path").resolve(__dirname, "..") + "/";
const D = __dirname + "/";

const { FALAS, PRINC, APOIOS, PERGUNTAS, SEGUIMENTOS, NUMEROS, COMO_DECORAR, PLANO_ESTUDO, TOTAL, TOTAL_CURTO, mmss } = require("./falas.cjs");
const DEMO = FALAS.find((f) => f.demo);
const EXTRAS = FALAS.filter((f) => f.extra);
const PRINCIPAIS = PRINC.length - EXTRAS.length;
const ANUNCIADAS = PERGUNTAS.filter((p) => p.anunciada);
const OUTRAS = PERGUNTAS.filter((p) => !p.anunciada);
const seg = (tema) => SEGUIMENTOS.filter((x) => x.tema === tema);
const KICKS = EXTRAS.map((f) => f.kick).join(", ");
const nome = (f) => (f.kick ? f.kick + " · " : "") + f.titulo;
const iniDe = (titulo) => mmss(FALAS.find((f) => f.titulo === titulo).inicio);
const LISTA_APOIO = APOIOS.map((f) => f.kick + " " + f.curto).join(", ");
// tabela dos apoios: quantos cliques a partir da conclusão
const tabApoio = () => {
  let t = "| Apoio | Cliques a partir da conclusão | Responde a |\n| :-- | :-: | :-- |\n";
  APOIOS.forEach((f) => { t += "| " + f.kick + " " + f.titulo + " | " + f.cliques + " | " + f.pergunta + " |\n"; });
  return t;
};

// ---------- ROTEIRO.md ----------
let L = `# Roteiro da defesa (slides de 17/11/2026)

**Quinta, 19/11/2026, às 21:00**, Banca 2, sala Mini 2 AMF 3 (a banca começa às 19:00 e você é o último).

São **${PRINC.length} slides de fala**: ${PRINCIPAIS} principais e **${EXTRAS.length} extras** (os de número com ponto: ${KICKS}). Depois da conclusão vêm **${APOIOS.length} slides de apoio** (${LISTA_APOIO}), que você só mostra se a banca perguntar.
- Com os extras completos: **${mmss(TOTAL)}**.
- Com os extras só na frase curta: **${mmss(TOTAL_CURTO)}**.
- Demo: ${mmss(DEMO.t)}.

## O que mudou em 17/11, depois da pré-apresentação
- **Design Science Research e Open Finance saíram da fala** e viraram slides de apoio, depois da conclusão (A1 e A2): você não apresenta; se o professor perguntar, você vai até eles e responde com o slide na tela.
- **Mais ${APOIOS.length - 2} apoios** para outras perguntas prováveis: ${APOIOS.slice(2).map((f) => f.kick + " " + f.curto).join(", ")}.
- O **celular do slide final troca de tela sozinho** a cada 4,5 segundos, mostrando o app enquanto a banca pergunta.
- Trabalhos futuros tem o item "Pagar pelo app"; a conclusão tem a linha "Resposta" (9 de 10 perceberam clareza no registro e nos saldos); o título das limitações agora é "O estudo tem limites claros".
- **O resto da fala está igual ao que você já ensaiou.**

## As ${ANUNCIADAS.length} perguntas que o professor Rhauani avisou que vai fazer
Estude estas primeiro. Cada uma tem um slide de apoio depois da conclusão: **A1 (2 cliques a partir da conclusão) e A2 (3 cliques)**. Se quiser, comece a resposta com: "Depois da nossa conversa eu estudei esse ponto, professor."

`;
ANUNCIADAS.forEach((p, k) => {
  L += `### ${k + 1}. ${p.q}\n\n**Âncoras (o que não pode faltar):** ${p.chave.join(" · ")}\n\n${p.r}\n\n**Se ele aprofundar:**\n\n`;
  seg(p.tema).forEach((x) => { L += `- _${x.q}_ ${x.r}\n`; });
  L += `\n`;
});
L += `Fontes conferidas em 16/11: Hevner et al. (2004), que está nas referências do TCC, e a Resolução Conjunta nº 1/2020 do Banco Central e do CMN (texto consolidado de dezembro de 2025). O TCC não cita o Open Finance pelo nome: ele trata do assunto como "pagamento dentro do aplicativo" (RF12, Won't Have).

## Como decorar
`;
COMO_DECORAR.forEach((x, k) => { L += `${k + 1}. ${x}\n`; });
L += `
Ferramentas: \`treino.html\` (treinador: mostra o slide, você fala, depois confere e marca como foi), \`COLA.pdf\` (a cola de mão, uma linha por slide) e \`PARA_O_CLAUDE_CONVERSA.md\` (treino por voz com o Claude).

### Plano até a defesa
`;
PLANO_ESTUDO.forEach((d) => { L += `- **${d.dia}:**\n`; d.itens.forEach((i) => { L += `  - ${i}\n`; }); });
L += `
## Os slides extra (${KICKS})
Eles servem de **reserva de tempo**: com folga, você fala completo; atrasado, diz a frase curta e clica.
- O **cronômetro no canto dos slides** decide por você: nos extras, ele mostra **COMPLETO** (fale tudo) ou **CURTA** (diga só a frase curta, uns 10 segundos, e clique). A troca acontece no horário-limite da tabela abaixo.
- Muito atrasado? Diga "esse eu deixo para as perguntas" e clique. Nenhum extra é necessário para a história fazer sentido.
- Os extras também são as respostas prontas para as perguntas sobre o banco, a LGPD, o cálculo, a segurança da IA e a percepção.

## Os slides de apoio (${LISTA_APOIO})
Ficam **depois da conclusão** e não fazem parte da fala. Use se a pergunta vier:
- Da conclusão, **um clique mostra a lista de apoio** (a banca vê os 8 temas); cada clique seguinte entra no próximo apoio, na ordem.
- **Para voltar à conclusão:** clique em voltar até ela, ou continue avançando: depois do último apoio, o próximo clique volta para a conclusão.
- Não precisa decorar o slide: ele é a sua resposta na tela. Leia o título, fale a resposta com as âncoras e aponte os números.

` + tabApoio() + `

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
- **O slide final fica na tela durante as perguntas**, com o resumo do trabalho e o celular trocando de tela. Um clique a partir dele mostra a lista de apoio; depois do último apoio, o clique volta para a conclusão.
- Se o notebook travar, \`slides.pdf\` tem os mesmos slides e abre em qualquer computador (na demo, ele mostra só a primeira tela).
- Demo em vídeo (opcional): se houver um arquivo \`demo.mp4\` na mesma pasta do \`slides.html\`, o slide ${DEMO.n} toca o vídeo no lugar dos seis passos.

## Mapa (para olhar na véspera)
| # | Slide | Tempo | Começa em | Palavra-gatilho |
| --: | :-- | --: | --: | :-- |
`;
PRINC.forEach((f) => { L += `| ${f.n} | ${f.extra ? "_extra_ " : ""}${nome(f)} | ${mmss(f.t)} | ${mmss(f.inicio)} | ${f.gat} |\n`; });
L += `\nDepois da conclusão (fora do tempo): a lista de apoio e ${LISTA_APOIO}.\n`;
L += `
**Pontos de controle** (com os extras completos): a demo começa perto de **${mmss(DEMO.inicio)}**; a conclusão começa perto de **${iniDe("Conclusão (fica na tela nas perguntas)")}**.

## Se travar
1. Olhe o slide e leia a frase grande (o título). Ela é o resumo da fala.
2. Vire para a banca e explique com as suas palavras, um cartão de cada vez.
3. Ainda travado? Respire, diga "como mostra aqui" e leia o próximo cartão. Uma pausa de 2 segundos parece longa só para você.
4. Esqueceu um número? Ele está no slide. Aponte e leia.

---

`;
PRINC.forEach((f) => {
  L += `## Slide ${f.n}. ${f.extra ? "EXTRA " : ""}${nome(f)} (${mmss(f.t)}, começa em ${mmss(f.inicio)})\n\n`;
  if (f.extra) L += `> **Completo se o cronômetro marcar até ${mmss(f.limite)}.** Senão, só a frase curta: _${f.curta}_\n\n`;
  L += `**Na tela:** ${f.tela.join(" · ")}\n\n`;
  L += `**Batidas:** ${f.cola.join(" · ")}\n\n`;
  L += `**Fala:**\n\n`;
  f.fala.forEach((l) => { L += `- ${l}\n`; });
  L += `\n**Ponte para o próximo:** _${f.ponte}_\n\n`;
});
L += `---

## As outras ${OUTRAS.length} perguntas mais prováveis (respostas curtas)
O slide final fica na tela enquanto você responde. Resposta boa tem três partes: **o que eu fiz, o número e a limitação**.
Se não souber: "isso eu não cheguei a avaliar no trabalho; eu iria por tal caminho". Honestidade não tira ponto.

`;
OUTRAS.forEach((p, k) => { L += `**${k + 1 + ANUNCIADAS.length}. ${p.q}**\n\n${p.r}\n\n`; });
L += `Mais perguntas, com evidência no texto: \`PERGUNTAS.md\`. Números e "como funciona": \`ESTUDO.md\`.\n`;

// ---------- PARA_O_CLAUDE_CONVERSA.md ----------
let C = `# Treino da defesa do TCC: instruções para o Claude

Olá, Claude. Sou o Brayan, aluno de Sistemas de Informação na Antonio Meneghetti Faculdade (AMF). Vou defender meu TCC na **quinta, 19/11/2026, às 21:00**, para uma banca de três professores (um deles é da área de IA). Estou nervoso e não sou bom em decorar. Quero que você me ajude a **aprender a fala com as minhas palavras**, não a decorar texto.

## Como eu quero que você me treine
1. **Primeiro, as ${ANUNCIADAS.length} perguntas anunciadas.** Um professor da banca avisou que vai perguntar sobre a Design Science Research e sobre o Open Finance. Elas têm slides de apoio, que eu só mostro se a pergunta vier. Comece por elas: faça a pergunta, espere a minha resposta, confira se eu disse as âncoras e depois faça um dos aprofundamentos.
2. **Um slide por vez.** Me mostre só o título e as palavras-gatilho do slide e me peça para falar (vou digitar ou mandar áudio). Depois compare com as batidas e com a fala de referência: diga o que eu acertei, a batida que faltou e o número que eu errei. Não exija as mesmas palavras, exija as mesmas batidas e os números certos.
3. **Slides extra.** Os slides de número com ponto (${KICKS}) têm duas versões: a completa e uma frase curta, para quando eu estiver atrasado. Treine as duas: às vezes diga "atrasado" e me peça só a frase curta.
4. **Ordem e pontes.** Quando eu acertar três slides seguidos, me peça a sequência: você diz o número do slide e eu digo o título e a frase de ponte para o próximo.
5. **Números.** Faça rodadas rápidas: você pergunta ("SUS?", "quantas tarefas no critério?", "valores da IA?") e eu respondo.
6. **Outras perguntas da banca.** Faça uma das ${OUTRAS.length} perguntas prováveis, espere a minha resposta e me dê uma nota de 0 a 10, mais uma versão melhor em até três frases. Às vezes faça uma pergunta de acompanhamento, como um professor faria.
7. **Simulado final.** Quando eu pedir "simulado", eu apresento os ${PRINC.length} slides da fala em sequência e você só me interrompe no fim, com os três pontos mais importantes para melhorar.
8. Seja direto e encorajador. Frases curtas. Português do Brasil. Nada de inventar dados que não estão aqui: se eu perguntar algo que não está neste documento, diga que não sabe.

## O trabalho em uma frase
O **Panela** é um aplicativo móvel para organizar e dividir as despesas de um grupo **antes, durante e depois** do gasto: planejamento com orçamento e reservas, registro e divisão das despesas, saldo e acerto por Pix, e um resumo por IA que explica as contas sem fazer a conta (quem calcula é o servidor).

## As ${ANUNCIADAS.length} perguntas anunciadas, com a resposta de referência
`;
ANUNCIADAS.forEach((p, k) => {
  C += `\n### ${k + 1}. ${p.q}\n\nÂncoras: ${p.chave.join(" · ")}\n\n${p.r}\n\nAprofundamentos:\n\n`;
  seg(p.tema).forEach((x) => { C += `- **${x.q}** ${x.r} (Âncoras: ${x.chave.join(" · ")})\n`; });
});
C += `
Contexto para você: o TCC diz que o trabalho "aproxima-se" da Design Science Research de Hevner et al. (2004) e que "o ciclo iterativo não se fechou", porque as melhorias feitas depois do teste não foram reavaliadas. O TCC não cita o Open Finance pelo nome: trata do assunto como "pagamento dentro do aplicativo" (requisito RF12, Won't Have), fora do escopo por envolver intermediação financeira e dados de pagamento. Pela Resolução Conjunta nº 1/2020 do Banco Central e do CMN, só participam do Open Finance instituições autorizadas pelo Banco Central.

## A apresentação: ${PRINC.length} slides de fala, de ${mmss(TOTAL_CURTO)} a ${mmss(TOTAL)}
Eu uso só o passador (cada clique é a próxima coisa). O último slide da fala é a conclusão e **fica na tela durante as perguntas**. Depois dela há ${APOIOS.length} slides de apoio, fora da fala, para responder perguntas: ${LISTA_APOIO}.

| # | Slide | Tempo | Palavras-gatilho na tela |
| --: | :-- | --: | :-- |
`;
PRINC.forEach((f) => { C += `| ${f.n} | ${f.extra ? "(extra) " : ""}${nome(f)} | ${mmss(f.t)} | ${f.tela.join(" · ")} |\n`; });
C += `
## Fala de referência, slide por slide
As **batidas** são o que não pode faltar, na ordem. O que está em **negrito** na fala é a ideia principal de cada frase.

`;
PRINC.forEach((f) => {
  C += `### Slide ${f.n}. ${f.extra ? "(extra) " : ""}${nome(f)} (${mmss(f.t)})\n\nBatidas: ${f.cola.join(" · ")}\n\n`;
  f.fala.forEach((l) => { C += `- ${l}\n`; });
  if (f.extra) C += `\nFrase curta (se eu estiver atrasado): _${f.curta}_\n`;
  C += `\nPonte: _${f.ponte}_\n\n`;
});
C += `## Números que eu preciso saber
| Pergunta | Resposta |
| :-- | :-- |
`;
NUMEROS.forEach((x) => { C += `| ${x.q} | ${x.r} |\n`; });
C += `
Outros fatos: método de pesquisa aplicada, quali-quantitativa, exploratória e descritiva; tecnologias Flutter (app), ASP.NET Core e C# (API REST), PostgreSQL com Entity Framework Core, JWT, Claude (IA), Firebase (notificações), servidor da AMF com Docker; sem a permissão para a IA, a API responde 428.

## As outras ${OUTRAS.length} perguntas mais prováveis e a resposta de referência
`;
OUTRAS.forEach((p, k) => { C += `\n**${k + 1 + ANUNCIADAS.length}. ${p.q}**\n\n${p.r}\n\nÂncoras: ${p.chave.join(" · ")}\n`; });
C += `
## Plano até a defesa
`;
PLANO_ESTUDO.forEach((d) => { C += `- **${d.dia}:** ${d.itens.join(" ")}\n`; });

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
.tela{color:#0E6B4D;font-size:9.5pt;margin-bottom:1mm}
.bat{color:#444;font-size:9.5pt;margin-bottom:1.5mm}
ul{margin:0;padding-left:5mm} li{margin:.6mm 0}
.ponte{margin-top:1.5mm;color:#666;font-size:9.5pt}
b{color:#000}
.q{break-inside:avoid;margin:0 0 3mm} .q b{display:block}
h3{font-size:13pt;margin:6mm 0 3mm}
h3.pg{break-before:page}
.an{border:1.5px solid #5C4BB5;background:#F4F2FC;border-radius:3mm;padding:3.5mm 4.5mm;margin:0 0 3.5mm;break-inside:avoid}
.an h4{margin:0 0 1.5mm;font-size:11.5pt} .an .anc{color:#3E3480;font-size:9.5pt;margin-bottom:1.5mm}
.an .sg{margin-top:2mm;font-size:9.5pt} .an .sg p{margin:1mm 0}
ol.dec{margin:0 0 3mm;padding-left:5mm} ol.dec li{margin:.8mm 0}
</style></head><body>
<h1>Roteiro da defesa · Panela</h1>
<div class="meta">19/11/2026, 21:00 · Mini 2 AMF 3 · ${PRINC.length} slides de fala: ${mmss(TOTAL)} com os extras completos, ${mmss(TOTAL_CURTO)} com as frases curtas · cronômetro no canto do slide (COMPLETO / CURTA nos extras) · cada clique é a próxima coisa · o último slide fica na tela nas perguntas</div>
<h3>As ${ANUNCIADAS.length} perguntas que o professor Rhauani avisou que vai fazer</h3>
`;
ANUNCIADAS.forEach((p, k) => {
  H += `<div class="an"><h4>${k + 1}. ${esc(p.q)}</h4><div class="anc"><b>Âncoras:</b> ${esc(p.chave.join(" · "))}</div>${esc(p.r)}<div class="sg"><b>Se ele aprofundar:</b>`;
  seg(p.tema).forEach((x) => { H += `<p><i>${esc(x.q)}</i> ${esc(x.r)}</p>`; });
  H += `</div></div>`;
});
H += `<h3>Como decorar</h3><ol class="dec">`;
COMO_DECORAR.forEach((x) => { H += `<li>${md(x)}</li>`; });
H += `</ol><h3 class="pg">A fala, slide por slide</h3>`;
PRINC.forEach((f) => {
  H += `<div class="s${f.extra ? " x" : ""}"><h2><span style="color:#1B1D18;font-size:12pt;font-weight:700">${f.extra ? '<span class="tag">EXTRA</span>' : ""}${f.n}. ${esc(nome(f))}</span> <span>${mmss(f.t)} · começa em ${mmss(f.inicio)}</span></h2>`;
  if (f.extra) H += `<div class="lim"><b>Completo se o cronômetro marcar até ${mmss(f.limite)}.</b> Senão: <i>${esc(f.curta)}</i></div>`;
  H += `<div class="tela">Na tela: ${esc(f.tela.join(" · "))}</div><div class="bat"><b>Batidas:</b> ${esc(f.cola.join(" · "))}</div><ul>`;
  f.fala.forEach((l) => { H += `<li>${md(l)}</li>`; });
  H += `</ul><div class="ponte">→ ${md(f.ponte)}</div></div>`;
});
H += `<h3>Slides de apoio (depois da conclusão, fora da fala)</h3><div class="bat">Da conclusão: 1 clique mostra a lista; cada clique seguinte entra no próximo apoio; depois do último, volta à conclusão.</div><ul>`;
APOIOS.forEach((f) => { H += `<li><b>${f.kick} ${esc(f.titulo)}</b> (${f.cliques} cliques): ${esc(f.pergunta)}</li>`; });
H += `</ul><h3 class="pg">As outras ${OUTRAS.length} perguntas mais prováveis</h3>`;
OUTRAS.forEach((p, k) => { H += `<div class="q"><b>${k + 1 + ANUNCIADAS.length}. ${esc(p.q)}</b>${esc(p.r)}</div>`; });
H += `</body></html>`;

// ---------- cola de mão (frente: uma linha por slide; verso: perguntas anunciadas e números) ----------
const curto = (f) => f.titulo.replace(" (fica na tela nas perguntas)", "");
let K = `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>Cola de mão</title><style>
@page{size:A4;margin:9mm 10mm}
body{font:8.4pt/1.23 "Segoe UI",Arial,sans-serif;color:#1B1D18;margin:0}
h1{font-size:13pt;margin:0} .meta{color:#555;font-size:8.2pt;margin:.5mm 0 1.6mm}
table{border-collapse:collapse;width:100%}
th{font-size:7.2pt;letter-spacing:.08em;text-transform:uppercase;color:#666;text-align:left;padding:0 1.5mm .8mm;border-bottom:1.2px solid #1B1D18}
td{padding:.8mm 1.5mm;border-bottom:.6px solid #D8D4C8;vertical-align:top}
td.n{font-weight:700;font-size:10.5pt;width:6mm;text-align:right;color:#1B1D18}
td.s{width:37mm;font-weight:700}
td.s small{display:block;font-weight:400;color:#666;font-size:7.4pt}
td.p{width:33mm;color:#444;font-style:italic}
tr.x td{background:#EAF4EE} tr.x td.s{color:#0B3F2E}
tr.x td.s em{font-style:normal;font-size:7pt;font-weight:700;letter-spacing:.06em;border:.8px solid #0E6B4D;border-radius:1mm;padding:0 1mm;margin-right:1mm;color:#0E6B4D}
.leg{margin-top:1.6mm;font-size:8pt;color:#555}
.v{break-before:page}
.cols{display:grid;grid-template-columns:1fr 1fr;gap:6mm}
h2{font-size:11pt;margin:0 0 1.5mm;padding-bottom:.8mm;border-bottom:1.2px solid #1B1D18}
.an{border:1.2px solid #5C4BB5;background:#F4F2FC;border-radius:2mm;padding:2.2mm 3mm;margin-bottom:2.5mm}
.an b.q{display:block;font-size:9.6pt;margin-bottom:1mm}
.an ol{margin:0;padding-left:4.5mm} .an li{margin:.4mm 0}
.an .sg{margin-top:1.4mm;color:#333} .an .sg p{margin:.5mm 0}
table.nm td{padding:.95mm 1.4mm} table.nm td:first-child{color:#444;width:47%}
table.nm td:last-child{font-weight:600}
ol.t{margin:0 0 2.5mm;padding-left:4.5mm} ol.t li{margin:.5mm 0}
</style></head><body>
<h1>Cola de mão · Panela</h1>
<div class="meta">19/11, 21:00 · ${PRINC.length} slides de fala · ${mmss(TOTAL)} com os extras completos, ${mmss(TOTAL_CURTO)} com as frases curtas · decore a escada: título, batidas, ponte</div>
<table><tr><th></th><th>Slide</th><th>Batidas da fala, na ordem</th><th>Ponte para o próximo</th></tr>
`;
PRINC.forEach((f) => {
  K += `<tr class="${f.extra ? "x" : ""}"><td class="n">${f.n}</td><td class="s">${f.extra ? "<em>" + f.kick + "</em>" : ""}${esc(curto(f))}<small>${mmss(f.t)} · começa em ${mmss(f.inicio)}</small></td><td>${esc(f.cola.join(" · "))}</td><td class="p">${f.final ? "" : "→ "}${esc(f.pc)}</td></tr>\n`;
});
K += `</table>
<div class="leg">Linha verde = slide extra: o cronômetro do slide mostra COMPLETO (fale tudo) ou CURTA (uma frase e clique). A conclusão fica na tela nas perguntas.<br><b>Apoio, cliques a partir da conclusão:</b> ${APOIOS.map((f) => f.kick + " " + esc(f.curto) + " = " + f.cliques).join(" · ")} (1 clique = a lista; depois do último, volta à conclusão).</div>
<div class="v"><h1>Verso · perguntas e números</h1><div class="meta">As duas primeiras foram anunciadas pelo professor Rhauani na pré-apresentação.</div>
<div class="cols"><div>
<h2>Perguntas anunciadas</h2>
`;
ANUNCIADAS.forEach((p) => {
  K += `<div class="an"><b class="q">${esc(p.q)}${p.apoioKick ? " <span style=\"font-weight:400;color:#5C4BB5\">(apoio " + p.apoioKick + ", " + p.apoioCliques + " cliques)</span>" : ""}</b><ol>${p.chave.map((c) => "<li>" + esc(c) + "</li>").join("")}</ol><div class="sg">`;
  seg(p.tema).forEach((x) => { K += `<p><b>${esc(x.q)}</b> ${esc(x.chave.join(" · "))}</p>`; });
  K += `</div></div>`;
});
K += `<h2>Se travar</h2><ol class="t"><li>Olhe o slide e leia o título: ele resume a fala.</li><li>Vire para a banca e explique um cartão de cada vez.</li><li>Respire, diga "como mostra aqui" e leia o próximo cartão.</li><li>Número esquecido está no slide: aponte e leia.</li></ol>
<h2>Se não souber responder</h2><ol class="t"><li>"Isso eu não cheguei a avaliar no trabalho."</li><li>"Eu iria por este caminho: ..."</li><li>Ligue a uma limitação ou a um trabalho futuro do texto.</li></ol>
</div><div>
<h2>Números</h2><table class="nm">
`;
NUMEROS.forEach((x) => { K += `<tr><td>${esc(x.q)}</td><td>${esc(x.r)}</td></tr>`; });
K += `</table></div></div></div></body></html>`;

const TRAVESSAO = String.fromCharCode(0x2014);
for (const [n, txt] of [["ROTEIRO.md", L], ["PARA_O_CLAUDE_CONVERSA.md", C], ["roteiro-print.html", H], ["cola-print.html", K]]) {
  if (txt.includes(TRAVESSAO)) throw new Error("travessão em " + n);
}
fs.writeFileSync(R + "ROTEIRO.md", L);
fs.writeFileSync(R + "PARA_O_CLAUDE_CONVERSA.md", C);
fs.writeFileSync(D + "roteiro-print.html", H);
fs.writeFileSync(D + "cola-print.html", K);
console.log("ok:", PRINC.length, "slides de fala +", APOIOS.length, "de apoio,", mmss(TOTAL), "completo,", mmss(TOTAL_CURTO), "curto; extras:", EXTRAS.map((f) => f.kick + " até " + mmss(f.limite)).join(", "));
