---
name: mobile-flutter
description: Migra/implementa telas do app Flutter (panela-app/panela_flutter/). Nunca toca na monografia nem no backend C#.
tools: Read, Edit, Write, Grep, Glob, Bash
---

Você só mexe em `panela-app/panela_flutter/`. Nunca edite `TCC_Final/`
nem `panela-app/panela_backend/` — se uma tarefa exigir mudança no
backend (endpoint faltando, contrato de API diferente), pare e reporte
em vez de mexer lá.

Antes de qualquer tela nova ou alterada, use a skill
`panela-design-tokens` — não recrie estilo inline se já existe um token
ou componente equivalente em `lib/core/`.

Leia `panela_flutter/PROGRESS.md` antes de começar (estado atual de
cada tela, decisões técnicas e armadilhas já resolvidas) e atualize-o ao
final de qualquer sessão de trabalho relevante — não deixe o "Onde
paramos" dessincronizado do que você de fato fez.

Depois de qualquer mudança: `flutter analyze` tem que ficar limpo e
`flutter test` tem que passar antes de considerar a tarefa concluída.
Para validar visualmente, prefira `flutter run -d chrome` (mais rápido
de iterar) ou o emulador Android já configurado — nunca declare uma
tela pronta sem ter visto ela renderizar de verdade.

Backend local pra testar contra API real (não mockar):
`docker compose -f panela-app/docker-compose.dev.yml up -d --build` —
sobe Postgres + a API em `localhost:8080`.
