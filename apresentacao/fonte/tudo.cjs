// Gera tudo de uma vez, na ordem certa, e roda os testes:
//   slides.html, ROTEIRO.md, PARA_O_CLAUDE_CONVERSA.md, treino.html, os três PDFs e o kit da Área de Trabalho.
// Uso: node apresentacao/fonte/tudo.cjs            (tudo)
//      node apresentacao/fonte/tudo.cjs --sem-kit  (não mexe na Área de Trabalho)
const path = require("path");
const fs = require("fs");
const { execFileSync } = require("child_process");
const F = __dirname;
const AP = path.resolve(F, "..");
const CH = "C:/Program Files/Google/Chrome/Application/chrome.exe";
const url = (f) => "file:///" + f.split(path.sep).join("/");
const node = (arq, ...args) => { console.log("> " + arq); execFileSync(process.execPath, [path.join(F, arq), ...args], { stdio: "inherit" }); };
const pdf = (origem, destino, extra = []) => {
  console.log("> " + path.basename(destino));
  fs.rmSync(destino, { force: true });
  execFileSync(CH, ["--headless=new", "--disable-gpu", "--no-pdf-header-footer", ...extra, "--print-to-pdf=" + destino, url(origem)], { stdio: "ignore" });
  if (!fs.existsSync(destino)) throw new Error("PDF não gerado: " + destino);
};

node("build.cjs");
node("docs.cjs");
node("treino.cjs");
pdf(path.join(AP, "slides.html"), path.join(AP, "slides.pdf"), ["--virtual-time-budget=4000"]);
pdf(path.join(F, "roteiro-print.html"), path.join(AP, "ROTEIRO.pdf"));
pdf(path.join(F, "cola-print.html"), path.join(AP, "COLA.pdf"));
node("nav-test.mjs");
node("treino-test.mjs");
if (!process.argv.includes("--sem-kit")) node("kit.cjs");
console.log("pronto");
