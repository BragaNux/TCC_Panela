# Roteiro da demo ao vivo (slide 8, 2:45)

Revisado em 2026-11-02. A demo é o slide 8 do `ROTEIRO.md` e segue a conta:
**antes** (planejar), **durante** (lançar e dividir) e **depois** (entender
e acertar). O objetivo é mostrar, na prática, a resposta do slide 7: a IA já
sabe o que o grupo gastou, a conta é do sistema e o acerto vira Pix.

Tudo com dados fictícios: o Alex, a Bruna e o Caio no "Aniversário da Bruna",
o mesmo cenário do teste de usabilidade (`panela-app/scripts/teste-usabilidade.mjs`).

## Onde rodar: escolher uma opção na semana da defesa

### Opção A (recomendada): celular real, servidor da AMF
- App: o APK publicado, apontando para `https://api.panela.host:9443`.
- Vantagem: é o sistema real, o mesmo do teste com usuários; o push chega no
  celular.
- Depende de: internet no celular (usar **dados móveis**, não o Wi-Fi da sala)
  e a VM no ar.
- **Só mostra as melhorias** (VOCÊ DEVE, "Seu acerto", "Sair sem salvar?") se
  elas tiverem sido publicadas depois do fim da coleta. `[AJUSTAR NO DIA]`
  Em 02/11 estavam só no código. Se não estiverem publicadas, ver "Se a versão
  publicada ainda for a antiga", abaixo.

### Opção B: emulador no notebook, backend local
- `panela-app/docker-compose.dev.yml` + `node scripts/teste-usabilidade.mjs
  reset` (zera o banco `panela_teste` e recria o cenário com
  `participante@panela.test` / `teste123`).
- Vantagem: roda o código mais novo, mesmo sem deploy.
- Depende de: Docker Desktop aberto; internet no notebook para a IA e o push.
- Armadilha conhecida (`.claude/STATUS.md`): o Steam ocupa `127.0.0.1:8080`,
  então o `10.0.2.2` do emulador cai nele. Gerar o APK de dev com
  `--dart-define=PANELA_API_URL=http://<IP do PC>:8080` ou fechar o Steam.

## O cenário (o que a preparação cria)
- Você é o **Alex Souza**. Panela "Aniversário da Bruna", criada pela Bruna,
  com Alex, Bruna e Caio.
- Despesas: "Bolo e salgados" R$ 300,00 (Bruna) e "Refrigerantes" R$ 60,00
  (Caio). Parte de cada um: R$ 120,00.
- Resultado: **Alex deve R$ 120,00 à Bruna**. A Bruna tem chave Pix; o Alex
  não.
- O script **não cria planejamento**: ele é montado à mão (abaixo).

## Preparação

### Na semana (com calma)
- [ ] Decidir A ou B. Para A, confirmar com você mesmo que o deploy das
      melhorias foi feito (decisão sua; mexer no servidor exige o seu OK).
- [ ] **Conta da demo na opção A.** Uma conta nova por ensaio, porque no
      servidor não há reset. Em `panela-app/`, no PowerShell:
      `$env:PANELA_API="https://api.panela.host:9443"; node scripts/teste-usabilidade.mjs servidor 16`
      Cria `p16@panela.test` / `teste123` (Alex) e `bruna.p16@panela.test`,
      `caio.p16@panela.test`, `duda.p16@panela.test`. As contas p1 a p15 que
      já existem são mantidas como estão (o script só avisa). Para o segundo
      ensaio, `servidor 17`; para o dia, `servidor 18`. Isso grava no banco de
      produção: rodar só com a sua decisão e depois do fim da coleta.
      `[CONFERIR]` Se alguma conta de p1 a p15 ainda não existir, o script
      também a cria; não atrapalha, mas fica no banco.
- [ ] **Chaves rotacionadas antes de 13/11:** depois de trocar a chave da
      Anthropic e a do Firebase, conferir que a VM recebeu as novas (gerar um
      resumo por IA e receber um push num ensaio).
