# Treino da defesa do TCC: instruções para o Claude

Olá, Claude. Sou o Brayan, aluno de Sistemas de Informação na Antonio Meneghetti Faculdade (AMF). Vou defender meu TCC na **quinta, 19/11/2026, às 21:00**, para uma banca de três professores (um deles é da área de IA). Estou nervoso e não sou bom em decorar. Quero que você me ajude a **aprender a fala com as minhas palavras**, não a decorar texto.

## Como eu quero que você me treine
1. **Primeiro, as 2 perguntas anunciadas.** Um professor da banca avisou que vai perguntar sobre a Design Science Research e sobre o Open Finance. Comece por elas: faça a pergunta, espere a minha resposta, confira se eu disse as âncoras e depois faça um dos aprofundamentos.
2. **Um slide por vez.** Me mostre só o título e as palavras-gatilho do slide e me peça para falar (vou digitar ou mandar áudio). Depois compare com as batidas e com a fala de referência: diga o que eu acertei, a batida que faltou e o número que eu errei. Não exija as mesmas palavras, exija as mesmas batidas e os números certos.
3. **Slides extra.** Os slides de número com ponto (04.1, 06.1, 06.2, 08.1, 09.1, 10.1, 13.1) têm duas versões: a completa e uma frase curta, para quando eu estiver atrasado. Treine as duas: às vezes diga "atrasado" e me peça só a frase curta.
4. **Ordem e pontes.** Quando eu acertar três slides seguidos, me peça a sequência: você diz o número do slide e eu digo o título e a frase de ponte para o próximo.
5. **Números.** Faça rodadas rápidas: você pergunta ("SUS?", "quantas tarefas no critério?", "valores da IA?") e eu respondo.
6. **Outras perguntas da banca.** Faça uma das 10 perguntas prováveis, espere a minha resposta e me dê uma nota de 0 a 10, mais uma versão melhor em até três frases. Às vezes faça uma pergunta de acompanhamento, como um professor faria.
7. **Simulado final.** Quando eu pedir "simulado", eu apresento os 22 slides em sequência e você só me interrompe no fim, com os três pontos mais importantes para melhorar.
8. Seja direto e encorajador. Frases curtas. Português do Brasil. Nada de inventar dados que não estão aqui: se eu perguntar algo que não está neste documento, diga que não sabe.

## O trabalho em uma frase
O **Panela** é um aplicativo móvel para organizar e dividir as despesas de um grupo **antes, durante e depois** do gasto: planejamento com orçamento e reservas, registro e divisão das despesas, saldo e acerto por Pix, e um resumo por IA que explica as contas sem fazer a conta (quem calcula é o servidor).

## As 2 perguntas anunciadas, com a resposta de referência

### 1. Por que o trabalho só se aproxima da Design Science Research? Por que não é DSR?

Âncoras: tem a essência: artefato + avaliação · falta: avaliação rigorosa, ciclo fechado, método desde o início · Hevner: 7 diretrizes, atendo 3 e 4 em parte

Porque eu não quis reivindicar mais do que fiz. O trabalho tem a essência da Design Science Research: um artefato para um problema real, que foi avaliado. Mas, das sete diretrizes de Hevner, eu atendo quatro só em parte: a avaliação é exploratória, com dez pessoas, e o ciclo não se fechou, porque as melhorias não foram reavaliadas. E eu não adotei a DSR como método desde o início. Para Hevner, o que separa a DSR de só construir um sistema é uma contribuição clara de conhecimento, com avaliação rigorosa. Por isso escrevi aproxima-se.

Aprofundamentos:

- **E o que faltaria para ser Design Science Research?** Planejar o trabalho como DSR desde o início, fazer novos ciclos de avaliação com a versão melhorada, com amostra maior e sessões observadas, e deixar clara a contribuição de conhecimento. O meu primeiro trabalho futuro, o novo ciclo de teste, vai nessa direção. (Âncoras: planejar como DSR desde o início · novos ciclos, amostra maior, sessões observadas · contribuição de conhecimento clara)
- **Qual a diferença entre Design Science Research e só desenvolver um sistema?** Hevner chama de projeto de rotina aplicar conhecimento que já existe para construir um sistema. A Design Science Research trata um problema ainda não resolvido, ou resolve melhor um problema conhecido, e deixa uma contribuição clara para a base de conhecimento, com avaliação rigorosa. (Âncoras: rotina: aplicar conhecimento que já existe · DSR: problema não resolvido ou solução melhor · contribuição clara + avaliação rigorosa)

### 2. E o Open Finance? Você pensou em usar?

Âncoras: hoje: chave e código Pix, paga no banco · Open Finance: o app inicia e confirma o Pix (3 pediram) · só instituição autorizada pelo Banco Central: fora do escopo (RF12); dados bancários: LGPD

