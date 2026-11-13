// Testa a navegação dos slides pelo Chrome DevTools Protocol (passador, mouse, F5, último slide).
import { spawn } from "node:child_process";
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
const ok = (cond, msg) => { console.log((cond ? "OK   " : "FALHA") + " " + msg); if (!cond) process.exitCode = 1; };

await cmd("Page.enable"); await cmd("Page.navigate", { url: PAGINA }); await sleep(1500);
ok((await hash()) === "#1", "abre no slide 1: " + (await hash()));
await key("PageDown", "PageDown", 34); ok((await hash()) === "#2", "Page Down (passador) avança: " + (await hash()));
await key("PageUp", "PageUp", 33); ok((await hash()) === "#1", "Page Up (passador) volta: " + (await hash()));
await click("left"); ok((await hash()) === "#2", "clique esquerdo avança: " + (await hash()));
await click("right"); ok((await hash()) === "#1", "clique direito volta: " + (await hash()));
await key("ArrowRight", "ArrowRight", 39); ok((await hash()) === "#2", "seta direita avança");
await ev("window.__marca=1"); await key("F5", "F5", 116); await sleep(400);
ok((await ev("window.__marca")) === 1, "F5 não recarrega a página");
for (let k = 0; k < 6; k++) await key("PageDown", "PageDown", 34);
ok((await hash()) === "#8", "chega no slide 8: " + (await hash()));
await key("PageDown", "PageDown", 34); ok((await hash()) === "#9", "demo começa no passo 0: " + (await hash()));
ok((await ev("document.querySelector('#s-demo img.on').dataset.shot")) === "0", "demo mostra a tela 0");
for (let k = 1; k <= 5; k++) { await click("left"); }
ok((await hash()) === "#9.5", "5 cliques chegam ao passo 5: " + (await hash()));
ok((await ev("document.querySelector('#s-demo img.on').dataset.shot")) === "5", "demo mostra a tela 5");
ok((await ev("document.querySelectorAll('#s-demo .passos li.feito').length")) === 5, "passos anteriores marcados como feitos");
await click("left"); ok((await hash()) === "#10", "clique depois do passo 5 vai ao slide 10: " + (await hash()));
await click("right"); ok((await hash()) === "#9.5", "voltar da 10 cai no último passo da demo: " + (await hash()));
await key("End", "End", 35); ok((await hash()) === "#15", "End vai ao último slide");
await click("left"); await key("PageDown", "PageDown", 34); ok((await hash()) === "#15", "último slide não avança (fica nas perguntas)");
await key("b", "KeyB", 66); ok(await ev("document.getElementById('black').classList.contains('on')"), "B deixa a tela preta");
await click("left"); ok(!(await ev("document.getElementById('black').classList.contains('on')")) && (await hash()) === "#15", "clique tira a tela preta sem mudar de slide");
await cmd("Page.reload"); await sleep(1200); ok((await hash()) === "#15", "recarregar mantém o slide: " + (await hash()));
ok((await ev("document.fonts.check('600 60px \"Space Grotesk\"') && document.fonts.check('400 20px Archivo')")), "fontes embutidas carregadas");
ok((await ev("[...document.images].every(i=>i.complete&&i.naturalWidth>0)")), "todas as imagens carregadas");
ws.close(); p.kill();
