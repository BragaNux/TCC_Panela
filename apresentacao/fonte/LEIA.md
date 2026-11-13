# Fonte da apresentação

`slides.html`, `ROTEIRO.md`, `PARA_O_CLAUDE_CONVERSA.md` e os PDFs são gerados daqui.
Mude sempre aqui e gere de novo; não edite os arquivos gerados à mão.

- `deck.src.html`: os slides (HTML, CSS e a navegação por passador/mouse).
- `docs.cjs`: a fala de cada slide (FALAS) e as 10 perguntas (PERGUNTAS).
- `build.cjs`: embute fontes e imagens e grava `../slides.html`.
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
