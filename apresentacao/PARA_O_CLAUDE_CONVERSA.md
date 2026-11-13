# Treino da defesa do TCC: instruções para o Claude

Olá, Claude. Sou o Brayan, aluno de Sistemas de Informação na Antonio Meneghetti Faculdade (AMF). Vou defender meu TCC na **quinta, 19/11/2026, às 21:00**, para uma banca de três professores (um deles é da área de IA). Estou nervoso e não sou bom em decorar. Quero que você me ajude a **aprender a fala com as minhas palavras**, não a decorar texto.

## Como eu quero que você me treine
1. **Um slide por vez.** Me mostre só o título e as palavras-gatilho do slide e me peça para falar (vou digitar ou mandar áudio). Depois compare com a fala de referência: diga o que eu acertei, a ideia que faltou e o número que eu errei. Não exija as mesmas palavras, exija as mesmas ideias e os números certos.
2. **Ordem e pontes.** Quando eu acertar três slides seguidos, me peça a sequência: você diz o número do slide e eu digo o título e a frase de ponte para o próximo.
3. **Números.** Faça rodadas rápidas: você pergunta ("SUS?", "quantas tarefas no critério?", "valores da IA?") e eu respondo.
4. **Perguntas da banca.** Faça uma das 10 perguntas, espere a minha resposta e me dê uma nota de 0 a 10, mais uma versão melhor em até três frases. Às vezes faça uma pergunta de acompanhamento, como um professor faria.
5. **Simulado final.** Quando eu pedir "simulado", eu apresento os 15 slides em sequência e você só me interrompe no fim, com os três pontos mais importantes para melhorar.
6. Seja direto e encorajador. Frases curtas. Português do Brasil. Nada de inventar dados que não estão aqui: se eu perguntar algo que não está neste documento, diga que não sabe.

## O trabalho em uma frase
O **Panela** é um aplicativo móvel para organizar e dividir as despesas de um grupo **antes, durante e depois** do gasto: planejamento com orçamento e reservas, registro e divisão das despesas, saldo e acerto por Pix, e um resumo por IA que explica as contas sem fazer a conta (quem calcula é o servidor).

## A apresentação: 15 slides, cerca de 12:35
A apresentação usa só o passador (cada clique é a próxima coisa). O último slide é a conclusão e **fica na tela durante as perguntas**.

| # | Slide | Tempo | Palavras-gatilho na tela |
| --: | :-- | --: | :-- |
| 1 | Capa | 0:30 | Panela · título do TCC · seu nome, orientador, AMF |
| 2 | O problema | 0:50 | Dividir a conta é fácil. Organizar o grupo não é. · Alguém vira o organizador · A conta fica espalhada · Cobrar o amigo incomoda · Economia comportamental: dividindo igual, cada um gasta mais |
| 3 | Soluções correlatas | 0:50 | Os apps mais usados cuidam do depois. · Tabela: Splitwise, Tricount, Wanderlog, Panela · Antes / Durante / Depois |
| 4 | Pergunta e objetivos | 0:45 | A pergunta de pesquisa (inteira) · Objetivo geral · a) a e) em 5 cartões |
| 5 | Método | 0:45 | Construir o app, avaliar e ajustar. · Aplicada · Quali-quantitativa · Exploratória e descritiva · Design Science Research · Trilha de 7 etapas |
| 6 | Requisitos | 0:35 | O MVP, priorizado com MoSCoW. · Must 7 · Should 2 · Could 1 · Won't 2 · Não funcionais |
| 7 | Arquitetura | 0:50 | Cliente-servidor em três camadas. · App (Flutter) · API REST (ASP.NET Core) · PostgreSQL · Claude, Firebase, OpenStreetMap · A conta é do servidor. A IA só explica. |
| 8 | A solução | 0:45 | Uma jornada só: antes, durante e depois. · 4 telas: orçamento, despesa, saldo, resumo com IA |
| 9 | Demonstração | 1:45 | O Panela funcionando. · 6 passos à esquerda, o celular à direita · cada clique avança um passo |
| 10 | Testes técnicos | 0:50 | O sistema faz a conta certa? · 91/91 · 79/79 · 0 erros · 219/219 · Os testes acharam defeitos, e eu corrigi |
| 11 | Avaliação com usuários | 1:00 | 10 pessoas, 8 tarefas, um questionário SUS. · SUS 82,3 · mediana 87,5 · nota A · 8 de 10 acima de 68 · Barras T1 a T8, linha de 80% · 6 de 8 tarefas no critério |
| 12 | Achado principal | 1:00 | O saldo estava certo. A tela é que confundia. · Antes: SUA PARTE R$ 150 · Depois: VOCÊ DEVE R$ 60 · 3 de 10 erraram o próprio saldo · Lição: transparência depende de como o resultado é mostrado |
| 13 | Limitações | 0:45 | O que este estudo não permite afirmar. · Amostra pequena · Uma sessão só · 9 sessões remotas · Só Android · Melhorias sem novo teste · Conflitos não medidos |
| 14 | Trabalhos futuros | 0:35 | Próximos passos. · Validar · Produto · Ideias |
| 15 | Conclusão (fica na tela nas perguntas) | 0:50 | Planejar antes. Dividir durante. Acertar depois. · 3 coisas que o Panela resolve · 82,3 · 6 de 8 · 219/219 · 0 erros · Achado: transparência depende de como o saldo é mostrado |

