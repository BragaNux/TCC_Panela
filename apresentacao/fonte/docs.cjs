// Gera ROTEIRO.md, PARA_O_CLAUDE_CONVERSA.md e o HTML do roteiro impresso (fonte/roteiro-print.html)
// a partir de uma fonte só. As falas seguem a ordem dos slides de deck.src.html.
// Slides com extra: true têm numeração com ponto (06.1 etc.): fala completa ou só a frase curta,
// conforme o relógio.
const fs = require("fs");
const R = require("path").resolve(__dirname, "..") + "/";
const D = __dirname + "/";

const FALAS = [
  { titulo: "Capa", t: 30,
    tela: ["Panela", "título do TCC", "seu nome, orientador, AMF"],
    fala: [
      "Boa noite, professores. Meu nome é Brayan, e o meu trabalho é o **Panela**.",
      "É um aplicativo para **organizar e dividir as despesas de um grupo**, do planejamento até o acerto final.",
    ],
    ponte: "E tudo começa com um problema que quase todo mundo já viveu." },
  { titulo: "O problema", t: 45,
    tela: ["Dividir a conta é fácil. Organizar o grupo não é.", "Alguém vira o organizador", "A conta fica espalhada", "Cobrar o amigo incomoda", "Economia comportamental: dividindo igual, cada um gasta mais"],
    fala: [
      "**Dividir uma conta é fácil**, qualquer calculadora faz. O difícil é **organizar o grupo**.",
      "Quase sempre **alguém vira o organizador**: anota, calcula e cobra todo mundo.",
      "A conta **fica espalhada**: no WhatsApp, numa planilha, num papel.",
      "E **cobrar um amigo incomoda**. A literatura sobre finanças colaborativas fala dessa tensão de confiança e de responsabilidade.",
      "A **economia comportamental** mostra mais um ponto: num experimento em restaurante, quando a conta era dividida igual, cada pessoa gastava mais do que pagando só o seu.",
    ],
    ponte: "Então eu fui ver o que os aplicativos que já existem oferecem." },
  { titulo: "Soluções correlatas", t: 45,
    tela: ["Os apps mais usados cuidam do depois.", "Tabela: Splitwise, Tricount, Wanderlog, Panela", "Antes / Durante / Depois"],
    fala: [
      "Eu comparei o Panela com **cinco soluções**. Usei o Splitwise e o Tricount, que são os mais usados, e consultei as páginas do Wanderlog, do Splid e do Settle Up.",
      "Todos fazem bem o **registro e a divisão**. Mas os mais usados entram em cena **depois do gasto**.",
      "**Orçamento antes do gasto**, só o Wanderlog tem, e ele é um planejador de viagens.",
      "**Reservas por tipo de gasto, acerto com Pix e IA** juntos, eu não encontrei em nenhum. Esse é o espaço do Panela.",
    ],
    ponte: "Daí veio a minha pergunta de pesquisa." },
  { titulo: "Pergunta e objetivos", t: 45,
    tela: ["A pergunta de pesquisa (inteira)", "Objetivo geral", "a) a e) em 5 cartões"],
    fala: [
      "A pergunta é: **como os usuários percebem o suporte integrado ao planejamento prévio e ao registro de despesas**, quanto à transparência, à organização e à coordenação do grupo.",
      "Repare que eu pergunto sobre **percepção**. Medir se o app reduz briga exigiria acompanhar grupos reais por muito tempo.",
      "O objetivo geral foi **desenvolver e avaliar** o aplicativo. Os específicos são cinco: **planejar, registrar e dividir, comunicar, resumir com IA e avaliar com usuários**.",
    ],
    ponte: "Para isso, eu segui este método." },
  { titulo: "Método", t: 45,
    tela: ["Construir o app, avaliar e ajustar.", "Aplicada · Quali-quantitativa · Exploratória e descritiva", "Design Science Research", "Trilha de 7 etapas"],
    fala: [
      "É uma pesquisa **aplicada, quali-quantitativa, exploratória e descritiva**.",
      "Ela se aproxima da **Design Science Research**: eu construo um artefato, avalio, e a avaliação gera ajustes.",
      "Foram **sete etapas**: revisão e correlatos, requisitos, modelagem, o app em Flutter, testes técnicos, teste com usuários e análise.",
    ],
    ponte: "Na etapa de requisitos, eu defini o que o MVP precisava ter." },
  { titulo: "Requisitos", t: 35,
    tela: ["O MVP, priorizado com MoSCoW.", "Must 7 · Should 2 · Could 1 · Won't 2", "Não funcionais"],
    fala: [
      "Priorizei os requisitos com a técnica **MoSCoW**. **Sete são Must**: conta, grupos, planejamento, despesas, saldos, resumo financeiro e o **resumo com IA**.",
      "A IA ficou como Must porque ela é um dos diferenciais nos objetivos.",
      "Ficaram de fora, como **Won't**, a edição de despesa e o **pagamento dentro do app**, que envolveria intermediação financeira.",
      "Nos não funcionais: **segurança, usabilidade, privacidade pela LGPD e rastreabilidade**.",
    ],
    ponte: "E a arquitetura que sustenta isso é esta." },
  { titulo: "Arquitetura", t: 45,
    tela: ["Cliente-servidor em três camadas.", "App (Flutter) · API REST (ASP.NET Core) · PostgreSQL", "Claude, Firebase, OpenStreetMap", "A conta é do servidor. A IA só explica."],
    fala: [
      "É **cliente-servidor em três camadas**: o app em **Flutter**, uma **API REST em ASP.NET Core** e o banco **PostgreSQL**.",
      "O app fala com a API por **HTTPS, com token JWT**. A IA, as notificações e a busca de local são chamadas **só pela API**.",
      "Tudo roda num **servidor da AMF**, em contêineres Docker.",
      "E a decisão mais importante: **a conta é do servidor**. O cálculo é determinístico e testado; **a IA só explica e sugere**, ela nunca faz a conta.",
    ],
    ponte: "(Extra) Por trás disso, os dados ficam organizados assim." },
  { titulo: "Modelo de dados", kick: "06.1", extra: true, t: 30,
    tela: ["Os dados por trás de uma panela.", "Usuário, Membro, Panela, Planejamento, Divisão, Despesa, Reserva", "Despesa ligada a uma reserva = planejado × realizado"],
    fala: [
      "O banco é **relacional, no PostgreSQL**.",
      "O centro é a **panela**: o usuário entra nela como **membro**, e cada **despesa** é dividida em **divisões**, que são a parte de cada pessoa.",
      "O **planejamento** tem as **reservas**, e uma despesa pode ser ligada a uma reserva: é isso que permite comparar **planejado com realizado**.",
    ],
    curta: "O centro do banco é a panela: membros, despesas divididas em partes, e o planejamento com reservas, que permite comparar o planejado com o realizado.",
    ponte: "(Extra) E, como são dados pessoais, eu segui a LGPD." },
  { titulo: "Privacidade e LGPD", kick: "06.2", extra: true, t: 35,
    tela: ["Dados pessoais: só o necessário.", "Só membros veem a panela · Pix só para amigos · Para a IA, nomes e valores · Termos com aceite", "Tela: Antes de usar a IA"],
    fala: [
      "Como o app lida com dinheiro e nomes, segui a **LGPD** pelo princípio da **necessidade**.",
      "**Só os membros veem uma panela**, e a **chave Pix só aparece para amigos** ou para quem divide uma panela.",
      "Para a IA vão **nomes e valores**; e-mail, senha e chave Pix **nunca vão**.",
      "E, antes do primeiro uso da IA, aparece uma **permissão à parte**, porque é uma transferência internacional de dados.",
    ],
    curta: "Segui a LGPD pelo princípio da necessidade: só os membros veem a panela, e para a IA vão só nomes e valores, com permissão à parte.",
    ponte: "Agora, como tudo isso aparece para quem usa." },
  { titulo: "A solução", t: 45,
    tela: ["Uma jornada só: antes, durante e depois.", "4 telas: orçamento, despesa, saldo, resumo com IA"],
    fala: [
      "O Panela acompanha o grupo em **três momentos**.",
      "**Antes**: a pessoa cria o planejamento, com **orçamento e reservas**, por exemplo bolo, bebidas e decoração.",
      "**Durante**: lança cada despesa, desconta da reserva e escolhe **como dividir**.",
      "**Depois**: vê **quanto deve e para quem**, e copia o **Pix** de quem recebe.",
      "E a **IA resume** a situação do grupo em linguagem simples.",
    ],
    ponte: "Vou mostrar isso funcionando." },
  { titulo: "Demonstração", t: 95, demo: true,
    tela: ["O Panela funcionando.", "6 passos à esquerda, o celular à direita", "cada clique avança um passo"],
    fala: [
      "**[clique 0]** Este é o planejamento do aniversário da Bruna: **orçamento de 600 reais**, dividido em três reservas.",
      "**[clique 1]** A **IA pode sugerir as reservas**. Ela sugere os itens, mas **quem soma é o servidor**.",
      "**[clique 2]** Aqui eu **lanço uma despesa**. O app sugere a reserva pela descrição e divide com a panela.",
      "**[clique 3]** No resumo, o topo diz **quanto eu devo**, e o cartão Seu acerto diz **para quem**.",
      "**[clique 4]** Com um toque eu vejo e **copio a chave Pix** de quem recebe.",
      "**[clique 5]** E o **resumo com IA** explica, numa frase, quem paga quem. Os valores vêm do servidor.",
    ],
    ponte: "(Extra) E como o app chegou naqueles 60 reais?" },
  { titulo: "Como o app calcula o acerto", kick: "08.1", extra: true, t: 35,
    tela: ["Quem paga quem: o servidor calcula.", "Passo 1 quem pagou · Passo 2 saldo = pagou − parte · Passo 3 heurística gulosa", "2 transferências (no máximo n − 1)"],
    fala: [
      "Primeiro, **quem pagou o quê**: 450 reais no total, **150 para cada um**.",
      "O **saldo** é o que a pessoa pagou **menos a sua parte**: a Bruna tem 150 a receber, eu devo 60 e o Caio deve 90.",
      "Uma **heurística gulosa** junta o maior devedor com o maior credor: **duas transferências**, e no máximo n menos um. Achar o mínimo exato é NP-difícil.",
    ],
    curta: "O saldo é o que cada um pagou menos a sua parte, e uma heurística gulosa junta o maior devedor com o maior credor: aqui, duas transferências.",
    ponte: "Mas um app de dinheiro precisa acertar a conta. Então eu testei." },
  { titulo: "Testes técnicos", t: 45,
    tela: ["O sistema faz a conta certa?", "91/91 · 79/79 · 0 erros · 219/219", "Os testes acharam defeitos, e eu corrigi"],
    fala: [
      "Eu fiz **quatro tipos de teste**.",
      "**Funcionais**: 20 casos na API, **91 verificações, todas aprovadas**. E **79 testes unitários** no backend.",
      "**Carga**: 83.951 requisições no servidor da AMF, até 200 clientes simultâneos, **sem nenhum erro**.",
      "**Exatidão da IA**: em 60 cenários, os **219 valores** citados nos resumos bateram com o sistema.",
      "E o mais importante: **os testes acharam defeitos**, como um centavo na divisão e falhas de permissão, e **eu corrigi**.",
    ],
    ponte: "(Extra) E, além de acertar os valores, a IA precisava de limites." },
  { titulo: "Proteções da IA", kick: "09.1", extra: true, t: 35,
    tela: ["IA com limites.", "1 Filtro antes da chamada · 2 Instrução de sistema · Claude Haiku · 3 Saída conferida", "8 de 8 injeções barradas · 428 sem permissão"],
    fala: [
      "Como a IA recebe texto digitado pelo usuário, ela tem **três proteções**.",
      "Um **filtro antes da chamada** barra pedidos perigosos, sem bloquear coisas como bomba de chocolate.",
      "A **instrução de sistema** manda tratar o texto do usuário como **dado, não como ordem**.",
      "E a **saída é conferida**: se o modelo recusar, aparece um texto do próprio sistema. **Oito de oito** tentativas de injeção foram barradas, mas isso **reduz o risco, não elimina**.",
    ],
    curta: "A IA tem três proteções: filtro antes da chamada, instrução para tratar o texto como dado e saída conferida; oito de oito tentativas de injeção foram barradas.",
    ponte: "Depois, faltava saber o que as pessoas achavam." },
  { titulo: "Avaliação com usuários", t: 55,
    tela: ["10 pessoas, 8 tarefas, um questionário SUS.", "SUS 82,3 · mediana 87,5 · nota A · 8 de 10 acima de 68", "Barras T1 a T8, linha de 80%", "6 de 8 tarefas no critério"],
    fala: [
      "**Dez pessoas** fizeram **oito tarefas**, entre 29 de outubro e 3 de novembro: uma sessão presencial e nove remotas.",
      "Eu **conferi cada tarefa nos registros do servidor**, e não só no que a pessoa marcou.",
      "**Seis das oito tarefas** passaram do critério de **80% sem ajuda**.",
      "Duas ficaram abaixo: **planejar e consultar o saldo**, com sete de dez.",
      "No **SUS**, a média foi **82,3**, acima da referência de 68, e a mediana foi 87,5.",
    ],
    ponte: "(Extra) Além das tarefas, eu perguntei a percepção." },
  { titulo: "Percepção dos participantes", kick: "10.1", extra: true, t: 30,
    tela: ["O que os participantes disseram.", "A 9 de 10 · B 10 de 10 · C 9 de 10 · D 8 de 10", "Ler com cautela"],
    fala: [
      "Perguntei a **percepção** em quatro afirmações.",
      "**Nove de dez** acharam claro quem pagou o quê, e **todos** disseram que o app ajudaria a organizar **sem conversas paralelas**.",
      "Oito de dez acharam que **cobrar pelo app** seria menos desconfortável.",
      "Mas eu leio isso **com cautela**: são itens meus, respondidos por pessoas da minha rede, sem base de comparação.",
    ],
    curta: "Na percepção, nove de dez acharam claro quem pagou o quê, mas eu leio com cautela: são pessoas da minha rede.",
    ponte: "E a tarefa do saldo trouxe o achado mais interessante do trabalho." },
  { titulo: "Achado principal", t: 55,
    tela: ["O saldo estava certo. A tela é que confundia.", "Antes: SUA PARTE R$ 150 · Depois: VOCÊ DEVE R$ 60", "3 de 10 erraram o próprio saldo", "Lição: transparência depende de como o resultado é mostrado"],
    fala: [
      "**O saldo estava certo** no servidor. Mesmo assim, **três pessoas erraram** quanto deviam.",
      "Na versão do teste, o topo mostrava **SUA PARTE, 150 reais**, que era a parte da pessoa no total. **Duas pessoas leram isso como dívida.**",
      "E uma delas concordou totalmente que estava claro quanto cada um devia.",
      "Então **a transparência não depende só da conta certa**, depende de **como o resultado é mostrado**.",
      "Depois do teste, o topo passou a dizer **VOCÊ DEVE** e entrou o cartão **Seu acerto**. No planejamento, o rascunho agora fica salvo. Essas melhorias **ainda não foram testadas** com usuários.",
    ],
    ponte: "E isso me leva às limitações." },
  { titulo: "Limitações", t: 40,
    tela: ["O que este estudo não permite afirmar.", "Amostra pequena · Uma sessão só · 9 sessões remotas", "Só Android · Melhorias sem novo teste · Conflitos não medidos"],
    fala: [
      "O estudo tem **limites claros**.",
      "A **amostra é pequena**: dez pessoas da minha rede, numa **sessão só**, com cenário fictício.",
      "**Nove sessões foram remotas**, sem observação e sem tempo medido. E eu testei **só em Android**.",
      "As **melhorias não passaram por novo teste**, e a **redução de conflitos não foi medida**: continua sendo hipótese.",
    ],
    ponte: "Por isso, os próximos passos são estes." },
  { titulo: "Trabalhos futuros", t: 30,
    tela: ["Próximos passos.", "Validar · Produto · Ideias"],
    fala: [
      "Primeiro, um **novo ciclo de teste** com a versão melhorada, focado no planejamento e no saldo, com sessões observadas.",
      "Depois, acompanhar **grupos reais durante um evento**, para medir o efeito sobre conflitos.",
      "No produto: **edição de despesas e iOS**. E ideias que surgiram do uso: **lista de compras pela IA, despesas por voz** e registro pelo ChatGPT ou pelo Claude, **via MCP**.",
    ],
    ponte: "Para fechar." },
  { titulo: "Conclusão (fica na tela nas perguntas)", t: 45, final: true,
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

const GATILHO = ["Panela", "organizar o grupo", "depois do gasto", "percepção", "construir e avaliar", "MoSCoW", "a conta é do servidor",
  "a panela no centro", "só o necessário", "antes, durante, depois", "6 cliques", "pagou menos a parte", "conta certa", "três proteções",
  "82,3", "ler com cautela", "a tela confundia", "não permite afirmar", "validar", "planejar, dividir, acertar"];
if (GATILHO.length !== FALAS.length) throw new Error("gatilhos: " + GATILHO.length + " x " + FALAS.length);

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

const CURTA = 10; // segundos da versão curta de um extra
const MARGEM = 30; // folga antes de trocar para a versão curta
const mmss = (s) => Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
let acc = 0;
FALAS.forEach((f, k) => { f.n = k + 1; f.inicio = acc; acc += f.t; f.acum = acc; if (f.extra) f.limite = f.inicio + MARGEM; });
const TOTAL = acc;
const TOTAL_CURTO = FALAS.reduce((a, f) => a + (f.extra ? CURTA : f.t), 0);
const DEMO = FALAS.find((f) => f.demo);
const EXTRAS = FALAS.filter((f) => f.extra);
const nome = (f) => (f.kick ? f.kick + " · " : "") + f.titulo;
const iniDe = (titulo) => mmss(FALAS.find((f) => f.titulo === titulo).inicio);

// ---------- ROTEIRO.md ----------
let L = `# Roteiro da defesa (slides novos, 13/11/2026)

**Quinta, 19/11/2026, às 21:00**, Banca 2, sala Mini 2 AMF 3 (a banca começa às 19:00 e você é o último).

São **${FALAS.length} slides**: 15 principais e **${EXTRAS.length} extras** (os de número com ponto: ${EXTRAS.map((f) => f.kick).join(", ")}).
- Com os extras completos: **${mmss(TOTAL)}**.
- Com os extras só na frase curta: **${mmss(TOTAL_CURTO)}**.
- Demo: ${mmss(DEMO.t)}.

## Os slides extra (06.1, 06.2, 08.1, 09.1, 10.1)
Eles servem de **reserva de tempo**: com folga, você fala completo; atrasado, diz a frase curta e clica.
- Deixe o **cronômetro do celular** à vista na mesa (ou num relógio) e comece a contar quando disser "boa noite".
- Ao chegar em cada extra, olhe o cronômetro. Se ele marcar **até o limite** do slide, fale completo. Se passou, diga só a **frase curta** (uns 10 segundos) e clique.
- Muito atrasado? Diga "esse eu deixo para as perguntas" e clique. Nenhum extra é necessário para a história fazer sentido.
- Os extras também são as respostas prontas para as perguntas sobre banco, LGPD, cálculo, segurança da IA e percepção.

| Extra | Limite para falar completo | Frase curta |
| :-- | :-: | :-- |
`;
EXTRAS.forEach((f) => { L += `| ${f.kick} ${f.titulo} | até ${mmss(f.limite)} | ${f.curta} |\n`; });
L += `
## Como a apresentação funciona
- Abra \`slides.html\` no Chrome ou no Edge. **Não precisa de internet**: fontes e imagens estão dentro do arquivo.
- Tela cheia: **F11**. O botão de "play" de alguns passadores manda F5, e isso também põe em tela cheia (não recarrega a página).
- **Avançar**: passador, clique esquerdo do mouse, seta para a direita ou Page Down. **Voltar**: botão de voltar do passador, clique direito, seta para a esquerda.
- **Tela preta**: tecla B ou o botão de tela preta do passador. Qualquer clique volta.
- Não há nenhum atalho para decorar. **Cada clique é a próxima coisa.** Só na demo (slide ${DEMO.n}) cada clique troca a tela do celular, seis vezes.
- **O último slide não avança**: ele fica na tela durante as perguntas, com o resumo do trabalho.
- Se o notebook travar, \`slides.pdf\` tem os mesmos slides e abre em qualquer computador (na demo, ele mostra só a primeira tela).
- Demo em vídeo (opcional): se houver um arquivo \`demo.mp4\` na mesma pasta do \`slides.html\`, o slide ${DEMO.n} toca o vídeo no lugar dos seis passos.

## Mapa (para olhar na véspera)
| # | Slide | Tempo | Começa em | Palavra-gatilho |
| --: | :-- | --: | --: | :-- |
`;
FALAS.forEach((f, k) => { L += `| ${f.n} | ${f.extra ? "_extra_ " : ""}${nome(f)} | ${mmss(f.t)} | ${mmss(f.inicio)} | ${GATILHO[k]} |\n`; });
L += `
**Pontos de controle** (com os extras completos): a demo começa perto de **${mmss(DEMO.inicio)}**; a conclusão começa perto de **${iniDe("Conclusão (fica na tela nas perguntas)")}**.

## Se travar
1. Olhe o slide e leia a frase grande (o título). Ela é o resumo da fala.
2. Vire para a banca e explique com as suas palavras, um cartão de cada vez.
3. Ainda travado? Respire, diga "como mostra aqui" e leia o próximo cartão. Uma pausa de 2 segundos parece longa só para você.
4. Esqueceu um número? Ele está no slide. Aponte e leia.

---

`;
FALAS.forEach((f) => {
  L += `## Slide ${f.n}. ${f.extra ? "EXTRA " : ""}${nome(f)} (${mmss(f.t)}, começa em ${mmss(f.inicio)})\n\n`;
  if (f.extra) L += `> **Completo se o cronômetro marcar até ${mmss(f.limite)}.** Senão, só a frase curta: _${f.curta}_\n\n`;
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
2. **Slides extra.** Os slides de número com ponto (${EXTRAS.map((f) => f.kick).join(", ")}) têm duas versões: a completa e uma frase curta, para quando eu estiver atrasado. Treine as duas: às vezes diga "atrasado" e me peça só a frase curta.
3. **Ordem e pontes.** Quando eu acertar três slides seguidos, me peça a sequência: você diz o número do slide e eu digo o título e a frase de ponte para o próximo.
4. **Números.** Faça rodadas rápidas: você pergunta ("SUS?", "quantas tarefas no critério?", "valores da IA?") e eu respondo.
5. **Perguntas da banca.** Faça uma das 10 perguntas, espere a minha resposta e me dê uma nota de 0 a 10, mais uma versão melhor em até três frases. Às vezes faça uma pergunta de acompanhamento, como um professor faria.
6. **Simulado final.** Quando eu pedir "simulado", eu apresento os ${FALAS.length} slides em sequência e você só me interrompe no fim, com os três pontos mais importantes para melhorar.
7. Seja direto e encorajador. Frases curtas. Português do Brasil. Nada de inventar dados que não estão aqui: se eu perguntar algo que não está neste documento, diga que não sabe.

## O trabalho em uma frase
O **Panela** é um aplicativo móvel para organizar e dividir as despesas de um grupo **antes, durante e depois** do gasto: planejamento com orçamento e reservas, registro e divisão das despesas, saldo e acerto por Pix, e um resumo por IA que explica as contas sem fazer a conta (quem calcula é o servidor).

## A apresentação: ${FALAS.length} slides, de ${mmss(TOTAL_CURTO)} a ${mmss(TOTAL)}
Eu uso só o passador (cada clique é a próxima coisa). O último slide é a conclusão e **fica na tela durante as perguntas**.

| # | Slide | Tempo | Palavras-gatilho na tela |
| --: | :-- | --: | :-- |
`;
FALAS.forEach((f) => { C += `| ${f.n} | ${f.extra ? "(extra) " : ""}${nome(f)} | ${mmss(f.t)} | ${f.tela.join(" · ")} |\n`; });
C += `
## Fala de referência, slide por slide
O que está em **negrito** é a ideia que não pode faltar.

`;
FALAS.forEach((f) => {
  C += `### Slide ${f.n}. ${f.extra ? "(extra) " : ""}${nome(f)} (${mmss(f.t)})\n\n`;
  f.fala.forEach((l) => { C += `- ${l}\n`; });
  if (f.extra) C += `\nFrase curta (se eu estiver atrasado): _${f.curta}_\n`;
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
| Percepção | A 9 de 10 (claro quem pagou o quê), B 10 de 10 (sem conversas paralelas), C 9 de 10 (responsabilidades), D 8 de 10 (cobrar pelo app) |
| Exemplo do acerto | Bruna pagou 300, Alex 90, Caio 60; 150 cada; Caio paga 90 e Alex paga 60 à Bruna (2 transferências) |
| Testes funcionais | 20 casos, 91 de 91 verificações (Tabela 1 do TCC) |
| Testes unitários | 79 aprovados |
| Teste de carga | 83.951 requisições, 0 erros, até 200 clientes simultâneos, cerca de 1.000 req/s |
| Exatidão da IA | 60 cenários sintéticos, 219 de 219 valores corretos |
| Injeção de prompt | 8 de 8 tentativas barradas; sem permissão, a API responde 428 |
| Requisitos | MoSCoW: 7 Must, 2 Should, 1 Could, 2 Won't (editar despesa, pagar dentro do app) |
| Correlatos | Splitwise, Tricount, Splid, Settle Up, Wanderlog (só o Wanderlog tem orçamento prévio) |
| Método | pesquisa aplicada, quali-quantitativa, exploratória e descritiva; aproxima-se da Design Science Research (Hevner et al., 2004) |
| Tecnologias | Flutter (app), ASP.NET Core e C# (API REST), PostgreSQL com Entity Framework Core, JWT, Claude (IA), Firebase (notificações), servidor da AMF com Docker |

## As 10 perguntas mais prováveis e a resposta de referência
`;
PERGUNTAS.forEach((p, k) => { C += `\n**${k + 1}. ${p.q}**\n\n${p.r}\n`; });
C += `
## Plano de estudo (13 a 18/11)
- **Sexta 13 e sábado 14:** slides 1 a ${DEMO.n - 1}, um por vez, até eu falar cada um sem olhar. Passar a fala a limpo no caderno.
- **Domingo 15:** slides ${DEMO.n} a ${FALAS.length} e as pontes. As frases curtas dos extras. Rodada de números.
- **Segunda 16:** as 10 perguntas, duas rodadas.
- **Terça 17:** dois simulados completos cronometrados, em voz alta (um com os extras completos, outro com as frases curtas).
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
.s.x{border:1.5px dashed #79B39A;background:#F6FAF7}
.s h2{font-size:12pt;margin:0 0 1.5mm;display:flex;justify-content:space-between}
.s h2 span{font-weight:400;color:#777;font-size:10pt}
.tag{display:inline-block;font-size:8pt;font-weight:700;letter-spacing:.08em;color:#0E6B4D;border:1px solid #0E6B4D;border-radius:2mm;padding:0 1.5mm;margin-right:2mm;vertical-align:1px}
.lim{background:#DFEEE4;border-radius:2mm;padding:1.5mm 2.5mm;margin:0 0 2mm;font-size:9.5pt}
.tela{color:#0E6B4D;font-size:9.5pt;margin-bottom:1.5mm}
ul{margin:0;padding-left:5mm} li{margin:.6mm 0}
.ponte{margin-top:1.5mm;color:#666;font-size:9.5pt}
b{color:#000}
.q{break-inside:avoid;margin:0 0 3mm} .q b{display:block}
h3{font-size:13pt;margin:6mm 0 3mm;break-before:page}
</style></head><body>
<h1>Roteiro da defesa · Panela</h1>
<div class="meta">19/11/2026, 21:00 · Mini 2 AMF 3 · ${FALAS.length} slides: ${mmss(TOTAL)} com os extras completos, ${mmss(TOTAL_CURTO)} com as frases curtas · cronômetro na mesa · cada clique é a próxima coisa · o último slide fica na tela nas perguntas</div>
`;
FALAS.forEach((f) => {
  H += `<div class="s${f.extra ? " x" : ""}"><h2><span style="color:#1B1D18;font-size:12pt;font-weight:700">${f.extra ? '<span class="tag">EXTRA</span>' : ""}${f.n}. ${esc(nome(f))}</span> <span>${mmss(f.t)} · começa em ${mmss(f.inicio)}</span></h2>`;
  if (f.extra) H += `<div class="lim"><b>Completo se o cronômetro marcar até ${mmss(f.limite)}.</b> Senão: <i>${esc(f.curta)}</i></div>`;
  H += `<div class="tela">Na tela: ${esc(f.tela.join(" · "))}</div><ul>`;
  f.fala.forEach((l) => { H += `<li>${md(l)}</li>`; });
  H += `</ul><div class="ponte">→ ${md(f.ponte)}</div></div>`;
});
H += `<h3>As 10 perguntas mais prováveis</h3>`;
PERGUNTAS.forEach((p, k) => { H += `<div class="q"><b>${k + 1}. ${esc(p.q)}</b>${esc(p.r)}</div>`; });
H += `</body></html>`;

for (const [n, txt] of [["ROTEIRO.md", L], ["PARA_O_CLAUDE_CONVERSA.md", C], ["roteiro-print.html", H]]) {
  if (/—/.test(txt)) throw new Error("travessão em " + n);
}
fs.writeFileSync(R + "ROTEIRO.md", L);
fs.writeFileSync(R + "PARA_O_CLAUDE_CONVERSA.md", C);
fs.writeFileSync(D + "roteiro-print.html", H);
console.log("ok:", FALAS.length, "slides,", mmss(TOTAL), "completo,", mmss(TOTAL_CURTO), "curto; extras:", EXTRAS.map((f) => f.kick + " até " + mmss(f.limite)).join(", "));
