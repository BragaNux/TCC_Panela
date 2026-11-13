# Material de estudo para as perguntas

Números, funcionamento do sistema e respostas mais longas. A fala dos slides está no `ROTEIRO.md`.

# PARTE 2: Os números de cor

Escreva esta tabela 3 vezes. Tampe a coluna da direita e tente lembrar.

| O quê | Número |
| :-- | :-- |
| Participantes | **10** (1 presencial, 9 remotas), de 29/10 a 03/11 |
| Mínimo previsto | 5 (Nielsen e Landauer, 1993) |
| SUS médio | **82,3**, nota **A** (Sauro e Lewis) |
| Referência do SUS | 68 |
| Mediana do SUS | 87,5 |
| Acima de 68 | 8 de 10 |
| Intervalo de confiança 95% | 69,4 a 95,1 |
| SUS sem o P9 | 86,9 (só análise complementar) |
| Tarefas, critério prévio | **6 de 8** (80% sem ajuda) |
| Tarefas, critério estrito | **3 de 8** |
| Abaixo nas duas leituras | T3 (planejar) e T5 (saldo): 7 de 10 cada |
| "Concluí" desmentidos | 8 |
| Percepção A (quem pagou o quê) | 9 de 10 concordam |
| Percepção B (sem conversa paralela) | 10 de 10 |
| Percepção C (responsabilidades) | 9 de 10 |
| Percepção D (cobrar é menos chato) | 8 de 10 |
| Testes funcionais | 20 de 20 casos; 91 de 91 verificações na Tabela 1 (29/10), 92 de 92 na execução de 05/11 |
| Testes unitários do backend | 79 |
| Testes do app | 300 (no texto) |
| Exatidão da IA | 60 cenários, 219 de 219 valores |
| Injeção de prompt | 8 de 8 barradas |
| Teste de carga | 0 erros em 83.951 requisições, até 200 clientes |
| Apps comparados | 6 (Splitwise, Tricount, Splid, Settle Up, Wanderlog e Panela) |
| Apps de orçamento (Alenazi e Sas) | 45 |
| Alerta de orçamento | em 80% e acima de 100% |
| Monografia | 67 páginas, 46 referências citadas |

---

# PARTE 3: Como funciona (para as perguntas)

Copie uma seção por vez. Depois, feche o caderno e explique em voz alta.