- [ ] **Espelhamento:** testar no projetor da sala, se possível. Com cabo USB,
      o `scrcpy` (gratuito) espelha o Android no notebook sem depender de rede.
      Sem ele, usar o espelhamento do próprio notebook ou do projetor.
- [ ] **Vídeo do plano B:** gravar a tela do celular num ensaio completo que
      deu certo (gravador de tela do Android) e deixar o arquivo no notebook:
      `[VÍDEO A GRAVAR: demo_completa.mp4]`. Não precisa ir para o git.
- [ ] Fontes Archivo e Space Grotesk instaladas no notebook (para os slides).
- [ ] Imagens de `TCC_Final/Imagens/app/` versionadas no git (em 02/11 a pasta
      estava fora do controle de versão); sem elas, o plano B dos slides fica
      vazio em outra máquina.

### No dia (até 30 minutos antes)
- [ ] Celular carregado, brilho no máximo, **não perturbe desligado**,
      notificações do Panela ligadas, outras notificações silenciadas.
- [ ] Dados móveis ligados (opção A) ou Docker no ar e `reset` rodado (opção B).
- [ ] Entrar com a conta do Alex (`p18@panela.test` na opção A;
      `participante@panela.test` na B). Depois de um `reset`, sempre sair e
      entrar de novo: os usuários ganham IDs novos.
- [ ] Montar o planejamento (como Alex): panela "Aniversário da Bruna", aba
      Resumo, "Planejar esta panela".
  - Evento: "Do que se trata" (uma frase curta), data **futura**, local
    (sugestão do OpenStreetMap ou texto livre) e **"Orçamento total"
    R$ 500,00**.
  - Reserva "Decoração", R$ 90,00, responsável Bruna.
  - Reserva "Gelo", categoria Bebida, R$ 50,00, responsável Alex (Você).
  - "Salvar planejamento". Não tocar em "Sugerir itens com IA" agora.
- [ ] Teste da IA: aba Resumo, "Entender as contas com IA", gerar e fechar.
      **Não lançar despesa nenhuma**: o alerta do passo 4 depende de o gasto
      estar em R$ 360,00.
- [ ] Voltar para o **Início** e deixar o app parado ali.
- [ ] Slides abertos no slide 8; o espelho do celular pronto em outra janela.

Conta do alerta (regra do backend): a panela está em R$ 360,00 de R$ 500,00
(72%). O gelo de R$ 45,00 leva a R$ 405,00 (81%), cruza 80% e dispara o alerta
para os três. Depois do gelo, a parte de cada um vira R$ 135,00: o Alex fica
devendo R$ 90,00 à Bruna e o Caio, R$ 75,00 à Bruna.

## Os 6 passos (2:45 com a troca de tela)

| # | Momento | Passo | Tempo | Acumulado na demo | Cronômetro geral |
| :-- | :-- | :-- | --: | --: | --: |
| | | Troca para o espelho do celular | 0:15 | 0:15 | 5:10 |
| 1 | Abertura | Início: quanto devo e para quem | 0:15 | 0:30 | 5:25 |
| 2 | Antes | Panela e planejamento | 0:35 | 1:05 | 6:00 |
| 3 | Durante | Nova despesa "Gelo", R$ 45 | 0:25 | 1:30 | 6:25 |
| 4 | Durante | Divisão igual e alerta de 80% | 0:20 | 1:50 | 6:45 |
| 5 | Depois | Seu acerto, acerto sugerido e IA | 0:40 | 2:30 | 7:25 |
| 6 | Depois | Código Pix com o valor | 0:15 | 2:45 | 7:40 |

**Se atrasar:** cortar o passo 4 (falar do alerta em uma frase) e, no passo 2,
mostrar só o orçamento, sem as reservas. **Se estiver adiantado:** usar uma
das extensões do fim.

