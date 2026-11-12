# Leitura da apresentação (versão de 12/11/2026)

A fala inteira, para **ler** se der branco. É a mesma do modo apresentador
(tecla **A** nos slides) e do `CADERNO.md`, Parte 1.

- **Frase em negrito:** a ideia principal. É a mesma frase que está em
  negrito no slide, para você achar onde está.
- **_[Entre colchetes]_:** o que fazer, como uma pausa ou apontar. Não se fala.

Tempo planejado: **12:45** (limite 15:00). Como montar o notebook: `ROTEIRO.md`.

---

## Slide 1 · Capa (0:30, termina em 0:30)

Boa noite, professores.

Meu nome é Brayan Martins de Oliveira, sou do curso de Sistemas de Informação, e meu orientador é o professor Fernando Emílio Puntel.

Hoje eu vou apresentar o Panela, um aplicativo para um grupo de amigos planejar, registrar e acertar as despesas que divide.

A ideia cabe numa frase, que está na tela de entrada do app: **divida a conta, não a amizade.**

**Para passar ao próximo:** _[pausa]_ Começo pelo problema.

<sub>Palavras-chave: boa noite · nome, curso, orientador · planejar, registrar, acertar · divida a conta, não a amizade</sub>

## Slide 2 · Problema: dividir despesas em grupo (0:50, termina em 1:20)

Quem já viajou com amigos conhece a cena.

Um paga a pousada, outro o mercado, outro a gasolina, e no fim **uma pessoa vira a organizadora e a cobradora do grupo.**

As contas ficam espalhadas no WhatsApp, numa planilha ou na cabeça de alguém, e quase nunca fecham de primeira.

E cobrar amigo é desconfortável: dividir dinheiro em grupo envolve confiança e responsabilidade.

_[aponte para o quadro]_ Dos dez participantes da minha avaliação, sete acertam por Pix na hora, dois anotam no WhatsApp e um usa planilha.

Os aplicativos que existem ajudam a dividir depois, mas quase não ajudam o grupo a se organizar antes de gastar.

**Para passar ao próximo:** Foi daí que saiu o objetivo do trabalho.

<sub>Palavras-chave: viagem com amigos · uma pessoa cobra · WhatsApp, planilha · cobrar é desconfortável · 7, 2 e 1 · os apps resolvem o depois</sub>

## Slide 3 · Objetivo geral e específicos (0:50, termina em 2:10)

O objetivo geral foi **desenvolver e avaliar um aplicativo móvel que apoie a organização e a transparência das despesas do grupo.**

Repare que não é só construir: avaliar com usuários fazia parte do objetivo.

Para isso, defini cinco objetivos específicos: planejar antes do gasto, registrar e dividir com saldos claros, comunicar para diminuir o atrito da cobrança, usar inteligência artificial para explicar as contas e avaliar com usuários.

Já adianto que dois ficaram parciais: o de reduzir ruídos na cobrança, porque eu não medi esse efeito social, e a clareza do saldo, que eu vou mostrar nos resultados.

**Para passar ao próximo:** Mas por que esse problema merece um TCC?

<sub>Palavras-chave: desenvolver e avaliar · cinco objetivos · planejar, registrar, comunicar, IA, avaliar · c parcial · b parcial na clareza</sub>

## Slide 4 · Justificativa (0:50, termina em 3:00)

Por três motivos.

O primeiro é social: se um sistema organiza as contas, ninguém precisa ser o cobrador do grupo. Isso motiva o trabalho, mas eu não medi esse efeito.

O segundo vem da economia comportamental. Gneezy, Haruvy e Yafe fizeram um experimento em restaurante: quando a conta era dividida por igual, o grupo gastou mais do que quando cada um pagava o seu.

_[aponte para o ¼]_ Se a conta é dividida por quatro, o pedido extra custa só um quarto para quem pede. Ou seja, **o jeito de dividir a conta não é neutro.**

O terceiro é a LGPD: o app lida com dados financeiros e usa uma IA fora do Brasil, então desde o projeto eu limitei o que vai para a IA e criei uma permissão separada para ela.

**Para passar ao próximo:** E o que os aplicativos que já existem fazem?

<sub>Palavras-chave: social, não medi · Gneezy, restaurante · um quarto · dividir não é neutro · LGPD, dados mínimos, permissão da IA</sub>

## Slide 5 · Trabalhos relacionados e diferencial (0:55, termina em 3:55)

Comparei o Panela com cinco soluções, sempre pelos mesmos critérios.

