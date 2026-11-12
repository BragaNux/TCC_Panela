# Roteiro da demo ao vivo (slide 10, 2:00)

Revisado em 2026-11-09 (APK 1.2.0, com a aba Plano; o backend é o de 07/11, que foi ao ar
em 07/11, com a permissão da IA, o guia do primeiro evento e os "Primeiros
passos"). A demo é o slide 10 dos slides (reestruturados em 12/11) (fala no `CADERNO.md`) e segue a
conta: **antes** (planejar), **durante** (lançar e dividir) e **depois**
(entender e acertar). O objetivo é mostrar, na prática, a resposta do apêndice G (por que não o ChatGPT):
a IA já sabe o que o grupo gastou, a conta é do sistema, e o acerto vira Pix.
De quebra, mostra a folha "Antes de usar a IA" que o slide 4 (justificativa) e o apêndice de LGPD citam.

Tudo com dados fictícios: o Alex, a Bruna e o Caio no "Aniversário da Bruna", o
mesmo cenário do teste de usabilidade (`panela-app/scripts/teste-usabilidade.mjs`).

## Onde rodar

### Opção A (recomendada): celular real, servidor da AMF
- App: o APK 1.2.0 de 09/11 (`Desktop/panela-apk/panela.apk`, com a aba Plano), apontando para
  `https://api.panela.host:9443`.
- Vantagem: é o sistema real; o push chega no celular.
- Depende de: internet no celular (usar **dados móveis**, não o Wi-Fi da sala)
  e a VM no ar.
- Deploy feito em 07/11: o servidor já exige a permissão da IA (sem ela, a
  rota responde 428). **O APK de 31/10 não tem a folha de consentimento e
  recebe 428 na IA**: confira que o celular da demo está com o 1.2.0 (Perfil
  mostra "Como usar o Panela" com o guia).

### Opção B: emulador no notebook, backend local
- `panela-app/docker-compose.dev.yml` e `node scripts/teste-usabilidade.mjs
  reset` (zera o banco `panela_teste` e recria o cenário com
  `participante@panela.test` / `teste123`).
- Vantagem: roda o código mais novo, mesmo sem deploy.
- Depende de: Docker Desktop aberto; internet no notebook para a IA e o push.
- Armadilha conhecida: o Steam ocupa `127.0.0.1:8080`, então o `10.0.2.2` do
  emulador cai nele. Gerar o APK de dev com
  `--dart-define=PANELA_API_URL=http://<IP do PC>:8080` ou fechar o Steam.

## O cenário (o que a preparação cria)
- Você é o **Alex Souza**. Panela "Aniversário da Bruna", criada pela Bruna,
  com Alex, Bruna e Caio.
- Despesas: "Bolo e salgados" R$ 300,00 (Bruna) e "Refrigerantes" R$ 60,00
  (Caio). Parte de cada um: R$ 120,00.
- Resultado: **Alex deve R$ 120,00 à Bruna**. A Bruna tem chave Pix; o Alex não.
- O script **não cria planejamento**: ele é montado à mão (abaixo).
- O print `consentimento-ia.jpg` (TCC, Figura 10) é exatamente esse estado:
  total R$ 360,00 e "VOCÊ DEVE R$ 120,00".

## Preparação

### Na semana (com calma)
- [ ] Decidir A ou B. Para A, instalar o APK 1.2.0 no celular da demo (o
      deploy do servidor já saiu em 07/11).
- [ ] **Conta da demo na opção A.** Uma conta nova por ensaio, porque no
      servidor não há reset. Em `panela-app/`, no PowerShell:
      `$env:PANELA_API="https://api.panela.host:9443"; node scripts/teste-usabilidade.mjs servidor 16`
      Cria `p16@panela.test` / `teste123` (Alex) e `bruna.p16@panela.test`,
      `caio.p16@panela.test`, `duda.p16@panela.test`. Para o segundo ensaio,
      `servidor 17`; para o dia, `servidor 18`. Isso grava no banco de produção:
      rodar só com a sua decisão, **depois do deploy** (a coleta já fechou
      em 07/11).
- [ ] **Chaves rotacionadas em 12/11:** depois de trocar a chave da Anthropic e
      a do Firebase, conferir num ensaio que a VM recebeu as novas (gerar um
      resumo por IA e receber um push).
- [ ] **Espelhamento:** testar no projetor da sala, se possível. Com cabo USB, o
      `scrcpy` (gratuito) espelha o Android no notebook sem depender de rede.
- [ ] **Vídeo do plano B:** gravar a tela do celular num ensaio completo que deu
      certo (gravador de tela do Android) e deixar o arquivo no notebook:
      `[VÍDEO A GRAVAR: demo_completa.mp4]`. Não precisa ir para o git.
- [ ] Fontes Archivo e Space Grotesk instaladas no notebook (para os slides).
- [ ] Conferir que as imagens de `TCC_Final/Imagens/app/` estão no notebook da
      apresentação (o plano B dos slides depende delas, por caminho relativo).

### No dia (até 30 minutos antes; você é o último, às 21:00)
- [ ] Celular carregado, brilho no máximo, notificações dos outros apps
      silenciadas e as do Panela ligadas (o push do passo 4 precisa aparecer).
- [ ] Dados móveis ligados (opção A) ou Docker no ar e `reset` rodado (opção B).
- [ ] Entrar com a conta do Alex (`p18@panela.test` na opção A;
      `participante@panela.test` na B). Depois de um `reset`, sempre sair e
      entrar de novo: os usuários ganham IDs novos.
- [ ] **Boas-vindas da primeira entrada:** aparece uma vez por conta, com
      "Criar com o guia", "Só ver como funciona" e "Agora não". Toque em
      "Agora não" agora, para não aparecer na demo. (O guia nas telas, de
      07/11, cria uma panela de verdade; se quiser mostrar, abra por Perfil >
      Como usar o Panela e saia em "Sair do guia" depois de 2 ou 3 passos.)
- [ ] `[CONFERIR NO ENSAIO]` Se o app pedir o aceite da versão nova dos Termos
      (05/11), aceitar agora.
- [ ] Montar o planejamento (como Alex): panela "Aniversário da Bruna", aba
      Resumo, "Planejar esta panela".
  - Evento: "Do que se trata" (uma frase curta), data **futura** (senão aparece
    o aviso "Essa data já passou"), local (sugestão do OpenStreetMap ou texto
    livre) e **"Orçamento total" R$ 500,00**.
  - Reserva "Decoração", R$ 90,00, responsável Bruna.
  - Reserva "Gelo", categoria Bebida, **R$ 100,00**, responsável Alex (Você).
    Com R$ 100, o gelo de R$ 45 fica em 45% da reserva e só o alerta do
    orçamento dispara. (Com R$ 50, a reserva passaria de 80% junto e poderiam
    aparecer dois avisos.)
  - "Salvar planejamento". Não tocar em "Sugerir itens com IA".
- [ ] **"Primeiros passos":** o Alex não tem chave Pix, então o cartão aparece
      na panela ("3 de 4", depois do planejamento salvo). Tocar em "Ocultar os
      primeiros passos", no pé do cartão, para a aba Resumo abrir com "Seu
      acerto". (Se preferir mostrar, cite em uma frase no passo 2.)
- [ ] **Teste da IA e depois retirar a permissão.** Aba Resumo, "Entender as
      contas com IA": aparece a folha "Antes de usar a IA"; "Permitir e
      continuar"; o resumo sai; fechar. Depois, **Perfil, "Uso de IA", "Retirar
      permissão"**. Assim a folha aparece de novo, ao vivo, no passo 5.
      `[CONFERIR NO ENSAIO]` que, depois de retirar, a folha volta a aparecer.
      (Pelo código, sim: retirar zera a permissão da sessão, e o próximo pedido
      de IA abre a folha de novo.)
- [ ] **Não lançar despesa nenhuma:** o alerta do passo 4 depende de o gasto
      estar em R$ 360,00.
- [ ] Voltar para o **Início** e deixar o app parado ali.
- [ ] Slides abertos no slide 10 (e o contador zerado com Z antes de começar); o espelho do celular pronto em outra janela.

Conta da demo (regra do backend): a panela está em R$ 360,00 de R$ 500,00 (72%).
O gelo de R$ 45,00 leva a R$ 405,00 (81%), cruza 80% e dispara o alerta para os
três. Depois do gelo, a parte de cada um vira R$ 135,00: o Alex fica devendo
R$ 90,00 à Bruna, e o Caio, R$ 75,00 à Bruna.

## Os 6 passos (2:00 com a troca de tela; revisado em 12/11)

| # | Momento | Passo | Tempo | Acumulado na demo | Cronômetro geral |
| :-- | :-- | :-- | --: | --: | --: |
| | | Troca para o espelho do celular | 0:10 | 0:10 | 6:40 |
| 1 | Abertura | Início: quanto devo e para quem | 0:15 | 0:25 | 6:55 |
| 2 | Antes | Panela e aba Plano | 0:20 | 0:45 | 7:15 |
| 3 | Durante | Nova despesa "Gelo", R$ 45 | 0:20 | 1:05 | 7:35 |
| 4 | Durante | Divisão igual e alerta de 80% | 0:10 | 1:15 | 7:45 |
| 5 | Depois | Seu acerto, permissão da IA e resumo | 0:35 | 1:50 | 8:20 |
| 6 | Depois | Código Pix com o valor | 0:10 | 2:00 | 8:30 |

**Se atrasar:** cortar o passo 4 (falar do alerta em uma frase) e, no passo 2,
mostrar só o orçamento, sem as reservas. **Se estiver adiantado:** usar a
extensão do fim.

### 1. Início: quanto devo e para quem (0:15)
- **Tocar:** nada. Apontar o saldo e o cartão "Pagar Bruna Lima".
- **Falar:** "Este é o Alex. O app abre dizendo que ele deve 120 reais e para
  quem."
- **Deve aparecer:** "Você deve R$ 120,00"; em "Resolver agora", "Pagar Bruna
  Lima" com "Copiar código Pix" e "Já paguei".

### 2. Antes: panela e aba Plano (0:20)
- **Tocar:** panela "Aniversário da Bruna" (aba Resumo), depois a aba
  **Plano** (desde o APK 1.2.0; o cartão "Orçamento" também leva para ela).
- **Falar:** "Na panela, o topo já diz quanto ele deve, descontado o que pagou.
  Antes de gastar, o grupo combinou: orçamento de 500 reais e reservas, cada uma
  com um responsável."
- **Deve aparecer:** na panela, "VOCÊ DEVE R$ 120,00" e o cartão "Seu acerto";
  na aba Plano, "Orçamento" R$ 360,00 de R$ 500,00, o cartão "Evento" e as
  reservas "Decoração" e "Gelo" com o responsável.

### 3. Durante: nova despesa "Gelo" (0:20)
- **Tocar:** "Nova despesa" (a barra de baixo aparece em todas as abas), valor **45**, descrição **Gelo**.
- **Falar:** "O Alex comprou o gelo: 45 reais. Só pela descrição, o app escolhe
  a categoria e a reserva. Se errar, um toque desfaz."
- **Deve aparecer:** categoria Bebida marcada; em "Descontar de uma reserva", a
  reserva "Gelo" marcada e a frase "Escolhida pela descrição. Toque na reserva
  pra desfazer." `[CONFERIR NO ENSAIO]` que "gelo" casa com a reserva e a
  categoria.
- **Depende de:** nada externo. São as palavras-chave do próprio app; com a
  permissão da IA retirada, a categoria automática não chama a IA, e não
  precisa.

### 4. Durante: divisão e alerta (0:10)
- **Tocar:** em "Como dividir", mostrar as opções e deixar a divisão igual;
  "Salvar despesa".
- **Falar:** "Divido igual, 15 para cada um. Ao salvar, a panela passou de 80%
  do orçamento, e todo mundo recebe o aviso."
- **Deve aparecer:** R$ 15,00 por pessoa; aviso de despesa salva; push
  "Orçamento quase no limite" (R$ 405,00 de R$ 500,00). O push pode levar alguns
  segundos: não esperar parado, seguir e apontar quando chegar.

### 5. Depois: seu acerto, permissão da IA e resumo (0:35)
- **Tocar:** aba Resumo, mostrar "Seu acerto"; tocar "Entender as contas com
  IA"; na folha "Antes de usar a IA", tocar **"Permitir e continuar"**; o resumo
  é gerado.
- **Falar:** "O topo mudou: agora o Alex deve 90. Quem fez essa conta foi o
  sistema. Agora peço o resumo por IA. Na primeira vez, o app pede permissão à
  parte para usar a IA: diz que é o Claude, da Anthropic, nos Estados Unidos, e
  o que é enviado. Eu permito. E a IA explica o saldo novo, que já conta o gelo
  que acabei de lançar, sem eu digitar nada. E o próprio app avisa que os
  valores exatos estão no acerto."
- **Cuidado:** o resumo recebe o nome da panela e os saldos, não a lista de
  despesas. Se o texto não citar o gelo, está certo assim: não diga que a IA
  "sabe do gelo".
- **Deve aparecer:** "VOCÊ DEVE R$ 90,00" e, em "Seu acerto", "Você deve para
  Bruna Lima R$ 90,00"; a folha "Antes de usar a IA" com "O que é enviado"; o
  resumo e o aviso "Texto gerado por IA".
- **Depende de:** IA (internet e chave) e do backend novo. Se o resumo passar de
  uns 10 s, fechar e mostrar o print (plano B, slide "Depois").

### 6. Depois: código Pix (0:10)
- **Tocar:** aba Saldo (Início), "Copiar código Pix" em "Pagar Bruna Lima".
  **Não** tocar "Já paguei": registra o acerto e muda o cenário.
- **Falar:** "No Início, um toque e o código Pix sai com o valor e a chave da
  Bruna. É só colar no banco. O Panela não movimenta dinheiro. Agora, os
  resultados."
- **Deve aparecer:** o aviso de código Pix de R$ 90,00 para Bruna Lima copiado.
- Observação: o botão "Ver o Pix de Bruna", no cartão "Seu acerto", abre a ficha
  da Bruna com a chave para copiar; o código com o valor sai do Início. Por isso
  o passo 6 é no Início.

Voltar aos slides (seta para o slide 11, resultados).

### Extensão, se estiver adiantado
- **"Sair sem salvar?" ao vivo (mais 0:20).** Panela, cartão "Orçamento",
  "Editar planejamento", mudar um campo do evento e tocar no X. Deve aparecer
  "Sair sem salvar?" com "Continuar planejando", "Sair e terminar depois" e
  "Descartar o que preenchi". Tocar **"Descartar o que preenchi"**, para não
  deixar rascunho. `[ENSAIAR ANTES]` Conferir que a edição mostra o diálogo e que
  descartar mantém o planejamento salvo; se houver dúvida, não fazer ao vivo e
  mostrar o apêndice M (melhorias).

## Se a versão no ar for a antiga
O deploy saiu em 07/11, então isto só vale se o celular ainda estiver com o APK
de 31/10 (aí a IA nem funciona, por causa do 428). O APK do teste mostra "SUA PARTE" no topo,
não tem "Seu acerto", nem "Sair sem salvar?", nem a folha da IA. Então:
- prefira a **opção B** (roda o código novo);
- se tiver que usar a A: no passo 2, não comentar o topo; no passo 5, mostrar
  "Acerto sugerido" e dizer "na versão nova, o seu acerto fica no topo"; a folha
  da IA, mostrar no apêndice de LGPD (que tem o print); não fazer a extensão.

## Plano B
Regra: se um passo falhar, não insistir mais de 10 segundos. Dizer "vou mostrar
no print" e seguir.

**Nos slides:** tecla **B** abre o apêndice do `slides.html`; tecla **V** volta
aos resultados (slide 11) quando terminar.

| Passo | Falha provável | Mostrar (apêndice do `slides.html`) |
| :-- | :-- | :-- |
| 1 | App não carrega (API ou rede) | "Plano B, Depois": `inicio` |
| 2 | API fora | "Plano B, Antes": `planejar-evento`, `sugestoes-ia`, `planejamento` |
| 3 | API fora | "Plano B, Durante": `nova-despesa` |
| 4 | Push atrasado | Não há print do push: dizer que o alerta chega a todos quando o gasto cruza 80% e quando passa de 100% |
| 5 | Folha não aparece, 428 ou IA lenta | "Plano B, Depois": `panela-resumo`, `consentimento-ia` e `resumo-ia` |
| 6 | API fora | "Plano B, Depois": `inicio` ("Copiar código Pix") |

Os prints são de outros momentos do mesmo cenário (orçamento R$ 600, Alex
devendo R$ 60; o da folha da IA, com o Alex devendo R$ 120): diga "num exemplo
parecido".

**Plano B geral** (sem rede, sem servidor ou sem espelho): passar o vídeo do
ensaio (`[VÍDEO A GRAVAR: demo_completa.mp4]`) narrando por cima, no mesmo tempo.
Sem vídeo, os três slides do plano B, 0:50 cada.

## O que nunca fazer ao vivo
- Ler cupom com a câmera (depende de luz, foco e rede). Fica para as perguntas.
- Cadastro novo, digitação longa (só "Gelo" e "45").
- "Sugerir itens com IA" dentro dos 2:40 (leva segundos; fica para as perguntas).
- "Agora não" na folha da IA (o resumo não sai).
- "Já paguei" no passo 6.
- Mostrar qualquer conta que não seja do cenário fictício.

## Depois da apresentação
- Opção B: `node scripts/teste-usabilidade.mjs voltar` religa a API no banco de
  desenvolvimento.
- Opção A: as contas p16 a p18 ficam no servidor como contas de teste. O TCC
  (3.8, cuidados éticos) diz que as contas de teste serão apagadas depois da
  defesa e da entrega da versão final; faz sentido apagar as da demo junto. Até
  lá, elas seguem com `teste123`: se quiser, troque a senha depois do dia, como
  foi feito com as contas dos participantes ao fim da coleta. Mexer no servidor
  é decisão sua.
