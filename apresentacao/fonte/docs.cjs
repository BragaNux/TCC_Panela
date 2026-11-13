// Gera ROTEIRO.md, PARA_O_CLAUDE_CONVERSA.md e o HTML do roteiro impresso (fonte/roteiro-print.html)
// a partir de uma fonte só (as falas abaixo seguem os slides de apresentacao/slides.html).
const fs = require("fs");
const R = require("path").resolve(__dirname, "..") + "/";
const D = __dirname + "/";

const FALAS = [
  { n: 1, titulo: "Capa", t: 30,
    tela: ["Panela", "título do TCC", "seu nome, orientador, AMF"],
    fala: [
      "Boa noite, professores. Meu nome é Brayan, e o meu trabalho é o **Panela**.",
      "É um aplicativo para **organizar e dividir as despesas de um grupo**, do planejamento até o acerto final.",
    ],
    ponte: "E tudo começa com um problema que quase todo mundo já viveu." },
  { n: 2, titulo: "O problema", t: 50,
    tela: ["Dividir a conta é fácil. Organizar o grupo não é.", "Alguém vira o organizador", "A conta fica espalhada", "Cobrar o amigo incomoda", "Economia comportamental: dividindo igual, cada um gasta mais"],
    fala: [
      "**Dividir uma conta é fácil**, qualquer calculadora faz. O difícil é **organizar o grupo**.",
      "Quase sempre **alguém vira o organizador**: anota, calcula e cobra todo mundo.",
      "A conta **fica espalhada**: no WhatsApp, numa planilha, num papel.",
      "E **cobrar um amigo incomoda**. A literatura sobre finanças colaborativas fala dessa tensão de confiança e de responsabilidade.",
      "A **economia comportamental** mostra mais um ponto: num experimento em restaurante, quando a conta era dividida igual, cada pessoa gastava mais do que pagando só o seu.",
    ],
    ponte: "Então eu fui ver o que os aplicativos que já existem oferecem." },
  { n: 3, titulo: "Soluções correlatas", t: 50,
    tela: ["Os apps mais usados cuidam do depois.", "Tabela: Splitwise, Tricount, Wanderlog, Panela", "Antes / Durante / Depois"],
    fala: [
      "Eu comparei o Panela com **cinco soluções**. Usei o Splitwise e o Tricount, que são os mais usados, e consultei as páginas do Wanderlog, do Splid e do Settle Up.",
      "Todos fazem bem o **registro e a divisão**. Mas os mais usados entram em cena **depois do gasto**.",
      "**Orçamento antes do gasto**, só o Wanderlog tem, e ele é um planejador de viagens.",
      "**Reservas por tipo de gasto, acerto com Pix e IA** juntos, eu não encontrei em nenhum. Esse é o espaço do Panela.",
    ],
    ponte: "Daí veio a minha pergunta de pesquisa." },
  { n: 4, titulo: "Pergunta e objetivos", t: 45,
    tela: ["A pergunta de pesquisa (inteira)", "Objetivo geral", "a) a e) em 5 cartões"],
    fala: [
      "A pergunta é: **como os usuários percebem o suporte integrado ao planejamento prévio e ao registro de despesas**, quanto à transparência, à organização e à coordenação do grupo.",
      "Repare que eu pergunto sobre **percepção**. Medir se o app reduz briga exigiria acompanhar grupos reais por muito tempo.",
      "O objetivo geral foi **desenvolver e avaliar** o aplicativo. Os específicos são cinco: **planejar, registrar e dividir, comunicar, resumir com IA e avaliar com usuários**.",
    ],
    ponte: "Para isso, eu segui este método." },
  { n: 5, titulo: "Método", t: 45,
    tela: ["Construir o app, avaliar e ajustar.", "Aplicada · Quali-quantitativa · Exploratória e descritiva", "Design Science Research", "Trilha de 7 etapas"],
    fala: [
      "É uma pesquisa **aplicada, quali-quantitativa, exploratória e descritiva**.",
      "Ela se aproxima da **Design Science Research**: eu construo um artefato, avalio, e a avaliação gera ajustes.",
      "Foram **sete etapas**: revisão e correlatos, requisitos, modelagem, o app em Flutter, testes técnicos, teste com usuários e análise.",
    ],
    ponte: "Na etapa de requisitos, eu defini o que o MVP precisava ter." },
  { n: 6, titulo: "Requisitos", t: 35,
    tela: ["O MVP, priorizado com MoSCoW.", "Must 7 · Should 2 · Could 1 · Won't 2", "Não funcionais"],
    fala: [
      "Priorizei os requisitos com a técnica **MoSCoW**. **Sete são Must**: conta, grupos, planejamento, despesas, saldos, resumo financeiro e o **resumo com IA**.",
      "A IA ficou como Must porque ela é um dos diferenciais nos objetivos.",
      "Ficaram de fora, como **Won't**, a edição de despesa e o **pagamento dentro do app**, que envolveria intermediação financeira.",
      "Nos não funcionais: **segurança, usabilidade, privacidade pela LGPD e rastreabilidade**.",
    ],
    ponte: "E a arquitetura que sustenta isso é esta." },
  { n: 7, titulo: "Arquitetura", t: 50,
    tela: ["Cliente-servidor em três camadas.", "App (Flutter) · API REST (ASP.NET Core) · PostgreSQL", "Claude, Firebase, OpenStreetMap", "A conta é do servidor. A IA só explica."],
    fala: [
      "É **cliente-servidor em três camadas**: o app em **Flutter**, uma **API REST em ASP.NET Core** e o banco **PostgreSQL**.",
      "O app fala com a API por **HTTPS, com token JWT**. A IA, as notificações e a busca de local são chamadas **só pela API**.",
      "Tudo roda num **servidor da AMF**, em contêineres Docker.",
      "E a decisão mais importante: **a conta é do servidor**. O cálculo é determinístico e testado; **a IA só explica e sugere**, ela nunca faz a conta.",
    ],
    ponte: "Agora, como isso aparece para quem usa." },
  { n: 8, titulo: "A solução", t: 45,
    tela: ["Uma jornada só: antes, durante e depois.", "4 telas: orçamento, despesa, saldo, resumo com IA"],
    fala: [
      "O Panela acompanha o grupo em **três momentos**.",
      "**Antes**: a pessoa cria o planejamento, com **orçamento e reservas**, por exemplo bolo, bebidas e decoração.",
      "**Durante**: lança cada despesa, desconta da reserva e escolhe **como dividir**.",
      "**Depois**: vê **quanto deve e para quem**, e copia o **Pix** de quem recebe.",
      "E a **IA resume** a situação do grupo em linguagem simples.",
    ],
    ponte: "Vou mostrar isso funcionando." },
  { n: 9, titulo: "Demonstração", t: 105, demo: true,
    tela: ["O Panela funcionando.", "6 passos à esquerda, o celular à direita", "cada clique avança um passo"],
    fala: [
      "**[clique 0]** Este é o planejamento do aniversário da Bruna: **orçamento de 600 reais**, dividido em três reservas.",
      "**[clique 1]** A **IA pode sugerir as reservas**. Ela sugere os itens, mas **quem soma é o servidor**.",
      "**[clique 2]** Aqui eu **lanço uma despesa**. O app sugere a reserva pela descrição e divide com a panela.",
      "**[clique 3]** No resumo, o topo diz **quanto eu devo**, e o cartão Seu acerto diz **para quem**.",
      "**[clique 4]** Com um toque eu vejo e **copio a chave Pix** de quem recebe.",
      "**[clique 5]** E o **resumo com IA** explica, numa frase, quem paga quem. Os valores vêm do servidor.",
    ],
    ponte: "Mas um app de dinheiro precisa acertar a conta. Então eu testei." },
  { n: 10, titulo: "Testes técnicos", t: 50,
    tela: ["O sistema faz a conta certa?", "91/91 · 79/79 · 0 erros · 219/219", "Os testes acharam defeitos, e eu corrigi"],
    fala: [
      "Eu fiz **quatro tipos de teste**.",
      "**Funcionais**: 20 casos na API, **91 verificações, todas aprovadas**. E **79 testes unitários** no backend.",
      "**Carga**: 83.951 requisições no servidor da AMF, até 200 clientes simultâneos, **sem nenhum erro**.",
      "**Exatidão da IA**: em 60 cenários, os **219 valores** citados nos resumos bateram com o sistema.",
      "E o mais importante: **os testes acharam defeitos**, como um centavo na divisão e falhas de permissão, e **eu corrigi**.",
    ],
    ponte: "Depois, faltava saber o que as pessoas achavam." },
  { n: 11, titulo: "Avaliação com usuários", t: 60,
    tela: ["10 pessoas, 8 tarefas, um questionário SUS.", "SUS 82,3 · mediana 87,5 · nota A · 8 de 10 acima de 68", "Barras T1 a T8, linha de 80%", "6 de 8 tarefas no critério"],
    fala: [
      "**Dez pessoas** fizeram **oito tarefas**, entre 29 de outubro e 3 de novembro: uma sessão presencial e nove remotas.",
      "Eu **conferi cada tarefa nos registros do servidor**, e não só no que a pessoa marcou.",
      "**Seis das oito tarefas** passaram do critério de **80% sem ajuda**.",
      "Duas ficaram abaixo: **planejar e consultar o saldo**, com sete de dez.",
      "No **SUS**, a média foi **82,3**, acima da referência de 68, e a mediana foi 87,5.",
    ],
    ponte: "E a tarefa do saldo trouxe o achado mais interessante do trabalho." },
  { n: 12, titulo: "Achado principal", t: 60,
    tela: ["O saldo estava certo. A tela é que confundia.", "Antes: SUA PARTE R$ 150 · Depois: VOCÊ DEVE R$ 60", "3 de 10 erraram o próprio saldo", "Lição: transparência depende de como o resultado é mostrado"],
    fala: [
      "**O saldo estava certo** no servidor. Mesmo assim, **três pessoas erraram** quanto deviam.",
      "Na versão do teste, o topo mostrava **SUA PARTE, 150 reais**, que era a parte da pessoa no total. **Duas pessoas leram isso como dívida.**",
      "E uma delas concordou totalmente que estava claro quanto cada um devia.",
      "Então **a transparência não depende só da conta certa**, depende de **como o resultado é mostrado**.",
      "Depois do teste, o topo passou a dizer **VOCÊ DEVE** e entrou o cartão **Seu acerto**. No planejamento, o rascunho agora fica salvo. Essas melhorias **ainda não foram testadas** com usuários.",
    ],
    ponte: "E isso me leva às limitações." },
  { n: 13, titulo: "Limitações", t: 45,
    tela: ["O que este estudo não permite afirmar.", "Amostra pequena · Uma sessão só · 9 sessões remotas", "Só Android · Melhorias sem novo teste · Conflitos não medidos"],
    fala: [
      "O estudo tem **limites claros**.",
      "A **amostra é pequena**: dez pessoas da minha rede, numa **sessão só**, com cenário fictício.",
      "**Nove sessões foram remotas**, sem observação e sem tempo medido. E eu testei **só em Android**.",
      "As **melhorias não passaram por novo teste**, e a **redução de conflitos não foi medida**: continua sendo hipótese.",
    ],
    ponte: "Por isso, os próximos passos são estes." },
  { n: 14, titulo: "Trabalhos futuros", t: 35,
    tela: ["Próximos passos.", "Validar · Produto · Ideias"],
    fala: [
      "Primeiro, um **novo ciclo de teste** com a versão melhorada, focado no planejamento e no saldo, com sessões observadas.",
      "Depois, acompanhar **grupos reais durante um evento**, para medir o efeito sobre conflitos.",
      "No produto: **edição de despesas e iOS**. E ideias que surgiram do uso: **lista de compras pela IA, despesas por voz** e registro pelo ChatGPT ou pelo Claude, **via MCP**.",
    ],
    ponte: "Para fechar." },
  { n: 15, titulo: "Conclusão (fica na tela nas perguntas)", t: 50, final: true,
    tela: ["Planejar antes. Dividir durante. Acertar depois.", "3 coisas que o Panela resolve", "82,3 · 6 de 8 · 219/219 · 0 erros", "Achado: transparência depende de como o saldo é mostrado"],
    fala: [
      "O Panela junta **o antes, o durante e o depois** numa jornada só.",
      "Ele resolve três coisas: **planeja o gasto** com orçamento e reservas, **calcula no servidor quem paga quem** e leva ao Pix, e usa a **IA para explicar**, sem deixar a IA fazer a conta.",
      "Respondendo à pergunta: as pessoas **perceberam clareza no registro e nos saldos**. Nove de dez concordaram que estava claro quem pagou o quê.",
      "E o achado principal: **a transparência depende de como o saldo é mostrado**.",
      "**Muito obrigado.** Fico à disposição para as perguntas.",
    ],
    ponte: "(Não avance mais: este slide fica na tela durante as perguntas.)" },
];

