// Fonte única das falas, dos tempos e das perguntas da defesa.
// Lido por docs.cjs (roteiro, cola e documentos), por build.cjs (cronômetro dos slides)
// e por treino.cjs (treinador de memória).
// A ordem de FALAS é a ordem dos <section class="slide"> de deck.src.html.
//
// Campos de cada slide:
//   titulo, t (segundos planejados), tela (o que aparece), fala (frases; **negrito** = ideia que não pode faltar),
//   cola (as batidas da fala, em poucas palavras, na ordem), pc (ponte curta), ponte (frase de passagem),
//   extra + kick + curta (slides de número com ponto: fala completa ou só a frase curta).

const FALAS = [
  { titulo: "Capa", t: 25,
    tela: ["Panela", "título do TCC", "seu nome, orientador, AMF"],
    cola: ["boa noite", "Brayan, o Panela", "organizar e dividir as despesas do grupo"],
    fala: [
      "Boa noite, professores. Meu nome é Brayan, e o meu trabalho é o **Panela**.",
      "É um aplicativo para **organizar e dividir as despesas de um grupo**, do planejamento até o acerto final.",
    ],
    pc: "um problema que todo mundo já viveu",
    ponte: "E tudo começa com um problema que quase todo mundo já viveu." },
  { titulo: "O problema", t: 45,
    tela: ["Dividir a conta é fácil. Organizar o grupo não é.", "Alguém vira o organizador", "A conta fica espalhada", "Cobrar o amigo incomoda", "Economia comportamental: dividindo igual, cada um gasta mais"],
    cola: ["dividir é fácil, organizar não", "alguém vira o organizador", "conta espalhada", "cobrar incomoda", "dividindo igual, gasta mais (restaurante)"],
    fala: [
      "**Dividir uma conta é fácil**, qualquer calculadora faz. O difícil é **organizar o grupo**.",
      "Quase sempre **alguém vira o organizador**: anota, calcula e cobra todo mundo.",
      "A conta **fica espalhada**: no WhatsApp, numa planilha, num papel.",
      "E **cobrar um amigo incomoda**. A literatura sobre finanças colaborativas fala dessa tensão de confiança e de responsabilidade.",
      "A **economia comportamental** mostra mais um ponto: num experimento em restaurante, quando a conta era dividida igual, cada pessoa gastava mais do que pagando só o seu.",
    ],
    pc: "o que os apps já oferecem?",
    ponte: "Então eu fui ver o que os aplicativos que já existem oferecem." },
  { titulo: "Soluções correlatas", t: 45,
    tela: ["Os apps mais usados cuidam do depois.", "Tabela: Splitwise, Tricount, Wanderlog, Panela", "Antes / Durante / Depois"],
    cola: ["5 soluções comparadas", "todos: registro e divisão", "os mais usados: depois do gasto", "orçamento antes: só o Wanderlog", "reservas + Pix + IA: nenhum"],
    fala: [
      "Eu comparei o Panela com **cinco soluções**. Usei o Splitwise e o Tricount, que são os mais usados, e consultei as páginas do Wanderlog, do Splid e do Settle Up.",
      "Todos fazem bem o **registro e a divisão**. Mas os mais usados entram em cena **depois do gasto**.",
      "**Orçamento antes do gasto**, só o Wanderlog tem, e ele é um planejador de viagens.",
      "**Reservas por tipo de gasto, acerto com Pix e IA** juntos, eu não encontrei em nenhum. Esse é o espaço do Panela.",
    ],
    pc: "daí veio a pergunta",
    ponte: "Daí veio a minha pergunta de pesquisa." },
  { titulo: "Pergunta e objetivos", t: 40,
    tela: ["A pergunta de pesquisa (inteira)", "Objetivo geral", "a) a e) em 5 cartões"],
    cola: ["como os usuários percebem...", "percepção, não conflito", "geral: desenvolver e avaliar", "5 específicos: planejar, registrar, comunicar, IA, avaliar"],
    fala: [
      "A pergunta é: **como os usuários percebem o suporte integrado ao planejamento prévio e ao registro de despesas**, quanto à transparência, à organização e à coordenação do grupo.",
      "Repare que eu pergunto sobre **percepção**. Medir se o app reduz briga exigiria acompanhar grupos reais por muito tempo.",
      "O objetivo geral foi **desenvolver e avaliar** o aplicativo. Os específicos são cinco: **planejar, registrar e dividir, comunicar, resumir com IA e avaliar com usuários**.",
    ],
    pc: "o método",
    ponte: "Para isso, eu segui este método." },
  { titulo: "Método", t: 30,
    tela: ["Construir o app, avaliar e ajustar.", "Aplicada · Quali-quantitativa · Exploratória e descritiva", "Design Science Research", "Trilha de 7 etapas"],
    cola: ["aplicada, quali-quanti, exploratória e descritiva", "próxima da Design Science Research", "7 etapas"],
    fala: [
      "É uma pesquisa **aplicada, quali-quantitativa, exploratória e descritiva**.",
      "Ela se aproxima da **Design Science Research**, de Hevner: eu construo um artefato, avalio, e a avaliação gera ajustes.",
      "Foram **sete etapas**: revisão e correlatos, requisitos, modelagem, o app em Flutter, testes técnicos, teste com usuários e análise.",
    ],
    pc: "os requisitos do MVP",
    ponte: "Na etapa de requisitos, eu defini o que o MVP precisava ter." },
  { titulo: "Requisitos", t: 35,
    tela: ["O MVP, priorizado com MoSCoW.", "Must 7 · Should 2 · Could 1 · Won't 2", "Não funcionais"],
    cola: ["MoSCoW", "7 Must, com a IA", "Won't: editar despesa e pagar no app", "não funcionais: segurança, usabilidade, LGPD, rastreabilidade"],
    fala: [
      "Priorizei os requisitos com a técnica **MoSCoW**. **Sete são Must**: conta, grupos, planejamento, despesas, saldos, resumo financeiro e o **resumo com IA**.",
      "A IA ficou como Must porque ela é um dos diferenciais nos objetivos.",
      "Ficaram de fora, como **Won't**, a edição de despesa e o **pagamento dentro do app**, que envolveria intermediação financeira.",
      "Nos não funcionais: **segurança, usabilidade, privacidade pela LGPD e rastreabilidade**.",
    ],
    pc: "a arquitetura",
    ponte: "E a arquitetura que sustenta isso é esta." },
  { titulo: "Arquitetura", t: 45,
    tela: ["Cliente-servidor em três camadas.", "App (Flutter) · API REST (ASP.NET Core) · PostgreSQL", "Claude, Firebase, OpenStreetMap", "A conta é do servidor. A IA só explica."],
    cola: ["3 camadas: Flutter, ASP.NET Core, PostgreSQL", "HTTPS + JWT; serviços só pela API", "servidor da AMF, Docker", "a conta é do servidor, a IA só explica"],
    fala: [
      "É **cliente-servidor em três camadas**: o app em **Flutter**, uma **API REST em ASP.NET Core** e o banco **PostgreSQL**.",
      "O app fala com a API por **HTTPS, com token JWT**. A IA, as notificações e a busca de local são chamadas **só pela API**.",
      "Tudo roda num **servidor da AMF**, em contêineres Docker.",
      "E a decisão mais importante: **a conta é do servidor**. O cálculo é determinístico e testado; **a IA só explica e sugere**, ela nunca faz a conta.",
    ],
    pc: "os dados por trás",
    ponte: "(Extra) Por trás disso, os dados ficam organizados assim." },
  { titulo: "Modelo de dados", kick: "06.1", extra: true, t: 30,
    tela: ["Os dados por trás de uma panela.", "Usuário, Membro, Panela, Planejamento, Divisão, Despesa, Reserva", "Despesa ligada a uma reserva = planejado × realizado"],
    cola: ["relacional, PostgreSQL", "panela no centro: membro, despesa, divisão", "planejamento com reservas", "despesa ligada à reserva: planejado × realizado"],
    fala: [
      "O banco é **relacional, no PostgreSQL**.",
      "O centro é a **panela**: o usuário entra nela como **membro**, e cada **despesa** é dividida em **divisões**, que são a parte de cada pessoa.",
      "O **planejamento** tem as **reservas**, e uma despesa pode ser ligada a uma reserva: é isso que permite comparar **planejado com realizado**.",
    ],
    curta: "O centro do banco é a panela: membros, despesas divididas em partes, e o planejamento com reservas, que permite comparar o planejado com o realizado.",
    pc: "dados pessoais: LGPD",
    ponte: "(Extra) E, como são dados pessoais, eu segui a LGPD." },
  { titulo: "Privacidade e LGPD", kick: "06.2", extra: true, t: 35,
    tela: ["Dados pessoais: só o necessário.", "Só membros veem a panela · Pix só para amigos · Para a IA, nomes e valores · Termos com aceite", "Tela: Antes de usar a IA"],
    cola: ["LGPD: necessidade", "só membros veem a panela", "Pix só para amigos", "para a IA: nomes e valores", "permissão à parte"],
    fala: [
      "Como o app lida com dinheiro e nomes, segui a **LGPD** pelo princípio da **necessidade**.",
      "**Só os membros veem uma panela**, e a **chave Pix só aparece para amigos** ou para quem divide uma panela.",
      "Para a IA vão **nomes e valores**; e-mail, senha e chave Pix **nunca vão**.",
      "E, antes do primeiro uso da IA, aparece uma **permissão à parte**, porque é uma transferência internacional de dados.",
    ],
    curta: "Segui a LGPD pelo princípio da necessidade: só os membros veem a panela, e para a IA vão só nomes e valores, com permissão à parte.",
    pc: "como aparece para quem usa",
    ponte: "Agora, como tudo isso aparece para quem usa." },
  { titulo: "A solução", t: 35,
    tela: ["Uma jornada só: antes, durante e depois.", "4 telas: orçamento, despesa, saldo, resumo com IA"],
    cola: ["3 momentos", "antes: orçamento e reservas", "durante: lançar e dividir", "depois: quanto devo e o Pix", "a IA resume"],
    fala: [
      "O Panela acompanha o grupo em **três momentos**.",
      "**Antes**: a pessoa cria o planejamento, com **orçamento e reservas**, por exemplo bolo, bebidas e decoração.",
      "**Durante**: lança cada despesa, desconta da reserva e escolhe **como dividir**.",
      "**Depois**: vê **quanto deve e para quem**, e copia o **Pix** de quem recebe.",
      "E a **IA resume** a situação do grupo em linguagem simples.",
    ],
    pc: "vou mostrar funcionando",
    ponte: "Vou mostrar isso funcionando." },
  { titulo: "Demonstração", t: 80, demo: true,
    tela: ["O Panela funcionando.", "6 passos à esquerda, o celular à direita", "cada clique avança um passo"],
    cola: ["1 planejamento: R$ 600, 3 reservas", "2 a IA sugere, o servidor soma", "3 lançar uma despesa", "4 você deve R$ 60, e para quem", "5 copiar o Pix", "6 resumo com IA"],
    fala: [
      "**[clique 0]** Este é o planejamento do aniversário da Bruna: **orçamento de 600 reais**, dividido em três reservas.",
      "**[clique 1]** A **IA pode sugerir as reservas**. Ela sugere os itens, mas **quem soma é o servidor**.",
      "**[clique 2]** Aqui eu **lanço uma despesa**. O app sugere a reserva pela descrição e divide com a panela.",
      "**[clique 3]** No resumo, o topo diz **quanto eu devo**, e o cartão Seu acerto diz **para quem**.",
      "**[clique 4]** Com um toque eu vejo e **copio a chave Pix** de quem recebe.",
      "**[clique 5]** E o **resumo com IA** explica, numa frase, quem paga quem. Os valores vêm do servidor.",
    ],
    pc: "como chegou nos 60 reais?",
    ponte: "(Extra) E como o app chegou naqueles 60 reais?" },
  { titulo: "Como o app calcula o acerto", kick: "08.1", extra: true, t: 35,
    tela: ["Quem paga quem: o servidor calcula.", "Passo 1 quem pagou · Passo 2 saldo = pagou − parte · Passo 3 heurística gulosa", "2 transferências (no máximo n − 1)"],
    cola: ["450 no total, 150 cada", "saldo = pagou − parte", "Bruna +150, eu −60, Caio −90", "gulosa: 2 transferências, no máximo n − 1", "mínimo exato: NP-difícil"],
    fala: [
      "Primeiro, **quem pagou o quê**: 450 reais no total, **150 para cada um**.",
      "O **saldo** é o que a pessoa pagou **menos a sua parte**: a Bruna tem 150 a receber, eu devo 60 e o Caio deve 90.",
      "Uma **heurística gulosa** junta o maior devedor com o maior credor: **duas transferências**, e no máximo n menos um. Achar o mínimo exato é NP-difícil.",
    ],
    curta: "O saldo é o que cada um pagou menos a sua parte, e uma heurística gulosa junta o maior devedor com o maior credor: aqui, duas transferências.",
    pc: "precisa acertar a conta: eu testei",
    ponte: "Mas um app de dinheiro precisa acertar a conta. Então eu testei." },
  { titulo: "Testes técnicos", t: 40,
    tela: ["O sistema faz a conta certa?", "91/91 · 79/79 · 0 erros · 219/219", "Os testes acharam defeitos, e eu corrigi"],
    cola: ["4 tipos de teste", "funcionais: 20 casos, 91/91", "unitários: 79", "carga: 83.951, 0 erros", "IA: 60 cenários, 219/219", "acharam defeitos, eu corrigi"],
    fala: [
      "Eu fiz **quatro tipos de teste**.",
      "**Funcionais**: 20 casos na API, **91 verificações, todas aprovadas**. E **79 testes unitários** no backend.",
      "**Carga**: 83.951 requisições no servidor da AMF, até 200 clientes simultâneos, **sem nenhum erro**.",
      "**Exatidão da IA**: em 60 cenários, os **219 valores** citados nos resumos bateram com o sistema.",
      "E o mais importante: **os testes acharam defeitos**, como um centavo na divisão e falhas de permissão, e **eu corrigi**.",
    ],
    pc: "a IA precisava de limites",
    ponte: "(Extra) E, além de acertar os valores, a IA precisava de limites." },
  { titulo: "Proteções da IA", kick: "09.1", extra: true, t: 35,
    tela: ["IA com limites.", "1 Filtro antes da chamada · 2 Instrução de sistema · Claude Haiku · 3 Saída conferida", "8 de 8 injeções barradas · 428 sem permissão"],
    cola: ["3 proteções", "filtro antes da chamada", "instrução: dado, não ordem", "saída conferida", "8 de 8; reduz, não elimina"],
    fala: [
      "Como a IA recebe texto digitado pelo usuário, ela tem **três proteções**.",
      "Um **filtro antes da chamada** barra pedidos perigosos, sem bloquear coisas como bomba de chocolate.",
      "A **instrução de sistema** manda tratar o texto do usuário como **dado, não como ordem**.",
      "E a **saída é conferida**: se o modelo recusar, aparece um texto do próprio sistema. **Oito de oito** tentativas de injeção foram barradas, mas isso **reduz o risco, não elimina**.",
    ],
    curta: "A IA tem três proteções: filtro antes da chamada, instrução para tratar o texto como dado e saída conferida; oito de oito tentativas de injeção foram barradas.",
    pc: "o que as pessoas acharam",
    ponte: "Depois, faltava saber o que as pessoas achavam." },
  { titulo: "Avaliação com usuários", t: 45,
    tela: ["10 pessoas, 8 tarefas, um questionário SUS.", "SUS 82,3 · mediana 87,5 · nota A · 8 de 10 acima de 68", "Barras T1 a T8, linha de 80%", "6 de 8 tarefas no critério"],
    cola: ["10 pessoas, 8 tarefas (29/10 a 03/11)", "conferi nos registros do servidor", "6 de 8 no critério de 80%", "abaixo: planejar e saldo (7 de 10)", "SUS 82,3 (referência 68; mediana 87,5)"],
    fala: [
      "**Dez pessoas** fizeram **oito tarefas**, entre 29 de outubro e 3 de novembro: uma sessão presencial e nove remotas.",
      "Eu **conferi cada tarefa nos registros do servidor**, e não só no que a pessoa marcou.",
      "**Seis das oito tarefas** passaram do critério de **80% sem ajuda**.",
      "Duas ficaram abaixo: **planejar e consultar o saldo**, com sete de dez.",
      "No **SUS**, a média foi **82,3**, acima da referência de 68, e a mediana foi 87,5.",
    ],
    pc: "também perguntei a percepção",
    ponte: "(Extra) Além das tarefas, eu perguntei a percepção." },
  { titulo: "Percepção dos participantes", kick: "10.1", extra: true, t: 30,
    tela: ["O que os participantes disseram.", "A 9 de 10 · B 10 de 10 · C 9 de 10 · D 8 de 10", "Ler com cautela"],
    cola: ["4 afirmações", "9 de 10: claro quem pagou o quê", "10 de 10: sem conversas paralelas", "8 de 10: cobrar pelo app", "ler com cautela"],
    fala: [
      "Perguntei a **percepção** em quatro afirmações.",
      "**Nove de dez** acharam claro quem pagou o quê, e **todos** disseram que o app ajudaria a organizar **sem conversas paralelas**.",
      "Oito de dez acharam que **cobrar pelo app** seria menos desconfortável.",
      "Mas eu leio isso **com cautela**: são itens meus, respondidos por pessoas da minha rede, sem base de comparação.",
    ],
    curta: "Na percepção, nove de dez acharam claro quem pagou o quê, mas eu leio com cautela: são pessoas da minha rede.",
    pc: "o achado do saldo",
    ponte: "E a tarefa do saldo trouxe o achado mais interessante do trabalho." },
  { titulo: "Achado principal", t: 55,
    tela: ["O saldo estava certo. A tela é que confundia.", "Antes: SUA PARTE R$ 150 · Depois: VOCÊ DEVE R$ 60", "3 de 10 erraram o próprio saldo", "Lição: transparência depende de como o resultado é mostrado"],
    cola: ["saldo certo, 3 erraram", "SUA PARTE R$ 150 lida como dívida (2 pessoas)", "transparência: como é mostrado", "agora: VOCÊ DEVE + Seu acerto", "melhorias ainda não testadas"],
    fala: [
      "**O saldo estava certo** no servidor. Mesmo assim, **três pessoas erraram** quanto deviam.",
      "Na versão do teste, o topo mostrava **SUA PARTE, 150 reais**, que era a parte da pessoa no total. **Duas pessoas leram isso como dívida.**",
      "E uma delas concordou totalmente que estava claro quanto cada um devia.",
      "Então **a transparência não depende só da conta certa**, depende de **como o resultado é mostrado**.",
      "Depois do teste, o topo passou a dizer **VOCÊ DEVE** e entrou o cartão **Seu acerto**. No planejamento, o rascunho agora fica salvo. Essas melhorias **ainda não foram testadas** com usuários.",
    ],
    pc: "isso leva às limitações",
    ponte: "E isso me leva às limitações." },
  { titulo: "Limitações", t: 30,
    tela: ["O estudo tem limites claros.", "Amostra pequena · Uma sessão só · 9 sessões remotas", "Só Android · Melhorias sem novo teste · Conflitos não medidos"],
    cola: ["amostra pequena, da minha rede", "sessão única, cenário fictício", "9 remotas; só Android", "melhorias sem novo teste", "conflito não medido"],
    fala: [
      "O estudo tem **limites claros**.",
      "A **amostra é pequena**: dez pessoas da minha rede, numa **sessão só**, com cenário fictício.",
      "**Nove sessões foram remotas**, sem observação e sem tempo medido. E eu testei **só em Android**.",
      "As **melhorias não passaram por novo teste**, e a **redução de conflitos não foi medida**: continua sendo hipótese.",
    ],
    pc: "os próximos passos",
    ponte: "Por isso, os próximos passos são estes." },
  { titulo: "Trabalhos futuros", t: 35,
    tela: ["Próximos passos.", "Validar · Produto (com pagar pelo app) · Ideias"],
    cola: ["novo ciclo de teste", "grupos reais em um evento", "editar despesas, iOS", "ideias: lista de compras, voz, MCP", "pagar pelo app (3 pediram)"],
    fala: [
      "Primeiro, um **novo ciclo de teste** com a versão melhorada, focado no planejamento e no saldo, com sessões observadas.",
      "Depois, acompanhar **grupos reais durante um evento**, para medir o efeito sobre conflitos.",
      "No produto: **edição de despesas e iOS**. E ideias que surgiram do uso: **lista de compras pela IA, despesas por voz** e registro pelo ChatGPT ou pelo Claude, **via MCP**.",
      "E **pagar pelo próprio app**, que três participantes pediram.",
    ],
    pc: "para fechar",
    ponte: "Para fechar." },
  { titulo: "Conclusão (fica na tela nas perguntas)", t: 50, final: true,
    tela: ["Planejar antes. Dividir durante. Acertar depois.", "3 coisas que o Panela resolve", "82,3 · 6 de 8 · 219/219 · 0 erros", "Resposta: 9 de 10 perceberam clareza", "Achado: transparência depende de como o saldo é mostrado"],
    cola: ["antes, durante e depois", "resolve 3 coisas: planeja, calcula, explica", "resposta: clareza (9 de 10)", "achado: como o saldo é mostrado", "muito obrigado"],
    fala: [
      "O Panela junta **o antes, o durante e o depois** numa jornada só.",
      "Ele resolve três coisas: **planeja o gasto** com orçamento e reservas, **calcula no servidor quem paga quem** e leva ao Pix, e usa a **IA para explicar**, sem deixar a IA fazer a conta.",
      "Respondendo à pergunta: as pessoas **perceberam clareza no registro e nos saldos**. Nove de dez concordaram que estava claro quem pagou o quê.",
      "E o achado principal: **a transparência depende de como o saldo é mostrado**.",
      "**Muito obrigado.** Fico à disposição para as perguntas.",
    ],
    pc: "muito obrigado",
    ponte: "(Fim da fala. Este slide fica na tela nas perguntas. Para um slide de apoio: um clique mostra a lista, e o seguinte entra no primeiro.)" },
  // ---- slides de apoio: ficam depois da conclusão e só aparecem se a banca perguntar ----
  // perg aponta para o id da pergunta em PERGUNTAS; a resposta e as âncoras vêm de lá.
  { apoio: true, perg: "dsr", titulo: "Design Science Research", curto: "DSR",
    tela: ["Por que só aproxima-se da DSR?", "As 7 diretrizes de Hevner: 3 atendidas, 4 em parte", "Avaliação exploratória · ciclo não fechado · DSR não adotada desde o início"] },
  { apoio: true, perg: "of", titulo: "Open Finance", curto: "Open Finance",
    tela: ["E o Open Finance?", "Hoje: chave e código Pix, a pessoa paga no banco e marca Já paguei", "Com Open Finance: o app inicia o Pix e confirma sozinho", "Por que não agora: só instituições autorizadas pelo Banco Central · fora do escopo (RF12) · dados bancários"] },
  { apoio: true, perg: "chat", titulo: "Por que não o ChatGPT", curto: "ChatGPT",
    tela: ["Por que não pedir ao ChatGPT?", "Contexto · Conta · Ação · Grupo: num chat de IA e no Panela", "O Panela usa a IA, não compete com ela"] },
  { apoio: true, perg: "ia", titulo: "IA no próprio trabalho", curto: "IA no trabalho",
    tela: ["Como usei a IA no trabalho.", "Com apoio do Claude Code e o que foi meu", "Declarado na subseção 3.2"] },
  { apoio: true, perg: "n10", titulo: "Dez participantes", curto: "Dez participantes",
    tela: ["Dez participantes bastam?", "Para achar problemas de uso: sim · Para generalizar: não", "IC 95% do SUS: 69,4 a 95,1"] },
  { apoio: true, perg: "estrito", titulo: "Critério estrito", curto: "Critério estrito",
    tela: ["Por que 3 de 8 no critério estrito?", "T2 de 9 para 4 · T3 de 7 para 5 · T7 de 9 para 6 · T8 de 8 para 6", "T3 e T5 ficam abaixo nas duas leituras"] },
  { apoio: true, perg: "cep", titulo: "Comitê de ética", curto: "Ética",
    tela: ["E o comitê de ética?", "Não foi submetido ao sistema CEP/Conep: está como limitação", "Termo de consentimento · códigos · sem dado sensível · contas apagadas"] },
  { apoio: true, perg: "antes", titulo: "Antes e durante o TCC", curto: "Antes do TCC",
    tela: ["O que já existia e o que é do TCC.", "Antes: backend e protótipo em React Native", "Durante: app em Flutter, planejamento, IA ampliada, testes e avaliação"] },
];

