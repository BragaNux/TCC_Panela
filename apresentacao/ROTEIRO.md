# Roteiro da defesa (slides novos de 13/11/2026)

**Quinta, 19/11/2026, às 21:00**, Banca 2, sala Mini 2 AMF 3 (a banca começa às 19:00 e você é o último).
Tempo planejado: **12:35** em 15 slides, com a demo de 1:45. Sobra folga até 15 minutos.

## Como a apresentação funciona
- Abra `slides.html` no Chrome ou no Edge. **Não precisa de internet**: fontes e imagens estão dentro do arquivo.
- Tela cheia: **F11**. O botão de "play" de alguns passadores manda F5, e isso também põe em tela cheia (não recarrega a página).
- **Avançar**: passador, clique esquerdo do mouse, seta para a direita ou Page Down. **Voltar**: botão de voltar do passador, clique direito, seta para a esquerda.
- **Tela preta**: tecla B ou o botão de tela preta do passador. Qualquer clique volta.
- Não há nenhum atalho para decorar. **Cada clique é a próxima coisa.** Só na demo (slide 9) cada clique troca a tela do celular, seis vezes.
- **O último slide não avança**: ele fica na tela durante as perguntas, com o resumo do trabalho.
- Se o notebook travar, `slides.pdf` tem os mesmos slides e abre em qualquer computador (na demo, ele mostra só a primeira tela).
- Demo em vídeo (opcional): se houver um arquivo `demo.mp4` na mesma pasta do `slides.html`, o slide 9 toca o vídeo no lugar dos seis passos.

## Mapa (para olhar na véspera)
| # | Slide | Tempo | Acumulado | Palavra-gatilho |
| --: | :-- | --: | --: | :-- |
| 1 | Capa | 0:30 | 0:30 | Panela |
| 2 | O problema | 0:50 | 1:20 | organizar o grupo |
| 3 | Soluções correlatas | 0:50 | 2:10 | depois do gasto |
| 4 | Pergunta e objetivos | 0:45 | 2:55 | percepção |
| 5 | Método | 0:45 | 3:40 | construir e avaliar |
| 6 | Requisitos | 0:35 | 4:15 | MoSCoW |
| 7 | Arquitetura | 0:50 | 5:05 | a conta é do servidor |
| 8 | A solução | 0:45 | 5:50 | antes, durante, depois |
| 9 | Demonstração | 1:45 | 7:35 | 6 cliques |
| 10 | Testes técnicos | 0:50 | 8:25 | conta certa |
| 11 | Avaliação com usuários | 1:00 | 9:25 | 82,3 |
| 12 | Achado principal | 1:00 | 10:25 | a tela confundia |
| 13 | Limitações | 0:45 | 11:10 | não permite afirmar |
| 14 | Trabalhos futuros | 0:35 | 11:45 | validar |
| 15 | Conclusão (fica na tela nas perguntas) | 0:50 | 12:35 | planejar, dividir, acertar |

**Pontos de controle:** saiu da demo perto de **8:30**; começou a conclusão perto de **11:40**. Se estiver atrasado, encurte os slides 13 e 14 (uma frase cada).

## Se travar
1. Olhe o slide e leia a frase grande (o título). Ela é o resumo da fala.
2. Vire para a banca e explique com as suas palavras, um cartão de cada vez.
3. Ainda travado? Respire, diga "como mostra aqui" e leia o próximo cartão. Uma pausa de 2 segundos parece longa só para você.
4. Esqueceu um número? Ele está no slide. Aponte e leia.

---

## Slide 1. Capa (0:30, acumulado 0:30)

**Na tela:** Panela · título do TCC · seu nome, orientador, AMF

**Fala:**

- Boa noite, professores. Meu nome é Brayan, e o meu trabalho é o **Panela**.
- É um aplicativo para **organizar e dividir as despesas de um grupo**, do planejamento até o acerto final.

**Ponte para o próximo:** _E tudo começa com um problema que quase todo mundo já viveu._

## Slide 2. O problema (0:50, acumulado 1:20)

