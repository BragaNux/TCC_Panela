# Status — 2026-09-17

## Onde parei
Migração Flutter em andamento. Feito: design system (cores/tipografia/
componentes), `RootShell`+`AppTabBar` (com um bug de altura zero já
corrigido), endpoint de saldo consolidado no backend, e o fluxo de login/
registro completo no Flutter (`AuthGate` → `LoginScreen`/`RootShell`),
testado de ponta a ponta contra o backend real rodando em Docker local.
As outras 8 telas do redesenho (Panela, Nova despesa, Amigos, Perfil,
Nova panela, Novidades, Início de verdade) ainda são placeholder.

## Última decisão importante
Continuar a migração feature-first pro Flutter telas por tela, testando
cada uma contra o backend real (via `docker-compose.dev.yml`) em vez de
mockar — decidido depois que o fluxo de login expôs um bug real no
backend (segredo JWT curto demais pra HS256) que só apareceu testando
contra a API de verdade. Registrado em detalhe em
`panela-app/panela_flutter/PROGRESS.md`.

## Bloqueios
Nenhum real. Duas coisas pra lembrar ao começar a próxima sessão:
- 6 commits locais na branch `main` ainda não enviados pro GitHub
  (aguardando o usuário decidir dar push).
- Docker Desktop não fica rodando entre sessões — se for mexer no
  backend ou testar Flutter contra API real, abrir o Docker Desktop
  primeiro (`%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe`)
  e esperar o engine subir antes de `docker compose up`.

## Próximo passo sugerido
Pegar a próxima tela da "ordem sugerida" em
`design_handoff_panela_redesign/README.md` — Panela (1b), Nova despesa
(1c), Amigos (1e), Perfil (1f), Nova panela (1h) ou Novidades (1i); ver
`panela_flutter/PROGRESS.md` → "Onde paramos" pro detalhe de cada uma.
Se for uma tela que precisa de dado autenticado, decidir se vale criar
um `ApiClient` genérico compartilhado (com o token de `TokenStorage`) em
vez de repetir o padrão do `AuthRepository` em cada feature.

## TCC — página atual
Lido o conteúdo completo (via `tcc_brayan.pdf`, mesmo texto do
`main.tex`, 707 linhas). Escritas com conteúdo real (não rascunho):
Resumo/Abstract, Introdução (problema, objetivos, justificativa),
Fundamentação Teórica completa (9 subseções, incluindo LGPD e o estudo
de Gneezy/Haruvy/Yafe sobre divisão igualitária — não remover sem
confirmação), Método completo (classificação, stack, requisitos MoSCoW,
arquitetura, modelagem ER, fluxo de navegação, plano de validação) e
Resultados e Discussão (situação atual dos módulos do backend, o que
falta pro MVP). **Única seção vazia: Considerações Finais** — só o
título, sem texto (linha 662 de `main.tex`).

O próprio `main.tex` tem uma página auxiliar pra IA no final (depois de
`\printbibliography`) listando o que ainda é desconhecido: data de
defesa, banca completa, currículo autor/orientador, resultados
definitivos dos testes de usabilidade, e a própria Considerações Finais.
Nunca inventar esses dados. Essa página agora está dentro de
`\iffalse...\fi` (não renderiza no PDF final, mas continua legível como
fonte).

**Ambiente LaTeX resolvido nesta sessão**: MiKTeX instalado em
`C:\Users\braya\AppData\Local\Programs\MiKTeX\miktex\bin\x64` — já no
PATH persistente do usuário (o próprio instalador cuidou disso), então
`pdflatex`/`latexmk`/`biber` já devem funcionar direto num terminal
novo, sem precisar setar PATH manualmente. Confirmados funcionando,
`main.tex` compila limpo (`latexmk -pdf -interaction=nonstopmode
-halt-on-error main.tex`) gerando `main.pdf` de 25 páginas. Precisou
rodar `initexmf --mkmaps` uma vez pra corrigir um erro de expansão de
fonte do `newtx`+`microtype` — não deve precisar de novo.

## Mobile — telas migradas para Flutter
1. ✅ Design system (cores, tipografia, `Button`/`Input`/`Card`/`StatusBadge`)
2. ✅ `RootShell` + `AppTabBar` (Saldo · Panelas · + modal · Amigos · Perfil)
3. ✅ Login / Criar conta (1g) — fluxo de auth completo e funcional
4. ⬜ Panela aberta (1b), Nova despesa (1c), Amigos (1e), Perfil (1f),
   Nova panela (1h), Novidades (1i), Início/Saldo de verdade (1a) — todas
   ainda placeholder ("Tela ainda não implementada")
