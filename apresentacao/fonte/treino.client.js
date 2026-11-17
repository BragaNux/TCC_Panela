// Treinador de memória da defesa. Os dados vêm de window.T (gerado por treino.cjs a partir de falas.cjs).
// Ideia: tentar lembrar antes de conferir. Mostra o slide, a pessoa fala, pede dica ou confere, e marca como foi.
(function () {
  var T = window.T;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return [].slice.call((r || document).querySelectorAll(s)); };
  var esc = function (x) { return String(x).replace(/&/g, "&amp;").replace(/</g, "&lt;"); };
  var md = function (x) { return esc(x).replace(/\*\*(.+?)\*\*/g, "<b>$1</b>").replace(/_(.+?)_/g, "<i>$1</i>").replace(/\n/g, "<br>"); };
  var mmss = function (s) { s = Math.max(0, Math.round(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); };

  // ---- estado: fica só neste aparelho; o treino funciona mesmo se o navegador não guardar ----
  var CHAVE = "panelaTreino2";
  var S = { aba: "falar", slide: 1, falar: {}, ordem: {}, numeros: {}, perguntas: {}, plano: {}, fracas: {}, grupo: "anunciada" };
  try {
    var sv = JSON.parse(localStorage.getItem(CHAVE) || "null");
    if (sv && typeof sv === "object") Object.keys(S).forEach(function (k) { if (sv[k] !== undefined && typeof sv[k] === typeof S[k]) S[k] = sv[k]; });
  } catch (e) {}
  function salva() { try { localStorage.setItem(CHAVE, JSON.stringify(S)); } catch (e) {} }
  if (!(S.slide >= 1 && S.slide <= T.falas.length)) S.slide = 1;
  function verdes(obj, ids) { return ids.filter(function (id) { return (obj[id] || 0) >= 3; }).length; }

  // ---- slides (os mesmos da apresentação, reduzidos para caber) ----
  var ICONE = { OK: '<svg class="i" viewBox="0 0 24 24"><path d="M20 6 9 17l-5-5"/></svg>', XX: '<svg class="i" viewBox="0 0 24 24"><path d="M18 6 6 18"/><path d="m6 6 12 12"/></svg>' };
  $$(".sim,.nao,.res i").forEach(function (e) { var k = e.textContent.trim(); if (ICONE[k]) e.innerHTML = ICONE[k]; });
  var stage = $("#stage"), view = $(".tr-view"), slides = $$(".slide", stage);
  slides.forEach(function (x, k) { var n = $(".ft .n", x); if (n) n.textContent = k + 1; });
  function fit() { if (view.clientWidth) stage.style.transform = "scale(" + (view.clientWidth / 1600) + ")"; }
  window.addEventListener("resize", fit);
  var demo = document.getElementById("s-demo"), passo = 0;
  function passoDemo(p) {
    passo = Math.max(0, Math.min(5, p));
    if (!demo) return;
    $$("[data-shot]", demo).forEach(function (e) { e.classList.toggle("on", +e.dataset.shot === passo); });
    $$(".passos li", demo).forEach(function (e, k) { e.classList.toggle("on", k === passo); e.classList.toggle("feito", k < passo); });
    $("#trPasso").textContent = "passo " + (passo + 1) + " de 6";
  }

  // ---- cabeçalho: quanto falta e quanto já está no verde ----
  var IDS_FALAR = T.falas.map(function (f) { return f.n; });
  function cabecalho() {
    var hoje = new Date(), d0 = new Date(hoje.getFullYear(), hoje.getMonth(), hoje.getDate()), dd = new Date(2026, 10, 19);
    var dias = Math.round((dd - d0) / 864e5);
    var quando = dias > 1 ? "Faltam " + dias + " dias" : dias === 1 ? "A defesa é amanhã" : dias === 0 ? "A defesa é hoje, às 21:00" : "";
    $("#trFalta").textContent = (quando ? quando + " · " : "") + verdes(S.falar, IDS_FALAR) + " de " + T.falas.length + " slides no verde";
  }

  // ---- aba Falar ----
  var fase = 0, t0 = Date.now(), levou = 0, aviso = "";
  var NOTA = ["", "travei", "quase", "falei bem"];
  function irSlide(n) { S.slide = n; fase = 0; t0 = Date.now(); aviso = ""; salva(); rFalar(); }
  function proximo(d) {
    var N = T.falas.length, n = S.slide;
    for (var k = 0; k < N; k++) {
      n = ((n - 1 + d + N) % N) + 1;
      if (!S.fracas.falar || (S.falar[n] || 0) < 3) { irSlide(n); return; }
    }
    aviso = "Todos os slides estão marcados como Falei bem. Desmarque o filtro para rever tudo.";
    rFalar();
  }
  function rFalar() {
    var f = T.falas[S.slide - 1], g = S.falar[f.n] || 0, h = "";
    slides.forEach(function (x, k) { x.classList.toggle("on", k === S.slide - 1); });
    passoDemo(0); fit();
    $("#trDemo").classList.toggle("on", !!f.demo);
    $("#trDots").innerHTML = T.falas.map(function (x) {
      var q = S.falar[x.n] || 0;
      return '<button type="button" data-ir="' + x.n + '" class="' + (x.extra ? "x " : "") + (x.apoio ? "ap " : "") + (q ? "g" + q + " " : "") + (x.n === f.n ? "at" : "") + '" title="' + esc(x.titulo) + '" aria-label="Slide ' + x.n + ": " + esc(x.titulo) + '">' + x.n + "</button>";
    }).join("");
    h += '<div class="tr-meta"><span>Slide ' + f.n + " de " + T.falas.length + "</span><span>plano " + mmss(f.t) + (g ? " · última vez: " + NOTA[g] : "") + "</span></div>";
    h += '<div class="tr-tit">' + (f.extra ? '<span class="tr-tag">extra ' + esc(f.kick) + "</span>" : "") + (f.apoio ? '<span class="tr-tag an">apoio ' + esc(f.kick) + "</span>" : "") + esc(f.titulo) + "</div>";
    if (fase === 0 && f.apoio) h += '<p class="tr-inst">Slide de apoio, depois da conclusão. A banca pergunta: <b>' + esc(f.pergunta) + "</b> Responda em voz alta com o slide na tela. Só depois confira.</p>";
    else if (fase === 0) h += '<p class="tr-inst">Olhe só o slide e <b>fale em voz alta</b>' + (f.demo ? ", passando pelos 6 passos" : "") + ". Só depois confira." + (f.extra ? " Treine também a frase curta." : "") + "</p>";
    if (fase >= 1) h += '<div class="tr-hint">' + f.cola.map(function (c, k) { return "<span><i>" + (k + 1) + "</i>" + esc(c) + "</span>"; }).join("") + "</div>";
    if (fase >= 2) {
      h += '<div class="tr-ref"><ul>' + f.fala.map(function (l) { return "<li>" + md(l) + "</li>"; }).join("") + "</ul>";
      h += '<div class="tr-ponte">Ponte: ' + esc(f.ponte) + "</div>";
      if (f.extra) h += '<div class="tr-curta"><b>Frase curta, quando o cronômetro mostrar CURTA</b>' + esc(f.curta) + "</div>";
      h += '<div class="tr-tempo">Você levou ' + mmss(levou) + " até conferir. O plano deste slide é " + mmss(f.t) + ".</div></div>";
    }
    if (fase < 2) h += '<div class="tr-btns">' + (fase < 1 ? '<button type="button" class="tr-b" data-ac="dica">Dica: as batidas</button>' : "") + '<button type="button" class="tr-b p" data-ac="ver">Ver a fala</button></div>';
    else h += '<div class="tr-btns"><button type="button" class="tr-b r" data-ac="g1">Travei</button><button type="button" class="tr-b a" data-ac="g2">Quase</button><button type="button" class="tr-b g" data-ac="g3">Falei bem</button></div>';
    if (aviso) h += '<div class="tr-aviso">' + esc(aviso) + "</div>";
    $("#trPainel").innerHTML = h;
    $("#trFracas").checked = !!S.fracas.falar;
    cabecalho();
  }
  function acaoFalar(a) {
    if (a === "dica") { if (fase < 1) { fase = 1; rFalar(); } }
    else if (a === "ver") { if (fase < 2) { levou = (Date.now() - t0) / 1000; fase = 2; rFalar(); } }
    else if (a === "g1" || a === "g2" || a === "g3") { if (fase >= 2) { S.falar[S.slide] = +a.charAt(1); salva(); proximo(1); } }
    else if (a === "ant") proximo(-1);
    else if (a === "prox") proximo(1);
    else if (a === "p-") passoDemo(passo - 1);
    else if (a === "p+") passoDemo(passo + 1);
  }
  $("#tab-falar").addEventListener("click", function (e) {
    var b = e.target.closest("[data-ac],[data-ir]"); if (!b) return;
    if (b.dataset.ir) irSlide(+b.dataset.ir); else acaoFalar(b.dataset.ac);
  });
  $("#trFracas").addEventListener("change", function () { S.fracas.falar = this.checked; aviso = ""; salva(); rFalar(); });

  // ---- cartões (Ordem, Números, Perguntas) ----
  function Cartoes(cfg) {
    var el = $(cfg.alvo), pos = 0, fs = 0;
    var ids = cfg.itens.map(function (x) { return x.id; });
    function lista() {
      return cfg.itens.filter(function (x) {
        if (cfg.grupos && S.grupo !== "todas" && x.grupo !== S.grupo) return false;
        if (S.fracas[cfg.id] && (S[cfg.id][x.id] || 0) >= 3) return false;
        return true;
      });
    }
    function render() {
      var L = lista(), h = "";
      if (cfg.grupos) {
        h += '<div class="tr-filtros">' + cfg.grupos.map(function (g) {
          var n = cfg.itens.filter(function (x) { return g.id === "todas" || x.grupo === g.id; }).length;
          return '<button type="button" data-grupo="' + g.id + '" class="' + (S.grupo === g.id ? "on" : "") + '">' + esc(g.nome) + " (" + n + ")</button>";
        }).join("") + "</div>";
      }
      if (!L.length) {
        h += '<div class="tr-card tr-vazio">' + (S.fracas[cfg.id] ? "Você acertou todos os cartões daqui. Desmarque o filtro para rever." : "Sem cartões neste grupo.") + "</div>";
      } else {
        if (pos >= L.length) pos = 0;
        var x = L[pos];
        h += '<div class="tr-prog"><span>Cartão ' + (pos + 1) + " de " + L.length + "</span><span>" + verdes(S[cfg.id], ids) + " de " + cfg.itens.length + " no verde</span></div>";
        h += '<div class="tr-card">' + (x.tag ? '<span class="tr-tag ' + (x.tagCls || "") + '">' + esc(x.tag) + "</span>" : "") + '<div class="tr-q">' + md(x.q) + "</div>";
        if (fs === 0) h += '<p class="tr-inst">' + esc(cfg.instrucao) + "</p>";
        if (fs >= 1 && x.chave) h += '<div class="tr-hint">' + x.chave.map(function (c, k) { return "<span><i>" + (k + 1) + "</i>" + esc(c) + "</span>"; }).join("") + "</div>";
        if (fs >= 2) h += '<div class="tr-a">' + md(x.r) + "</div>";
        if (fs < 2) h += '<div class="tr-btns">' + (fs < 1 && x.chave ? '<button type="button" class="tr-b" data-ac="dica">' + esc(cfg.rotuloDica || "Dica") + "</button>" : "") + '<button type="button" class="tr-b p" data-ac="ver">Ver a resposta</button></div>';
        else h += '<div class="tr-btns"><button type="button" class="tr-b r" data-ac="g1">Errei</button>' + (cfg.quase ? '<button type="button" class="tr-b a" data-ac="g2">Quase</button>' : "") + '<button type="button" class="tr-b g" data-ac="g3">Acertei</button></div>';
        h += "</div>";
      }
      h += '<div class="tr-nav"><button type="button" class="tr-b s" data-ac="ant">Anterior</button><button type="button" class="tr-b s" data-ac="prox">Próximo</button><label class="tr-chk"><input type="checkbox" data-ac="fracas"' + (S.fracas[cfg.id] ? " checked" : "") + "> só os que ainda erro</label></div>";
      el.innerHTML = h; cabecalho();
    }
    function anda(d) { var L = lista(); if (L.length) pos = (pos + d + L.length) % L.length; fs = 0; render(); }
    function acao(a, marcado) {
      var L = lista(), x = L[pos];
      if (a === "dica") { if (fs < 1) { fs = 1; render(); } }
      else if (a === "ver") { if (fs < 2) { fs = 2; render(); } }
      else if (a === "ant") anda(-1);
      else if (a === "prox") anda(1);
      else if (a === "fracas") { S.fracas[cfg.id] = !!marcado; pos = 0; fs = 0; salva(); render(); }
      else if (x && fs >= 2 && (a === "g1" || a === "g2" || a === "g3")) {
        var nota = +a.charAt(1);
        S[cfg.id][x.id] = nota; salva(); fs = 0;
        // com o filtro ligado, um acerto tira o cartão da lista: a posição já aponta para o seguinte
        if (S.fracas[cfg.id] && nota >= 3) render(); else anda(1);
      }
    }
    el.addEventListener("click", function (e) {
      var b = e.target.closest("[data-ac],[data-grupo]"); if (!b) return;
      if (b.dataset.grupo) { S.grupo = b.dataset.grupo; pos = 0; fs = 0; salva(); render(); return; }
      acao(b.dataset.ac, b.checked);
    });
    return { render: render, acao: acao };
  }

  var N = T.falas.length;
  var ORDEM = T.falas.slice(0, N - 1).map(function (f, k) {
    var p = T.falas[k + 1];
    return { id: "o" + f.n, q: "Você acabou de falar o slide " + f.n + ", **" + f.titulo + "**. Qual é a ponte, e qual slide vem depois?",
      r: "**Ponte:** " + f.ponte + "\n**Depois vem:** " + p.n + ". " + p.titulo + (p.extra ? " (extra " + p.kick + ")" : ""), chave: [f.pc] };
  });
  var NUMS = T.numeros.map(function (x, k) { return { id: "n" + k, q: x.q, r: x.r }; });
  var ROT = { anunciada: "anunciada pelo professor", aprofundamento: "se ele aprofundar" };
  var PERG = T.perguntas.map(function (x, k) { return { id: "p" + k, q: x.q, r: x.r, chave: x.chave, grupo: x.grupo, tag: ROT[x.grupo] || "", tagCls: x.grupo === "anunciada" ? "an" : "ap" }; });
  var COMP = {
    ordem: Cartoes({ id: "ordem", alvo: "#fcOrdem", itens: ORDEM, instrucao: "Diga a ponte em voz alta e o nome do próximo slide. Depois confira.", rotuloDica: "Dica: a ponte em poucas palavras" }),
    numeros: Cartoes({ id: "numeros", alvo: "#fcNumeros", itens: NUMS, instrucao: "Responda em voz alta, com o número exato. Depois confira." }),
    perguntas: Cartoes({ id: "perguntas", alvo: "#fcPerguntas", itens: PERG, quase: true, instrucao: "Responda em voz alta, como se fosse para a banca. Depois confira as âncoras.", rotuloDica: "Dica: as âncoras",
      grupos: [{ id: "anunciada", nome: "Anunciadas" }, { id: "aprofundamento", nome: "Aprofundamentos" }, { id: "provavel", nome: "Prováveis" }, { id: "todas", nome: "Todas" }] }),
  };

  // ---- aba Plano ----
  function rPlano() {
    var h = "";
    h += '<div class="tr-card"><h3>Como está o treino</h3><div class="tr-resumo"><div><b>' + verdes(S.falar, IDS_FALAR) + "/" + T.falas.length + "</b><span>slides em Falei bem</span></div><div><b>" + verdes(S.numeros, NUMS.map(function (x) { return x.id; })) + "/" + NUMS.length + "</b><span>números certos</span></div><div><b>" + verdes(S.perguntas, PERG.map(function (x) { return x.id; })) + "/" + PERG.length + "</b><span>perguntas certas</span></div></div></div>";
    h += '<div class="tr-card"><h3>Como decorar</h3><ol>' + T.como.map(function (x) { return "<li>" + md(x) + "</li>"; }).join("") + "</ol></div>";
    h += '<div class="tr-card"><h3>Plano até a defesa</h3>';
    T.plano.forEach(function (d, i) {
      h += "<h4>" + esc(d.dia) + "</h4>";
      d.itens.forEach(function (t, j) { var k = i + "." + j, ok = !!S.plano[k]; h += '<label class="' + (ok ? "ok" : "") + '"><input type="checkbox" data-plano="' + k + '"' + (ok ? " checked" : "") + "><span>" + esc(t) + "</span></label>"; });
    });
    h += "</div>";
    h += '<div class="tr-card"><h3>Simulado</h3><p>Abra o <a href="' + esc(T.slides) + '">slides.html</a>, aperte F11 e use o passador. O cronômetro começa quando você sai da capa e recomeça do zero a cada novo ensaio. A apresentação vai de ' + esc(T.curto) + " (frases curtas nos extras) a " + esc(T.total) + " (tudo completo).</p></div>";
    h += '<div class="tr-card"><h3>Recomeçar</h3><p>Apaga as marcações deste aparelho: slides, números, perguntas e plano.</p><div class="tr-btns"><button type="button" class="tr-b s" data-ac="zerar">Zerar o progresso</button></div></div>';
    $("#trPlano").innerHTML = h; cabecalho();
  }
  $("#trPlano").addEventListener("change", function (e) { var k = e.target.dataset.plano; if (!k) return; S.plano[k] = e.target.checked; salva(); rPlano(); });
  $("#trPlano").addEventListener("click", function (e) {
    var b = e.target.closest('[data-ac="zerar"]'); if (!b) return;
    if (!window.confirm("Apagar todas as marcações do treino neste aparelho?")) return;
    S.falar = {}; S.ordem = {}; S.numeros = {}; S.perguntas = {}; S.plano = {}; S.fracas = {}; S.slide = 1; salva(); rPlano();
  });

  // ---- abas e teclado ----
  function abre(a) {
    if (!document.getElementById("tab-" + a)) a = "falar";
    S.aba = a; salva();
    $$(".tr-tabs button").forEach(function (b) { b.classList.toggle("on", b.dataset.tab === a); b.setAttribute("aria-selected", b.dataset.tab === a ? "true" : "false"); });
    $$(".tr-pane").forEach(function (p) { p.classList.toggle("on", p.id === "tab-" + a); });
    if (a === "falar") { fase = 0; t0 = Date.now(); rFalar(); } else if (a === "plano") rPlano(); else COMP[a].render();
  }
  $(".tr-tabs").addEventListener("click", function (e) { var b = e.target.closest("[data-tab]"); if (b) { abre(b.dataset.tab); window.scrollTo(0, 0); } });
  document.addEventListener("keydown", function (e) {
    if (e.ctrlKey || e.metaKey || e.altKey) return;
    var t = e.target.tagName; if (t === "BUTTON" || t === "INPUT" || t === "A" || t === "TEXTAREA") return;
    var k = e.key, a = null;
    if (k === " " || k === "Enter") a = "ver"; else if (k === "d" || k === "D") a = "dica"; else if (k === "ArrowRight") a = "prox"; else if (k === "ArrowLeft") a = "ant"; else if (k === "1" || k === "2" || k === "3") a = "g" + k;
    if (!a) return;
    e.preventDefault();
    if (S.aba === "falar") acaoFalar(a); else if (COMP[S.aba]) COMP[S.aba].acao(a);
  });

  abre(S.aba);
  window.__treino = { estado: S, abre: abre };
})();
