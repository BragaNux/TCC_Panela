# Status — 2026-09-18 (madrugada, sessão autônoma)

## Onde parei
Usuário dormindo; sessão rodando em Fable 5.1 com autorização pra
"resolver o máximo". Estado de `main` (nada pushado — 16 commits à frente
de `origin/main`):
- **Flutter**: 7 das 9 telas do redesenho prontas e validadas no Chrome
  contra a API real (1g, 1b, 1c, 1e, 1f, 1h) **+ RF03 completo** (feature
  `planning/`: PlanScreen, card "Orçamento" na aba Resumo, IA de sugestão
  com aceite em lote, vínculo despesa→envelope na Nova despesa). 41 testes.
  **Início/Saldo (1a) em implementação agora** (agente em background).
- **Backend**: reorganizado por domínio; RF03 (`PlanoEvento`,
  `ItemPlanejado`, `Expense.ItemPlanejadoId`, `api/groups/{id}/plan`, IA
  estruturada com fallback); membros pendentes visíveis em `/members`;
  `/rateio` sem NRE; notificação com `valor`/`grupoNome`. **Em worktree
  agora**: `groupId` em `pendencias` do `me/summary` + divisão automática só
  entre membros ativos (sem migration; validar com curl após merge e
  `docker compose up -d --build api`).
- **TCC**: 2 commits aplicados (`a2b790c` correções/forma; `34ca188`
  redação/coerência com RF03/tempo verbal) + 5 refs novas no `.bib`.
  Compila limpo, 27 páginas, 0 refs indefinidas. Artifacts pro autor:
  "Protocolo Panela" (SUS+Likert+tarefas+TCLE), "Diferenciais Panela"
  (pesquisa competitiva), "Revisão de Banca Panela" (achados + 14 quick
  wins — os de forma/coerência já aplicados; os de **parâmetros de
  pesquisa** da seção 3.8 — n=5, limiar 80%, plano de análise, TCLE —
  ficaram pro autor decidir).

## Última decisão importante
RF03 modelado como "envelopes por item" (aprovado pelo usuário). Acerto
de pendência na tela Início modelado como despesa-transferência
(`POST /api/expenses` com split fixo pro credor) por não existir endpoint
de acerto — decisão do agente, documentada no PROGRESS.md; se o autor
preferir uma entidade `Pagamento`, é trabalho de backend futuro. Nada em
auth foi tocado nesta madrugada.

## Bloqueios
Nenhum. Container `panela-api-dev` reflete `main` até o merge do worktree
de backend pendente (depois: rebuild `api`). Postgres dev tem dados de
teste extras (panelas "Sitio do Leo"/"Segunda panela", plano do
"Churrasco" com 6 envelopes e uma despesa de R$380 vinculada, usuário
`rf03_nonmember_*`) — inofensivos; `docker compose down -v` zera.
`panela_backend/` sem `.gitignore` (`bin/`/`obj/` untracked — nunca
commitar). Host VSCode caiu 2x hoje: agentes retomam via SendMessage.

## Próximo passo sugerido
1. Terminar **Início (1a)** → verificar/commitar → **Novidades (1i)**
   (backend pronto: `valor`/`grupoNome`; convite: `POST
   /api/groups/{id}/invite/accept|decline`) → **tema escuro** (tokens
   `AppColors.dark` existem; falta `ThemeMode` persistido + switch do
   Perfil) → `/checkpoint`.
2. Merge do worktree de backend (groupId/split ativos) + rebuild + curl.
3. Pequenos restos no TCC (só via `tcc-latex`): "mantendo a lógica
   validada" em Resultados; Resumo/Abstract ainda dizem que o planejamento
   prévio "será" implementado (reescrever junto com os resultados finais);
   Figuras 3 (ER) e 4 (fluxo) precisam ganhar as entidades/nó de
   planejamento (são imagens — trabalho do autor).
4. Quando o usuário acordar: decidir os parâmetros de pesquisa da 3.8,
   revisar os 3 artifacts, e autorizar `git push`.

**TCC pausado** continua valendo pra teste de usabilidade e Considerações
Finais (só após migração 100% e teste real). Instrumento já pronto.

## TCC — página atual
27 páginas. Seções com conteúdo real: Resumo/Abstract, Introdução,
Fundamentação (9 subseções; LGPD é a **2.8**), Método (MoSCoW agora com
RF09/RF10/RNF04; stack "adotada"; modelagem cita PlanoEvento/ItemPlanejado;
limitação explícita do estudo), Resultados parciais (nomeia Claude Haiku
4.5; módulo de planejamento como "em integração"). **Única seção vazia:
Considerações Finais.** `.bib` tem `lourencoCarmonaLopes2022`,
`leeBellini2025`, `alenaziSas2023`, `bangorKortumMiller2008`,
`sauroLewis2016` (todas verificadas). MiKTeX ok; `latexmk -pdf
-interaction=nonstopmode -halt-on-error main.tex`.

## Mobile — telas migradas para Flutter
1. ✅ Design system · 2. ✅ RootShell + AppTabBar · 3. ✅ Login (1g)
4. ✅ Panela aberta (1b) — com card Orçamento e IA real
5. ✅ Nova despesa (1c) — com vínculo a envelope
6. ✅ Amigos (1e) · 7. ✅ Perfil (1f) · 8. ✅ Nova panela (1h)
9. ✅ Planejamento (RF03, sem frame no handoff — derivado dos tokens)
10. 🔄 Início/Saldo (1a) — em andamento
11. ⬜ Novidades (1i) · 12. ⬜ Tema escuro (switch do Perfil é inerte)
