// Testa o treinador (treino.html) no Chrome sem tela: erros de script, abas, dica, conferir, notas e filtros.
// Com um diretório como argumento, grava capturas de tela nele (computador e celular).
import { spawn } from "node:child_process";
import fs from "node:fs";
import { createRequire } from "node:module";
const { FALAS, PERGUNTAS, SEGUIMENTOS, NUMEROS } = createRequire(import.meta.url)("./falas.cjs");
const CH = "C:/Program Files/Google/Chrome/Application/chrome.exe";
const PAGINA = new URL("../treino.html", import.meta.url).href;
const OUT = process.argv[2] || "";
const p = spawn(CH, ["--headless=new", "--disable-gpu", "--remote-debugging-port=9335", "--window-size=1280,860", "--user-data-dir=" + process.env.TEMP + "/treinotest", "about:blank"]);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let list;
for (let k = 0; k < 40; k++) { try { list = await (await fetch("http://127.0.0.1:9335/json")).json(); if (list.length) break; } catch {} await sleep(250); }
const ws = new WebSocket(list.find((t) => t.type === "page").webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r));
let id = 0; const pend = {}; const erros = [];
ws.addEventListener("message", (e) => {
  const m = JSON.parse(e.data);
  if (m.method === "Runtime.exceptionThrown") erros.push(m.params.exceptionDetails.exception?.description || m.params.exceptionDetails.text);
  if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error") erros.push("console: " + m.params.args.map((a) => a.value).join(" "));
  if (pend[m.id]) { pend[m.id](m.result); delete pend[m.id]; }
});
const cmd = (method, params = {}) => new Promise((r) => { const i = ++id; pend[i] = r; ws.send(JSON.stringify({ id: i, method, params })); });
const ev = async (x) => (await cmd("Runtime.evaluate", { expression: x, returnByValue: true })).result.value;
const clica = async (sel) => { const okc = await ev("(function(){var e=document.querySelector(" + JSON.stringify(sel) + ");if(!e)return false;e.click();return true;})()"); await sleep(80); return okc; };
const texto = (sel) => ev("(document.querySelector(" + JSON.stringify(sel) + ")||{}).textContent||''");
const conta = (sel) => ev("document.querySelectorAll(" + JSON.stringify(sel) + ").length");
let falhas = 0;
const ok = (cond, msg) => { console.log((cond ? "OK   " : "FALHA") + " " + msg); if (!cond) { falhas++; process.exitCode = 1; } };
const shot = async (nome) => { if (!OUT) return; await sleep(450); const r = await cmd("Page.captureScreenshot", { format: "png" }); fs.writeFileSync(OUT + "/" + nome + ".png", Buffer.from(r.data, "base64")); };
const tela = (w, h, mobile) => cmd("Emulation.setDeviceMetricsOverride", { width: w, height: h, deviceScaleFactor: mobile ? 2 : 1, mobile: !!mobile });

await cmd("Runtime.enable"); await cmd("Page.enable");
await tela(1280, 860, false);
await cmd("Page.navigate", { url: PAGINA }); await sleep(1500);
await ev("localStorage.clear()"); await cmd("Page.reload"); await sleep(1500);

const N = FALAS.length;
ok((await conta(".tr-view .slide")) === N, N + " slides dentro do treinador");
ok((await conta(".tr-view .slide.on")) === 1 && (await ev("document.querySelector('.tr-view .slide.on').id")) === "s-capa", "começa na capa");
ok((await conta("#trDots button")) === N, "um botão por slide");
ok((await conta("#trDots button.x")) === FALAS.filter((f) => f.extra).length, "extras marcados com borda tracejada");
ok(/slides no verde/.test(await texto("#trFalta")), "cabeçalho mostra o progresso: " + (await texto("#trFalta")));
ok((await ev("Math.abs(document.querySelector('#stage').getBoundingClientRect().width - document.querySelector('.tr-view').clientWidth) < 2")), "slide reduzido para caber na moldura");
await shot("t1-falar-inicio");

