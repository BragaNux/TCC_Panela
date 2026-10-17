# Roteiro da apresentação (10 minutos)

Revisado em 2026-10-15, antes do teste de usabilidade. O teste com pessoas
(n ≥ 5, SUS) **ainda não foi feito**: tudo que depende dele está marcado
com `[PENDENTE: ...]` e não pode ser preenchido com estimativa. Banca e data
da defesa ainda não são conhecidas.

Tempo total planejado: **9:40** (20 s de folga). Ritmo de referência:
cerca de 130 palavras por minuto (0:30 comporta umas 65 palavras de fala).
As citações (autor, ano) seguem `TCC_Final/main.tex`; o detalhe de cada
referência está em `REFERENCIAS_CHAVE.md`.

## Regras visuais (para quando os slides forem montados)

1. **O título é a conclusão do slide**, numa frase-afirmação curta. Nada de
   rótulo de seção ("Resultados", "Método") e nenhum título repetido.
2. **No máximo ~15 palavras na tela por slide**, fora o título. Nomes de
   app, rótulos de eixo e a fonte no rodapé não contam. A explicação vai na
   fala. Única exceção: a conclusão (3 frases curtas e 1 linha de limites).
3. **Mostrar em vez de listar.** Cada slide tem uma imagem principal:
   print do app, diagrama, número ou linha do tempo. Lista com marcadores
   só se não houver outra saída.
4. **Número grande quando houver número**, em Space Grotesk 700, sempre
   com a fonte embaixo. Sem fonte, sem número: nada de estatística inventada.
5. **Prints:** sempre do tema claro (`imagens/telas/claro/`), dentro de uma
   moldura de celular, no máximo dois por slide. Na primeira vez que um
   print aparecer, rodapé "Dados fictícios de demonstração".
6. **Logo do Panela uma vez só** (abertura). Decoração só se explicar o app.
7. **Uma ideia por slide.** Se precisar de duas, são dois slides (e o tempo
   sai de outro lugar).

### Identidade visual sugerida (tokens do app)
Fonte: `panela-app/design_handoff_panela_redesign/README.md`.

| Papel no slide | Token | Cor |
| :-- | :-- | :-- |
| Fundo do slide | `paper` | `#f4f1ea` |
| Faixa do título e fundo de slides de abertura/fechamento | `ink` | `#1b1d18` |
| Texto sobre a faixa escura | `textOnInk` | `#f4f1ea` |
| Texto corrido e legenda | `textBody` / `textMuted` | `#4b4e46` / `#85887d` |
| Cartões e caixas de diagrama | `surface` + borda `line` | `#fffefb` / `#e2ded3` |
| Destaque positivo, marca, ação (uso raro) | `receber` | `#0e6b4d` |
| Valor negativo ou ponto de atrito (uso raro) | `pagar` | `#b0472a` |
| Tudo que é IA (só no slide 6, no 8 e no 11) | `ia` / `iaBg` | `#5c4bb5` / `#e9e5f8` |

- Tipografia: **Archivo** (títulos e texto, 600/700 no título) e **Space
  Grotesk** (todo número e valor em dinheiro, com algarismos tabulares).
- Verde nunca em fundo de slide nem em texto neutro: só no que é marca,
  positivo ou o elemento que o olho deve achar primeiro.
- Sombras discretas ou nenhuma; a borda `line` separa cartão do fundo,
  como no app.

## Mapa dos slides

| # | Título (afirmação) | Tempo | Acumulado |
| :-- | :-- | :-- | :-- |
| 1 | Divida a conta, não a amizade | 0:20 | 0:20 |
| 2 | Dividir igual não é neutro: o grupo gasta mais | 0:45 | 1:05 |
| 3 | A aposta: combinar antes para cobrar menos depois | 0:30 | 1:35 |
| 4 | Os apps mais usados resolvem o depois, não o antes | 0:45 | 2:20 |
| 5 | Cada decisão do projeto tem uma fonte | 0:30 | 2:50 |
| 6 | O ChatGPT faz a conta de um; o Panela coordena o grupo | 0:50 | 3:40 |
| 7 | Sete etapas, da revisão ao teste com pessoas | 0:35 | 4:15 |
| 8 | A conta fica no servidor; a IA só explica | 0:25 | 4:40 |
| 9 | Do orçamento ao relatório final, ao vivo | 2:30 | 7:10 |
| 10 | `[PENDENTE: conclusão do teste em uma frase]` | 1:20 | 8:30 |
| 11 | Para a IA vai só o necessário | 0:30 | 9:00 |
| 12 | O Panela cobre o antes, o durante e o depois da conta | 0:40 | 9:40 |

