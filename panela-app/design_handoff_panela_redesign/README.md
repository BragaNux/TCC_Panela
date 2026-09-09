# Handoff: Redesenho do Panela (app de rateio)

## Visão geral

Redesenho completo do app mobile **Panela** (`BragaNux/TCC_Panela`, pasta `panela-app/panela_mobile`, React Native + Expo + TypeScript). O app existente funciona: grupos, despesas, rateio, amizades, notificações, Pix Copia e Cola, resumo por IA. O que muda é **hierarquia, semântica de cor, tipografia e responsividade de texto** — nenhuma regra de negócio nova.

A decisão central: **o app abre no saldo pessoal do usuário** ("quanto eu devo / quanto vão me pagar") em vez de "total movimentado", e a ação de pagar via Pix sai da 4ª aba de dentro de um grupo para a primeira dobra da home.

## Sobre os arquivos deste pacote

Os `.dc.html` deste bundle são **referências de design feitas em HTML** — protótipos que mostram aparência e comportamento pretendidos. **Não são código de produção para copiar.** A tarefa é **recriar estas telas no ambiente já existente do repo**: React Native 0.81 + Expo 54, `StyleSheet.create`, `@react-navigation` (native-stack + bottom-tabs), `zustand` para estado, `lucide-react-native` para ícones, `axios` em `src/services/api.ts`.

Abra os arquivos num navegador (precisa do `support.js` ao lado, já incluído; requer internet para as fontes do Google e os ícones lucide via CDN):

- **`Panela Redesenho.dc.html`** — as 9 telas propostas, interativas (abas, seleção de amigos, toggles). É a fonte da verdade visual.
- **`Panela Telas Atuais.dc.html`** — retrato fiel do app hoje, reconstruído a partir dos `StyleSheet` originais. Use para comparar antes/depois e entender o que está sendo substituído.
- **`Panela Handoff Dev.dc.html`** — **leia este primeiro**: tokens prontos, setup de fontes, os 4 helpers, mapa arquivo-por-arquivo, lacunas de backend e armadilhas de RN. Este README repete o essencial, mas aquele arquivo tem os blocos de código completos.

## Fidelidade

**Alta fidelidade (hifi).** Cores, tipografia, espaçamentos, raios e estados são finais. Recrie pixel a pixel usando os padrões do repo. Onde este documento e o HTML divergirem, o HTML manda.

## Repositório e escopo

- Repo: `BragaNux/TCC_Panela`, branch `main`, subpasta `panela-app/panela_mobile`
- Backend .NET em `panela-app/panela_backend` (só precisa mexer nos 3 endpoints da seção "Lacunas de backend")
- Nenhum arquivo de tela novo é necessário; as 9 telas mapeiam para telas existentes

---

## Design tokens

### Cores

Substitua **todo** o `src/constants/colors.ts`. Apague `colors-emerald.ts` e `colors-professional.ts` (paletas mortas).

| Token | Hex | Uso |
| --- | --- | --- |
| `paper` | `#f4f1ea` | fundo de tela (claro) |
| `surface` | `#fffefb` | cartão |
| `surfaceAlt` | `#f0ede3` | chip, avatar neutro, aba inativa, ícone-bubble |
| `ink` | `#1b1d18` | faixa de header, botão escuro, texto forte |
| `line` | `#e2ded3` | borda de cartão |
| `lineStrong` | `#d8d4c8` | borda de input e de botão secundário |
| `divider` | `#f0ede3` | separador interno de cartão |
| `text` | `#1b1d18` | texto principal |
| `textBody` | `#4b4e46` | texto corrido |
| `textMuted` | `#85887d` | rótulo, metadado |
| `textOnInk` | `#f4f1ea` | texto sobre `ink` |
| `mutedOnInk` | `#8e9186` | subtítulo sobre `ink` |
| `receber` | `#0e6b4d` | **valor a receber**, marca, ação primária |
| `receberBg` | `#dfeee4` | fundo de estado positivo |
| `pagar` | `#b0472a` | **valor a pagar**, alerta financeiro |
| `pagarBg` | `#f7e4dc` | fundo de estado negativo |
| `ia` | `#5c4bb5` | IA (uso raro) |
| `iaBg` | `#e9e5f8` | fundo de bloco de IA |
| `share[]` | `#0e6b4d` `#3f8f6d` `#79b39a` `#a9cdba` `#cfe0d6` `#e6ede8` | segmentos da barra de participação |