### 1. Início: quanto devo e para quem (0:15)
- **Tocar:** nada. Apontar o saldo e o cartão "Pagar Bruna Lima".
- **Falar:** "Este é o Alex. O app abre dizendo que ele deve R$ 120 e para quem."
- **Deve aparecer:** saldo −R$ 120,00; "Você deve R$ 120,00"; em "Resolver
  agora", "Pagar Bruna Lima" com "Copiar código Pix" e "Já paguei".

### 2. Antes: panela e planejamento (0:35)
- **Tocar:** panela "Aniversário da Bruna" (aba Resumo) → cartão "Orçamento"
  → tela "Planejamento".
- **Falar:** "No topo da panela, o que ele deve, já descontado o que ele pagou.
  Antes de gastar, o grupo combina: orçamento de R$ 500 e reservas por tipo
  de gasto, cada uma com um responsável. É o achado de Gneezy virando tela."
- **Deve aparecer:** na panela, "VOCÊ DEVE R$ 120,00" e o cartão "Seu acerto";
  no planejamento, PLANEJADO R$ 500,00 e REALIZADO R$ 360,00, o cartão
  "Evento" e as reservas "Decoração" e "Gelo" com o responsável.

### 3. Durante: nova despesa "Gelo" (0:25)
- **Tocar:** voltar à panela → "Nova despesa" → valor **45** → descrição
  **Gelo**.
- **Falar:** "O Alex comprou o gelo. Só pela descrição, o app escolhe a
  categoria e a reserva; se errar, um toque desfaz. Se a palavra for
  desconhecida, quem sugere é a IA."
- **Deve aparecer:** categoria Bebida marcada; em "Descontar de uma reserva",
  a reserva "Gelo" marcada e a frase "Escolhida pela descrição. Toque na
  reserva pra desfazer." `[CONFERIR NO ENSAIO]` que "gelo" casa com a reserva
  "Gelo" e a categoria Bebida.
- **Depende de:** nada externo (palavras-chave do próprio app).

### 4. Durante: divisão e alerta (0:20)
- **Tocar:** em "Como dividir", mostrar as opções e deixar a divisão igual →
  "Salvar despesa".
- **Falar:** "Divido igual, R$ 15 para cada um; podia ser por porcentagem,
  valor fixo ou só de quem pagou. Ao salvar, a panela passou de 80% do
  orçamento, e todo mundo recebe o aviso."
- **Deve aparecer:** R$ 15,00 por pessoa; aviso de despesa salva; push
  "Orçamento quase no limite" (81%, R$ 405,00 de R$ 500,00). O push pode levar
  alguns segundos: não esperar parado, seguir e apontar quando chegar.

### 5. Depois: seu acerto, acerto sugerido e IA (0:40)
- **Tocar:** aba Resumo → mostrar "Seu acerto" e "Acerto sugerido" →
  "Entender as contas com IA" → gerar (ou "Gerar de novo").
- **Falar:** "O topo já mudou: agora o Alex deve R$ 90. Quem fez a conta foi o
  sistema, com poucas transferências para zerar a panela. A IA só explica, e
  já com o gelo que acabei de lançar, sem eu digitar nada. E o próprio app
  avisa que os valores exatos estão no acerto."
- **Deve aparecer:** "VOCÊ DEVE R$ 90,00"; no acerto, Alex → Bruna R$ 90,00 e
  Caio → Bruna R$ 75,00; a folha "Resumo da panela" e o aviso "Texto gerado
  por IA. Os valores exatos estão no "Acerto sugerido"."
- **Depende de:** IA (internet e chave). Se passar de uns 10 s, fechar a folha
  e mostrar o print (plano B, slide "Depois").

### 6. Depois: código Pix (0:15)
- **Tocar:** aba Saldo (Início) → "Copiar código Pix" em "Pagar Bruna Lima".
  **Não** tocar "Já paguei": registra o acerto e muda o cenário.
