// Testa os slides pelo Chrome DevTools Protocol: passador, mouse, F5, demo, cronômetro e último slide.
// Os números (total de slides, extras, tempos) vêm do próprio slides.html e de falas.cjs, não ficam fixos aqui.
import { spawn } from "node:child_process";
import { createRequire } from "node:module";
const { FALAS, PRINC, APOIOS } = createRequire(import.meta.url)("./falas.cjs");
const FINN = PRINC.length; // número do slide final (a conclusão)
const CH = "C:/Program Files/Google/Chrome/Application/chrome.exe";
const PAGINA = new URL("../slides.html", import.meta.url).href;
const p = spawn(CH, ["--headless=new", "--disable-gpu", "--remote-debugging-port=9333", "--window-size=1600,900", "--user-data-dir=" + process.env.TEMP + "/navtest", "about:blank"]);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let list;
for (let k = 0; k < 40; k++) { try { list = await (await fetch("http://127.0.0.1:9333/json")).json(); if (list.length) break; } catch {} await sleep(250); }
const page = list.find((t) => t.type === "page");
const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r));
let id = 0; const pend = {};
ws.addEventListener("message", (e) => { const m = JSON.parse(e.data); if (pend[m.id]) { pend[m.id](m.result); delete pend[m.id]; } });
const cmd = (method, params = {}) => new Promise((r) => { const i = ++id; pend[i] = r; ws.send(JSON.stringify({ id: i, method, params })); });
const ev = async (x) => (await cmd("Runtime.evaluate", { expression: x, returnByValue: true })).result.value;
const key = async (k, code, vk) => { await cmd("Input.dispatchKeyEvent", { type: "rawKeyDown", key: k, code, windowsVirtualKeyCode: vk }); await cmd("Input.dispatchKeyEvent", { type: "keyUp", key: k, code, windowsVirtualKeyCode: vk }); await sleep(60); };
const click = async (button = "left") => { await cmd("Input.dispatchMouseEvent", { type: "mousePressed", x: 800, y: 450, button, clickCount: 1 }); await cmd("Input.dispatchMouseEvent", { type: "mouseReleased", x: 800, y: 450, button, clickCount: 1 }); await sleep(60); };
const hash = () => ev("location.hash");
let falhas = 0;
const ok = (cond, msg) => { console.log((cond ? "OK   " : "FALHA") + " " + msg); if (!cond) { falhas++; process.exitCode = 1; } };
const cronOn = async () => ev("document.getElementById('cron').classList.contains('on')");
const cronCls = async () => ev("document.getElementById('cron').className");
const cronTxt = async () => ev("document.querySelector('#cron span').textContent");
const cronT = async () => ev("document.querySelector('#cron b').textContent");
const irPara = async (n) => { while ((await hash()).replace(/\..*/, "") !== "#" + n) await key("PageDown", "PageDown", 34); };

await cmd("Page.enable"); await cmd("Page.navigate", { url: PAGINA }); await sleep(1500);
await ev("sessionStorage.clear()"); await cmd("Page.reload"); await sleep(1200);

// --- navegação básica ---
ok((await hash()) === "#1", "abre no slide 1: " + (await hash()));
ok(!(await cronOn()), "cronômetro escondido na capa antes do primeiro clique");
await key("PageDown", "PageDown", 34); ok((await hash()) === "#2", "Page Down (passador) avança: " + (await hash()));
ok(await cronOn(), "cronômetro aparece no primeiro clique");
// (o Chrome sem tela pode atrasar o relógio da página em até 1 s; por isso a folga)
await sleep(2400); ok(/^0:0[1-4]$/.test(await cronT()), "cronômetro conta: " + (await cronT()));
await key("PageUp", "PageUp", 33); ok((await hash()) === "#1", "Page Up (passador) volta: " + (await hash()));
ok(!(await cronOn()), "cronômetro some ao voltar para a capa");
await sleep(1200); await click("left"); ok((await hash()) === "#2", "clique esquerdo avança: " + (await hash()));
await sleep(600); ok(/^0:0[01]$/.test(await cronT()), "sair da capa de novo recomeça o cronômetro do zero: " + (await cronT()));
await click("right"); ok((await hash()) === "#1", "clique direito volta: " + (await hash()));
await key("ArrowRight", "ArrowRight", 39); ok((await hash()) === "#2", "seta direita avança");
await ev("window.__marca=1"); await key("F5", "F5", 116); await sleep(400);
ok((await ev("window.__marca")) === 1, "F5 não recarrega a página");