Total: **9:40**, folga de 20 s para fechar em 10:00.

## 1. Divida a conta, não a amizade (0:20, acumulado 0:20)
**Na tela:** à direita, `imagens/telas/claro/02_boas_vindas.png` em moldura
de celular (o cupom cortado em três e a frase do próprio app). À esquerda,
pequeno: título do TCC, "Brayan Martins de Oliveira", "Orientador: Fernando
Emilio Puntel", "Sistemas de Informação, AMF". Fundo `ink`. Único slide
com o logo.

**Fala (cerca de 45 palavras):** "Sou Brayan Martins de Oliveira e vou
apresentar o Panela, um aplicativo para planejar, registrar e dividir
despesas de grupo, com orientação do professor Fernando Puntel. A frase da
tela de entrada do app resume a ideia do trabalho: divida a conta, não a
amizade."

## 2. Dividir igual não é neutro: o grupo gasta mais (0:45, acumulado 1:05)
**Na tela:** ilustração simples de uma mesa com quatro pessoas e uma conta
no centro. Uma frase só: "Conta dividida por 4: cada pedido extra custa
1/4 para quem pede." (13 palavras; é exemplo aritmético do mecanismo, não
dado do estudo). Rodapé: "Gneezy, Haruvy e Yafe (2004)".

Sem número grande aqui de propósito: o TCC descreve o resultado do
experimento como gasto "significativamente maior", sem citar valores. Não
colocar percentual.

**Fala (cerca de 100 palavras):** "Quem já dividiu conta de viagem,
churrasco ou república conhece o problema: anotar quem pagou o quê, cobrar
o amigo sem constrangimento e fechar uma conta que não bate. Mas tem um
ponto menos óbvio. Num experimento em restaurante, Gneezy, Haruvy e Yafe
mostraram que, quando a conta é dividida por igual, o gasto é
significativamente maior do que quando cada um paga o seu. Faz sentido: se
a conta vai ser dividida por quatro, cada pedido a mais custa só um quarto
para quem pede. E, perguntados antes, a maioria preferia pagar
individualmente. O jeito de dividir muda o comportamento."

## 3. A aposta: combinar antes para cobrar menos depois (0:30, acumulado 1:35)
**Na tela:** três blocos lado a lado, como uma régua do tempo: "Antes:
planejar", "Durante: registrar", "Depois: acertar". O "Antes" com borda
verde (é a aposta do trabalho). Embaixo, pequena, a pergunta: "Integrar
planejamento e registro reduz conflito no grupo?" (13 palavras no total).

**Fala (cerca de 62 palavras):** "Daí vem a pergunta de pesquisa: como o
suporte integrado ao planejamento prévio e ao registro de despesas pode
reduzir conflitos, aumentar a transparência e melhorar a coordenação
financeira do grupo? O objetivo geral foi desenvolver um aplicativo móvel
que torne esse processo mais organizado, transparente e menos conflituoso,
cobrindo o antes, o durante e o depois do gasto."

## 4. Os apps mais usados resolvem o depois, não o antes (0:45, acumulado 2:20)
**Na tela:** à esquerda, matriz de marcas (sem texto corrido):

| | Splitwise | Tricount | Panela |
| :-- | :-: | :-: | :-: |
| Registrar despesas | ✓ | ✓ | ✓ |
| Calcular saldos | ✓ | ✓ | ✓ |
| Planejar antes | | | ✓ |