### 3.1 O sistema inteiro, em uma frase
O app (Flutter) chama a API (ASP.NET Core 8, em C#), que guarda tudo no
PostgreSQL. A API roda em Docker na VM da AMF, com HTTPS pelo Caddy e
certificado Let's Encrypt. Só a API fala com os serviços de fora.

### 3.2 Login e segurança
- **Cadastro:** nome, e-mail e senha, e o aceite dos Termos.
- **Senha:** nunca é guardada como texto. É guardado um hash BCrypt, um resumo
  que não dá para desfazer.
- **Login:** a API devolve um JWT, um "crachá" assinado pelo servidor (HMAC
  SHA-256), que vale 7 dias. O app manda esse crachá em todo pedido. Se alguém
  mexer no crachá, a assinatura não confere e a API recusa.
- **Login com Google:** o app pega um token do Google, e a API confere a
  assinatura com a biblioteca oficial do Google antes de entrar.
- **Esqueci a senha:** código de 6 dígitos por e-mail. Vale 15 minutos, aceita 5
  tentativas, e também é guardado com hash.
- **Permissão:** quem não é membro da panela não lê nem altera nada. Os testes
  PB-01 a PB-05 conferem isso.

### 3.3 Como o saldo é calculado
- **Saldo de cada pessoa:** o que ela pagou menos a parte dela nas despesas.
  Positivo, ela tem a receber; negativo, ela deve.
- **Exemplo da demo:** a Bruna pagou 300 e o Caio, 60. Dividindo por três, cada
  parte é 120. A Bruna recebe 180, o Caio deve 60 e o Alex deve 120.
- **O centavo:** 100 reais divididos por três dão 33,33 três vezes, e sobra 1
  centavo. Antes ele sumia; agora o centavo que sobra vai para quem pagou, e a
  soma sempre fecha. Esse defeito foi achado pelo teste FT-07.
- **Formas de dividir:** igual, por porcentagem, por valor fixo, ou só de quem
  pagou ("Dividir com a panela" desligado).

### 3.4 Como o acerto (quem paga quem) é calculado
- **O problema:** achar o menor número possível de transferências é NP-difícil
  (Verhoeff, 2004). Não existe jeito rápido de achar sempre o mínimo.
- **A solução:** uma heurística gulosa. Ela ordena devedores e credores e manda
  o maior devedor pagar o maior credor, repetindo até zerar.
- **Garantia:** com n pessoas, no máximo n menos 1 transferências, porque cada
  transferência zera pelo menos uma pessoa.
- **Cuidado:** a tela diz "O mínimo de transferências", mas a heurística não
  garante o mínimo. Se perguntarem: "É uma heurística; garante no máximo n menos
  1, mas não o mínimo exato. O texto da tela deveria dizer 'poucas
  transferências'."

### 3.5 Planejamento, reservas e alertas
- **Planejamento:** data, horário, local e orçamento total do evento.
- **Reserva:** uma parte do orçamento separada para um tipo de gasto, como
  bebida ou carne, com um responsável.
- **Previsto contra realizado:** cada despesa pode ser descontada de uma
  reserva, e o app mostra quanto já saiu.
- **Alerta:** quando uma despesa faz a reserva ou o orçamento passar de 80% ou de
  100%, todos recebem um aviso, uma vez só.
- **Onde fica:** na aba Plano da panela (desde 09/11).

### 3.6 O Pix
- **O que o app faz:** monta o "Pix copia e cola", o código BR Code do Banco
  Central, com a chave de quem recebe e o valor. A pessoa cola no app do banco.
- **O que o app não faz:** não movimenta dinheiro. Pagar dentro do app seria
  intermediação financeira, e por isso ficou fora (RF12, Won't Have).
- **Depois de pagar:** "Já paguei" registra o acerto, que conta como
  transferência, não como gasto.

### 3.7 Notificações
O Firebase Cloud Messaging, do Google, envia os avisos push: despesa nova,
convite, alerta de orçamento, fechamento da panela. O celular registra o
identificador dele depois do login.

### 3.8 A IA (versão curta)
Ver a Parte 4. A frase para lembrar: **a IA explica, o servidor
calcula.**

### 3.9 LGPD
- **Art. 33:** regra para dados que vão para fora do Brasil.
- **Inciso IX com o art. 7º, inciso V:** o que é necessário para o serviço
  funcionar entra como execução de contrato. Isso vale para o Google, o
  e-mail, o Firebase e o Photon.
- **Inciso VIII:** consentimento específico e em destaque. É o caso da IA, que
  é opcional e tem a folha "Antes de usar a IA".
- **Revogar:** em Perfil, "Uso de IA" (art. 8º, § 5º).
- **Sem permissão:** a API responde 428 e não envia nada.
- **Ressalvas:** não houve análise jurídica, e o inciso II (cláusulas
  contratuais) não foi documentado.

### 3.10 O SUS e como se calcula
- **O que é:** 10 frases, de 1 (discordo) a 5 (concordo). As ímpares são
  positivas e as pares, negativas.
- **Itens ímpares:** nota menos 1.
- **Itens pares:** 5 menos a nota.
- **Total:** soma tudo e multiplica por 2,5. Dá de 0 a 100.
- **Como ler:** a média de referência é 68 (Sauro e Lewis). 82,3 é nota A.
- **Atenção:** o SUS não é porcentagem.
- **Versão usada:** a traduzida e adaptada ao português por Lourenço, Carmona e
  Lopes (2022).

### 3.11 Critério prévio, estrito e o intervalo de confiança
- **Critério prévio:** definido antes do teste. A tarefa passa se 80% concluem
  sem ajuda.
- **Critério estrito:** criado depois, como análise de sensibilidade. Todo valor
  pedido precisa estar certo, como o nome exato da panela e a data. Mostra o
  pior caso honesto.
- **Intervalo de confiança de 95%:** com 10 pessoas, a média real do grupo pode
  estar entre 69,4 e 95,1. Foi calculado com a distribuição t (t = 2,262, 9
  graus de liberdade).

### 3.12 MoSCoW
- **Must Have:** planejamento (RF03), IA (RF07) e privacidade (RNF04).
- **Should Have:** relatórios (RF08) e notificações com Pix (RF09).
- **Could Have:** amizades (RF10).
- **Won't Have:** editar despesa (RF11) e pagar no app (RF12).

### 3.13 O que já existia e o que foi feito no TCC
- **Antes do TCC:** o backend com grupos, despesas, saldos, amizades, PDF e uma
  integração inicial com IA, e um protótipo em React Native.
- **No TCC:**
  - o app novo em Flutter;
  - o planejamento;
  - a IA ampliada (sugestões, cupom, categoria e proteções);
  - push, busca de local, termos e login Google;
  - as correções de segurança;
  - todos os testes e a avaliação com usuários.

---

# PARTE 4: Perguntas do professor de IA (Rhauani)

Copie as respostas. As frases em negrito são as que você precisa decorar.

**1. Que modelo você usou e por quê?**
> O Claude Haiku 5.5, da Anthropic, chamado pela API pelo backend.
> `[CONFIRME o seu motivo antes de decorar: por exemplo, ser o modelo menor e
> mais rápido da família, suficiente para textos curtos e com custo menor.]`
> O modelo pode ser trocado por uma variável de ambiente, sem mudar o código.

**2. Você treinou ou ajustou o modelo (fine-tuning)?**
> **Não.** Uso o modelo pronto. Os dados do grupo vão no próprio pedido, já
> calculados pelo servidor. É engenharia de prompt com contexto, não
> treinamento.

**3. Isso é RAG?**
> Não no sentido de busca em base de documentos. A API monta o contexto
> diretamente a partir do banco: saldos, nomes, orçamento e reservas da panela.
> Não há busca vetorial.

**4. E se a IA alucinar um valor?**
> **Por isso o modelo nunca faz a conta.** O resumo recebe os saldos prontos, e o
> app mostra "Texto gerado por IA" e avisa que os valores exatos estão no
> acerto. Eu medi: 60 cenários aleatórios, 219 valores citados, todos certos
> dentro de um centavo. O teste achou uma falha, quando ele esquecia uma pessoa
> com quatro devedores, e eu corrigi enviando até seis pessoas de cada lado.

**5. Como você mediu a qualidade da IA?**
> Medi só a exatidão dos valores do resumo, comparando cada valor em reais
> citado com o cálculo do sistema. Tom, clareza e utilidade do texto eu não
> medi, nem a leitura de cupom. Isso está como limitação e trabalho futuro.

**6. E injeção de prompt?**
> São três camadas:
> - **Filtro antes da chamada:** um filtro de expressões regulares barra pedidos
>   perigosos no nome e na descrição da panela. Ele é estreito, para não barrar
>   "bomba de chocolate".
> - **Instrução de sistema:** toda chamada diz que o texto do usuário é dado, não
>   ordem, e que pedido nocivo recebe uma palavra de recusa combinada.
> - **Recusa:** quando o modelo recusa, a API troca a resposta por um texto do
>   próprio sistema.
>
> Testei 8 tentativas escondidas no nome, na descrição e até na imagem de um
> cupom, e as 8 foram barradas.

**7. Por que isso surgiu?**
> Durante o desenvolvimento, alguém nomeou uma panela com um pedido para
> construir um explosivo. Esse texto iria como contexto para o modelo. Daí veio
> o filtro.

**8. Como a sugestão de reservas funciona?**
> O modelo devolve só JSON, com quantidade, unidade e preço unitário de cada
> item. O servidor confere o formato, multiplica, soma e escreve a conta na
> justificativa, por exemplo "2 noites x 450 = 900". Se a soma passa do
> orçamento, o servidor pede outra lista uma vez, dizendo quanto passou.

**9. Temperatura, tokens, parâmetros?**
> Usei limite baixo de tokens nos resumos, para manter o texto curto, e desliguei
> o raciocínio estendido do modelo, que gastaria esse limite antes do texto. A
> temperatura ficou no padrão da API. Nas respostas estruturadas, o formato é
> controlado pelo JSON e pela conferência do servidor.

**10. E os dados pessoais que vão para a IA?**
> - **O que vai:** os nomes, os saldos e o nome e a descrição da panela. Nas
>   sugestões, vão também as datas, o local e o orçamento. Na leitura de cupom
>   vai a foto, que fica só em memória.
> - **O que não vai nunca:** e-mail, senha e chave Pix.
> - **Permissão:** só depois da permissão em destaque, que pode ser retirada.

**11. Por que não um modelo local, rodando no celular ou na VM?**
> A VM tem 2 núcleos e 3 GB de RAM, sem GPU. Um modelo local com a qualidade
> necessária para ler cupom e escrever bem em português não caberia ali. É um
> caminho possível de trabalho futuro, porque resolveria a ida dos dados para
> fora do Brasil.

**12. A IA pode errar a categoria de uma despesa?**
> Pode. Por isso a escolha automática sempre aparece na tela e se desfaz com um
> toque. Primeiro o app tenta palavras-chave; só chama a IA quando não
> reconhece, como em "Posto Shell".

**13. Viés? Discriminação?**
> A IA não toma decisão sobre pessoas: não decide quem paga, não pontua
> ninguém. Ela só explica valores calculados por regra fixa. O risco de viés
> fica no texto, e a qualidade do texto eu não medi.

**14. O que você faria diferente na IA?**
> Mediria a qualidade do texto com os usuários, mediria a leitura de cupom com
> cupons reais e testaria outros modelos com o mesmo teste de exatidão, para
> comparar.

---

# PARTE 5: Perguntas gerais mais prováveis

Respostas completas estão no `PERGUNTAS.md`. Aqui, a frase-chave de cada uma.

| Pergunta | Frase-chave |
| :-- | :-- |
| Por que um app, se o Pix já existe? | "O Pix paga; o difícil é saber quanto e para quem. O Panela calcula e monta o código." |
| O que é original no trabalho? | "Juntar reservas com responsável e previsto contra realizado, Pix e IA, e avaliar com usuários." |
| Por que Flutter? | "Um código só para Android e iOS, com boa interface e desempenho." |
| Por que 10 pessoas é suficiente? | "Para avaliação formativa, cerca de cinco já revelam a maioria dos problemas. É descritivo, sem generalizar." |
| Por que critério estrito? | "Para ser honesto: o prévio não exigia todos os valores. O estrito mostra o pior caso." |
| E o P9? | "Parece escala lida ao contrário, mas não dá para provar. A nota ficou." |
| Passou pelo comitê de ética? | "Não. A resolução 510 não dispensa TCC, e eu registrei isso como limitação." Nunca diga "foi dispensado". |
| O app reduz conflito? | "Isso eu não medi. Medi a percepção. Para medir conflito, precisaria acompanhar grupos reais." |
| Funciona sem internet? | "Não. É uma limitação; os concorrentes funcionam." |
| E no iPhone? | "Testei só no Android. O Flutter compila para iOS, mas não testei." |
| Você usou IA no trabalho? | Pergunta 40 do `PERGUNTAS.md` e o último parágrafo da 3.2. |
| Por que não pagar pelo app? | "Seria intermediação financeira, com regras do Banco Central. Ficou fora." |
| Editar despesa? | "Não tem. Hoje apaga e lança de novo. É o RF11, trabalho futuro." |
| O mínimo de transferências? | "É heurística gulosa: no máximo n menos 1, não o mínimo exato." |