const PERGUNTAS = [
  { q: "Por que não pedir para o ChatGPT dividir a conta?",
    r: "Porque a IA do Panela já recebe os saldos do grupo sem ninguém copiar e colar, quem calcula é o servidor e eu testei, a sugestão vira reserva e o acerto vira Pix, e todos do grupo veem a mesma coisa. O Panela usa a IA, não compete com ela." },
  { q: "A IA pode errar um valor? Como você garante que não erra?",
    r: "O modelo nunca faz a conta: o servidor calcula e manda os saldos prontos, e nas sugestões o servidor multiplica e soma. Testei 60 cenários e os 219 valores citados estavam certos. A limitação, que está no texto, é que o teste confere o valor, mas não a quem ele foi atribuído. Se a IA falhar, aparece o resumo do próprio sistema." },
  { q: "Por que o Claude Haiku e não outro modelo?",
    r: "Porque as tarefas são curtas, como explicar saldos em uma ou duas frases, e o Haiku é o modelo mais barato e rápido da geração atual. A troca de modelo é uma variável de ambiente no servidor, e o teste de exatidão vale só para o modelo testado." },
  { q: "Como você se protege de injeção de prompt?",
    r: "Em três camadas: um filtro barra pedido perigoso antes da chamada, a instrução de sistema manda tratar o texto do usuário como dado e não como ordem, e as respostas em JSON são conferidas pelo servidor. Oito de oito tentativas foram barradas, mas a proteção reduz o risco, não elimina." },
  { q: "Com dez participantes dá para confiar no resultado?",
    r: "Para generalizar, não, e eu digo isso nas limitações. Para achar problemas de usabilidade, a referência de Nielsen e Landauer indica que cinco pessoas já revelam a maior parte, e eu tive dez. O intervalo de confiança do SUS vai de 69,4 a 95,1, e a leitura é descritiva, só para esse grupo." },
  { q: "Se o SUS foi alto, por que as pessoas erraram a T5?",
    r: "Porque achar que está claro não é ler certo. A tela mostrava a parte de cada um no total com o rótulo SUA PARTE, e dois participantes leram esse valor como dívida; um deles concordou totalmente que estava claro. A conta estava certa. Agora o topo diz VOCÊ DEVE e o cartão Seu acerto mostra o Pix de quem recebe, mas isso ainda precisa de novo teste." },
  { q: "Que dados vão para a IA e qual é a base legal?",
    r: "No resumo vão o nome da panela, os nomes e os saldos; e-mail, senha e chave Pix nunca vão. Os serviços necessários entram pela execução do contrato, e a IA, que é opcional, pede consentimento à parte, com a transferência internacional pelo artigo 33 da LGPD. Esse enquadramento é meu, sem análise jurídica." },
  { q: "Por que a pesquisa não passou pelo comitê de ética?",
    r: "Não foi submetida ao sistema CEP/Conep, e eu registrei isso como limitação, sem afirmar dispensa. Tomei cuidados: termo de consentimento antes, participantes identificados só por código, nenhum dado sensível coletado e contas de teste que serão apagadas depois da defesa." },
  { q: "Como o app decide quem paga quem?",
    r: "Cada pessoa tem um saldo, que é o que pagou menos a sua parte. Depois, uma heurística gulosa junta o maior devedor com o maior credor até zerar, com no máximo n menos um Pix. Achar o mínimo exato é um problema NP-difícil, segundo Verhoeff, por isso a heurística. O centavo que sobra na divisão vai para quem pagou." },
  { q: "Como você usou a inteligência artificial no próprio trabalho?",
    r: "Usei o Claude Code como apoio na implementação e na revisão do código e dos testes, na redação e na revisão do texto, na conferência de formatação e de referências e em sugestões de melhoria, e isso está declarado na subseção 3.2. O problema, o escopo, as decisões sobre o produto e a avaliação com os participantes foram meus, e eu revisei tudo e respondo pelo conteúdo final. Isso é diferente da IA do aplicativo, que é uma funcionalidade para o usuário." },
];

