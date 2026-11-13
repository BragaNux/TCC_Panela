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
const out = R + "/apresentacao/slides.html";
fs.writeFileSync(out, s);
console.log("ok", out, Math.round(s.length / 1024) + " KB,", Object.keys(cache).length, "imagens");