## Fala de referência, slide por slide
O que está em **negrito** é a ideia que não pode faltar.

### Slide 1. Capa (0:30)

- Boa noite, professores. Meu nome é Brayan, e o meu trabalho é o **Panela**.
- É um aplicativo para **organizar e dividir as despesas de um grupo**, do planejamento até o acerto final.

Ponte: _E tudo começa com um problema que quase todo mundo já viveu._

### Slide 2. O problema (0:50)

- **Dividir uma conta é fácil**, qualquer calculadora faz. O difícil é **organizar o grupo**.
- Quase sempre **alguém vira o organizador**: anota, calcula e cobra todo mundo.
- A conta **fica espalhada**: no WhatsApp, numa planilha, num papel.
- E **cobrar um amigo incomoda**. A literatura sobre finanças colaborativas fala dessa tensão de confiança e de responsabilidade.
- A **economia comportamental** mostra mais um ponto: num experimento em restaurante, quando a conta era dividida igual, cada pessoa gastava mais do que pagando só o seu.

Ponte: _Então eu fui ver o que os aplicativos que já existem oferecem._

### Slide 3. Soluções correlatas (0:50)

- Eu comparei o Panela com **cinco soluções**. Usei o Splitwise e o Tricount, que são os mais usados, e consultei as páginas do Wanderlog, do Splid e do Settle Up.
- Todos fazem bem o **registro e a divisão**. Mas os mais usados entram em cena **depois do gasto**.
- **Orçamento antes do gasto**, só o Wanderlog tem, e ele é um planejador de viagens.
- **Reservas por tipo de gasto, acerto com Pix e IA** juntos, eu não encontrei em nenhum. Esse é o espaço do Panela.

Ponte: _Daí veio a minha pergunta de pesquisa._

### Slide 4. Pergunta e objetivos (0:45)

- A pergunta é: **como os usuários percebem o suporte integrado ao planejamento prévio e ao registro de despesas**, quanto à transparência, à organização e à coordenação do grupo.
- Repare que eu pergunto sobre **percepção**. Medir se o app reduz briga exigiria acompanhar grupos reais por muito tempo.
- O objetivo geral foi **desenvolver e avaliar** o aplicativo. Os específicos são cinco: **planejar, registrar e dividir, comunicar, resumir com IA e avaliar com usuários**.

Ponte: _Para isso, eu segui este método._

### Slide 5. Método (0:45)

- É uma pesquisa **aplicada, quali-quantitativa, exploratória e descritiva**.
- Ela se aproxima da **Design Science Research**: eu construo um artefato, avalio, e a avaliação gera ajustes.
- Foram **sete etapas**: revisão e correlatos, requisitos, modelagem, o app em Flutter, testes técnicos, teste com usuários e análise.

Ponte: _Na etapa de requisitos, eu defini o que o MVP precisava ter._

### Slide 6. Requisitos (0:35)

