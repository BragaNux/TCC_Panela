# Leitura da apresentação (versão de 09/11/2026)

Esta é a fala inteira, para **ler** se der branco. É a mesma do `CADERNO.md`,
Parte 1, quebrada em frases curtas.

- **Frase em negrito:** a âncora. Se for ler só uma coisa, leia esta.
- **_[Entre colchetes]_:** o que fazer, como uma pausa ou apontar. Isso não se
  fala.

## Como usar no dia

**No notebook (o melhor):**
1. Ligue o projetor e aperte **Windows + P**. Escolha **Estender**, não
   "Duplicar".
2. Abra o `slides.html` e aperte **A**. Abre a janela do apresentador.
3. Arraste a janela do apresentador para a tela do notebook.
4. Arraste a janela dos slides para o projetor e aperte **F** (tela cheia).
5. Aperte **Z** para zerar o contador e comece.

**Na janela do apresentador:**
- Mostra a fala do slide em letra grande, o próximo slide, o contador e se você
  está adiantado ou atrasado.
- As setas (ou os botões embaixo) passam os slides do projetor também.
- **+** e **-** mudam o tamanho da letra.
- **K** troca entre a fala inteira e só as palavras-chave.

**Se não der para estender a tela:** imprima o roteiro. Abra o `slides.html`,
aperte **L** e depois Ctrl+P. Sai em folha A4, com letra grande, e dá para levar
na mão.

**Dica:** ler não é crime. Leia uma frase, levante os olhos para a banca e fale
o fim dela olhando para eles.

---

## Slide 1 · Abertura (0:25, termina em 0:25)

> Decorar inteira. Olhe para a banca, não para a tela.

Boa noite, professores.

Sou Brayan Martins de Oliveira, de Sistemas de Informação,

e meu orientador é o professor Fernando Emílio Puntel.

Vou apresentar o Panela: um aplicativo para um grupo planejar, registrar e acertar as despesas que divide.

A frase da tela de entrada resume a ideia: **divida a conta, não a amizade.**

**Para passar ao próximo:** _[pausa]_ Começo pelo problema.

<sub>Palavras-chave: boa noite · nome, curso, orientador · planejar, registrar, acertar · divida a conta, não a amizade</sub>

## Slide 2 · O jeito de dividir a conta não é neutro (0:30, termina em 0:55)

Viagem, churrasco, república: alguém anota, alguém cobra, e a conta não fecha.

Gneezy, Haruvy e Yafe fizeram um experimento num restaurante:

quando a conta era dividida por igual, o grupo gastou mais do que quando cada um pagava o seu.

_[aponte para a mesa]_ **Se a conta é dividida por quatro, o pedido extra custa só um quarto para quem pede.**

No meu trabalho isso é inspiração, não prova: mostra que o jeito de dividir não é neutro.

**Para passar ao próximo:** E o que os apps que já existem fazem?

<sub>Palavras-chave: viagem, churrasco · restaurante · dividir por igual gasta mais · um quarto · inspiração, não prova</sub>

## Slide 3 · Os mais usados resolvem o depois; só o Wanderlog traz orçamento (0:40, termina em 1:35)

Comparei seis soluções com os mesmos critérios.

Splitwise e Tricount eu usei direto; Splid, Settle Up e Wanderlog, pelas páginas oficiais.

Todas registram despesas e calculam saldos: resolvem o depois.

O mais próximo é o Wanderlog, que junta orçamento de viagem e divisão.

**O Panela não é o único a juntar orçamento e divisão.**

O que eu não encontrei foi reservas por tipo de gasto, com responsável e previsto contra realizado, junto com Pix e IA.

E sendo honesto: o Panela não funciona sem internet, e os outros funcionam.

**Para passar ao próximo:** Foi nesse espaço que eu montei a proposta.

<sub>Palavras-chave: seis soluções · uso direto e páginas oficiais · resolvem o depois · Wanderlog · reservas com responsável · sem internet</sub>

## Slide 4 · A proposta: antes, durante e depois (0:35, termina em 2:10)

A proposta cobre três momentos.

_[aponte para cada coluna]_ Antes: o grupo define orçamento, reservas e quem cuida de cada uma.

Durante: registra as despesas e divide como quiser.

Depois: acerta, com o código Pix pronto.

A pergunta de pesquisa é: como os usuários percebem esse suporte quanto à transparência, à organização e à coordenação.

**A pergunta é sobre percepção. Eu não medi se o app reduz conflito:**

isso exigiria acompanhar grupos reais por um tempo.

**Para passar ao próximo:** Para isso, defini estes objetivos.

<sub>Palavras-chave: antes, durante, depois · orçamento, reservas, responsável · Pix pronto · percepção · não medi conflito</sub>