O Splitwise e o Tricount eu usei direto; o Splid, o Settle Up e o Wanderlog eu analisei pelas páginas oficiais.

Todos registram despesas e calculam saldos, ou seja, resolvem bem o depois.

O mais próximo é o Wanderlog, que já junta orçamento de viagem e divisão de gastos. Então o Panela não é o único a juntar orçamento e divisão.

**O diferencial é planejar antes, com reservas por tipo de gasto e um responsável por cada uma, junto com o Pix e a IA.**

E, sendo honesto, o Panela precisa de internet, e os outros funcionam sem conexão.

**Para passar ao próximo:** Para construir isso, segui este caminho.

<sub>Palavras-chave: cinco soluções · uso direto e páginas oficiais · resolvem o depois · Wanderlog · reservas com responsável · precisa de internet</sub>

## Slide 6 · Metodologia (0:55, termina em 4:50)

Metodologicamente, é uma **pesquisa aplicada: resolve um problema real construindo e avaliando um artefato.**

Por construir e avaliar em ciclos, ela se aproxima da Design Science Research, de Hevner.

A abordagem é quali-quantitativa: tenho números, dos testes, das tarefas e do SUS, e tenho a parte qualitativa, que é entender por que as pessoas erraram e o que elas escreveram.

_[aponte para as etapas]_ Foram sete etapas: revisão, requisitos, modelagem, desenvolvimento, testes técnicos, teste com usuários e análise.

Um ponto importante: os critérios de sucesso do teste foram definidos antes de aplicar, para eu não ajustar a régua depois de ver o resultado.

**Para passar ao próximo:** Na etapa de requisitos, a prioridade foi definida assim.

<sub>Palavras-chave: aplicada · Design Science (Hevner) · quali-quantitativa · sete etapas · incremental · critério antes</sub>

## Slide 7 · Requisitos (MoSCoW) (0:45, termina em 5:35)

Levantei doze requisitos funcionais e quatro não funcionais, e priorizei com o método MoSCoW.

_[aponte para o Must have]_ **O que era obrigatório: cadastro, grupos, planejamento prévio, registro de despesas, saldos, resumo do grupo e a IA.**

Relatórios em PDF e notificações com a chave Pix ficaram como desejáveis, e amizades como opcionais.

Editar despesa e pagar dentro do app ficaram de fora. O pagamento, porque envolve intermediação financeira e dados de pagamento.

Nos não funcionais, segurança, usabilidade e privacidade foram obrigatórios.

**Para passar ao próximo:** Para atender isso, montei esta arquitetura.

<sub>Palavras-chave: 12 funcionais, 4 não funcionais · MoSCoW · Must: planejamento e IA · Should: PDF, notificações · Won't: editar, pagar no app</sub>

## Slide 8 · Arquitetura e tecnologias (1:00, termina em 6:35)

São três camadas: o app em Flutter, uma API em ASP.NET Core 8 e o banco PostgreSQL. Eles conversam por REST, e o login usa JWT.

**Toda conta de dinheiro é feita no servidor, de forma determinística e verificável.**

A IA é o Claude Haiku 5.5, da Anthropic, e só a API chama o modelo. A chave fica no servidor, nunca no app.

Ela tem quatro usos: resumir as contas, sugerir reservas, ler cupom e sugerir categoria.

Mas ela nunca faz a conta: nas sugestões, devolve quantidade e preço, e quem multiplica e soma é o servidor. E a instrução de sistema manda tratar o texto do usuário como dado, não como ordem.

Tudo roda numa máquina virtual cedida pela AMF, com Docker e HTTPS, desde 29 de outubro.

**Para passar ao próximo:** Os dados ficam organizados assim.

<sub>Palavras-chave: Flutter · ASP.NET Core 8 · PostgreSQL · REST e JWT · conta no servidor · Haiku 5.5 · quatro usos · nunca faz a conta · VM da AMF</sub>

## Slide 9 · Modelo de dados (0:40, termina em 7:15)

O banco é relacional, porque dinheiro exige integridade entre os registros e saldos consistentes.

_[aponte para o Group]_ **O centro do modelo é o grupo: ele tem membros, despesas e, se quiser, um plano de evento com reservas.**

Cada despesa é dividida em partes, uma por membro, e pode ser descontada de uma reserva. É isso que permite comparar o previsto com o realizado.

E o acerto pelo Pix é gravado como uma despesa marcada como acerto, que fica fora dos totais de gasto.