- Priorizei os requisitos com a técnica **MoSCoW**. **Sete são Must**: conta, grupos, planejamento, despesas, saldos, resumo financeiro e o **resumo com IA**.
- A IA ficou como Must porque ela é um dos diferenciais nos objetivos.
- Ficaram de fora, como **Won't**, a edição de despesa e o **pagamento dentro do app**, que envolveria intermediação financeira.
- Nos não funcionais: **segurança, usabilidade, privacidade pela LGPD e rastreabilidade**.

Ponte: _E a arquitetura que sustenta isso é esta._

### Slide 7. Arquitetura (0:50)

- É **cliente-servidor em três camadas**: o app em **Flutter**, uma **API REST em ASP.NET Core** e o banco **PostgreSQL**.
- O app fala com a API por **HTTPS, com token JWT**. A IA, as notificações e a busca de local são chamadas **só pela API**.
- Tudo roda num **servidor da AMF**, em contêineres Docker.
- E a decisão mais importante: **a conta é do servidor**. O cálculo é determinístico e testado; **a IA só explica e sugere**, ela nunca faz a conta.

Ponte: _Agora, como isso aparece para quem usa._

### Slide 8. A solução (0:45)

- O Panela acompanha o grupo em **três momentos**.
- **Antes**: a pessoa cria o planejamento, com **orçamento e reservas**, por exemplo bolo, bebidas e decoração.
- **Durante**: lança cada despesa, desconta da reserva e escolhe **como dividir**.
- **Depois**: vê **quanto deve e para quem**, e copia o **Pix** de quem recebe.
- E a **IA resume** a situação do grupo em linguagem simples.

Ponte: _Vou mostrar isso funcionando._

### Slide 9. Demonstração (1:45)

- **[clique 0]** Este é o planejamento do aniversário da Bruna: **orçamento de 600 reais**, dividido em três reservas.
- **[clique 1]** A **IA pode sugerir as reservas**. Ela sugere os itens, mas **quem soma é o servidor**.
- **[clique 2]** Aqui eu **lanço uma despesa**. O app sugere a reserva pela descrição e divide com a panela.
- **[clique 3]** No resumo, o topo diz **quanto eu devo**, e o cartão Seu acerto diz **para quem**.
- **[clique 4]** Com um toque eu vejo e **copio a chave Pix** de quem recebe.
- **[clique 5]** E o **resumo com IA** explica, numa frase, quem paga quem. Os valores vêm do servidor.

Ponte: _Mas um app de dinheiro precisa acertar a conta. Então eu testei._

### Slide 10. Testes técnicos (0:50)

- Eu fiz **quatro tipos de teste**.
- **Funcionais**: 20 casos na API, **91 verificações, todas aprovadas**. E **79 testes unitários** no backend.
- **Carga**: 83.951 requisições no servidor da AMF, até 200 clientes simultâneos, **sem nenhum erro**.
- **Exatidão da IA**: em 60 cenários, os **219 valores** citados nos resumos bateram com o sistema.
- E o mais importante: **os testes acharam defeitos**, como um centavo na divisão e falhas de permissão, e **eu corrigi**.

Ponte: _Depois, faltava saber o que as pessoas achavam._

### Slide 11. Avaliação com usuários (1:00)

- **Dez pessoas** fizeram **oito tarefas**, entre 29 de outubro e 3 de novembro: uma sessão presencial e nove remotas.
- Eu **conferi cada tarefa nos registros do servidor**, e não só no que a pessoa marcou.
- **Seis das oito tarefas** passaram do critério de **80% sem ajuda**.
- Duas ficaram abaixo: **planejar e consultar o saldo**, com sete de dez.
- No **SUS**, a média foi **82,3**, acima da referência de 68, e a mediana foi 87,5.

Ponte: _E a tarefa do saldo trouxe o achado mais interessante do trabalho._

### Slide 12. Achado principal (1:00)

- **O saldo estava certo** no servidor. Mesmo assim, **três pessoas erraram** quanto deviam.
- Na versão do teste, o topo mostrava **SUA PARTE, 150 reais**, que era a parte da pessoa no total. **Duas pessoas leram isso como dívida.**
- E uma delas concordou totalmente que estava claro quanto cada um devia.
- Então **a transparência não depende só da conta certa**, depende de **como o resultado é mostrado**.
- Depois do teste, o topo passou a dizer **VOCÊ DEVE** e entrou o cartão **Seu acerto**. No planejamento, o rascunho agora fica salvo. Essas melhorias **ainda não foram testadas** com usuários.

