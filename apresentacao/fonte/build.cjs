// Monta apresentacao/slides.html com imagens e fontes embutidas (funciona offline, num arquivo só).
const fs = require("fs");
const path = require("path");
const D = __dirname;
const R = path.resolve(__dirname, "../..");
let s = fs.readFileSync(path.join(D, "deck.src.html"), "utf8");

const b64 = (f) => fs.readFileSync(f).toString("base64");
s = s.replace("url(FONT_ARCHIVO)", "url(data:font/woff2;base64," + b64(path.join(D, "fonts/archivo.woff2")) + ")");
s = s.replace("url(FONT_GROTESK)", "url(data:font/woff2;base64," + b64(path.join(D, "fonts/grotesk.woff2")) + ")");

const cache = {};
s = s.replace(/src="img\/([^"]+)"/g, (m, nome) => {
  if (!cache[nome]) {
    const f = nome === "logo.png"
      ? R + "/panela-app/panela_flutter/assets/images/panela_icon_sem_fundo_sem_escrita.png"
      : R + "/TCC_Final/Imagens/app/" + nome;
    if (!fs.existsSync(f)) throw new Error("imagem não encontrada: " + f);
    const mime = nome.endsWith(".png") ? "image/png" : "image/jpeg";
    cache[nome] = "data:" + mime + ";base64," + b64(f);
  }
  return 'src="' + cache[nome] + '"';
});

if (/\u2014/.test(s)) throw new Error("travessão no slides");
// plano de tempos do cronômetro, da mesma fonte do roteiro
const { FALAS } = require("./falas.cjs");
const nSlides = (s.match(/<section class="slide/g) || []).length;
if (nSlides !== FALAS.length) throw new Error("slides (" + nSlides + ") e falas (" + FALAS.length + ") não batem");
const PLANO = FALAS.map((f) => (f.extra ? { fim: f.inicio + f.t, extra: 1, limite: f.limite } : { fim: f.inicio + f.t }));
if (!s.includes("/*PLANO*/[]")) throw new Error("marcador do plano");
s = s.replace("/*PLANO*/[]", JSON.stringify(PLANO));
const out = R + "/apresentacao/slides.html";
fs.writeFileSync(out, s);
console.log("ok", out, Math.round(s.length / 1024) + " KB,", Object.keys(cache).length, "imagens");
