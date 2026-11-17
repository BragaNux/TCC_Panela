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
// Cada <section> corresponde a uma entrada de FALAS, na mesma ordem; a lista de apoio (data-indice) não tem fala.
const tags = s.match(/<section class="slide[^>]*>/g) || [];
let k = 0;
const PLANO = tags.map((tag) => {
  if (/data-indice/.test(tag)) return {};
  const f = FALAS[k++];
  if (!f) throw new Error("há mais slides do que falas");
  if (!!f.apoio !== /data-apoio/.test(tag) || !!f.extra !== /data-extra/.test(tag) || !!f.final !== /data-final/.test(tag)) throw new Error("slide " + k + " (" + f.titulo + ") não bate com o tipo da fala: " + tag);
  if (f.apoio && !tag.includes('id="s-ap-' + f.perg + '"')) throw new Error("apoio fora de ordem: esperava s-ap-" + f.perg + " em " + tag);
  return f.extra ? { fim: f.inicio + f.t, extra: 1, limite: f.limite } : { fim: f.inicio + f.t };
});
if (k !== FALAS.length) throw new Error("slides (" + k + ") e falas (" + FALAS.length + ") não batem");
if (!s.includes("/*PLANO*/[]")) throw new Error("marcador do plano");
s = s.replace("/*PLANO*/[]", JSON.stringify(PLANO));
const out = R + "/apresentacao/slides.html";
fs.writeFileSync(out, s);
console.log("ok", out, Math.round(s.length / 1024) + " KB,", Object.keys(cache).length, "imagens");