À direita, número grande: **45** e, embaixo, "apps de orçamento: pouco
apoio a planejar" (cerca de 13 palavras somando a matriz). Rodapés:
"Análise do autor por uso direto (TCC, Tabela de correlatos)" e "Alenazi e
Sas (2023)". Não acrescentar linha "IA" na matriz: o TCC não compara IA
entre os apps.

**Fala (cerca de 100 palavras):** "Usei direto os dois apps de maior
adoção, Splitwise e Tricount. Os dois resolvem bem o depois: registrar a
despesa e calcular quem deve a quem. Mas os dois levam direto ao registro:
não há orçamento combinado antes nem responsável por cada gasto. A mesma
lacuna aparece num domínio vizinho: Alenazi e Sas avaliaram 45 apps de
orçamento pessoal e acharam pouco apoio a planejar, comparado a registrar.
É evidência adjacente, de finanças individuais, mas converge. Não digo que
o Panela é o único: há apps de nicho que fazem partes isoladas. A proposta
é juntar essas partes numa jornada só."

## 5. Cada decisão do projeto tem uma fonte (0:30, acumulado 2:50)
**Na tela:** diagrama de cinco setas, cada uma ligando uma referência a um
ícone da parte do app que ela sustenta:
- Gneezy, Haruvy e Yafe (2004) → planejar antes
- Alenazi e Sas (2023) → a lacuna
- Clegg e Barker (1994) → escopo do MVP
- Lima e Sá (2020) → pouco dado à IA
- Brooke (1996); Lourenço, Carmona e Lopes (2022) → medir com SUS

(14 palavras de decisão; as referências são rótulos.)

**Fala (cerca de 68 palavras):** "Cinco fontes sustentam as decisões.
Gneezy, Haruvy e Yafe: dividir igual faz gastar mais, então o Panela
planeja antes. Alenazi e Sas mostram a lacuna. O MoSCoW, de Clegg e
Barker, definiu o escopo do MVP. Lima e Sá, sobre a LGPD, limitaram o que
vai para a IA. E o SUS de Brooke, na versão validada em português por
Lourenço, Carmona e Lopes, mede a usabilidade."

## 6. O ChatGPT faz a conta de um; o Panela coordena o grupo (0:50, acumulado 3:40)
**Na tela:** dois lados.
- Esquerda, cinza: um balão de chat genérico com um único avatar. Rótulo:
  "uma pessoa, uma conversa".
- Direita: `imagens/telas/claro/06_panela_resumo.png` (quem pagou o quê e
  acerto sugerido) com `imagens/telas/claro/06b_panela_resumo_ia.png`
  sobreposto em parte, deixando à vista o aviso do próprio app: "Texto
  gerado por IA. Os valores exatos estão no Acerto sugerido". Rótulo: "o
  grupo todo, os mesmos números".

Cerca de 10 palavras próprias do slide. Cor `ia` só no contorno do bloco
de IA do lado direito. Rodapé: "Conta fora da IA: Lima e Sá (2020)".

**Fala (cerca de 107 palavras):** "Por que não perguntar direto ao
ChatGPT? Porque o chat faz a conta para uma pessoa, numa conversa que se
perde. O problema aqui é coordenação: o grupo inteiro vê os mesmos
números, o histórico, quem pagou, quem já acertou, e recebe os avisos. E
dinheiro entre amigos pede conta exata e auditável. Por isso o cálculo é
determinístico, no servidor; a IA só explica, lê o cupom, sugere itens e
classifica a despesa. Ela já recebe os dados do grupo, sem ninguém digitar
nada, e a sugestão vira ação: reserva no orçamento ou Pix com o valor. O
Panela usa a IA em vez de competir com ela."

## 7. Sete etapas, da revisão ao teste com pessoas (0:35, acumulado 4:15)
**Na tela:** linha do tempo horizontal com as sete etapas do Método
(seção "Etapas Metodológicas" do TCC), um marco por etapa:

Revisão e correlatos → Requisitos (MoSCoW) → Modelagem → App em Flutter →
Testes funcionais → Usabilidade (SUS) → Análise