const GATILHO = ["Panela", "organizar o grupo", "depois do gasto", "percepção", "construir e avaliar", "MoSCoW", "a conta é do servidor",
  "a panela no centro", "só o necessário", "antes, durante, depois", "6 cliques", "pagou menos a parte", "conta certa", "três proteções",
  "82,3", "ler com cautela", "a tela confundia", "limites claros", "validar", "planejar, dividir, acertar"];

// Perguntas da banca. anunciada: o professor avisou na pré-apresentação (16/11) que vai perguntar.
// chave: as âncoras da resposta (o que não pode faltar).
const PERGUNTAS = [
  { id: "dsr", anunciada: true, tema: "dsr",
    q: "Por que o trabalho só se aproxima da Design Science Research? Por que não é DSR?",
    r: "Porque eu não quis reivindicar mais do que fiz. O trabalho tem a essência da Design Science Research: um artefato para um problema real, que foi avaliado. Mas, das sete diretrizes de Hevner, eu atendo quatro só em parte: a avaliação é exploratória, com dez pessoas, e o ciclo não se fechou, porque as melhorias não foram reavaliadas. E eu não adotei a DSR como método desde o início. Para Hevner, o que separa a DSR de só construir um sistema é uma contribuição clara de conhecimento, com avaliação rigorosa. Por isso escrevi aproxima-se.",
    chave: ["tem a essência: artefato + avaliação", "falta: avaliação rigorosa, ciclo fechado, método desde o início", "Hevner: 7 diretrizes, atendo 3 e 4 em parte"] },
  { id: "of", anunciada: true, tema: "of",
    q: "E o Open Finance? Você pensou em usar?",
    r: "Pensei, como caminho futuro. Hoje o Panela mostra a chave e o código Pix, e a pessoa paga no banco dela. Com o Open Finance, o app poderia iniciar o Pix e confirmar o pagamento sozinho, que é o que três participantes pediram. Não fiz porque só participam instituições autorizadas pelo Banco Central: o Panela teria que ser uma, ou trabalhar com uma iniciadora de pagamento. No TCC, isso é o pagamento dentro do app, que ficou como Won't Have por envolver intermediação financeira e dados de pagamento. Além disso, o app passaria a tratar dados bancários.",
    chave: ["hoje: chave e código Pix, paga no banco", "Open Finance: o app inicia e confirma o Pix (3 pediram)", "só instituição autorizada pelo Banco Central: fora do escopo (RF12); dados bancários: LGPD"] },
  { id: "chat", q: "Por que não pedir para o ChatGPT dividir a conta?",
    r: "Porque a IA do Panela já recebe os saldos do grupo sem ninguém copiar e colar, quem calcula é o servidor e eu testei, a sugestão vira reserva e o acerto vira Pix, e todos do grupo veem a mesma coisa. O Panela usa a IA, não compete com ela.",
    chave: ["já recebe os saldos, sem copiar e colar", "quem calcula é o servidor, e eu testei", "vira reserva e Pix; todos veem a mesma coisa"] },
  { q: "A IA pode errar um valor? Como você garante que não erra?",
    r: "O modelo nunca faz a conta: o servidor calcula e manda os saldos prontos, e nas sugestões o servidor multiplica e soma. Testei 60 cenários e os 219 valores citados estavam certos. A limitação, que está no texto, é que o teste confere o valor, mas não a quem ele foi atribuído. Se a IA falhar, aparece o resumo do próprio sistema.",
    chave: ["o modelo nunca faz a conta", "60 cenários, 219 valores certos", "limite: confere o valor, não a quem; se falhar, resumo do sistema"] },
  { q: "Por que o Claude Haiku e não outro modelo?",
    r: "Porque as tarefas são curtas, como explicar saldos em uma ou duas frases, e o Haiku é o modelo mais barato e rápido da geração atual. A troca de modelo é uma variável de ambiente no servidor, e o teste de exatidão vale só para o modelo testado.",
    chave: ["tarefas curtas", "mais barato e rápido", "troca por variável de ambiente; o teste vale para o modelo testado"] },
  { q: "Como você se protege de injeção de prompt?",
    r: "Em três camadas: um filtro barra pedido perigoso antes da chamada, a instrução de sistema manda tratar o texto do usuário como dado e não como ordem, e as respostas em JSON são conferidas pelo servidor. Oito de oito tentativas foram barradas, mas a proteção reduz o risco, não elimina.",
    chave: ["filtro antes da chamada", "instrução: dado, não ordem", "saída conferida; 8 de 8; reduz, não elimina"] },
  { id: "n10", q: "Com dez participantes dá para confiar no resultado?",
    r: "Para generalizar, não, e eu digo isso nas limitações. Para achar problemas de usabilidade, a referência de Nielsen e Landauer indica que cinco pessoas já revelam a maior parte, e eu tive dez. O intervalo de confiança do SUS vai de 69,4 a 95,1, e a leitura é descritiva, só para esse grupo.",
    chave: ["para generalizar, não", "Nielsen e Landauer: 5 já revelam a maior parte", "IC do SUS: 69,4 a 95,1; leitura descritiva"] },
  { q: "Se o SUS foi alto, por que as pessoas erraram a T5?",
    r: "Porque achar que está claro não é ler certo. A tela mostrava a parte de cada um no total com o rótulo SUA PARTE, e dois participantes leram esse valor como dívida; um deles concordou totalmente que estava claro. A conta estava certa. Agora o topo diz VOCÊ DEVE e o cartão Seu acerto mostra o Pix de quem recebe, mas isso ainda precisa de novo teste.",
    chave: ["achar claro não é ler certo", "SUA PARTE lida como dívida (2 pessoas)", "agora: VOCÊ DEVE + Seu acerto; falta novo teste"] },
  { q: "Que dados vão para a IA e qual é a base legal?",
    r: "No resumo vão o nome da panela, os nomes e os saldos; e-mail, senha e chave Pix nunca vão. Os serviços necessários entram pela execução do contrato, e a IA, que é opcional, pede consentimento à parte, com a transferência internacional pelo artigo 33 da LGPD. Esse enquadramento é meu, sem análise jurídica.",
    chave: ["vão nomes e saldos; nunca e-mail, senha ou Pix", "contrato para o necessário; consentimento para a IA (art. 33)", "enquadramento meu, sem análise jurídica"] },
  { id: "cep", q: "Por que a pesquisa não passou pelo comitê de ética?",
    r: "Não foi submetida ao sistema CEP/Conep, e eu registrei isso como limitação, sem afirmar dispensa. Tomei cuidados: termo de consentimento antes, participantes identificados só por código, nenhum dado sensível coletado e contas de teste que serão apagadas depois da defesa.",
    chave: ["não foi submetida; está como limitação", "termo de consentimento, códigos, sem dado sensível", "contas de teste apagadas depois da defesa"] },
  { q: "Como o app decide quem paga quem?",
    r: "Cada pessoa tem um saldo, que é o que pagou menos a sua parte. Depois, uma heurística gulosa junta o maior devedor com o maior credor até zerar, com no máximo n menos um Pix. Achar o mínimo exato é um problema NP-difícil, segundo Verhoeff, por isso a heurística. O centavo que sobra na divisão vai para quem pagou.",
    chave: ["saldo = pagou − parte", "gulosa: maior devedor com maior credor; no máximo n − 1", "mínimo exato é NP-difícil (Verhoeff); centavo para quem pagou"] },
  { id: "ia", q: "Como você usou a inteligência artificial no próprio trabalho?",
    r: "Usei o Claude Code como apoio na implementação e na revisão do código e dos testes, na redação e na revisão do texto, na conferência de formatação e de referências e em sugestões de melhoria, e isso está declarado na subseção 3.2. O problema, o escopo, as decisões sobre o produto e a avaliação com os participantes foram meus, e eu revisei tudo e respondo pelo conteúdo final. Isso é diferente da IA do aplicativo, que é uma funcionalidade para o usuário.",
    chave: ["Claude Code como apoio: código, testes e texto", "declarado na subseção 3.2", "decisões e avaliação minhas; respondo pelo conteúdo"] },
  { id: "estrito", q: "Por que o critério estrito dá só 3 de 8?",
    r: "Porque os critérios que defini antes não cobravam com o mesmo rigor tudo o que o enunciado pedia. No estrito, todo valor conta. Na T2 e na T8, a queda é digitação: o nome exato da panela e a chave exata. Na T7, é o formato remoto: com o app no celular e o formulário no computador, não dava para colar o código. Já a T3 e a T5 ficam abaixo nas duas leituras: essas são problema real de tela. Apresentei as duas leituras para não esconder nada.",
    chave: ["o critério prévio não cobrava tudo; no estrito, todo valor conta", "T2 e T8: digitação; T7: formato remoto", "T3 e T5 ficam abaixo nas duas leituras: problema real de tela"] },
  { id: "antes", q: "O que já existia antes do TCC?",
    r: "Antes, existiam o backend em ASP.NET Core, com login, grupos, despesas, saldos, amizades, PDF e uma primeira integração com IA para o resumo, e um protótipo do app em React Native. Durante o TCC, eu fiz o app novo em Flutter, o planejamento com orçamento e reservas, as outras funções de IA, que são sugestões, cupom, categoria e as proteções, o push, a busca de local, os termos, o login com Google, as correções de segurança, todos os testes e a avaliação com usuários.",
    chave: ["antes: o backend e um protótipo em React Native", "no TCC: app em Flutter, planejamento e IA ampliada", "e mais: segurança, todos os testes e a avaliação"] },
];