Tema escuro: `paper #191a15` · `surface #22241d` · `ink #0f100c` · `line #33362c` · `lineStrong #3d4036` · `text #f0eee6` · `textMuted #82857a` · `receber #4ec294` / bg `#14251d` · `pagar #e98b64` / bg `#3a2419` · `ia #a795f0` / bg `#241f38`.

**Regra semântica não negociável:** verde só aparece em dinheiro a receber, marca e ação primária. Não use verde em header, em fundo de tela nem em valor neutro — é o erro que o design atual comete e a razão de nada se destacar hoje.

### Tipografia

| Papel | Família | Tamanhos |
| --- | --- | --- |
| Interface e texto | **Archivo** (400/500/600/700) | 11 rótulo · 12–13 metadado · 13.5–14.5 corpo e nome · 15 input · 19–21 título de tela · 26–30 display |
| Dinheiro e números | **Space Grotesk** (600/700) | 13.5 lista · 15–17 cartão · 19–26 destaque · 40–46 herói |

- Dinheiro **sempre** com `fontVariant: ['tabular-nums']` e `letterSpacing: -0.2` a `-0.3`.
- Títulos display: `letterSpacing: -0.02em` a `-0.03em`.
- Mínimos: 11px em qualquer rótulo (maiúsculas com `letterSpacing: 0.6`), 13px em texto corrido. Não existe 10px no novo design.
- Android + fonte customizada: o peso vem no nome da família (`Archivo_600SemiBold`), `fontWeight` é ignorado.

### Espaçamento, raio, sombra, toque

- Escala: `6 · 10 · 14 · 20 · 28`. Padding de tela: `20`. Gap entre cartões: `10–14`. Padding interno de cartão: `15–16`.
- Raios: chip `11` · input `14` · cartão `16` · botão `12–15` · sheet/topo arredondado `32` · avatar quadrado `12–13` · pill `999`.
- Sombra única e discreta: `shadowColor '#1b1d18', shadowOpacity .05, shadowRadius 6, shadowOffset {0,2}, elevation 2`. Todas as sombras verdes atuais saem — a borda `line` é que separa cartão do fundo.
- **Alvo de toque mínimo 44px** de altura em tudo que é tocável (hoje há botões de 36px e abas com rótulo de 10px).
- Não existe gradiente no novo design. `expo-linear-gradient` pode sair do `package.json` depois de atualizar `Button.tsx` e os headers.

---

## Telas

Cada tela abaixo existe como frame de 390×844 no `Panela Redesenho.dc.html`, com o id indicado (âncora `#1a`… no arquivo).

### 1a · Início / Saldo — `DashboardScreen.tsx`
**Propósito:** responder em 1 segundo "quanto eu devo e o que faço agora".

**Layout:** header `ink` (`paddingTop insets.top+12`, `h 20`, `bottom 22`) → conteúdo scroll (`padding 20`) → tab bar.

