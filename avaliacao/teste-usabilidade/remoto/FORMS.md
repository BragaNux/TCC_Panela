# Google Forms do teste remoto (copiar e colar)

Mesmos instrumentos da sessão presencial (P1): tarefas T1 a T8 com o texto
literal do kit, SUS na redação oficial e itens A a D. O que muda é que não há
moderador observando, por isso:

- a própria pessoa marca se conseguiu sozinha, com ajuda ou não conseguiu;
- T5, T6 e T7 têm uma pergunta de verificação (resposta, frase do resumo e
  código Pix colado);
- T1 a T4 e T8 são conferidas no servidor com `node conferir.mjs N`.

## Antes de montar

1. Suba o `panela.apk` no Google Drive. Compartilhamento: "Qualquer pessoa
   com o link". Esse link vai na mensagem e na seção 3.
2. No Forms, em Configurações:
   - **Respostas > Coletar endereços de e-mail: Não coletar** (anonimato);
   - **Limitar a 1 resposta: desligado** (senão exige login no Google);
   - **Apresentação > Mostrar barra de progresso: ligado**.
3. Cada seção abaixo vira uma **seção** do Forms (ícone "Adicionar seção").
   Entre colchetes está o tipo de pergunta. Marque como **obrigatória** o
   que diz (obrigatória).

---

## Título e descrição do formulário

**Título:** Avaliação do aplicativo Panela (TCC)

**Descrição:**
Obrigado por ajudar! Você vai usar o Panela, um app de dividir despesas entre
amigos, no seu celular Android, seguindo as tarefas deste formulário. Leva
cerca de 15 minutos. Quem está sendo avaliado é o aplicativo, não você.

---

## Seção 1: Termo de consentimento

**Descrição da seção** (cole o texto inteiro):

Você está sendo convidado(a) a participar de uma avaliação de usabilidade do
aplicativo Panela, parte do Trabalho de Conclusão de Curso de Brayan Martins
de Oliveira, do curso de Sistemas de Informação da Faculdade Antonio
Meneghetti (AMF), sob orientação do professor Fernando Emilio Puntel.

O que vai acontecer: você fará oito tarefas curtas no aplicativo, no seu
próprio celular, seguindo este formulário, e depois responderá a dois
questionários curtos e a três perguntas abertas. Leva cerca de 15 minutos.
Ninguém observa a sua tela. O servidor do aplicativo registra o que foi feito
na conta de teste (por exemplo, a panela criada e o horário), e isso é usado
só para conferir as tarefas. Os dados usados no aplicativo são fictícios:
não use nenhum dado seu de verdade.

Seus direitos: a participação é voluntária, sem pagamento nem custo. Você pode
desistir a qualquer momento, sem justificar e sem prejuízo. Não há respostas
certas ou erradas. Os riscos são mínimos, como cansaço ou desconforto ao não
conseguir concluir uma tarefa.

Seus dados: este formulário não coleta seu nome nem seu e-mail. Suas
respostas são identificadas apenas por um código (P2, P3 e assim por diante).
Não são coletados dados sensíveis e as informações são usadas exclusivamente
para fins acadêmicos deste trabalho, em conformidade com a Lei Geral de
Proteção de Dados (Lei nº 13.709/2018). Os resultados podem ser publicados
apenas de forma agregada ou anônima.

Em caso de dúvida, fale com o pesquisador: [SEU E-MAIL OU TELEFONE].

**Pergunta** [Múltipla escolha] (obrigatória):
Declaro que li e compreendi as informações acima e concordo em participar
voluntariamente desta avaliação.
- Li e concordo em participar
- Não concordo

Em "Não concordo", use "Ir para a seção com base na resposta" e mande para
**Enviar formulário**.

---

## Seção 2: Sobre você

1. **Seu código** [Lista suspensa] (obrigatória): P2, P3, P4, P5, P6.
   *Ajuda: "Está na mensagem que você recebeu (é o mesmo número do e-mail de acesso)."*
2. **Faixa etária** [Múltipla escolha] (obrigatória): até 20 / 21 a 25 / 26 a 30 / mais de 30
3. **Ocupação** [Múltipla escolha] (obrigatória): estuda / trabalha / os dois
4. **Já usou algum app de dividir despesas (Splitwise, Tricount ou outro)?**
   [Múltipla escolha] (obrigatória): não / sim (com "Outro" ligado para dizer qual)
5. **Em que situação você mais divide despesas?** [Múltipla escolha] (obrigatória):
   viagem / festa ou churrasco / moradia / faculdade / Outro
6. **Como vocês costumam acertar as contas hoje?** [Múltipla escolha] (obrigatória):
   Pix na hora / planilha / anotação no WhatsApp / de cabeça / Outro

---

## Seção 3: Antes de começar

**Descrição da seção:**
1. Instale o Panela pelo link: [LINK DO APK NO DRIVE]. O Android vai pedir
   para permitir a instalação de "fontes desconhecidas": é normal, o app é do
   próprio TCC.
2. Abra o app só quando a tarefa T1 pedir.
3. Faça as tarefas na ordem, uma de cada vez: leia a tarefa aqui, faça no app
   e volte para responder. Não precisa marcar tempo.
4. Se travar numa tarefa, tudo bem: marque "Não consegui" e siga para a
   próxima. Isso também ajuda a avaliação.