**Para passar ao próximo:** Agora vou mostrar o app funcionando.

<sub>Palavras-chave: relacional, integridade · grupo no centro · membros, despesas, plano · despesa em partes · reserva, previsto e realizado · acerto fora do gasto</sub>

## Slide 10 · Demonstração do app (2:00, termina em 9:15)

_[troque para o espelho do celular]_

_[1 · Início, não toque em nada]_ Este é o Alex. O app abre dizendo que ele deve 120 reais e para quem.

_[2 · toque na panela, depois na aba Plano]_ Na panela, o topo já diz quanto ele deve. Na aba Plano, o que o grupo combinou antes: orçamento de 500 reais e reservas, cada uma com um responsável.

_[3 · Nova despesa: 45, Gelo]_ O Alex comprou o gelo: 45 reais. Só pela descrição, o app escolhe a categoria e a reserva. Se errar, um toque desfaz.

_[4 · divisão igual, Salvar despesa]_ Divido igual, 15 para cada um. Ao salvar, a panela passou de 80% do orçamento, e todo mundo recebe o aviso.

_[5 · aba Resumo, Entender as contas com IA]_ O topo mudou: agora o Alex deve 90. Quem fez essa conta foi o sistema.

Peço o resumo por IA. Na primeira vez, o app pede permissão à parte: diz que é o Claude, da Anthropic, nos Estados Unidos, e o que é enviado. _[Permitir e continuar]_ Eu permito.

_[6 · Início, Copiar código Pix · NÃO toque em Já paguei]_ No Início, um toque e o código Pix sai com o valor e a chave da Bruna. **O acerto termina no Pix com o valor pronto; o Panela não movimenta dinheiro.**

_[se algo falhar]_ Vou mostrar no print. _[tecla B; no fim, tecla V]_

**Para passar ao próximo:** _[volte aos slides]_ Agora, os resultados.

<sub>Palavras-chave: deve 120 e para quem · aba Plano: 500 e reservas · gelo, 45 · alerta de 80% · deve 90, o sistema fez a conta · permissão da IA · Pix com o valor</sub>

## Slide 11 · Resultados e validação (1:15, termina em 10:30)

Antes de chamar pessoas, testei o sistema.

Os 20 casos de teste funcional da API passaram, com o valor calculado à mão, e hoje são 79 testes unitários no backend. Esses testes acharam defeitos reais, como um centavo que sumia ao dividir por três, e eu corrigi antes do teste com pessoas.

Na IA, os 219 valores citados em 60 cenários estavam certos, e 8 de 8 tentativas de injeção de prompt foram barradas.

Depois vieram dez participantes. **O SUS médio foi 82,3, nota A, acima da referência de 68.**

Seis das oito tarefas passaram pelo critério definido antes, e três pelo critério estrito. Na consulta do saldo, a T5, a tela mostrava a parte de cada um no total, e as pessoas leram como dívida. A conta estava certa; a tela é que enganava.

Com isso, corrigi o saldo no topo, o rascunho do planejamento e o aviso de data, e criei um tutorial. Essas melhorias ainda não foram avaliadas com usuários.

**Para passar ao próximo:** E é importante dizer o que esse estudo não permite afirmar.

<sub>Palavras-chave: 20 de 20 · 79 unitários · o centavo · 219 de 219 · 8 de 8 · SUS 82,3, nota A · 6 de 8, 3 de 8 · T5: a tela enganava · melhorias não avaliadas</sub>

## Slide 12 · Limitações (0:45, termina em 11:15)

A amostra é pequena: dez pessoas da minha rede, sem grupo de comparação. Então **os resultados valem para esse grupo e não se generalizam.**

Foi uma sessão única, com cenário fictício, e eu medi percepção, não a redução de conflitos ao longo do tempo.

Nove sessões foram remotas, o app só foi testado em Android, e as melhorias feitas depois ainda não foram avaliadas.

Os preços que a IA sugere nas reservas são estimativas; o app não consulta preços reais de mercado.

E o enquadramento na LGPD é meu, sem análise jurídica, e a avaliação não passou pelo sistema CEP/Conep.

**Para passar ao próximo:** Isso aponta os próximos passos.

<sub>Palavras-chave: 10 da minha rede · não generaliza · sessão única, percepção · nove remotas, só Android · preços estimados · LGPD sem análise jurídica · sem CEP</sub>

## Slide 13 · Trabalhos futuros (0:40, termina em 11:55)

O primeiro passo é testar de novo, com as melhorias, mais gente, sessões observadas e usuários de iOS.