- **Header:** linha com avatar 42 (radius 13, `receber`, iniciais 15/600) + saudação (11.5 `mutedOnInk`) e nome (15/600 `textOnInk`) + botão 44×44 radius 14 `#26281f` com `bell` 19 e ponto `#e0603c` 7px.
- **Herói:** rótulo `SEU SALDO ENTRE AMIGOS` (12/500, `letterSpacing .06em`, `mutedOnInk`) → valor **44px Space Grotesk 700 branco** com sinal (`−R$ 157,50`) → frase explicativa 13 `#a8ab9f`.
- **Dois cartões lado a lado** (`gap 10`, radius 14, padding 13/14): "Você deve" — bg `#2a1d18`, borda `#4a2c20`, rótulo `#d8a08b`, valor 19 `#e98b64`; "Vão te pagar" — bg `#14251d`, borda `#1f4534`, rótulo `#8fbfa6`, valor 19 `#4ec294`.
- **"Resolver agora"** (15/600 + contador 12 `textMuted`): cartões `surface` radius 16 padding 14. Cada um: avatar 40 radius 12 (bg `pagarBg`, texto `pagar`), nome 14/600 em 1–2 linhas, sub 12 `textMuted` ("Aniversário da Bia · chave Pix cadastrada" ou, sem chave, "Sem chave Pix — cobre no grupo" em `pagar`), valor 17/700 `pagar` à direita com `flexShrink:0`. Ações: botão primário 44 radius 12 `receber` com `qr-code` + "Copiar código Pix", e botão 44×44 outline com `check`. Ao copiar: faixa `receberBg` radius 10, `check-circle-2` + "Código copiado — marque como pago quando enviar".
- **"Panelas abertas"** + link "ver todas" (12/500 `receber`): cartões com nome 14.5/600, "6 pessoas · 4 despesas" 12 `textMuted`, total 16/700 à direita, linha de status ("sobra R$ 30,00 pra você" `receber` / "você deve R$ 100,00" `pagar`) e `ShareBar` de 6px.
- **Tab bar:** `surface`, borda superior `line`, `padding 8 8 30`. Itens de 56px de altura: **Saldo · Panelas · [+] · Amigos · Perfil**. Ativo: fundo `surfaceAlt` radius 14, ícone e rótulo `receber` 11/600. Inativo `textMuted` 11/500. FAB central 52×52 radius 17 `ink`, ícone `plus` 24 branco.

### 1b · Panela aberta — `GroupDetailScreen.tsx`
**Propósito:** ver a panela e agir dentro dela. **De 6 abas para 3.**

- **Header `ink`:** linha com voltar 40 radius 13, chip de status ("Aberta": bg `#14251d`, borda `#1f4534`, ponto `#4ec294` 6px, texto 11.5/600 `#7fc0a3`) e menu `more-horizontal` 40 — Config, Resumo/PDF e Convidar moram aqui.
- Nome da panela **24/700** branco em até 2 linhas (`text-wrap: pretty`). Abaixo: "TOTAL NA PANELA" 11/500 + valor 24/700 branco · divisor 1×34 `#33362c` · "SUA PARTE" + valor 24/700 `#4ec294` · à direita pilha de avatares 30px com `marginLeft:-9` e borda 2px na cor do header, último = `+4`.
- **Abas** (`gap 6`, altura 44, radius superior 14): ativa `surface` com texto `text`; inativa transparente com `rgba(244,241,234,.72)`. Mantenha o `ScrollView` horizontal com `pagingEnabled`, agora com 3 páginas.
- **Resumo:** cartão "Quem pagou o quê" — por membro: avatar 32 radius 10 na cor `share[i]`, nome 13.5/600, barra 5px proporcional, valor 14.5/700. Cartão "Acerto sugerido" (+ "2 transferências" 11.5): linhas `Nome → Você` com seta `arrow-right` 14 e valor 14.5/700 colorido, separadas por `divider`. Bloco de IA: borda **tracejada** `#cfc9ba` radius 16, ícone em `iaBg`, título 13/600, descrição 12 `textMuted`, chevron.
- **Despesas:** divisor de data em maiúsculas 11/600 `textMuted` (`SÁBADO, 22 DE AGOSTO`). Cartão: ícone 38 radius 12 `surfaceAlt` por categoria (`beef`, `cup-soda`, `shopping-basket`), descrição 14/600 em 2 linhas, "Você pagou · dividido entre 6" 12 `textMuted`, total 16/700 e **impacto pessoal** logo abaixo (`+R$ 350,00` `receber` / `−R$ 43,33` `pagar`) 11.5/600.
- **Pessoas:** `ListRow` por membro com "Pix cadastrado" (`receber`) ou "Sem chave Pix" (`pagar`) e saldo 14/700 com sinal. Rodapé: linha tracejada 48px "Convidar para a panela".
- **Barra de ação fixa:** `surface`, borda superior, `padding 14 20 30`: botão `ink` 50 radius 14 "Nova despesa" (`plus`) + botão 50×50 outline `share-2`.