// Aprofundamentos das duas perguntas anunciadas (se o professor continuar no assunto).
const SEGUIMENTOS = [
  { tema: "dsr", q: "E o que faltaria para ser Design Science Research?",
    r: "Planejar o trabalho como DSR desde o início, fazer novos ciclos de avaliação com a versão melhorada, com amostra maior e sessões observadas, e deixar clara a contribuição de conhecimento. O meu primeiro trabalho futuro, o novo ciclo de teste, vai nessa direção.",
    chave: ["planejar como DSR desde o início", "novos ciclos, amostra maior, sessões observadas", "contribuição de conhecimento clara"] },
  { tema: "dsr", q: "Qual a diferença entre Design Science Research e só desenvolver um sistema?",
    r: "Hevner chama de projeto de rotina aplicar conhecimento que já existe para construir um sistema. A Design Science Research trata um problema ainda não resolvido, ou resolve melhor um problema conhecido, e deixa uma contribuição clara para a base de conhecimento, com avaliação rigorosa.",
    chave: ["rotina: aplicar conhecimento que já existe", "DSR: problema não resolvido ou solução melhor", "contribuição clara + avaliação rigorosa"] },
  { tema: "of", q: "O que é o Open Finance, em uma frase?",
    r: "É o compartilhamento padronizado de dados e serviços entre instituições autorizadas pelo Banco Central, sempre com o consentimento do cliente. Para o Panela interessam duas frentes: os dados, como o extrato, e a iniciação de pagamento, que é o Pix feito a partir de outro aplicativo.",
    chave: ["compartilhamento padronizado de dados e serviços", "instituições autorizadas pelo Banco Central, com consentimento", "duas frentes: dados e iniciação de pagamento"] },
  { tema: "of", q: "Um aplicativo pequeno consegue usar o Open Finance?",
    r: "Direto, não: os participantes são instituições autorizadas pelo Banco Central. O caminho é trabalhar com uma delas. A resolução admite parceria com empresa não autorizada para compartilhar dados, com consentimento do cliente, e o Pix é iniciado por uma instituição iniciadora de pagamento.",
    chave: ["direto, não: só instituições autorizadas", "parceria para dados, com consentimento", "o Pix é iniciado por uma instituição iniciadora"] },
  { tema: "of", q: "E a IA com os dados do Open Finance?",
    r: "Daria para importar os gastos do extrato, e a IA sugerir a categoria e a divisão. Mas aí iriam dados bancários para o modelo: eu teria que rever a permissão da IA, enviar só o necessário e refazer os testes de exatidão e de proteção.",
    chave: ["importar os gastos do extrato; a IA categoriza", "dados bancários iriam para o modelo", "rever a permissão, enviar o mínimo e retestar"] },
];

