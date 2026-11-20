# Fonte da apresentação

`slides.html`, `treino.html`, `ROTEIRO.md`, `PARA_O_CLAUDE_CONVERSA.md` e os PDFs são gerados daqui.
Mude sempre aqui e gere de novo; não edite os arquivos gerados à mão.

```bash
node apresentacao/fonte/tudo.cjs            # gera tudo, roda os testes e monta o kit em entregas/
node apresentacao/fonte/tudo.cjs --sem-kit  # o mesmo, sem montar o kit
```

## Arquivos
- `falas.cjs`: **fonte única** da fala, do tempo e das batidas de cada slide (FALAS), das frases curtas dos extras, das perguntas (PERGUNTAS, com as anunciadas pelo professor, e SEGUIMENTOS), dos cartões de números, do método de decorar e do plano de estudo.
- `deck.src.html`: os slides (HTML, CSS, a navegação por passador ou mouse e o cronômetro). A ordem dos `<section class="slide">` tem de ser a ordem de FALAS; `build.cjs` confere a contagem.
- `build.cjs`: embute fontes, imagens e o plano de tempos do cronômetro e grava `../slides.html`.
- `docs.cjs`: gera `../ROTEIRO.md`, `../PARA_O_CLAUDE_CONVERSA.md`, `roteiro-print.html` (vira `../ROTEIRO.pdf`) e `cola-print.html` (vira `../COLA.pdf`, a cola de mão).
- `treino.cjs`, `treino.css`, `treino.client.js`: o treinador de memória, `../treino.html`. Reaproveita os slides já montados.
- `nav-test.mjs`: testa os slides no Chrome (passador, cliques, F5, demo, cronômetro, último slide).
- `treino-test.mjs`: testa o treinador (abas, dica, conferir, notas, filtros, celular). Com um diretório como argumento, grava capturas de tela.
- `kit.cjs`: monta `Kit_Defesa_Panela/` e `Kit_Defesa_Panela.zip` em `TCC_Panela/entregas/` (fora do git).
- `tudo.cjs`: roda tudo acima na ordem certa.

## Slides extra
Os slides de número com ponto (04.1, 06.1 etc.) têm `data-extra` no HTML e `extra: true` em `falas.cjs`, com uma
frase `curta`. O cronômetro mostra COMPLETO ou CURTA conforme o horário-limite de cada um (início planejado mais 30 s).

As imagens vêm de `TCC_Final/Imagens/app/` e o logo de `panela-app/panela_flutter/assets/images/`.
As fontes (Archivo e Space Grotesk, Google Fonts, licença OFL) estão em `fonts/`.
