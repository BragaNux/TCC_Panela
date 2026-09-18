# Status — 2026-09-18 (fim da sessão autônoma da madrugada)

## Onde parei
**Migração Flutter concluída**: as 9 telas do redesenho (1a–1i), a tela
de planejamento do RF03 e o tema escuro (switch no Perfil, persistido)
estão implementadas, validadas no Chrome contra a API real e commitadas.
101 testes, `flutter analyze` limpo. `main` está **23 commits à frente de
`origin/main` — nada pushado** (push só com o usuário).

Backend (ASP.NET Core, por domínio): RF03 completo (`PlanoEvento`,
`ItemPlanejado`, vínculo despesa→envelope, `api/groups/{id}/plan`, IA
estruturada com fallback); membros pendentes visíveis; `/rateio` sem NRE;
notificação com `valor`/`grupoNome`; `groupId` nas pendências do
`me/summary`; divisão automática só entre membros ativos (split pra
pendente → 400); CORS antes de static files; `.gitignore` do backend.
Container `panela-api-dev` reflete `main`.

TCC (`main.tex`, 27 páginas, compila limpo): 4 commits nesta rodada —
correções técnicas (rateio guloso n−1, n(n−1)/2, citações deslocadas
Ellis/Sommerville, SUS com Sauro&Lewis/Bangor/Lourenço), forma
(`[H]`, fontes com ano, tabela 1), redação/coerência (escopo do
"fragmentado", RF03 existente, RF09/RF10/RNF04, tempo verbal do Método,
limitação explícita) e estado do frontend (nove telas). `.bib` com 5
refs novas verificadas.

Artifacts pro autor: **Protocolo Panela** (SUS+Likert+7 tarefas+TCLE),
**Diferenciais Panela** (pesquisa competitiva), **Revisão de Banca
Panela** (achados; os de forma/coerência já aplicados).

## Última decisão importante
Acerto de pendência na tela Início é modelado como despesa-transferência
(`POST /api/expenses`, pagador = devedor, split fixo pro credor) por não
existir endpoint de acerto — zera o par corretamente, mas **conta como
despesa na panela** (total e "N despesas" sobem). Se o autor preferir
uma entidade `Pagamento`/endpoint `settle`, é trabalho de backend futuro
(também daria à tela Novidades um tipo próprio em vez da heurística
"Acerto Pix" na descrição). Nada em auth foi alterado nesta madrugada.

## Bloqueios
Nenhum técnico. Postgres dev acumulou dados de teste (panelas "Sitio do
Leo", "Segunda panela", "Feijoada de domingo"; usuários
`convite_test1`, `vazio_novidades`, `rf03_nonmember_*`; plano do
"Churrasco" com envelopes; Marina virou membro ativo do Sitio) —
inofensivos; `docker compose down -v` zera. `flutter run -d chrome` usa
perfil temporário: sessão/tema somem a cada relançamento (só em dev).

## Próximo passo sugerido
1. **Usuário**: revisar os 3 artifacts, decidir os parâmetros de pesquisa
   da seção 3.8 (n=5, limiar de conclusão, plano de análise, TCLE) e
   autorizar `git push`.
2. **TCC (via `tcc-latex`)**: Figuras 3 (ER) e 4 (fluxo) ainda não
   mostram PlanoEvento/ItemPlanejado nem o nó de planejamento — são
   imagens, o autor precisa redesenhar; Resumo/Abstract ainda dizem que o
   planejamento prévio "será" implementado (reescrever junto com os
   resultados finais).
3. **Teste de usabilidade** (agora desbloqueado: migração 100%): rodar o
   Protocolo Panela com ≥5 participantes; depois Resultados finais e
   Considerações Finais.
4. **Polimento opcional**: endpoint de acerto; tipo `payment` na
   notificação; `PendenciaDto` já tem `groupId` (cliente já usa); minimizar
   nomes enviados à IA (RNF04); `flutter_localizations` pra date picker.

## TCC — página atual
27 páginas. Única seção vazia: **Considerações Finais**. Referências novas
no `.bib`: `lourencoCarmonaLopes2022`, `leeBellini2025`, `alenaziSas2023`,
`bangorKortumMiller2008`, `sauroLewis2016`. LGPD é a subseção **2.8**.
Compilar: `latexmk -pdf -interaction=nonstopmode -halt-on-error main.tex`.

## Mobile — telas migradas para Flutter
1. ✅ Design system · 2. ✅ RootShell + AppTabBar · 3. ✅ Login (1g)
4. ✅ Início/Saldo (1a) — herói, pendências com Pix BR Code e acerto
5. ✅ Panela aberta (1b) — 3 abas + card Orçamento + IA real
6. ✅ Nova despesa (1c) — 3 modos + vínculo a envelope
7. ✅ Amigos (1e) · 8. ✅ Perfil (1f) — com switch de tema funcional
9. ✅ Nova panela (1h) · 10. ✅ Novidades (1i)
11. ✅ Planejamento (RF03) · 12. ✅ Tema escuro (passada nas 9 telas)