### 1c · Nova despesa — `AddExpenseScreen.tsx`
**Propósito:** lançar o gasto com a divisão visível antes de salvar.

- **Header `ink`:** fechar (`x`) 40 + "Nova despesa" 14.5/600 e "em Churrasco de formatura" 11.5 `mutedOnInk` truncado. Depois "VALOR TOTAL" 11/500 e o valor em **46px Space Grotesk 700** com prefixo `R$` 22/600 `mutedOnInk`, sobre borda inferior 2px `#4ec294` (caret 2×40 `#4ec294`).
- **Cartão Descrição:** input 48 radius 13 borda `lineStrong` + 3 chips de categoria 34px radius 10 `surfaceAlt` com ícone 14.
- **Cartão "Como dividir":** à direita do título, o **restante** (12/600) — `fecha em R$ 420,00` em `receber` ou `faltam 10%` / `faltam R$ 50,00` em `pagar`. Segmented 3 opções (Igual · Porcentagem · Valor fixo) em trilha `surfaceAlt` radius 13 padding 4, item 38 radius 10, ativo `surface`. Abaixo, `ShareBar` de **10px** refletindo as cotas. Por membro: avatar 34 radius 11, nome 13.5/600 (`flex:1, minWidth:0`), campo **`minWidth 84, height 44`** radius 12 com valor alinhado à direita em Space Grotesk 15/700, e unidade (`R$` / `%`) 12 `textMuted` numa coluna de 26px.
- **Rodapé fixo:** botão `receber` 52 radius 15 "Salvar despesa".
- **Validação:** o restante atualiza a cada dígito; salvar só habilita quando fecha. Hoje o erro só aparece no submit — isso é o ponto da mudança.

### 1d · Acerto final (tema escuro) — `GroupDetailScreen` (Resumo) + `RateioScreen.tsx`
**Propósito:** encerrada a panela, quem paga quem.

- Header `#0f100c` com borda inferior `#2b2d24`: voltar, "Acerto final" + "Aniversário da Bia · encerrada", botão `download` (PDF). "FALTA ACERTAR" 11/500 + valor **40/700** branco.
- **Barra de progresso segmentada** (3 partes, 7px, `gap 6`): a pagar `#e0603c` · a receber `#4ec294` · já acertado `#2b2d24`, com legenda de 3 itens (ponto 7px + rótulo 11).
- Seções `VOCÊ PAGA` / `VOCÊ RECEBE` (11/500 `#82857a`). Cartão `#22241d` borda `#33362c` radius 16: avatar 38 radius 12 em `pagarBg`/`receberBg` escuro, nome 14/600 `#f0eee6`, sub 11.5 `#82857a` ("Pix · marina@email.com", "Avisada em 25/08 · aguardando"), valor 17/700. Ações 44px: "Copiar Pix" (`receber`) + "Já paguei" (outline → vira "Pago" com bg `#14251d`, borda `#1f4534`, texto `#4ec294`); no receber: "Lembrar" + "Recebi".
- Bloco de IA tracejado `#3d4036` com ícone em `#241f38`.

### 1e · Amigos — `FriendsScreen.tsx`
**Propósito:** cada amigo carrega o saldo acumulado com você.