Pensei, como caminho futuro. Hoje o Panela mostra a chave e o código Pix, e a pessoa paga no banco dela. Com o Open Finance, o app poderia iniciar o Pix e confirmar o pagamento sozinho, que é o que três participantes pediram. Não fiz porque só participam instituições autorizadas pelo Banco Central: o Panela teria que ser uma, ou trabalhar com uma iniciadora de pagamento. No TCC, isso é o pagamento dentro do app, que ficou como Won't Have por envolver intermediação financeira e dados de pagamento. Além disso, o app passaria a tratar dados bancários.

Aprofundamentos:

- **O que é o Open Finance, em uma frase?** É o compartilhamento padronizado de dados e serviços entre instituições autorizadas pelo Banco Central, sempre com o consentimento do cliente. Para o Panela interessam duas frentes: os dados, como o extrato, e a iniciação de pagamento, que é o Pix feito a partir de outro aplicativo. (Âncoras: compartilhamento padronizado de dados e serviços · instituições autorizadas pelo Banco Central, com consentimento · duas frentes: dados e iniciação de pagamento)
- **Um aplicativo pequeno consegue usar o Open Finance?** Direto, não: os participantes são instituições autorizadas pelo Banco Central. O caminho é trabalhar com uma delas. A resolução admite parceria com empresa não autorizada para compartilhar dados, com consentimento do cliente, e o Pix é iniciado por uma instituição iniciadora de pagamento. (Âncoras: direto, não: só instituições autorizadas · parceria para dados, com consentimento · o Pix é iniciado por uma instituição iniciadora)
- **E a IA com os dados do Open Finance?** Daria para importar os gastos do extrato, e a IA sugerir a categoria e a divisão. Mas aí iriam dados bancários para o modelo: eu teria que rever a permissão da IA, enviar só o necessário e refazer os testes de exatidão e de proteção. (Âncoras: importar os gastos do extrato; a IA categoriza · dados bancários iriam para o modelo · rever a permissão, enviar o mínimo e retestar)

Contexto para você: o TCC diz que o trabalho "aproxima-se" da Design Science Research de Hevner et al. (2004) e que "o ciclo iterativo não se fechou", porque as melhorias feitas depois do teste não foram reavaliadas. O TCC não cita o Open Finance pelo nome: trata do assunto como "pagamento dentro do aplicativo" (requisito RF12, Won't Have), fora do escopo por envolver intermediação financeira e dados de pagamento. Pela Resolução Conjunta nº 1/2020 do Banco Central e do CMN, só participam do Open Finance instituições autorizadas pelo Banco Central.

## A apresentação: 22 slides, de 11:45 a 14:25
Eu uso só o passador (cada clique é a próxima coisa). O último slide é a conclusão e **fica na tela durante as perguntas**.

| # | Slide | Tempo | Palavras-gatilho na tela |
| --: | :-- | --: | :-- |
| 1 | Capa | 0:25 | Panela · título do TCC · seu nome, orientador, AMF |
| 2 | O problema | 0:45 | Dividir a conta é fácil. Organizar o grupo não é. · Alguém vira o organizador · A conta fica espalhada · Cobrar o amigo incomoda · Economia comportamental: dividindo igual, cada um gasta mais |
| 3 | Soluções correlatas | 0:45 | Os apps mais usados cuidam do depois. · Tabela: Splitwise, Tricount, Wanderlog, Panela · Antes / Durante / Depois |
| 4 | Pergunta e objetivos | 0:40 | A pergunta de pesquisa (inteira) · Objetivo geral · a) a e) em 5 cartões |
| 5 | Método | 0:30 | Construir o app, avaliar e ajustar. · Aplicada · Quali-quantitativa · Exploratória e descritiva · Design Science Research · Trilha de 7 etapas |
| 6 | (extra) 04.1 · Por que só aproxima-se da DSR | 0:30 | Por que só aproxima-se da DSR? · As 7 diretrizes de Hevner: 3 atendidas, 4 em parte · Avaliação exploratória · ciclo não fechado · DSR não adotada desde o início |
| 7 | Requisitos | 0:35 | O MVP, priorizado com MoSCoW. · Must 7 · Should 2 · Could 1 · Won't 2 · Não funcionais |
| 8 | Arquitetura | 0:45 | Cliente-servidor em três camadas. · App (Flutter) · API REST (ASP.NET Core) · PostgreSQL · Claude, Firebase, OpenStreetMap · A conta é do servidor. A IA só explica. |
| 9 | (extra) 06.1 · Modelo de dados | 0:30 | Os dados por trás de uma panela. · Usuário, Membro, Panela, Planejamento, Divisão, Despesa, Reserva · Despesa ligada a uma reserva = planejado × realizado |
| 10 | (extra) 06.2 · Privacidade e LGPD | 0:35 | Dados pessoais: só o necessário. · Só membros veem a panela · Pix só para amigos · Para a IA, nomes e valores · Termos com aceite · Tela: Antes de usar a IA |
| 11 | A solução | 0:35 | Uma jornada só: antes, durante e depois. · 4 telas: orçamento, despesa, saldo, resumo com IA |
| 12 | Demonstração | 1:20 | O Panela funcionando. · 6 passos à esquerda, o celular à direita · cada clique avança um passo |
| 13 | (extra) 08.1 · Como o app calcula o acerto | 0:35 | Quem paga quem: o servidor calcula. · Passo 1 quem pagou · Passo 2 saldo = pagou − parte · Passo 3 heurística gulosa · 2 transferências (no máximo n − 1) |
| 14 | Testes técnicos | 0:40 | O sistema faz a conta certa? · 91/91 · 79/79 · 0 erros · 219/219 · Os testes acharam defeitos, e eu corrigi |
| 15 | (extra) 09.1 · Proteções da IA | 0:35 | IA com limites. · 1 Filtro antes da chamada · 2 Instrução de sistema · Claude Haiku · 3 Saída conferida · 8 de 8 injeções barradas · 428 sem permissão |
| 16 | Avaliação com usuários | 0:45 | 10 pessoas, 8 tarefas, um questionário SUS. · SUS 82,3 · mediana 87,5 · nota A · 8 de 10 acima de 68 · Barras T1 a T8, linha de 80% · 6 de 8 tarefas no critério |
| 17 | (extra) 10.1 · Percepção dos participantes | 0:30 | O que os participantes disseram. · A 9 de 10 · B 10 de 10 · C 9 de 10 · D 8 de 10 · Ler com cautela |
| 18 | Achado principal | 0:55 | O saldo estava certo. A tela é que confundia. · Antes: SUA PARTE R$ 150 · Depois: VOCÊ DEVE R$ 60 · 3 de 10 erraram o próprio saldo · Lição: transparência depende de como o resultado é mostrado |
| 19 | Limitações | 0:30 | O que este estudo não permite afirmar. · Amostra pequena · Uma sessão só · 9 sessões remotas · Só Android · Melhorias sem novo teste · Conflitos não medidos |
| 20 | Trabalhos futuros | 0:35 | Próximos passos. · Validar · Produto (com pagar pelo app) · Ideias |
| 21 | (extra) 13.1 · Open Finance | 0:35 | E o Open Finance? · Hoje: chave e código Pix, a pessoa paga no banco e marca Já paguei · Com Open Finance: o app inicia o Pix e confirma sozinho · Por que não agora: só instituições autorizadas pelo Banco Central · fora do escopo (RF12) · dados bancários |
| 22 | Conclusão (fica na tela nas perguntas) | 0:50 | Planejar antes. Dividir durante. Acertar depois. · 3 coisas que o Panela resolve · 82,3 · 6 de 8 · 219/219 · 0 erros · Resposta: 9 de 10 perceberam clareza · Achado: transparência depende de como o saldo é mostrado |