Marcos concluídos preenchidos em `ink`; pendentes só com contorno; o marco
atual com ponto verde. Hoje (2026-10-15) as quatro primeiras estão feitas
e as três últimas pendentes: `[ajustar o estado dos marcos no dia]`. Cerca
de 12 palavras.

**Fala (cerca de 72 palavras):** "É uma pesquisa aplicada, exploratória e
descritiva, segundo Gil. O desenvolvimento foi incremental, em ciclos
curtos. Os requisitos foram priorizados com MoSCoW, e planejamento e IA
ficaram como obrigatórios no MVP. A avaliação usa tarefas orientadas com
pelo menos cinco participantes, número apoiado em Nielsen e Landauer, e o
SUS na versão validada em português. O critério foi fixado antes: a tarefa
passa se 80% concluírem sem ajuda."

## 8. A conta fica no servidor; a IA só explica (0:25, acumulado 4:40)
**Na tela:** o diagrama de arquitetura do TCC (`TCC_Final/Imagens/arquitetura.png`,
Figura "Diagrama de arquitetura da solução") redesenhado nas cores do app:
App Flutter → API ASP.NET Core → PostgreSQL, com a caixa "cálculo de
saldos" destacada dentro da API. Ao lado, separados por linha tracejada,
os serviços externos: Claude (IA, em cor `ia`), Firebase (push) e
Photon/OpenStreetMap (busca de local). Só rótulos, cerca de 12 palavras.

Atenção: a figura do TCC mostra só "LLM API" como serviço externo. Firebase
e Photon estão descritos no texto (subseção 2.8 e Resultados). Se preferir
fidelidade total à figura, usar a original e citar os outros dois só na fala.

**Fala (cerca de 58 palavras):** "A arquitetura é cliente-servidor em três
camadas: o app em Flutter conversa por REST com a API em ASP.NET Core, que
grava no PostgreSQL. Saldos e acerto são calculados no servidor, de forma
determinística e auditável. Os serviços externos ficam à parte: o Claude
para a IA, o Firebase para as notificações e o Photon para buscar o local."

## 9. Do orçamento ao relatório final, ao vivo (2:30, acumulado 7:10)
**Na tela:** o app ao vivo, espelhado do celular ou do emulador. Nenhum
texto além do título. Preparação, dados, falas completas e plano B estão
em `DEMO.md`. O app precisa de backend rodando: hoje não existe servidor
de produção, então ou a API local está de pé na máquina da apresentação ou
vale o plano B.

Cenário (fictício, do teste de usabilidade): o Alex deve R$ 120,00 à Bruna
na panela "Aniversário da Bruna"; o planejamento é montado na preparação.

| Passo | Momento | O que mostrar | Tempo | Plano B (print) |
| :-- | :-- | :-- | :-- | :-- |
| 1 | Abertura | Início: saldo −R$ 120,00 e "Pagar Bruna Lima" | 0:15 | `03_inicio.png` |
| 2 | Antes | Planejamento: orçamento R$ 500,00 e reservas | 0:25 | `10_planejamento.png`, `17_evento_data_local.png`, `10b_sugestoes_ia.png` |
| 3 | Durante | Nova despesa "Gelo" R$ 45: categoria e reserva escolhidas pela descrição | 0:25 | `18_nova_despesa_reserva_auto.png` |
| 4 | Durante | Divisão igual e o alerta "Orçamento quase no limite" (81%) | 0:20 | `11_nova_despesa.png`, `19_despesa_so_sua.png`, `20_alertas_orcamento.png` (o push do alerta não tem print: só ao vivo) |
| 5 | Depois | Acerto sugerido e "Entender as contas com IA" | 0:25 | `06_panela_resumo.png`, `06b_panela_resumo_ia.png` |
| 6 | Depois | Início: saldo −R$ 90,00 e "Copiar código Pix" | 0:15 | `03_inicio.png`, `12_amigos.png` |
| 7 | Fim | Encerrar a panela (quem criou) e "Compartilhar relatório" em PDF | 0:25 | `21_fechar_panela.png` (ou `21_fechar_panela_membro.png`), `22_encerrar_confirmacao.png`, `23_panela_encerrada.png`, `24b_relatorio_parcial.png` (a folha de compartilhar só ao vivo) |

