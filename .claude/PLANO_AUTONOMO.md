# Plano autônomo — 2026-10-13 (madrugada, usuário dormindo até ~13h)

Autonomia total dada pelo usuário: decidir, executar, commitar localmente.
**Nunca dar push** (só quando ele acordar). Decisões de produto que não
estejam em documento → listar na seção "Para o usuário decidir", não inventar.
Retomada agendada (CronCreate one-shot) para 09:21, após o reset da janela de uso.
Ao retomar: ler este arquivo, continuar do primeiro item não marcado.

Ambiente: emulador `emulator-5554` (Pixel 10 Pro, Android 17/API 37) ligado;
Docker Desktop aberto; API em localhost:8080 (no emulador: 10.0.2.2:8080).
Cenário do teste: `node scripts/teste-usabilidade.mjs reset` (em panela-app/),
conta `participante@panela.test` / `teste123`. `voltar` religa o banco dev.

## Etapas (marcar [x] ao concluir, com o commit)
- [x] 1. Identidade do app no Flutter: nome "Panela", ícone (de
      `panela_mobile/assets/icons/icon.png` + `adaptive-icon.png`), splash nativo
      (`assets/splash/splashscreen_logo.png`, fundo branco no Expo — avaliar
      fundo `paper`/`ink` coerente com o redesign), animação de abertura se o
      Expo tinha (`PanelaLoader`?). Validar no emulador.
- [x] 2. Teste piloto com agente no emulador: 8 tarefas do Protocolo Panela,
      sem conhecimento prévio; capturas em `imagens/testes_realizados_pela_ia/piloto/`;
      relatório `imagens/testes_realizados_pela_ia/RELATORIO_PILOTO.md`.
      NÃO é participante do TCC — só melhoria interna.
- [x] 3. Avaliação heurística (10 heurísticas de Nielsen) a partir das capturas
      + código; relatório `imagens/testes_realizados_pela_ia/AVALIACAO_HEURISTICA.md`.
- [x] 4. Correções simples (bug/confusão claros) dos itens 2–3; mudanças de
      produto vão pra "Para o usuário decidir".
- [x] 5. Prints finais no emulador (claro e escuro) em `imagens/telas/{claro,escuro}/`,
      via `adb exec-out screencap -p`, cenário do teste resetado.
- [x] 6. `STATUS.md` atualizado + resumo final pro usuário.

## Para o usuário decidir
(preencher durante a execução)

## Log
- 05:53 plano criado; emulador e Docker confirmados.
- ~06:10 etapa 1 concluída (39acc22 branding, f5ea75c status bar clara).
- ~06:35 etapa 2 concluída: 7/8 tarefas; RF07 (resumo IA) não existe na UI. Relatório em imagens/testes_realizados_pela_ia/RELATORIO_PILOTO.md.
  Correções divididas: agente A (groups/planning/expenses + money_input_formatter), agente B (core nav/auth/friends/profile/notifications). Heurística em paralelo (só leitura).
- ~06:45 etapa 3 concluída (95de061). Próximo após lotes A/B: lote C com HE01 (excluir despesa), HE02 ("Já paguei"), HE03 (validar Pix), HE11, HE14 (varredura de verde), HE10, HE04, HE05/06, HE12.
- 06:57 lotes A (8653226) e B (20d5ec1) commitados, 161 testes. Lote C + validação visual no emulador em andamento (agente único no app).
- 09:21 retomada agendada: lote C tinha parado no limite de uso (itens 1–2 parciais no disco); mesmo agente retomado via SendMessage.
- 09:54 etapa 4 concluída: lote C (efd8483) + validação visual de A/B/C no emulador. 181 testes. Pendentes da heurística (sev. ≤2): HE05–09, HE13, HE15–33.
- 10:28 prints v1 revelaram faixa clara no topo e contraste ruim no escuro → corrigidos (3f5c9db) + IA respeita orçamento (a8fde1d). Prints sendo refeitas (v2).
- 10:41 etapa 5 concluída (f74d7eb): 35 prints em imagens/telas/{claro,escuro}.
- 10:41 etapa 6 concluída: STATUS.md reescrito. Todas as etapas feitas.