// --- estrutura: slides, extras e plano de tempos batem com falas.cjs ---
const TOTAL = await ev("document.querySelectorAll('.slide').length");
const PLANO = await ev("window.PLANO");
const EXTRAS = FALAS.filter((f) => f.extra);
ok(TOTAL === FALAS.length + 1, TOTAL + " slides: " + FALAS.length + " com fala + a lista de apoio");
ok((await ev("document.querySelectorAll('.slide[data-apoio]').length")) === APOIOS.length, APOIOS.length + " slides de apoio");
ok((await ev("[...document.querySelectorAll('.slide[data-apoio] .k b')].map(e=>e.textContent).join()")) === APOIOS.map((f) => f.kick).join(), "apoios numerados " + APOIOS.map((f) => f.kick).join(", "));
ok(PLANO.length === TOTAL, "plano de tempos tem uma entrada por slide");
ok((await ev("document.querySelectorAll('.slide[data-extra]').length")) === EXTRAS.length, EXTRAS.length + " slides extra");
ok((await ev("[...document.querySelectorAll('.slide')].map((s,k)=>s.hasAttribute('data-extra')?k+1:0).filter(Boolean).join()")) === EXTRAS.map((f) => f.n).join(), "os extras estão nas posições das falas: " + EXTRAS.map((f) => f.n + "=" + f.kick).join(" "));
ok((await ev("[...document.querySelectorAll('.slide[data-extra] .k b')].map(e=>e.textContent).join()")) === EXTRAS.map((f) => f.kick).join(), "numeração com ponto dos extras: " + EXTRAS.map((f) => f.kick).join(", "));
ok((await ev("[...document.querySelectorAll('.ft .n')].every((e)=>e.textContent!=='')")), "páginas numeradas");
ok((await ev("document.querySelectorAll('.slide')[" + (FINN - 1) + "].hasAttribute('data-final')")), "o slide " + FINN + " é a conclusão, e os apoios vêm depois dela");

// --- cronômetro: cores e COMPLETO/CURTA no primeiro extra ---
const E1 = EXTRAS[0];
await irPara(E1.n);
ok((await hash()) === "#" + E1.n, "chega no primeiro extra (" + E1.kick + "): " + (await hash()));
await ev("__cronSet(" + (E1.limite - 5) + ")"); await sleep(600);
ok((await cronTxt()) === "completo", "extra dentro do limite: completo (" + (await cronTxt()) + ")");
ok(!/am|vm/.test(await cronCls()), "no tempo: sem cor (" + (await cronCls()) + ")");
await ev("__cronSet(" + (E1.limite + 5) + ")"); await sleep(600);
ok((await cronTxt()) === "curta", "extra depois do limite: curta (" + (await cronTxt()) + ")");
await ev("__cronSet(" + (E1.acum + 40) + ")"); await sleep(600);
ok(/ am/.test(await cronCls()), "40 s depois do fim planejado: amarelo (" + (await cronCls()) + ")");
await ev("__cronSet(" + (E1.acum + 80) + ")"); await sleep(600);
ok(/vm/.test(await cronCls()) && !/pisca/.test(await cronCls()), "80 s depois do fim planejado: vermelho (" + (await cronCls()) + ")");
await ev("__cronSet(905)"); await sleep(600);
ok(/vm/.test(await cronCls()) && /pisca/.test(await cronCls()), "depois de 15 min: vermelho piscando (" + (await cronCls()) + ")");
await ev("__cronSet(" + E1.inicio + ")");