- Header `ink`: "Amigos" 24/700 + "7 pessoas · 3 com conta aberta" 12.5 `mutedOnInk`; botão 44 radius 14 `receber` com `user-plus`. Busca: barra 46 radius 14 `#26281f` com `search` 17 e placeholder 14 `#82857a`.
- **Convites no topo:** cartão `surface` borda `#cfe0d6`: rótulo `1 CONVITE ESPERANDO VOCÊ` 11/600 `receber` com `mail`, `ListRow` do remetente, ações 44px "Aceitar" (`receber`) / "Recusar" (outline). Resolvido → faixa `receberBg` "Beatriz Nunes agora está na sua lista".
- **Grupos "CONTAS ABERTAS" e "EM DIA"** (11/600 `textMuted`). Linha: avatar 42 radius 13 tingido pelo sinal do saldo, nome 14.5/600, sub 11.5 ("2 panelas juntas · Pix cadastrado" ou "Sem chave Pix cadastrada" em `pagar`), valor 15/700 com sinal + legenda "você deve"/"te devem" 11 `textMuted`. Sob a linha em aberto, ações 40px: "Pagar com Pix" (`receber`) ou "Cobrar" (outline) + "Ver contas". Em dia: valor `R$ 0,00` 13.5/600 `textMuted`, sem ações.
- A grade `friendsGrid` de `width:'48%'` sai inteira — era ela que truncava nome e e-mail.

### 1f · Perfil — `ProfileScreen.tsx`
**Propósito:** a chave Pix é o que faz o app funcionar; ela vira o primeiro cartão.

- Header `ink`: voltar + botão "Sair" 40 radius 13 `#26281f` com `log-out` e texto `#d8a08b`. Foto 72 radius 24 (`assets/default/default.png` como fallback) com botão de câmera 30 radius 10 sobreposto (`right:-4, bottom:-4`, borda 2px na cor do header). Nome 21/700 branco, e-mail 12.5 `mutedOnInk` com `word-break: break-all`. Faixa de stats separada por borda `#2b2d24`: `5 panelas` · `R$ 3.482 movimentados` · `7 amigos` (números 18/700, o último em `#4ec294`).
- **Cartão Pix** (`surface`, borda `#cfe0d6`): rótulo `SUA CHAVE PIX` 11/600 `receber` com `qr-code`; chave em Space Grotesk 15/600 truncada, sub "É por aqui que seus amigos te pagam"; botão 44×44 outline com `pencil`; faixa `receberBg` "Visível para os membros das suas panelas".
- **Lista de configuração** (linhas de 14px vertical, separadas por `divider`, ícone 36 radius 11 `surfaceAlt`): "Nome e e-mail" (sub "O e-mail não pode ser alterado"), "Senha" (sub "Alterada há 3 meses"), "Tema escuro" com **switch 46×28 radius 14** (trilha `lineStrong` → `receber`, knob 22 `surface` com sombra).
- **Cartão da conta:** "Membro desde" + valor; "Status da conta" + badge `ATIVA` 11/600 `receber` em `receberBg` radius 9. Atenção: hoje "Novembro de 2024" está hardcoded no `ProfileScreen` — traga do backend ou remova.

### 1g · Entrar / Criar conta — `LoginScreen.tsx` + `RegisterScreen.tsx`
**Propósito:** uma tela só, com o cadastro a um toque.

- **Metade superior `ink`** (`padding 52 28 30`): logo 56 (`panela_icon_sem_fundo_sem_escrita.png`), headline **30/700** branco `letterSpacing -.03em` ("Divida a conta sem cobrar ninguém no grupo."), subtítulo 13.5 `mutedOnInk`.
- **Folha `paper`** com `borderTopRadius 32`, `padding 22 24`: segmented Entrar / Criar conta (trilha `#e6e2d8` radius 14 padding 4, item 40 radius 11, ativo `surface`).
- Campos: rótulo 12/600 `textBody` + input **52** radius 14 `surface` borda `lineStrong`; foco: borda `receber` + anel `0 0 0 3px rgba(14,107,77,.1)`. E-mail com `mail` 18; senha com `lock` + `eye` (toque de 44 via `hitSlop`).
- Em **Criar conta** aparecem "Nome completo" e **"Chave Pix"** com badge "pode deixar pra depois" e ajuda "É o que permite receber sem ficar mandando chave no grupo." Em **Entrar** aparece "Esqueci a senha" alinhado à direita (rota `EsqueciSenha` mantida).
- Botão 54 radius 15 `receber`; rodapé 11.5 `textMuted` que muda com o modo.
- O logo de `240×160` do login atual sai — era ele que empurrava o formulário para fora da tela.

### 1h · Nova panela — `CreateGroupScreen.tsx` (+ `AddMemberScreen`)
**Propósito:** abrir a panela já com as pessoas dentro.