## Slide 5 · Objetivo: desenvolver e avaliar, não só construir (0:30, termina em 2:40)

O objetivo geral foi **desenvolver e avaliar** um aplicativo que apoie a organização e a transparência do grupo.

São cinco objetivos específicos: planejar, registrar com saldos claros, comunicar, integrar IA e avaliar com usuários.

Já adianto: o c, sobre reduzir ruídos na cobrança, ficou parcial, porque o efeito social eu não medi.

E o b ficou parcial na clareza: vou mostrar por quê na tarefa T5.

**Para passar ao próximo:** O caminho para chegar lá foi este.

<sub>Palavras-chave: desenvolver e avaliar · cinco · planejar, registrar, comunicar, IA, avaliar · c parcial · b parcial na clareza</sub>

## Slide 6 · Metodologia: pesquisa aplicada que constrói e avalia um artefato (0:45, termina em 3:25)

É uma **pesquisa aplicada**: resolve um problema concreto construindo um artefato.

A abordagem é quali-quantitativa:

os números vêm dos testes, das tarefas e do SUS;

a parte qualitativa está na comparação dos apps, na causa dos erros e nas respostas abertas.

Quanto ao objetivo, é exploratória e descritiva.

Por construir e avaliar em ciclos, ela se aproxima da Design Science Research, de Hevner.

_[aponte para as etapas]_ Foram sete etapas: revisão, requisitos com MoSCoW, modelagem, o app em Flutter, testes técnicos, teste com usuários e análise.

O desenvolvimento foi incremental.

**E os critérios do teste foram fixados antes de aplicar.**

**Para passar ao próximo:** Cada decisão se apoia numa referência.

<sub>Palavras-chave: aplicada · quali-quantitativa · exploratória e descritiva · Design Science (Hevner) · sete etapas · incremental · MoSCoW · critério antes</sub>

## Slide 7 · Principais referências e o papel de cada uma (0:30, termina em 3:55)

Não vou ler todas.

O problema vem de Gneezy e da análise de Alenazi e Sas, com 45 apps de orçamento que pouco ajudam a planejar.

O método, de Gil e de Hevner.

A avaliação usa o SUS de Brooke, na versão em português, lido pela referência de Sauro e Lewis.

Na técnica, Verhoeff mostra que achar o mínimo de transferências é NP-difícil.

E os dados pessoais seguem a LGPD.

**Cada referência sustenta uma decisão do trabalho.**

**Para passar ao próximo:** Por dentro, o sistema é assim.

<sub>Palavras-chave: Gneezy · Alenazi e Sas, 45 apps · Gil, Hevner · Brooke, Sauro e Lewis · Verhoeff NP-difícil · LGPD</sub>

## Slide 8 · Arquitetura: a conta fica no servidor; a IA só explica (0:30, termina em 4:25)

São três camadas: o app em Flutter, a API em ASP.NET Core e o banco PostgreSQL.

Eles conversam por REST, com login por JWT.

**Toda conta de dinheiro fica no servidor**, determinística e verificável.

Os serviços de fora (a IA, as notificações, a busca de local e o e-mail) só a API chama.

Tudo roda na VM cedida pela AMF, com HTTPS, desde 29 de outubro.

**Para passar ao próximo:** Como a IA é a parte mais nova, vou abrir ela.

<sub>Palavras-chave: Flutter · ASP.NET Core · PostgreSQL · REST e JWT · conta no servidor · só a API chama · VM da AMF</sub>

## Slide 9 · A IA por dentro: o modelo explica, o servidor calcula (0:45, termina em 5:10)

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

## Slide 10 · Por que não perguntar direto ao ChatGPT? (0:40, termina em 5:50)

> A crítica mais forte da banca. Fale olhando para os professores.

Por quatro motivos.

Contexto: a IA do Panela já recebe os saldos, o orçamento e as reservas, sem ninguém copiar e colar.

Conta: quem calcula é o servidor, e eu testei.

Ação: a sugestão vira reserva com um toque, e o acerto vira Pix.

Grupo: todos veem a mesma coisa; um chat é de uma pessoa só e se perde.

_[pausa]_ **O Panela usa a IA, não compete com ela.**

**Para passar ao próximo:** Vou mostrar ao vivo.

<sub>Palavras-chave: contexto · conta exata · vira ação · é do grupo · usa, não compete</sub>

## Slide 11 · Demo ao vivo: do orçamento ao Pix (2:20, termina em 8:10)

> Passo a passo completo no DEMO.md. Se um passo falhar, não insista mais de 10 segundos.

_[troque para o espelho do celular]_