Depois, acompanhar grupos reais durante um evento, para medir se o app reduz conflitos.

No produto, faltam a edição de despesas e medir a leitura de cupom em notas reais, com cada item virando uma subdespesa.

**E há ideias novas: entrada de despesas por voz, uma lista de compras sugerida pela IA e uma panela individual para juntar dinheiro para uma meta, como uma viagem.**

Pagar dentro do app continua fora do escopo, por envolver intermediação financeira.

**Para passar ao próximo:** Para fechar, volto à pergunta.

<sub>Palavras-chave: testar de novo · grupos reais · editar despesa · cupom, subdespesas · voz · lista de compras · panela individual · pagar no app, fora</sub>

## Slide 14 · Conclusão e agradecimentos (0:50, termina em 12:45)

Voltando à pergunta de pesquisa: os participantes perceberam clareza no registro e nos saldos. Nove de dez acharam claro quem pagou o quê, e os dez acharam que o app ajudaria a organizar sem conversas paralelas.

A percepção sobre o planejamento e a IA eu não medi, e a redução de conflito também não.

_[pausa]_ **O que mais aprendi é que a conta pode estar certa e, mesmo assim, a tela enganar: transparência depende de como o número aparece.**

Agradeço ao professor Fernando pela orientação, à banca pela leitura, à AMF pelo servidor e aos participantes que testaram o app.

Obrigado.

**Para passar ao próximo:** _[cale, olhe para a banca e espere as perguntas]_

<sub>Palavras-chave: voltando à pergunta · nove de dez, dez de dez · não medi planejamento, IA, conflito · a tela pode enganar · agradecimentos · obrigado</sub>

---

# As 10 perguntas mais prováveis da banca

**1. Por que não pedir para o ChatGPT dividir a conta?** _(mais provável do professor Rhauani)_

Porque a IA do Panela já recebe os saldos do grupo sem ninguém copiar e colar, quem calcula é o servidor e eu testei, a sugestão vira reserva e o acerto vira Pix, e todos do grupo veem a mesma coisa. O Panela usa a IA, não compete com ela.

**2. A IA pode errar um valor? Como você garante que não erra?** _(mais provável do professor Rhauani)_

O modelo nunca faz a conta: o servidor calcula e manda os saldos prontos, e nas sugestões o servidor multiplica e soma. Testei 60 cenários e os 219 valores citados estavam certos. A limitação, que está no texto, é que o teste confere o valor, mas não a quem ele foi atribuído. Se a IA falhar, aparece o resumo do próprio sistema.

**3. Por que o Claude Haiku e não outro modelo?** _(mais provável do professor Rhauani)_

Porque as tarefas são curtas, como explicar saldos em uma ou duas frases, e o Haiku é o modelo mais barato e rápido da geração atual. A troca de modelo é uma variável de ambiente no servidor, e o teste de exatidão vale só para o modelo testado.

**4. Como você se protege de injeção de prompt?** _(mais provável do professor Rhauani)_

Em três camadas: um filtro barra pedido perigoso antes da chamada, a instrução de sistema manda tratar o texto do usuário como dado e não como ordem, e as respostas em JSON são conferidas pelo servidor. Oito de oito tentativas foram barradas, mas a proteção reduz o risco, não elimina.

**5. Com dez participantes dá para confiar no resultado?** _(mais provável do professor Daniel)_

Para generalizar, não, e eu digo isso nas limitações. Para achar problemas de usabilidade, a referência de Nielsen e Landauer indica que cinco pessoas já revelam a maior parte, e eu tive dez. O intervalo de confiança do SUS vai de 69,4 a 95,1, e a leitura é descritiva, só para esse grupo.

**6. Se o SUS foi alto, por que as pessoas erraram a T5?** _(mais provável do professor Fernando)_

Porque achar que está claro não é ler certo. A tela mostrava a parte de cada um no total com o rótulo SUA PARTE, e dois participantes leram esse valor como dívida; um deles concordou totalmente que estava claro. A conta estava certa. Agora o topo diz VOCÊ DEVE e o cartão Seu acerto mostra o Pix de quem recebe, mas isso ainda precisa de novo teste.

**7. Que dados vão para a IA e qual é a base legal?** _(mais provável do professor Daniel)_

No resumo vão o nome da panela, os nomes e os saldos; e-mail, senha e chave Pix nunca vão. Os serviços necessários entram pela execução do contrato, e a IA, que é opcional, pede consentimento à parte, com a transferência internacional pelo artigo 33 da LGPD. Esse enquadramento é meu, sem análise jurídica.