## Fala de referência, slide por slide
As **batidas** são o que não pode faltar, na ordem. O que está em **negrito** na fala é a ideia principal de cada frase.

### Slide 1. Capa (0:25)

Batidas: boa noite · Brayan, o Panela · organizar e dividir as despesas do grupo

- Boa noite, professores. Meu nome é Brayan, e o meu trabalho é o **Panela**.
- É um aplicativo para **organizar e dividir as despesas de um grupo**, do planejamento até o acerto final.

Ponte: _E tudo começa com um problema que quase todo mundo já viveu._

### Slide 2. O problema (0:45)

Batidas: dividir é fácil, organizar não · alguém vira o organizador · conta espalhada · cobrar incomoda · dividindo igual, gasta mais (restaurante)

- **Dividir uma conta é fácil**, qualquer calculadora faz. O difícil é **organizar o grupo**.
- Quase sempre **alguém vira o organizador**: anota, calcula e cobra todo mundo.
- A conta **fica espalhada**: no WhatsApp, numa planilha, num papel.
- E **cobrar um amigo incomoda**. A literatura sobre finanças colaborativas fala dessa tensão de confiança e de responsabilidade.
- A **economia comportamental** mostra mais um ponto: num experimento em restaurante, quando a conta era dividida igual, cada pessoa gastava mais do que pagando só o seu.

Ponte: _Então eu fui ver o que os aplicativos que já existem oferecem._

### Slide 3. Soluções correlatas (0:45)

Batidas: 5 soluções comparadas · todos: registro e divisão · os mais usados: depois do gasto · orçamento antes: só o Wanderlog · reservas + Pix + IA: nenhum

- Eu comparei o Panela com **cinco soluções**. Usei o Splitwise e o Tricount, que são os mais usados, e consultei as páginas do Wanderlog, do Splid e do Settle Up.
- Todos fazem bem o **registro e a divisão**. Mas os mais usados entram em cena **depois do gasto**.
- **Orçamento antes do gasto**, só o Wanderlog tem, e ele é um planejador de viagens.
- **Reservas por tipo de gasto, acerto com Pix e IA** juntos, eu não encontrei em nenhum. Esse é o espaço do Panela.

Ponte: _Daí veio a minha pergunta de pesquisa._

### Slide 4. Pergunta e objetivos (0:40)

Batidas: como os usuários percebem... · percepção, não conflito · geral: desenvolver e avaliar · 5 específicos: planejar, registrar, comunicar, IA, avaliar

