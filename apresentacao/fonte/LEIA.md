# Fonte da apresentação

`slides.html`, `ROTEIRO.md`, `PARA_O_CLAUDE_CONVERSA.md` e os PDFs são gerados daqui.
Mude sempre aqui e gere de novo; não edite os arquivos gerados à mão.

- `deck.src.html`: os slides (HTML, CSS e a navegação por passador/mouse).
- `falas.cjs`: a fala e o tempo de cada slide (FALAS), as frases curtas dos extras e as 10 perguntas. Fonte única do roteiro e do cronômetro.
- `docs.cjs`: gera `ROTEIRO.md`, `PARA_O_CLAUDE_CONVERSA.md` e o roteiro impresso a partir de `falas.cjs`.
- `build.cjs`: embute fontes, imagens e o plano de tempos do cronômetro e grava `../slides.html`.
- `nav-test.mjs`: testa a navegação no Chrome (passador, cliques, F5, último slide).
- `kit.cjs`: monta `Kit_Defesa_Panela/` e `Kit_Defesa_Panela.zip` na Área de Trabalho (apresentação, PDFs, TCC e imagens).

```bash
node apresentacao/fonte/build.cjs
node apresentacao/fonte/docs.cjs
node apresentacao/fonte/nav-test.mjs
# PDFs (Chrome headless):
chrome --headless=new --no-pdf-header-footer --virtual-time-budget=4000 --print-to-pdf=apresentacao/slides.pdf apresentacao/slides.html
chrome --headless=new --no-pdf-header-footer --print-to-pdf=apresentacao/ROTEIRO.pdf apresentacao/fonte/roteiro-print.html
```

As imagens vêm de `TCC_Final/Imagens/app/` e o logo de `panela-app/panela_flutter/assets/images/`.
As fontes (Archivo e Space Grotesk, Google Fonts, licença OFL) estão em `fonts/`.