**8. Por que a pesquisa não passou pelo comitê de ética?** _(mais provável do professor Fernando)_

Não foi submetida ao sistema CEP/Conep, e eu registrei isso como limitação, sem afirmar dispensa. Tomei cuidados: termo de consentimento antes, participantes identificados só por código, nenhum dado sensível coletado e contas de teste que serão apagadas depois da defesa.

**9. Como o app decide quem paga quem?** _(mais provável do professor Daniel)_

Cada pessoa tem um saldo, que é o que pagou menos a sua parte. Depois, uma heurística gulosa junta o maior devedor com o maior credor até zerar, com no máximo n menos um Pix. Achar o mínimo exato é um problema NP-difícil, segundo Verhoeff, por isso a heurística. O centavo que sobra na divisão vai para quem pagou.

**10. Como você usou a inteligência artificial no próprio trabalho?** _(mais provável do professor Fernando)_

Usei o Claude Code como apoio na revisão do texto, em sugestões de melhoria e nos testes, e isso está declarado na subseção 3.2. As decisões e o conteúdo final são meus. Isso é diferente da IA do aplicativo, que é uma funcionalidade para o usuário.

---

# Apêndices (só se perguntarem)

## Apêndice · Plano B da demo: Antes

> Diga "num exemplo parecido": os prints são de outro momento do mesmo cenário.

Vou mostrar no print, num exemplo parecido.

Primeiro, o evento: data, local e orçamento.

Depois, a IA sugere as reservas, e quem soma o total é o servidor.

E na aba Plano fica tudo junto: o orçamento, o evento e as reservas, cada uma com um responsável.

**Para passar ao próximo:** _[avance para o Durante]_

<sub>Palavras-chave: evento e orçamento · IA sugere, servidor soma · aba Plano com responsável</sub>

## Apêndice · Plano B da demo: Durante

Aqui é a nova despesa.

Pela descrição, o app escolhe a categoria e a reserva, e um toque desfaz.

Na lista, cada despesa mostra o efeito para você.

O alerta de 80% não tem print: quando o gasto cruza o limite, todo mundo recebe o aviso.

**Para passar ao próximo:** _[avance para o Depois]_

<sub>Palavras-chave: categoria e reserva pela descrição · efeito para você · alerta de 80% para todos</sub>

## Apêndice · Plano B da demo: Depois

No topo, o "Seu acerto": quanto você deve e para quem.

Antes de usar a IA, o app pede permissão à parte.

Depois vem o resumo, com o aviso de que é texto gerado por IA.

E no Início, o código Pix já sai com o valor. O Panela não movimenta dinheiro.

**Para passar ao próximo:** _[tecla V volta aos testes técnicos]_ Agora, os resultados.

<sub>Palavras-chave: Seu acerto · permissão · resumo com aviso · Pix com o valor</sub>

## Apêndice · T5: a conta estava certa; a tela é que enganava

> O achado mais importante do trabalho. Fale com calma.

O topo da panela mostrava "SUA PARTE: 150 reais", que é a parte da pessoa no total.

Mas as pessoas leram como dívida.

O P10 respondeu 150; o certo era 60 para a Bruna.

E o P10 concordou totalmente que estava claro quanto cada um deve.

_[pausa]_ **Achar que está claro não é ler certo. A conta estava certa; a tela é que enganava.**

_[aponte para o print da direita]_ Agora o topo diz "VOCÊ DEVE 60 reais", e o primeiro cartão é "Seu acerto", com o Pix de quem recebe.

**Para passar ao próximo:** E não foi só isso que mudou.

<sub>Palavras-chave: SUA PARTE 150 · leram como dívida · P10, certo era 60 · achar claro não é ler certo · VOCÊ DEVE · Seu acerto</sub>

## Apêndice · Usabilidade acima da referência: SUS médio 82,3

**A média do SUS foi 82,3, nota A na escala de Sauro e Lewis.**

A referência é 68.

A mediana foi 87,5, e oito dos dez ficaram acima de 68.

O intervalo de confiança vai de 69,4 a 95,1.

A amostra é pequena e de conhecidos, então isso vale para esse grupo, sem generalizar.

O P9 deu 40: discordou até das frases positivas, o que parece escala lida ao contrário,

mas não dá para provar, então a nota ficou.

**Para passar ao próximo:** E nas tarefas?