// Cartões de números (treinador). Todos conferidos com o TCC.
const NUMEROS = [
  { q: "Quantos participantes, e como foram as sessões?", r: "10: uma sessão presencial e 9 remotas, de 29/10 a 03/11/2026." },
  { q: "Quantas tarefas atingiram o critério?", r: "6 de 8, no critério de 80% sem ajuda (3 de 8 pelo critério estrito)." },
  { q: "Quais tarefas ficaram abaixo do critério?", r: "T3, planejar, e T5, consultar o saldo: 7 de 10 cada." },
  { q: "SUS médio? E a referência?", r: "82,3, nota A (Sauro e Lewis). A referência é 68." },
  { q: "Mediana do SUS? Quantos ficaram acima de 68?", r: "Mediana 87,5; 8 de 10 acima de 68." },
  { q: "Intervalo de confiança do SUS (95%)?", r: "De 69,4 a 95,1." },
  { q: "Quantos erraram o próprio saldo (T5), e por quê?", r: "3 de 10. Dois leram SUA PARTE (R$ 150) como se fosse a dívida." },
  { q: "Testes funcionais?", r: "20 casos na API, 91 de 91 verificações aprovadas." },
  { q: "Testes unitários do backend?", r: "79, todos aprovados." },
  { q: "Teste de carga?", r: "83.951 requisições, 0 erros, até 200 clientes simultâneos (cerca de 1.000 por segundo)." },
  { q: "Exatidão da IA?", r: "60 cenários sintéticos, 219 de 219 valores corretos." },
  { q: "Injeção de prompt?", r: "8 de 8 tentativas barradas. Reduz o risco, não elimina." },
  { q: "Percepção: A, B, C e D?", r: "9, 10, 9 e 8 de 10 concordam (claro quem pagou; sem conversas paralelas; responsabilidades; cobrar pelo app)." },
  { q: "MoSCoW: quantos em cada grupo?", r: "7 Must, 2 Should, 1 Could e 2 Won't (editar despesa e pagar dentro do app)." },
  { q: "Quantas soluções foram comparadas?", r: "5: Splitwise, Tricount, Splid, Settle Up e Wanderlog. Só o Wanderlog tem orçamento prévio." },
  { q: "O exemplo do acerto, em números?", r: "450 no total, 150 cada. Bruna +150, eu −60, Caio −90: Caio paga 90 e eu pago 60 à Bruna. 2 transferências." },
  { q: "Quantos pediram para pagar pelo próprio app?", r: "3 participantes (P1, P10 e P13)." },
  { q: "Quantos acertam as contas por Pix na hora?", r: "7 de 10." },
  { q: "Hevner: quantas diretrizes, e quantas eu atendo?", r: "7 diretrizes. Atendo 3 (artefato, problema relevante, comunicação) e 4 só em parte." },
  { q: "Open Finance: qual norma, e quem participa?", r: "Resolução Conjunta nº 1, de 2020, do Banco Central e do CMN. Só instituições autorizadas pelo Banco Central." },
];