_[1 · Início, não toque em nada]_ Este é o Alex. **O app abre dizendo que ele deve 120 reais e para quem.**

_[2 · toque na panela, depois na aba Plano]_ Na panela, o topo já diz quanto ele deve.

Na aba Plano, o que o grupo combinou antes: orçamento de 500 reais e reservas, cada uma com um responsável.

_[3 · Nova despesa: 45, Gelo]_ O Alex comprou o gelo: 45 reais.

Só pela descrição, o app escolhe a categoria e a reserva. Se errar, um toque desfaz.

_[4 · divisão igual, Salvar despesa]_ Divido igual, 15 para cada um.

Ao salvar, a panela passou de 80% do orçamento, e todo mundo recebe o aviso.

_[5 · aba Resumo, Entender as contas com IA]_ O topo mudou: agora o Alex deve 90. Quem fez essa conta foi o sistema.

Agora peço o resumo por IA. Na primeira vez, o app pede permissão à parte:

diz que é o Claude, da Anthropic, nos Estados Unidos, e o que é enviado. _[Permitir e continuar]_ Eu permito.

E o próprio app avisa que os valores exatos estão no acerto.

_[6 · Início, Copiar código Pix · NÃO toque em Já paguei]_ No Início, um toque e o código Pix sai com o valor e a chave da Bruna.

É só colar no banco. O Panela não movimenta dinheiro.

_[se algo falhar]_ Vou mostrar no print. _[tecla B; no fim, tecla V]_

**Para passar ao próximo:** _[volte aos slides]_ Agora, os resultados. Primeiro, os testes técnicos.

<sub>Palavras-chave: deve 120 e para quem · aba Plano: 500 e reservas · gelo, 45 · divido igual, alerta de 80% · deve 90, o sistema fez a conta · permissão da IA · Pix com o valor, não movimenta dinheiro</sub>

## Slide 12 · Antes das pessoas, os testes acharam defeitos reais (0:40, termina em 8:50)

Antes de chamar pessoas, testei o sistema.

São 20 casos de teste funcional da API, com o valor calculado à mão, e os 20 passaram.

São também 74 testes unitários no backend.

**Os testes acharam defeito de verdade:**

dividindo 100 reais por três, um centavo sumia;

e quem não era membro conseguia ler e mudar a panela.

Corrigi os dois antes do teste com pessoas.

No teste de carga, foram zero erros em quase 84 mil requisições.

**Para passar ao próximo:** Depois, vieram as pessoas.

<sub>Palavras-chave: 20 de 20 · 74 unitários · o centavo · quem não era membro · corrigi antes · zero erros, 84 mil</sub>

## Slide 13 · Como foi a avaliação com usuários (0:35, termina em 9:25)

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

## Slide 14 · Usabilidade acima da referência: SUS médio 82,3 (0:35, termina em 10:00)

**A média do SUS foi 82,3, nota A na escala de Sauro e Lewis.**

A referência é 68.

A mediana foi 87,5, e oito dos dez ficaram acima de 68.

O intervalo de confiança vai de 69,4 a 95,1.

A amostra é pequena e de conhecidos, então isso vale para esse grupo, sem generalizar.

O P9 deu 40: discordou até das frases positivas, o que parece escala lida ao contrário,

mas não dá para provar, então a nota ficou.

**Para passar ao próximo:** E nas tarefas?

<sub>Palavras-chave: 82,3 · nota A · referência 68 · mediana 87,5 · oito de dez · 69,4 a 95,1 · sem generalizar · P9, 40, ficou</sub>

## Slide 15 · 6 de 8 tarefas pelo critério prévio; 3 de 8 pelo estrito (0:35, termina em 10:35)

**Pelo critério definido antes, seis de oito tarefas passaram. Pelo critério estrito, só três.**

A diferença tem motivo:

na T2 e na T8, detalhe de digitação, como o nome exato da panela.

Na T7, no remoto, o código copiado no celular não podia ser colado no formulário do computador.

Mas a T3, planejar, e a T5, consultar o saldo, ficaram abaixo nas duas leituras.

Ali era problema de tela.

**Para passar ao próximo:** Começo pela T5.

<sub>Palavras-chave: seis de oito · três de oito · T2 e T8 digitação · T7 remoto · T3 e T5 abaixo nas duas · problema de tela</sub>

## Slide 16 · T5: a conta estava certa; a tela é que enganava (0:40, termina em 11:15)

> O achado mais importante do trabalho. Fale com calma.

O topo da panela mostrava "SUA PARTE: 150 reais", que é a parte da pessoa no total.

Mas as pessoas leram como dívida.

O P10 respondeu 150; o certo era 60 para a Bruna.

E o P10 concordou totalmente que estava claro quanto cada um deve.