**Pergunta** [Horário] (obrigatória): **Que horas são agora?** (antes de começar)

---

## Seções 4 a 11: uma tarefa por seção

Em **cada** tarefa, depois do texto da tarefa (na descrição da seção), as
mesmas duas perguntas:

- **Como foi?** [Múltipla escolha] (obrigatória):
  Consegui sozinho(a) / Consegui, mas precisei pedir ajuda a alguém / Não consegui
- **Teve alguma dúvida ou dificuldade? Conte aqui.** [Parágrafo] (opcional)

### T1. Entrar no app
"Entre no Panela com o e-mail e a senha que vieram na mensagem."

### T2. Criar uma panela
"Você vai viajar com o Caio e a Duda. Crie uma panela chamada 'Viagem de fim
de semana' com os dois."

### T3. Planejar antes de gastar
"A viagem é no dia 14 de novembro. Antes dela, defina para essa panela um
orçamento total de R$ 600 e reserve R$ 200 para combustível."

### T4. Lançar uma despesa dividida
"Na panela 'Aniversário da Bruna', registre que você pagou R$ 90 de
decoração, dividido igualmente entre todos."

### T5. Consultar o saldo
"Agora descubra quanto você deve nessa panela e para quem."
+ pergunta extra [Resposta curta] (obrigatória): **Quanto você deve e para quem?**

### T6. Resumo da panela por IA
"Peça ao app um resumo das despesas dessa panela e leia o que ele diz."
+ pergunta extra [Parágrafo] (opcional): **Copie ou escreva uma frase do resumo.**

### T7. Pagar pelo Pix
"Você quer pagar o que deve à Bruna pelo Pix. Pegue no app o que precisa
para fazer esse pagamento." (Não precisa pagar nada de verdade.)
+ pergunta extra [Resposta curta] (opcional): **Cole aqui o que você copiou do app.**

### T8. Cadastrar sua chave Pix
"Para seus amigos conseguirem te pagar, cadastre a chave Pix 'alex@email.com'
no seu perfil." (Use exatamente essa chave, não uma sua.)

---

## Seção 12: Terminou as tarefas

**Pergunta** [Horário] (obrigatória): **Que horas são agora?**

---

## Seção 13: Escala de Usabilidade de Sistema (SUS)

**Descrição:** Pensando no aplicativo que você acabou de usar, marque o quanto
concorda com cada afirmação. Responda todas, mesmo que não tenha certeza.

**Pergunta** [Grade de múltipla escolha] (obrigatória, ligar "Exigir uma resposta em cada linha"):

Colunas: `1 Discordo completamente` · `2 Discordo` · `3 Neutro` · `4 Concordo` · `5 Concordo completamente`

Linhas:
1. Eu acho que gostaria de usar esse sistema com frequência.
2. Eu acho o sistema desnecessariamente complexo.
3. Eu achei o sistema fácil de usar.
4. Eu acho que precisaria de ajuda de uma pessoa com conhecimentos técnicos para usar o sistema.
5. Eu acho que as várias funções do sistema estão muito bem integradas.
6. Eu acho que o sistema apresenta muita inconsistência.
7. Eu imagino que as pessoas aprenderão como usar esse sistema rapidamente.
8. Eu achei o sistema atrapalhado de usar.
9. Eu me senti confiante ao usar o sistema.
10. Eu precisei aprender várias coisas novas antes de conseguir usar o sistema.

(Não mude a ordem nem o texto: o cálculo do SUS depende disso. Não ligue
"embaralhar linhas".)

---

## Seção 14: Sua percepção sobre organizar as contas do grupo

**Descrição:** Estas afirmações são deste estudo (não fazem parte da escala
anterior). Pense nas tarefas que você fez.

**Pergunta** [Grade de múltipla escolha] (obrigatória, uma resposta por linha):

Colunas: `1 Discordo totalmente` · `2 Discordo` · `3 Neutro` · `4 Concordo` · `5 Concordo totalmente`

Linhas:
- A. Ficou claro para mim quem pagou o quê e quanto cada pessoa deve na panela.
- B. O aplicativo facilitaria organizar as despesas do grupo sem conversas paralelas (WhatsApp, planilha, anotações).
- C. Ficou claro o que era responsabilidade minha e o que era dos outros participantes.
- D. Cobrar ou ser cobrado pelo aplicativo pareceria menos desconfortável do que fazer isso diretamente com a pessoa.

---

## Seção 15: Para terminar

Três perguntas [Parágrafo] (obrigatórias):
1. O que mais te ajudou durante as tarefas?
2. O que mais te confundiu ou incomodou?
3. O que você mudaria ou acrescentaria no aplicativo?

**Mensagem de confirmação** (Configurações > Apresentação):
Obrigado! Suas respostas ajudam muito no TCC. Pode desinstalar o app quando quiser.

---

## Depois das respostas

1. Com a VPN ligada: `node avaliacao/teste-usabilidade/remoto/conferir.mjs 2 3 4 5 6`.
   Ele gera `conferencia.md` com o que cada conta fez e os horários.
2. Exporte as respostas do Forms (Respostas > ícone de planilha > baixar CSV)
   e me passe. Eu monto as linhas P2 em diante no `registro-sessoes.csv`:
   - sozinho = S, com ajuda = A, não consegui = N;
   - se a pessoa marcou "consegui" mas a conferência não confirma, fica
     anotado.