const mmss = (s) => Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
let acc = 0;
FALAS.forEach((f) => { acc += f.t; f.acum = acc; });
const TOTAL = acc;

// ---------- ROTEIRO.md ----------
let L = `# Roteiro da defesa (slides novos de 13/11/2026)

**Quinta, 19/11/2026, às 21:00**, Banca 2, sala Mini 2 AMF 3 (a banca começa às 19:00 e você é o último).
Tempo planejado: **${mmss(TOTAL)}** em 15 slides, com a demo de ${mmss(FALAS[8].t)}. Sobra folga até 15 minutos.

## Como a apresentação funciona
- Abra \`slides.html\` no Chrome ou no Edge. **Não precisa de internet**: fontes e imagens estão dentro do arquivo.
- Tela cheia: **F11**. O botão de "play" de alguns passadores manda F5, e isso também põe em tela cheia (não recarrega a página).
- **Avançar**: passador, clique esquerdo do mouse, seta para a direita ou Page Down. **Voltar**: botão de voltar do passador, clique direito, seta para a esquerda.
- **Tela preta**: tecla B ou o botão de tela preta do passador. Qualquer clique volta.
- Não há nenhum atalho para decorar. **Cada clique é a próxima coisa.** Só na demo (slide 9) cada clique troca a tela do celular, seis vezes.
- **O último slide não avança**: ele fica na tela durante as perguntas, com o resumo do trabalho.
- Se o notebook travar, \`slides.pdf\` tem os mesmos slides e abre em qualquer computador (na demo, ele mostra só a primeira tela).
- Demo em vídeo (opcional): se houver um arquivo \`demo.mp4\` na mesma pasta do \`slides.html\`, o slide 9 toca o vídeo no lugar dos seis passos.

## Mapa (para olhar na véspera)
| # | Slide | Tempo | Acumulado | Palavra-gatilho |
| --: | :-- | --: | --: | :-- |
`;
const GATILHO = ["Panela", "organizar o grupo", "depois do gasto", "percepção", "construir e avaliar", "MoSCoW", "a conta é do servidor", "antes, durante, depois", "6 cliques", "conta certa", "82,3", "a tela confundia", "não permite afirmar", "validar", "planejar, dividir, acertar"];
FALAS.forEach((f, k) => { L += `| ${f.n} | ${f.titulo} | ${mmss(f.t)} | ${mmss(f.acum)} | ${GATILHO[k]} |\n`; });
L += `
**Pontos de controle:** saiu da demo perto de **8:30**; começou a conclusão perto de **11:40**. Se estiver atrasado, encurte os slides 13 e 14 (uma frase cada).

## Se travar
1. Olhe o slide e leia a frase grande (o título). Ela é o resumo da fala.
2. Vire para a banca e explique com as suas palavras, um cartão de cada vez.
3. Ainda travado? Respire, diga "como mostra aqui" e leia o próximo cartão. Uma pausa de 2 segundos parece longa só para você.
4. Esqueceu um número? Ele está no slide. Aponte e leia.

---

`;
FALAS.forEach((f) => {
  L += `## Slide ${f.n}. ${f.titulo} (${mmss(f.t)}, acumulado ${mmss(f.acum)})\n\n`;
  L += `**Na tela:** ${f.tela.join(" · ")}\n\n`;
  L += `**Fala:**\n\n`;
  f.fala.forEach((l) => { L += `- ${l}\n`; });
  L += `\n**Ponte para o próximo:** _${f.ponte}_\n\n`;
});
L += `---

## As 10 perguntas mais prováveis (respostas curtas)
O slide final fica na tela enquanto você responde. Resposta boa tem três partes: **o que eu fiz, o número e a limitação**.
Se não souber: "isso eu não cheguei a avaliar no trabalho; eu iria por tal caminho". Honestidade não tira ponto.

`;
PERGUNTAS.forEach((p, k) => { L += `**${k + 1}. ${p.q}**\n\n${p.r}\n\n`; });
L += `Mais perguntas, com evidência no texto: \`PERGUNTAS.md\`. Números e "como funciona": \`ESTUDO.md\`.\n`;