<sub>Palavras-chave: 82,3 · nota A · referência 68 · mediana 87,5 · oito de dez · 69,4 a 95,1 · sem generalizar · P9, 40, ficou</sub>

## Apêndice · 6 de 8 tarefas pelo critério prévio; 3 de 8 pelo estrito

**Pelo critério definido antes, seis de oito tarefas passaram. Pelo critério estrito, só três.**

A diferença tem motivo:

na T2 e na T8, detalhe de digitação, como o nome exato da panela.

Na T7, no remoto, o código copiado no celular não podia ser colado no formulário do computador.

Mas a T3, planejar, e a T5, consultar o saldo, ficaram abaixo nas duas leituras.

Ali era problema de tela.

**Para passar ao próximo:** Começo pela T5.

<sub>Palavras-chave: seis de oito · três de oito · T2 e T8 digitação · T7 remoto · T3 e T5 abaixo nas duas · problema de tela</sub>

## Apêndice · O que mudou depois do feedback dos participantes

O ciclo foi: testar, achar a causa e corrigir.

Na T3, o P10 preencheu o planejamento e saiu sem salvar, e o app não avisou.

Agora ele guarda o rascunho e pergunta antes de sair.

O P9 e o P6 marcaram 2011 e 1920 como data, e agora aparece um aviso.

O P6 pediu um tutorial, e virou um guia que acompanha a pessoa pelas telas no primeiro evento.

E o planejamento ganhou uma aba própria, a aba Plano.

**Tudo isso veio depois do teste e ainda não foi avaliado com usuários.**

**Para passar ao próximo:** E falando em permissão da IA: a LGPD.

<sub>Palavras-chave: testar, causa, corrigir · saiu sem salvar · rascunho · 2011 e 1920 · tutorial virou guia · aba Plano · depois do teste</sub>

## Apêndice · Antes das pessoas, os testes acharam defeitos reais

Antes de chamar pessoas, testei o sistema.

São 20 casos de teste funcional da API, com o valor calculado à mão, e os 20 passaram.

São também 79 testes unitários no backend.

**Os testes acharam defeito de verdade:**

dividindo 100 reais por três, um centavo sumia;

e quem não era membro conseguia ler e mudar a panela.

Corrigi os dois antes do teste com pessoas.

No teste de carga, foram zero erros em quase 84 mil requisições.

**Para passar ao próximo:** Depois, vieram as pessoas.

<sub>Palavras-chave: 20 de 20 · 79 unitários · o centavo · quem não era membro · corrigi antes · zero erros, 84 mil</sub>

## Apêndice · Como foi a avaliação com usuários

Foram dez participantes, da minha rede, que já tinham dividido despesas.

O mínimo previsto era cinco, pela referência de Nielsen e Landauer.

Uma sessão foi presencial e nove foram remotas, cada pessoa com uma conta de teste e o mesmo cenário fictício.

Todos aceitaram o termo de consentimento antes.

Foram oito tarefas, o SUS em português e quatro perguntas de percepção.

**Uma tarefa passava se 80% concluíssem sem ajuda.**

Como eu não via a tela, conferi tudo no servidor e nas respostas;

em oito casos, o "concluí" não batia com o registro, e valeu o registro.

**Para passar ao próximo:** O resultado do SUS foi este.

<sub>Palavras-chave: dez · mínimo cinco · 1 presencial, 9 remotas · conta e cenário iguais · TCLE · oito tarefas · SUS · 80% · conferi no servidor · oito não batiam</sub>

## Apêndice · Por que não perguntar direto ao ChatGPT?

> A crítica mais forte da banca. Fale olhando para os professores.

Por quatro motivos.

Contexto: a IA do Panela já recebe os saldos, o orçamento e as reservas, sem ninguém copiar e colar.

Conta: quem calcula é o servidor, e eu testei.

Ação: a sugestão vira reserva com um toque, e o acerto vira Pix.

Grupo: todos veem a mesma coisa; um chat é de uma pessoa só e se perde.

_[pausa]_ **O Panela usa a IA, não compete com ela.**

**Para passar ao próximo:** Vou mostrar ao vivo.

<sub>Palavras-chave: contexto · conta exata · vira ação · é do grupo · usa, não compete</sub>

## Apêndice · A IA por dentro: o modelo explica, o servidor calcula

> Slide do professor Rhauani. Fale devagar.

Quando a pessoa pede o resumo, a API primeiro confere a permissão. Sem ela, nada sai.

Depois, um filtro barra pedido perigoso,