Soma: 2:30. Prints em `imagens/telas/claro/`, descritos em
`imagens/telas/LEIA-ME.md`. Vários (`10`, `17`, `18`, `20`, `23`, `24`)
são da panela "Viagem de fim de semana": no plano B, dizer "num exemplo
parecido".

**Fala por passo (frases-guia, não decorar):**
1. "Este é o Alex: o app abre dizendo que ele deve R$ 120 e para quem."
2. "Antes de gastar, o grupo combina: orçamento e reservas por tipo de
   gasto, cada uma com responsável. É o achado de Gneezy virando tela."
3. "Só pela descrição, o app escolhe a categoria e a reserva; se errar, um
   toque desfaz. Quando a palavra é desconhecida, quem sugere é a IA."
4. "Divido igual; podia ser por porcentagem, valor fixo ou só de quem
   pagou. A panela passou de 80% do orçamento, e todo mundo recebe o aviso."
5. "O acerto é conta do sistema. A IA só explica, e já com o gelo que
   acabei de lançar, sem ninguém digitar nada." (É a resposta do slide 6
   na prática.)
6. "Um toque e o código Pix sai com o valor e a chave da Bruna."
7. "Quem criou a panela encerra: cada um recebe o resumo final e o PDF sai
   pronto para mandar no grupo. Encerrar não apaga dívida."

Não fazer ao vivo: leitura de cupom (depende da câmera e da rede),
cadastro novo e digitação longa. Se perguntarem, mostrar nas perguntas.

## 10. `[PENDENTE: conclusão do teste em uma frase]` (1:20, acumulado 8:30)
O título só existe depois do teste. Ele deve dizer o achado, por exemplo no
formato "`[N]` de `[M]` tarefas passaram do critério; `[tarefa]` travou",
preenchido com os dados reais. Não usar "Resultados" como título.

**Na tela:**
- Número grande à esquerda: **SUS = `[PENDENTE]`**, numa régua de 0 a 100
  com a marca da média de referência **68** (Sauro e Lewis, 2016) e a faixa
  adjetiva correspondente (Bangor, Kortum e Miller, 2008).
- Abaixo do número: "n = `[PENDENTE]` participantes".
- À direita: barras de conclusão sem ajuda por tarefa, com a linha de 80%:
  `[PENDENTE: uma barra por tarefa do protocolo]`.
- Embaixo, uma única fala curta de participante, identificada por código:
  `[PENDENTE: "citação real", Pn]`.

Se os dados pedirem mais espaço, dividir em dois slides com títulos
diferentes (um para o SUS, outro para as tarefas), mantendo os 1:20 somados.

**Fala (cerca de 170 palavras, estrutura):**
- `[PENDENTE: quantos participantes, perfil e como foi a sessão]`.
- "O SUS médio foi `[PENDENTE]`, `[acima/abaixo]` da média de referência
  de 68." `[PENDENTE: amplitude entre participantes]`.
- `[PENDENTE: quais tarefas passaram do critério de 80% e qual não passou,
  com o motivo observado]`.
- `[PENDENTE: o que as perguntas sobre transparência, coordenação,
  responsabilidades e desconforto de cobrança mostraram]`.
- Frase fixa: "Leio esses números com cautela: é uma avaliação formativa,
  com amostra pequena e resultados descritivos, sem generalização
  estatística."

## 11. Para a IA vai só o necessário (0:30, acumulado 9:00)
**Na tela:** diagrama de fluxo de dados com duas saídas a partir do
Panela:
- seta para "Claude (IA)": "nomes, descrições, valores" (e o ícone de
  cupom com "não fica guardada");
- seta bloqueada: "e-mail, senha, chave Pix".

Cerca de 10 palavras. Rodapé: "LGPD, arts. 6º, 20 e 33; Lima e Sá (2020)".