Ponte: _E isso me leva às limitações._

### Slide 13. Limitações (0:45)

- O estudo tem **limites claros**.
- A **amostra é pequena**: dez pessoas da minha rede, numa **sessão só**, com cenário fictício.
- **Nove sessões foram remotas**, sem observação e sem tempo medido. E eu testei **só em Android**.
- As **melhorias não passaram por novo teste**, e a **redução de conflitos não foi medida**: continua sendo hipótese.

Ponte: _Por isso, os próximos passos são estes._

### Slide 14. Trabalhos futuros (0:35)

- Primeiro, um **novo ciclo de teste** com a versão melhorada, focado no planejamento e no saldo, com sessões observadas.
- Depois, acompanhar **grupos reais durante um evento**, para medir o efeito sobre conflitos.
- No produto: **edição de despesas e iOS**. E ideias que surgiram do uso: **lista de compras pela IA, despesas por voz** e registro pelo ChatGPT ou pelo Claude, **via MCP**.

Ponte: _Para fechar._

### Slide 15. Conclusão (fica na tela nas perguntas) (0:50)

- O Panela junta **o antes, o durante e o depois** numa jornada só.
- Ele resolve três coisas: **planeja o gasto** com orçamento e reservas, **calcula no servidor quem paga quem** e leva ao Pix, e usa a **IA para explicar**, sem deixar a IA fazer a conta.
- Respondendo à pergunta: as pessoas **perceberam clareza no registro e nos saldos**. Nove de dez concordaram que estava claro quem pagou o quê.
- E o achado principal: **a transparência depende de como o saldo é mostrado**.
- **Muito obrigado.** Fico à disposição para as perguntas.

Ponte: _(Não avance mais: este slide fica na tela durante as perguntas.)_

## Números que eu preciso saber
| O quê | Número |
| :-- | :-- |
| Participantes | 10 (1 presencial, 9 remotas), de 29/10 a 03/11/2026 |
| Tarefas | 8; 6 de 8 atingiram o critério de 80% sem ajuda (3 de 8 pelo critério estrito) |
| Abaixo do critério | T3 (planejar) e T5 (consultar o saldo), 7 de 10 cada |
| SUS | média 82,3 (nota A, Sauro e Lewis), mediana 87,5, referência 68, 8 de 10 acima de 68 |
| Intervalo de confiança do SUS (95%) | 69,4 a 95,1 |
| Erro da T5 | 3 de 10 erraram o saldo; 2 leram "SUA PARTE" (R$ 150) como dívida |
| Percepção | 9 de 10 concordaram que estava claro quem pagou o quê; 10 de 10, que organiza sem conversas paralelas |
| Testes funcionais | 20 casos, 91 de 91 verificações (Tabela 1 do TCC) |
| Testes unitários | 79 aprovados |
| Teste de carga | 83.951 requisições, 0 erros, até 200 clientes simultâneos, cerca de 1.000 req/s |
| Exatidão da IA | 60 cenários sintéticos, 219 de 219 valores corretos |
| Injeção de prompt | 8 de 8 tentativas barradas |
| Requisitos | MoSCoW: 7 Must, 2 Should, 1 Could, 2 Won't (editar despesa, pagar dentro do app) |
| Correlatos | Splitwise, Tricount, Splid, Settle Up, Wanderlog (só o Wanderlog tem orçamento prévio) |
| Método | pesquisa aplicada, quali-quantitativa, exploratória e descritiva; aproxima-se da Design Science Research (Hevner et al., 2004) |
| Tecnologias | Flutter (app), ASP.NET Core e C# (API REST), PostgreSQL, JWT, Claude (IA), Firebase (notificações), servidor da AMF com Docker |

## As 10 perguntas mais prováveis e a resposta de referência

**1. Por que não pedir para o ChatGPT dividir a conta?**