e a API monta o contexto com os saldos que ela mesma já calculou.

Aí chama o Claude Haiku 5.5, da Anthropic,

com uma instrução de sistema que manda tratar o texto do usuário como dado, não como ordem.

_[pausa]_ **O modelo nunca faz a conta:**

nas sugestões de reservas, ele devolve quantidade e preço, e quem multiplica e soma é o servidor.

São quatro usos: o resumo, as sugestões de reserva, a leitura de cupom e a categoria.

Eu testei: em 60 cenários, os 219 valores citados estavam certos.

O teste achou uma falha, ele esquecia uma pessoa, e eu corrigi.

E 8 de 8 tentativas de injeção de prompt foram barradas.

O que eu não medi foi a qualidade do texto e a leitura de cupom.

**Para passar ao próximo:** E a pergunta que todo mundo faz...

<sub>Palavras-chave: permissão · filtro · contexto com saldos · Claude Haiku 5.5 · texto é dado · modelo não faz conta · quatro usos · 60 cenários, 219 valores · esquecia uma pessoa · 8 de 8 injeções · não medi o texto</sub>

## Apêndice · Apoio: como a chamada ao modelo é feita

> Tecla I abre este slide. Para o professor Rhauani.

O modelo é o Claude Haiku 5.5, da Anthropic, pela API de mensagens.

Só o backend chama; a chave fica no servidor, nunca no app, e o modelo pode ser trocado por configuração.

Não tem treinamento nem ajuste fino: os dados do grupo vão no próprio pedido, já calculados pelo servidor.

A instrução de sistema restringe o papel a organizar gastos de eventos e manda tratar o texto do usuário como dado, não como ordem.

Nas sugestões, no cupom e na categoria, a saída é só JSON, conferido pelo servidor; fora do formato, cai num caminho seguro.

**O modelo nunca soma:** devolve quantidade, unidade e preço unitário, e o servidor multiplica e soma.

Antes da chamada, um filtro por expressões regulares barra pedido perigoso, estreito para não barrar "bomba de chocolate".

Foram 8 de 8 injeções barradas e 219 de 219 valores certos. Tom, clareza e leitura de cupom eu não medi.

<sub>Palavras-chave: Haiku 5.5 pela API · só o backend · sem treino, contexto no pedido · texto é dado · JSON conferido · modelo não soma · filtro estreito · 8 de 8, 219 de 219</sub>

## Apêndice · Apoio: a IA errou algum valor?

> Pergunta provável do professor Rhauani.

Testei a exatidão dos valores em 60 cenários, em duas rodadas de 30.

Os 219 valores citados estavam certos, com tolerância de um centavo.

Na primeira rodada, dois resumos esqueceram uma pessoa; corrigi, e na segunda os 30 citaram todos.

**Isso mede só os valores: não mede tom nem clareza, e vale para o modelo testado.**

E essa correção não estava na versão que os participantes usaram.

<sub>Palavras-chave: 60 cenários, duas rodadas · 219 de 219 · dois esqueceram uma pessoa, corrigi · só valores · modelo testado</sub>

## Apêndice · LGPD: o serviço vai pelo contrato; a IA pede permissão à parte

> Cobrança da banca do pré-projeto.

Alguns serviços ficam fora do Brasil, então vale o artigo 33 da LGPD.

O que é necessário para o app funcionar (login com Google, e-mail de recuperação, notificação e busca de local)

entra pelo inciso IX, com o artigo 7º, inciso V, que é a execução do contrato.

A IA é opcional, então pede consentimento à parte, pelo inciso VIII: é a folha que apareceu na demo.

Sem ela, nada sai.

**E-mail, senha e chave Pix nunca vão para a IA.**

Esse enquadramento é meu, sem análise jurídica.

**Para passar ao próximo:** O que fica para depois:

<sub>Palavras-chave: artigo 33 · IX com 7º V, contrato · VIII, consentimento · a folha da demo · nunca vão · sem análise jurídica</sub>

## Apêndice · Os mais usados resolvem o depois; só o Wanderlog traz orçamento

Comparei seis soluções com os mesmos critérios.

Splitwise e Tricount eu usei direto; Splid, Settle Up e Wanderlog, pelas páginas oficiais.

Todas registram despesas e calculam saldos: resolvem o depois.

O mais próximo é o Wanderlog, que junta orçamento de viagem e divisão.

**O Panela não é o único a juntar orçamento e divisão.**

O que eu não encontrei foi reservas por tipo de gasto, com responsável e previsto contra realizado, junto com Pix e IA.