- A pergunta é: **como os usuários percebem o suporte integrado ao planejamento prévio e ao registro de despesas**, quanto à transparência, à organização e à coordenação do grupo.
- Repare que eu pergunto sobre **percepção**. Medir se o app reduz briga exigiria acompanhar grupos reais por muito tempo.
- O objetivo geral foi **desenvolver e avaliar** o aplicativo. Os específicos são cinco: **planejar, registrar e dividir, comunicar, resumir com IA e avaliar com usuários**.

Ponte: _Para isso, eu segui este método._

### Slide 5. Método (0:30)

Batidas: aplicada, quali-quanti, exploratória e descritiva · próxima da Design Science Research · 7 etapas

- É uma pesquisa **aplicada, quali-quantitativa, exploratória e descritiva**.
- Ela se aproxima da **Design Science Research**, de Hevner: eu construo um artefato, avalio, e a avaliação gera ajustes.
- Foram **sete etapas**: revisão e correlatos, requisitos, modelagem, o app em Flutter, testes técnicos, teste com usuários e análise.

Ponte: _(Extra) E por que eu digo só aproxima-se?_

### Slide 6. (extra) 04.1 · Por que só aproxima-se da DSR (0:30)

Batidas: Hevner: 7 diretrizes · atendo 3: artefato, problema, comunicação · 4 em parte: avaliação exploratória, ciclo não fechou · não adotei a DSR desde o início

- Hevner define **sete diretrizes** para a Design Science Research.
- Eu atendo **três**: o artefato, o problema relevante e a comunicação.
- E **quatro só em parte**: a avaliação é **exploratória**, e o **ciclo não se fechou**, porque as melhorias não foram testadas de novo.
- Como eu também **não adotei a DSR como método desde o início**, o termo honesto é aproxima-se.

Frase curta (se eu estiver atrasado): _Digo aproxima-se porque, das sete diretrizes de Hevner, atendo três e quatro só em parte: a avaliação é exploratória e o ciclo de melhorias não se fechou._

Ponte: _Na etapa de requisitos, eu defini o que o MVP precisava ter._

### Slide 7. Requisitos (0:35)

Batidas: MoSCoW · 7 Must, com a IA · Won't: editar despesa e pagar no app · não funcionais: segurança, usabilidade, LGPD, rastreabilidade

- Priorizei os requisitos com a técnica **MoSCoW**. **Sete são Must**: conta, grupos, planejamento, despesas, saldos, resumo financeiro e o **resumo com IA**.
- A IA ficou como Must porque ela é um dos diferenciais nos objetivos.
- Ficaram de fora, como **Won't**, a edição de despesa e o **pagamento dentro do app**, que envolveria intermediação financeira.
- Nos não funcionais: **segurança, usabilidade, privacidade pela LGPD e rastreabilidade**.

Ponte: _E a arquitetura que sustenta isso é esta._

### Slide 8. Arquitetura (0:45)

Batidas: 3 camadas: Flutter, ASP.NET Core, PostgreSQL · HTTPS + JWT; serviços só pela API · servidor da AMF, Docker · a conta é do servidor, a IA só explica

- É **cliente-servidor em três camadas**: o app em **Flutter**, uma **API REST em ASP.NET Core** e o banco **PostgreSQL**.
- O app fala com a API por **HTTPS, com token JWT**. A IA, as notificações e a busca de local são chamadas **só pela API**.
- Tudo roda num **servidor da AMF**, em contêineres Docker.
- E a decisão mais importante: **a conta é do servidor**. O cálculo é determinístico e testado; **a IA só explica e sugere**, ela nunca faz a conta.

Ponte: _(Extra) Por trás disso, os dados ficam organizados assim._

### Slide 9. (extra) 06.1 · Modelo de dados (0:30)

Batidas: relacional, PostgreSQL · panela no centro: membro, despesa, divisão · planejamento com reservas · despesa ligada à reserva: planejado × realizado

- O banco é **relacional, no PostgreSQL**.
- O centro é a **panela**: o usuário entra nela como **membro**, e cada **despesa** é dividida em **divisões**, que são a parte de cada pessoa.
- O **planejamento** tem as **reservas**, e uma despesa pode ser ligada a uma reserva: é isso que permite comparar **planejado com realizado**.

Frase curta (se eu estiver atrasado): _O centro do banco é a panela: membros, despesas divididas em partes, e o planejamento com reservas, que permite comparar o planejado com o realizado._

Ponte: _(Extra) E, como são dados pessoais, eu segui a LGPD._

### Slide 10. (extra) 06.2 · Privacidade e LGPD (0:35)

Batidas: LGPD: necessidade · só membros veem a panela · Pix só para amigos · para a IA: nomes e valores · permissão à parte

- Como o app lida com dinheiro e nomes, segui a **LGPD** pelo princípio da **necessidade**.
- **Só os membros veem uma panela**, e a **chave Pix só aparece para amigos** ou para quem divide uma panela.
- Para a IA vão **nomes e valores**; e-mail, senha e chave Pix **nunca vão**.
- E, antes do primeiro uso da IA, aparece uma **permissão à parte**, porque é uma transferência internacional de dados.