// Como decorar (vale para o roteiro, o kit e o treinador).
const COMO_DECORAR = [
  "**Decore a escada, não as frases:** título do slide, 3 ou 4 batidas e a ponte. As palavras podem mudar; as batidas, não.",
  "**Tente lembrar antes de conferir.** Olhe só o slide, fale em voz alta e só depois veja a fala. Reler não fixa; puxar da memória fixa.",
  "**Sessões curtas e várias:** 15 a 20 minutos, três vezes por dia, valem mais do que duas horas seguidas.",
  "**Palavra por palavra, só duas frases:** a primeira (capa) e a última (conclusão). O começo é a hora de mais nervoso.",
  "**Os números estão no slide.** Na dúvida, aponte e leia.",
  "**Nos extras, treine também a frase curta.** É uma frase só, e o cronômetro avisa quando usar.",
];

// Plano dos últimos dias. A defesa é na quinta, 19/11/2026, às 21:00.
const PLANO_ESTUDO = [
  { dia: "Terça 17", itens: [
    "As duas respostas anunciadas (Design Science Research e Open Finance): ler e falar cada uma três vezes em voz alta.",
    "Uma volta completa na aba Falar do treino: os 20 slides da fala e, depois, os 8 de apoio.",
    "Passar a cola de mão a limpo no caderno, uma linha por slide.",
  ] },
  { dia: "Quarta 18", itens: [
    "De manhã: treino só dos slides marcados como Travei ou Quase, e a aba Números até acertar todos.",
    "Dois simulados completos, em pé, com o passador e o cronômetro: um seguindo COMPLETO e outro só com as frases CURTAS.",
    "Aba Perguntas: as duas anunciadas e os aprofundamentos; depois as outras. Dormir cedo.",
  ] },
  { dia: "Quinta 19 (defesa às 21:00)", itens: [
    "De manhã: um simulado leve. À tarde: só os títulos e as pontes, pela cola. Nada de conteúdo novo.",
    "Chegar cedo, abrir o slides.html, testar o passador e a tela cheia.",
    "Antes de começar: respirar fundo três vezes e falar devagar a primeira frase.",
  ] },
];

