# Perguntas prováveis da banca

Revisado em 2026-11-07 com o `main.tex` final, o que foi enviado ao orientador
(65 páginas, n = 10). Cada resposta cabe em 20 a 40 segundos falados (de 45 a
90 palavras). "Evidência" diz onde está no TCC, com a numeração do `main.aux` de
07/11.

**Seções:** 1.1 Problema · 1.2 Objetivos · 1.3 Justificativa · 2.4 Rateio ·
2.5 Colaborativos · 2.6 Usabilidade · 2.7 IA · 2.8 LGPD · 2.9 Correlatos ·
3.1 Classificação · 3.2 Procedimento · 3.4 Requisitos · 3.5 Arquitetura ·
3.8 Validação · 4.1 Solução · 4.2 Dados pessoais · 4.3 Testes técnicos ·
4.4 Usabilidade · 4.5 Percepção · 4.6 Requisitos não funcionais · 4.7 Discussão
· 5 Considerações Finais.

**Figuras:** 2 percurso · 4 arquitetura · 7 Início e panela · 8 planejamento ·
9 nova despesa, resumo por IA e Pix · 10 folha da IA · 11 antes e depois ·
12 melhorias do planejamento. **Quadros:** 1 correlatos · 3 requisitos
funcionais · 4 não funcionais · 6 situação do MVP · 7 atendimento dos não
funcionais. **Tabelas:** 1 testes funcionais · 2 carga · 3 exatidão da IA ·
4 tarefas · 5 sensibilidade · 6 percepção.

**Como responder:** frase curta, a evidência, e parar. Se não souber: "isso eu
não medi; é uma limitação, e eu faria assim: ...". Agradecer a pergunta não é
obrigatório; respirar antes de responder é.

## Anunciadas pelo professor Rhauani na pré-apresentação (estudar antes de todas)

Ele avisou em 16/11 que vai perguntar sobre estes dois pontos. As fontes foram
conferidas no mesmo dia: Hevner et al. (2004), que está nas referências do TCC, e
a Resolução Conjunta nº 1/2020 do Banco Central e do CMN (texto consolidado de
dezembro de 2025). A apresentação tem um slide extra para cada um: o 04.1 e o
13.1. Um jeito de começar a resposta: "Depois da nossa conversa eu estudei esse
ponto, professor."