**Na tela:** Dividir a conta é fácil. Organizar o grupo não é. · Alguém vira o organizador · A conta fica espalhada · Cobrar o amigo incomoda · Economia comportamental: dividindo igual, cada um gasta mais

**Fala:**

- **Dividir uma conta é fácil**, qualquer calculadora faz. O difícil é **organizar o grupo**.
- Quase sempre **alguém vira o organizador**: anota, calcula e cobra todo mundo.
- A conta **fica espalhada**: no WhatsApp, numa planilha, num papel.
- E **cobrar um amigo incomoda**. A literatura sobre finanças colaborativas fala dessa tensão de confiança e de responsabilidade.
- A **economia comportamental** mostra mais um ponto: num experimento em restaurante, quando a conta era dividida igual, cada pessoa gastava mais do que pagando só o seu.

**Ponte para o próximo:** _Então eu fui ver o que os aplicativos que já existem oferecem._

## Slide 3. Soluções correlatas (0:50, acumulado 2:10)

**Na tela:** Os apps mais usados cuidam do depois. · Tabela: Splitwise, Tricount, Wanderlog, Panela · Antes / Durante / Depois

**Fala:**

- Eu comparei o Panela com **cinco soluções**. Usei o Splitwise e o Tricount, que são os mais usados, e consultei as páginas do Wanderlog, do Splid e do Settle Up.
- Todos fazem bem o **registro e a divisão**. Mas os mais usados entram em cena **depois do gasto**.
- **Orçamento antes do gasto**, só o Wanderlog tem, e ele é um planejador de viagens.
- **Reservas por tipo de gasto, acerto com Pix e IA** juntos, eu não encontrei em nenhum. Esse é o espaço do Panela.

**Ponte para o próximo:** _Daí veio a minha pergunta de pesquisa._

## Slide 4. Pergunta e objetivos (0:45, acumulado 2:55)

**Na tela:** A pergunta de pesquisa (inteira) · Objetivo geral · a) a e) em 5 cartões

**Fala:**

- A pergunta é: **como os usuários percebem o suporte integrado ao planejamento prévio e ao registro de despesas**, quanto à transparência, à organização e à coordenação do grupo.
- Repare que eu pergunto sobre **percepção**. Medir se o app reduz briga exigiria acompanhar grupos reais por muito tempo.
- O objetivo geral foi **desenvolver e avaliar** o aplicativo. Os específicos são cinco: **planejar, registrar e dividir, comunicar, resumir com IA e avaliar com usuários**.

**Ponte para o próximo:** _Para isso, eu segui este método._

## Slide 5. Método (0:45, acumulado 3:40)

**Na tela:** Construir o app, avaliar e ajustar. · Aplicada · Quali-quantitativa · Exploratória e descritiva · Design Science Research · Trilha de 7 etapas

**Fala:**

- É uma pesquisa **aplicada, quali-quantitativa, exploratória e descritiva**.
- Ela se aproxima da **Design Science Research**: eu construo um artefato, avalio, e a avaliação gera ajustes.
- Foram **sete etapas**: revisão e correlatos, requisitos, modelagem, o app em Flutter, testes técnicos, teste com usuários e análise.

**Ponte para o próximo:** _Na etapa de requisitos, eu defini o que o MVP precisava ter._

## Slide 6. Requisitos (0:35, acumulado 4:15)

**Na tela:** O MVP, priorizado com MoSCoW. · Must 7 · Should 2 · Could 1 · Won't 2 · Não funcionais

**Fala:**

- Priorizei os requisitos com a técnica **MoSCoW**. **Sete são Must**: conta, grupos, planejamento, despesas, saldos, resumo financeiro e o **resumo com IA**.
- A IA ficou como Must porque ela é um dos diferenciais nos objetivos.
- Ficaram de fora, como **Won't**, a edição de despesa e o **pagamento dentro do app**, que envolveria intermediação financeira.
- Nos não funcionais: **segurança, usabilidade, privacidade pela LGPD e rastreabilidade**.

**Ponte para o próximo:** _E a arquitetura que sustenta isso é esta._

## Slide 7. Arquitetura (0:50, acumulado 5:05)

