# Status — 2026-10-13 (fim da sessão autônoma da madrugada)

## Onde parei
App pronto para o teste de usabilidade com pessoas reais. Nesta madrugada
(autonomia total dada pelo usuário; plano e log em `.claude/PLANO_AUTONOMO.md`):
1. **Identidade do app**: nome "Panela", ícone do Expo, splash nativo
   (claro/escuro) e `PanelaLoader` de abertura (`39acc22`).
2. **Teste piloto com agente de IA** no emulador (8 tarefas do protocolo) —
   `imagens/testes_realizados_pela_ia/RELATORIO_PILOTO.md`. **Não é
   participante da pesquisa**: só melhoria interna, nunca citar como dado.
3. **Avaliação heurística** (10 de Nielsen, 46 achados) —
   `imagens/testes_realizados_pela_ia/AVALIACAO_HEURISTICA.md`.
4. **Três lotes de correção + validação no emulador** (`8653226`,
   `20d5ec1`, `efd8483`, `3f5c9db`): resumo por IA agora existe na aba
   Resumo (RF07 — antes não tinha entrada na UI), convidados pendentes
   visíveis, campo de valor em reais ("600" = R$ 600,00; antes virava
   R$ 6,00), abas atualizam ao ganhar foco, excluir despesa, "Já paguei"
   com Desfazer, validação de chave Pix (CPF/CNPJ/e-mail/telefone/aleatória),
   header `ink` encostando no topo, contraste do tema escuro.
5. **IA de sugestões respeita o orçamento** (`a8fde1d`).
6. **35 prints finais** pro TCC em `imagens/telas/{claro,escuro}/` com
   `LEIA-ME.md` de legendas (`f74d7eb`).

189 testes, `flutter analyze` limpo. **`main` está 10 commits à frente de
`origin/main` — nada pushado** (push só com o usuário).

## Última decisão importante
Prints e testes rodam no emulador Pixel 10 Pro via `adb` (funciona com o
monitor bloqueado), não mais no Chrome. A IA do app usa Claude Haiku 5.5
(`claude-haiku-5-5`), chave em `panela-app/.env` (fora do git, **vence em
1 dia** — renovar trocando a linha e rodando `docker compose -f
panela-app/docker-compose.dev.yml up -d`).

## Bloqueios
Nenhum técnico. Cenário do teste: `node scripts/teste-usabilidade.mjs
reset` (em `panela-app/`) antes de cada participante — banco separado
`panela_teste`; `voltar` religa o banco de desenvolvimento. **A API está
apontando para `panela_teste` agora.** Emulador: modo demo desligado;
relógio da status bar pode mostrar 9:41 até virar o minuto.

## Próximo passo sugerido
1. **Usuário**: autorizar `git push`; revisar `imagens/telas/` e os dois
   relatórios da IA.
2. **Servidor + APK** (decisão do usuário): VPS + subdomínio → compose de
   produção (Caddy) → APK apontando pra URL. Atenção: **domínio Hostinger
   vence 30/11** e as apresentações vão por sorteio a partir de 25/11.
   Alternativa sem servidor: APK apontando pro IP do PC na mesma Wi-Fi.
3. **Recrutar participantes** (≥5) e rodar o Protocolo Panela (8 tarefas,
   artifact atualizado). Entrega do TCC: **20/11**.
4. TCC (via `tcc-latex`): inserir prints como figuras; redesenhar Figuras
   3 (ER) e 4 (fluxo) com o planejamento; Resultados + Considerações
   Finais depois do teste.
5. Pendências de menor severidade da heurística: HE05–09, HE13, HE15–33
   (lista no relatório). Sem edição de despesa (backend não tem endpoint).

## TCC — página atual
28 páginas, compila limpo. Seção 3.8 com parâmetros definidos (n≥5,
sucesso ≥80% sem ajuda, análise descritiva + temática, TCLE). Única seção
vazia: **Considerações Finais**. Entrega 2026-11-20.

## Mobile — telas migradas para Flutter
Todas as 9 telas do redesenho + Planejamento (RF03) + tema escuro +
identidade (nome/ícone/splash) prontas e validadas no emulador Android.