- Header `ink`: fechar (`x`) + "Nova panela" 14.5/600. "NOME" 11/500 e o nome como **título editável 26/700** branco sobre borda inferior 2px `#4ec294`.
- **Cartão Descrição:** título 13/600 + badge "opcional" 11; ajuda 11.5 `textMuted` ("Objetivo, prazo, local, quantas pessoas — a IA usa isso para sugerir quantidades e custos."); textarea radius 13 `minHeight 76`.
- **"Quem entra na panela"** + contador dinâmico (`3 pessoas`). Lista `surface` radius 16: linha de 12px vertical, avatar 38 radius 12, nome 13.5/600, e-mail 11.5 `textMuted`, **checkbox 26 radius 9** (vazio: borda `lineStrong`; marcado: `receber` com `check` 15 branco). "Você" aparece fixo, `opacity .65`, marcado e não clicável. Rodapé da lista: "Convidar por e-mail" com `user-plus`.
- **Rodapé fixo:** linha de resumo ("Você + 2 pessoas" / "divisão igual entre 3") 12 `textMuted` e botão `ink` 52 radius 15 "Abrir panela" com `cooking-pot`.

### 1i · Novidades — `NotificationsScreen.tsx`
**Propósito:** o que mudou e quanto isso mexeu no seu bolso.

- Header `ink`: voltar + "Novidades" 20/700 e sub dinâmico ("2 não lidas" → "tudo lido"); botão "Marcar todas" 40 radius 13 `#26281f`.
- **Grupos por tempo:** `HOJE` / `ESTA SEMANA` (11/600 `textMuted`).
- Item: ícone 38 radius 12 com fundo por tipo (`iaBg`+`users` convite · `pagarBg`+`receipt` despesa · `receberBg`+`party-popper` encerrada · `surfaceAlt`+`user-round-check` amizade · `receberBg`+`arrow-down-left` pagamento). Mensagem 13.5/500 `lineHeight 1.5em` com os nomes em 600 dentro da frase, sub 11.5 `textMuted`, e à direita o **impacto em dinheiro** 13.5/700 quando houver (`−R$ 26,67`, `+R$ 45,00`). Não lida: cartão com borda `#cfe0d6` e **ponto `receber` de 8px** (não um botão "Marcar como lida" por item).
- Convite pendente tem ações 44px "Entrar" (`receber`) / "Depois" (outline).

---

## Interações e comportamento

- **Segmented / abas:** troca imediata de conteúdo, sem animação de slide obrigatória (mantenha o pager horizontal existente na panela). Indicador ativo por cor de fundo, nunca por sublinhado de 2px.
- **Pressionar:** `activeOpacity 0.85` ou escala 0.97 com `Animated.spring` — a lógica de `Button.tsx` atual já faz isso e pode ficar. Hover não existe em mobile; os `style-hover` do HTML são só para você conferir o estado no navegador.
- **Copiar Pix:** reusar `gerarPixCopiaECola` de `src/utils/pix.ts` + `Clipboard.setStringAsync`. O feedback deixa de ser `Alert.alert` e passa a ser a **faixa inline** `receberBg` dentro do próprio cartão. Marcar como pago é um segundo toque, explícito.
- **Marcar pago / recebido:** estado local otimista com rótulo alternando "Já paguei" → "Pago" (bg `receberBg`, borda `receber`). Persistir quando houver endpoint; hoje `GroupDetailScreen` guarda em `paidSet`/`receivedSet` em memória — mantenha o comportamento, mas assuma a dívida técnica.
- **Divisão da despesa:** recalcular cotas, `ShareBar` e "restante" a cada digitação; bloquear o salvar enquanto não fechar (`Math.round(somaPercent) !== 100` / `somaFixed !== total`, regras já existentes em `AddExpenseScreen`).
- **Loading:** manter `PanelaLoader` (logo pulsando) — só troque o rótulo para 13px `textMuted`. Em lista, prefira skeleton de linha (`surfaceAlt`, radius 12, altura da `ListRow`).
- **Erros e avisos:** `useToast` já existe; use `pagar` para erro e `receber` para sucesso, sem gradiente.
- **Empty states:** ícone 28 `textMuted`, título 15/600 `textBody`, texto 13 `textMuted` centralizado e, quando houver ação, um botão `receber` de 44px. (Os empties de cada tela ainda não foram desenhados — combine antes de improvisar.)
- **Responsividade:** o design é para 390pt de largura. Regra que resolve os cortes atuais: avatar e valor com `flexShrink: 0`; miolo com `flex: 1` **e** `minWidth: 0`; nome com `numberOfLines={2}`; valor nunca na mesma linha de texto flexível sem coluna própria.