### R1. Por que o trabalho só "se aproxima" da Design Science Research?
Porque eu não quis reivindicar mais do que fiz. O trabalho tem a essência da
Design Science Research: um artefato para um problema real, que foi avaliado.
Mas, das sete diretrizes de Hevner, eu atendo quatro só em parte: a avaliação é
exploratória, com dez pessoas, e o ciclo não se fechou, porque as melhorias não
foram reavaliadas. E eu não adotei a DSR como método desde o início. Para
Hevner, o que separa a DSR de só construir um sistema é uma contribuição clara
de conhecimento, com avaliação rigorosa. Por isso escrevi "aproxima-se".
*Âncoras:* tem a essência (artefato + avaliação) · falta avaliação rigorosa,
ciclo fechado e método desde o início · 7 diretrizes: atendo 3 e 4 em parte.
*Evidência:* 3.1 (classificação e a frase sobre a DSR); 5 ("o ciclo iterativo
não se fechou dentro do trabalho"); 4.7 (limitações da avaliação).

**As sete diretrizes de Hevner et al. (2004) e o meu trabalho:**

| Diretriz | No Panela |
| :-- | :-- |
| 1. Artefato | Atende: o app e a API funcionando |
| 2. Relevância do problema | Atende: organizar despesas em grupo |
| 3. Avaliação | Em parte: testes técnicos fortes, mas avaliação com usuários exploratória (n = 10) |
| 4. Contribuições | Em parte: o artefato e um achado exploratório, sem generalização |
| 5. Rigor | Em parte: critérios definidos antes e conferência no servidor, mas amostra por conveniência |
| 6. Projeto como processo de busca | Em parte: um ciclo de avaliação; as melhorias não foram reavaliadas |
| 7. Comunicação | Atende: a monografia e a defesa |

Hevner diz que cada diretriz deve ser atendida de alguma forma para a pesquisa
em design science estar completa, e desaconselha o uso mecânico da lista.

### R2. E o que faltaria para ser Design Science Research?
Planejar o trabalho como DSR desde o início, fazer novos ciclos de avaliação com
a versão melhorada, com amostra maior e sessões observadas, e deixar clara a
contribuição de conhecimento. O meu primeiro trabalho futuro, o novo ciclo de
teste, vai nessa direção.
*Evidência:* 5 (trabalhos futuros, primeiro item).

### R3. Qual a diferença entre Design Science Research e só desenvolver um sistema?
Hevner chama de projeto de rotina aplicar conhecimento que já existe para
construir um sistema. A Design Science Research trata um problema ainda não
resolvido, ou resolve melhor um problema conhecido, e deixa uma contribuição
clara para a base de conhecimento, com avaliação rigorosa.

### R4. E o Open Finance? Você pensou em usar?
Pensei, como caminho futuro. Hoje o Panela mostra a chave e o código Pix, e a
pessoa paga no banco dela. Com o Open Finance, o app poderia iniciar o Pix e
confirmar o pagamento sozinho, que é o que três participantes pediram. Não fiz
porque só participam instituições autorizadas pelo Banco Central: o Panela teria
que ser uma, ou trabalhar com uma iniciadora de pagamento. No TCC, isso é o
pagamento dentro do app, que ficou como Won't Have por envolver intermediação
financeira e dados de pagamento. Além disso, o app passaria a tratar dados
bancários.
*Âncoras:* hoje é chave e código Pix, pago no banco · Open Finance iniciaria e
confirmaria o Pix (3 pediram) · só instituição autorizada pelo Banco Central,
por isso fora do escopo (RF12).
*Evidência:* 3.4 (RF12, Won't Have, e o parágrafo depois do Quadro 3); 4.5 (os
três pedidos); 5 (trabalhos futuros). O TCC não usa o nome "Open Finance".

### R5. O que é o Open Finance, em uma frase?
É o compartilhamento padronizado de dados e serviços entre instituições
autorizadas pelo Banco Central, sempre com o consentimento do cliente. Para o
Panela interessam duas frentes: os dados, como o extrato, e a iniciação de
pagamento, que é o Pix feito a partir de outro aplicativo.
*Fonte:* Resolução Conjunta nº 1/2020, art. 1º e art. 2º, incisos I, VII e VIII.

### R6. Um aplicativo pequeno consegue usar o Open Finance?
Direto, não: os participantes são instituições autorizadas pelo Banco Central.
O caminho é trabalhar com uma delas. A resolução admite parceria com empresa
não autorizada para compartilhar dados, com consentimento do cliente, e o Pix é
iniciado por uma instituição iniciadora de pagamento.
*Fonte:* Resolução Conjunta nº 1/2020, art. 6º (participantes) e art. 36
(parceria).

### R7. E a IA com os dados do Open Finance?
Daria para importar os gastos do extrato, e a IA sugerir a categoria e a
divisão. Mas aí iriam dados bancários para o modelo: eu teria que rever a
permissão da IA, enviar só o necessário e refazer os testes de exatidão e de
proteção.
*Evidência:* 5 (as ideias que ampliam os dados enviados ao modelo exigem rever a
permissão e os testes).

**Cuidado com as palavras:** dado bancário não é "dado pessoal sensível" na
LGPD (essa categoria é outra: saúde, biometria, religião etc.). Diga "dados
bancários" ou "dados financeiros".

## As que a revisão do orientador indica (preparar primeiro)

### 1. "n = 10 é pouco."
Para generalizar, é, e eu não generalizo: todos os números são descritivos. Para
uma avaliação formativa, que procura problemas de usabilidade, Nielsen e
Landauer mostram que cerca de cinco usuários já revelam a maior parte deles.
Previ cinco e cheguei a dez. E o teste cumpriu essa função: achou dois problemas
reais de tela, na T3 e na T5. O intervalo de confiança do SUS, de 69,4 a 95,1,
mostra o tamanho da incerteza.
*Evidência:* 3.8 (dimensionamento); 4.4 (intervalo de confiança); 4.7 e 5
(limitações).

### 2. "Os participantes são seus conhecidos."
São. Recrutei por conveniência, na minha rede, e isso pode puxar as respostas
para cima. Está escrito como limitação. Por isso não confiei só no que eles
disseram: conferi as tarefas nos registros do servidor, e em oito casos o
"concluí" não se confirmou e valeu o critério. Além disso, nenhum tinha usado
app parecido, então não tinham base de comparação. O próximo ciclo precisa de
gente de fora da minha rede.
*Evidência:* 3.8 (recrutamento); 4.4 (8 autorrelatos contraditos); 4.5
(cautela com a concordância alta); 4.7.

### 3. "Por que o critério estrito dá só 3 de 8?"
Porque os critérios que defini antes não cobravam com o mesmo rigor tudo o que o
enunciado pedia. No estrito, todo valor conta. Na T2 e na T8, a queda é
digitação: o nome exato da panela e a chave exata. Na T7, é o formato remoto:
com o app no celular e o formulário no computador, não dava para colar o código.
Já a T3 e a T5 ficam abaixo nas duas leituras: essas são problema real de tela.
Apresentei as duas leituras para não esconder nada.
*Evidência:* 3.8 (critério estrito); 4.4, Tabelas 4 e 5.

### 4. "Precisou de CEP?"
Todos os participantes concordaram com o TCLE antes de começar: a P1 assinou o
termo impresso, e os outros aceitaram no formulário, como condição para seguir.
O formulário não coletou nome, e-mail nem dado sensível; a identificação é só
por código. Mas não submeti ao sistema CEP/Conep, e deixo isso claro no texto:
pela Resolução 510 de 2016, no artigo 1º, parágrafo 1º, trabalho de conclusão de
curso deve apresentar o protocolo, e o meu caso também não cabe na dispensa da
pesquisa de opinião com participantes não identificados, porque os participantes
eram conhecidos meus. Registrei como limitação. O que eu fiz foi
seguir os princípios da resolução: consentimento, confidencialidade e risco
mínimo, num teste de usabilidade com cenário fictício.
*Evidência:* 3.8 (cuidados éticos); 4.7 e Considerações Finais (limitações);
Apêndice A (TCLE).
*Postura:* não se defender nem minimizar. Reconhecer, dizer que está no texto
e que, num próximo ciclo de teste, o protocolo iria ao CEP antes da coleta.

### 5. "As pessoas já pagam Pix na hora. Por que um app?"
O meu próprio dado levanta essa dúvida: sete dos dez acertam por Pix na hora. Para
quem paga cada despesa na hora, o app acrescenta pouco, e eu escrevi isso. O valor
aparece quando há várias despesas e vários pagadores ao longo de uma viagem ou de
um evento, e quando o grupo quer combinar antes quanto vai gastar. Mas é uma
hipótese: com cenário fictício e uma sessão só, eu não consegui testar.
*Evidência:* 4.4 (perfil); 4.7 (segundo parágrafo).

### 6. "O que já existia antes do TCC?"
Antes, existiam o backend em ASP.NET Core, com login, grupos, despesas, saldos,
amizades, PDF e uma primeira integração com IA para o resumo, e um protótipo do
app em React Native. Durante o TCC, eu fiz o app novo em Flutter, o planejamento
com orçamento e reservas, as outras funções de IA (sugestões, cupom, categoria e
as proteções), o push, a busca de local, os termos, o login com Google, as
correções de segurança, todos os testes e a avaliação com usuários.
*Evidência:* 3.2 (último parágrafo); repositório no GitHub.

### 7. "A IA erra valores?"
Nos testes, não errou valor. Fiz um teste de exatidão com 60 panelas aleatórias,
de três a cinco pessoas, e comparei cada valor citado com a conta do sistema:
108 de 108 na primeira rodada e 111 de 111 na segunda. O que apareceu foi
omissão: em 2 de 30, o resumo esquecia uma pessoa, porque o sistema só mandava
três de cada lado. Subi para seis, e a segunda rodada citou todos. E a IA nunca
decide valor: a tela manda conferir no acerto.
*Evidência:* 4.3, Tabela 3; 2.7. Limites: cenários sintéticos, só os valores
(não o tom), vale para o modelo testado.

### 8. "E a LGPD?"
O app trata nome, e-mail, chave Pix e despesas, e manda dados para cinco
serviços, alguns fora do Brasil, o que cai no artigo 33. O que é necessário para
o serviço (login com Google, e-mail, notificação e busca de local) vai pelo
inciso IX, com o artigo 7º, V. A IA é opcional e usa o consentimento destacado
do inciso VIII: a folha "Antes de usar a IA", com revogação no Perfil. E-mail,
senha e chave Pix nunca vão para a IA. Ressalva: veio depois do teste e é o meu
enquadramento, sem análise jurídica.
*Evidência:* 2.8; 4.2 e Figura 10. Detalhes nas perguntas 31 a 34.

## Sobre a proposta

### 9. Qual a diferença de perguntar direto ao ChatGPT ou ao Claude?
Quatro coisas. Contexto: a IA do Panela já recebe os dados do grupo, sem ninguém
digitar. Conta: saldos, acerto e até o total das sugestões são calculados pelo
servidor, e no teste de exatidão todos os valores citados conferiram. Ação: a
sugestão vira reserva, e o acerto vira código Pix com o valor. Grupo: todos veem
o mesmo estado; o chat é individual e se perde. O Panela usa a IA, não compete
com ela.
*Evidência:* 2.7; 4.1 (sugestões com quantidade e preço unitário); Tabela 3;
Figuras 8 e 9.

### 10. O Panela é o primeiro ou o único a fazer isso?
Não. O Wanderlog já junta orçamento de viagem e divisão de gastos, e eu digo isso
no texto. Comparei seis soluções pelos mesmos critérios. O que eu não identifiquei
nas analisadas foi o orçamento em reservas por tipo de gasto, com responsável e
previsto contra realizado, junto com Pix e resumo por IA. A comparação indica
presença de recurso, não qualidade, e o Panela também perde num ponto: não
funciona sem internet.
*Evidência:* 1.3; 2.9 e Quadro 1.
*Se perguntarem como foi a análise do Splitwise e do Tricount:* "Usei os dois. Os
dois dividem de forma desigual, simplificam as transferências e funcionam sem
internet, mas nenhum tem Pix: o acerto é registrado no app e a transferência é
por fora. IA, só no Splitwise pago, para ler nota fiscal." Fale do seu jeito,
com o que você lembra do uso.

### 11. Um experimento de restaurante vale para o seu caso?
Ele não trata de planejamento nem de app, e eu uso como inspiração, não como
prova. Ele mostra que o jeito de dividir a conta muda o comportamento, e isso
motivou tornar explícitos, antes do gasto, o orçamento, as reservas e os
responsáveis. O Panela também divide por igual, e eu não medi efeito sobre o
consumo. Se perguntarem número: 19 dos 24 consultados preferiam pagar
individualmente.
*Evidência:* 2.5 (dois últimos parágrafos).

### 12. Por que a IA entrou como Must Have, e não como opcional?
Porque ela está nos objetivos, no IV, e na justificativa como diferencial. Deixar
opcional quebraria a coerência entre problema, objetivos, requisitos e
resultados. Mas ela é restrita: explica, sugere e classifica; não decide valor.
Para o usuário, ela é opcional: sem a permissão, o resto do app funciona.
*Evidência:* 3.4, Quadro 3 (RF07) e Quadro 4 (RNF04); 4.2.

### 13. O app reduz conflitos?
Não posso afirmar, e por isso a pergunta de pesquisa é sobre percepção. A
percepção foi favorável: os dez concordaram que o app ajudaria a organizar sem
conversa paralela, e oito, que cobrar pelo app seria menos desconfortável. Mas
reduzir conflito real exigiria acompanhar grupos durante um evento de verdade.
Está como limitação e como trabalho futuro.
*Evidência:* 1.1 (pergunta e parágrafo seguinte); 4.5, Tabela 6; 5.

## Sobre a avaliação

### 14. Por que a T3 e a T5 ficaram abaixo, e o que você fez?
Na T5, a conta estava certa e a tela enganava: o topo mostrava "SUA PARTE", a
parte no total, e foi lido como dívida. Agora o topo mostra "VOCÊ DEVE" e o
primeiro cartão é "Seu acerto", com o Pix. Na T3, um participante saiu sem
salvar e o app não avisou; outro digitou outro orçamento; outro criou a reserva
fora do planejamento; e dois marcaram datas no passado. Agora o rascunho fica
guardado, sair pergunta "Sair sem salvar?", e a data no passado gera aviso.
*Evidência:* 4.4; Figuras 11 e 12.

### 15. As melhorias resolveram?
Ainda não sei. Foram feitas depois da coleta e não foram avaliadas com usuários,
então o ciclo iterativo não fechou dentro do trabalho. Testar de novo, com
critérios estritos definidos antes, tarefas com redação revisada, sessões
observadas e itens sobre o planejamento e a IA, é o primeiro trabalho futuro. O
que posso dizer é que cada correção ataca a causa que eu observei.
*Evidência:* 4.4 (fim do parágrafo do ciclo); 5 (trabalhos futuros).

### 16. Por que manter o P9, com SUS 40?
Porque a regra de análise foi fixada antes, e tirar uma resposta por uma
hipótese que eu não consigo confirmar seria escolher o resultado. O padrão é
estranho: ele não pediu ajuda, marcou 4 e 5 na percepção, escreveu "o sistema é
bem construído", mas discordou de todas as afirmações do SUS, até das positivas.
Isso é compatível com ler a escala invertida. Sem ele, a média seria 86,9, mas só
como análise complementar. A mediana, 87,5, representa melhor o grupo.
*Evidência:* 4.4 (parágrafo do P9).

### 17. E o P5, com 62,5?
Esse eu trato como sinal real, coerente com a sessão dele. Na T4, ele lançou 270
reais em vez de dividir 90: leu como 90 por pessoa. Isso mudou o saldo dele e
explica a T5, em que respondeu 210, e a T7, em que não tinha nada a pagar. Ele
disse que a interface estava "meio confusa". Um caso só não permite saber se a
causa foi a tela ou a redação da tarefa.
*Evidência:* 4.4 (parágrafos da T4 e do SUS).

### 18. De onde vem o 68, e por que nota A?
O 68 é a média de referência de Sauro e Lewis. A média de 82,3 corresponde à nota
A na escala curvada dos mesmos autores. O cálculo segue o Brooke, que criou o
SUS, e usei a versão traduzida e adaptada ao português por Lourenço, Carmona e
Lopes. Mas essa leitura é descritiva e vale para esse grupo, não para o
público-alvo.
*Evidência:* 2.6; 3.8; 4.4 (interpretação do SUS).
Cuidado: o texto não cita mais a escala adjetiva de Bangor, Kortum e Miller. Não
use.

### 19. Sessões remotas sem moderador são confiáveis?
Têm limites, e eles estão escritos: sem ver a tela, eu perco dúvidas que a pessoa
não relata, e não medi tempo por tarefa, só na sessão presencial. Para a
conclusão, não confiei na autoavaliação: conferi T1 a T4 e T8 no banco do
servidor, e T5 a T7 pelas respostas, como o valor devido e uma frase do resumo.
Em oito casos a evidência contradisse o "concluí", e valeu o critério.
*Evidência:* 3.8 (sessões remotas e conferência); 4.4; 4.7.

### 20. A P15 teve ajuda de outra pessoa. Isso não contamina?
Ela fez a sessão acompanhada por alguém que já tinha participado e que ajudou em
parte das tarefas, como ela mesma relatou. Por isso, essas tarefas, a T2 e a T8,
foram contadas como "com ajuda", e não como sucesso. Foi o único caso de ajuda
entre os dez.
*Evidência:* 3.8; 4.4, Tabela 4.

## Sobre a IA

### 21. O que a IA faz, exatamente?
Quatro coisas, todas de apoio: resume a panela em poucas frases; sugere reservas
para o orçamento a partir do evento; lê a foto do cupom para preencher
descrição, valor e itens, que a pessoa revisa; e sugere categoria e reserva
quando a descrição não está nas palavras-chave. O modelo é o Claude Haiku, da
Anthropic, chamado só pela API, e só depois da permissão.
*Evidência:* 4.1; 4.2.

### 22. E injeção de prompt, ou alguém usar a IA para algo perigoso?
Começou de um caso real: alguém nomeou uma panela com um pedido para construir um
explosivo. Antes de chamar o modelo, um filtro barra pedidos claramente perigosos,
escrito de forma estreita para não bloquear "bomba de chocolate". Toda chamada
manda tratar o texto do usuário como dado, não como instrução. Na revisão de
segurança, as oito tentativas de injeção foram barradas. Reduz o risco, não
elimina.
*Evidência:* 4.1 (parágrafo das proteções); 4.6 (RNF04).

### 23. Quanto custa a IA?
Uso o modelo mais barato da geração, o Haiku, com respostas curtas. A IA só é
chamada quando alguém pede, e com a permissão dada; a categoria automática só
roda se a descrição não estiver nas palavras-chave. Numa panela sem pendências,
o resumo nem chama o modelo. E o uso tem limite por pessoa.
`[A PREENCHER PELO AUTOR: gasto real no console da Anthropic no período de teste;
não estimar sem olhar]`
*Evidência:* 4.3 (teste unitário da panela sem pendências); 4.6 (limite por
pessoa).

## Sobre a tecnologia

### 24. Por que Flutter?
O Flutter desenha a interface com um motor gráfico próprio, o que dá
uniformidade entre plataformas e comportamento previsível, com uma base de código
só. O protótipo antigo em React Native serviu para validar os fluxos, e a versão
do TCC foi reescrita em Flutter. Mas testei só em Android: o iOS não foi
verificado, e isso está nas limitações.
*Evidência:* 2.1 (Figura 1); 3.5; 4.1; 4.7.

### 25. E por que ASP.NET Core e PostgreSQL?
O backend em ASP.NET Core já estava funcional antes do TCC, com as regras de
rateio exercitadas, e reaproveitar reduziu risco no prazo. Ele centraliza a regra
de negócio, com Entity Framework Core para as migrações e JWT para autenticação.
O PostgreSQL é relacional: integridade referencial e transações, o que importa
quando o assunto é dinheiro.
*Evidência:* 3.2; 3.3, Quadro 2; 2.3.

### 26. O acerto é mesmo o mínimo de transferências?
Não é garantido. Encontrar o mínimo é NP-difícil, como mostra Verhoeff. Uso uma
heurística gulosa: o maior devedor paga ao maior credor, e repete. Ela garante no
máximo n menos 1 transferências, porque cada uma zera pelo menos uma pessoa, e é
determinística e verificável. Para grupos de amigos, basta.
*Evidência:* 2.4.
Atenção: a tela "Acerto sugerido" diz "O mínimo de transferências para zerar a
panela" (ver a Figura 11 e a Figura 10). Se a banca apontar, admita que o texto
da tela simplifica e que "poucas transferências" seria mais preciso.

### 27. Isso escala?
Fiz um teste de carga na VM da AMF, só de leitura: de 5 a 200 clientes
simultâneos, 83.951 requisições e nenhum erro. A vazão parou perto de mil por
segundo a partir de 50 clientes, com 95% das respostas em até 400 ms com 200. Mas
cada cliente repetia sem pausa, então não equivale a uma pessoa usando o app. E
ficaram de fora a escrita, a IA e o PDF.
*Evidência:* 4.3, Tabela 2.

### 28. Como você garante que a conta está certa?
Testes funcionais da API por script, com o valor esperado calculado à mão: 20
casos, todos aprovados, com 91 de 91 verificações em 29/10 e 92 de 92 em 05/11.
Eles acharam um defeito real: dividir 100 reais por três perdia um centavo; agora
o centavo vai para quem pagou. E há 79 testes unitários no backend, cobrindo
saldo, acerto, divisão e alertas.
*Evidência:* 4.3, Tabela 1 (FT-06 e FT-07).

### 29. E a segurança? Um usuário vê a panela do outro?
Hoje não. Na primeira rodada dos testes de permissão, quem não era membro lia e
alterava a panela alheia: só 7 de 21 verificações passavam. Corrigi, e os cinco
casos passaram. Depois, numa revisão com 58 verificações, nenhum não membro
acessou as 29 rotas da panela; ficaram 56 de 58. O ponto que ficou aberto é que
o token continua válido depois da troca de senha, por até sete dias. Está como
trabalho futuro.
*Evidência:* 4.3; 4.6 e Quadro 7 (RNF01).

### 30. Já está publicado? Dá para instalar?
O backend está na VM cedida pela AMF desde 29/10, com HTTPS em
`api.panela.host`, e as correções de segurança foram publicadas em 03/11. O app é
distribuído como APK para Android, por link, como no teste. Em 05/11 achei e
corrigi uma falha no servidor: o "Esqueci a senha" não mandava e-mail, porque a
configuração do e-mail não chegava à API. Não afetou o teste, que não tinha essa
tarefa.
*Evidência:* 3.5; 4.3 (parágrafo da recuperação de senha).
As melhorias de depois do teste e a permissão da IA foram ao ar em 07/11, já com
a coleta fechada (servidor atualizado e APK 1.1.0).

## Sobre LGPD (detalhes)

### 31. Quais dados vão, e para onde?
São cinco serviços. A Anthropic, nos Estados Unidos, recebe, quando a pessoa usa
a IA, os nomes da panela e dos membros, as descrições e os valores, os dados do
planejamento e, no cupom, a foto, que não é guardada. O Firebase recebe o token
do aparelho e o texto da notificação. O Photon recebe só o texto da busca de
local, pela API, sem identificar a pessoa. O Google, no login com conta Google. E
a Hostinger, o e-mail e o código de recuperação.
*Evidência:* 4.2 (segundo parágrafo).

### 32. O aceite dos termos não basta para o art. 33?
Para a IA, não, e por isso eu mudei. Um aceite genérico de termos não é o
consentimento específico e em destaque do inciso VIII. Então a IA ganhou uma
folha própria, separada dos termos, que diz que é a Anthropic, nos Estados
Unidos, o que é enviado e que é transferência internacional. A permissão fica
gravada com a data; sem ela, a API responde 428 e nada sai. A pessoa retira em
Perfil, "Uso de IA". As funções essenciais vão pelo inciso IX, com o 7º, V.
*Evidência:* 2.8 (último parágrafo); 4.2 e Figura 10.
Se perguntarem "isso é juridicamente suficiente?": "Não sou da área do Direito.
O enquadramento é meu, sem análise jurídica, e as cláusulas contratuais do
inciso II não foram documentadas. Está como trabalho futuro."

### 33. E a transparência sobre a IA (RNF04)?
Na versão que os participantes usaram, o atendimento era parcial: a categoria
automática mandava a descrição para a IA sem aviso na hora. Na versão nova,
nenhuma rota de IA envia nada sem a permissão, inclusive a categoria. O resumo
diz na tela que é "Texto gerado por IA", e a conta continua determinística, então
a pessoa pode conferir e contestar qualquer valor.
*Evidência:* 4.6 e Quadro 7 (RNF04); 2.8.

### 34. E os participantes do teste?
TCLE antes de começar: assinado na sessão presencial e aceite obrigatório no
formulário nas remotas. Identificação só por código, sem nome, sem e-mail e sem
dado sensível, uso só acadêmico. As tarefas foram feitas em contas de teste com
dados fictícios. Os códigos foram dados no convite, por isso a numeração tem
saltos. As senhas iniciais das contas foram trocadas ao fim da coleta, e as
contas serão apagadas depois da defesa e da entrega da versão final. A avaliação
não passou pelo sistema CEP/Conep, e isso está como limitação (pergunta 4).
*Evidência:* 3.8 (cuidados éticos); Apêndice A.

## Sobre o processo

### 35. O que você faria diferente?
Quatro coisas. Testar com pessoas mais cedo: o problema da T5 era um rótulo,
barato de achar no começo. Fazer um piloto das tarefas e definir os critérios
estritos desde o início: parte das quedas veio do enunciado, como o nome da
panela na T2 e a data na T3. Observar as sessões remotas, para medir tempo e ver
os desvios. E submeter o protocolo ao CEP antes da coleta.
*Evidência:* 3.8 (CEP); 4.4; 5 (trabalhos futuros).

### 36. Quais os trabalhos futuros?
Primeiro, um novo ciclo de teste com as melhorias, mais gente e perfis variados,
incluindo iOS; e acompanhar grupos reais durante um evento para medir conflito.
No produto: editar despesas, medir a leitura de cupons com cupons reais, uma
análise jurídica do art. 33 e invalidar o token depois da troca de senha. Dos
participantes: chat do grupo, modo economia, elementos menores. E registrar
despesas por voz ou pelo ChatGPT e Claude, via MCP.
*Evidência:* 5 (último parágrafo).

### 37. Por que não pagar direto pelo app, se três pessoas pediram?
Porque pagar dentro do app é intermediação financeira e exige tratar dados de
pagamento, o que muda a natureza do projeto e a responsabilidade legal. Está como
Won't Have, o RF12. O Panela entrega o código Pix pronto, com o valor e a chave,
e a pessoa paga no próprio banco.
*Evidência:* 3.4, Quadro 3 (RF12); 4.5.

### 38. Como o chat do grupo se encaixaria?
No objetivo III, comunicação. No trabalho, comunicação é o registro compartilhado,
as notificações e o resumo, não troca de mensagens. Um chat dentro da panela
levaria para o app a combinação que hoje acontece no WhatsApp. É trabalho futuro,
sugerido pelo P4.
*Evidência:* 4.7 (terceiro parágrafo); 5.

### 39. E se alguém lançar uma despesa errada, como o P5?
Hoje dá para apagar e lançar de novo. Editar a despesa ficou como Won't Have
neste ciclo, o RF11, e está nos trabalhos futuros. Isso também limita a
rastreabilidade: a exclusão não deixa registro.
*Evidência:* 3.4, Quadro 3 (RF11); 4.6 (RNF03).

### 40. Você usou IA para escrever o trabalho ou o código?

Usei, e prefiro dizer exatamente como. Usei o Claude Code, um assistente de
programação com IA, para escrever e revisar código e testes, para escrever e
revisar trechos da monografia e para conferir formatação e referências. As
configurações estão no próprio repositório, na pasta `.claude`, sem nada
escondido.

O que não deleguei foi a responsabilidade. Quem escolheu o problema e o escopo,
quem decidiu o que entrava no app e quem conversou com os participantes fui eu.
Os dados do teste vieram de pessoas reais, e os números podem ser conferidos.
Vocês podem abrir qualquer parte do código ou do texto e me perguntar o porquê:
respondo por tudo o que está aqui.

*Evidência:* 3.2, último parágrafo, escrito a pedido do professor da disciplina de TCC.

**Não usar como argumento:** "todo mundo usa" e "foi só para revisar". O primeiro
não responde à pergunta. O segundo não bate com o que o repositório mostra.

**Treinar junto:** explicar sem ler, com o código aberto, o cálculo do acerto, o
login com JWT, o que é enviado à IA e o cálculo do SUS.
