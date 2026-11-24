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
  `panela_backend/` (C#, já reorganizado por domínio).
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
  `app_typography.dart`, `app_spacing.dart`, `app_theme.dart`,
  `theme_controller.dart` (ver "Tema escuro" abaixo).
- **Tema escuro (último item da ordem sugerida, concluído)**:
  - `core/theme/theme_controller.dart` — `ThemeController extends
    ChangeNotifier` com `mode` (`ThemeMode`, padrão `system`), `load()`
    (lê `shared_preferences`, chave `theme_mode`, valores
    `system|light|dark`; desconhecido → `system`), `setMode`/`setDark(bool)`
    (`true` → `dark`, `false` → **`light` explícito**, nunca volta pra
    `system`) e `isDark(platformBrightness)` (o que o switch mostra: `dark`,
    ou `system` com a plataforma escura). `main()` virou `async` e faz
    `await controller.load()` **antes** do `runApp` — `shared_preferences` é
    assíncrono e sem isso o primeiro frame sairia no tema do sistema e
    piscaria pro salvo. `PanelaApp` recebe o controller (opcional; sem ele
    cria um em `system`, útil em teste), provê via `MultiProvider` junto do
    `AuthViewModel` e liga `MaterialApp.themeMode` num `Consumer`.
  - Perfil (1f): `SettingsList` ficou "burra" (`darkThemeOn: bool` +
    `onToggleTheme: ValueChanged<bool>`, sub "Ligado"/"Desligado", switch
    `ThemeSwitch` público e animado); `ProfileScreen` faz a fiação com
    `context.watch<ThemeController>()` + `MediaQuery.platformBrightnessOf`.
  - `AppColors` ganhou 2 tokens + 1 helper: **`receberSolid`**
    (preenchimento de ação primária com texto claro por cima — `#0e6b4d`
    nos **dois** temas, é o que o frame 1d faz no "Copiar Pix"; `receber`
    escuro `#4ec294` com `#f4f1ea` por cima dá ~1.9:1), **`inkEdge`**
    (borda inferior da faixa `ink`: transparente no claro, `#2b2d24` no
    escuro, do frame 1d) e `inkHeader` (`BoxDecoration` pronta `ink` +
    `inkEdge`, usada por `ScreenHeader`, `DashboardHeader`,
    `ExpenseHeader`, `CreateGroupHeader`, `ProfileHeader` e o herói do
    Login — `GroupHeader` não, as abas já fazem a transição). A rampa
    `share[]` escura foi refeita (`#4ec294 → #1e4535`, 6 passos) porque a
    anterior terminava em `#102019`, a cor do cartão.
  - `AppTheme._build` completo pelos tokens: `colorScheme` com
    `onSurface`/`outline`/`surfaceTint` transparente, `dialogTheme`
    (borda `line` só no escuro), `bottomSheetTheme`, `snackBarTheme`
    (claro = faixa `ink`; escuro = `surfaceAlt` + borda `lineStrong`,
    porque `ink` some sobre `paper`), `tooltipTheme`, `listTileTheme`,
    `progressIndicatorTheme`, `switchTheme`, `textSelectionTheme`,
    `inputDecorationTheme`, `textButtonTheme`, splash/highlight.
  - `AppButton`: `primary` usa `receberSolid`; `dark` ganha borda
    `lineStrong` quando `Theme.of(context).brightness == dark`.
  - Testes: `test/theme_controller_test.dart` (8: default, `load` com/sem
    valor salvo, valor desconhecido, `setDark` persiste + notifica,
    `false` grava `light`, segundo controller lê o primeiro, `isDark`,
    `encode/decode`) e `test/theme_switch_test.dart` (3: `PanelaApp` liga
    `themeMode` ao controller; tocar "Tema escuro" alterna dark ⇄ light,
    troca os tokens da árvore e persiste; em `system` + plataforma escura o
    switch nasce ligado e desligar grava `light`).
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
  segmented Entrar/Criar conta + campos (redesenhado depois, ver "Login
  redesenhado (versão final)" no fim)
  + botão + rodapé). `AuthViewModel` cuida de bootstrap de sessão salva,
  login, registro e logout (botão "Sair" temporário na aba Perfil).
- `lib/core/network/` — `ApiClient` (cliente HTTP autenticado
  compartilhado, anexa `Authorization: Bearer <token>` a partir de
  `TokenStorage` em toda chamada; métodos `get`/`post`/`put`/`delete`,
  lança `ApiException` com a mensagem de negócio da API) e `LoadStatus`
  (enum `loading|loaded|error` reaproveitado por qualquer viewmodel que
  busca dado da API).
- `lib/core/utils/initials.dart` — `initialsFor(nome)` (duas iniciais
  maiúsculas pros avatares quadrados, ex: "Marina Alcântara" → "MA").
- `lib/core/widgets/member_avatar.dart` — `MemberAvatar` (o componente do
  handoff "quadrado radius 12–13, não círculo"; tamanho/raio/cor a cargo de
  quem chama) e `dashed_border.dart` — `DashedBorder` (`CustomPainter` de
  borda tracejada; Flutter não tem isso nativo, usado pelos blocos de IA e
  linhas de convite).
- `lib/features/groups/` — feature completa da tela 1b:
  - `data/group_models.dart` (`Group`, `GroupMember`, `GroupExpense`,
    `SimplifiedTransaction` — espelham os DTOs/objetos anônimos exatos do
    backend, conferidos contra os Controllers e testados contra a API
    real) e `data/group_repository.dart` (`GroupRepository`, todos os
    `GET` que a tela 1b precisa, via `ApiClient`).
  - `presentation/viewmodels/group_detail_viewmodel.dart`
    (`GroupDetailViewModel`, `ChangeNotifier`) — carrega grupo + membros +
    despesas + saldos + transações simplificadas em paralelo
    (`Future.wait`) e expõe os valores já derivados que a tela usa:
    `totalNaPanela`, `suaParte` (deriva de `totalPago - saldo`, sem
    endpoint novo — ver "Armadilhas"), `paidByMember`,
    `membersByPaidDesc`, `nameFor`, `expensesByDay`, `impactoPessoal`
    (aproximação por divisão igual — ver "Armadilhas").
  - `presentation/viewmodels/groups_list_viewmodel.dart`
    (`GroupsListViewModel`) — lista de grupos + total por grupo (N+1 de
    `fetchExpenses`, aceitável numa tela que não é do handoff).
  - `presentation/widgets/`: `group_header.dart` (faixa `ink` com
    voltar/status/menu, nome, total/sua parte, pilha de avatares e as 3
    abas — abas ficam dentro da própria faixa escura),
    `group_summary_tab.dart` (Resumo: quem pagou o quê, acerto sugerido,
    bloco de IA), `group_expenses_tab.dart` (Despesas: divisor de data +
    cartão com impacto pessoal), `group_people_tab.dart` (Pessoas:
    `ListRow` por membro + "Convidar para a panela"),
    `expense_format.dart` (formata "SÁBADO, 22 DE AGOSTO" à mão, sem
    `initializeDateFormatting`, e infere ícone de categoria por
    palavra-chave — ver "Armadilhas").
  - `presentation/screens/group_detail_screen.dart` (`GroupDetailScreen`,
    tela 1b completa) e `presentation/screens/groups_list_screen.dart`
    (`GroupsListScreen`, lista funcional mas **não é uma das 9 telas do
    handoff** — cards simples nome+total+status, só pra navegar até a 1b
    de ponta a ponta; busca `GET /api/groups` de verdade).
- `lib/features/expenses/` — feature completa da tela 1c (`AddExpenseScreen`,
  substituiu o placeholder anterior, mantendo a assinatura
  `groupId`/`groupName`):
  - `data/expense_models.dart` (`ExpenseSplitInput` — espelha `SplitDto`,
    `shareValue` sempre em reais) e `data/expense_repository.dart`
    (`ExpenseRepository.createExpense`, `POST /api/expenses` via
    `ApiClient`).
  - `presentation/viewmodels/add_expense_viewmodel.dart`
    (`AddExpenseViewModel`) — carrega membros ativos do grupo, guarda
    `totalValue`/`descricao`/`mode` (`SplitMode.igual|porcentagem|valorFixo`)
    e as cotas digitadas por membro (`Map` + `Set` de "tocados", pra saber
    quando usar o default de divisão igual vs o que o usuário digitou).
    Expõe `restante` (`RestanteInfo` com label + `RestanteTone`), `closes`/
    `canSubmit` (recalculados a cada dígito) e `submit()` (monta os
    `splits` já em reais nos 3 modos, reconciliando o centavo de
    arredondamento no último membro pra soma bater exato com o total).
  - `presentation/widgets/expense_header.dart` (faixa `ink`: fechar, título/
    subtítulo, "VALOR TOTAL" editável 46px com `CentsInputFormatter`),
    `expense_description_card.dart` (input + 3 chips de categoria — reusa
    `iconForExpense`/`expense_format.dart` da feature `groups`, chip ativo
    inferido da descrição atual, tocar um chip preenche a descrição com um
    rótulo padrão), `expense_split_card.dart` (segmented Igual/Porcentagem/
    Valor fixo, `ShareBar` de 10px, uma linha por membro — `_EqualShareRow`
    é só texto computado, `_PercentShareRow`/`_FixedShareRow` são
    `StatefulWidget` com `TextEditingController` próprio que sincroniza
    com o valor "default" do viewmodel enquanto o campo não foi tocado e
    não está focado).
  - `core/widgets/money_input_formatter.dart` (novo, não específico da
    feature): `CentsInputFormatter` (trata dígitos como centavos, cursor
    sempre no fim) + helpers de formatação/parsing — usado pelo herói de
    "valor total" e pelos campos "Valor fixo".
  - `GroupDetailScreen._openAddExpense` agora usa
    `Navigator.push<bool>` e chama `viewModel.refresh()` quando a rota
    fecha com `pop(true)` — antes o retorno da navegação era ignorado, a
    lista de despesas/resumo só atualizava se o usuário saísse e
    reentrasse na panela.
  - Teste novo: `test/add_expense_viewmodel_test.dart` — cobre os 3 modos
    sem rede (repositórios fake por subclasse, mesmo padrão de
    `auth_flow_test.dart`/`share_bar_test.dart`), com foco no achado sobre
    `shareValue`: confere que `submit()` sempre manda reais (nunca a % crua)
    e que a soma enviada bate exatamente com o total mesmo com
    arredondamento.
- `lib/features/friends/` — feature completa da tela 1e (`FriendsScreen`,
  substituiu o placeholder anterior):
  - `data/friend_models.dart` (`Friend` — espelha `AmigoDto`, agora com
    `chavePix`/`saldo`/`panelasJuntas`; `FriendRequestInfo` — espelha
    `SolicitacaoAmizadeDto`) e `data/friend_repository.dart`
    (`FriendRepository`, todos os `GET`/`POST`/`PUT` de `/api/friends/*`
    que a tela precisa, via `ApiClient`).
  - `presentation/viewmodels/friends_viewmodel.dart` (`FriendsViewModel`)
    — carrega amigos + convites pendentes em paralelo, expõe
    `openFriends`/`settledFriends` (separação por `saldo != 0`) já
    filtrados pela busca local, e as ações de aceitar/recusar convite e
    enviar um novo (`sendInvite`).
  - `presentation/widgets/`: `friend_row.dart` (linha de amigo com avatar
    tingido pelo sinal do saldo, ações "Pagar com Pix"/"Cobrar" + "Ver
    contas" quando a conta está aberta), `pending_invites_card.dart`
    (cartão "N CONVITE(S) ESPERANDO VOCÊ", uma linha por remetente),
    `send_invite_dialog.dart` (diálogo simples de e-mail pro botão
    `user-plus` do header), `friend_format.dart` (`formatPanelasJuntas`,
    `formatRelativeTime`).
  - `presentation/screens/friends_screen.dart` (`FriendsScreen`, tela 1e
    completa: header com busca local, cartão de convites, seções "CONTAS
    ABERTAS"/"EM DIA").
- `lib/features/profile/` — feature completa da tela 1f
  (`ProfileScreen`, substituiu o placeholder anterior que só tinha o botão
  "Sair" e o link do style guide):
  - `data/profile_models.dart` (`ProfileSummary` — espelha `ProfileSummaryDto`,
    `panelasCount`/`amigosCount`/`totalMovimentado`) e
    `data/profile_repository.dart` (`ProfileRepository`: `fetchSummary` via
    `ApiClient`; `updateProfile`/`updatePassword` via `ApiClient` também;
    `uploadPhoto` é a exceção — `ApiClient` só fala JSON, então usa
    `http.MultipartRequest` puro + `TokenStorage` direto, no mesmo espírito
    de `AuthRepository`).
  - `presentation/viewmodels/profile_viewmodel.dart` (`ProfileViewModel`) —
    carrega o resumo do perfil e expõe as 3 ações que mexem no usuário
    logado (`updateProfile`, `updatePassword`, `uploadPhoto`); guarda uma
    referência a `AuthViewModel` (injetada no construtor) e chama
    `updateSession`/`updateUser` nela após qualquer ação bem-sucedida, pra
    tela refletir nome/Pix/senha novos sem precisar deslogar.
  - `presentation/widgets/`: `profile_header.dart` (faixa `ink`: "Sair" sem
    botão de voltar — aba raiz —, foto 72 radius 24 com câmera sobreposta,
    nome/e-mail, faixa de stats), `pix_card.dart`, `settings_list.dart`
    (nome/e-mail, senha, tema escuro — switch ligado ao `ThemeController`,
    ver "Tema escuro" acima), `account_card.dart` ("Membro desde"/"Status da
    conta"), `profile_dialogs.dart` (3 diálogos simples, mesmo padrão de
    `send_invite_dialog.dart`: editar nome, editar Pix, trocar senha),
    `profile_format.dart` (`formatMemberSince`, "Setembro de 2026" à mão,
    mesmo motivo de `expense_format.dart`/`friend_format.dart`).
  - `AppUser` (`features/auth/data/auth_models.dart`) ganhou `createdAt`
    (sempre presente) e `passwordChangedAt` (nullable) + `copyWith` —
    espelha os campos novos de `UserDto`. `AuthViewModel` ganhou
    `updateSession(AuthResult)` (token + usuário novos, usado depois de
    `PUT /api/auth/profile`) e `updateUser(AppUser)` (só usuário, mantém o
    token atual salvo — usado depois de `PUT /api/auth/password`, que não
    devolve usuário/token novos; a tela reflete `passwordChangedAt` local
    como `DateTime.now()`, aproximação documentada no código).
  - **Troca de foto**: `image_picker` (`^1.2.3`, dependência nova) com
    `ImageSource.gallery` (não `camera` — mais previsível de testar em
    Chrome/desktop além de mobile, decisão da spec desta etapa). Bytes lidos
    via `XFile.readAsBytes()` (cross-platform, inclusive web) e mandados por
    `POST /api/auth/profile/photo`. Avatar mostrado com `Image.network` na
    URL previsível (`{baseUrl}/avatars/{userId}.jpg`), fallback pro
    `MemberAvatar` de iniciais em qualquer erro (404 = sem foto ainda,
    consistente com o resto do app em vez do asset estático do handoff).
    `ProfileViewModel.avatarVersion` vira cache-buster (`?v=N`) na URL após
    upload bem-sucedido, já que a URL em si não muda.
  - "Tema escuro" ficou sem efeito nesta etapa (`SnackBar` "em breve");
    **ligado depois** na etapa do tema escuro — ver "Tema escuro" no topo
    desta seção.
  - `AppInput` (`core/widgets/`) ganhou um parâmetro `enabled` (default
    `true`) — campo somente-leitura (fundo `surfaceAlt`, texto `textMuted`,
    sem cursor/foco) usado pelo e-mail no diálogo "Nome e e-mail" ("o
    e-mail não pode ser alterado"). Primeira vez que esse componente
    precisou de um estado desabilitado; reaproveitável por qualquer tela
    futura com o mesmo caso.
  - Link "Style Guide (dev)" continua existindo (é ferramenta de dev, não
    do handoff) mas virou um rodapé discreto sempre visível — fora do fluxo
    de carregamento/erro do resumo do perfil, pra não desaparecer se a
    chamada de rede falhar (mesmo raciocínio de teste que motivou isso, ver
    `widget_test.dart` abaixo).
- `lib/features/groups/` também tem a tela 1h (`CreateGroupScreen`, rota
  modal do "+", substituiu o placeholder mantendo a abertura via
  `fullscreenDialog: true` em `RootShell`):
  - `data/group_repository.dart` ganhou `createGroup(nome, descricao,
    membrosUserIds)` (`POST /api/groups`, espelha `CriarGrupoDto`, devolve
    `Group`).
  - `presentation/viewmodels/create_group_viewmodel.dart`
    (`CreateGroupViewModel`) — carrega os amigos via
    `FriendRepository.fetchFriends()` (reuso da feature `friends`, sem
    endpoint novo), guarda `nome`/`descricao`/ids marcados (`Set`), expõe
    os rótulos prontos do `.dc.html` (`peopleCountLabel` "N pessoas",
    `summaryLabel` "Você + N pessoas"/"Só você por enquanto — pode convidar
    depois", `splitLabel` "divisão igual entre N"), `canSubmit` (só nome
    obrigatório), `submit()` (devolve o `Group` criado, `membrosUserIds`
    `null` quando ninguém foi marcado) e `sendFriendInvite(email)` (convite
    de **amizade**, não entrada na panela). O estado da lista de amigos
    (`friendsStatus`/`friendsError`) é separado do `submitError` de
    propósito: se `GET /api/friends/list` falhar, a tela continua usável
    (dá pra abrir a panela só com você).
  - `presentation/widgets/`: `create_group_header.dart` (faixa `ink`:
    fechar + "Nova panela", "NOME" e o nome como `TextField` 26/700 sobre
    sublinhado 2px `#4ec294` — mesmo herói editável de `ExpenseHeader`, mas
    sem `IntrinsicWidth`/`Row`: o `.dc.html` da 1h desenha o sublinhado na
    largura toda, então o campo fica direto na `Column`, largura já finita),
    `create_group_description_card.dart` (título + badge "opcional" + ajuda
    + textarea radius 13 `minHeight 76`, `maxLines: null`),
    `create_group_people_card.dart` ("Quem entra na panela" + contador,
    `AppCard` com "Você" fixo em `Opacity(.65)` marcado e sem `InkWell`,
    uma linha por amigo com o checkbox 26 radius 9 do handoff — `_Checkbox`
    local, não o `Checkbox` do Material —, estados de loading/erro/vazio
    inline no próprio cartão, e o rodapé "Convidar por e-mail" como última
    linha do cartão, como no frame).
  - `presentation/screens/create_group_screen.dart` — rodapé fixo
    (`bottomNavigationBar`, mesmo padrão de 1c) com a linha de resumo e o
    `AppButton` `dark` 52 "Abrir panela" + `cooking-pot`. Ao salvar:
    `pushReplacement<void, bool>(GroupDetailScreen, result: true)` — a rota
    modal some da pilha (voltar da panela cai no `RootShell`) **e** o
    `Future` do `push` original completa com `true`, que é o gancho que
    `RootShell` usa pra recarregar a aba Panelas (ver abaixo).
  - `RootShell` agora cria e provê o `GroupsListViewModel` (antes era
    `GroupsListScreen` que criava o seu) — o `IndexedStack` mantém a aba
    viva, então ela não recarrega sozinha ao voltar; `_openCreateGroup`
    faz `await push<bool>` e chama `refresh()` quando recebe `true`.
    `GroupsListScreen` passou a só consumir o provider.
  - `showSendInviteDialog` (`friends/presentation/widgets/send_invite_dialog.dart`)
    foi generalizado pra não depender de `FriendsViewModel`: recebe
    `onSend: Future<String?> Function(String email)` (mensagem de erro ou
    `null`) e um `description` opcional — 1e passa o `sendInvite` do seu
    viewmodel, 1h passa `CreateGroupViewModel.sendFriendInvite` com um texto
    que deixa explícito que é convite de amizade e que a pessoa só entra na
    lista depois de aceitar. O diálogo cuida do próprio estado de loading.
- `lib/features/planning/` — feature do **RF03 "planejamento prévio:
  evento, orçamento e responsabilidades"** (`PlanScreen`, rota normal aberta
  a partir do Resumo da panela; **não tem frame no handoff** — derivada dos
  tokens e dos padrões das telas já feitas):
  - `data/plan_models.dart` (`PlanInfo`, `PlanItem`, `PlanCategoryProgress`,
    `PlanProgress`, `PlanSnapshot` — espelham `PlanoCompletoDto` e cia. de
    `DTOs/Groups/PlanDtos.cs`; `PlanItemInput`, `PlanSuggestion`,
    `PlanSuggestionResult` — `ItemPlanejadoInputDto`/`SugestaoItensDto`).
    Os derivados puros moram no modelo (`PlanSnapshot.hasContent`/
    `estourou`/`fraction`/`categoriaMaisEstourada`/`itemById`,
    `PlanItem.estourou`/`fraction`) pra `GroupDetailViewModel` e
    `PlanViewModel` lerem a mesma regra sem duplicar. `planCategoryKeys` =
    as 7 categorias fixas do backend (`PlanService.CategoriasValidas`).
  - `data/plan_repository.dart` (`PlanRepository`): `fetchPlan`/`updatePlan`
    (`GET`/`PUT .../plan`, os dois devolvem o shape completo), `createItem`/
    `updateItem`/`deleteItem`/`createItemsBulk` (`.../plan/items*`) e
    `suggestItems` (`POST /api/ai/group/{id}/plan/items`, só sugere).
  - `presentation/viewmodels/plan_viewmodel.dart` (`PlanViewModel`): carrega
    grupo + membros ativos + plano em paralelo; `readOnly` =
    `group.finalizado` (toda escrita devolve `readOnlyReason` sem bater na
    API); `_write()` centraliza escrita → recarrega `GET .../plan` (só ele
    traz o `progresso` recalculado) → `changed = true` (a tela fecha com
    `pop(changed)`, mesmo gancho da Nova despesa). Sugestão de IA:
    `suggest()` manda `descricaoEvento` = nome da panela e
    `contextoAdicional` = descrição da panela (sem pedir texto ao usuário),
    vira lista de `SuggestionDraft` (todas marcadas, valor editável);
    `acceptSuggestions()` manda só as marcadas em `POST .../items/bulk`.
    `autoSuggest: true` dispara `suggest()` logo após carregar (é assim que
    o card "Planejar com IA" do Resumo abre a tela).
  - `presentation/widgets/`: `plan_format.dart` (`planCategories` — 7
    categorias → rótulo/ícone, as 3 primeiras com os **mesmos** ícones dos
    chips da 1c/`iconForExpense`, pra não existir segunda taxonomia;
    `formatPlanDate` "10 de outubro de 2026, 18:00" à mão no fuso local;
    `parsePlanDateInput` "dd/mm/aaaa" + "hh:mm"), `plan_progress_bar.dart`
    (`PlanProgressBar`, trilho `surfaceAlt` + preenchimento `receber`/`pagar`
    — também usado pelo card "Orçamento" da 1b), `plan_header.dart` (herói
    "PLANEJADO · REALIZADO" via `ScreenHeader.bottom`, realizado em verde/
    terracota fixos do tema escuro sobre `ink`, neutro quando não há nada
    planejado), `plan_event_card.dart`, `plan_items_card.dart` (linha =
    ícone 38/12 `surfaceAlt`, descrição, "responsável: X"/"sem responsável",
    previsto 14.5 + "realizado R$ X" 11.5 + `PlanProgressBar`; tocar →
    editar/excluir), `plan_ai_block.dart` (tracejado + `iaBg`; lista de
    sugestões com checkbox 24/8 próprio, valor com `CentsInputFormatter`
    dentro de `IntrinsicWidth` — ver "Armadilhas" —, aviso "sugestão padrão
    (IA indisponível)" quando `fonte == "fallback"`, "Descartar"/"Adicionar
    N itens"), `plan_category_card.dart`, `plan_dialogs.dart` (diálogo
    "Evento" — local, data/hora como campos de texto porque o projeto não
    tem `flutter_localizations` e o `showDatePicker` sairia em inglês —,
    orçamento com `CentsInputFormatter`; diálogo "Envelope" — descrição,
    chips de categoria, valor previsto, responsável = chips com
    `MemberAvatar` dos membros ativos + "Sem responsável", e "Excluir
    envelope" com confirmação inline no modo edição).
  - `presentation/screens/plan_screen.dart` — `PlanScreen({groupId,
    autoSuggest})`, `PopScope` pra devolver `changed` também no voltar do
    sistema; banner "Panela encerrada — o planejamento fica só pra consulta"
    + todos os botões desabilitados quando `readOnly`.
  - Integração na **1b** (`groups/`): `GroupExpense.itemPlanejadoId`
    (aditivo, `GET /api/expenses/group/{id}` já devolvia);
    `GroupDetailViewModel` carrega `GET .../plan` no mesmo `Future.wait`
    (via `_loadPlanSafely` — falha vira `null`, não derruba a tela) e expõe
    `planItemName(id)`; `GroupSummaryTab` ganhou o card **"Orçamento"** no
    topo (`_BudgetCard`: "R$ realizado de R$ planejado" + `PlanProgressBar`
    + "N envelopes · estourou em X / passou do teto / dentro do previsto" +
    badge "ESTOUROU"; sem nada planejado vira o CTA tracejado "Planejar esta
    panela") e o card "Planejar com IA" deixou de ser placeholder (abre
    `PlanScreen(autoSuggest: true)`); `GroupExpensesTab` mostra a tag
    "envelope: {descrição}" 11 `textMuted` na linha da despesa vinculada;
    `GroupDetailScreen._openPlan` recarrega ao receber `pop(true)`.
  - Integração na **1c** (`expenses/`): `ExpenseRepository.createExpense`
    aceita `itemPlanejadoId` (omitido do corpo quando nulo);
    `AddExpenseViewModel` carrega os envelopes junto dos membros
    (`_loadPlanItemsSafely`, falha = lista vazia) e guarda `selectedItemId`
    (`selectItem` faz toggle); `expense_envelope_card.dart` (novo, "Vincular
    a um envelope" + badge `StatusBadge` "opcional", um chip por item com
    descrição + "previsto R$ X") só é montado se `hasPlanItems`; ao escolher
    um envelope com a descrição vazia a tela preenche com a descrição do
    envelope (o chip de categoria da 1c é inferido da descrição, então
    acompanha sozinho).
  - `core/`: `ApiClient` passou a usar o corpo `text/plain` como mensagem
    de erro (o `PlanController` devolve `BadRequest("texto puro")` em panela
    finalizada — antes virava "Erro inesperado (400)"); `AppInput` ganhou
    `inputFormatters` (aditivo, primeiro uso: campos de dinheiro nos
    diálogos do planejamento).
- `lib/features/dashboard/` — feature completa da tela 1a ("Início/Saldo",
  `DashboardScreen`, aba "Saldo" do `RootShell`, substituiu o placeholder):
  - `data/dashboard_models.dart` (`BalanceSummary`/`Pendencia` — espelham
    `SaldoConsolidadoDto`/`PendenciaDto` de `GET /api/reports/me/summary`,
    conferidos contra a API real; `Pendencia.key` = `userId|grupoNome|direcao`
    porque a mesma pessoa pode aparecer em mais de uma panela e nas duas
    direções; `OpenGroupSummary` — agregado client-side de uma panela aberta
    pro cartão "Panelas abertas") e `data/dashboard_repository.dart`
    (`DashboardRepository`: `fetchSummary`, `fetchUnreadCount` →
    `GET /api/notifications/unread-count` devolve `{ count }`).
  - `presentation/viewmodels/dashboard_viewmodel.dart` (`DashboardViewModel`)
    — carrega resumo + `GET /api/groups` + contador de não lidas em paralelo,
    depois membros/despesas/saldos das **3 panelas abertas mais recentes**
    (limite fixo `maxOpenGroups` pra conter o N+1; falha individual vira
    cartão zerado, falha do sino vira 0 — nenhum dos dois derruba a tela).
    Expõe `saldoPhrase`, `pendenciasCountLabel`, `resolveGroupFor(pendencia)`
    (`found|ambiguous|notFound`), `pixCodeFor(pendencia)` (BR Code, ver
    abaixo), `markCopied`/`copiedFor` (faixa "Código copiado"),
    `markAsPaid(pendencia, pagadorNome)` e `refresh()` **silencioso** (não
    volta pra `loading` quando já há dado — pull-to-refresh, volta de
    navegação e troca de aba não piscam a tela; erro num refresh silencioso
    mantém o dado antigo e só mostra a mensagem em vermelho no topo da lista).
  - `presentation/widgets/`: `dashboard_header.dart` (faixa `ink`: avatar 42
    `receber` + saudação por hora + nome + sino 44 `inkAlt` com ponto
    `#e0603c` quando há não lidas; herói "SEU SALDO ENTRE AMIGOS" 44px Space
    Grotesk branco com sinal via `MoneyText(signed: true)`; os dois cartões
    "Você deve"/"Vão te pagar" com as cores **fixas** do herói escuro do
    handoff, iguais nos dois temas, mesmo raciocínio de `StatusBadge.onDark`;
    mostra "—" enquanto o primeiro carregamento não terminou, pra não piscar
    "R$ 0,00 · Tudo em dia"), `pending_settlement_card.dart`
    (`PendingSettlementCard`: avatar 40 tingido por direção, "Pagar X"/
    "Receber de X", sub "{panela} · chave Pix cadastrada" ou "Sem chave Pix —
    cobre no grupo" em `pagar`; ações: "Copiar código Pix" primário + `check`
    44×44 quando você deve com Pix, "Pedir a chave" outline + `check` sem Pix
    (como no frame), "Lembrar" outline quando te devem; faixa `receberBg`
    "Código copiado — marque como pago quando enviar"; `check` esmaecido com
    `Tooltip` quando a panela é ambígua; e `NothingToSettleCard`, o estado
    vazio tracejado "Nada pra resolver — tudo em dia"), `open_group_card.dart`
    (`OpenGroupCard`: nome, "N pessoas · M despesas" contando **só membros
    ativos** — `GET .../members` agora inclui pendentes com `status: 0` —,
    total 16/700, linha "sobra R$ X pra você"/"você deve R$ X"/"em dia" e
    `ShareBar` de 6px com a fatia paga por pagador), `confirm_settlement_dialog.dart`
    (diálogo "Marcar como pago", padrão de `profile_dialogs.dart`),
    `dashboard_format.dart` (`greetingFor`, `formatBrl` pra texto corrido,
    `formatGroupMeta`).
  - `presentation/screens/dashboard_screen.dart` — recebe `onViewAllGroups`
    (o link "ver todas" troca pra aba Panelas; o `RootShell` é quem sabe
    trocar de aba, então passa um callback — sem `GlobalKey`/singleton);
    abrir uma panela faz `await push` + `refresh()` ao voltar; o sino abre a
    `NotificationsScreen` (1i) com `push<bool>`: ao voltar sempre `refresh()`
    (apaga o ponto do sino) e, se a tela devolveu `true` (aceitou convite de
    panela), também `context.read<GroupsListViewModel>().refresh()` — o
    viewmodel da aba Panelas mora no `RootShell`, acima da tela.
  - `Pendencia.groupId` (opcional) — `GET /api/reports/me/summary` passou a
    devolver `groupId` em cada pendência; `resolveGroupFor` acha por id
    quando ele vem (sem ambiguidade possível; id fora da lista → `notFound`)
    e só cai no casamento por `grupoNome` se vier nulo (API antiga).
  - `core/utils/pix_brcode.dart` — `buildPixBrCode(chave, nome, valor,
    cidade, txid)` gera o **"Pix Copia e Cola" estático** (BR Code EMV:
    `000201` + `26` com GUI `br.gov.bcb.pix` + chave, `52040000`, `5303986`,
    `54` valor, `5802BR`, `59` nome ≤25 sem acento, `60` cidade ≤15 —
    "BRASIL" por padrão, a API não tem cidade —, `62070503***`, `6304` +
    CRC16-CCITT-FALSE) + `crc16CcittFalse` + `isValidPixBrCode`. É o que o
    botão "Copiar código Pix" põe na área de transferência — colável direto
    no app do banco.
  - `RootShell` cria e provê o `DashboardViewModel` (via `MultiProvider`
    junto do `GroupsListViewModel`), chama `refresh()` nele quando a rota
    modal do "+" devolve `true` **e** sempre que a aba Saldo volta a ganhar
    foco (`_selectTab`) — o Início agrega dado de todas as panelas, então
    qualquer despesa/acerto feito por outra aba pode tê-lo mudado.
  - `features/groups/data/expense_aggregates.dart` (novo, helper puro):
    `sumExpenses`, `paidByPayer`, `paidSharesDesc` — `GroupsListViewModel`
    (total por panela) e `GroupDetailViewModel` (`totalNaPanela`/
    `paidByMember`) passaram a usar em vez de repetir o `fold`.
- `lib/features/notifications/` — feature completa da tela 1i ("Novidades",
  `NotificationsScreen`, aberta pelo sino do Início; substituiu o
  `PlaceholderScreen`):
  - `data/notification_models.dart` (`AppNotification` — espelha o objeto
    anônimo de `GET /api/notifications`: `id`/`type`/`message`/`isRead`/
    `createdAt`/`groupId?`/`valor?`/`grupoNome?`, os três últimos opcionais de
    verdade porque notificações antigas vêm com eles nulos; `kind`
    (`NotificationKind`) deriva do `type` **e**, no caso `payment`, da
    mensagem — ver "Armadilhas"; `impacto` = `-valor` em `newExpense` (sua
    parte aumentou) e `+valor` em `payment`; `quotedName`/`groupDisplayName`
    pra "Você entrou em X" quando `grupoNome` é nulo) e
    `data/notification_repository.dart` (`fetchNotifications(limit: 50)`,
    `fetchUnreadCount`, `markRead(ids: [...] | null)` — `null` = todas).
  - `GroupRepository.acceptInvite(groupId)` (`POST /api/groups/{id}/invite/accept`,
    aditivo na feature `groups`; `invite/decline` **não** é usado — "Depois"
    é só marcar lida, o convite continua pendente no backend).
  - `presentation/viewmodels/notifications_viewmodel.dart`
    (`NotificationsViewModel`) — carrega notificações + `GET /api/groups` em
    paralelo (a lista de panelas só tem membros **ativos**, então vira o
    gate `isPendingInvite`: `group_invite` com `groupId`, não lida e de
    panela em que você ainda não está — convite velho de panela já aceita
    não ganha "Entrar"; falha nessa chamada vira conjunto vazio, não derruba
    a tela). Expõe `sections` (HOJE / ESTA SEMANA / ANTES pelo dia **local**
    de `createdAt`, janela móvel de 7 dias — `bucketFor` em
    `notification_format.dart`; `clock` injetável nos testes), `unreadCount`/
    `subtitle` ("N não lidas" → "tudo lido"), `markRead(n)` (só o id),
    `markAllRead()` (`ids: null`), `acceptInvite(n)` (accept → mark-read do
    id, porque o backend não marca sozinho → reload silencioso →
    `groupsChanged = true`), `dismissInvite(n)` (= `markRead`) e `refresh()`
    silencioso (mesmo padrão de `DashboardViewModel`).
  - `presentation/widgets/notification_format.dart` — `highlightMessage`
    (a API manda só texto; regex simples e testada que devolve
    `List<MessageSpan>` com os nomes em 600: trecho entre aspas simples —
    **sem** as aspas, o peso substitui a pontuação —, o que vem depois do
    **último** " por ", quem vem antes de " convidou "/" aceitou " e o que
    vem depois de "solicitação de amizade de "; ponto final fica fora; sem
    casamento = um span normal) e `bucketFor`/`TimeBucket`.
  - `presentation/widgets/notification_row.dart` — `NotificationRow` (ícone
    38 radius 12 com fundo por tipo: `iaBg`+`users` convite ·
    `pagarBg`+`receipt` despesa · `receberBg`+`arrow-down-left` pagamento ·
    `receberBg`+`party-popper` encerrada · `surfaceAlt`+`user-round-check`
    amizade · `receberBg`+`user-plus` entrou · `surfaceAlt`+`bell`
    desconhecido; mensagem 13.5/500 `height 1.5` via `Text.rich`; sub 11.5
    `textMuted` = `formatRelativeTime` (reuso de `friend_format.dart`) +
    `grupoNome` quando houver; impacto `MoneyText` 13.5 `signed` à direita;
    ponto `receber` 8px quando não lida; ações "Entrar" (`AppButton` 44 +
    `check`) / "Depois" (outline) quando `pendingInvite`) e
    `UnreadNotificationCard` (borda `receber` a 35%, mesmo padrão de
    `pending_invites_card.dart`, não o `#cfe0d6` fixo do handoff).
  - `presentation/screens/notifications_screen.dart` — `ScreenHeader`
    "Novidades" + sub dinâmico + `_MarkAllButton` (40, radius 13, `inkAlt`,
    texto `#d9d6cb` fixo; só é montado quando há não lidas). Regra de
    cartões que reproduz o frame: **cada não lida vai sozinha** num
    `UnreadNotificationCard`; **lidas consecutivas dividem um `AppCard`**
    com divisórias. Tocar um item marca como lida e, com `groupId`, abre a
    `GroupDetailScreen` (refresh ao voltar); convite pendente **não** tem
    `onTap` (as ações são os botões — tocar o cartão marcaria lida e
    esconderia "Entrar", que é exatamente o que "Depois" faz). `PopScope`
    devolve `groupsChanged` também no voltar do sistema. Estado vazio
    tracejado "Nenhuma novidade por aqui" dentro do `ListView` com
    `AlwaysScrollableScrollPhysics` (pull-to-refresh funciona mesmo vazio).
- Testes em `test/`: `widget_test.dart` (RootShell isolado — troca de aba,
  modal do "+", link pro style guide; agora envolve o harness num
  `ChangeNotifierProvider<AuthViewModel>` porque a aba Perfil passou a
  depender dele, além de mockar `shared_preferences` porque as abas
  Panelas/Perfil já batem em rede de verdade via `ApiClient`),
  `auth_flow_test.dart` (AuthGate + LoginScreen com um `AuthRepository`
  fake, sem rede), `share_bar_test.dart` (regressão do bug de altura zero
  no `ShareBar` — ver "Armadilhas" abaixo), `add_expense_viewmodel_test.dart`
  (os 3 modos de divisão da 1c, sem rede) e `create_group_viewmodel_test.dart`
  (contadores/resumo, toggle, gate do botão e payload do `POST /api/groups`
  da 1h, com `FriendRepository`/`GroupRepository` fakes por subclasse),
  `plan_viewmodel_test.dart` (RF03: parse do shape real de `GET .../plan`
  — fixture copiada da API —, derivados de progresso/estouro, bloqueio de
  escrita em panela finalizada, sugerir → desmarcar/editar → aceitar em
  lote, `autoSuggest`, `parsePlanDateInput`) e os 4 casos novos de
  `add_expense_viewmodel_test.dart` (payload com e sem `itemPlanejadoId`,
  toggle do chip, plano falhando sem bloquear a tela),
  `dashboard_viewmodel_test.dart` (1a: agregação das panelas abertas — só
  não finalizadas, 3 mais recentes, membros ativos, total/saldo/fatias —,
  estado vazio e frases, sino, erro/refresh silencioso, `resolveGroupFor`
  única/ambígua/inexistente, `pixCodeFor`, `markCopied`, e o payload de
  `markAsPaid` — `groupId` resolvido, `descricao`, split `FixedAmount` — com
  fakes de `DashboardRepository`/`GroupRepository`/`ExpenseRepository`) e
  `pix_brcode_test.dart` (CRC16-CCITT-FALSE: vetor `123456789 → 29B1` e o
  exemplo canônico do manual do BCB `→ 1D3D`; estrutura EMV campo a campo,
  omissão do `54` sem valor, acento/truncamento de nome e cidade, fallback,
  `isValidPixBrCode`). `widget_test.dart` passou a esperar o herói "SEU
  SALDO ENTRE AMIGOS" na aba Saldo em vez do placeholder.
  `notifications_viewmodel_test.dart` (1i: parse do shape real com e sem os
  campos novos, `kind` por tipo + "Acerto Pix" como pagamento, agrupamento
  HOJE/ESTA SEMANA/ANTES por dia local com relógio fixo, contagem/sub,
  marcar uma/todas, erro mantendo estado, `isPendingInvite`, aceitar convite
  — accept + mark-read + reload + `groupsChanged` —, convite já resolvido
  (404), "Depois", erro/refresh silencioso e `highlightMessage` caso a caso)
  e os 3 casos novos de `dashboard_viewmodel_test.dart` (`resolveGroupFor`
  por `groupId`, id fora da lista → `notFound`, `Pendencia.fromJson` com e
  sem `groupId`).

Tudo passa em `flutter analyze` (limpo) e `flutter test` (101 testes).
Validado visualmente no emulador Android e no Chrome — login testado de
ponta a ponta contra o backend real rodando via `docker-compose.dev.yml`
(registro + login retornam JWT válido, `AuthGate` navega pro `RootShell`).
A tela 1b (`GroupDetailScreen`) foi validada de ponta a ponta contra o
backend real: registrei 2 usuários, criei uma panela com despesas via
`curl`, e conferi visualmente (screenshot da janela do Chrome de verdade,
não só o widget tree) as 3 abas, o menu "⋯", "Nova despesa" e o botão
voltar — todos os valores batendo com o que a API devolveu (ver
"Armadilhas" sobre um bug real encontrado nesse processo).

- **Identidade de inicialização (nome, ícone, splash, loader de abertura)**:
  - Nome **"Panela"** em `android:label`, `CFBundleDisplayName`/`CFBundleName`,
    `web/manifest.json` (`name`/`short_name`/`description`) e `<title>`/
    `apple-mobile-web-app-title` do `web/index.html`. `applicationId`/bundle
    id **não mudaram** (`host.panela.panela_flutter` /
    `host.panela.panelaFlutter`) — pacote pro `adb`: `host.panela.panela_flutter`.
  - Fontes em `assets/branding/` (copiadas do Expo, nada referencia fora do
    projeto): `icon_foreground.png` (= `adaptive-icon.png` do Expo, 1024²,
    transparente, marca ~424px centralizada), `app_icon.png` (gerado: marca
    do foreground ampliada 1.25× sobre `paper #f4f1ea`, opaco, 1024² — iOS,
    ícone legado Android e web) e `icon_monochrome.png` (silhueta branca do
    foreground, pro ícone temático do Android 13+).
  - `flutter_launcher_icons ^0.14.4` e `flutter_native_splash ^2.4.7` como
    **dev_dependencies**, config no fim do `pubspec.yaml`. Regerar:
    `dart run flutter_launcher_icons` e `dart run flutter_native_splash:create`.
    Ícone adaptativo: fundo `#f4f1ea`, `adaptive_icon_foreground_inset: 0`
    (o default 16% encolhia a marca, que já tem respiro no PNG, pra ~28% do
    ícone). Sobrescreve `ic_launcher` (`android: true`), não cria um
    `launcher_icon` paralelo.
  - Splash nativo: `paper #f4f1ea` / `#191a15` (escuro) com a marca
    `icon_foreground.png`, inclusive `android_12:` (ícone + cor nos dois
    temas). `NormalTheme` (fundo da janela depois do splash) aponta pra
    `@color/panela_window_background` (`values/` e `values-night/colors.xml`)
    em vez do `?android:colorBackground` branco do template.
  - `core/widgets/panela_loader.dart`: `PanelaLoader` (marca pulsando —
    porte do `PanelaLoader.tsx` do Expo, que era o único "loader animado" do
    app antigo; **o Expo não tinha animação de abertura**, só splash
    estático) e `PanelaSplashScreen` (tela cheia `paper` + loader de 176dp,
    marca ≈ 119dp = mesmo tamanho/posição da marca do splash do Android 12).
    O pulso começa em escala 1 / opacidade 1 (igual ao splash nativo) e vai
    a 0.94 / 0.7, 700ms por meia-volta, `repeat(reverse)`; parado com
    `MediaQuery.disableAnimations`. Rótulo opcional 13px `textMuted`.
  - `AuthGate` mostra `PanelaSplashScreen` no `bootstrapping` (antes era
    `CircularProgressIndicator` solto) e troca de tela com `AnimatedSwitcher`
    (fade 320ms; zero com reduzir movimento) — vale também pra login ⇄
    logout. Os demais loaders do app continuam como estavam.
  - Teste: `test/panela_loader_test.dart` (4: começa em 1/1 e pulsa; parado
    com reduzir movimento; rótulo + semântica; `AuthGate` mostra a splash
    Flutter no bootstrap e vai pro Login).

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
- **`GET /api/reports/group/{id}/simplified-transactions` não devolve
  nome** — só `TransacaoSimplificada` (`devedorId`/`credorId`/`valor`),
  não `TransacaoSimplificadaDto` (que tem `devedorNome`/`credorNome` e é
  usado só por `GET /api/reports/group/{id}/summary`, que a tela 1b não
  chama). O `SimplifiedTransaction.fromJson` inicial assumia os campos de
  nome presentes e **quebraria em runtime** (`null as String`) assim que
  a panela tivesse algum acerto pendente — só apareceu testando contra o
  backend real com uma despesa desbalanceada entre 2 usuários, não no
  `flutter analyze`/`test` (que não bate na API). Corrigido removendo os
  campos de nome do modelo; os nomes vêm de `GroupDetailViewModel.nameFor`
  (casado com a lista de membros) em vez do payload da transação. Lição:
  **sempre conferir o schema real batendo no endpoint (`curl`), nunca só
  ler o código do Controller/Service por cima** — o nome do DTO no código
  (`TransacaoSimplificadaDto`) não é o mesmo tipo que o endpoint
  efetivamente serializa.
- **`GET /api/expenses/group/{groupId}` não devolve categoria nem o
  detalhe dos `Splits` por membro** (só `participantesCount`) — não dá
  pra saber com exatidão o "impacto pessoal" de uma despesa específica
  sem um endpoint novo. `GroupExpense.impactoPessoal` (aba Despesas)
  aproxima por divisão igual (`amount / participantesCount`); o ícone de
  categoria é inferido por palavra-chave na descrição
  (`expense_format.dart`). Não é uma lacuna que valha travar a tela 1b
  por ela — só documentar a aproximação (o handoff já assume regra de
  negócio existente, não pede categoria nova).
- **`.metadata` perde as entradas `android`/`ios` da lista `migration.
  platforms`** ao rodar `flutter create . --platforms=web` num projeto
  que só tinha `root` registrado ali (não tinha `web` ainda) — o comando
  trata `--platforms` como a lista definitiva a reconciliar, não como
  "adicione isso também". Os diretórios `android/`/`ios/` em si não são
  tocados (só a lista de tracking do `flutter migrate`), mas vale
  reescrever as entradas de volta manualmente depois (feito nesta sessão)
  pra não perder o histórico de migração dessas plataformas.
- **Automação visual sem emulador/Playwright disponível na hora**: o
  `npx playwright install chromium` (~150MB) ficou preso baixando por
  &gt;25min neste ambiente (rede lenta/sandboxed) sem nunca terminar a
  tempo. Alternativa que funcionou bem e é mais rápida quando já existe
  um `flutter run -d chrome` real rodando num Windows com display: script
  PowerShell com `System.Windows.Forms`/`System.Drawing` pra
  `CopyFromScreen` (screenshot da tela toda) + `user32.dll`
  (`SetForegroundWindow`/`mouse_event`) pra clicar em coordenadas — dá pra
  logar, navegar entre abas e conferir os dados reais sem precisar de
  nenhum pacote novo. Cuidado: `Get-Process | Where MainWindowTitle -like
  "*Panela*"` pode casar com outras janelas cujo título contenha o nome
  do projeto (ex: a IDE) — filtrar por `-Name chrome` também.

- **`TextField`/`InputDecorator` dentro de um `Row` sem `Expanded` derruba a
  tela inteira em runtime** (`"An InputDecorator...cannot have an unbounded
  width"`), mas só quando aquele campo específico é alcançado — não aparece
  no `flutter analyze`/`flutter test` (nenhum teste de widget chegou a
  montar o modo Porcentagem/Valor fixo da 1c) nem no primeiro
  `flutter run` (o modo default "Igual" usa só `Text`, que não precisa de
  largura finita). Só apareceu testando visualmente contra o Chrome real ao
  trocar pra Porcentagem: a tela virava um emaranhado de exceptions
  (`RenderObject... NEEDS-LAYOUT`, `Cannot hit test a render box that has
  never been laid out`) e só um avatar sobrava na tela, sem nenhum erro
  vermelho óbvio — o log do `flutter run` (não o Chrome DevTools) tinha o
  stack trace real. `ConstrainedBox(minWidth: …)` sozinho **não** resolve
  (só define o mínimo, o máximo continua infinito vindo do `Row`); a
  correção foi envolver o campo em `IntrinsicWidth` (mesmo truque já usado
  no herói "valor total" do header, que por isso nunca teve o bug). Lição:
  **qualquer `TextField` novo dentro de uma `Row` sem `Expanded` precisa
  testar visualmente o caminho que de fato o monta**, não só rodar
  `analyze`/`test` — funciona perfeitamente para `Text`/outros widgets sem
  esse requisito de largura finita, então o padrão "funcionou pro primeiro
  caso" engana.

- **`GET /api/groups/{id}/members` só devolve membros ativos** —
  `GroupService.ObterAsync` faz `.Include(g => g.Members.Where(m => m.Status
  == MemberStatus.Active))`, então quem foi convidado pela tela 1h
  (`membrosUserIds` → `ConvidarMembroAsync` → `Member` com `Status =
  Pending` + notificação `group_invite`) **não aparece nem como pendente**
  na aba Pessoas da panela recém-criada — só depois de aceitar o convite.
  A spec desta etapa supunha que apareceria como pendente; não aparece.
  Confirmado direto no Postgres (`select ... from "Members"` mostrou a
  linha `Status=0` da Marina) e logando como ela (`GET /api/notifications`
  tem o `group_invite` da panela nova). A tela avisa com um `SnackBar` ao
  abrir a panela ("N convite(s) enviado(s) — cada pessoa entra quando
  aceitar") pra não parecer que a seleção se perdeu. Se um dia a aba
  Pessoas precisar listar pendentes, é lacuna de backend (novo parâmetro
  ou endpoint), não de tela.
- **Aba viva no `IndexedStack` não recarrega sozinha**: a lista "Panelas"
  não sabia que uma panela tinha sido criada pelo "+" (rota modal aberta
  por `RootShell`, fora da árvore da aba). Resolvido sem `GlobalKey` nem
  singleton: o viewmodel da aba sobe pro `RootShell` (`ChangeNotifierProvider
  .value`), e a rota modal completa com `true` via
  `pushReplacement(..., result: true)` — o `Future` do `push` original
  completa no momento da substituição (não quando a tela seguinte fecha),
  então o `refresh()` roda enquanto o usuário ainda está na
  `GroupDetailScreen` e a lista já está fresca quando ele volta. Padrão a
  repetir em qualquer outra rota modal que altere dado de uma aba.
- **Bug de backend encontrado, não corrigido (fora do escopo de
  `mobile-flutter`)**: avatares (`GET /avatars/{userId}.jpg`, servido por
  `app.UseStaticFiles()`) nunca ganham cabeçalho `Access-Control-Allow-Origin`,
  mesmo com `CORS_ORIGIN` não setado (política `AllowAnyOrigin` no código).
  Confirmado com `curl -H "Origin: http://localhost:9877" .../avatars/....jpg`
  — resposta 200 correta, mas sem nenhum header `Access-Control-*`. Causa:
  em `Program.cs`, `app.UseStaticFiles()` é chamado **antes** de
  `app.UseCors("DefaultCors")` — o middleware de arquivo estático já
  responde e encerra o pipeline antes do CORS entrar em ação, então a
  política nunca se aplica a esse tipo de request (só a `/api/*`, que passa
  por `MapControllers()` depois do `UseCors`). Efeito prático: quando o
  Flutter Web (`flutter run -d chrome`, origem `http://localhost:<porta>`)
  tenta desenhar a foto de perfil vinda da API (origem
  `http://localhost:8080`, porta diferente = origem diferente), o
  CanvasKit do Flutter Web busca os bytes da imagem via `fetch`/XHR pra
  decodificar — e isso *é* sujeito a CORS (diferente de uma tag `<img>`
  solta), então a promise rejeita e `Image.network` cai no `errorBuilder`
  (fallback de iniciais), mesmo com o upload/arquivo 100% corretos no
  servidor. **Não afeta Android/iOS** (CORS é imposição de navegador, não
  existe em `HttpClient` nativo) nem cenários web same-origin. Como o
  upload em si funciona (confirmei com `docker exec ... ls wwwroot/avatars`
  e `curl` direto), e a spec desta tela dizia explicitamente pra não deixar
  isso bloquear o resto, segui em frente — mas é uma correção de backend
  real (mover `app.UseCors(...)` pra antes de `app.UseStaticFiles()`) que
  vale a pena `backend-dotnet` fazer antes de qualquer deploy com frontend
  e API em origens diferentes (bem provável). Não mexi em
  `panela_backend/` pra corrigir, só documentei.

- **Chip com `Container(alignment: …)` dentro de `Wrap` estica pra largura
  toda**: o `_CategoryChip` da 1c tem `Container(height: 34, alignment:
  Alignment.center, child: Row(mainAxisSize: min))` e fica compacto porque
  mora numa `Row`, que dá largura **ilimitada** aos filhos sem `Expanded` —
  e `Container` com `alignment` só "abraça" o filho quando a constraint é
  ilimitada. Copiado pra dentro de um `Wrap` (constraints limitadas à
  largura do `Wrap`), o mesmo `Container` se expande até a largura inteira
  e cada chip vira uma linha. Só apareceu no Chrome real (o diálogo de
  envelope do RF03 abriu com 7 "chips" empilhados de ponta a ponta), não no
  `analyze`/`test`. Correção: tirar o `alignment` (o `Container` sem
  `alignment` e com filho dimensiona pelo filho). Regra: **chip pra `Wrap`
  nunca leva `alignment` no `Container`**.
- **`BadRequest("texto puro")` vira "Erro inesperado (400)" no
  `ApiClient`**: `PlanController.ChecarAcessoAsync` devolve a mensagem de
  panela finalizada como string crua (`text/plain`), não `{ "message" }`
  como o resto da API — `jsonDecode` falha, `decoded` fica `null` e a
  mensagem de negócio se perdia. `ApiClient` agora usa o corpo cru (curto,
  não-HTML, não-JSON) como mensagem nesse caso. Confirmado com `PUT
  .../plan` numa panela finalizada via PowerShell antes de codar.
- **Automação visual no Flutter Web: roda do mouse (`mouse_event`
  `MOUSEEVENTF_WHEEL`) e `{PGDN}` não rolam o `ListView`** — o canvas do
  Flutter não recebeu o scroll sintético nem com hover prévio, então
  conteúdo abaixo da dobra ficava inalcançável pelo script. Saída que
  funcionou: **`Ctrl+-` (zoom do Chrome, 2–3 vezes)** pra caber tudo na
  janela — a tela continua sendo a mesma árvore de widgets, só menor, e
  os cliques por coordenada seguem funcionando. Também: quando há **mais
  de uma janela "Panela - Google Chrome"** aberta (outra sessão/agente
  rodando o app ao mesmo tempo), filtrar por título pega a errada —
  escolher a de `StartTime` mais recente (a que o `flutter run` desta
  sessão abriu) antes de clicar em qualquer coisa, senão o script
  interage com o app de outra pessoa.

- **`PendenciaDto` não traz `groupId`, e não existe endpoint de acerto**
  (tela 1a). O "marcar como pago" do Início precisa gravar *em alguma
  panela*, mas a pendência só tem `grupoNome`. Solução client-side:
  `DashboardViewModel.resolveGroupFor` casa o nome com as panelas
  **abertas** de `GET /api/groups` (o resumo ignora finalizadas, então elas
  não entram na disputa); nome repetido entre panelas abertas = `ambiguous`
  → `check` esmaecido com tooltip e `SnackBar` "panela ambígua", sem gravar
  nada. O acerto em si é uma **despesa-transferência** via `POST
  /api/expenses` (pagador = você, `descricao` "Acerto Pix → {nome}", `valor`
  = pendência, um único split `FixedAmount` inteiro pro credor) — no
  `CalculationService` isso soma `+valor` pra você e `-valor` pro credor e
  zera o par (confirmado na API real: `/balances` foi a `0.00/0.00` e o
  resumo a zero). **Efeito colateral documentado**: a transferência conta
  como despesa da panela — "N despesas" e o "TOTAL NA PANELA" sobem pelo
  valor do acerto (o Churrasco foi de 7/R$ 1.670 pra 8/R$ 2.180 durante o
  teste). É lacuna de backend, não de tela: o ideal é `PendenciaDto` expor
  `groupId` **e/ou** um endpoint de acerto (`POST /api/groups/{id}/settle`)
  que não polua a lista de despesas. Fica pra `backend-dotnet`.
  **Atualização (1i)**: a lacuna do `groupId` foi fechada no backend em
  sessão separada — `PendenciaDto` agora traz `GroupId` e
  `Pendencia.groupId`/`resolveGroupFor` já o usam primeiro (o casamento por
  nome ficou só como fallback). O endpoint de acerto que não vire despesa
  continua em aberto.
- **O `group_invite` não é marcado como lido pelo backend ao aceitar/recusar
  o convite** (`GroupService.AceitarConviteAsync` só muda o `Member.Status`
  e notifica os outros com `member_joined`) — e o convite velho fica na
  lista pra sempre como "não lido". Sem tratar isso, a 1i mostraria
  "Entrar"/"Depois" em convites já aceitos (a Marina tinha os de "Viagem" e
  "Churrasco de formatura", ambos já aceitos há horas), e "Entrar" neles
  devolve `404 { message: "Convite não encontrado" }`. Dois cuidados no
  viewmodel: `acceptInvite` chama `mark-read` do id logo depois do accept;
  e `isPendingInvite` cruza com `GET /api/groups` (que lista só panelas em
  que você é membro **ativo**, ver `GroupService.ListarAsync`) — convite de
  panela que já está nessa lista não ganha botões. Se a lista falhar, o
  gate abre e o pior caso é a mensagem da API num `SnackBar`.
- **"Pagamento" não existe como tipo de notificação** — o acerto Pix do
  Início (1a) é gravado como despesa (ver acima), então o credor recebe um
  `new_expense` normal com `valor` = a transferência inteira e mensagem
  `Nova despesa em '{panela}': Acerto Pix → {nome} por {pagador}`. A spec
  dizia "se a `message` começar com 'Acerto Pix'", mas a mensagem inteira
  começa com "Nova despesa em" — quem começa com "Acerto Pix" é a
  **descrição** (o trecho depois de `': `). `AppNotification.isPixSettlementMessage`
  olha esse trecho; qualquer outra despesa (ex: "Pix do bar") continua
  `newExpense`. Enquanto o backend não tiver um tipo próprio (ou endpoint de
  acerto), é essa heurística que decide `arrow-down-left` + `+R$` verde.
- **`createdAt` da notificação vem em UTC** e o agrupamento HOJE / ESTA
  SEMANA precisa comparar **dia do calendário local** (`toLocal()`), não
  24h corridas — uma despesa lançada 23:30 de ontem é "ESTA SEMANA" mesmo
  há 2 horas, e uma de `2026-09-18T00:41Z` é 21:41 do dia 17 no fuso de
  Brasília. Coberto por `bucketFor` + teste com relógio fixo (`clock`
  injetado no viewmodel).
- **`MoveWindow` com altura menor que a atual não "pegou"** desta vez
  (a janela do Chrome insistiu em 520×1100, maior que a área útil de 1040px
  — barra de abas escondida atrás da taskbar), mesmo com `ShowWindow(SW_RESTORE)`
  + `SetProcessDPIAware()` de sessões anteriores. Saída que funcionou sem
  brigar com o Chrome: **mover a janela pra cima** (`MoveWindow(40, -120,
  …)`, topo fora da tela) e recortar o screenshot à área visível
  (`CopyFromScreen` a partir de `y = 0`). Os cliques continuam relativos ao
  canto da janela, então `y_clique = y_na_imagem + 120`. Também: a janela
  "Revisão de Banca Panela" (IDE/usuário) tem "Panela" no título — filtrar
  por `"Panela - Google Chrome"` exato ou `localhost:<porta>`, nunca `*Panela*`.
- **`[byte] -shl 8` em PowerShell 5.1 dá `0`** (o resultado é truncado pro
  tipo do operando esquerdo) — um CRC16 "independente" escrito em PowerShell
  pra conferir o BR Code copiado deu `4D66` em vez de `3664` por causa disso,
  não por erro no Dart (o vetor `123456789 → 29B1` e o exemplo do BCB já
  passavam). Com `[int]$b` os dois batem. Lição: ao usar um segundo
  implementador como árbitro, rodar o vetor clássico nele **antes** de
  desconfiar do código sob teste.
- **Automação visual: `MoveWindow`/`GetWindowRect` só ficam coerentes com
  `SetProcessDPIAware()`** no processo PowerShell (tela 1920×1080 com 125%
  de escala): sem isso o primeiro `MoveWindow(430×900)` virou uma janela de
  516×1100 (maior que a tela, tab bar escondida atrás da barra de tarefas) e
  o segundo redimensionamento foi ignorado. Chamar `SetProcessDPIAware()`
  logo no início do script resolve — coordenadas de clique e screenshots
  passam a ser em pixels físicos, e 520×980 em `y=0` cabe inteiro.
- **`flutter run -d chrome` abre o Chrome com um perfil temporário novo a
  cada execução** — `shared_preferences` na web é `localStorage`, então
  **sessão e `theme_mode` somem quando o `flutter run` é reiniciado**
  (não quando a aba é recarregada). Um script de automação que assume
  "continua logado" depois de matar/relançar o `flutter run` clica tudo em
  cima da tela de login sem perceber — sempre tirar um screenshot logo
  depois do relançamento antes de encadear cliques. Também: como o
  processo de fundo não aceita `r`/`R` no stdin, a forma prática de ver
  uma mudança de código foi matar o `dartvm` que escuta na porta
  (`Get-NetTCPConnection -LocalPort 9881 -State Listen`) e relançar.
- **`powershell -Command "..."` chamado do Bash**: o Bash expande `$c`,
  `$p` etc. antes do PowerShell ver a string, e o erro que sobra é um
  `ParserError` confuso ("Condição ausente na instrução if"). Pôr o
  trecho num `.ps1` no scratchpad e chamar com `-File` resolve.
- **Tema escuro — o que precisou de correção (nada disso aparece no
  `analyze`/`test`, só olhando)**: (1) `receber` escuro (`#4ec294`) como
  **preenchimento** com texto/ícone claro por cima — botão primário,
  avatar "Você"/do header do Início, botão `user-plus` de Amigos, checkbox
  marcado — fica em ~1.9:1; o frame 1d mantém `#0e6b4d` nesses casos, daí
  o token `receberSolid`. **`receber` continua sendo a cor de texto/valor/
  borda/ícone** — só o preenchimento muda. (2) `AppButton.dark` (`ink`
  `#0f100c`) some sobre `paper`/`surface` no escuro ("Nova despesa",
  "Abrir panela") — borda `lineStrong` só no escuro. (3) Faixa `ink` vs
  `paper` (`#0f100c` vs `#191a15`) sem separação — `inkEdge` do frame 1d.
  (4) Botão de câmera do Perfil usava `paper` como "fundo claro sobre ink"
  — no escuro `paper` é escuro e o botão sumia; o frame fixa `#f4f1ea`, que
  é `textOnInk`. Regra: **qualquer "cor clara fixa sobre a faixa `ink`" é
  `textOnInk`, nunca `paper`/`surface`**. (5) Rampa `share[]` escura
  terminava em `#17352a`/`#102019` ≈ cor do cartão — últimos segmentos do
  `ShareBar` e avatares de "Quem pagou o quê" sumiam. (6) `SnackBar`
  Material padrão no escuro sairia com a paleta derivada da seed
  (lilás) — `snackBarTheme`/`dialogTheme`/`bottomSheetTheme`/`tooltipTheme`
  agora vêm dos tokens. O que **não** mudou de propósito: header `ink`,
  os dois cartões do herói da 1a, chip "Aberta"/`StatusBadge.onDark`,
  `_SearchBar`/`_MarkAllButton`/ícones `#d9d6cb` sobre ink, `#82857a` do
  1e, sublinhado `#4ec294` dos heróis editáveis (1c/1h) e os fixos de
  `PlanHeader` — todos "sobre ink", iguais nos dois temas.

- **Identidade de inicialização — o que pegou**: (1) `flutter_launcher_icons`
  com `android: "nome"` cria um ícone **paralelo** e troca o
  `android:icon` do manifesto, deixando o `ic_launcher` do template órfão —
  use `android: true`. (2) `adaptive_icon_foreground_inset` default (16%)
  encolhe de novo um foreground que já vem com respiro (o do Expo) — `0`.
  (3) `flutter_native_splash` **reformata o `Info.plist` inteiro**
  (indentação), por isso o diff dele é grande; o conteúdo real que mudou foi
  `UIStatusBarHidden`/nome. (4) Os PNGs do Expo: `icon.png` e
  `adaptive-icon.png` 1024² (ok), `panela_icon_sem_fundo_sem_escrita.png`
  500² (só usado dentro do app, no loader/login), `splashscreen_logo.png`
  **208×154 com sombra** — pequeno demais pra splash, por isso o splash usa
  o foreground 1024². `icon.png` tem fundo **branco opaco** (não dá pra só
  trocar a cor de fundo sem halo) — o `app_icon.png` foi recomposto a partir
  do foreground transparente. (5) O bootstrap da sessão é só uma leitura do
  `shared_preferences` (milissegundos) — num cold start real o
  `PanelaLoader` mal aparece; pra validar no emulador foi preciso um
  `Future.delayed` **temporário** no `_bootstrap` (removido). Não deixar
  atraso artificial no código. (6) O splash nativo segue o tema do **SO**;
  se o usuário escolheu tema claro no app com o SO escuro (ou vice-versa),
  a troca splash → primeiro frame inverte a cor — não tem como o splash
  nativo ler o `shared_preferences` do Flutter. (7) Validação com `adb`
  no Git Bash: `MSYS_NO_PATHCONV=1` é necessário pros caminhos do device
  (`/sdcard/...`), mas quebra o caminho do host no `adb pull` — use caminho
  Windows (`C:\...`) no destino. Capturas em rajada saem melhor com o loop
  **dentro** do device (`adb shell 'monkey ...; for i in ...; do screencap
  -p /sdcard/s$i.png; done'`) do que com `adb exec-out` repetido.
- **Status bar escura sobre a faixa `ink` no tema claro (achado, não
  corrigido)**: no Android, com o SO em tema claro, os ícones/relógio da
  status bar ficam **escuros** em cima do herói `ink` do Login (e
  provavelmente dos outros headers `ink`) — quase invisíveis. Não aparece
  no Chrome (não tem status bar). Correção provável: `AnnotatedRegion<
  SystemUiOverlayStyle>` com ícones claros nas telas de header `ink` (ou
  `appBarTheme.systemOverlayStyle` global). Ver captura
  `imagens/testes_realizados_pela_ia/branding/04_login_claro_apos_fade.png`.

## Onde paramos

**Mais recente (24/11, versão 1.3.0)**: editar despesa (pedido da banca),
ver a seção "Editar despesa" no fim deste arquivo. APK e commit ficaram com
o autor.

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
+ `ReportsController`. Os outros 2 itens da seção "Lacunas de backend" do
handoff README também já foram fechados em sessões seguintes (saldo por
amigo em `GET /api/friends/list` antes da 1e; `valor`/`grupoNome` na
notificação antes da 1i) — as 3 lacunas originais estão resolvidas.

**Concluído**: tela de Login/Registro (1g) — `LoginScreen` + `AuthViewModel`
+ `AuthRepository`/`TokenStorage` + `AuthGate`. Testado de ponta a ponta
contra o backend real (Docker): registro e login retornam JWT, sessão
persiste via `shared_preferences`, `AuthGate` decide `LoginScreen` vs
`RootShell`. Botão "Sair" na aba Perfil (temporário, até essa tela ser
implementada de verdade) pra poder retestar o fluxo.

**Concluído**: tela "Panela aberta" (1b) — `GroupDetailScreen` +
`GroupHeader` + `GroupSummaryTab`/`GroupExpensesTab`/`GroupPeopleTab` +
`GroupDetailViewModel`/`GroupRepository`. De 6 abas (RN antigo) pra 3
(Resumo, Despesas, Pessoas), como pede o handoff. Decisões tomadas:

- **`ApiClient` compartilhado** (`lib/core/network/api_client.dart`) —
  criado como o handoff sugeria, em vez de repetir o padrão do
  `AuthRepository` em cada feature. Anexa `Authorization: Bearer <token>`
  a partir de `TokenStorage` em toda chamada; qualquer feature futura que
  precise de dado autenticado deve usar este cliente (via um
  `XxxRepository` próprio, como `GroupRepository`), não reinventar.
- **`GroupsListScreen` funcional, mas não é uma das 9 telas do handoff**
  (confirmado: não tem frame em `Panela Redesenho.dc.html`) — virou uma
  lista simples (cards `AppCard` com nome + `StatusBadge` + total via
  `MoneyText`) só pra dar acesso de verdade à 1b a partir do app rodando,
  puxando `GET /api/groups` real. Não é a versão final dessa tela (não
  está na ordem sugerida do handoff — ficará provisória até o handoff
  ganhar um frame pra ela, se algum dia ganhar).
- **Config/Resumo-PDF/Convidar** (menu "⋯" do header) e o botão de
  compartilhar (`share-2`) da barra de ação ficaram como placeholder —
  cada um navega pra um `PlaceholderScreen` (ou mostra um `SnackBar` no
  caso do compartilhar), como a spec desta etapa autorizava
  explicitamente. Mesma coisa pro card "Planejar com IA" e o rodapé
  "Convidar para a panela" da aba Pessoas.
- **Duas aproximações client-side por lacuna real de backend** (não
  bloqueiam a tela, mas valem nota pra quem for construir 1c/1d por
  cima): "sua parte" do header é derivada (`totalPago - saldo`, os dois já
  vêm de endpoints existentes) em vez de vir pronta de um campo da API; o
  "impacto pessoal" de cada despesa (aba Despesas) assume divisão igual
  entre os participantes porque `GET /api/expenses/group/{id}` não expõe
  o detalhe dos `Splits`. Ver "Armadilhas" para os detalhes e o porquê de
  não ter sido necessário mexer no backend por causa disso.
- **`MemberAvatar` e `DashedBorder` viraram componentes de `core/widgets/`**
  (não específicos da feature `groups`) porque o próprio handoff já lista
  `MemberAvatar` como componente a atualizar/reaproveitar em várias telas
  futuras (1c, 1e, 1f, 1h), e a borda tracejada se repete dentro da
  própria 1b (bloco de IA + "Convidar para a panela").

Validado de ponta a ponta contra o backend real (`docker-compose.dev.yml`):
registrei 2 usuários e uma panela com 3 despesas via `curl`, conferi que
os JSONs batem com os modelos Dart campo a campo, e vi a tela renderizar
de verdade numa janela do Chrome real (login → Panelas → abrir a panela →
alternar as 3 abas → menu "⋯" → Nova despesa → voltar). Encontrei e
corrigi em cima disso um bug real de schema (ver "Armadilhas" —
`simplified-transactions` não devolve nome).

**Concluído**: tela "Nova despesa" (1c) — `AddExpenseScreen` +
`AddExpenseViewModel` + `ExpenseRepository`/`ExpenseSplitInput` + os 3
widgets (`ExpenseHeader`/`ExpenseDescriptionCard`/`ExpenseSplitCard`).
Substituiu o placeholder anterior mantendo a assinatura do construtor
(`groupId`/`groupName`), então `GroupDetailScreen` não precisou mudar a
forma como abre a rota — só passou a tratar o retorno (`pop(true)` recarrega
despesas/resumo). Os 3 modos de divisão (Igual, Porcentagem, Valor fixo)
foram validados de ponta a ponta contra o backend real
(`docker-compose.dev.yml`, usuários `gabriel_test1@example.com`/
`marina_test1@example.com` na panela "Churrasco de formatura"): criei uma
despesa em cada modo pelo Chrome de verdade e conferi
`GET /api/reports/group/{id}/balances` depois de cada uma — os saldos
bateram exatamente com o esperado nos 3 casos (confirma que `shareValue`
sai sempre em reais, inclusive no modo Porcentagem, que é o achado mais
importante da spec desta tela). Decisões tomadas:

- **Interpretação do "restante"** (a spec do handoff é ambígua sobre o
  que exatamente dispara `fecha em R$ X` verde vs `faltam R$/％ X`
  vermelho): implementei como `total - alocado` — positivo (falta
  atribuir ou já fechou) sempre verde "fecha em R$ {restante}"; negativo
  (a soma das cotas passou do total) vermelho "faltam R$ {excesso}" ou
  "faltam {excesso}%" no modo Porcentagem. `canSubmit` só libera dentro de
  1 centavo de tolerância. Validado visualmente (screenshots) nos 3 modos.
- **Categoria dos chips é só UI local** (como a aba Despesas de 1b): tocar
  um chip preenche a descrição com um rótulo padrão ("Churrasco",
  "Bebidas", "Mercado"); o chip "ativo" é inferido da descrição atual via
  `iconForExpense` (mesma função de `expense_format.dart`, reaproveitada
  em vez de duplicada).
- **Splits sempre explícitos** (nunca omitidos pra API dividir sozinha),
  mesmo no modo Igual — o auto-split do backend (`ExpenseService.
  CriarAsync` quando `splits` vem nulo) conta *todos* os membros do grupo,
  não só os ativos, o que poderia divergir do que a tela mostra. Ver
  "Armadilhas" no `ExpenseService` (ligado ao achado de `shareValue`) já
  documentado no início desta seção do handoff.
- **Arredondamento**: divisão "Igual" distribui o resto dos centavos nos
  primeiros membros da lista; `submit()` sempre reconcilia o último
  membro pra soma enviada bater exato com o total, mesmo que o usuário
  tenha digitado algo com até 1 centavo de folga (tolerância só pra
  habilitar o botão, nunca pro payload real).
- Teste novo (`test/add_expense_viewmodel_test.dart`) cobre os 3 modos com
  repositórios fake (sem rede) — 15 testes no total agora.

**Concluído**: tela "Amigos" (1e) — `FriendsScreen` + `FriendsViewModel` +
`FriendRepository`/`Friend`/`FriendRequestInfo` + `FriendRow`/
`PendingInvitesCard`/`SendInviteDialog`. Antes desta tela, fechei a
lacuna de backend nº 2 do handoff README ("saldo por amigo"): `AmigoDto`
e `FriendService.ObterAmigosAsync` (`panela_backend/`) ganharam
`chavePix`, `saldo` (agregado por transações simplificadas de todas as
panelas em comum não finalizadas, mesma convenção de sinal de
`SaldoConsolidadoDto`: positivo = amigo deve, negativo = você deve) e
`panelasJuntas` (contagem histórica, inclui finalizadas) — evita N+1 de
`GET /api/reports/group/{id}/balances` por amigo no cliente. Decisões
tomadas:

- Header mostra "{N} pessoas · {M} com conta aberta" (`M` = amigos com
  `saldo != 0`); busca é só filtro local por nome/e-mail, sem endpoint
  novo.
- Separação "CONTAS ABERTAS"/"EM DIA" é puramente `saldo != 0` — não
  existe um terceiro estado no backend, então não criei um pra tela.
- "Pagar com Pix" copia a chave Pix do amigo pra área de transferência
  (`Clipboard.setData` + `SnackBar`) em vez de gerar BR Code/QR — fora do
  escopo declarado das 9 telas (`utils/pix.ts` do handoff original não
  tem frame dedicado). "Cobrar" e "Ver contas" também ficaram como
  `SnackBar`/`PlaceholderScreen`, mesma lógica de placeholder pontual já
  usada em 1b pro menu "⋯"/compartilhar.
- Convite enviado via `showSendInviteDialog` (diálogo simples de e-mail,
  não uma tela dedicada) chamando `POST /api/friends/send-request`;
  aceitar/recusar chamam `PUT /api/friends/requests/{id}/accept|reject` e
  recarregam a lista (`FriendsViewModel.load()`), disparando a faixa
  "{nome} agora está na sua lista" por alguns segundos ao aceitar.

Validado de ponta a ponta contra o backend real: o par
`gabriel_test1@example.com`/`marina_test1@example.com` já tinha saldo
agregado de 2 panelas (uma finalizada) — `GET /api/friends/list` bateu
exatamente com `GET /api/reports/group/{id}/balances`. Criei um terceiro
usuário, mandei um convite e testei o fluxo completo numa janela do
Chrome real (screenshot): convite pendente → Aceitar → faixa de
confirmação → lista recarrega (2 pessoas) → novo amigo aparece em "EM
DIA" com "Nenhuma panela juntos ainda" e R$ 0,00. `flutter analyze`
limpo, `flutter test` com os 15 testes existentes passando (nenhum teste
novo específico desta tela — a lógica de agregação mora no backend, já
coberta pela validação manual acima).

**Concluído**: tela "Perfil" (1f) — `ProfileScreen` + `ProfileViewModel` +
`ProfileRepository`/`ProfileSummary` + `ProfileHeader`/`PixCard`/
`SettingsList`/`AccountCard`/`profile_dialogs.dart`. Substituiu o
placeholder anterior (botão "Sair" + link do style guide), mantendo os
dois — "Sair" virou a ação do header da tela de verdade (spec), o link do
style guide virou um rodapé discreto sempre visível. Não precisou de
nenhuma lacuna de backend nova: `UserDto`/`ProfileSummaryDto` e o endpoint
`GET /api/reports/me/profile-summary` já existiam prontos antes desta
sessão. Decisões tomadas:

- `AuthViewModel.updateSession`/`updateUser` (novos) fecham o ciclo de
  "editar perfil sem deslogar" — `PUT /api/auth/profile` devolve token +
  usuário novos (usados por `updateSession`), `PUT /api/auth/password` só
  confirma sucesso (então `updateUser` mantém o token atual e aproxima
  `passwordChangedAt` como `DateTime.now()` localmente, até o próximo
  login trazer o valor exato do backend).
- Header omite o botão de voltar (spec autorizava "decisão sua" — esta é
  uma aba raiz do `RootShell`, sem tela anterior no fluxo normal).
- Troca de foto implementada de ponta a ponta (não virou placeholder):
  `image_picker` com `ImageSource.gallery`, upload via
  `POST /api/auth/profile/photo` (multipart). Ver "Armadilhas" abaixo
  sobre um bug real de CORS no backend que impede a foto de aparecer
  quando o Flutter Web e a API estão em origens diferentes — o upload em
  si funciona (confirmado via `docker exec`/`curl`), só a exibição no
  Chrome é afetada; Android/iOS não são afetados (CORS é regra de
  navegador, não existe em cliente HTTP nativo).
- "Tema escuro" ficou com o switch sem efeito nesta etapa (`SnackBar` "em
  breve") — ligado na etapa do tema escuro, ver o fim desta seção.
- `AppInput` ganhou um parâmetro `enabled` (novo, reaproveitável) pro
  campo de e-mail somente-leitura no diálogo "Nome e e-mail".

Validado de ponta a ponta contra o backend real (Docker, usuário
`gabriel_test1@example.com`/`senha123`): login → aba Perfil → stats
batendo com `GET /api/reports/me/profile-summary` (2 panelas, R$ 1.390,00
movimentados, 2 amigos) → editei a chave Pix (diálogo → `PUT
/api/auth/profile` → sessão atualizada ao vivo, sem deslogar) → editei o
nome (idem, avatar de iniciais mudou de "GB" pra "GT" e voltou) → troquei
a senha (diálogo → `PUT /api/auth/password` → "Senha" passou a mostrar
"Alterada agora"/"Alterada há 2 min" em logins seguintes, confirmado
tentando logar com a senha nova via `curl` antes de reverter) → testei
upload de foto (seletor de arquivo nativo do Chrome abriu de verdade,
arquivo chegou em `wwwroot/avatars/{userId}.jpg` no container, confirmado
por `docker exec`) → "Sair" voltou pro `LoginScreen` (`AuthGate`). Todas
as evidências foram screenshots reais da janela do Chrome (mesmo processo
de automação via PowerShell/`user32.dll` já documentado abaixo), não só
inspeção de widget tree.

**Concluído**: tela "Nova panela" (1h) — `CreateGroupScreen` +
`CreateGroupViewModel` + `GroupRepository.createGroup` +
`CreateGroupHeader`/`CreateGroupDescriptionCard`/`CreateGroupPeopleCard`.
Substituiu o placeholder mantendo a abertura como rota modal
(`fullscreenDialog: true`) pelo "+" do `RootShell`. Não precisou de
nenhuma lacuna de backend: `POST /api/groups` já aceitava
`membrosUserIds` e `GET /api/friends/list` já existia. Decisões tomadas:

- Lista de pessoas selecionáveis = amigos (`FriendRepository.fetchFriends`
  reaproveitado da 1e). "Você" é fixo/marcado/não clicável e o backend
  já torna o criador membro ativo, então nunca vai no payload.
- Sublinhado do nome na largura toda (como o `.dc.html` da 1h), não
  abraçando o texto como o "VALOR TOTAL" da 1c — por isso o campo fica
  direto na `Column` e não precisou do `IntrinsicWidth` (ver "O que já
  existe"). Hint do campo é o exemplo do frame ("Churrasco do fim de
  semana").
- "Convidar por e-mail" reusa `showSendInviteDialog` (generalizado pra
  receber um callback em vez do `FriendsViewModel`) e manda **convite de
  amizade**; o texto do diálogo e o `SnackBar` de sucesso deixam claro que
  a pessoa só aparece na lista depois de aceitar — não é "adicionar à
  panela".
- Ao salvar: `pushReplacement` pra `GroupDetailScreen` com `result: true`
  → `RootShell` recarrega a aba Panelas (viewmodel hoisted, ver
  "Armadilhas"). `SnackBar` "Panela aberta. N convite(s) enviado(s) — cada
  pessoa entra quando aceitar" só quando alguém foi marcado, porque a aba
  Pessoas não lista pendentes (ver "Armadilhas").
- Erro ao carregar amigos fica inline no cartão (com "Tentar de novo") e
  não bloqueia o botão — dá pra abrir a panela só com você.

Validado de ponta a ponta contra o backend real (Docker, usuário
`gabriel_test1@example.com`, que tem 2 amigos): login → "+" → tela
renderizou igual ao frame 1h (header, cartão Descrição, "Você" +
2 amigos vindos de `GET /api/friends/list`, rodapé) → digitei nome e
descrição, marquei a Marina (contador "2 pessoas", resumo "Você + 1
pessoa · divisão igual entre 2", botão habilitou) → "Abrir panela" →
caiu na `GroupDetailScreen` da panela certa → `GET /api/groups` passou a
listar "Sitio do Leo" com a descrição digitada, e no Postgres a Marina
tem `Members.Status=0` + notificação `group_invite` → voltar → aba
Panelas já mostrava a panela nova (3 cards), sem pull-to-refresh. Repeti
com "Segunda panela" marcando o outro amigo: `SnackBar` de "1 convite
enviado" apareceu sobre a panela aberta e a lista voltou com 4 cards.
Diálogo "Convidar por e-mail" testado nos dois caminhos (abre com o texto
de amizade; e-mail de quem já é amiga devolve a mensagem de negócio da API
inline). Chrome estava em tema escuro do sistema, então as capturas saíram
com `AppColors.dark` — mesmo layout, tokens equivalentes. Evidências:
screenshots reais da janela do Chrome (mesma automação PowerShell das
telas anteriores; desta vez precisou de `ShowWindow(SW_RESTORE)` antes do
`MoveWindow`, porque janela maximizada ignora o redimensionamento).
`flutter analyze` limpo, `flutter test` com 23 testes (8 novos).

**Concluído**: **RF03 — planejamento prévio (evento, orçamento e
responsabilidades), ponta a ponta** (backend já estava em `main`; esta
sessão fez a parte Flutter): feature `lib/features/planning/`
(`PlanScreen` + `PlanViewModel` + `PlanRepository`/`plan_models.dart` + 8
widgets), card "Orçamento" e "Planejar com IA" de verdade no Resumo da 1b,
"Vincular a um envelope" na 1c e a tag "envelope: X" na aba Despesas. Ver
"O que já existe" pra o detalhe arquivo a arquivo. Decisões de layout (a
tela não tem frame no handoff):

- Header = `ScreenHeader` ("Planejamento" + nome da panela) com o herói
  "PLANEJADO · REALIZADO" em `bottom`, mesmo desenho do "TOTAL NA PANELA ·
  SUA PARTE" da 1b; REALIZADO em verde fixo do tema escuro sobre `ink` se
  ≤ planejado, terracota se estourou, neutro quando não há nada planejado
  (não faz sentido "estourar" R$ 0).
- Corpo = 4 blocos em `AppCard`/`DashedBorder` na ordem Evento → Envelopes
  → IA → Por categoria; o estado vazio de "Envelopes" aponta pro bloco de
  IA logo abaixo. Barras de progresso são um `PlanProgressBar` novo
  (trilho + preenchimento realizado/previsto, `receber`/`pagar`), não o
  `ShareBar` (que é participação relativa entre partes, semântica
  diferente).
- Edição por diálogo (padrão `profile_dialogs.dart`), não por tela cheia.
  Data/hora do evento são campos de texto `dd/mm/aaaa` + `hh:mm` (o
  projeto não tem `flutter_localizations`; o `showDatePicker` do Material
  sairia em inglês). Valor sempre com `CentsInputFormatter` via o novo
  `AppInput.inputFormatters`.
- Categoria é fixa (7 chaves do backend); os ícones das 3 primeiras são os
  mesmos dos chips da 1c/`iconForExpense`. "Sem responsável" é um chip ao
  lado dos membros ativos (`GroupRepository.fetchMembers` filtrado por
  `isActive`), e `PUT .../items/{id}` com `responsavelUserId: null` remove.
- IA: `descricaoEvento` = nome da panela, `contextoAdicional` = descrição
  da panela — sem pedir texto extra. Sugestões chegam todas marcadas, com
  valor editável; "Adicionar N itens" faz um único `POST .../items/bulk`
  só com as marcadas; `fonte == "fallback"` mostra "sugestão padrão (IA
  indisponível)" discreto (no dev não há chave de IA, então é sempre esse
  caminho).
- Card "Orçamento" do Resumo: linha de detalhe "N envelopes · estourou em
  {categoria}" quando alguma categoria passou do previsto; "· passou do
  teto" quando só o total passou do `orcamentoTotal` (o excesso veio de
  despesas sem envelope); "· dentro do previsto" caso contrário. Sem plano
  nem itens vira o CTA tracejado "Planejar esta panela".
- Na 1c, escolher um envelope com a descrição vazia preenche a descrição
  com a do envelope (decisão local; o usuário pode sobrescrever). Sem
  envelopes na panela a seção nem é montada.
- Panela finalizada: `PlanViewModel.readOnly` desabilita todos os botões e
  a tela mostra um banner com o motivo; qualquer escrita devolve o motivo
  sem bater na API (o backend também rejeitaria, com 400 `text/plain` —
  ver "Armadilhas").

Validado de ponta a ponta contra o backend real (container
`panela-api-dev`, usuário `gabriel_test1@example.com`), com screenshots
reais da janela do Chrome (`flutter run -d chrome --web-port=9877` +
automação PowerShell, ver "Armadilhas" sobre zoom e janela certa) e
conferindo a API depois de cada escrita: Resumo da "Churrasco de
formatura" com o card Orçamento ("ESTOUROU", R$ 1.290 de R$ 1.200 do
plano semeado pelo teste do backend) → `PlanScreen` populada (evento,
"Bebidas (editado)" com responsável "Você") → editar evento (local, hora
18:00, teto 1.500 → `PUT` confirmado, REALIZADO virou verde) → "Adicionar
item" com responsável Marina (`POST .../items`, "2 itens · R$ 750,00") →
"Sugerir itens com IA" (fallback, 5 itens, aviso discreto) → desmarcar
"Transporte", editar "Comida" pra 250 → "Adicionar 4 itens" (`bulk`; API
listou os 6 itens) → voltar: card Orçamento recarregou sozinho ("R$ 1.290
de R$ 1.500 · 6 envelopes · dentro do previsto") → Nova despesa: seção de
envelopes com 6 chips, escolher "Carne e carvao" preencheu a descrição e
ativou o chip "Carne", R$ 380 → salvar (`itemPlanejadoId` confirmado no
`GET /api/expenses/group/{id}`) → aba Despesas com a tag "envelope: Carne
e carvao" → `GET .../plan` com `valorRealizado` 380/450 no envelope. A
panela "Viagem" (finalizada) foi validada no modo somente leitura, e
"Sitio do Leo" (vazia) no CTA "Planejar esta panela" + IA. Dois bugs
reais só apareceram no Chrome e foram corrigidos (chips esticados no
`Wrap`, `text/plain` 400 — ver "Armadilhas"). `flutter analyze` limpo,
`flutter test` com 41 testes (18 novos).

**Concluído**: tela "Início / Saldo" (1a) — `DashboardScreen` +
`DashboardViewModel` + `DashboardRepository`/`dashboard_models.dart` +
`DashboardHeader`/`PendingSettlementCard`/`OpenGroupCard`/
`showConfirmSettlementDialog` + `core/utils/pix_brcode.dart`. Substituiu o
placeholder da aba Saldo; `RootShell` passou a hospedar o viewmodel (como
já fazia com a aba Panelas) e a expor a troca de aba pro link "ver todas".
Não precisou de lacuna de backend nova: `GET /api/reports/me/summary`
(fechada em sessão anterior), `GET /api/groups*`, `GET /api/expenses/group/*`,
`GET /api/reports/group/*/balances` e `GET /api/notifications/unread-count`
já existiam. Decisões tomadas:

- **"Marcar como pago" = despesa-transferência** (`POST /api/expenses`,
  split `FixedAmount` único pro credor) com diálogo de confirmação antes de
  gravar; **`groupId` resolvido por `grupoNome`** entre as panelas abertas,
  ambiguidade desabilita o `check`. Ver "Armadilhas" — é a lacuna de backend
  que esta tela deixa registrada (expor `groupId` na pendência e/ou endpoint
  de acerto que não vire despesa).
- **"Copiar código Pix" copia um BR Code estático de verdade** ("Pix Copia
  e Cola", `core/utils/pix_brcode.dart`), não só a chave — cidade fixa
  "BRASIL" (a API não guarda cidade), txid `***`, valor da pendência já
  preenchido. Testado contra o exemplo canônico do manual do BCB e conferido
  no Chrome real (texto copiado começa com `000201` e termina em `6304` +
  CRC, recomputado por um segundo implementador).
- Sem chave Pix cadastrada, o botão primário vira "Pedir a chave" outline
  (como no frame) + `check`, ambos `SnackBar`/acerto; "Lembrar" (te devem) e
  "Pedir a chave" são só `SnackBar`, como "Cobrar" na 1e — não existe
  endpoint de lembrete.
- **Panelas abertas limitadas a 3** (não finalizadas, mais recentes) pra
  conter o N+1 de membros/despesas/saldos; "ver todas" leva pra aba Panelas.
  "N pessoas" conta só `status == 1` (a lista de membros agora traz
  pendentes).
- `refresh()` é silencioso quando já há dado (sem voltar a `loading`): é o
  que roda no pull-to-refresh, ao voltar de qualquer `push` da tela, quando
  o "+" cria uma panela e **sempre que a aba Saldo ganha foco** — o Início
  agrega tudo, então é a aba que mais fica desatualizada por ação alheia.
- O sino abre um `PlaceholderScreen` "Novidades" até a 1i existir; o ponto
  vermelho já é real (`unread-count`).

Validado de ponta a ponta contra o backend real (container
`panela-api-dev`, sem `docker compose up`), com screenshots reais da janela
do Chrome (`flutter run -d chrome --web-port=9878` + automação PowerShell,
ver "Armadilhas" sobre `SetProcessDPIAware`): como `gabriel_test1@example.com`
(saldo +R$ 510 com a Marina no "Churrasco de formatura" — o seed evoluiu
desde a spec, que citava 320) — herói, cartões, "Receber de Marina Alcantara"
+ "Lembrar" (`SnackBar`), 3 panelas abertas com "1 pessoa" onde só há
convidado pendente e "2 pessoas · 7 despesas · R$ 1.670,00 · sobra R$ 510,00
pra você" no Churrasco (bate com `GET /api/expenses/group/{id}`), "ver
todas" → aba Panelas, tocar o cartão → `GroupDetailScreen` (acerto sugerido
Marina → Você R$ 510) → voltar, sino → Novidades placeholder → voltar. Como
`marina_test1@example.com` (deve 510): "Pagar Gabriel Braga · Churrasco de
formatura · chave Pix cadastrada", "Copiar código Pix" → faixa "Código
copiado" + clipboard com o BR Code válido, `check` → diálogo de confirmação
→ Confirmar → herói `R$ 0,00 · Tudo em dia`, cartões zerados, "Nada pra
resolver — tudo em dia", Churrasco "8 despesas · R$ 2.180,00 · em dia";
API confirmou (`/me/summary` zerado, `/balances` `0.00/0.00`, despesa
"Acerto Pix → Gabriel Braga" com `participantesCount: 1`). Depois
`DELETE /api/expenses/{id}` (204) devolveu o seed (`-510` + pendência, 7
despesas) e a troca de aba Panelas → Saldo recarregou a tela sozinha pra
`-R$ 510,00` sem reload manual (prova do refresh por foco). Nenhuma
exception no log do `flutter run`. `flutter analyze` limpo, `flutter test`
com 66 testes (25 novos).

**Concluído**: tela "Novidades" (1i) — `NotificationsScreen` +
`NotificationsViewModel` + `NotificationRepository`/`AppNotification` +
`NotificationRow`/`UnreadNotificationCard`/`notification_format.dart` +
`GroupRepository.acceptInvite`. Substituiu o `PlaceholderScreen` do sino do
Início; a lacuna nº 3 do handoff já estava fechada (`valor`/`grupoNome` na
notificação), então a linha de impacto financeiro saiu inteira. De quebra, a
1a passou a usar o `groupId` novo de `PendenciaDto` em `resolveGroupFor`
(fallback por nome mantido). Decisões tomadas:

- **Grupos por tempo = dia do calendário local** (HOJE = hoje; ESTA SEMANA =
  até 6 dias atrás, janela móvel, não semana de calendário; ANTES = o
  resto), só os grupos com item aparecem. **Cada não lida é um cartão
  próprio** com borda `receber` 35% e ponto 8px; **lidas consecutivas
  dividem um `AppCard`** com divisórias — é a leitura mais fiel do frame
  (o cartão "HOJE" não lido solto vs o cartão "ESTA SEMANA" com 3 linhas).
- **Destaque de nomes por regex** sobre o texto puro da API (trecho entre
  aspas sem as aspas, nome após o último " por ", autor antes de
  " convidou "/" aceitou ", remetente após "solicitação de amizade de "),
  testado caso a caso contra as mensagens reais dos `Services` do backend.
  Se o backend mudar um template, o pior caso é a frase sair sem negrito.
- **"Marcar todas" some quando não há não lidas** (o sub "tudo lido" já diz
  tudo); tocar o item marca lida e navega pra panela se houver `groupId`
  (inclusive `member_joined`/`group_finalized` com id); convite pendente não
  navega (você ainda não está na panela) — só "Entrar"/"Depois".
- **"Depois" = só `mark-read`**, nunca `invite/decline` (o handoff não pede
  recusar); o convite continua pendente no backend e dá pra aceitar depois
  por dentro da panela. **"Entrar"** = `invite/accept` + `mark-read` do id
  (o backend não marca sozinho) + reload + `SnackBar` "Você entrou em X"
  (`grupoNome`, ou o nome entre aspas da mensagem nas notificações antigas).
  A tela fecha com `pop(true)` nesse caso e o `DashboardScreen` recarrega o
  `GroupsListViewModel` do `RootShell` além do próprio `DashboardViewModel`.
- **Pagamento** (`arrow-down-left` + `+R$` verde) é inferido da descrição
  "Acerto Pix" dentro de um `new_expense` — não existe tipo próprio, ver
  "Armadilhas". Tipo desconhecido cai em `surfaceAlt` + `bell`.

Validado de ponta a ponta contra o backend real (container `panela-api-dev`,
sem `docker compose up`), com screenshots reais da janela do Chrome
(`flutter run -d chrome --web-port=9879` + automação PowerShell; ver
"Armadilhas" sobre mover a janela pra cima em vez de redimensionar). Como
`marina_test1@example.com` (14 não lidas): header "14 não lidas" + "Marcar
todas"; HOJE com 4 `new_expense` (duas com impacto `−R$ 190,00`/`−R$ 30,00`
em `pagar` e sub "há 46 min · Churrasco de formatura", duas antigas sem
`valor`/`grupoNome` só com "há 1h") e o convite de "Sitio do Leo" com
"Entrar"/"Depois"; ESTA SEMANA com `group_finalized`, o convite velho de
"Viagem" **sem** botões (já membro) e `friend_request`; nomes em negrito
em todas. "Entrar" → `GET /api/groups/bd367528-…/members` passou a devolver
Marina com `status: 1`, contador 14 → 13, o cartão virou linha lida sem
botões; tocar a linha abriu a `GroupDetailScreen` de "Sitio do Leo" (já com
"Você" em "Quem pagou o quê"); "Marcar todas" → sub "tudo lido", botão
sumiu, `unread-count` = 0; voltar → ponto do sino sumiu na Início **e**
"Sitio do Leo" apareceu em "Panelas abertas" e na aba Panelas. Criei via
API a panela "Feijoada de domingo" (Gabriel convidando Marina) pra testar
"Depois": "1 não lida" → "Depois" → "tudo lido", botões sumiram, e
`/members` manteve Marina em `status: 0` (pendente, como esperado). Como
`gabriel_test1@example.com` (9 não lidas): `member_joined` novo de "Sitio
do Leo" no topo, o acerto Pix como pagamento (`arrow-down-left`, `+R$ 510,00`
verde), `friend_request_accepted`, `group_finalized`. Como um usuário novo
sem nada (`vazio_novidades@example.com`, registrado só pra isso): estado
vazio tracejado "Nenhuma novidade por aqui" com sub "tudo lido" e sem
"Marcar todas". Nenhuma exception no log do `flutter run`. **O seed mudou
nesta sessão**: Marina agora é membro ativo de "Sitio do Leo", existe a
panela "Feijoada de domingo" (Marina pendente) e o usuário
`vazio_novidades@example.com`; todas as notificações da Marina estão lidas.
`flutter analyze` limpo, `flutter test` com 90 testes (24 novos).

**Concluído**: **tema escuro** — o último item da ordem sugerida do
handoff ("1d é a referência"). `ThemeController` + `themeMode` ligado no
`MaterialApp` + switch "Tema escuro" da 1f de verdade + passada visual em
todas as telas nos dois temas (ver "Tema escuro" em "O que já existe" e
o item correspondente em "Armadilhas"). Decisões tomadas:

- **Três estados, dois no switch**: `system` é o padrão de quem nunca
  mexeu (segue o SO); o switch mostra "ligado" em `dark` **ou** `system`
  com plataforma escura, e **desligar grava `light` explícito** — voltar
  pra `system` deixaria o app escuro de novo num SO escuro, o que seria
  um switch que não faz nada. Não há UI pra voltar a `system` (o handoff
  só tem o switch); apagar a preferência é o único jeito, e tudo bem.
- **Carregar antes do primeiro frame** (`await load()` em `main`), não um
  estado inicial `system` que corrige depois — evita o flash claro→escuro
  na tela de login.
- **Fidelidade ao frame 1d acima da tabela de tokens** onde os dois
  divergem: o frame mantém o verde profundo `#0e6b4d` como preenchimento
  de botão no escuro (por contraste) e põe borda `#2b2d24` sob o header —
  viraram os tokens `receberSolid` e `inkEdge` em vez de exceções por
  tela. A regra semântica segue intacta: verde só em "a receber", marca e
  ação primária.
- O `StyleGuidePreview` continua com o `Switch` local próprio (é
  ferramenta de dev, não muda o app) — só herda o `switchTheme` novo.

Validado no Chrome real (`flutter run -d chrome --web-port=9881` +
automação PowerShell; API em `localhost:8080` já rodando, sem
`docker compose up`), como `gabriel_test1@example.com`, com screenshots
de todas as telas: **escuro** — Login, Início, Panelas, Panela aberta
(Resumo/Despesas/Pessoas + menu "⋯"), Planejamento (+ diálogo "Evento"),
Nova despesa, Amigos, Nova panela, Novidades, Perfil, `SnackBar`; toque no
switch → claro na hora, toque de novo → escuro; depois das correções (ver
"Armadilhas") a mesma passada de novo. **Claro** — Perfil, Início,
Resumo, Despesas, Amigos, Nova panela, Novidades e, depois de "Sair", o
Login já claro (a preferência vive fora da sessão) — nada regrediu
(`inkEdge` transparente, `receberSolid == receber`, sem borda no botão
`dark`). Nenhuma exception no log do `flutter run`. `flutter analyze`
limpo, `flutter test` com 101 testes (11 novos).

**Estado geral: a migração das 9 telas do handoff + RF03 (planejamento)
+ tema escuro está concluída.** O que sobra é polimento e lacunas já
listadas, não tela nova: (a) endpoint de acerto que não vire despesa
(+ tipo de notificação de pagamento) — ver "Armadilhas"; (b) a ordem
`UseCors()`/`UseStaticFiles()` no backend **já foi corrigida** (commit
`0ae7f3f`; o avatar renderiza no Flutter Web); (c) os
placeholders pontuais autorizados (Config/PDF/Convidar do "⋯", "Cobrar"/
"Ver contas"/"Lembrar"/"Pedir a chave" como `SnackBar`, "Esqueci a
senha"); (d) fora do Flutter: Figuras 3/4 do TCC e o teste de usabilidade
(domínio `tcc-latex`, não deste arquivo). `ApiClient`,
`GroupRepository`/`GroupDetailViewModel`, `AddExpenseViewModel`,
`FriendsViewModel`, `ProfileViewModel`, `CreateGroupViewModel`,
`PlanViewModel`, `DashboardViewModel` e `NotificationsViewModel` já
dão o padrão a seguir pra qualquer feature nova que precise de dado
autenticado; o par `CentsInputFormatter`/`IntrinsicWidth` (ver
"Armadilhas") é o padrão a seguir pra qualquer campo de dinheiro futuro.
**Lacuna de backend que continua em aberto** (não mexi em
`panela_backend/`): um endpoint de acerto que não vire despesa (e, por
tabela, um tipo de notificação próprio de "pagamento") — ver "Armadilhas"
sobre o efeito colateral de modelar o acerto como despesa e sobre a
heurística "Acerto Pix" da 1i. O `groupId` em `PendenciaDto` já foi fechado.
Se uma tela futura precisar de agregação nova que o backend não tem
(como aconteceu com "saldo por amigo"), fechar a lacuna de backend
primeiro (`backend-dotnet`) e só depois construir a tela em cima —
funcionou bem nessa ordem aqui. **Pendência de backend fora do escopo
desta sessão** (não mexi em `panela_backend/`, só documento aqui): ver
"Armadilhas" sobre a ordem `UseStaticFiles()`/`UseCors()` em `Program.cs`
— avatares (e qualquer outro arquivo estático futuro) nunca ganham
cabeçalho CORS, o que só se nota quando frontend e API estão em origens
diferentes (caso do Flutter Web local hoje; caso provável de um deploy
futuro também). Vale reportar pro usuário/`backend-dotnet` decidir quando
corrigir — não é urgente pra continuar a migração (mobile não é afetado).

**Reorganização do backend C#** (Controllers/Services/Models/DTOs por
domínio, sem Clean Architecture formal): feita em sessão separada
(commit "Reorganizar backend C# por dominio") — os caminhos citados neste
arquivo (`Controllers/Groups/GroupsController.cs`,
`Services/Groups/GroupService.cs`, `DTOs/Groups/GroupDtos.cs` etc.) já
são os novos.

**Concluído (pós-migração)**: identidade de inicialização — nome "Panela"
(Android/iOS/web), ícone (adaptativo `paper` + marca do Expo, monocromático,
iOS, web), splash nativo claro/escuro (inclusive Android 12+), fundo da
janela `paper` (sem branco entre splash e Flutter) e `PanelaLoader` de marca
no bootstrap do `AuthGate` com fade pra tela seguinte (ver "O que já existe"
e "Armadilhas"). Validado no emulador Android (Pixel 10 Pro, API 37) em
claro e escuro com `adb screencap` — marca do loader casa pixel a pixel com a
do splash nativo (mesma caixa 358px, mesmo centro, mesmo fundo
`#f4f1ea`/`#191a15`), pulso visível, gaveta mostra "Panela" com o ícone
novo. Capturas em `imagens/testes_realizados_pela_ia/branding/`.
`flutter analyze` limpo, `flutter test` com **105** testes (4 novos).
Próximo polimento sugerido: status bar clara sobre headers `ink` (ver
"Armadilhas").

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

## Correções pós-piloto (lote A)

Lote de correções do teste piloto de usabilidade de 2026-10-13
(`imagens/testes_realizados_pela_ia/RELATORIO_PILOTO.md`), escopo
`groups`/`planning`/`expenses` + `money_input_formatter.dart` (o lote de
navegação/auth/amigos/perfil/notificações foi feito em paralelo por outra
sessão). Validado com `flutter analyze` + `flutter test` (161 testes) e um
teste de fumaça de layout a 360 de largura (`post_pilot_widgets_test.dart`);
**ainda não visto no emulador** — o coordenador valida tudo junto.

- **A1 — Resumo por IA (RF07)**: bloco "Entender as contas com IA" na aba
  Resumo da 1b (`group_ai_summary_card.dart`), acima de "Planejar com IA",
  no padrão de bloco de IA do handoff. Só chama `GET /api/ai/group/{id}/
  summary` quando a pessoa toca "Gerar resumo"; o texto fica no card, com
  "Gerar de novo"; erro vira mensagem amigável e preserva o resumo anterior.
  Estado em `GroupDetailViewModel` (`aiSummary`/`aiSummaryLoading`/
  `aiSummaryError`/`generateAiSummary`), repo `fetchAiSummary`. O nome evita
  "Resumo" sozinho porque a aba já se chama assim.
- **A2 — Planejar com IA**: o card abre a `PlanScreen` **sem** disparar a
  sugestão (o `autoSuggest` continua existindo no viewmodel, mas ninguém
  passa `true`); texto do card neutro. Sem descrição na panela, o bloco de IA
  avisa que a IA usa a descrição e oferece "Descrever a panela" (diálogo →
  `PUT /api/groups/{id}` mantendo o nome, `GroupRepository.updateGroup`,
  `PlanViewModel.saveGroupDescription`). A sugestão continuar genérica/
  "10 convidados" com descrição vazia é do backend (fallback/prompt) — ver B5.
- **A3 — Convites pendentes**: `GET .../members` já devolve pendentes
  (`status 0`) depois dos ativos — a armadilha antiga "só devolve ativos"
  (seção acima) **não vale mais**. `GroupDetailViewModel.members` continua só
  com ativos (saldo/divisão); `pendingMembers` alimenta a seção "CONVITES
  PENDENTES" da aba Pessoas (selo neutro, e-mail, sem saldo) e o contador
  novo do header ("1 pessoa · 2 convites pendentes"). A lista de Panelas não
  tem contador de pessoas; o card do Início (`dashboard`, fora deste escopo)
  ainda conta só ativos.
- **A4 — Valor em reais**: `CentsInputFormatter` (preenchia pelos centavos:
  "600" → R$ 6,00) virou `MoneyInputFormatter` — dígitos são reais, vírgula
  ou ponto digitado abre até 2 casas, milhar formatado enquanto digita,
  cursor preservado (inclusive digitando no meio), backspace logo após um
  "." de milhar apaga o dígito anterior. Helpers novos: `parseMoneyInput`,
  `formatMoneyInput`, `isMoneyInputEmpty` (os antigos `centsDigitsToValue`/
  `formatCentsDigits`/`digitsFromValue` saíram — todos os usos estavam neste
  escopo). Teclado `numberWithOptions(decimal: true)` pra ter vírgula.
  Limitação aceita: digitar "1.250" à mão vira "1,25" (o "." digitado é lido
  como decimal) — o milhar já aparece sozinho, ninguém precisa digitá-lo.
- **M2**: linha "Pago por você" (avatar) no herói da Nova despesa; as cotas
  mostram "Você" em vez do nome completo do usuário logado.
- **M3**: "Como dividir" — sem valor: nada; fechou: ✓ "dividido certinho"
  (`receber`); falta: "faltam R$ X"; passou: "passou R$ X" (ambos `pagar`;
  em Porcentagem a diferença sai em %). `RestanteTone.neutral` novo.
- **M4**: "SUA PARTE" (header 1b) e "REALIZADO" (PlanScreen) neutros
  (`textOnInk`); realizado só fica `pagar` quando estoura. Pelo mesmo motivo
  o realizado do card Orçamento, das linhas de envelope e de "Por categoria"
  deixou de ser verde. (Barras de progresso continuam verdes.)
- **M5**: menu ⋯ da panela removido (os 3 itens eram placeholder), rodapé
  "Convidar para a panela" da aba Pessoas e botão `share-2` removidos.
  `GroupHeader.onMore` agora é opcional (`null` esconde). PDF não foi
  implementado: abrir/compartilhar o arquivo no Android pede pacote novo
  (`share_plus`/`open_filex`/`path_provider`), fora deste lote.
- **M6**: `PopScope` + `confirmDiscardDraft` ("Descartar a panela?"/
  "Descartar a despesa?", botões empilhados "Continuar editando"/
  "Descartar") na Nova panela (nome/descrição/alguém marcado) e na Nova
  despesa (valor/descrição). O sucesso usa `pop`/`pushReplacement` direto,
  que não passa pelo `PopScope`. O diálogo mora em
  `groups/presentation/widgets/discard_draft_dialog.dart` (core estava fora
  do escopo) — promover pra `core/widgets` se um terceiro formulário usar.
- **M7**: card Envelopes com subtítulo "Reserve uma parte do orçamento…",
  linha "R$ X ainda não reservado em envelopes" (`unreservedAmount`, só com
  teto e envelopes somando menos), botão "Reservar valor", diálogo novo com
  "Valor a reservar"/"Reservar".
- **Baixa**: hint do nome da panela "Ex.: …" com `mutedOnInk` a 55%;
  `iconForExpense` devolve `kOtherExpenseIcon` (`receipt`, "outros") quando
  nada casa — "Decoração" não marca mais o chip Mercado (palavras-chave de
  mercado agora explícitas); pilha de avatares do header com sobreposição 6
  (era 9, o "+N" cortava a última inicial) e a linha do herói agora encolhe
  os valores (`FittedBox`) em vez de estourar em tela estreita.
- **Armadilha**: em `flutter test` o texto usa a fonte de teste (cada glifo
  é um quadrado do tamanho da fonte), bem mais larga que Archivo — o herói
  da 1b "estourava" 145px a 360 de largura já antes deste lote, só no teste.
  Teste de fumaça de layout com texto real precisa de folga ou de layout
  que encolha (foi o que motivou o `FittedBox` acima).

## Correções pós-piloto (lote B)

Escopo: navegação, auth, Amigos, Perfil, Novidades, Início, tema e
`core/widgets` (o lote A — panela/planejamento/despesa — foi feito em
paralelo por outro agente). Base: `imagens/testes_realizados_pela_ia/RELATORIO_PILOTO.md`.
Validado só com `flutter analyze` (limpo) e `flutter test` (161 passando,
incluindo os do lote A); **sem emulador** — falta a passada visual.

- **M1 — abas desatualizadas**: os viewmodels das 4 abas (`Dashboard`,
  `GroupsList`, `Friends`, `Profile`) moram no `RootShell` e toda aba que
  ganha foco recebe `refresh()`. `FriendsViewModel`/`ProfileViewModel`
  ganharam `load(silent:)` (mesmo padrão do Início: refresh com dado na tela
  não volta pra `loading`; se falhar, mantém o dado). `FriendsScreen`/
  `ProfileScreen` não criam mais o próprio viewmodel — esperam o do shell.
  `RootShell` aceita os 4 viewmodels por parâmetro (`@visibleForTesting`).
  **Pendente no escopo de `groups`**: `GroupsListViewModel.refresh()` ainda
  passa por `loading` (a lista pisca o spinner a cada volta pra aba
  Panelas) — falta o mesmo `load(silent:)` lá. "1 panelas" do piloto era
  esse cache velho (o backend conta certo: membros ativos).
- **Status bar** — **SUPERADO pelos "Ajustes visuais finais" (fim do
  arquivo): os headers agora vão até o topo e as telas internas usam ícones
  claros.** Texto original do lote B: a premissa do commit `cccb139`
  ("toda tela abre numa faixa `ink`") estava errada — todas as telas com
  header `ink` ficam dentro de `SafeArea(bottom: false)`, então **atrás da
  status bar fica o `paper`** (creme no claro), e os ícones claros sumiam em
  todas as capturas do piloto. Agora o `builder` do `MaterialApp` usa
  `statusBarStyleFor(brightness)` (`core/theme/system_ui.dart`: escuros no
  claro, claros no escuro) e só o Login — o único full-bleed, herói `ink`
  atrás da status bar — sobrescreve com `statusBarOverInk`. Se um dia os
  headers passarem a ir até o topo (tirar o `SafeArea`), cada tela precisa
  do `AnnotatedRegion(statusBarOverInk)`.
- **M5**: "Esqueci a senha" saiu do Login (sem fluxo de recuperação);
  "Ver contas" saiu de Amigos (cada conta aberta tem uma ação só); o link
  "Style Guide (dev)" saiu do Perfil — em `kDebugMode`, long-press no header
  do Perfil abre o style guide.
- **M8 — Pix**: Amigos agora usa a mesma ação do Início: "Copiar código
  Pix" gera o BR Code com o valor devido (`pixCodeForFriend` em
  `friend_format.dart`, saldo agregado do amigo). O sub da linha mostra a
  chave de destino (`Pix: bruna@…`), no Início também (`grupo · Pix: …`), e
  o `SnackBar` dos dois lugares é `pixCopiedMessage` ("Código Pix de
  R$ 60,00 para Bruna Lima copiado (chave …) — cole no app do seu banco.").
- **Login**: herói + formulário num único `SingleChildScrollView`; com o
  teclado aberto o herói encolhe (só a marca) e os campos têm
  `scrollPadding` inferior de 140 pra o botão aparecer junto do campo
  focado. `AppInput` ganhou `textInputAction`/`onSubmitted`/`scrollPadding`;
  e-mail `next`, senha `done` (Enter envia; no cadastro a chave Pix é o
  `done`). Erro some ao trocar Entrar ⇄ Criar conta
  (`AuthViewModel.clearError`), e "Email" do backend vira "E-mail".
- **Perfil**: "1 panela"/"1 amigo" no singular; faixa "Visível para os
  membros…" só com chave cadastrada; "Sair" pede confirmação
  (`showConfirmLogoutDialog`, ícone no tom `pagar`, botão `dark` — sem verde).
- **BACK do Android**: `PopScope` no `RootShell` — fora da aba Saldo volta
  pra Saldo; em Saldo o sistema sai.
- **Novidades**: o caso do piloto era convite **já aceito** ("Aniversário
  da Bruna" estava em `GET /api/groups`) com a mensagem fixa do backend
  "…Aceite ou recuse o convite.". `NotificationsViewModel.displayMessage`
  tira a instrução de convites não pendentes e, se você já é membro,
  acrescenta "Você já está nessa panela.". O backend não foi tocado.
  As de `friend_request` ("Você recebeu uma solicitação de amizade de X")
  ficaram como estão: os convites de amizade pendentes têm ação na aba
  Amigos, e a notificação não diz se ainda está pendente.
- **Tema escuro**: `AppButton.dark` no escuro agora é `surfaceAlt` +
  borda `lineStrong` (antes `ink` #0f100c, um "buraco" mais escuro que o
  fundo). Rótulo `textOnInk` em ~12:1.
- **Acessibilidade** (tooltip = rótulo do TalkBack): sino do Início, "+"
  da tab bar ("Nova panela"), ✓ "Marcar como pago", voltar/fechar do
  `ScreenHeader`, "Adicionar amigo", lápis da chave Pix, câmera do Perfil,
  olho da senha no `AppInput`; abas da tab bar e do segmented do Login com
  `Semantics(selected:)`. **Fora deste escopo** (ficam pro lote de
  `groups`/`expenses`/`planning`): compartilhar e "⋯" da panela, ícones do
  `GroupHeader`/`ExpenseHeader`/`CreateGroupHeader`/`PlanHeader` que não
  usam `ScreenHeader`.
- Testes novos: `test/root_shell_test.dart` (refresh por aba, refresh
  silencioso, BACK, Perfil, Amigos), `test/post_pilot_format_test.dart`
  (status bar, Pix), mais casos em `auth_flow_test.dart` (erro limpo, Enter
  envia, `textInputAction`, teclado aberto) e `notifications_viewmodel_test.dart`
  (`displayMessage`). **Armadilha de teste**: viewmodel criado no `setUp`
  (fora do `fakeAsync` do `testWidgets`) com carga encadeada
  (`Future.wait`) fica preso em `loading` e o `pumpAndSettle` estoura —
  esperar as cargas terminarem no próprio `setUp`.

## Correções pós-piloto (lote C) + validação

Base: `imagens/testes_realizados_pela_ia/AVALIACAO_HEURISTICA.md` (achados
HE) + pendências dos lotes A/B. `flutter analyze` limpo, `flutter test` com
181 testes (161 + 20 novos: `test/post_pilot_c_test.dart` e casos novos em
`add_expense_viewmodel_test`/`dashboard_viewmodel_test`). **Validado no
emulador** (Pixel 10 Pro, API 37) contra a API local com o cenário de
`scripts/teste-usabilidade.mjs reset` — 49 capturas em
`imagens/testes_realizados_pela_ia/validacao_pos_piloto/`. Os lotes A e B
também foram vistos rodando nessa passada.

- **M1 (pendência do B)**: `GroupsListViewModel.load(silent:)` — a aba
  Panelas não pisca mais o spinner. `GroupDetailViewModel.refresh()` também
  ficou silencioso (volta da Nova despesa/Planejamento sem spinner).
- **Acessibilidade**: tooltips "Voltar"/"Mais opções" no `GroupHeader`,
  "Fechar" no `ExpenseHeader`/`CreateGroupHeader` (o `PlanHeader` usa
  `ScreenHeader`, já tinha); checkbox das sugestões da IA com
  `Semantics(checked)`; chips de categoria com `Semantics(selected)`.
- **Card do Início**: "1 pessoa · 0 despesas · 2 convites pendentes"
  (`OpenGroupSummary.pendingInviteCount`, `formatGroupMeta(pendentes:)`).
- **HE01 — excluir despesa**: tocar no cartão da aba Despesas abre
  `expense_detail_sheet.dart` (descrição, valor, pago por, data por extenso,
  nº de pessoas, envelope) com "Excluir despesa" (`AppButtonVariant.danger`
  novo: outline `pagar`) → confirmação "Excluir "X"? Os saldos serão
  recalculados…" → `DELETE /api/expenses/{id}` (`GroupRepository.deleteExpense`)
  → recarga silenciosa + SnackBar. Panela finalizada: sem botão (texto
  explicando). **Não há edição** — o backend não tem endpoint; corrigir =
  excluir e lançar de novo. O resumo de IA gerado é limpo ao excluir.
- **HE02 — "Já paguei"**: o ✓ virou botão outline 44 com texto (mantém a
  confirmação). `ExpenseRepository.createExpense` agora devolve o `id` (o
  `POST` já devolvia), então o SnackBar "Pagamento registrado…" tem
  **"Desfazer"** = `DELETE` na despesa de acerto
  (`DashboardViewModel.undoLastSettlement`). Faixa de copiado diz "toque em
  "Já paguei" quando enviar".
- **HE03 — chave Pix**: `core/utils/pix_key.dart` (`checkPixKey`,
  `displayPixKey`, `isValidCpf`/`isValidCnpj`). Detecta e-mail, CPF, CNPJ,
  telefone (com/sem +55, com/sem máscara; fixo 8 dígitos começando 2–5,
  celular 9 dígitos começando 9, DDD sem zero) e aleatória (UUID com/sem
  hífen). Salva na forma canônica do DICT (`+55DDNNNNNNNNN`, CPF/CNPJ só
  dígitos, e-mail minúsculo) e exibe formatada (Perfil, Pessoas, Início,
  Amigos — `shortPixKey` passa por `displayPixKey` e tira o "+55 " se não
  couber). Diálogo do Perfil: "Detectado: CPF · 529.982.247-25" abaixo do
  campo; inválida → motivo em `pagar` e Salvar desabilitado. Ambiguidade
  aceita: 11 dígitos sem máscara que passam no dígito verificador de CPF
  viram CPF (celular só é escolhido se o CPF não fecha ou com "(" / "+").
  Só o diálogo do Perfil valida — o campo Pix do cadastro (Login) não.
- **HE11**: `core/widgets/disabled_reason.dart` acima de "Abrir panela"
  ("Dê um nome para a panela") e "Salvar despesa" ("Informe o valor" →
  "Escreva uma descrição" → "A divisão ainda não fecha"), via
  `disabledReason` nos dois viewmodels.
- **HE14 — verde neutro**: saiu de "Pix cadastrado"/"Pix: …" (Pessoas),
  contador "N amigos" do Perfil (o handoff pedia #4ec294 — divergência
  consciente), chip "Aberta" da **lista** de Panelas (o do header da 1b
  continua verde, como no handoff), selo "Ativa" do Perfil e ícone de
  "entrou na panela" das Novidades. O cartão "Sua chave Pix" do Perfil
  continua com borda/rótulo verdes (definido no handoff, não apontado).
- **HE10**: sugestões da IA com texto em até 3 linhas; botão "Adicionar N
  itens · R$ X" (atualiza ao desmarcar/editar) empilhado com "Descartar
  sugestões". `MoneyText.format()` novo pra rótulos de texto.
- **HE04/HE21 — categorias**: lista única em
  `core/utils/spend_categories.dart` (`planCategories`, `planCategoryFor`,
  `categoryKeyForDescription`); `plan_format.dart` só reexporta. Comida
  passou a usar `utensils` (bolo não é mais carne), "Outros" = `package`
  também na aba Despesas. Nova despesa: 7 chips numa linha rolável;
  destacado = escolhido à mão → categoria do envelope vinculado → inferido
  da descrição; tocar preenche a descrição só se ela estiver vazia.
- **HE12**: `panelaWording` (`notification_format.dart`) troca "grupo" por
  "panela" fora das aspas, acertando gênero ("o grupo"→"a panela", "no
  grupo"→"na panela", "Grupo 'X' foi finalizado"→"Panela 'X' foi
  finalizada"), aplicado em `NotificationsViewModel.displayMessage`.

**Corrigido durante a validação no emulador:**
- Valor total da Nova despesa ficava "90" (lido certo, R$ 90 → cotas de
  30,00, mas sem confirmar visualmente) — agora formata para "90,00" ao
  sair do campo (`Focus.onFocusChange` no `ExpenseHeader`).
- Ação "Desfazer" do SnackBar claro era `receber` #0e6b4d sobre `ink`
  (~2:1, quase invisível) — `actionTextColor` no claro usa o verde do tema
  escuro (#4ec294).
- Chave Pix aparecia na forma canônica crua (`+5554999998888`) — agora
  `displayPixKey`.
- Diálogo Pix com "abc" mostrava o helper "É por aqui…" junto do erro —
  helper some quando a chave é inválida sem tipo.

**Armadilhas da validação por adb (Git Bash):** `adb shell uiautomator dump
/sdcard/...` precisa de `MSYS_NO_PATHCONV=1` (o Git Bash reescreve
`/sdcard` para `C:/Program Files/Git/sdcard`); `input text` com parênteses
precisa ir entre aspas simples dentro de `adb shell "input text '(54)%s…'"`;
`keyevent 111` (ESC) fecha diálogos do Flutter, não só o teclado. O Gboard
do emulador está em modo flutuante e cobre a borda esquerda das capturas
com o teclado aberto (é do IME, não do app).

**Fica pra depois (não feito):** HE05/HE06/HE07/HE08/HE09/HE13/HE15–HE33 da
avaliação; validação de chave Pix no cadastro; sinal de menos tipográfico
(HE24).

## Ajustes visuais finais (prints do TCC)

Base: prints finais em `imagens/telas/claro|escuro/`. `flutter analyze`
limpo, `flutter test` com 189 testes (181 + 8 novos:
`test/final_visual_fixes_test.dart` e o grupo "solicitação de amizade" em
`notifications_viewmodel_test.dart`). **Validado no emulador** (API local,
`scripts/teste-usabilidade.mjs reset`) nos dois temas — capturas em
`imagens/testes_realizados_pela_ia/validacao_visual_final/`.

- **Header `ink` atrás da status bar** (corrige a armadilha do lote B):
  todas as telas com header `ink` saíram do `SafeArea(top)` e usam
  `core/widgets/ink_header_layout.dart` → `InkHeaderLayout(header:, body:)`
  (Início, Panelas, Amigos, Perfil, Novidades, Panela aberta, Nova despesa,
  Nova panela, Planejamento). Os headers já somavam
  `MediaQuery.padding.top + 12` ao padding (handoff: `insets.top+12`) — o
  `SafeArea` zerava esse valor, por isso a faixa creme no claro. O
  `InkHeaderLayout`: (1) põe `AnnotatedRegion(statusBarOverInk)` — ícones
  claros nos dois temas; (2) tira o padding de topo do `MediaQuery` do
  `body` (senão um `ListView` sem `padding` explícito somaria a status bar
  de novo). Os headers são fixos (só o conteúdo abaixo rola), então a
  status bar nunca fica sobre conteúdo claro. O Login (herói rola junto
  com o formulário) ganhou `InkStatusBarCover`: faixa `ink` fixa da altura
  da status bar por cima do scroll.
  **Regra daqui pra frente:** tela nova com header `ink` = `InkHeaderLayout`,
  nunca `SafeArea(top)`. Estados de carregando/erro **sem** header (Panela
  aberta, Planejamento) e o splash continuam no `paper` com o estilo do
  tema (`statusBarStyleFor`, no `builder` do `MaterialApp`).
  `SafeArea(bottom)` dos rodapés fixos ficou como estava.
- **`AppButton.dark` no escuro**: inversão — fundo `text` (#f0eee6), rótulo
  `ink` (~16:1). Desabilitado no escuro = `surfaceAlt` + `textMuted` + borda
  `line` (o visual "apagado" que antes era o ativo); no claro o desabilitado
  continua `ink` a 50%. Vale para "Nova despesa", "Abrir panela" e os botões
  `dark` dos diálogos (ex.: "Continuar editando", "Sair").
- **Abas da Panela aberta no escuro**: a ativa é uma "lingueta" do conteúdo
  — fundo `paper` (o do `Scaffold`, que é o fundo da área de conteúdo) com
  contorno `lineStrong` em cima e dos lados (sem base, emenda no conteúdo;
  `Border` não uniforme + `borderRadius` funciona desde que só uma cor
  esteja visível), rótulo `text`; inativas `mutedOnInk`. Claro inalterado
  (handoff: ativa `surface`, inativa `textOnInk` 72%). Abas ganharam
  `Semantics(selected)`.
- **Novidades — `friend_request` resolvido**: `NotificationsViewModel`
  carrega também `GET /api/friends/list` e `/pending-requests`
  (`FriendRepository` injetável; falha → `null`, mensagem fica como veio) e
  compara pelo **nome** do remetente (a notificação não traz id): amigo →
  "… de X. Vocês já são amigos."; ainda pendente → intacta; nem um nem
  outro → "… Essa solicitação já foi respondida.". `highlightMessage` agora
  destaca só o nome (até o fim da frase), não a frase acrescentada.

**Observado, fora do escopo:** o botão "+" central da tab bar é `ink` nos
dois temas — no escuro é o mesmo "buraco" escuro que o `AppButton.dark`
tinha (é widget próprio do `AppTabBar`, não usa `AppButton`); avaliar se
deve seguir a mesma inversão.

## Refinamento visual e motion

Passada de acabamento e animação antes do teste de usabilidade com pessoas.
**Nenhum fluxo, rótulo de tarefa ou ordem de tela mudou.** `flutter analyze`
limpo, `flutter test` com **204** testes (189 + 15 novos em
`test/app_motion_test.dart`). Validado no emulador (Pixel 10 Pro, API 37)
contra a API local com o cenário `scripts/teste-usabilidade.mjs reset`, nos
dois temas e com "Remover animações" ligado, percorrendo as 8 tarefas do
roteiro. Capturas em `imagens/testes_realizados_pela_ia/refinamento_visual/`
(`antes/` = prints de `imagens/telas/`; `depois/`; `rajadas/` com quadros no
meio das transições; `videos/`).

**Tokens de movimento** (`core/theme/app_motion.dart`, `AppMotion`):
`fast` 150 ms (toque, chip, aba ativa), `medium` 220 ms (troca de aba,
entrada de item), `slow` 300 ms (contador, barra), `page` 300 ms e
`pageReverse` 250 ms (rotas), `staggerStep` 35 ms com no máximo 6 itens
escalonados (o último termina em ~395 ms), `entranceOffset` 10 px,
`pressedScale` 0,98. Curvas: `standard` = `easeOutCubic`, `emphasized` = M3
emphasized decelerate `Cubic(0.05, 0.7, 0.1, 1)`, `exit` = `easeInCubic`.
`AppMotion.durationOf(context, d)` devolve zero com reduzir movimento: **use
sempre ele, nunca uma `Duration` solta.**

**Transições de rota**: `PanelaPageTransitionsBuilder` está no
`pageTransitionsTheme` de `AppTheme` (todas as plataformas), então todo
`MaterialPageRoute` sai igual sem mudar as chamadas. `fullscreenDialog: true`
sobe de baixo (Nova panela e agora também **Nova despesa**, que passou a abrir
como modal; ela já fechava no "x"). Rota empilhada (panela, planejamento,
novidades) entra da direita com 8% de deslocamento e fade, e a tela de trás
recua 5%. O `MaterialPageRoute` não anima a tela de trás quando a de cima é
`fullscreenDialog`, por isso o modal não empurra nada. Com reduzir movimento,
troca seca.

**Widgets novos em `core/widgets/`**:
- `motion.dart`: `PressScale` (escala 0,98 com o dedo em cima; é um
  `Listener`, não rouba toque nem rolagem e solta ao passar do touch slop);
  `FadeIndexedStack` (`IndexedStack` com fade + leve subida só na página que
  ficou visível, sem mudar a forma da árvore: o estado das abas continua
  vivo); `EntranceGroup` + `Entrance` + `staggered()` (entrada escalonada,
  ver armadilha); `AnimatedNumber`; `GrowIn` (0 até o valor na primeira vez,
  depois anima entre valores); `AnimatedInkSurface` (`Material` com
  cross-fade de cor, para chips e segmentados).
- `skeleton.dart`: `Skeleton` (um controlador de pulso lento por área,
  `RepaintBoundary`, semântica "Carregando", parado com reduzir movimento),
  `SkeletonBox` (`onInk` para a faixa escura), `SkeletonCard`,
  `SkeletonList`. Shimmer de gradiente foi descartado: o pulso é mais
  discreto e não precisa de pacote.
- `empty_state.dart`: `EmptyState` (ladrilho 56/18 `surfaceAlt` com ícone,
  título opcional, mensagem `textMuted` até 300 px, ação outline 44;
  `error: true` usa `pagarBg`/`pagar`). Neutro: estado vazio não leva verde.
- `AnimatedMoneyText` (em `money_text.dart`): conta do valor antigo ao novo
  em 300 ms; o primeiro build já mostra o valor certo; a cor segue o valor
  final; algarismos tabulares do Space Grotesk.
- `AppCard` usa `PressScale` quando tem `onTap` e aceita `borderColor`.
  `AppButton` usa `PressScale` e faz cross-fade de fundo e rótulo ao
  habilitar ou desabilitar ("Salvar despesa" acendendo quando a divisão
  fecha).
- `ShareBar` é revelada da esquerda por recorte (`RevealClipper`), sem mudar
  o layout dos segmentos (o teste de altura continua valendo).
  `PlanProgressBar` cresce do zero e anima entre valores e cores.

**Por tela**:
- *Shell e abas*: `FadeIndexedStack` nas 4 abas; `AppTabBar` com pílula,
  cor e ícone animados (150 ms) e "+" com `PressScale` 0,94. `AuthGate` usa
  `AppMotion.slow`.
- *Início*: esqueleto no lugar do spinner; herói "…" vira o valor com fade e
  depois **conta** a cada mudança (ex.: após "Já paguei"); cartões "Você
  deve"/"Vão te pagar" idem; ponto do sino entra com escala; cartões entram
  escalonados; faixa "Código copiado" abre com `AnimatedSize` + fade; total
  das panelas abertas anima; "ver todas" com alvo de 44 px (os 12 px a mais
  saíram dos espaçamentos da seção); vazio e erro com `EmptyState`.
- *Panelas*: esqueleto, entrada escalonada, total animado, `EmptyState` no
  vazio (aponta para o "+") e no erro.
- *Panela aberta*: `GroupDetailSkeleton` (faixa `ink` com as mesmas alturas
  da pronta, voltar funcional, lugar da barra "Nova despesa" reservado) no
  lugar do spinner; as 3 abas ganharam **indicador deslizante** (a lingueta
  ativa desliza 220 ms; antes cada aba fazia fade do próprio fundo e no meio
  as duas ficavam cinza sobre o `ink`) e troca de conteúdo com
  `FadeIndexedStack`; totais do herói e do "Orçamento" contam; barras de
  "Quem pagou o quê" crescem; cartões entram escalonados; Despesas vazia com
  `EmptyState`; o cartão "Entender as contas com IA" cresce com
  `AnimatedSize` e o texto gerado entra com fade.
- *Nova despesa*: agora modal; esqueleto e `EmptyState` de erro; chips de
  categoria e envelope e o segmentado Igual/Porcentagem/Valor fixo com
  cross-fade; **faixa dos chips com 44 px** (chip de 34 centralizado, tocar
  logo acima ou abaixo também escolhe). O botão "Ler cupom" veio depois (ver
  "Ler cupom" no fim do arquivo).
- *Nova panela*: amigos carregando viram 2 linhas-fantasma em vez do
  spinner; checkbox com tokens de motion.
- *Planejamento*: carregando mostra o header real ("Planejamento" + voltar)
  com esqueleto embaixo; blocos entram escalonados; PLANEJADO/REALIZADO
  contam; barras crescem.
- *Amigos, Novidades, Perfil*: esqueleto, entrada escalonada, `EmptyState`
  (Amigos vazio ganhou o atalho "Adicionar amigo", a mesma ação do botão do
  header; busca sem resultado com ícone `searchX`; Novidades vazia mantém o
  tracejado do handoff).
- *Login*: segmentado Entrar/Criar conta com cross-fade.
- *SnackBar*: tema com `insetPadding` 14/10 e elevação 2.

**Pacotes**: nenhum.

**Armadilhas**:
- **`dart format lib` reformata o projeto inteiro** (o código não segue o
  estilo do formatador). Formate só arquivos novos.
- **`Entrance` usa o relógio de frames**
  (`SchedulerBinding.currentSystemFrameTimeStamp`), não `DateTime.now()`: o
  `EntranceGroup` guarda quando nasceu e só itens montados até 600 ms depois
  animam. Assim refresh silencioso, item que volta ao rolar ou item novo não
  repetem a entrada, e nos testes o `pump(duração)` avança o relógio. Ponha o
  `EntranceGroup` exatamente onde a tela troca de "carregando" para
  "conteúdo".
- **Teste de reduzir movimento**: o `MediaQuery` com `disableAnimations`
  precisa ir no `builder` do `MaterialApp` (acima do `Navigator`); dentro do
  `home`, as rotas não enxergam e a transição continua animando.
- **Steam ocupa `127.0.0.1:8080` nesta máquina** (`steamwebhelper.exe`). O
  Docker escuta em `0.0.0.0:8080`, então `curl localhost:8080` no host
  funciona, mas o `10.0.2.2:8080` do emulador cai no `127.0.0.1` do host e
  quem responde é o Steam: o login mostra "Erro inesperado (404)". Saída sem
  mexer no Steam: `ApiConfig` aceita
  `--dart-define=PANELA_API_URL=http://<IP da rede local>:8080` (aqui
  `192.168.100.10`). **O APK deixado no emulador foi gerado assim**; se o IP
  mudar, refaça o build com o IP novo, ou feche o Steam e faça o build sem o
  `--dart-define` (volta ao `10.0.2.2`).
- O Gboard do emulador está flutuante e aparece nas capturas com o teclado
  aberto (é do IME); o campo do diálogo da chave Pix não tem autofoco, então
  a automação precisa tocar no campo antes de digitar.

## Ler cupom

Foto do cupom/nota fiscal preenche a **Nova despesa** (1c) com IA. Backend
(só leitura daqui): `POST /api/ai/group/{groupId}/receipt`, multipart campo
`file` (JPEG/PNG/WebP até 5 MB, tipo detectado pelos bytes), devolve
`LeituraCupomDto` (`descricao`, `valor` = total pago já com desconto, `data`
"yyyy-MM-dd" ou null, `categoria` = uma das 7 chaves de `planCategories`,
`itens[]`, `confianca` alta/media/baixa, `fonte`). Não grava nada nem guarda a
foto. `flutter analyze` limpo, `flutter test` com **223** testes (204 + 19 em
`test/receipt_scan_test.dart`). **Validado no emulador** (Pixel 10 Pro) contra
a API local com chave de IA, cenário `teste-usabilidade.mjs reset`; capturas em
`imagens/testes_realizados_pela_ia/ler_cupom/`.

**Código**:
- `expenses/data/receipt_models.dart` (`ReceiptReading`, `ReceiptItem`,
  `ReceiptConfidence`, `parseReceiptDate`: data inválida ou "2026-02-31" vira
  null; confiança desconhecida vira `baixa`).
- `expenses/data/receipt_repository.dart` (`ReceiptRepository.readReceipt`):
  `http.MultipartRequest` + `TokenStorage`, como `ProfileRepository.uploadPhoto`.
  **Um `http.Client` por leitura** (`clientFactory`): "Cancelar" completa um
  `Future` que fecha esse cliente e aborta o envio (`ReceiptCancelled`).
  Timeout de 60 s. Erro = `ApiException` com `statusCode`; rede/timeout sem
  status.
- `AddExpenseViewModel`: `receiptStatus` (`idle|reading|done|error`),
  `receiptPhoto` (bytes só para a miniatura), `receipt`, `receiptError`;
  `scanReceipt(bytes)` **não aplica** a leitura, só guarda; `applyReceipt(
  overwrite:)` preenche valor, descrição e `chosenCategory` (com `overwrite:
  false` só os campos vazios; a categoria acompanha a descrição);
  `receiptNeedsOverwriteConfirmation` (há valor/descrição **diferentes** do
  que o último cupom aplicou: ler um segundo cupom sem ter mexido não
  pergunta); `cancelReceipt`, `clearReceipt` (tira o cartão e a data, mantém
  os campos); `expenseDate` vai em `POST /api/expenses` (`data`) enquanto o
  cartão "Lido do cupom" estiver na tela. Mensagens: 422/400/403/404 = a do
  backend; 503 = "Leitura de cupom indisponível no momento."; 502, outros 5xx
  e rede = "Não deu pra ler agora. Tente de novo."; foto > 5 MB nem é enviada.
  `clock` injetável (data no futuro é ignorada).
- `expense_header.dart`: botão "Ler cupom" (`scanText`, `inkAlt` + borda
  `mutedOnInk` 35%, 40 px, desabilitado a 50% durante a leitura) à direita de
  "Pago por você", que virou um `Text.rich` encolhível (reticências).
- `widgets/receipt_sheets.dart`: `showReceiptSourceSheet` ("Tirar foto" /
  "Escolher da galeria" + linha LGPD com `shieldCheck`),
  `confirmReceiptOverwrite` ("Usar os dados do cupom?" com o resumo do cupom;
  "Usar dados do cupom" `dark` / "Manter o que digitei" outline),
  `showReceiptPhoto` (foto com `InteractiveViewer`), `shrinkReceiptImage`.
- `widgets/receipt_card.dart`: `ReceiptCard` no topo do formulário, visual de
  bloco de IA (tracejado, `sparkles` em `ia`, sem verde). Lendo: miniatura +
  "Lendo o cupom…" + `Skeleton` + "Cancelar". Pronto: "Lido do cupom",
  descrição, "Compra em dd/mm/aaaa · N itens", "Confiança X", faixa `pagarBg`
  "Confira os valores antes de salvar." quando média/baixa, "Ver os N itens"
  recolhível (`AnimatedSize` + chevron girando) com "Total pago", "x" remove a
  leitura, tocar a miniatura amplia. Erro: ícone `pagar`, mensagem, "Tentar
  outra foto". Troca de estado com `AnimatedSize` + `AnimatedSwitcher`, tudo
  via `AppMotion.durationOf` (zero com reduzir movimento).
- Tela: `_scanReceipt` = tira o foco → sheet → `pickImage(maxWidth: 1600,
  imageQuality: 80)` → `shrinkReceiptImage` → `scanReceipt` → (confirmação se
  preciso) → `applyReceipt` → `_syncFieldsFrom` (os `TextEditingController`
  são da tela). **Nada é salvo automaticamente.**

**Decisões**:
- A pergunta de sobrescrita vem **depois** da leitura (mostrando o que o
  cupom diz), não antes de tirar a foto.
- Data: a tela não tem campo de data, então a do cupom só aparece no cartão e
  vai no payload como **meio-dia local convertido para UTC** (meia-noite UTC
  viraria o dia anterior em Brasília). Sem cartão (removido/cancelado), sem
  `data` (o backend usa agora). A aba Despesas agrupa a despesa no dia do
  cupom ("SEGUNDA, 12 DE OUTUBRO").
- Compressão: `imageQuality` não vale para PNG; se ainda passar de 5 MB, o
  `dart:ui` reduz a largura (1200/900/700) e recodifica em PNG (é o único
  codificador sem pacote novo). Se nada adiantar, o viewmodel avisa.
- Câmera via `image_picker` usa o app de câmera do sistema por intent: **sem**
  permissão `CAMERA` no manifesto (declarar obrigaria pedir em tempo de
  execução). Não tratamos `retrieveLostData` (Android matando a activity
  durante a câmera): no pior caso a pessoa tira a foto de novo.

**Validação no emulador** (capturas `01`..`15`): botão no header; sheet com a
linha LGPD; galeria → "Lendo o cupom…" com miniatura e esqueleto → **R$ 210,00**
(não 223,24), "Supermercado Bom Preço", chip Mercado, "Compra em 12/10/2026 · 7
itens", confiança alta, divisão 70/70/70 "dividido certinho"; itens expandidos
batendo com o cupom + "Total pago R$ 210,00"; foto ampliada; editar a descrição
e ler de novo → diálogo → "Manter o que digitei" manteve "… do sitio"; salvar →
aba Despesas com a despesa em 12/10 e `GET /api/expenses/group/{id}` com
`date: 2026-10-12T12:00:00Z` (emulador em UTC); câmera (cena virtual) → 422
"Não consegui ler um valor nesse cupom…" + "Tentar outra foto"; "Cancelar" no
meio da leitura → cartão some, campos ficam, nenhuma resposta tardia aparece.
Depois: Sair, `reset`, app no Login em tema claro. Não vi o cartão no tema
escuro (só tokens de tema, mesmo padrão do bloco de IA da 1b).

**Armadilhas**:
- **Seletor de fotos do Android 13+** ordena por data da foto: o
  `cupom_exemplo.png` empurrado por `adb push` ficou lá embaixo, atrás de
  screenshots antigos. `adb shell touch` no arquivo + `MEDIA_SCANNER_SCAN_FILE`
  põe ele no topo. O seletor abre em modo de seleção: tocar a foto e depois o
  botão de confirmar (canto inferior direito).
- **`screencap` em `/sdcard/` entra na galeria** (o media scanner indexa) e
  polui o seletor. Capturar em `/data/local/tmp/`.
- `adb pull` com destino `"$OUT\$1.png"` no Bash gerou um arquivo chamado
  literalmente `ler_cupom$1.png`; use barras normais (`C:/…/$1.png`).
- `find.text('Pago por ')` deixou de achar o texto depois do `Text.rich`:
  o teste agora usa `find.text('Pago por você', findRichText: true)`.
- O `cupom_exemplo.png` continua em `/sdcard/Pictures/` no emulador (útil pra
  demonstrar).

## Login redesenhado (versão final)

Pedido do autor, em três rodadas: (1) a marca-d'água grande no bloco escuro
criava **dois ícones iguais**; (2) uma versão com cartão de exemplo ("Marina
vai te pagar R$ 45,00, via Pix") e campo de chave Pix no cadastro foi
**recusada**: nome, valor e Pix antes do login confundem; (3) "nível UI/UX
sênior". Só `login_screen.dart` e o `AppInput`; nenhum endpoint de auth mudou.

**Como ficou** (handoff 1g, sem nenhum dado inventado):
- **Herói `ink`** que ocupa o alto da tela: marca uma vez só + wordmark
  "Panela"; embaixo, colado na folha, o título "Divida a conta sem cobrar
  ninguém no grupo." (30/700) e uma frase por modo (`#a8ab9f`, a mesma do
  herói do Início). No canto, **anéis concêntricos** bem discretos
  (`_PotRings`: a panela vista de cima, `textOnInk` a 2-13%, entram de dentro
  pra fora uma vez só, ~0,9 s, parados com reduzir movimento). É textura, não
  ícone.
- **Folha `paper`** de cantos 32 ancorada embaixo (`SliverFillRemaining`
  sem corpo rolável: herói estica em tela alta, tudo rola em tela baixa). No
  escuro um arco `inkEdge` desenha a borda de cima (`_SheetEdgePainter`).
- **Segmentado Entrar | Criar conta** do handoff, com o fundo do item ativo
  deslizando (`AnimatedAlign` + `AppMotion.emphasized`) e toque de seleção.
- Cadastro: nome, e-mail e senha. **Sem chave Pix** (opcional no backend,
  cadastra depois no Perfil). Regra da senha à vista ("Pelo menos 6
  caracteres") que acende em `receber` com check quando cumpre.
- Validação inline (`_touched` + `_submitted`): erro só depois de sair do
  campo com algo digitado ou ao enviar. Tentativa recusada (campo inválido ou
  erro do servidor): o formulário **balança** 6 px por 300 ms e o aparelho
  vibra (`AppHaptics.error`). Entrou: `AppHaptics.success`. Botão vira
  "Entrando"/"Criando conta" com o spinner.
- E-mail sem corretor (`AppInput.autocorrect: false`), `AutofillGroup`.
- Teclado aberto: título e frase recolhem (`RevealSize`), sobra a marca e a
  folha logo acima do teclado.

**Bug que a versão do agente tinha (corrigido, com teste de regressão)**: com
o teclado aberto ela tirava o título da **mesma `Column`** do formulário
(`if (!keyboardOpen) ...[...]`). O Flutter casa filhos sem chave por posição,
então o `Entrance` do título passava a receber o formulário e os campos eram
recriados: o foco caía no meio do toque e o teclado abria e fechava sozinho.
No emulador só a senha "não aceitava toque" (o teclado do e-mail estava
flutuante e não gera `viewInsets`); num celular real seria **todo campo**.
Agora a folha nunca muda de posição na árvore. Teste: `a focused field keeps
focus when the keyboard opens (regression)`.

**`AppInput` (vale pro app todo)**: a caixa inteira de 52 foca ao toque (antes
o `TextField` colapsado só aceitava toque na linha do texto), borda e anel de
foco animados (o anel aparece também no erro, em `pagar`), ícone do prefixo
escurece no foco, erro com ícone `circleAlert`, olho com troca animada,
`autocorrect`, e a mensagem abre com `RevealSize` (ver abaixo).

**Armadilhas**:
- `SliverFillRemaining(hasScrollBody: false)` mede o filho pelos
  **intrínsecos**: `AnimatedSize` informa o tamanho final (não o animado) e
  estourava no meio da animação; `ConstrainedBox(maxWidth)` mede o texto na
  largura cheia (menos linhas). Por isso `RevealSize` (novo, em `motion.dart`:
  `AnimatedSwitcher` + `SizeTransition`, intrínseco certo em todo quadro) e
  nada de `maxWidth` no título.
- Nos testes, `tester.ensureVisible` só rola no próximo quadro: um `tap` logo
  depois usava a posição antiga. Os testes do login fazem `pumpAndSettle`
  entre os dois.
- `viewInsets` tem que ser lido **acima** do `Scaffold` (no `body` ele chega
  zerado) e o rodapé usa `viewPadding.bottom` com o teclado fechado.
- O Gboard do emulador às vezes fica flutuante (sem `viewInsets`); `adb shell
  input keyevent 66` nem sempre aciona a ação "concluir" do teclado.

## Camada de acabamento (motion, toque e feedback)

Pedido do autor: "deixar extremamente bonito e elegante, máximo de
usabilidade". Mudanças que valem pro app inteiro:
- **`AppHaptics`** (`core/theme/app_haptics.dart`): `selection` (aba,
  segmentado, "+"), `success` e `error`. Antes o app não vibrava em nada.
- **`AppSnackBar`** (`core/widgets/app_snack_bar.dart`): toda mensagem de
  rodapé passa por ele, com ícone pelo tom (check `#4ec294`, alerta
  `#e98b64`, info) e a vibração combinando. Uma mensagem nova substitui a da
  tela em vez de entrar na fila. `showOn(messenger, ...)` pra quem guardou o
  `ScaffoldMessengerState` antes de um `await`.
- **Barra de abas**: o fundo da aba ativa é um só e **desliza** até a aba
  tocada (passa por baixo do "+"), ícone cresce com `emphasized`; a tinta do
  toque agora aparece (`Material` transparente por cima do fundo).
- **Sinal de menos tipográfico** (U+2212) em todo `MoneyText`
  (`MoneyText.formatSigned`): "−R$ 105,33" em vez do hífen curto; o sinal sai
  dos centavos (um -0,004 não vira "−R$ 0,00").
- **Saldo do Início conta** a partir de zero quando chega
  (`AnimatedNumber.countFrom`, 650 ms, só no herói e nos dois cartões; listas
  nascem no valor certo). Reduzir movimento: sem contagem.
- **"Lembrar" / "Cobrar" / pedir chave Pix eram de mentira**: só mostravam
  "foi lembrado(a)" e não avisavam ninguém. Agora copiam uma mensagem pronta
  (`reminderMessage` / `askPixKeyMessage` em `dashboard_format.dart`, com a
  sua chave Pix quando houver) e o aviso diz "Lembrete copiado. Cole na
  conversa com Bruna." O Panela não tem canal de mensagem; isso fica honesto
  pro teste de usabilidade e pra banca.
- **Aba Panelas** com o mesmo cartão de "Panelas abertas" do Início
  (pessoas, despesas, total, "você deve"/"sobra pra você", barra de quem
  pagou), em ABERTAS e ENCERRADAS, subtítulo que conta ("1 aberta") e
  recarga ao voltar de uma panela. `GroupsListViewModel` busca membros,
  despesas e saldos por panela (cada um cai pra vazio sozinho se falhar).
- **`InkIconButton`**: um só botão de voltar/fechar/menu/sino nos headers
  `ink`, com o "afundar" ao toque; fechar passou de 40 pra 44 de alvo. No
  header da panela, sem o menu ⋯, o status fica à direita.
- Toque de seleção no segmentado da divisão, chips de categoria/envelope,
  checkboxes de amigos, switch de tema e abas da panela. Salvar despesa
  agora confirma ("Despesa salva...", com atalho "Ver").
- **Segmentado no escuro**: o item ativo era `surface` sobre trilha
  `surfaceAlt` (mais escuro que a trilha, parecia afundado); agora trilha
  afundada e item `lineStrong`, como os segmentados do sistema.
- **Perfil sem chave Pix**: o cartão explica a consequência e a ação vira
  o botão "Cadastrar chave Pix" (antes era um lápis ao lado do aviso).
- Nova panela: "divisão igual entre 1" some com só você no rodapé.
- `AuthGate` troca login ⇄ app com fade + assentar de 98,5% pra 100%.

## Login: boas-vindas + folha (2026-10-14)

O autor recusou a versão com anéis e o selo e pediu pra pesquisar padrões e
surpreender. Plano e pesquisa no histórico do git (`.claude/PLANO_LOGIN.md`, removido em 31/10). Como ficou:
- **Boas-vindas** (`ink`): marca no canto, ilustração `_SplitReceipt`
  (um cupom de papel com barras abstratas é cortado por uma tesoura em 3
  tiras, as tiras se afastam e uma pessoa aparece embaixo de cada uma; a
  barra do TOTAL é dividida junto), título "Divida a conta, não a amizade." e
  dois botões no rodapé: "Criar conta" e "Já tenho conta" (variante nova
  `AppButtonVariant.ghostOnInk`). Animação uma vez só (~2,2 s), num
  `CustomPainter` só (o cupom desenhado 3 vezes, cada vez recortado na sua
  coluna); escala com o espaço (até 1,25x). Sem sombra (recortada por tira
  virava retângulo escuro).
- **Folha** sobre a boas-vindas (fundo escurece): título por modo, fechar no
  "x", BACK, toque fora ou arrastando a alça. Sempre montada
  (`Visibility(maintainState)`), `Scaffold(resizeToAvoidBottomInset:
  false)` e a folha sobe com `viewInsets`. Troca de modo pelo link no pé.
- Testes reescritos com chaves (`LoginScreen.registerCtaKey`,
  `loginCtaKey`, `submitKey`, `switchModeKey`, `closeSheetKey`); 230
  testes. Capturas em `imagens/testes_realizados_pela_ia/login_redesign/`
  (as das versões anteriores em `descartadas/`).

## Notificações push (FCM, 2026-10-14)

- Projeto Firebase `panela-babab` (plano Spark), app Android
  `host.panela.panela_flutter`; `android/app/google-services.json` no git
  (é configuração do cliente, não segredo). A **chave de serviço** fica em
  `panela-app/secrets/firebase-service-account.json` (pasta fora do git,
  montada no container em `/app/secrets`; sem ela o push só fica desligado).
- **Backend**: tabela `DeviceTokens` (migration `AddDeviceTokens`),
  `POST /api/notifications/devices` e `.../devices/remove`.
  `NotificationService.AddAsync` (por onde passa toda notificação) põe o push
  numa fila; `PushDispatcher` (BackgroundService + FirebaseAdmin) envia, tira
  tokens mortos e monta título/texto por tipo (troca "grupo" por "panela" e
  acrescenta "Sua parte: R$ X").
- **App**: `core/push/push_service.dart`. Registra o token depois do login e
  ao abrir já logado (pede a permissão do Android 13+), tira no logout,
  mostra a notificação com o app aberto (`flutter_local_notifications`, canal
  `panela_novidades`, ícone `ic_notification` em silhueta) e o toque abre a
  panela (`navigatorKey` no `MaterialApp`). Sem Firebase (testes), no-op.
- Rebuild da API mantendo o banco do teste:
  `DATABASE_URL=postgresql://postgres:postgres@postgres:5432/panela_teste
  docker compose -f docker-compose.dev.yml up -d --build api`.

## Resultados da IA em folha própria + "reserva" (2026-10-14)

- **Folha de IA** (`core/widgets/ai_sheet.dart`, `showAiSheet`): o resumo
  da panela e as sugestões do planejamento cresciam como texto corrido
  dentro do cartão. Agora o cartão é só a porta de entrada e o resultado
  abre numa folha: cabeçalho com `sparkles` em `iaBg`, estado "pensando"
  (`AiThinking`: ícone pulsando, frases de progresso trocando a cada 1,6 s,
  linhas-fantasma), erro com "Tentar de novo" (`AiSheetError`) e rodapé fixo
  com as ações. `body`/`footer` reconstroem com o viewmodel; `footer`
  devolvendo `null` some com a linha divisória (senão sobra um traço vazio
  durante o carregamento).
- Resumo: citação com barra `ia`, `SelectableText`, "Copiar" que vira
  "Copiado" no próprio botão (o SnackBar ficaria atrás da folha) e "Gerar de
  novo". Sugestões: lista editável com "Adicionar N itens · R$ X" fixo; o
  aviso "N reservas adicionadas" roda depois de a folha fechar. Fechar sem
  decidir mantém o resultado: o cartão vira "Ver resumo" / "Ver sugestões
  (N)".
- **"Envelope" virou "reserva"** em todos os textos (o autor achou pouco
  intuitivo; casa com o botão "Reservar valor"). Nomes internos de classe
  (`ExpenseEnvelopeCard` etc.) ficaram como estavam.

## Ideias do Pierre: alerta de reserva, categoria automática, fechamento (2026-10-14)

O autor gostou do Pierre (CloudWalk, finanças pessoais com IA) e escolheu 3
ideias. Backend `c6cf919`, app `7d10e0d`.
- **Alerta de orçamento** (`budget_alert`): despesa nova que faz a reserva
  vinculada ou o orçamento da panela cruzar 80% ou passar de 100% avisa a
  panela toda (Novidades + push). Só no cruzamento, no máximo um aviso por
  despesa (o mais grave); "Acerto Pix" fica fora da conta. Na tela: 80% com
  `gauge` neutro, estourado com `triangle-alert` em `pagar`.
- **Categoria automática**: `Expense.Categoria` (migration
  `AddExpenseCategoria`), enviada pelo app (`activeCategory`). Na Nova
  despesa a descrição marca a reserva sozinha (`matchPlanItem`: palavra
  distintiva do nome, ou a única reserva da categoria da palavra-chave) e o
  cartão diz "Escolhida pela descrição. Toque na reserva pra desfazer."; sem
  casar nada local, depois de 900 ms parado pergunta à IA
  (`POST /api/ai/group/{id}/categorize`, Haiku) e marca com `sparkles`.
  Tocar num chip de reserva devolve a escolha pra pessoa de vez. Lista e
  detalhe usam a categoria salva (antigas: palavra-chave).
- **Resumo de fechamento**: ao finalizar, cada membro recebe "Gasto total
  de R$ X. Sua parte foi R$ Y e você tem R$ Z a receber / ainda deve / está
  quite", com o saldo em `valor` (aparece com sinal nas Novidades).
- Armadilhas: `dart format` neste projeto reformata linhas que não são
  suas (o código não segue o formatador); não rodar em pasta inteira.
  Emulador sem push: reiniciar o Google Play Services
  (`adb shell am force-stop com.google.android.gms`) resolveu.
  `using System.Text.RegularExpressions` no `ExpenseService` conflita com o
  modelo `Group`; usar o nome qualificado.

## Revisão do autor: data por partes, R$, reservas, despesa só sua (2026-10-14)

Backend `cb852b2`, app `697bbdd`.
- **Data e hora do evento por partes** (`core/widgets/date_parts_field.dart`:
  `DatePartsField`/`TimePartsField`, `DateParts`/`TimeParts`): um campo por
  parte, pula sozinho, apagar em parte vazia volta, toque seleciona a parte;
  calendário/relógio do Material em pt-BR (`flutter_localizations`, locale
  fixo `pt_BR`; `intl` fixado em ^0.20.2, que é o que o SDK exige). As
  funções de data em texto (`parsePlanDateInput` etc.) saíram.
- `AppInput.prefixText` ("R$" no orçamento e no valor da reserva).
- Nova despesa: reservas em duas colunas, largura toda, com "R$ X de R$ Y"
  e barrinha; interruptor "Dividir com a panela" (desligado = só você).
- Bug do "+R$ 165,50": a lista aproximava o impacto por `amount /
  participantes` e a cota 0% contava. API devolve `minhaParte`; cotas zero
  não são gravadas nem enviadas; só quem está na divisão é notificado.
- Armadilha: em `node -e`, `'R$'` dentro do texto de substituição de
  `String.replace` vira o padrão `$'` e duplica o arquivo; usar
  split/join (scratchpad `edlit.js`).

## Encerrar a panela e relatório em PDF (2026-10-16)

Backend `18e602e`, app `8ecaa5a`. No Expo havia "Finalizar" + tela "Rateio
Finalizado"; a migração tinha deixado de fora.
- **Encerrar** (`PUT /api/groups/{id}/finalize`): só o criador (403), com ao
  menos uma despesa real (400). App: "Fechar a panela" no fim do Resumo
  (`group_closing.dart`), confirmação listando o que muda; encerrada, o
  cartão "Panela encerrada" vai pro topo, some a barra "Nova despesa" e o
  "Planejar com IA".
- **Relatório PDF** (`GET /api/reports/group/{id}/pdf`, só membros): parcial
  ou final, "Ver relatório" (`open_filex`) e "Compartilhar" (`share_plus`,
  arquivo temporário via `path_provider`). `PdfService` reescrito com os
  tokens do redesenho; dinheiro sempre "R$ 1.234,56" (formatação manual,
  sem depender da cultura do container); acertos Pix fora do gasto;
  categoria das antigas por `CategoriaInferida` (mesmas palavras do app).
- **Encerrar não quita dívida**: saldo do Início conta panelas encerradas
  com pendência; "Acerto Pix" pode ser lançado e desfeito em panela
  encerrada (gasto comum não).
- Armadilhas: `using System.Text.RegularExpressions` conflita com o modelo
  `Group` (usar alias `Regex = ...`); em `testWidgets`, carregar viewmodel
  com `tester.runAsync`, não `Future.delayed` solto (o teste trava sem
  saída); a fonte padrão do QuestPDF não tem "→" (vira quadrado).

## Noite de testes e prints (2026-10-16/17)

Sem mudança de tela no app; tudo commitado na `main`, nada pushado.
- **Testes funcionais da API** (`scripts/testes-funcionais.mjs`, relatório
  em `avaliacao/testes-funcionais/`): parte A (FT-01 a FT-15, fluxos) passa
  inteira. Achou e corrigiu a divisão igual que perdia um centavo (o resto
  vai pro pagador e depois por ordem de entrada).
- **Permissões**: a parte B (PB-01 a PB-05) mostrou que não-membro conseguia
  ver/mexer em panela alheia. Correção na branch `fix/permissoes-panela`
  (20/20 com ela), **não mergeada**: mexe em autorização, espera o autor.
- **Testes unitários do backend** (`panela_backend_tests/`, xUnit + EF
  InMemory, `scripts/testes-backend.sh` roda no container do SDK): 35.
- **Resumo da IA com panela quite**: o prompt ia sem nenhum saldo e a IA
  respondia que "não recebeu valores" (saía no PDF). Agora frase fixa sem
  chamar a IA, PDF sem o bloco quando está quite, e os valores vão no
  prompt como "R$ 150,00".
- **Prints** 17 a 24b no claro + 06/06b/10/10b/11 refeitos
  (`imagens/telas/LEIA-ME.md`). Armadilhas do emulador: a barra flutuante
  do Gboard cobre a tela (trocar pra barra horizontal e tocar no ✓ antes de
  capturar); snackbar com ação não some sozinho com o uiautomator ativo
  (tocar na ação).

## Revisão do autor de 29/10: etapas, notificações, LGPD

Pedidos do autor (WhatsApp, 29/10), todos commitados e testados no emulador.
- **Ações destrutivas em vermelho**: `AppButtonVariant.dangerSolid` (fundo
  `pagar`; no escuro rótulo `ink` pelo contraste) nas confirmações finais;
  `danger` contornado no botão que só abre a confirmação.
- **Planejamento em 3 etapas** (`plan_wizard_screen.dart`): Evento (data
  obrigatória) → Reservas (à mão ou IA) → Revisar e "Salvar planejamento".
  `PlanViewModel` tem modo rascunho (`startEditing`/`commitDraft`): nada vai
  pro servidor antes do Salvar, e o Salvar manda só as diferenças. A IA
  recebe data, local, teto e o que já foi reservado. A `PlanScreen` virou
  resumo só de leitura com "Editar planejamento".
- **Nova panela em 3 etapas**: A panela → Quem participa → Pronto, com "Abrir
  e planejar agora" (abre a `PlanScreen(startWizard: true)`). Indicador
  compartilhado `core/widgets/step_progress.dart`.
- **Notificações**: `NotificationRouter` decide o destino por tipo (despesa →
  aba Despesas, entrou → Pessoas, alerta → Planejamento, convite → Novidades,
  amizade → aba Amigos via `RootShell.tabRequest`). Push aberto marca como
  lido; com o app aberto usa `BigTextStyle` e o nome da panela; o Início
  atualiza o sino na hora (`PushService.received`). Servidor: títulos com
  assunto e panela, `grupoNome` nos dados.
- **LGPD**: tela "Termos e privacidade" (`features/legal/`), aceite
  obrigatório no cadastro, servidor recusa sem aceite e grava
  `Users.TermosAceitosEm`/`TermosVersao`. Contato da LGPD em
  `legal_texts.dart` (`contatoPrivacidade`, vazio até o autor definir).
- Armadilhas: o Photon público às vezes leva 6 a 9 s (timeout do servidor
  subiu pra 10 s); o APK release não tinha `INTERNET` no manifesto principal.

## Revisão do autor de 31/10: 18 pedidos do WhatsApp

Sete lotes (`b30a5a9` a `449bf39`) e um ajuste (`eb6779f`). App com 277
testes e backend com 72. Tudo foi conferido na API local; as telas novas
também foram vistas no emulador.
- **Lotes 1 e 2**: celebração ao lançar uma despesa (o aviso "Ver" saiu;
  `persist: false` no `AppSnackBar`). Cores semânticas: Encerrada em
  `pagar`, Aberta e Ativa em `receber`, valores com sinal colorido. Botão
  `outline` com fundo `surfaceAlt`. Foto da pessoa em todas as listas
  (`MemberAvatar.userId`). Busca de local mundial (Photon com
  `location_bias`, sem bbox). Toque no push com o app fechado volta a abrir
  o destino (`getNotificationAppLaunchDetails`). A categoria é escolhida
  pelo nome da reserva.
- **Lote 3**: `AiGuard`, um filtro regex estreito mais um system prompt.
  Pedido perigoso recebe "RECUSADO", que vira 422 com mensagem. Sugestões
  da IA em cartões. Data de término do evento (`PlanoEvento.DataFim`): no
  passo a passo, no cartão como período e no contexto da IA.
- **Lote 4**: "Convidar amigo" busca primeiro (`GET /api/users/lookup`) e
  mostra quem é. A folha de perfil da pessoa (`features/people/`,
  `GET /api/users/{id}/card`) mostra o Pix só para amigo ou quem divide
  panela. "Convidar pessoas" na aba Pessoas. Mixin `LiveRefresh`
  (`core/push/live_refresh.dart`) recarrega no push e na volta ao app.
  **Correção de segurança**: `PUT /api/friends/requests/{id}/accept|reject`
  aceitava o id de qualquer pessoa e não avisava o remetente. Agora usa
  `ResponderSolicitacaoAsync`.
- **Lote 5**: "Nova reserva" de dentro da Nova despesa. O
  `_PlanItemDialog` passou a receber callbacks (`showNewReservaDialog`).
- **Lote 6**: foto da panela (`POST/DELETE /api/groups/{id}/photo`,
  `Group.FotoEm`, `GrupoDto.FotoUrl` com `?v=`). Os arquivos ficam em
  `wwwroot/avatars/groups/`, dentro do volume que já existe. Folha "Editar
  panela" com foto, nome e descrição; `GroupAvatar` no cabeçalho e nos
  cartões.
- **Lote 7**: a IA de sugestão devolve quantidade, unidade e preço
  unitário; `SugestaoParser` calcula o total e escreve a conta. Usa o
  período e o local do plano, descarta item zerado e, se passar do teto,
  pede de novo uma vez.
- Armadilhas:
  - `dart format` sem `-l 120` (ou na pasta inteira) reformata arquivos
    que não foram tocados. Formatar só os arquivos editados, com `-l 120`.
  - Collection-if com `else` não leva vírgula antes do `else`.
  - O claim do JWT é `userId`, não `NameIdentifier`.

## Rascunho do planejamento guardado no aparelho (2026-11-02)
- Origem: teste de usabilidade remoto (P10). O participante preencheu o
  planejamento, saiu da tela e seguiu achando que tinha salvo. Nada chegou
  ao servidor.
- Bug achado no caminho: na 1a etapa, o que só estava digitado (antes de
  "Continuar") não contava como mudança, então o X fechava sem perguntar.
- Agora (`planning/data/plan_draft_store.dart`, chave por pessoa e panela):
  - o rascunho vai pro `SharedPreferences` ao mudar algo (com espera de
    400 ms), ao trocar de etapa e quando o app sai da frente
    (`didChangeAppLifecycleState`), porque o Android pode matar o app;
  - sair com algo preenchido abre "Sair sem salvar?": continuar
    planejando, sair e terminar depois (guarda) ou descartar (apaga);
  - reabrir o passo a passo retoma a etapa e os campos, com o aviso
    "Você continuou de onde parou";
  - o cartão do Resumo vira "Planejamento não salvo" e a `PlanScreen`
    mostra o bloco "Continuar de onde parei";
  - salvar ou descartar apaga o rascunho guardado.
- Não foi pro servidor nem pro APK durante o teste de usabilidade (todos os
  participantes usam a mesma versão). Testes em `test/plan_draft_test.dart`.

## "Quanto você deve e pra quem" na panela (2026-11-02)
- Origem: T5 do teste de usabilidade remoto, que ficou em 3 de 5 (60%).
  - P10 respondeu "150": leu o "SUA PARTE R$ 150" do cabeçalho como dívida.
  - P9 respondeu "20 pro Caio e 100 pra Bruna": somou o efeito de cada
    despesa na aba Despesas (-100, -20) e ignorou a que ele pagou (+60).
  - O acerto certo (Você para Bruna, R$ 60) estava no 3o cartão do Resumo,
    no meio das transferências dos outros.
- Agora:
  - o cabeçalho mostra o saldo final: "VOCÊ DEVE", "VOCÊ RECEBE" ou "VOCÊ
    ESTÁ QUITE" (`positionLabel`/`positionValue`). Continua neutro, porque
    header nunca leva verde. "Sua parte" segue no detalhe da despesa e no
    fechamento;
  - o Resumo abre com o cartão "Seu acerto": "Você deve para Bruna Lima
    R$ 60,00" (em `pagar`), com o botão "Ver o Pix de Bruna", que abre a
    ficha da pessoa com a chave para copiar; quem recebe vê "Caio Rocha
    deve para você" (em `receber`).
- De quebra: o título "Acerto sugerido" passou a `Expanded`. Com fonte
  larga, ele empurrava a contagem de transferências para fora do cartão.
- Prints do TCC que mostram o cabeçalho da panela com "SUA PARTE" ficam
  desatualizados quando isso for publicado.
- Sem deploy e sem APK enquanto o teste de usabilidade roda. Testes em
  `test/my_settlement_test.dart`.

## Aviso de data no passado no planejamento (2026-11-02)
- Origem: P9 colocou 2011 no ano da viagem (T3) e o app aceitou calado.
- Na etapa do evento, se o início já passou, aparece embaixo das datas:
  "Essa data já passou. Confira o ano." Só avisa, não bloqueia. Também não
  avisa quando a data é a mesma já gravada, porque o planejamento pode ser
  revisto depois do evento.
- O TCC diz que isso ficou como trabalho futuro. Se for publicado antes da
  entrega, é preciso ajustar esse trecho (Resultados e Considerações
  Finais).

## Tutorial e "Primeiros passos" (2026-11-03)
- Origem: no teste de usabilidade, os erros foram de ordem e de etapa esquecida
  (reserva criada sem orçamento, planejamento sem salvar, chave Pix sem salvar,
  R$ 90 lançado como R$ 270), e o P6 pediu um tutorial. Pedido do autor: o app
  precisa guiar o usuário.
- **Tutorial** (`features/onboarding/presentation/tutorial_screen.dart`):
  - na primeira entrada de cada conta neste aparelho, uma folha oferece
    "Ver o tutorial" ou "Agora não";
  - são 4 passos, na ordem de uma panela (criar, planejar, lançar, acertar
    pelo Pix), cada um com uma dica do erro que o teste mostrou;
  - dá para rever em Perfil > "Como usar o Panela";
  - só o `AuthGate` liga a oferta (`RootShell.offerTutorial`), então os testes
    do shell não veem a folha.
- **"Primeiros passos"** no Resumo da panela (`group_summary_tab.dart`):
  - checklist com convidar, planejar o orçamento, lançar a primeira despesa e
    cadastrar a chave Pix, cada etapa marcada pelo que já existe;
  - uma reserva sem orçamento não conta como planejado (o caso do P2);
  - a próxima etapa pendente ganha a dica e o botão da ação (o Pix abre o
    diálogo do Perfil sem sair da panela);
  - o cartão some quando tudo está feito, e "Ocultar" fica guardado no
    aparelho (`OnboardingStore`).
- Sem deploy e sem APK antes de 08/11. Testes em `test/onboarding_test.dart`.

## Guia do primeiro evento (2026-11-07)
- Pedido do autor: em vez de só ler o tutorial, a pessoa faz o próprio evento
  com um "helper" por cima das telas de verdade, que foca onde tocar ou
  escrever. A boas-vindas (e Perfil > "Como usar o Panela") oferece "Criar com
  o guia", "Só ver como funciona" (visão geral, agora com 8 passos: os 4 da
  panela mais Saldo, Amigos, IA e Fechar) e "Agora não".
- **Motor** (`features/onboarding/guide/guide.dart`), sem pacote novo:
  - `GuideTarget(id:)` marca o lugar (não muda o desenho); `GuideHost` fica no
    `builder` do `MaterialApp`, acima do `Navigator`, e desenha o escurecido
    com recorte e o balão; `GuideRouteObserver` em `navigatorObservers`;
  - toque dentro do recorte passa para a tela (o `hitTest` do escurecido
    devolve `false` ali); fora, para. O voltar do Android continua valendo;
  - passo `next` avança no "Próximo"; passo `tap` avança sozinho quando o alvo
    do passo seguinte aparece (botão desabilitado: nada muda, o guia espera);
  - alvo só conta na rota do topo e com a animação de entrada terminada, por
    isso diálogos e folhas pausam o guia; depois de 900 ms pausado numa tela
    cheia, aparece "Guia pausado" com "Sair";
  - voltou uma tela: volta ao último passo visível do capítulo; pulou etapa
    ("Só abrir a panela"): avança até o primeiro visível adiante. Os dois
    saltos só valem com o alvo à vista por 250 ms;
  - confere a posição num callback depois de cada quadro (persistent frame
    callback), então parado não roda nada; alvo cortado rola com
    `Scrollable.ensureVisible`; o balão fica abaixo do alvo, acima se não
    couber, e respeita o teclado.
- **Roteiro** (`first_event_tour.dart`): 27 passos em 4 capítulos (criar,
  planejar, primeira despesa, acertar), com os textos dos erros do teste
  (valor total e não a parte, reserva com valor, salvar o planejamento, Pix).
- **Armadilhas achadas no emulador:**
  - a `PlanScreen` vazia aparece por um instante antes de empilhar o passo a
    passo; com o cabeçalho marcado como alvo, o guia saltava para
    "Planejamento salvo" e, na volta, caía no "Continuar" pulando os campos.
    Hoje o cabeçalho só é alvo com planejamento salvo, e há a confirmação de
    250 ms em todo salto;
  - o último passo da Nova panela cita "Só abrir a panela", então o destaque
    cobre os dois botões (senão o guia bloquearia o que o texto oferece);
  - `TweenAnimationBuilder` não aceita `end` nulo (balão central sem
    recorte): o escurecido sem recorte é desenhado direto.
- **Correção junto:** "Abrir e planejar agora" empilhava a `PlanScreen` por
  fora da panela, que não recarregava ao voltar (seguia "Planejar esta
  panela"). Agora `GroupDetailScreen(planOnOpen: true)` abre o planejamento
  pelo mesmo `_openPlan` do cartão, que recarrega.
- Testes em `test/guide_test.dart` (recorte, bloqueio fora dele, avanço,
  volta, pausa, ids do roteiro existindo nas telas, sem travessão, folha de
  ajuda). Percorrido inteiro no emulador contra o backend local em 07/11.

## Aba Plano na panela (2026-11-09, versão 1.2.0)

Pedido do autor: o planejamento só abria tocando no cartão Orçamento do
Resumo. A panela passou a ter 4 abas (Resumo, Despesas, Plano, Pessoas).

- `planning/presentation/widgets/plan_overview.dart`: os cartões do
  planejamento (evento, reservas, por categoria, início, rascunho, encerrada)
  saíram da `PlanScreen` para servir a tela e a aba. `PlanBudgetNumbers` é o
  "realizado de planejado" com a barra, usado também no cartão Orçamento.
- `groups/presentation/widgets/group_plan_tab.dart`: a aba só cria o
  `PlanViewModel` na primeira vez que aparece; recarrega em silêncio ao voltar
  a ela e quando o `plan` da panela muda (despesa lançada). Com o passo a passo
  aberto, não recarrega. `PlanViewModel.load(silent:)` mantém os dados se a
  recarga falhar, e o `notifyListeners` é ignorado depois do `dispose`.
- O cartão Orçamento do Resumo agora troca para a aba Plano; sem planejamento,
  "Planejar esta panela" segue abrindo o passo a passo. A notificação de
  orçamento continua abrindo a `PlanScreen`.
- Rótulos das abas com `FittedBox`: 4 abas cabem em 320 px com fonte 1,5x.
- Guia: "Quatro abas" e o passo "Planejamento salvo" citam a aba Plano.
- Teste: `test/group_plan_tab_test.dart` (8). Prints novos do TCC
  (`panela-resumo.jpg`, `panela-despesas.jpg`, `panela-plano.jpg`) no mesmo
  cenário fictício, backend local.

Também na 1.1.1: o ícone do calendário saía do campo de data com dois campos
lado a lado (cerca de 152 px). As larguras agora são fixas e somadas; sem
espaço, o ícone some (`test/date_parts_field_test.dart`).

## Editar despesa (2026-11-24, versão 1.3.0)

Pedido da banca: CRUD completo de despesas. A edição reusa a Nova despesa
(1c) em modo edição; nada de tela nova. Backend: `GET` e `PUT
/api/expenses/{id}` (contrato em `ExpenseDtos.cs`, `AtualizarDespesaDto`).

- `ExpenseRepository.fetchExpense` / `updateExpense` + modelo
  `ExpenseDetail` (com `ehAcerto` e `splits` no formato do POST; `mode` aceita
  texto ou o número do enum). O PUT substitui tudo: `itemPlanejadoId` e
  `categoria` vão sempre no corpo (nulo desvincula/limpa); `data` vai nula se
  o dia não mudou (o backend mantém a atual), senão o dia novo com a hora da
  original, em UTC.
- `AddExpenseViewModel(expenseId:)`: carrega a despesa junto com membros e
  plano e reconstrói a divisão a partir dos splits (sempre em reais): uma
  cota só de quem pagou com o total = "Dividir com a panela" desligado;
  `Equal` com a panela inteira e cotas iguais (1 centavo de tolerância) =
  Igual; `Percentage` = Porcentagem com `cota / total * 100` (0% para quem
  ficou fora); `FixedAmount`, ou `Equal` com só parte da panela = Valor fixo
  com a cota exata. **Armadilha**: participante que saiu da panela vem no
  GET, mas reenviar dá 400 "Participante não é membro ativo"; ele fica fora
  do formulário e a tela mostra um aviso para revisar a divisão (no Igual o
  total já se reparte entre quem ficou, e salvar fica liberado).
- O pagador não muda: `payerId`/`payerName` vêm da despesa (header "Pago por
  Bruno Teste"; "Só Bruno paga" no interruptor). Na edição: título "Editar
  despesa", campo "Data da despesa" (`DatePartsField`, sem data futura), sem
  "Ler cupom", sem autofocus no valor, botão "Salvar alterações" só com
  alguma mudança ("Nenhuma alteração para salvar"). "Sair sem salvar?" usa o
  mesmo `confirmDiscardDraft`. Acerto (`ehAcerto`) não abre o formulário:
  mostra "Acertos não podem ser editados. Apague e registre de novo." com
  "Voltar".
- Ponto de entrada: aba Despesas > tocar na despesa > folha de detalhe,
  "Editar" ao lado de "Excluir". Não aparece em panela encerrada nem em
  acerto Pix (`GroupDetailViewModel.canEditExpense`). Salvou: fecha, recarrega
  a panela em silêncio (`onExpenseEdited`, limpa o resumo de IA) e mostra
  "Despesa atualizada. Saldos recalculados.".
- Notificação `expense_updated`: `NotificationKind.expenseUpdated` (ícone
  `pencil` neutro, sem leitura de dinheiro, `valor` pode vir nulo) e abre a
  panela na aba Despesas, como `new_expense`.
- Testes: `test/edit_expense_test.dart` (24). Validado no Chrome contra o
  backend local: porcentagem 50/30/20 reabriu certa, salvar 60/30/10 mudou o
  saldo de R$ 80 para R$ 60, acerto sem "Editar", despesa de outra pessoa com
  o pagador dela, e o 400 de panela encerrada aparece na tela.