## Estado

Mantenha `zustand` como está (`store/auth`, `groups`, `expenses`, `notifications`). Novidades:

- `saldoStore` (ou campos em `groups`): `saldoLiquido`, `totalDevo`, `totalReceber`, `pendencias[]` para o Início.
- `friends` passa a guardar `saldo` por amigo (agrupamento "Contas abertas" / "Em dia").
- `theme`: `'system' | 'light' | 'dark'` persistido em `AsyncStorage`, exposto por um `ThemeContext` que devolve `colors` ou `colors.dark`. **Não** leia `useColorScheme` dentro de `StyleSheet.create` — ele é avaliado uma vez no import.
- Estado local de tela: aba ativa da panela, modo de divisão, cotas por membro, seleção de amigos na criação, toggles de pago/recebido.
- **Troque os `setInterval(…, 5000)`** de `DashboardScreen`, `GroupsListScreen` e `FriendsScreen` por `useFocusEffect` sem polling + pull-to-refresh. Com dado agregado no Início, o polling multiplica requisições.

## Lacunas de backend (resolva antes do Início)

Três telas pedem agregação que hoje só existe por grupo (`GET /api/reports/group/{id}/summary`).

1. **Saldo consolidado do usuário** — para o herói de 1a e os dois cartões. Sugestão:
   `GET /api/reports/me/summary` → `{ saldoLiquido, totalDevo, totalReceber, pendencias: [{ userId, nome, chavePix, valor, direcao: 'pagar'|'receber', grupoNome }] }`
2. **Saldo por amigo** — incluir `saldo` em `GET /api/friends/list` (evita N+1 com N grupos).
3. **Impacto financeiro na notificação** — `Notifications` hoje carrega só `message` e `groupId`; para "sua parte aumentou R$ 26,67" precisa de `valor` e `grupoNome` como campos. Sem isso, **corte essa linha do design** em vez de montar a frase no app com regex.

Já existe e é só reusar: `utils/pix.ts` (BR Code Copia e Cola), `GET /api/reports/group/{id}/pdf`, `GET /api/ai/group/{id}/summary`, `POST /api/ai/group/{id}/plan`.

## Componentes a criar

Escreva estes quatro antes das telas — 80% do resto é composição deles. Código completo em `Panela Handoff Dev.dc.html`.

- **`Money`** — todo valor do app passa aqui: `value`, `size`, `tone: auto|neutral|receber|pagar`, `signed`. Aplica Space Grotesk, `fontVariant: ['tabular-nums']` e a cor semântica.
- **`ScreenHeader`** — a faixa `ink` com `insets.top`, voltar, título em 2 linhas, slot `right` e `children` (herói, abas, busca). Substitui os 7 `LinearGradient` de header.
- **`ListRow`** — a linha com a regra anti-corte (`flexShrink:0` nas pontas, `flex:1 + minWidth:0` no miolo, `numberOfLines={2}`), `minHeight: 44`.
- **`ShareBar`** — barra proporcional de participação (`parts: number[]`, 6px na lista e 10px na despesa, `gap 2`, cores `colors.share`).

## Componentes existentes a atualizar

