# Plano: novo login do Panela (feito em 2026-10-14)

Pedido do autor (2026-10-13): "pesquisa padrões de login, me surpreenda". Ele
**recusou**: marca-d'água repetindo o logo ("dois ícones iguais"), cartão de
exemplo com nome/valor/Pix ("por que aparece Pix se nem loguei?"), anéis soltos
no canto ("sem propósito") e o selo com o logo no anel e o nome no arco
("estranho"; código guardado em `git stash` "login: versão do selo"). Ele
**gostou** da estrutura atual (herói `ink` + folha `paper` + segmentado), só
não da decoração.

Regra que vale pra tudo: decoração precisa **explicar o app**, sem dado
inventado (nome, valor, Pix) e com o logo **uma vez só**.

## Pesquisa (resumo)
- Apps bons (Spotify, Revolut, Nubank, bancos) abrem numa **tela de
  boas-vindas** com um momento de marca e só **dois botões no rodapé**, ao
  alcance do polegar: ação principal + "Já tenho conta". O formulário vem
  **depois** (divulgação progressiva), muitas vezes numa **folha que sobe**
  (bottom sheet, tendência 2026).
- Fintech: e-mail na frente, login social é raro (Lazyweb, 7 de 47 apps).
- Login enxuto, hierarquia clara, microinterações com função.

## Conceito: "a conta que se divide"
### Tela 1: boas-vindas (fundo `ink`, tela inteira)
- Topo esquerdo: logo pequeno + "Panela" (o `_Brand` atual). Único logo.
- Centro: **ilustração animada**: um **cupom/conta de papel** (cor
  `AppColors.light.surface` nos dois temas, cantos de cima 14, base serrilhada)
  com linhas abstratas (barras, sem números, sem nomes) e a linha "TOTAL" com
  uma barra forte. Uma **tesoura** (`LucideIcons.scissors`) desce e corta o
  cupom em **3 tiras**; as tiras se afastam e giram um pouco (−5°, 0°, +5°) e
  embaixo de cada uma surge um **avatar abstrato** (círculo nos verdes do
  `share` escuro `#4ec294/#3ea67c/#318a66` com o ícone `user` em `ink`). A
  barra do TOTAL é cortada junto: o total vira partes.
- Título (esquerda, 32/700 `textOnInk`): **"Divida a conta, não a amizade."**
  Frase (15, `#a8ab9f`): "Lance os gastos da turma e veja na hora quem deve
  quanto pra quem." (sem citar Pix).
- Rodapé: `AppButton` primário **"Criar conta"** (54) e, embaixo, **"Já tenho
  conta"** (variante nova `ghostOnInk`: fundo transparente, borda `textOnInk`
  ~25%, texto `textOnInk`).

### Tela 2: folha do formulário (por cima da tela 1)
- Fundo escurece (preto ~45%); a folha `paper` (cantos 32, arco `inkEdge` no
  escuro) sobe com `AppMotion.emphasized`. Alça de arrastar, título "Entrar" /
  "Criar conta" (22/700) + frase curta, botão fechar (x), arrastar pra baixo
  fecha, BACK fecha.
- Campos iguais aos de hoje (nome só no cadastro, e-mail sem corretor, senha
  com olho, regra "Pelo menos 6 caracteres", erro do servidor, balanço +
  vibração ao recusar). Rodapé da folha: "Não tem conta? Criar conta" /
  "Já tem conta? Entrar".

### Animação da ilustração (uma vez, ~2,2 s, nada bloqueia o toque)
| fase | tempo | o quê |
|---|---|---|
| entra | 0 a 0,20 | cupom sobe 20 px e aparece |
| corta | 0,22 a 0,52 | duas linhas tracejadas descem (esq. depois dir.), tesoura na ponta |
| separa | 0,54 a 0,78 | tiras se afastam (±18 px) e giram (±5°), `emphasized` |
| turma | 0,70 a 1,0 | 3 avatares aparecem em sequência (escala 0,6 a 1, sem quique) |
Reduzir movimento: nasce no estado final. Sem loop (trava `pumpAndSettle`).

## Implementação (lições já aprendidas, não repetir)
1. Desenhar o cupom num `CustomPainter` só: pra cada tira, `save`, transformar,
   `clipRect` da coluna, desenhar o cupom inteiro, `restore`. Sombra borrada
   por tira. Ícones (tesoura, user) via `TextPainter` com a fonte do ícone.
   Ilustração num `Expanded` + `FittedBox(scaleDown)` (encolhe em tela baixa).
2. A folha é um `Stack` dentro da própria tela (não `showModalBottomSheet`:
   rota modal ficaria por cima do `RootShell` depois do login). Folha
   **sempre montada** (`Visibility(maintainState: true)`), pra controllers e
   foco não se perderem. `Scaffold(resizeToAvoidBottomInset: false)` e a folha
   com `Padding(bottom: viewInsets.bottom)` + `ConstrainedBox(maxHeight)` +
   `SingleChildScrollView`; a tela 1 fica parada atrás.
3. **Nunca** tirar/pôr irmãos antes dos campos na mesma `Column` (bug do foco
   que fechava o teclado; teste de regressão em `auth_flow_test.dart`).
4. Nada de `SliverFillRemaining`/`IntrinsicHeight` com `AnimatedSize` (mede
   pelos intrínsecos e estoura no meio da animação); `RevealSize` existe pra
   isso.
5. Chaves públicas pros testes: `LoginScreen.registerCtaKey`,
   `loginCtaKey`, `submitKey`, `switchModeKey`, `closeSheetKey`. Reescrever
   `test/auth_flow_test.dart`: abrir a folha antes de digitar; manter todos os
   casos (erro do servidor, troca de modo limpa erro, validação inline, Enter
   envia, sem "Esqueci a senha", sem Pix, logo uma vez, foco sobrevive ao
   teclado, botão alcançável com teclado).
6. Validar no emulador (claro, escuro, teclado aberto nos dois modos, erro,
   frames da animação) e trocar as capturas em
   `imagens/testes_realizados_pela_ia/login_redesign/`.
