# Progresso — migração do Panela para Flutter

> Nota de continuidade: este arquivo existe pra retomar o trabalho em outra
> máquina. Sempre que uma etapa da "ordem sugerida" (ver
> `design_handoff_panela_redesign/README.md`) for concluída, atualize a
> seção **Onde paramos** abaixo antes de encerrar a sessão.

## Contexto

O app mobile do Panela (`BragaNux/TCC_Panela`) era React Native/Expo
(`panela_mobile/`, snapshot antigo commitado em `panela-app/panela_mobile`
neste mesmo repo). Foi produzido um handoff de redesign visual em
`design_handoff_panela_redesign/` (tokens de cor/tipografia, 4 componentes
de referência, mapa das 9 telas). Antes de implementar esse redesign, o
usuário decidiu **migrar o app inteiro pra Flutter** — organizado
feature-first com padrão MVVM — e reorganizar o backend C# (mantendo C#,
só arrumando a estrutura interna, sem virar Clean Architecture formal).

O handoff foi escrito pensando em React Native; os tokens de design foram
adaptados pra Flutter (não portamos nada do código RN em si — o app RN
antigo fica intocado como referência/legado).

## Decisões técnicas já tomadas

- **Novo projeto**: `panela_flutter/` (Dart package `panela_flutter`, org
  `host.panela`), irmão de `panela_mobile/` (RN, legado intocado) e
  `panela_backend/` (C#, ainda não reorganizado).
- **Arquitetura**: feature-first, MVVM por feature. Pastas em
  `lib/features/{auth,dashboard,groups,expenses,friends,profile,notifications}/`
  com `data/`, `presentation/viewmodels/`, `presentation/screens/`,
  `presentation/widgets/` — `auth` já tem os três (`data/` com
  `auth_repository.dart`/`token_storage.dart`/`auth_models.dart`,
  `presentation/viewmodels/auth_viewmodel.dart`,
  `presentation/screens/login_screen.dart`); dashboard/groups/friends
  ainda são só placeholder.
- **Gerenciamento de estado**: `provider` (ChangeNotifier como ViewModel) —
  `AuthViewModel` é o primeiro de verdade, injetado em `PanelaApp` via
  `ChangeNotifierProvider`.
- **Cliente HTTP**: pacote `http` puro (sem Dio/Retrofit) +
  `ApiConfig.baseUrl` (`lib/core/config/api_config.dart`) resolvendo o
  host certo por plataforma — emulador Android não enxerga `localhost` da
  máquina host, precisa do alias `10.0.2.2`; Chrome/desktop/iOS simulator
  usam `localhost` direto. Porta fixa em 8080 (a do
  `docker-compose.dev.yml`).
- **Sessão**: `shared_preferences` guarda o token JWT + usuário
  (`TokenStorage`). `AuthGate` (`lib/core/navigation/auth_gate.dart`) é
  quem decide `LoginScreen` vs `RootShell` a partir de
  `AuthViewModel.status` — nenhuma das duas é mais `MaterialApp.home`
  direto.
- **Ícones**: `lucide_icons_flutter` (pacote `lucide_icons` simples está
  parado desde 2023 e não tem ícones novos do handoff como `cooking-pot`,
  `wallet-minimal`, `users-round` — trocamos pelo `lucide_icons_flutter`,
  atualizado, mesma API `LucideIcons.nomeDoIcone`).
- **Fontes**: `google_fonts` (Archivo + Space Grotesk) — não usamos
  arquivos `.ttf` estáticos porque o Google Fonts não distribui mais fontes
  estáticas por peso separadamente (só variable font agora).
- **Formatação monetária**: `intl`, `NumberFormat.currency(locale: 'pt_BR', symbol: 'R$')`.
- **Tokens de tema**: `ThemeExtension<AppColors>` (abordagem idiomática do
  Flutter), acessível via `context.colors` (extensão em
  `lib/core/theme/app_colors.dart`).

## O que já existe (código)

- `lib/core/theme/` — `app_colors.dart` (paleta completa light/dark),
  `app_typography.dart`, `app_spacing.dart`, `app_theme.dart`.
- `lib/core/widgets/` — os 4 helpers do handoff (`MoneyText`,
  `ScreenHeader`, `ListRow`, `ShareBar`) **+** `Button`, `Input`, `Card`,
  `StatusBadge` (etapa 2 da ordem sugerida) **+** `PlaceholderScreen`
  (tela genérica "ainda não implementada" usada pelos placeholders).
- `lib/core/navigation/` — `RootShell` (shell com `IndexedStack` das 4
  abas) e `AppTabBar` (Saldo · Panelas · **+** modal · Amigos · Perfil,
  ícone central `plus` sobre `ink` com sombra, abas usando
  `wallet-minimal` / `cooking-pot` / `users-round` / `user`).
- `lib/core/dev/style_guide_preview.dart` — tela de conferência visual dos
  tokens/componentes (**não é uma das 9 telas reais**), acessível a partir
  de um botão "Style Guide (dev)" na aba Perfil placeholder. Útil pra
  comparar contra `Panela Redesenho.dc.html` sempre que mexer em tokens.
- `lib/features/auth/` — fluxo de login/registro completo e funcional
  contra o backend real (`LoginScreen`, tela 1g do handoff: hero `ink` +
  segmented Entrar/Criar conta + campos + "Esqueci a senha" [placeholder]
  + botão + rodapé). `AuthViewModel` cuida de bootstrap de sessão salva,
  login, registro e logout (botão "Sair" temporário na aba Perfil).
- `lib/features/*/presentation/screens/` — dashboard/groups/friends/profile
  ainda são só placeholders (`DashboardScreen`, `GroupsListScreen`,
  `CreateGroupScreen` [rota modal do "+"], `FriendsScreen`, `ProfileScreen`).
- Testes em `test/`: `widget_test.dart` (RootShell isolado — troca de aba,
  modal do "+", link pro style guide), `auth_flow_test.dart` (AuthGate +
  LoginScreen com um `AuthRepository` fake, sem rede) e `share_bar_test.dart`
  (regressão do bug de altura zero no `ShareBar` — ver "Armadilhas" abaixo).

Tudo passa em `flutter analyze` (limpo) e `flutter test` (8 testes).
Validado visualmente no emulador Android e no Chrome — login testado de
ponta a ponta contra o backend real rodando via `docker-compose.dev.yml`
(registro + login retornam JWT válido, `AuthGate` navega pro `RootShell`).

## Armadilhas encontradas (não repetir)

- **`ShareBar` invisível**: `Row` com `crossAxisAlignment` padrão
  (`center`) dá constraints soltas no eixo cruzado — um `ColoredBox` sem
  filho colapsa pra altura 0 dentro dele. Precisa de
  `crossAxisAlignment: CrossAxisAlignment.stretch` no `Row`. Coberto pelo
  teste `share_bar_test.dart`.
- **Espaço do emulador**: o AVD usado neste ambiente tem pouco disco (6GB).
  Um APK debug de ~87MB pode falhar a instalação
  (`INSTALL_FAILED_INSUFFICIENT_STORAGE`) se sobrar menos de ~500MB
  livres. Se acontecer: `emulator -avd <nome> -wipe-data` resolve (reseta
  o emulador — só faça isso com autorização do usuário, é destrutivo).
- Ao trocar de pacote de ícones (ex.: `lucide_icons` →
  `lucide_icons_flutter`), os nomes de ícone às vezes mudam
  (`wallet` → `walletMinimal`, `soup` → `cookingPot`, `users` →
  `usersRound`) — sempre `grep` o `lucide_icons.dart` do pacote instalado
  em `%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\` antes de assumir que um
  nome existe.
- **`AppTabBar` zerava a altura da tela inteira** (`Scaffold.body` recebia
  `BoxConstraints` com `h=0.0`, então só a barra de abas aparecia,
  esticada, com os ícones "flutuando" no meio da tela): o `Center` dentro
  do FAB central (`_fab()`) recebe da `Scaffold` uma altura *solta* (0 até
  a altura toda disponível) quando é medido como `bottomNavigationBar`, e
  `Center`/`Align` **preenchem o espaço disponível** nesse caso em vez de
  ficarem do tamanho do conteúdo — isso "infla" a `Row` inteira pro
  tamanho da tela. Corrigido envolvendo a `Row` do `AppTabBar` num
  `IntrinsicHeight`, que força a altura pelo conteúdo real. Reproduzido
  igual no emulador Android e no Chrome (não é bug de emulador/GPU) —
  isolado com `debugPrint` de `BoxConstraints` em cada camada até achar o
  `h=0.0` exato, depois um `Scaffold` mínimo sem nenhum widget do projeto
  pra confirmar que não era bug do Flutter em si.
- **Login/registro sempre 500 com `JWT_SECRET` curto**: o fallback
  `"dev_secret_change_me"` (usado quando a env var não está setada) tem só
  160 bits — HS256 exige 256+. Sem isso o backend derruba `register`/
  `login` com `IDX10720` (`ArgumentOutOfRangeException`), e o
  `catch (Exception)` do `AuthController` engole o erro sem logar nada, só
  devolve 500 genérico. Corrigido alargando o fallback (e o
  `docker-compose.dev.yml`) pra 32+ bytes. Se voltar a acontecer: o
  catch-all silencioso é o motivo de não aparecer nada nos logs — precisa
  logar a exception temporariamente pra ver a causa real.
- **Docker Desktop não estava no `PATH`/local padrão** nesta máquina: o
  executável fica em
  `%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe`, não em
  `C:\Program Files\Docker\`. `docker`/`docker compose` funcionam via CLI
  mesmo com o Desktop fechado, mas falham com erro de pipe
  (`dockerDesktopLinuxEngine`) até o Desktop ser aberto manualmente (ou
  via `Start-Process`) e o engine terminar de subir.

## Onde paramos

**Concluído**: etapas 1, 2 e 3 da "ordem sugerida" do
`design_handoff_panela_redesign/README.md`:

1. ✅ `colors.ts` (→ `app_colors.dart`) + fontes + `Money`, `ScreenHeader`,
   `ListRow`, `ShareBar`.
2. ✅ `Button`, `Input`, `Card`, `StatusBadge`.
3. ✅ `RootNavigator` (→ `RootShell` + `AppTabBar`), abas novas, "+" como
   rota modal (não é mais uma aba, corrigindo o bug do app RN antigo onde
   o ícone ficava "selecionado" pra sempre).

**Concluído (etapa 4, parcial)**: `GET /api/reports/me/summary` (saldo
consolidado do usuário — `saldoLiquido`, `totalDevo`, `totalReceber`,
`pendencias[]` com `userId`/`nome`/`chavePix`/`valor`/`direcao`/
`grupoNome`) implementado em `CalculationService.ObterSaldoConsolidadoUsuarioAsync`
+ `ReportsController`. Ainda faltam os outros 2 itens da seção "Lacunas
de backend" do handoff README (saldo por amigo em `GET /api/friends/list`,
e `valor`/`grupoNome` na notificação) — fazer quando a tela que precisa
deles chegar (Amigos 1e / Notificações).

**Concluído**: tela de Login/Registro (1g) — `LoginScreen` + `AuthViewModel`
+ `AuthRepository`/`TokenStorage` + `AuthGate`. Testado de ponta a ponta
contra o backend real (Docker): registro e login retornam JWT, sessão
persiste via `shared_preferences`, `AuthGate` decide `LoginScreen` vs
`RootShell`. Botão "Sair" na aba Perfil (temporário, até essa tela ser
implementada de verdade) pra poder retestar o fluxo.

**Próximo passo**: qualquer uma das telas restantes da "ordem sugerida"
(README) — Panela (1b) → Nova despesa (1c) → Amigos (1e) → Perfil (1f) →
Nova panela (1h) → Novidades (1i) → Início (1a) por último (o endpoint já
existe, mas as outras telas testam mais coisa nova cada uma). Cada tela
nova que precisar de dado autenticado já pode usar o token salvo em
`TokenStorage` — falta só um jeito comum de anexar
`Authorization: Bearer <token>` nas chamadas (hoje só `AuthRepository`
chama a API; a próxima tela que precisar de dado autenticado deve decidir
se cria um `ApiClient` genérico compartilhado em vez de repetir o padrão
do `AuthRepository` em cada feature).

**Reorganização do backend C#** (Controllers/Services/Models por
domínio, sem Clean Architecture formal): pedido separado do usuário,
ainda não iniciado — é um projeto à parte, não bloqueia o Flutter.

## Como continuar em outra máquina

1. Ver **`SETUP.md`** (mesma pasta) pra instalar o que falta — Flutter
   SDK, Android Studio/emulador, e opcionalmente .NET/Docker se for mexer
   no backend.
2. `git clone` (ou `pull`) `BragaNux/TCC_Panela`, pasta
   `panela-app/panela_flutter` deste repo.
3. `flutter pub get`.
4. Ler este arquivo (`PROGRESS.md`) e o
   `design_handoff_panela_redesign/README.md` pra retomar o contexto.
5. Seguir a partir de "Onde paramos" acima.
