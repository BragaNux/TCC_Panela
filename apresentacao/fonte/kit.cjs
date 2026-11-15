// Monta o kit da defesa para baixar: uma pasta e um .zip na Área de Trabalho, com a apresentação,
// os PDFs para decorar e estudar, o TCC e as imagens do app.
// Uso: node apresentacao/fonte/kit.cjs   (rode antes build.cjs e docs.cjs e gere os PDFs)
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const AP = path.resolve(__dirname, "..");            // apresentacao/
const REPO = path.resolve(AP, "..");
const DESK = path.resolve(REPO, "..");               // Área de Trabalho
const KIT = path.join(DESK, "Kit_Defesa_Panela");
const ZIP = path.join(DESK, "Kit_Defesa_Panela.zip");
const CH = "C:/Program Files/Google/Chrome/Application/chrome.exe";
const TMP = path.join(__dirname, "_kit_tmp");

// ---------- Markdown simples para HTML ----------
const esc = (x) => x.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
function inline(t) {
  const codes = [];
  t = t.replace(/`([^`]+)`/g, (m, c) => { codes.push(c); return "\u0000" + (codes.length - 1) + "\u0000"; });
  t = esc(t)
    .replace(/\*\*(.+?)\*\*/g, "<b>$1</b>")
    .replace(/(^|[\s(])_([^_]+?)_(?=[\s).,;:!?]|$)/g, "$1<i>$2</i>")
    .replace(/(^|[\s(])\*([^*]+?)\*(?=[\s).,;:!?]|$)/g, "$1<i>$2</i>");
  return t.replace(/\u0000(\d+)\u0000/g, (m, k) => "<code>" + esc(codes[+k]) + "</code>");
}
function md(src) {
  const L = src.split("\r\n").join("\n").split("\n");
  let out = "", i = 0;
  const isList = (l) => /^(\s*)([-*]|\d+\.)\s+/.test(l);
  while (i < L.length) {
    const l = L[i];
    if (!l.trim()) { i++; continue; }
    let m;
    if ((m = l.match(/^(#{1,4})\s+(.*)$/))) { const n = m[1].length; out += `<h${n}>${inline(m[2])}</h${n}>\n`; i++; continue; }
    if (/^\s*-{3,}\s*$/.test(l)) { out += "<hr>\n"; i++; continue; }
    if (/^\|/.test(l)) {
      const rows = []; while (i < L.length && /^\|/.test(L[i])) rows.push(L[i++]);
      const cells = (r) => r.replace(/^\||\|\s*$/g, "").split("|").map((c) => c.trim());
      let h = "<table><thead><tr>" + cells(rows[0]).map((c) => `<th>${inline(c)}</th>`).join("") + "</tr></thead><tbody>";
      rows.slice(2).forEach((r) => { h += "<tr>" + cells(r).map((c) => `<td>${inline(c)}</td>`).join("") + "</tr>"; });
      out += h + "</tbody></table>\n"; continue;
    }
    if (/^>/.test(l)) {
      const q = []; while (i < L.length && /^>/.test(L[i])) q.push(L[i++].replace(/^>\s?/, ""));
      out += `<blockquote>${md(q.join("\n"))}</blockquote>\n`; continue;
    }
    if (isList(l)) {
      const items = []; // {ind, ord, text}
      while (i < L.length && L[i].trim() && (isList(L[i]) || /^\s+\S/.test(L[i]))) {
        const mm = L[i].match(/^(\s*)([-*]|\d+\.)\s+(.*)$/);
        if (mm) items.push({ ind: mm[1].length, ord: /\d/.test(mm[2]), text: mm[3] });
        else items[items.length - 1].text += " " + L[i].trim();
        i++;
      }
      const stack = [];
      let h = "";
      items.forEach((it) => {
        while (stack.length && it.ind < stack[stack.length - 1].ind) { h += `</li></${stack.pop().tag}>`; }
        if (!stack.length || it.ind > stack[stack.length - 1].ind) { const tag = it.ord ? "ol" : "ul"; stack.push({ ind: it.ind, tag }); h += `<${tag}><li>`; }
        else h += "</li><li>";
        h += inline(it.text);
      });
      while (stack.length) h += `</li></${stack.pop().tag}>`;
      out += h + "\n"; continue;
    }
    const p = []; while (i < L.length && L[i].trim() && !/^(#{1,4}\s|\||>|\s*-{3,}\s*$)/.test(L[i]) && !isList(L[i])) p.push(L[i++].trim());
    out += `<p>${inline(p.join(" "))}</p>\n`;
  }
  return out;
}

const CSS = `@page{size:A4;margin:16mm 15mm}
body{font:10.5pt/1.5 "Segoe UI",Arial,sans-serif;color:#1B1D18}
h1{font-size:19pt;margin:0 0 3mm;color:#0B3F2E} h2{font-size:14pt;margin:7mm 0 2mm;color:#0B3F2E;border-bottom:1px solid #D8D4C8;padding-bottom:1mm}
h3{font-size:11.5pt;margin:5mm 0 1.5mm} h4{font-size:10.5pt;margin:4mm 0 1mm}
p{margin:0 0 2.2mm} ul,ol{margin:0 0 2.5mm;padding-left:6mm} li{margin:.6mm 0}
table{border-collapse:collapse;width:100%;margin:2mm 0 4mm;font-size:9.5pt;break-inside:auto} tr{break-inside:avoid}
th,td{border:1px solid #D8D4C8;padding:1.4mm 2mm;text-align:left;vertical-align:top} th{background:#F0EDE3}
blockquote{margin:1mm 0 3mm;padding:1.5mm 4mm;border-left:3px solid #79B39A;background:#F6FAF7}
code{font-family:Consolas,monospace;font-size:9pt;background:#F0EDE3;padding:0 1mm;border-radius:1mm}
hr{border:none;border-top:1px solid #D8D4C8;margin:5mm 0}
.parte{break-before:page} .capa{text-align:center;padding-top:60mm} .capa h1{font-size:28pt}
.capa p{color:#555;font-size:12pt} .toc{margin:14mm auto 0;width:120mm;text-align:left;font-size:12pt}
.toc li{margin:2mm 0}`;
const page = (title, body) => `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>${title}</title><style>${CSS}</style></head><body>${body}</body></html>`;
const pdf = (html, dest) => {
  const f = path.join(TMP, path.basename(dest, ".pdf") + ".html");
  fs.writeFileSync(f, html);
  execFileSync(CH, ["--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--print-to-pdf=" + dest, "file:///" + f.split(path.sep).join("/")], { stdio: "ignore" });
  if (!fs.existsSync(dest)) throw new Error("PDF não gerado: " + dest);
};
const ler = (f) => fs.readFileSync(path.join(AP, f), "utf8");

// ---------- pasta ----------
fs.rmSync(KIT, { recursive: true, force: true });
fs.rmSync(TMP, { recursive: true, force: true });
for (const d of ["1_Apresentar", "2_Decorar", "3_Estudar", "4_Imagens_do_app"]) fs.mkdirSync(path.join(KIT, d), { recursive: true });
fs.mkdirSync(TMP, { recursive: true });

const copia = (de, para) => { if (!fs.existsSync(de)) throw new Error("falta: " + de); fs.copyFileSync(de, para); };
copia(path.join(AP, "slides.html"), path.join(KIT, "1_Apresentar", "slides.html"));
copia(path.join(AP, "slides.pdf"), path.join(KIT, "1_Apresentar", "slides_reserva.pdf"));
copia(path.join(AP, "ROTEIRO.pdf"), path.join(KIT, "2_Decorar", "Roteiro_da_fala.pdf"));
copia(path.join(AP, "PARA_O_CLAUDE_CONVERSA.md"), path.join(KIT, "2_Decorar", "PARA_O_CLAUDE_CONVERSA.md"));
copia(path.join(DESK, "TCC_Panela_Brayan_Martins_de_Oliveira.pdf"), path.join(KIT, "3_Estudar", "TCC_Panela_versao_final.pdf"));

// imagens usadas nos slides (cópia; o slides.html já as traz dentro)
const src = fs.readFileSync(path.join(__dirname, "deck.src.html"), "utf8");
const imgs = [...new Set([...src.matchAll(/src="img\/([^"]+)"/g)].map((m) => m[1]))];
imgs.forEach((n) => {
  const de = n === "logo.png" ? path.join(REPO, "panela-app/panela_flutter/assets/images/panela_icon_sem_fundo_sem_escrita.png") : path.join(REPO, "TCC_Final/Imagens/app", n);
  copia(de, path.join(KIT, "4_Imagens_do_app", n));
});

// material de estudo: um PDF com o que serve às perguntas
const partes = [
  ["Números, como funciona e perguntas longas", "ESTUDO.md"],
  ["Banco de perguntas da banca", "PERGUNTAS.md"],
  ["Referências-chave do TCC", "REFERENCIAS_CHAVE.md"],
  ["Demo e celular", "DEMO.md"],
];
let corpo = `<div class="capa"><h1>Material de estudo</h1><p>Defesa do TCC · Panela · 19/11/2026, 21:00</p>
<ol class="toc">${partes.map(([t]) => `<li>${t}</li>`).join("")}</ol></div>`;
partes.forEach(([t, f]) => { corpo += `<div class="parte">${md(ler(f))}</div>`; });
pdf(page("Material de estudo", corpo), path.join(KIT, "3_Estudar", "Material_de_estudo.pdf"));

// comece aqui
const roteiro = ler("ROTEIRO.md");
const tot = roteiro.match(/Com os extras completos: \*\*([\d:]+)\*\*/), cur = roteiro.match(/Com os extras só na frase curta: \*\*([\d:]+)\*\*/);
const comece = `# Kit da defesa · Panela

**Quinta, 19/11/2026, às 21:00** · Banca 2, sala Mini 2 AMF 3 · você é o último (a banca começa às 19:00).
Apresentação: 20 slides (15 principais e 5 extras), de ${cur ? cur[1] : "12:30"} a ${tot ? tot[1] : "14:25"}.

## O que tem em cada pasta
| Pasta | Arquivo | Para quê |
| :-- | :-- | :-- |
| 1_Apresentar | \`slides.html\` | **A apresentação.** Abra no Chrome ou no Edge e aperte F11. Funciona sem internet: as fotos e as fontes já estão dentro do arquivo. |
| 1_Apresentar | \`slides_reserva.pdf\` | Os mesmos slides em PDF, se o computador da sala não abrir o HTML. |
| 2_Decorar | \`Roteiro_da_fala.pdf\` | **A fala de cada slide**, a frase de ponte para o próximo, as frases curtas dos extras e as 10 perguntas. É este que você passa a limpo no caderno. |
| 2_Decorar | \`PARA_O_CLAUDE_CONVERSA.md\` | Mande este arquivo para o Claude no modo conversa e peça "vamos treinar". Ele te treina slide por slide, nos números e nas perguntas. |
| 3_Estudar | \`Material_de_estudo.pdf\` | Números, como o sistema funciona, o banco completo de perguntas, as referências e a preparação da demo. |
| 3_Estudar | \`TCC_Panela_versao_final.pdf\` | O TCC entregue, para conferir qualquer detalhe. |
| 4_Imagens_do_app | \`*.jpg\`, \`logo.png\` | As telas usadas nos slides. Só uma cópia: o \`slides.html\` não precisa delas. |

## No dia, com o passador
- **Avançar:** passador, clique esquerdo, seta para a direita ou Page Down. **Voltar:** clique direito ou seta para a esquerda.
- Tela cheia: F11 (ou o botão de "play" do passador). Tela preta: B.
- Cada clique é a próxima coisa. Na demo (slide 11), cada clique troca a tela do celular, seis vezes.
- **Slides extra** (número com ponto: 06.1, 06.2, 08.1, 09.1, 10.1): o cronômetro no canto mostra COMPLETO (fale tudo) ou CURTA (diga a frase curta e clique).
- **Cronômetro no canto:** começa no primeiro clique; amarelo = 30 s atrasado, vermelho = 1 min atrasado, piscando = passou de 15 min. Some no slide final. Z zera (para ensaiar).
- O último slide não avança: ele fica na tela durante as perguntas.

## Plano até a defesa
- **Sexta 13 e sábado 14:** slides 1 a 10, um por vez, em voz alta. Passar a fala a limpo no caderno.
- **Domingo 15:** slides 11 a 20, as pontes e as frases curtas dos extras. Os números de cor.
- **Segunda 16:** as 10 perguntas do roteiro, duas rodadas com o Claude.
- **Terça 17:** dois ensaios completos com cronômetro (um com os extras completos, outro com as frases curtas).
- **Quarta 18:** um ensaio leve e as perguntas que você errou. Dormir cedo.

## Antes de sair de casa no dia 19
- Levar o \`slides.html\` e o \`slides_reserva.pdf\` no notebook **e** num pendrive.
- Testar o passador no notebook (avançar e voltar).
- Celular com a bateria cheia e o app (se for oferecer à banca): sair da conta e entrar de novo.
`;
pdf(page("Comece aqui", md(comece)), path.join(KIT, "00_COMECE_AQUI.pdf"));

// zip
fs.rmSync(TMP, { recursive: true, force: true });
fs.rmSync(ZIP, { force: true });
execFileSync("powershell.exe", ["-NoProfile", "-Command", `Compress-Archive -Path '${KIT}\\*' -DestinationPath '${ZIP}'`], { stdio: "inherit" });
const kb = (f) => Math.round(fs.statSync(f).size / 1024);
const lista = [];
(function walk(d, p = "") { for (const n of fs.readdirSync(d)) { const f = path.join(d, n); if (fs.statSync(f).isDirectory()) walk(f, p + n + "/"); else lista.push(p + n + " (" + kb(f) + " KB)"); } })(KIT);
console.log(lista.join("\n"));
console.log("zip:", ZIP, kb(ZIP) + " KB");