- **Falar:** "Um toque e o código Pix copia e cola sai com o valor e a chave da
  Bruna. É só colar no banco. O Panela não movimenta dinheiro."
- **Deve aparecer:** saldo −R$ 90,00 e o aviso de código Pix de R$ 90,00 para
  Bruna Lima copiado.

Voltar aos slides (seta para o slide 9).

### Extensões, se estiver adiantado
- **"Sair sem salvar?" ao vivo (+0:20).** Panela → cartão "Orçamento" →
  "Editar planejamento" → mudar um campo do evento → tocar no X. Deve aparecer
  "Sair sem salvar?" com "Continuar planejando", "Sair e terminar depois" e
  "Descartar o que preenchi". Tocar **"Descartar o que preenchi"**, para não
  deixar rascunho na tela. `[ENSAIAR ANTES]` Conferir que o fluxo de edição
  mostra o diálogo e que descartar mantém o planejamento salvo; se houver
  dúvida, não fazer ao vivo e mostrar o apêndice "Apoio, T3".
- **Relatório em PDF (+0:25).** Aba Resumo → rolar até "Fechar a panela" →
  "Compartilhar" (relatório parcial) → mostrar a folha de compartilhar do
  Android e fechar. Leva alguns segundos (o backend monta o PDF na hora).

## Se a versão publicada ainda for a antiga
O APK do teste mostra "SUA PARTE" no topo e não tem "Seu acerto" nem o aviso
de sair sem salvar. Nesse caso:
- passo 2: não comentar o topo da panela;
- passo 5: mostrar "Acerto sugerido" e dizer "nesta versão o seu acerto está
  aqui; a versão nova traz ele para o topo", e mostrar no slide 12 (que já tem
  o print novo);
- não fazer a extensão "Sair sem salvar?".
Ou usar a opção B, que roda o código novo.

## Plano B
Regra: se um passo falhar, não insistir mais de 10 segundos. Dizer "vou mostrar
no print" e seguir.

**Nos slides:** tecla **B** abre o apêndice do `slides.html`; tecla **V**
volta ao slide 9 quando terminar.

| Passo | Falha provável | Mostrar (apêndice do `slides.html`) |
| :-- | :-- | :-- |
| 1 | App não carrega (API ou rede) | "Plano B, Depois": `inicio` |
| 2 | API fora | "Plano B, Antes": `planejar-evento`, `sugestoes-ia`, `planejamento` |
| 3 | API fora | "Plano B, Durante": `nova-despesa` (reserva escolhida pela descrição) |
| 4 | Push atrasado | Não há print do push: dizer que o alerta chega a todos quando o gasto cruza 80% e 100% |
| 5 | IA lenta ou fora | "Plano B, Depois": `panela-resumo` e `resumo-ia` |
| 6 | API fora | "Plano B, Depois": `inicio` ("Copiar código Pix") |

Os prints são de outro momento do mesmo cenário (orçamento R$ 600, Alex devendo
R$ 60): dizer "num exemplo parecido".

**Plano B geral** (sem rede, sem servidor ou sem espelho): passar o vídeo do
ensaio (`[VÍDEO A GRAVAR: demo_completa.mp4]`) narrando por cima, no mesmo
tempo. Sem vídeo, os três slides do plano B, 0:50 cada.

## O que nunca fazer ao vivo
- Ler cupom com a câmera (depende de luz, foco e rede). Fica para as perguntas.
- Cadastro novo, digitação longa (só "Gelo" e "45").
- "Sugerir itens com IA" dentro dos 2:45 (leva segundos; fica para as perguntas).
- "Já paguei" no passo 6.
- Mostrar qualquer conta que não seja do cenário fictício.

## Depois da apresentação
- Opção B: `node scripts/teste-usabilidade.mjs voltar` religa a API no banco de
  desenvolvimento.
- Opção A: as contas p16 a p18 ficam no servidor como contas de teste; apagar
  ou não é decisão sua.