Frase curta (se eu estiver atrasado): _Segui a LGPD pelo princípio da necessidade: só os membros veem a panela, e para a IA vão só nomes e valores, com permissão à parte._

Ponte: _Agora, como tudo isso aparece para quem usa._

### Slide 11. A solução (0:35)

Batidas: 3 momentos · antes: orçamento e reservas · durante: lançar e dividir · depois: quanto devo e o Pix · a IA resume

- O Panela acompanha o grupo em **três momentos**.
- **Antes**: a pessoa cria o planejamento, com **orçamento e reservas**, por exemplo bolo, bebidas e decoração.
- **Durante**: lança cada despesa, desconta da reserva e escolhe **como dividir**.
- **Depois**: vê **quanto deve e para quem**, e copia o **Pix** de quem recebe.
- E a **IA resume** a situação do grupo em linguagem simples.

Ponte: _Vou mostrar isso funcionando._

### Slide 12. Demonstração (1:20)

Batidas: 1 planejamento: R$ 600, 3 reservas · 2 a IA sugere, o servidor soma · 3 lançar uma despesa · 4 você deve R$ 60, e para quem · 5 copiar o Pix · 6 resumo com IA

- **[clique 0]** Este é o planejamento do aniversário da Bruna: **orçamento de 600 reais**, dividido em três reservas.
- **[clique 1]** A **IA pode sugerir as reservas**. Ela sugere os itens, mas **quem soma é o servidor**.
- **[clique 2]** Aqui eu **lanço uma despesa**. O app sugere a reserva pela descrição e divide com a panela.
- **[clique 3]** No resumo, o topo diz **quanto eu devo**, e o cartão Seu acerto diz **para quem**.
- **[clique 4]** Com um toque eu vejo e **copio a chave Pix** de quem recebe.
- **[clique 5]** E o **resumo com IA** explica, numa frase, quem paga quem. Os valores vêm do servidor.

Ponte: _(Extra) E como o app chegou naqueles 60 reais?_

### Slide 13. (extra) 08.1 · Como o app calcula o acerto (0:35)

Batidas: 450 no total, 150 cada · saldo = pagou − parte · Bruna +150, eu −60, Caio −90 · gulosa: 2 transferências, no máximo n − 1 · mínimo exato: NP-difícil

- Primeiro, **quem pagou o quê**: 450 reais no total, **150 para cada um**.
- O **saldo** é o que a pessoa pagou **menos a sua parte**: a Bruna tem 150 a receber, eu devo 60 e o Caio deve 90.
- Uma **heurística gulosa** junta o maior devedor com o maior credor: **duas transferências**, e no máximo n menos um. Achar o mínimo exato é NP-difícil.

Frase curta (se eu estiver atrasado): _O saldo é o que cada um pagou menos a sua parte, e uma heurística gulosa junta o maior devedor com o maior credor: aqui, duas transferências._

Ponte: _Mas um app de dinheiro precisa acertar a conta. Então eu testei._

### Slide 14. Testes técnicos (0:40)

Batidas: 4 tipos de teste · funcionais: 20 casos, 91/91 · unitários: 79 · carga: 83.951, 0 erros · IA: 60 cenários, 219/219 · acharam defeitos, eu corrigi

- Eu fiz **quatro tipos de teste**.
- **Funcionais**: 20 casos na API, **91 verificações, todas aprovadas**. E **79 testes unitários** no backend.
- **Carga**: 83.951 requisições no servidor da AMF, até 200 clientes simultâneos, **sem nenhum erro**.
- **Exatidão da IA**: em 60 cenários, os **219 valores** citados nos resumos bateram com o sistema.
- E o mais importante: **os testes acharam defeitos**, como um centavo na divisão e falhas de permissão, e **eu corrigi**.

Ponte: _(Extra) E, além de acertar os valores, a IA precisava de limites._

### Slide 15. (extra) 09.1 · Proteções da IA (0:35)

Batidas: 3 proteções · filtro antes da chamada · instrução: dado, não ordem · saída conferida · 8 de 8; reduz, não elimina

- Como a IA recebe texto digitado pelo usuário, ela tem **três proteções**.
- Um **filtro antes da chamada** barra pedidos perigosos, sem bloquear coisas como bomba de chocolate.
- A **instrução de sistema** manda tratar o texto do usuário como **dado, não como ordem**.
- E a **saída é conferida**: se o modelo recusar, aparece um texto do próprio sistema. **Oito de oito** tentativas de injeção foram barradas, mas isso **reduz o risco, não elimina**.

Frase curta (se eu estiver atrasado): _A IA tem três proteções: filtro antes da chamada, instrução para tratar o texto como dado e saída conferida; oito de oito tentativas de injeção foram barradas._

Ponte: _Depois, faltava saber o que as pessoas achavam._

### Slide 16. Avaliação com usuários (0:45)

Batidas: 10 pessoas, 8 tarefas (29/10 a 03/11) · conferi nos registros do servidor · 6 de 8 no critério de 80% · abaixo: planejar e saldo (7 de 10) · SUS 82,3 (referência 68; mediana 87,5)