**Na tela:** Cliente-servidor em três camadas. · App (Flutter) · API REST (ASP.NET Core) · PostgreSQL · Claude, Firebase, OpenStreetMap · A conta é do servidor. A IA só explica.

**Fala:**

- É **cliente-servidor em três camadas**: o app em **Flutter**, uma **API REST em ASP.NET Core** e o banco **PostgreSQL**.
- O app fala com a API por **HTTPS, com token JWT**. A IA, as notificações e a busca de local são chamadas **só pela API**.
- Tudo roda num **servidor da AMF**, em contêineres Docker.
- E a decisão mais importante: **a conta é do servidor**. O cálculo é determinístico e testado; **a IA só explica e sugere**, ela nunca faz a conta.

**Ponte para o próximo:** _Agora, como isso aparece para quem usa._

## Slide 8. A solução (0:45, acumulado 5:50)

**Na tela:** Uma jornada só: antes, durante e depois. · 4 telas: orçamento, despesa, saldo, resumo com IA

**Fala:**

- O Panela acompanha o grupo em **três momentos**.
- **Antes**: a pessoa cria o planejamento, com **orçamento e reservas**, por exemplo bolo, bebidas e decoração.
- **Durante**: lança cada despesa, desconta da reserva e escolhe **como dividir**.
- **Depois**: vê **quanto deve e para quem**, e copia o **Pix** de quem recebe.
- E a **IA resume** a situação do grupo em linguagem simples.

**Ponte para o próximo:** _Vou mostrar isso funcionando._

## Slide 9. Demonstração (1:45, acumulado 7:35)

**Na tela:** O Panela funcionando. · 6 passos à esquerda, o celular à direita · cada clique avança um passo

**Fala:**

- **[clique 0]** Este é o planejamento do aniversário da Bruna: **orçamento de 600 reais**, dividido em três reservas.
- **[clique 1]** A **IA pode sugerir as reservas**. Ela sugere os itens, mas **quem soma é o servidor**.
- **[clique 2]** Aqui eu **lanço uma despesa**. O app sugere a reserva pela descrição e divide com a panela.
- **[clique 3]** No resumo, o topo diz **quanto eu devo**, e o cartão Seu acerto diz **para quem**.
- **[clique 4]** Com um toque eu vejo e **copio a chave Pix** de quem recebe.
- **[clique 5]** E o **resumo com IA** explica, numa frase, quem paga quem. Os valores vêm do servidor.

**Ponte para o próximo:** _Mas um app de dinheiro precisa acertar a conta. Então eu testei._

## Slide 10. Testes técnicos (0:50, acumulado 8:25)

**Na tela:** O sistema faz a conta certa? · 91/91 · 79/79 · 0 erros · 219/219 · Os testes acharam defeitos, e eu corrigi

**Fala:**

- Eu fiz **quatro tipos de teste**.
- **Funcionais**: 20 casos na API, **91 verificações, todas aprovadas**. E **79 testes unitários** no backend.
- **Carga**: 83.951 requisições no servidor da AMF, até 200 clientes simultâneos, **sem nenhum erro**.
- **Exatidão da IA**: em 60 cenários, os **219 valores** citados nos resumos bateram com o sistema.
- E o mais importante: **os testes acharam defeitos**, como um centavo na divisão e falhas de permissão, e **eu corrigi**.

**Ponte para o próximo:** _Depois, faltava saber o que as pessoas achavam._

## Slide 11. Avaliação com usuários (1:00, acumulado 9:25)

**Na tela:** 10 pessoas, 8 tarefas, um questionário SUS. · SUS 82,3 · mediana 87,5 · nota A · 8 de 10 acima de 68 · Barras T1 a T8, linha de 80% · 6 de 8 tarefas no critério

**Fala:**

- **Dez pessoas** fizeram **oito tarefas**, entre 29 de outubro e 3 de novembro: uma sessão presencial e nove remotas.
- Eu **conferi cada tarefa nos registros do servidor**, e não só no que a pessoa marcou.
- **Seis das oito tarefas** passaram do critério de **80% sem ajuda**.
- Duas ficaram abaixo: **planejar e consultar o saldo**, com sete de dez.
- No **SUS**, a média foi **82,3**, acima da referência de 68, e a mediana foi 87,5.