const CURTA = 10; // segundos da versão curta de um extra
const MARGEM = 30; // folga antes de trocar para a versão curta
const mmss = (s) => Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
const porId = (id) => { const p = PERGUNTAS.find((x) => x.id === id); if (!p) throw new Error("apoio sem pergunta: " + id); return p; };
let acc = 0;
FALAS.forEach((f, k) => {
  f.n = k + 1;
  if (f.apoio) { // não entra no tempo da fala; a resposta e as âncoras vêm da pergunta
    const p = porId(f.perg);
    f.t = 0; f.pergunta = p.q; f.fala = [p.r]; f.cola = p.chave; f.pc = "voltar para a conclusão";
    f.ponte = "(Depois de responder, volte para a conclusão: clique em voltar, ou avance até passar do último apoio.)";
  }
  f.inicio = acc; acc += f.t; f.acum = acc; if (f.extra) f.limite = f.inicio + MARGEM;
});
const TOTAL = acc;
const TOTAL_CURTO = FALAS.reduce((a, f) => a + (f.extra ? CURTA : f.t), 0);
const PRINC = FALAS.filter((f) => !f.apoio);   // os slides da fala (principais e extras)
const APOIOS = FALAS.filter((f) => f.apoio);   // os de apoio, depois da conclusão
if (GATILHO.length !== PRINC.length) throw new Error("gatilhos: " + GATILHO.length + " x " + PRINC.length);
PRINC.forEach((f, k) => { f.gat = GATILHO[k]; });
if (!PRINC[PRINC.length - 1].final || FALAS.indexOf(APOIOS[0]) !== PRINC.length) throw new Error("a conclusão tem de ser o último slide da fala, e os apoios vêm todos depois dela");
// cliques a partir da conclusão: o primeiro mostra a lista, o segundo entra no A1, e assim por diante
APOIOS.forEach((f, k) => { f.ordem = k + 1; f.kick = "A" + (k + 1); f.cliques = k + 2; const p = porId(f.perg); p.apoioKick = f.kick; p.apoioN = f.n; p.apoioCliques = f.cliques; });
for (const f of FALAS) { if (!f.cola || !f.pc) throw new Error("slide sem cola ou ponte curta: " + f.titulo); if (f.extra && !f.curta) throw new Error("extra sem frase curta: " + f.titulo); }

module.exports = { FALAS, PRINC, APOIOS, GATILHO, PERGUNTAS, SEGUIMENTOS, NUMEROS, COMO_DECORAR, PLANO_ESTUDO, CURTA, MARGEM, TOTAL, TOTAL_CURTO, mmss };