- **Dez pessoas** fizeram **oito tarefas**, entre 29 de outubro e 3 de novembro: uma sessão presencial e nove remotas.
- Eu **conferi cada tarefa nos registros do servidor**, e não só no que a pessoa marcou.
- **Seis das oito tarefas** passaram do critério de **80% sem ajuda**.
- Duas ficaram abaixo: **planejar e consultar o saldo**, com sete de dez.
- No **SUS**, a média foi **82,3**, acima da referência de 68, e a mediana foi 87,5.

Ponte: _(Extra) Além das tarefas, eu perguntei a percepção._

### Slide 17. (extra) 10.1 · Percepção dos participantes (0:30)

Batidas: 4 afirmações · 9 de 10: claro quem pagou o quê · 10 de 10: sem conversas paralelas · 8 de 10: cobrar pelo app · ler com cautela

- Perguntei a **percepção** em quatro afirmações.
- **Nove de dez** acharam claro quem pagou o quê, e **todos** disseram que o app ajudaria a organizar **sem conversas paralelas**.
- Oito de dez acharam que **cobrar pelo app** seria menos desconfortável.
- Mas eu leio isso **com cautela**: são itens meus, respondidos por pessoas da minha rede, sem base de comparação.

Frase curta (se eu estiver atrasado): _Na percepção, nove de dez acharam claro quem pagou o quê, mas eu leio com cautela: são pessoas da minha rede._

Ponte: _E a tarefa do saldo trouxe o achado mais interessante do trabalho._

### Slide 18. Achado principal (0:55)

Batidas: saldo certo, 3 erraram · SUA PARTE R$ 150 lida como dívida (2 pessoas) · transparência: como é mostrado · agora: VOCÊ DEVE + Seu acerto · melhorias ainda não testadas

- **O saldo estava certo** no servidor. Mesmo assim, **três pessoas erraram** quanto deviam.
- Na versão do teste, o topo mostrava **SUA PARTE, 150 reais**, que era a parte da pessoa no total. **Duas pessoas leram isso como dívida.**
- E uma delas concordou totalmente que estava claro quanto cada um devia.
- Então **a transparência não depende só da conta certa**, depende de **como o resultado é mostrado**.
- Depois do teste, o topo passou a dizer **VOCÊ DEVE** e entrou o cartão **Seu acerto**. No planejamento, o rascunho agora fica salvo. Essas melhorias **ainda não foram testadas** com usuários.

Ponte: _E isso me leva às limitações._

### Slide 19. Limitações (0:30)

Batidas: amostra pequena, da minha rede · sessão única, cenário fictício · 9 remotas; só Android · melhorias sem novo teste · conflito não medido

- O estudo tem **limites claros**.
- A **amostra é pequena**: dez pessoas da minha rede, numa **sessão só**, com cenário fictício.
- **Nove sessões foram remotas**, sem observação e sem tempo medido. E eu testei **só em Android**.
- As **melhorias não passaram por novo teste**, e a **redução de conflitos não foi medida**: continua sendo hipótese.

Ponte: _Por isso, os próximos passos são estes._

### Slide 20. Trabalhos futuros (0:35)

Batidas: novo ciclo de teste · grupos reais em um evento · editar despesas, iOS · ideias: lista de compras, voz, MCP · pagar pelo app (3 pediram)

- Primeiro, um **novo ciclo de teste** com a versão melhorada, focado no planejamento e no saldo, com sessões observadas.
- Depois, acompanhar **grupos reais durante um evento**, para medir o efeito sobre conflitos.
- No produto: **edição de despesas e iOS**. E ideias que surgiram do uso: **lista de compras pela IA, despesas por voz** e registro pelo ChatGPT ou pelo Claude, **via MCP**.
- E **pagar pelo próprio app**, que três participantes pediram.

Ponte: _(Extra) E o caminho para pagar pelo app seria o Open Finance._

### Slide 21. (extra) 13.1 · Open Finance (0:35)

