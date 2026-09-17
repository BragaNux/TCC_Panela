---
name: panela-design-tokens
description: Tokens de cor/tipografia/espaçamento e componentes do redesenho do Panela, mais o mapa das 9 telas de referência. Use sempre que for criar ou alterar uma tela, widget ou estilo no Flutter (panela-app/panela_flutter/).
---

Fonte completa dos tokens, dos 4 componentes-base (`Money`, `ScreenHeader`,
`ListRow`, `ShareBar`) com código, do mapa de arquivo por tela e das
"Lacunas de backend" que o redesenho ainda exige:
`panela-app/design_handoff_panela_redesign/README.md`.

Referência visual pixel-a-pixel na mesma pasta:
`Panela Redesenho.dc.html` (alvo) vs. `Panela Telas Atuais.dc.html` (app
antigo, só comparação).

**Regra semântica não negociável:** verde (`receber`) só aparece em
dinheiro a receber, marca e ação primária. Nunca em header, fundo de tela
ou valor neutro — é o erro que o design antigo cometia e a razão de nada
se destacar nele.

Os tokens e componentes já estão implementados — reuse em vez de
recriar estilo inline:
- Tokens: `panela_flutter/lib/core/theme/` (`app_colors.dart`,
  `app_typography.dart`, `app_spacing.dart`, `app_theme.dart`), acessíveis
  via `context.colors`.
- Componentes: `panela_flutter/lib/core/widgets/` (`AppButton`, `AppInput`,
  `AppCard`, `StatusBadge`, `MoneyText`, `ScreenHeader`, `ListRow`,
  `ShareBar`, `PlaceholderScreen`).
- Ícones: `lucide_icons_flutter` — os nomes às vezes divergem do Lucide
  original (`wallet` → `walletMinimal`); confira em
  `%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\lucide_icons_flutter-*\lib\lucide_icons.dart`
  antes de assumir que um ícone existe.

Estado de cada uma das 9 telas (o que já foi migrado, o que falta, e
armadilhas de Flutter já resolvidas — inclusive um bug real de
`Scaffold`+`bottomNavigationBar` zerando a altura da tela) em
`panela_flutter/PROGRESS.md`.
