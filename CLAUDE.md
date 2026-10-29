# Panela — TCC (App de rateio de despesas)

## Antes de qualquer coisa
1. Leia `.claude/STATUS.md` — é a fonte de "onde paramos". Se ele
   conflitar com algum handoff/resumo antigo espalhado pelo repo, o
   STATUS.md vence.
2. Ao final de uma sessão com trabalho relevante (ou quando pedirem
   `/checkpoint`), reescreva `.claude/STATUS.md` do zero com o estado
   atual. Não acumule histórico nele — decisões e armadilhas técnicas do
   Flutter já têm lugar próprio em `panela-app/panela_flutter/PROGRESS.md`.
3. Este arquivo é vivo. Se um caminho, endpoint ou afirmação aqui não
   bater com o código, **o código manda** — corrija este arquivo.

## O que é o projeto
"Desenvolvimento de um Aplicativo Móvel para Gestão e Divisão de
Despesas Compartilhadas" — TCC de Brayan Martins de Oliveira, orientador
Fernando Emilio Puntel, Faculdade Antonio Meneghetti (AMF), Curso de
Sistemas de Informação. O produto é o **Panela**, app mobile de rateio
de despesas entre grupos de amigos com resumo por IA. **Entrega do TCC:
2026-11-13** (antecipada em 1 semana; era 20/11). Apresentações na semana de
2026-11-20 (também antecipadas; eram a partir de 25/11), com o dia de cada
aluno definido por sorteio — a data exata da defesa e a banca ainda não
estão definidas, nunca invente (ver a página auxiliar dentro de
`TCC_Final/main.tex`, seção "Onde encontrar o quê").

- Backend: ASP.NET Core 8 / C#, EF Core, PostgreSQL 16, JWT —
  `panela-app/panela_backend/`
- Frontend: **migrando de Expo/React Native para Flutter.** O RN antigo
  (`panela-app/panela_mobile/`) fica intocado como legado/referência; todo
  trabalho novo de tela é em `panela-app/panela_flutter/` (feature-first,
  MVVM — ver `panela_flutter/PROGRESS.md` pro estado exato de cada tela).
- Monografia: LaTeX, norma AMF — `TCC_Final/main.tex`. **Tem uma página
  auxiliar pra assistentes de IA no final do próprio arquivo** (depois de
  `\printbibliography`) — leia-a antes de mexer no `.tex`, é mantida
  pelo autor e é mais confiável que qualquer resumo externo (inclusive
  este arquivo). É temporária, remover antes da entrega oficial.
  `Modelo_Antigo_TCC/` é uma versão anterior/legada, só referência.
  `Modelos_Regras_TCC/` tem o manual da AMF e o modelo de artigo oficial.
- Infra de produção: **VM cedida pela AMF, no ar desde 2026-10-29** em
  `https://api.panela.host:9443` (a AMF redireciona `177.86.167.221:9443`
  pra 443 da VM; IP interno `192.168.49.54`, SSH só pela VPN da AMF).
  Postgres + API + Caddy com certificado Let's Encrypt por DNS (vence
  2027-01-27). Tudo em `panela-app/deploy/vm/` (compose, Caddyfile, script
  do certificado e guia). A VPS antiga (`134.209.71.200`) foi desativada;
  `panela-app/docker-compose.yml` é dela e fica só como referência. Nunca
  invente/reative credenciais da VPS antiga; senhas da VM ficam com o autor.
- Backend local pra dev: `panela-app/docker-compose.dev.yml` (Postgres +
  API, self-contido — ver `panela_flutter/SETUP.md`).

## Regras fixas (não pedir confirmação para isto)
- Pode commitar localmente sem perguntar, contanto que o commit seja
  coeso e a mensagem explique o porquê. **Nunca dar `git push` sem
  confirmar antes com o usuário** — commit é reversível e local, push
  não é.
- Nunca mexer em `TCC_Final/main.tex` a partir de trabalho de código
  (Flutter/backend), e vice-versa — são domínios separados.
- Seguir os tokens de design em
  `panela-app/design_handoff_panela_redesign/README.md` (e o `.dc.html`
  de referência visual na mesma pasta) pra qualquer tela nova ou
  alterada no Flutter.
- Regra semântica de cor do app: verde (`receber`) só em "a receber",
  marca e ação primária. Nunca em header, fundo de tela ou valor neutro.

## Regras que exigem confirmação do usuário
- Qualquer alteração em endpoint de autenticação/autorização.
- Mexer no servidor de produção (deploy, certificado, DNS) ou configurar
  qualquer infraestrutura nova: decisão do usuário, não algo a iniciar
  sozinho.
- Apagar arquivos de handoff/referência antigos (`design_handoff_panela_redesign/`,
  `Modelo_Antigo_TCC/`, `panela_mobile/`) — ainda servem de referência
  até a migração pra Flutter (e a monografia) estarem prontas.

## Onde encontrar o quê
- Estado atual e próximo passo da migração Flutter, decisões técnicas e
  armadilhas já resolvidas: `panela-app/panela_flutter/PROGRESS.md`.
- Checklist de setup de máquina nova (Flutter SDK, Android, Docker,
  JDK): `panela-app/panela_flutter/SETUP.md`.
- Tokens de cor/tipografia/componentes do redesenho + as 9 telas de
  referência: `panela-app/design_handoff_panela_redesign/`.
- Lacunas de backend que o redesenho ainda exige: seção "Lacunas de
  backend" dentro do README acima.
- Estrutura/normas da monografia: `Modelos_Regras_TCC/` (manual AMF +
  modelo de artigo oficial).

## Subagentes e comandos
- `tcc-latex` — só edita `TCC_Final/`. `mobile-flutter` — só edita
  `panela_flutter/`. `backend-dotnet` — só edita `panela_backend/`. Cada
  um recusa mexer fora do seu domínio; use-os quando uma tarefa for
  claramente de um lado só.
- `/status` — resumo rápido de `.claude/STATUS.md`. `/checkpoint` —
  reescreve `.claude/STATUS.md` com o estado atual da sessão.