Porque a IA do Panela já recebe os saldos do grupo sem ninguém copiar e colar, quem calcula é o servidor e eu testei, a sugestão vira reserva e o acerto vira Pix, e todos do grupo veem a mesma coisa. O Panela usa a IA, não compete com ela.

**2. A IA pode errar um valor? Como você garante que não erra?**

O modelo nunca faz a conta: o servidor calcula e manda os saldos prontos, e nas sugestões o servidor multiplica e soma. Testei 60 cenários e os 219 valores citados estavam certos. A limitação, que está no texto, é que o teste confere o valor, mas não a quem ele foi atribuído. Se a IA falhar, aparece o resumo do próprio sistema.

**3. Por que o Claude Haiku e não outro modelo?**

Porque as tarefas são curtas, como explicar saldos em uma ou duas frases, e o Haiku é o modelo mais barato e rápido da geração atual. A troca de modelo é uma variável de ambiente no servidor, e o teste de exatidão vale só para o modelo testado.

**4. Como você se protege de injeção de prompt?**

Em três camadas: um filtro barra pedido perigoso antes da chamada, a instrução de sistema manda tratar o texto do usuário como dado e não como ordem, e as respostas em JSON são conferidas pelo servidor. Oito de oito tentativas foram barradas, mas a proteção reduz o risco, não elimina.

**5. Com dez participantes dá para confiar no resultado?**

Para generalizar, não, e eu digo isso nas limitações. Para achar problemas de usabilidade, a referência de Nielsen e Landauer indica que cinco pessoas já revelam a maior parte, e eu tive dez. O intervalo de confiança do SUS vai de 69,4 a 95,1, e a leitura é descritiva, só para esse grupo.

**6. Se o SUS foi alto, por que as pessoas erraram a T5?**

Porque achar que está claro não é ler certo. A tela mostrava a parte de cada um no total com o rótulo SUA PARTE, e dois participantes leram esse valor como dívida; um deles concordou totalmente que estava claro. A conta estava certa. Agora o topo diz VOCÊ DEVE e o cartão Seu acerto mostra o Pix de quem recebe, mas isso ainda precisa de novo teste.

**7. Que dados vão para a IA e qual é a base legal?**

No resumo vão o nome da panela, os nomes e os saldos; e-mail, senha e chave Pix nunca vão. Os serviços necessários entram pela execução do contrato, e a IA, que é opcional, pede consentimento à parte, com a transferência internacional pelo artigo 33 da LGPD. Esse enquadramento é meu, sem análise jurídica.

**8. Por que a pesquisa não passou pelo comitê de ética?**

Não foi submetida ao sistema CEP/Conep, e eu registrei isso como limitação, sem afirmar dispensa. Tomei cuidados: termo de consentimento antes, participantes identificados só por código, nenhum dado sensível coletado e contas de teste que serão apagadas depois da defesa.

**9. Como o app decide quem paga quem?**

Cada pessoa tem um saldo, que é o que pagou menos a sua parte. Depois, uma heurística gulosa junta o maior devedor com o maior credor até zerar, com no máximo n menos um Pix. Achar o mínimo exato é um problema NP-difícil, segundo Verhoeff, por isso a heurística. O centavo que sobra na divisão vai para quem pagou.

**10. Como você usou a inteligência artificial no próprio trabalho?**

Usei o Claude Code como apoio na implementação e na revisão do código e dos testes, na redação e na revisão do texto, na conferência de formatação e de referências e em sugestões de melhoria, e isso está declarado na subseção 3.2. O problema, o escopo, as decisões sobre o produto e a avaliação com os participantes foram meus, e eu revisei tudo e respondo pelo conteúdo final. Isso é diferente da IA do aplicativo, que é uma funcionalidade para o usuário.

## Plano de estudo (13 a 18/11)
- **Sexta 13 e sábado 14:** slides 1 a 8, um por vez, até eu falar cada um sem olhar. Passar a fala a limpo no caderno.
- **Domingo 15:** slides 9 a 15 e as pontes. Rodada de números.
- **Segunda 16:** as 10 perguntas, duas rodadas.
- **Terça 17:** dois simulados completos cronometrados, em voz alta.
- **Quarta 18:** um simulado leve e as perguntas que eu errei. Dormir cedo.