// ---------- PARA_O_CLAUDE_CONVERSA.md ----------
let C = `# Treino da defesa do TCC: instruções para o Claude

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

## A apresentação: 15 slides, cerca de ${mmss(TOTAL)}
A apresentação usa só o passador (cada clique é a próxima coisa). O último slide é a conclusão e **fica na tela durante as perguntas**.

| # | Slide | Tempo | Palavras-gatilho na tela |
| --: | :-- | --: | :-- |
`;
FALAS.forEach((f) => { C += `| ${f.n} | ${f.titulo} | ${mmss(f.t)} | ${f.tela.join(" · ")} |\n`; });
C += `
## Fala de referência, slide por slide
O que está em **negrito** é a ideia que não pode faltar.

`;
FALAS.forEach((f) => {
  C += `### Slide ${f.n}. ${f.titulo} (${mmss(f.t)})\n\n`;
  f.fala.forEach((l) => { C += `- ${l}\n`; });
  C += `\nPonte: _${f.ponte}_\n\n`;
});
C += `## Números que eu preciso saber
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
`;
PERGUNTAS.forEach((p, k) => { C += `\n**${k + 1}. ${p.q}**\n\n${p.r}\n`; });
C += `
## Plano de estudo (13 a 18/11)
- **Sexta 13 e sábado 14:** slides 1 a 8, um por vez, até eu falar cada um sem olhar. Passar a fala a limpo no caderno.
- **Domingo 15:** slides 9 a 15 e as pontes. Rodada de números.
- **Segunda 16:** as 10 perguntas, duas rodadas.
- **Terça 17:** dois simulados completos cronometrados, em voz alta.
- **Quarta 18:** um simulado leve e as perguntas que eu errei. Dormir cedo.
`;

