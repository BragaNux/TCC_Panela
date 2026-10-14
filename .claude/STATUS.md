# Status: 2026-10-14 (login novo + notificações push no ar)

## Onde parei
Pedido do autor: "melhorar todas as páginas, animações, nível UI/UX sênior,
máximo de usabilidade", começando pelo login. Feito e validado no emulador
(Pixel 10 Pro, claro e escuro), detalhes em
`panela-app/panela_flutter/PROGRESS.md` ("Login redesenhado (versão final)" e
"Camada de acabamento"):
1. **Login refeito** (`efcdefd`): herói `ink` com a marca uma vez só, título,
   anéis discretos no fundo (sem nenhum dado inventado, sem Pix), folha
   `paper` ancorada embaixo com o segmentado Entrar | Criar conta. Cadastro
   pede só nome, e-mail e senha. **Corrigido um bug grave da versão do
   agente**: com o teclado aberto os campos eram recriados e o foco caía (no
   celular o teclado abria e fechava sozinho). Tem teste de regressão.
2. **Camada de acabamento** (`d1d8407`, `4f8dfe3`, `8ab2d21`, `ef0bace`):
   vibração (`AppHaptics`), mensagens de rodapé com ícone por tom
   (`AppSnackBar`), aba ativa que desliza, sinal de menos tipográfico, saldo
   do Início que conta ao chegar, botões de header unificados
   (`InkIconButton`), aba Panelas com cartões ricos (abertas/encerradas),
   segmentado certo no escuro, Perfil sem chave Pix com botão "Cadastrar".
3. **"Lembrar"/"Cobrar"/pedir chave Pix eram de mentira** (só diziam "foi
   lembrado(a)"). Agora copiam uma mensagem pronta pra colar no chat.
4. Capturas finais do login em
   `imagens/testes_realizados_pela_ia/login_redesign/` (`71ed06a`); as das
   versões recusadas ficaram em `descartadas/`.

Antes disso, no mesmo dia: leitura de cupom por IA na Nova despesa
(`70f6a2b`), IA de sugestões respeitando o orçamento, agente
`tcc-apresentacao` + roteiro em `apresentacao/`.

230 testes, `flutter analyze` limpo. **`main` está 10 commits à frente de
`origin/main`, nada pushado** (push só quando o usuário pedir).

## Última decisão importante
Login final = handoff 1g sem dado de exemplo: o autor recusou a marca-d'água
("dois ícones iguais") e o cartão "Marina vai te pagar, via Pix" ("por que
aparece Pix se nem loguei?"). Chave Pix só no Perfil.

## Bloqueios
Nenhum técnico. A API local aponta para o banco **`panela_teste`** (cenário
do teste de usabilidade; nada foi alterado nele nesta passada). Chave da
Anthropic em `panela-app/.env` (fora do git) vence rápido: renovar a linha e
rodar `docker compose -f panela-app/docker-compose.dev.yml up -d`.
Emulador: o Gboard às vezes fica flutuante (sem `viewInsets`).

## Próximo passo sugerido
1. **Teste de usabilidade com pessoas reais** (n≥5, Protocolo Panela, 8
   tarefas): o principal que falta pros Resultados. Depende do item 2.
2. **Servidor + APK** (decisão do usuário): VPS + subdomínio + compose de
   produção, ou APK apontando pro IP do PC na mesma Wi-Fi. Domínio Hostinger
   vence 30/11; entrega 20/11; apresentações a partir de 25/11.
3. TCC (via `tcc-latex`): decisões do autor (LGPD art. 33, citação pra n≥5,
   Codd, entradas ABNT sem uso), Figuras 3/4, registrar login novo + push no
   texto, Resultados e Considerações Finais depois do teste.
4. Prints de `imagens/telas/` desatualizados (login, Panelas, push): refazer
   antes de virarem figuras do TCC.
5. Alerta de orçamento ("a carne passou 20% do envelope"), opcional.
6. Antes da entrega: rotacionar chaves (Anthropic, Firebase, JWT_SECRET);
   descartar o `git stash` do selo recusado.

## TCC: página atual
28 páginas, compila limpo. Única seção vazia: **Considerações Finais**.

## Mobile: telas migradas para Flutter
Todas as 9 telas do redesenho + Planejamento (RF03) + leitura de cupom +
tema escuro + identidade, validadas no emulador Android.