// dica, conferir, nota
ok((await conta("#trPainel .tr-hint span")) === 0 && (await conta("#trPainel .tr-ref")) === 0, "fala e dica escondidas no começo");
await clica('#trPainel [data-ac="dica"]');
ok((await conta("#trPainel .tr-hint span")) === FALAS[0].cola.length, "dica mostra as " + FALAS[0].cola.length + " batidas");
await clica('#trPainel [data-ac="ver"]');
ok((await conta("#trPainel .tr-ref li")) === FALAS[0].fala.length, "conferir mostra a fala de referência");
ok(/Ponte:/.test(await texto("#trPainel .tr-ponte")), "mostra a ponte");
await shot("t2-falar-conferido");
await clica('#trPainel [data-ac="g3"]');
ok((await ev("document.querySelector('.tr-view .slide.on').id")) === "s-problema", "dar a nota avança para o próximo slide");
ok((await conta("#trDots button.g3")) === 1, "o slide marcado fica verde");
ok(/^.*1 de \d+ slides no verde/.test(await texto("#trFalta")), "cabeçalho conta 1 no verde");

// extra: mostra a frase curta
const E = FALAS.find((f) => f.extra);
await clica('#trDots [data-ir="' + E.n + '"]');
ok(/extra/.test(await texto("#trPainel .tr-tag")), "slide extra tem a etiqueta: " + (await texto("#trPainel .tr-tag")));
await clica('#trPainel [data-ac="ver"]');
ok((await texto("#trPainel .tr-curta")).includes(E.curta.slice(0, 30)), "slide extra mostra a frase curta");
await shot("t3-falar-extra");
await clica('#trPainel [data-ac="g1"]');
ok((await conta("#trDots button.g1")) === 1, "nota Travei fica vermelha");

// demo: passos
const D = FALAS.find((f) => f.demo);
await clica('#trDots [data-ir="' + D.n + '"]');
ok(await ev("document.getElementById('trDemo').classList.contains('on')"), "controles de passo aparecem na demo");
await clica('#trDemo [data-ac="p+"]'); await clica('#trDemo [data-ac="p+"]');
ok((await ev("document.querySelector('#s-demo img.on').dataset.shot")) === "2" && /passo 3 de 6/.test(await texto("#trPasso")), "passos da demo trocam a tela do celular");

// filtro: só os que ainda travo
await ev("document.getElementById('trFracas').click()"); await sleep(80);
await clica('#tab-falar [data-ac="prox"]');
ok((await ev("document.querySelector('.tr-view .slide.on').id")) !== "s-capa", "com o filtro, pula o slide já marcado como Falei bem");
await ev("document.getElementById('trFracas').click()"); await sleep(80);

// abas de cartões
await clica('.tr-tabs [data-tab="ordem"]');
ok(/Cartão 1 de/.test(await texto("#fcOrdem .tr-prog")) && (await ev("document.getElementById('tab-ordem').classList.contains('on')")), "aba Ordem abre: " + (await texto("#fcOrdem .tr-prog span")));
await clica('#fcOrdem [data-ac="ver"]');
ok(/Depois vem/.test(await texto("#fcOrdem .tr-a")), "Ordem mostra a ponte e o próximo slide");
await shot("t4-ordem");

await clica('.tr-tabs [data-tab="numeros"]');
ok((await texto("#fcNumeros .tr-prog span")) === "Cartão 1 de " + NUMEROS.length, NUMEROS.length + " cartões de números");
await clica('#fcNumeros [data-ac="ver"]'); await clica('#fcNumeros [data-ac="g3"]');
ok(/Cartão 2 de/.test(await texto("#fcNumeros .tr-prog span")) && /1 de/.test(await texto("#fcNumeros .tr-prog span:last-child")), "acertar um número avança e conta");
await ev("document.querySelector('#fcNumeros [data-ac=fracas]').click()"); await sleep(80);
ok((await texto("#fcNumeros .tr-prog span")) === "Cartão 1 de " + (NUMEROS.length - 1), "filtro tira da lista o número já acertado");
await ev("document.querySelector('#fcNumeros [data-ac=fracas]').click()"); await sleep(80);