// ---------- roteiro para imprimir ----------
const esc = (x) => x.replace(/&/g, "&amp;").replace(/</g, "&lt;");
const md = (x) => esc(x).replace(/\*\*(.+?)\*\*/g, "<b>$1</b>").replace(/_(.+?)_/g, "<i>$1</i>");
let H = `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>Roteiro da defesa</title><style>
@page{size:A4;margin:14mm 14mm 14mm 14mm}
body{font:10.5pt/1.45 "Segoe UI",Arial,sans-serif;color:#1B1D18}
h1{font-size:17pt;margin:0 0 2mm} .meta{color:#555;margin-bottom:5mm}
.s{border:1px solid #D8D4C8;border-radius:3mm;padding:3.5mm 4.5mm;margin:0 0 3.5mm;break-inside:avoid}
.s h2{font-size:12pt;margin:0 0 1.5mm;display:flex;justify-content:space-between}
.s h2 span{font-weight:400;color:#777;font-size:10pt}
.tela{color:#0E6B4D;font-size:9.5pt;margin-bottom:1.5mm}
ul{margin:0;padding-left:5mm} li{margin:.6mm 0}
.ponte{margin-top:1.5mm;color:#666;font-size:9.5pt}
b{color:#000}
.q{break-inside:avoid;margin:0 0 3mm} .q b{display:block}
h3{font-size:13pt;margin:6mm 0 3mm;break-before:page}
</style></head><body>
<h1>Roteiro da defesa · Panela</h1>
<div class="meta">19/11/2026, 21:00 · Mini 2 AMF 3 · ${mmss(TOTAL)} planejados · cada clique é a próxima coisa · o último slide fica na tela nas perguntas</div>
`;
FALAS.forEach((f) => {
  H += `<div class="s"><h2>${f.n}. ${esc(f.titulo)} <span>${mmss(f.t)} · acumulado ${mmss(f.acum)}</span></h2>`;
  H += `<div class="tela">Na tela: ${esc(f.tela.join(" · "))}</div><ul>`;
  f.fala.forEach((l) => { H += `<li>${md(l)}</li>`; });
  H += `</ul><div class="ponte">→ ${md(f.ponte)}</div></div>`;
});
H += `<h3>As 10 perguntas mais prováveis</h3>`;
PERGUNTAS.forEach((p, k) => { H += `<div class="q"><b>${k + 1}. ${esc(p.q)}</b>${esc(p.r)}</div>`; });
H += `</body></html>`;

for (const [nome, txt] of [["ROTEIRO.md", L], ["PARA_O_CLAUDE_CONVERSA.md", C]]) {
  if (/\u2014/.test(txt)) throw new Error("travessão em " + nome);
}
fs.writeFileSync(R + "ROTEIRO.md", L);
fs.writeFileSync(R + "PARA_O_CLAUDE_CONVERSA.md", C);
fs.writeFileSync(D + "roteiro-print.html", H);
console.log("ok, total", mmss(TOTAL));