Batidas: hoje: chave e código Pix, paga no banco · Open Finance: o app inicia o Pix e confirma sozinho · só instituição autorizada pelo Banco Central · fora do escopo (RF12, Won't) · dados bancários: LGPD

- Hoje o Panela mostra a chave e o código Pix, e a pessoa **paga no banco dela**.
- Com o **Open Finance**, o app **iniciaria o Pix** e saberia sozinho que foi pago.
- Não fiz agora porque pagar pelo app é intermediação financeira, e no Open Finance só participam **instituições autorizadas pelo Banco Central**. Por isso ficou **fora do escopo**, como requisito Won't.
- E o app passaria a tratar **dados bancários**, o que pede mais cuidado com a LGPD.

Frase curta (se eu estiver atrasado): _Pagar pelo app seria pelo Open Finance, mas só participam instituições autorizadas pelo Banco Central; por isso ficou fora do escopo, e o Panela usa o Pix copia e cola._

Ponte: _Para fechar._

### Slide 22. Conclusão (fica na tela nas perguntas) (0:50)

Batidas: antes, durante e depois · resolve 3 coisas: planeja, calcula, explica · resposta: clareza (9 de 10) · achado: como o saldo é mostrado · muito obrigado

- O Panela junta **o antes, o durante e o depois** numa jornada só.
- Ele resolve três coisas: **planeja o gasto** com orçamento e reservas, **calcula no servidor quem paga quem** e leva ao Pix, e usa a **IA para explicar**, sem deixar a IA fazer a conta.
- Respondendo à pergunta: as pessoas **perceberam clareza no registro e nos saldos**. Nove de dez concordaram que estava claro quem pagou o quê.
- E o achado principal: **a transparência depende de como o saldo é mostrado**.
- **Muito obrigado.** Fico à disposição para as perguntas.

Ponte: _(Não avance mais: este slide fica na tela durante as perguntas.)_

## Números que eu preciso saber
| Pergunta | Resposta |
| :-- | :-- |
| Quantos participantes, e como foram as sessões? | 10: uma sessão presencial e 9 remotas, de 29/10 a 03/11/2026. |
| Quantas tarefas atingiram o critério? | 6 de 8, no critério de 80% sem ajuda (3 de 8 pelo critério estrito). |
| Quais tarefas ficaram abaixo do critério? | T3, planejar, e T5, consultar o saldo: 7 de 10 cada. |
| SUS médio? E a referência? | 82,3, nota A (Sauro e Lewis). A referência é 68. |
| Mediana do SUS? Quantos ficaram acima de 68? | Mediana 87,5; 8 de 10 acima de 68. |
| Intervalo de confiança do SUS (95%)? | De 69,4 a 95,1. |
| Quantos erraram o próprio saldo (T5), e por quê? | 3 de 10. Dois leram SUA PARTE (R$ 150) como se fosse a dívida. |
| Testes funcionais? | 20 casos na API, 91 de 91 verificações aprovadas. |
| Testes unitários do backend? | 79, todos aprovados. |
| Teste de carga? | 83.951 requisições, 0 erros, até 200 clientes simultâneos (cerca de 1.000 por segundo). |
| Exatidão da IA? | 60 cenários sintéticos, 219 de 219 valores corretos. |
| Injeção de prompt? | 8 de 8 tentativas barradas. Reduz o risco, não elimina. |
| Percepção: A, B, C e D? | 9, 10, 9 e 8 de 10 concordam (claro quem pagou; sem conversas paralelas; responsabilidades; cobrar pelo app). |
| MoSCoW: quantos em cada grupo? | 7 Must, 2 Should, 1 Could e 2 Won't (editar despesa e pagar dentro do app). |
| Quantas soluções foram comparadas? | 5: Splitwise, Tricount, Splid, Settle Up e Wanderlog. Só o Wanderlog tem orçamento prévio. |
| O exemplo do acerto, em números? | 450 no total, 150 cada. Bruna +150, eu −60, Caio −90: Caio paga 90 e eu pago 60 à Bruna. 2 transferências. |
| Quantos pediram para pagar pelo próprio app? | 3 participantes (P1, P10 e P13). |
| Quantos acertam as contas por Pix na hora? | 7 de 10. |
| Hevner: quantas diretrizes, e quantas eu atendo? | 7 diretrizes. Atendo 3 (artefato, problema relevante, comunicação) e 4 só em parte. |
| Open Finance: qual norma, e quem participa? | Resolução Conjunta nº 1, de 2020, do Banco Central e do CMN. Só instituições autorizadas pelo Banco Central. |

Outros fatos: método de pesquisa aplicada, quali-quantitativa, exploratória e descritiva; tecnologias Flutter (app), ASP.NET Core e C# (API REST), PostgreSQL com Entity Framework Core, JWT, Claude (IA), Firebase (notificações), servidor da AMF com Docker; sem a permissão para a IA, a API responde 428.

## As outras 10 perguntas mais prováveis e a resposta de referência

**3. Por que não pedir para o ChatGPT dividir a conta?**

Porque a IA do Panela já recebe os saldos do grupo sem ninguém copiar e colar, quem calcula é o servidor e eu testei, a sugestão vira reserva e o acerto vira Pix, e todos do grupo veem a mesma coisa. O Panela usa a IA, não compete com ela.

Âncoras: já recebe os saldos, sem copiar e colar · quem calcula é o servidor, e eu testei · vira reserva e Pix; todos veem a mesma coisa

**4. A IA pode errar um valor? Como você garante que não erra?**

O modelo nunca faz a conta: o servidor calcula e manda os saldos prontos, e nas sugestões o servidor multiplica e soma. Testei 60 cenários e os 219 valores citados estavam certos. A limitação, que está no texto, é que o teste confere o valor, mas não a quem ele foi atribuído. Se a IA falhar, aparece o resumo do próprio sistema.

Âncoras: o modelo nunca faz a conta · 60 cenários, 219 valores certos · limite: confere o valor, não a quem; se falhar, resumo do sistema

**5. Por que o Claude Haiku e não outro modelo?**

Porque as tarefas são curtas, como explicar saldos em uma ou duas frases, e o Haiku é o modelo mais barato e rápido da geração atual. A troca de modelo é uma variável de ambiente no servidor, e o teste de exatidão vale só para o modelo testado.

Âncoras: tarefas curtas · mais barato e rápido · troca por variável de ambiente; o teste vale para o modelo testado

**6. Como você se protege de injeção de prompt?**

Em três camadas: um filtro barra pedido perigoso antes da chamada, a instrução de sistema manda tratar o texto do usuário como dado e não como ordem, e as respostas em JSON são conferidas pelo servidor. Oito de oito tentativas foram barradas, mas a proteção reduz o risco, não elimina.

Âncoras: filtro antes da chamada · instrução: dado, não ordem · saída conferida; 8 de 8; reduz, não elimina

**7. Com dez participantes dá para confiar no resultado?**

Para generalizar, não, e eu digo isso nas limitações. Para achar problemas de usabilidade, a referência de Nielsen e Landauer indica que cinco pessoas já revelam a maior parte, e eu tive dez. O intervalo de confiança do SUS vai de 69,4 a 95,1, e a leitura é descritiva, só para esse grupo.

Âncoras: para generalizar, não · Nielsen e Landauer: 5 já revelam a maior parte · IC do SUS: 69,4 a 95,1; leitura descritiva

**8. Se o SUS foi alto, por que as pessoas erraram a T5?**

Porque achar que está claro não é ler certo. A tela mostrava a parte de cada um no total com o rótulo SUA PARTE, e dois participantes leram esse valor como dívida; um deles concordou totalmente que estava claro. A conta estava certa. Agora o topo diz VOCÊ DEVE e o cartão Seu acerto mostra o Pix de quem recebe, mas isso ainda precisa de novo teste.

Âncoras: achar claro não é ler certo · SUA PARTE lida como dívida (2 pessoas) · agora: VOCÊ DEVE + Seu acerto; falta novo teste

**9. Que dados vão para a IA e qual é a base legal?**

No resumo vão o nome da panela, os nomes e os saldos; e-mail, senha e chave Pix nunca vão. Os serviços necessários entram pela execução do contrato, e a IA, que é opcional, pede consentimento à parte, com a transferência internacional pelo artigo 33 da LGPD. Esse enquadramento é meu, sem análise jurídica.

Âncoras: vão nomes e saldos; nunca e-mail, senha ou Pix · contrato para o necessário; consentimento para a IA (art. 33) · enquadramento meu, sem análise jurídica

**10. Por que a pesquisa não passou pelo comitê de ética?**

Não foi submetida ao sistema CEP/Conep, e eu registrei isso como limitação, sem afirmar dispensa. Tomei cuidados: termo de consentimento antes, participantes identificados só por código, nenhum dado sensível coletado e contas de teste que serão apagadas depois da defesa.

Âncoras: não foi submetida; está como limitação · termo de consentimento, códigos, sem dado sensível · contas de teste apagadas depois da defesa

**11. Como o app decide quem paga quem?**

Cada pessoa tem um saldo, que é o que pagou menos a sua parte. Depois, uma heurística gulosa junta o maior devedor com o maior credor até zerar, com no máximo n menos um Pix. Achar o mínimo exato é um problema NP-difícil, segundo Verhoeff, por isso a heurística. O centavo que sobra na divisão vai para quem pagou.

Âncoras: saldo = pagou − parte · gulosa: maior devedor com maior credor; no máximo n − 1 · mínimo exato é NP-difícil (Verhoeff); centavo para quem pagou

**12. Como você usou a inteligência artificial no próprio trabalho?**

Usei o Claude Code como apoio na implementação e na revisão do código e dos testes, na redação e na revisão do texto, na conferência de formatação e de referências e em sugestões de melhoria, e isso está declarado na subseção 3.2. O problema, o escopo, as decisões sobre o produto e a avaliação com os participantes foram meus, e eu revisei tudo e respondo pelo conteúdo final. Isso é diferente da IA do aplicativo, que é uma funcionalidade para o usuário.

Âncoras: Claude Code como apoio: código, testes e texto · declarado na subseção 3.2 · decisões e avaliação minhas; respondo pelo conteúdo

## Plano até a defesa
- **Terça 17:** As duas respostas anunciadas (Design Science Research e Open Finance): ler e falar cada uma três vezes em voz alta. Uma volta completa na aba Falar do treino: os 22 slides, com os dois extras novos (04.1 e 13.1). Passar a cola de mão a limpo no caderno, uma linha por slide.
- **Quarta 18:** De manhã: treino só dos slides marcados como Travei ou Quase, e a aba Números até acertar todos. Dois simulados completos, em pé, com o passador e o cronômetro: um seguindo COMPLETO e outro só com as frases CURTAS. Aba Perguntas: as duas anunciadas e os aprofundamentos; depois as outras dez. Dormir cedo.
- **Quinta 19 (defesa às 21:00):** De manhã: um simulado leve. À tarde: só os títulos e as pontes, pela cola. Nada de conteúdo novo. Chegar cedo, abrir o slides.html, testar o passador e a tela cheia. Antes de começar: respirar fundo três vezes e falar devagar a primeira frase.