**Ponte para o próximo:** _E a tarefa do saldo trouxe o achado mais interessante do trabalho._

## Slide 12. Achado principal (1:00, acumulado 10:25)

**Na tela:** O saldo estava certo. A tela é que confundia. · Antes: SUA PARTE R$ 150 · Depois: VOCÊ DEVE R$ 60 · 3 de 10 erraram o próprio saldo · Lição: transparência depende de como o resultado é mostrado

**Fala:**

- **O saldo estava certo** no servidor. Mesmo assim, **três pessoas erraram** quanto deviam.
- Na versão do teste, o topo mostrava **SUA PARTE, 150 reais**, que era a parte da pessoa no total. **Duas pessoas leram isso como dívida.**
- E uma delas concordou totalmente que estava claro quanto cada um devia.
- Então **a transparência não depende só da conta certa**, depende de **como o resultado é mostrado**.
- Depois do teste, o topo passou a dizer **VOCÊ DEVE** e entrou o cartão **Seu acerto**. No planejamento, o rascunho agora fica salvo. Essas melhorias **ainda não foram testadas** com usuários.

**Ponte para o próximo:** _E isso me leva às limitações._

## Slide 13. Limitações (0:45, acumulado 11:10)

**Na tela:** O que este estudo não permite afirmar. · Amostra pequena · Uma sessão só · 9 sessões remotas · Só Android · Melhorias sem novo teste · Conflitos não medidos

**Fala:**

- O estudo tem **limites claros**.
- A **amostra é pequena**: dez pessoas da minha rede, numa **sessão só**, com cenário fictício.
- **Nove sessões foram remotas**, sem observação e sem tempo medido. E eu testei **só em Android**.
- As **melhorias não passaram por novo teste**, e a **redução de conflitos não foi medida**: continua sendo hipótese.

**Ponte para o próximo:** _Por isso, os próximos passos são estes._

## Slide 14. Trabalhos futuros (0:35, acumulado 11:45)

**Na tela:** Próximos passos. · Validar · Produto · Ideias

**Fala:**

- Primeiro, um **novo ciclo de teste** com a versão melhorada, focado no planejamento e no saldo, com sessões observadas.
- Depois, acompanhar **grupos reais durante um evento**, para medir o efeito sobre conflitos.
- No produto: **edição de despesas e iOS**. E ideias que surgiram do uso: **lista de compras pela IA, despesas por voz** e registro pelo ChatGPT ou pelo Claude, **via MCP**.

**Ponte para o próximo:** _Para fechar._

## Slide 15. Conclusão (fica na tela nas perguntas) (0:50, acumulado 12:35)

**Na tela:** Planejar antes. Dividir durante. Acertar depois. · 3 coisas que o Panela resolve · 82,3 · 6 de 8 · 219/219 · 0 erros · Achado: transparência depende de como o saldo é mostrado

**Fala:**

- O Panela junta **o antes, o durante e o depois** numa jornada só.
- Ele resolve três coisas: **planeja o gasto** com orçamento e reservas, **calcula no servidor quem paga quem** e leva ao Pix, e usa a **IA para explicar**, sem deixar a IA fazer a conta.
- Respondendo à pergunta: as pessoas **perceberam clareza no registro e nos saldos**. Nove de dez concordaram que estava claro quem pagou o quê.
- E o achado principal: **a transparência depende de como o saldo é mostrado**.
- **Muito obrigado.** Fico à disposição para as perguntas.

**Ponte para o próximo:** _(Não avance mais: este slide fica na tela durante as perguntas.)_

---

## As 10 perguntas mais prováveis (respostas curtas)
O slide final fica na tela enquanto você responde. Resposta boa tem três partes: **o que eu fiz, o número e a limitação**.
Se não souber: "isso eu não cheguei a avaliar no trabalho; eu iria por tal caminho". Honestidade não tira ponto.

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

Mais perguntas, com evidência no texto: `PERGUNTAS.md`. Números e "como funciona": `ESTUDO.md`.
