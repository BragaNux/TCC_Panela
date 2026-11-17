// Monta ../treino.html: o treinador de memória da defesa. Um arquivo só, funciona offline e no celular.
// Usa os slides já montados (../slides.html, com fontes e imagens embutidas) e a fonte única das falas.
// Uso: node apresentacao/fonte/build.cjs && node apresentacao/fonte/treino.cjs
const fs = require("fs");
const path = require("path");
const AP = path.resolve(__dirname, "..");
const { FALAS, PERGUNTAS, SEGUIMENTOS, NUMEROS, COMO_DECORAR, PLANO_ESTUDO, TOTAL, TOTAL_CURTO, mmss } = require("./falas.cjs");

const deck = fs.readFileSync(path.join(AP, "slides.html"), "utf8").split("\r\n").join("\n");
const mCss = deck.match(/<style>([\s\S]*?)<\/style>/);
if (!mCss) throw new Error("CSS dos slides não encontrado");
let css = mCss[1];
const corte = css.indexOf("/* impressao (PDF de reserva) */");
if (corte > 0) css = css.slice(0, corte); // as regras de impressão dos slides não servem aqui
// a lista de apoio (data-indice) não tem fala e fica de fora do treino
let secs = (deck.match(/<section class="slide[\s\S]*?<\/section>/g) || []).filter((x) => !/^<section[^>]*data-indice/.test(x));
if (secs.length !== FALAS.length) throw new Error("slides (" + secs.length + ") e falas (" + FALAS.length + ") não batem: rode build.cjs antes");
secs = secs.map((x) => x.replace(/<video[\s\S]*?<\/video>/g, ""));

const DADOS = {
  slides: "slides.html",
  total: mmss(TOTAL), curto: mmss(TOTAL_CURTO),
  falas: FALAS.map((f) => ({ n: f.n, titulo: f.titulo.replace(" (fica na tela nas perguntas)", ""), kick: f.kick || "", extra: !!f.extra, apoio: !!f.apoio, pergunta: f.pergunta || "", demo: !!f.demo, t: f.t, cola: f.cola, fala: f.fala, curta: f.curta || "", ponte: f.ponte, pc: f.pc })),
  perguntas: [
    ...PERGUNTAS.filter((p) => p.anunciada).map((p) => ({ q: p.q, r: p.r, chave: p.chave, grupo: "anunciada" })),
    ...SEGUIMENTOS.map((p) => ({ q: p.q, r: p.r, chave: p.chave, grupo: "aprofundamento" })),
    ...PERGUNTAS.filter((p) => !p.anunciada).map((p) => ({ q: p.q, r: p.r, chave: p.chave, grupo: "provavel" })),
  ],
  numeros: NUMEROS, como: COMO_DECORAR, plano: PLANO_ESTUDO,
};
// "<" vira um escape dentro do JSON para o texto nunca fechar a tag <script>
const MENOR = String.fromCharCode(92) + "u003c";
const json = JSON.stringify(DADOS).split("<").join(MENOR);

const html = `<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Treino da defesa</title>
<style>
${css}
${fs.readFileSync(path.join(__dirname, "treino.css"), "utf8")}
</style>
</head>
<body>
<div class="tr-wrap">
  <header class="tr-top">
    <div class="tr-brand"><b>Treino da defesa</b><span id="trFalta"></span></div>
    <nav class="tr-tabs" role="tablist" aria-label="Tipos de treino">
      <button type="button" role="tab" data-tab="falar">Falar</button>
      <button type="button" role="tab" data-tab="ordem">Ordem</button>
      <button type="button" role="tab" data-tab="numeros">Números</button>
      <button type="button" role="tab" data-tab="perguntas">Perguntas</button>
      <button type="button" role="tab" data-tab="plano">Plano</button>
    </nav>
  </header>

  <section class="tr-pane" id="tab-falar">
    <div class="tr-falar">
      <div>
        <div class="tr-view"><div id="stage">
${secs.join("\n")}
        </div></div>
        <div class="tr-demo" id="trDemo"><button type="button" data-ac="p-" aria-label="Passo anterior da demo">‹</button><span id="trPasso">passo 1 de 6</span><button type="button" data-ac="p+" aria-label="Próximo passo da demo">›</button></div>
        <div class="tr-dots" id="trDots"></div>
        <p class="tr-leg">Verde: falei bem · amarelo: quase · vermelho: travei · tracejado verde: slide extra · tracejado roxo: slide de apoio (depois da conclusão)</p>
      </div>
      <div>
        <div class="tr-card" id="trPainel"></div>
        <div class="tr-nav">
          <button type="button" class="tr-b s" data-ac="ant">Anterior</button>
          <button type="button" class="tr-b s" data-ac="prox">Próximo</button>
          <label class="tr-chk"><input type="checkbox" id="trFracas"> só os que eu ainda travo</label>
        </div>
      </div>
    </div>
  </section>

  <section class="tr-pane" id="tab-ordem"><div class="tr-fc" id="fcOrdem"></div></section>
  <section class="tr-pane" id="tab-numeros"><div class="tr-fc" id="fcNumeros"></div></section>
  <section class="tr-pane" id="tab-perguntas"><div class="tr-fc" id="fcPerguntas"></div></section>
  <section class="tr-pane" id="tab-plano"><div class="tr-plano" id="trPlano"></div></section>
</div>
<script>window.T=${json};</script>
<script>
${fs.readFileSync(path.join(__dirname, "treino.client.js"), "utf8")}
</script>
</body>
</html>
`;
if (html.includes(String.fromCharCode(0x2014))) throw new Error("travessão no treino");
fs.writeFileSync(path.join(AP, "treino.html"), html);
console.log("ok", path.join(AP, "treino.html"), Math.round(html.length / 1024) + " KB,", DADOS.falas.length, "slides,", DADOS.perguntas.length, "perguntas,", DADOS.numeros.length, "números");