await clica('.tr-tabs [data-tab="perguntas"]');
const AN = PERGUNTAS.filter((x) => x.anunciada).length;
ok((await texto("#fcPerguntas .tr-prog span")) === "Cartão 1 de " + AN, "Perguntas abre nas " + AN + " anunciadas");
ok(/anunciada/.test(await texto("#fcPerguntas .tr-tag")), "pergunta anunciada tem etiqueta");
await clica('#fcPerguntas [data-ac="dica"]');
ok((await conta("#fcPerguntas .tr-hint span")) === 3, "dica mostra as 3 âncoras");
await clica('#fcPerguntas [data-ac="ver"]');
ok((await texto("#fcPerguntas .tr-a")).length > 200, "mostra a resposta de referência");
await shot("t5-perguntas");
await clica('#fcPerguntas [data-grupo="aprofundamento"]');
ok((await texto("#fcPerguntas .tr-prog span")) === "Cartão 1 de " + SEGUIMENTOS.length, SEGUIMENTOS.length + " aprofundamentos");
await clica('#fcPerguntas [data-grupo="todas"]');
ok((await texto("#fcPerguntas .tr-prog span")) === "Cartão 1 de " + (PERGUNTAS.length + SEGUIMENTOS.length), (PERGUNTAS.length + SEGUIMENTOS.length) + " perguntas no total");
await clica('#fcPerguntas [data-grupo="anunciada"]');

await clica('.tr-tabs [data-tab="plano"]');
ok((await conta("#trPlano input[type=checkbox]")) >= 9, "plano com as tarefas dos dias");
ok(/1\/\d+/.test(await texto("#trPlano .tr-resumo b")), "resumo mostra o progresso: " + (await texto("#trPlano .tr-resumo b")));
await ev("document.querySelector('#trPlano input[type=checkbox]').click()"); await sleep(120);
ok((await conta("#trPlano label.ok")) === 1, "marcar uma tarefa do plano risca o item");
await shot("t6-plano");

// o progresso fica guardado
await cmd("Page.reload"); await sleep(1500);
ok(await ev("document.getElementById('tab-plano').classList.contains('on')"), "ao reabrir, volta na mesma aba");
ok((await conta("#trPlano label.ok")) === 1, "ao reabrir, a tarefa continua marcada");
await clica('.tr-tabs [data-tab="falar"]');
ok((await conta("#trDots button.g3")) === 1 && (await conta("#trDots button.g1")) === 1, "ao reabrir, as notas dos slides continuam");

// teclado
await ev("document.activeElement && document.activeElement.blur()");
const key = async (k, code, vk) => { await cmd("Input.dispatchKeyEvent", { type: "rawKeyDown", key: k, code, windowsVirtualKeyCode: vk }); await cmd("Input.dispatchKeyEvent", { type: "keyUp", key: k, code, windowsVirtualKeyCode: vk }); await sleep(80); };
const antes = await ev("document.querySelector('.tr-view .slide.on').id");
await key("ArrowRight", "ArrowRight", 39);
ok((await ev("document.querySelector('.tr-view .slide.on').id")) !== antes, "seta para a direita vai ao próximo slide");
await key("d", "KeyD", 68); ok((await conta("#trPainel .tr-hint span")) > 0, "tecla D mostra a dica");
await key(" ", "Space", 32); ok((await conta("#trPainel .tr-ref")) === 1, "espaço confere a fala");

// celular
await tela(390, 844, true); await cmd("Page.reload"); await sleep(1500);
ok((await ev("document.documentElement.scrollWidth <= window.innerWidth + 1")), "no celular, sem rolagem lateral (largura " + (await ev("document.documentElement.scrollWidth")) + ")");
ok((await ev("document.querySelector('.tr-view').clientWidth > 300")), "no celular, o slide ocupa a largura da tela");
await clica('#trDots [data-ir="' + E.n + '"]'); await clica('#trPainel [data-ac="ver"]');
await shot("t7-celular-falar");
await clica('.tr-tabs [data-tab="perguntas"]'); await clica('#fcPerguntas [data-ac="dica"]');
await ev("window.scrollTo(0,0)"); await shot("t8-celular-perguntas");

ok(erros.length === 0, "nenhum erro de script" + (erros.length ? ": " + erros.join(" | ") : ""));
console.log(falhas ? falhas + " FALHA(S)" : "tudo certo");
ws.close(); p.kill();