**Fala (cerca de 70 palavras):** "Mandar dados do grupo para uma IA
externa já é tratamento de dados pessoais, como mostram Lima e Sá. Então
vai só o necessário: nomes, descrições e valores; e-mail, senha e chave
Pix não vão. A foto do cupom não é guardada. Os serviços ficam fora do
Brasil, e o artigo 33 pede termo de consentimento: fica registrado para a
versão de produção. No teste, TCLE e códigos P1, P2."

## 12. O Panela cobre o antes, o durante e o depois da conta (0:40, acumulado 9:40)
**Na tela:** fundo `ink`, três frases curtas, uma por linha:
1. "Entregue: planejar, registrar e acertar num app só."
2. "Teste: `[PENDENTE: achado principal em até 8 palavras]`."
3. "Próximo: publicar, testar por mais tempo, Panela via MCP."

Linha pequena embaixo, em `mutedOnInk`: "Limites: amostra pequena, sessão
única, mede percepção."

**Fala (cerca de 85 palavras):** "Voltando à pergunta:
`[PENDENTE: resposta curta à luz do teste]`. O que foi entregue é um app
em Flutter, com backend próprio, que cobre o antes, o durante e o depois:
planejar com orçamento e reservas, registrar com divisão flexível e
acertar via Pix, com uma IA que explica sem fazer a conta. Os limites: a
amostra é pequena, a sessão é única e o teste mede percepção, não conflito
real ao longo do tempo. Próximos passos: publicar, editar despesas e
baixar o PDF no app, e levar o Panela para dentro dos assistentes. Obrigado."

## Banco de respostas rápidas (cerca de 30 s cada)
O conjunto completo vai em `PERGUNTAS_DA_BANCA.md` (a criar); estas são
as que não podem faltar.

**"Por que não usar o ChatGPT?"**
O ChatGPT calcula para uma pessoa, numa conversa. O problema do Panela é
coordenação: todos veem os mesmos números, o histórico, quem pagou e quem
acertou, e recebem os avisos. Dinheiro entre amigos exige conta exata e
auditável, então o cálculo é determinístico no backend, e a IA só explica,
lê cupom, sugere e classifica. O Panela usa IA em vez de competir com ela.
Trabalho futuro: expor o Panela como servidor MCP, para ele funcionar
dentro desses assistentes. *Evidência:* TCC 2.7 (IA como apoio, cálculo
determinístico) e 2.8; telas `06_panela_resumo` e `06b_panela_resumo_ia`.
(O MCP ainda não está no texto do artigo; está previsto como trabalho
futuro no roteiro das Considerações Finais, na página auxiliar do
`main.tex`.)

**"Mandar os dados do grupo para a Anthropic é legal?"**
É tratamento de dados pessoais e está sujeito à LGPD. Vai só o necessário
(nomes, descrições, valores e, no cupom, a foto, que não é guardada);
e-mail, senha e chave Pix não vão. O art. 33 está tratado no texto: os três
serviços externos (Anthropic, Firebase e Photon) estão fora do Brasil, e o
termo de consentimento ficou registrado como ponto a formalizar na versão
de produção; o app ainda não tem esse termo. *Evidência:* TCC 2.8.

**"Cinco pessoas bastam?"**
Para avaliação formativa, sim: Nielsen e Landauer (1993) mostram que cerca
de cinco usuários revelam a maior parte dos problemas, e Sauro e Lewis
(2016) discutem esse dimensionamento. Os números são descritivos, sem
generalização estatística, e isso está assumido como limitação.
*Evidência:* TCC 3.8.

**"Um experimento de restaurante vale para o seu caso?"**
Ele mostra que o modo de dividir muda o comportamento. Uso isso como
hipótese para justificar o planejamento, não como prova de que o Panela
reduz gastos; o teste mede percepção, não consumo. *Evidência:* TCC 2.5.

**"O Panela é o primeiro a fazer isso?"**
Não digo isso. A comparação vale para as soluções de maior adoção
(Splitwise e Tricount); apps de nicho exploram partes isoladas. A proposta
é a integração. *Evidência:* TCC 1.3 e 2.9.

**"Já está publicado?"**
`[ajustar no dia]` Em 2026-10-15 não há servidor de produção: o app roda
em emulador com a API local. *Evidência:* `.claude/STATUS.md`.