`Button` (sai o gradiente; `receber` sólido, altura 52, radius 15; variante outline com borda `lineStrong`) · `Input` (52, radius 14, borda `lineStrong`, anel de foco; pode remover a animação de `shadowRadius`) · `Card` (radius 16, borda `line`, sombra nova) · `StatusBadge` (11px mínimo com `letterSpacing`) · `MemberAvatar` (quadrado radius 12–13, não círculo) · `GroupCard` / `ExpenseCard` (hoje órfãos — adote como fonte única ou apague) · `RootNavigator` (abas novas; **o `+` deixa de ser `Tabs.Screen` e passa a abrir rota modal** — hoje ele é uma aba, o que mantém o ícone "selecionado" e a animação de pulso rodando para sempre).

## Armadilhas de RN neste projeto

- `gap` funciona (RN 0.81) mas não em `Text`; use um `View` em `row`.
- Sombra no Android exige `elevation`, e `elevation` ignora `shadowColor` em versões antigas — não conte com a sombra para separar cartão do fundo.
- `overflow:'hidden'` + `elevation` no mesmo `View` corta a sombra no Android: arredonde num wrapper e ponha a sombra no pai (caso do cartão com faixa colorida no topo).
- `numberOfLines` sem `flex:1` + `minWidth:0` não trunca: empurra o irmão para fora da tela. É a causa dos cortes atuais.
- `letterSpacing` negativo fica mais apertado no Android — teste em device físico, considere `-0.2`.
- Maiúsculas: mínimo 11px com `letterSpacing 0.6`.

## Assets

Já no repo, em `panela_mobile/assets/` (copiados neste bundle no mesmo caminho relativo):

- `icons/icon.png` — logo com texto (só no login **atual**; no novo, use a marca sem texto)
- `logos/panela_icon_sem_fundo_sem_escrita.png` — marca 56px do novo login e do `PanelaLoader`
- `icons/rateio.png` — ícone da aba Rateio (que sai da barra; sobra para uso pontual)
- `default/default.png` — avatar padrão do perfil

Ícones: **`lucide-react-native`**, já instalado. Os nomes usados no design: `wallet-minimal`, `cooking-pot`, `users-round`, `user`, `plus`, `arrow-left`, `arrow-right`, `x`, `bell`, `bell-ring`, `check`, `check-circle-2`, `qr-code`, `pencil`, `camera`, `lock`, `mail`, `search`, `eye`, `moon`, `log-out`, `chevron-right`, `more-horizontal`, `share-2`, `download`, `sparkles`, `receipt`, `beef`, `cup-soda`, `shopping-basket`, `user-plus`, `user-round-check`, `party-popper`, `arrow-down-left`, `trending-up`, `trending-down`. **Não desenhe ícones novos.**

Fontes: `npx expo install expo-font @expo-google-fonts/archivo @expo-google-fonts/space-grotesk` e carregue com `useFonts` antes do primeiro render.

## Ordem sugerida

1. `colors.ts` + fontes + `Money`, `ScreenHeader`, `ListRow`, `ShareBar`
2. `Button`, `Input`, `Card`, `StatusBadge` — as telas antigas já melhoram sozinhas
3. `RootNavigator` (abas novas + `+` como modal)
4. Endpoint de saldo consolidado → **só então** o Início (1a)
5. Panela (1b) → Nova despesa (1c) → Amigos (1e) → Perfil (1f) → Login (1g) → Nova panela (1h) → Novidades (1i)
6. Tema escuro por último (1d é a referência): com tokens centralizados é um dia, não uma semana

## Fora de escopo (ainda não desenhado)

Detalhe da Despesa, Resumo de Despesas, Grupo Finalizado, Esqueci a Senha, Detalhe do Amigo; empty/loading/error de cada tela; tema escuro das outras 8 telas. Derive dos tokens e destas 9 telas, ou peça o desenho antes.

## Arquivos deste pacote

```
Panela Redesenho.dc.html      → as 9 telas (fonte da verdade visual)
Panela Telas Atuais.dc.html   → o app hoje, para comparação
Panela Handoff Dev.dc.html    → tokens, helpers com código, mapa por arquivo, lacunas de API
support.js                    → runtime necessário para abrir os .dc.html no navegador
panela-app/panela_mobile/assets/…  → os 4 assets usados nas telas
```
