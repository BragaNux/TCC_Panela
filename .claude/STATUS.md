# Status — 2026-09-18

## Onde parei
Migração Flutter com 5 das 9 telas do redesenho prontas e validadas
contra o backend real (Login 1g, Panela aberta 1b, Nova despesa 1c,
Amigos 1e, Perfil 1f). Backend reorganizado por domínio (`Auth/`,
`Groups/`, `Expenses/`, `Friends/`, `Reports/`, `Notifications/`, `Ai/`,
`Diagnostics/`, `Services/Shared/`) sem mudança de comportamento, já em
`main`. Três lacunas de backend fechadas nesta rodada: saldo/chavePix/
panelasJuntas em `GET /api/friends/list`, `createdAt`/`passwordChangedAt`
no `UserDto` + `GET /api/reports/me/profile-summary`, e ordem
`UseCors` → `UseStaticFiles` (avatar não renderizava no Flutter Web).
Dois artifacts publicados pra revisão do autor: "Protocolo Panela"
(instrumento SUS + Likert + roteiro de tarefas + TCLE) e "Diferenciais
Panela" (pesquisa competitiva Splitwise/Tricount/outros + 2 citações
acadêmicas novas verificadas: Lee & Bellini CHI 2025; Alenazi & Sas BCS
HCI 2023). `main` está 8 commits à frente de `origin/main` — **nada foi
pushado** (regra: push só com confirmação do usuário).

## Última decisão importante
Usar o modelo Fable 5.1 (crédito promocional que expira 2026-09-19) só
em tarefas que justificam raciocínio de fronteira — reorganização do
backend e pesquisa competitiva — e Sonnet no que é compilação/execução
bem especificada. O crédito só é consumido depois que os limites de
sessão/semana batem 100% (ambos reiniciam até sábado 6h), então uso
pesado hoje não tem custo real. Também decidido: o `PasswordChangedAt`
em `AuthController`/`AuthService` foi aprovado explicitamente pelo
usuário (única mudança em auth desta rodada).

## Bloqueios
Nenhum técnico. Atenção: a sessão do host (VSCode) caiu duas vezes
hoje derrubando agentes em background — o transcript deles sobrevive e
dá pra retomar via SendMessage, mas conferir `git status` antes de
assumir que algo se perdeu. Docker Desktop precisa estar aberto pra
`docker compose -f panela-app/docker-compose.dev.yml up -d --build`
(Postgres dev tem dados seed: `gabriel_test1@example.com` /
`marina_test1@example.com` / `convite_test1@example.com`, senha
`senha123`, panelas "Churrasco de formatura" e "Viagem"). Bug
pré-existente conhecido e não corrigido: `GET /api/rateio/group/{id}`
lança `NullReferenceException` (falta `.Include(s => s.Member)` em
`RateioService`) — endpoint legado superado por `/api/reports`.
`panela_backend/` não tem `.gitignore`; `bin/`/`obj/` aparecem como
untracked — nunca commitar esses.

## Próximo passo sugerido
1. **Nova panela (1h)** — próxima da ordem; sem ela o roteiro de teste
   de usabilidade (Tarefa 2) não roda. Depois: Novidades (1i) → Início
   (1a) → tema escuro.
2. **RF03 (planejamento prévio: evento, orçamento, responsabilidades)**
   é "Must Have" no MoSCoW do TCC mas **não existe em nenhuma camada**
   (nem model, nem endpoint, nem tela). É o maior risco de banca
   identificado — o diferencial mais citado no texto não roda. Precisa
   de decisão de produto do autor antes de implementar (não inventar
   regra de negócio); ver "Diferenciais Panela" #1 e #4 pra o desenho
   sugerido (orçamento por categoria estilo "envelope", mental
   accounting).
3. Ligar o card "Planejar com IA" da aba Resumo (1b) ao endpoint
   `/api/ai/group/{id}/summary` que já existe — hoje é placeholder.
4. Quando o usuário pedir: `git push` dos 8 commits locais.

**TCC pausado por decisão do usuário**: teste de usabilidade e
Considerações Finais só depois da migração 100% completa. O
instrumento já está pronto (artifact "Protocolo Panela"); a pesquisa
competitiva sugere um ajuste de redação em "soluções atuais tratam de
forma fragmentada" (contraexemplo real: Split Circle) — decisão de
redação é do autor via `tcc-latex`, ainda não aplicada.

## TCC — página atual
Sem alteração em `main.tex` nesta rodada. Estado: Resumo/Abstract,
Introdução, Fundamentação Teórica (9 subseções, inclui LGPD e
Gneezy/Haruvy/Yafe 2004 — reverificada, correta), Método completo
(MoSCoW, arquitetura, ER, navegação, plano de validação com SUS) e
Resultados parciais escritos. **Única seção vazia: Considerações
Finais.** Compila limpo com MiKTeX (`latexmk -pdf
-interaction=nonstopmode -halt-on-error main.tex`). Pendências mapeadas
que ainda não estão no `.tex`: tradução validada do SUS (Lourenço,
Carmona & Lopes 2022) e as 2 citações novas de HCI — todas precisam de
entrada em `referencias.bib` antes de citar. Página auxiliar de IA no
fim do arquivo continua dentro de `\iffalse...\fi`.

## Mobile — telas migradas para Flutter
1. ✅ Design system (cores, tipografia, `Button`/`Input`/`Card`/`StatusBadge`)
2. ✅ `RootShell` + `AppTabBar` (Saldo · Panelas · + modal · Amigos · Perfil)
3. ✅ Login / Criar conta (1g)
4. ✅ Panela aberta (1b) — 3 abas; card de IA e menu "⋯" ainda placeholder
5. ✅ Nova despesa (1c) — 3 modos de divisão, `shareValue` sempre em reais
6. ✅ Amigos (1e) — saldo agregado, convites, enviar convite, copiar Pix
7. ✅ Perfil (1f) — Pix, stats, editar nome/Pix/senha, foto via image_picker
8. ⬜ Nova panela (1h), Novidades (1i), Início/Saldo real (1a) — placeholder
9. ⬜ Tema escuro (tokens existem, switch no Perfil é inerte)