_[pausa]_ **Achar que está claro não é ler certo. A conta estava certa; a tela é que enganava.**

_[aponte para o print da direita]_ Agora o topo diz "VOCÊ DEVE 60 reais", e o primeiro cartão é "Seu acerto", com o Pix de quem recebe.

**Para passar ao próximo:** E não foi só isso que mudou.

<sub>Palavras-chave: SUA PARTE 150 · leram como dívida · P10, certo era 60 · achar claro não é ler certo · VOCÊ DEVE · Seu acerto</sub>

## Slide 17 · O que mudou depois do feedback dos participantes (0:35, termina em 11:50)

O ciclo foi: testar, achar a causa e corrigir.

Na T3, o P10 preencheu o planejamento e saiu sem salvar, e o app não avisou.

Agora ele guarda o rascunho e pergunta antes de sair.

O P9 e o P6 marcaram 2011 e 1920 como data, e agora aparece um aviso.

O P6 pediu um tutorial, e virou um guia que acompanha a pessoa pelas telas no primeiro evento.

E o planejamento ganhou uma aba própria, a aba Plano.

**Tudo isso veio depois do teste e ainda não foi avaliado com usuários.**

**Para passar ao próximo:** E falando em permissão da IA: a LGPD.

<sub>Palavras-chave: testar, causa, corrigir · saiu sem salvar · rascunho · 2011 e 1920 · tutorial virou guia · aba Plano · depois do teste</sub>

## Slide 18 · LGPD: o serviço vai pelo contrato; a IA pede permissão à parte (0:35, termina em 12:25)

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

## Slide 19 · Trabalhos futuros (0:30, termina em 12:55)

O primeiro passo é testar de novo as melhorias, com mais gente, perfis variados e sessões observadas,

e acompanhar grupos reais num evento para medir conflito.

No produto, falta editar despesa e medir a leitura de cupom.

E tenho ideias novas com IA:

uma lista de compras sugerida a partir do planejamento,

e a nota fiscal com subdespesas, em que cada item do cupom fica separado dentro do total.

**Essas duas mandam mais dados para a IA, então antes eu revisaria a permissão e os testes.**

**Para passar ao próximo:** Para fechar, volto à pergunta.

<sub>Palavras-chave: testar de novo · grupos reais · editar despesa · cupom · lista de compras · nota com subdespesas · revisar a permissão</sub>

## Slide 20 · Fechamento (0:40, termina em 13:35)

> Decorar inteiro. Devagar.

Voltando à pergunta.

Os participantes perceberam com clareza o registro e os saldos:

nove de dez acharam claro quem pagou o quê,

e os dez acharam que o app ajudaria a organizar sem conversa paralela.

A percepção sobre o planejamento e a IA eu não medi, e a redução de conflito também não.

_[pausa]_ **O que mais aprendi é que transparência depende de como o número aparece, não só da conta estar certa.**

As limitações estão na tela, e eu assumo todas.

Obrigado.

**Para passar ao próximo:** _[cale, olhe para a banca e espere as perguntas]_

<sub>Palavras-chave: voltando à pergunta · nove de dez, dez de dez · não medi planejamento, IA, conflito · como o número aparece · assumo as limitações · obrigado</sub>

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

## Apêndice · Apoio: a IA errou algum valor?

> Pergunta provável do professor Rhauani.

Testei a exatidão dos valores em 60 cenários, em duas rodadas de 30.

Os 219 valores citados estavam certos, com tolerância de um centavo.

Na primeira rodada, dois resumos esqueceram uma pessoa; corrigi, e na segunda os 30 citaram todos.

**Isso mede só os valores: não mede tom nem clareza, e vale para o modelo testado.**

E essa correção não estava na versão que os participantes usaram.

<sub>Palavras-chave: 60 cenários, duas rodadas · 219 de 219 · dois esqueceram uma pessoa, corrigi · só valores · modelo testado</sub>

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

## Apêndice · Apoio: teste de carga

> Só se perguntarem sobre escalabilidade.

O teste de carga foi na VM da AMF, em 2 de novembro, só com leitura.

Fui de 5 a 200 clientes simultâneos: quase 84 mil requisições e zero erros.

A vazão parou perto de mil requisições por segundo a partir de 50 clientes, e o p95 subiu de uns 40 para 400 milissegundos.

**Cada cliente repetia sem pausa, então não equivale a uma pessoa usando o app.**

Escrita, IA e PDF ficaram fora, e o teto pode ser da VM, da rede ou do computador que gerou a carga.

<sub>Palavras-chave: VM da AMF, 02/11, leitura · 5 a 200 clientes · 84 mil, zero erros · teto perto de mil por segundo · não é uma pessoa</sub>