// --- demo: seis telas, um clique cada ---
const DEMO = await ev("[...document.querySelectorAll('.slide')].indexOf(document.getElementById('s-demo'))+1");
await irPara(DEMO - 1);
await key("PageDown", "PageDown", 34); ok((await hash()) === "#" + DEMO, "demo começa no passo 0: " + (await hash()));
ok((await ev("document.querySelector('#s-demo img.on').dataset.shot")) === "0", "demo mostra a tela 0");
for (let k = 1; k <= 5; k++) { await click("left"); }
ok((await hash()) === "#" + DEMO + ".5", "5 cliques chegam ao passo 5: " + (await hash()));
ok((await ev("document.querySelector('#s-demo img.on').dataset.shot")) === "5", "demo mostra a tela 5");
ok((await ev("document.querySelectorAll('#s-demo .passos li.feito').length")) === 5, "passos anteriores marcados como feitos");
await click("left"); ok((await hash()) === "#" + (DEMO + 1), "clique depois do passo 5 vai ao slide seguinte: " + (await hash()));
await click("right"); ok((await hash()) === "#" + DEMO + ".5", "voltar cai no último passo da demo: " + (await hash()));

// --- slide final: fica na tela nas perguntas ---
await key("End", "End", 35); ok((await hash()) === "#" + FINN, "End vai à conclusão: " + (await hash()));
ok(!(await cronOn()), "cronômetro escondido no slide final");
const telaCel = () => ev("[...document.querySelectorAll('#s-final .phone img.car')].findIndex(e=>e.classList.contains('on'))");
const t0cel = await telaCel(); await sleep(5200);
ok((await ev("document.querySelectorAll('#s-final .phone img.car').length")) >= 4 && (await telaCel()) !== t0cel, "o celular do slide final troca de tela sozinho (" + t0cel + " para " + (await telaCel()) + ")");
await key("b", "KeyB", 66); ok(await ev("document.getElementById('black').classList.contains('on')"), "B deixa a tela preta");
await click("left"); ok(!(await ev("document.getElementById('black').classList.contains('on')")) && (await hash()) === "#" + FINN, "clique tira a tela preta sem mudar de slide");
await cmd("Page.reload"); await sleep(1200); ok((await hash()) === "#" + FINN, "recarregar mantém o slide: " + (await hash()));

// --- apoio: da conclusão, a lista e os apoios em ordem; depois do último, volta à conclusão ---
await click("left"); ok((await ev("document.querySelector('.slide.on').id")) === "s-lista", "um clique a partir da conclusão mostra a lista de apoio");
await sleep(600); ok(!(await cronOn()), "depois do final, o cronômetro não reaparece (perguntas)");
for (const f of APOIOS) {
  await click("left");
  ok((await ev("document.querySelector('.slide.on').id")) === "s-ap-" + f.perg, f.kick + " em " + f.cliques + " cliques a partir da conclusão: " + (await ev("document.querySelector('.slide.on').id")));
}
await click("left"); ok((await hash()) === "#" + FINN, "depois do último apoio, o clique volta à conclusão: " + (await hash()));
await click("left"); await click("left"); await click("right"); await click("right");
ok((await hash()) === "#" + FINN, "voltando de um apoio, chega de novo à conclusão: " + (await hash()));

// --- novo ensaio: da capa, o cronômetro recomeça; Z também zera ---
await key("Home", "Home", 36); await key("PageDown", "PageDown", 34); await sleep(600);
ok((await cronOn()) && /^0:0[01]$/.test(await cronT()), "recomeçar da capa religa o cronômetro do zero: " + (await cronT()));
await key("z", "KeyZ", 90); await sleep(300); ok(!(await cronOn()), "Z zera o cronômetro (para ensaio)");

// --- recursos embutidos ---
ok((await ev("document.fonts.check('600 60px \"Space Grotesk\"') && document.fonts.check('400 20px Archivo')")), "fontes embutidas carregadas");
ok((await ev("[...document.images].every(i=>i.complete&&i.naturalWidth>0)")), "todas as imagens carregadas");
console.log(falhas ? falhas + " FALHA(S)" : "tudo certo");
ws.close(); p.kill();