E sendo honesto: o Panela não funciona sem internet, e os outros funcionam.

**Para passar ao próximo:** Foi nesse espaço que eu montei a proposta.

<sub>Palavras-chave: seis soluções · uso direto e páginas oficiais · resolvem o depois · Wanderlog · reservas com responsável · sem internet</sub>

## Apêndice · Principais referências e o papel de cada uma

Não vou ler todas.

O problema vem de Gneezy e da análise de Alenazi e Sas, com 45 apps de orçamento que pouco ajudam a planejar.

O método, de Gil e de Hevner.

A avaliação usa o SUS de Brooke, na versão em português, lido pela referência de Sauro e Lewis.

Na técnica, Verhoeff mostra que achar o mínimo de transferências é NP-difícil.

E os dados pessoais seguem a LGPD.

**Cada referência sustenta uma decisão do trabalho.**

**Para passar ao próximo:** Por dentro, o sistema é assim.

<sub>Palavras-chave: Gneezy · Alenazi e Sas, 45 apps · Gil, Hevner · Brooke, Sauro e Lewis · Verhoeff NP-difícil · LGPD</sub>

## Apêndice · Apoio: modelo de dados completo

> Tecla E. Só se perguntarem.

Este é o diagrama completo, igual à Figura 5 do TCC.

Além do núcleo, tem as amizades, os pedidos de amizade e as notificações, todos ligados ao usuário.

O usuário cria o grupo, paga as despesas e pode ser o responsável por uma reserva.

As tabelas de recuperação de senha e de tokens de notificação ficaram fora do diagrama.

<sub>Palavras-chave: Figura 5 · amizades, convites, notificações · cria, paga, responsável</sub>

## Apêndice · Apoio: a chave Pix

> Só se perguntarem sobre o Pix.

A chave Pix fica perto de quem precisa pagar.

Abrindo a pessoa pela panela, a chave aparece com o botão de copiar.

A própria chave só fica visível para amigos e para quem divide panela com você.

O código com o valor sai do Início, no padrão do Banco Central, e o Panela não movimenta dinheiro.

<sub>Palavras-chave: perto de quem paga · copiar · visível só a amigos e a quem divide panela</sub>

## Apêndice · Apoio: percepção sobre coordenação

> Só se perguntarem. Tecla R volta ao SUS.

São quatro afirmações, de 1 a 5.

Nove de dez acharam claro quem pagou o quê e quanto cada um deve.

Dez de dez acharam que facilitaria organizar sem conversa paralela.

Nove de dez acharam clara a responsabilidade de cada um, e oito de dez, que cobrar pelo app seria menos desconfortável.

**São itens meus, sem validação, e nenhum perguntou sobre o planejamento nem sobre a IA.**

Como são pessoas da minha rede, concordância alta pede cautela.

<sub>Palavras-chave: 9, 10, 9 e 8 de 10 · itens meus, sem validação · nada sobre planejamento e IA · cautela</sub>

## Apêndice · Apoio: o que os participantes pediram

> Só se perguntarem.

O pedido mais comum foi acertar de dentro da panela, até o Pix: virou o cartão "Seu acerto".

Pagar pelo próprio app ficou fora do escopo, porque é intermediação financeira.

O P9 pediu para compensar o que deve com o que tem a receber: isso já existe, mas não estava evidente, que é o achado da T5.

O tutorial, pedido pelo P6, foi feito depois do teste.

Chat do grupo, modo economia e elementos menores ficaram para trabalhos futuros.

<sub>Palavras-chave: acertar na panela, Seu acerto · pagar no app fora do escopo · compensar já existe · tutorial feito · resto futuro</sub>

## Apêndice · Apoio: teste de carga

> Só se perguntarem sobre escalabilidade.

O teste de carga foi na VM da AMF, em 2 de novembro, só com leitura.

Fui de 5 a 200 clientes simultâneos: quase 84 mil requisições e zero erros.

A vazão parou perto de mil requisições por segundo a partir de 50 clientes, e o p95 subiu de uns 40 para 400 milissegundos.

**Cada cliente repetia sem pausa, então não equivale a uma pessoa usando o app.**

Escrita, IA e PDF ficaram fora, e o teto pode ser da VM, da rede ou do computador que gerou a carga.

<sub>Palavras-chave: VM da AMF, 02/11, leitura · 5 a 200 clientes · 84 mil, zero erros · teto perto de mil por segundo · não é uma pessoa</sub>
