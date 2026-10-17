# Roteiro da demo ao vivo (slide 9, 2:30)

Demo do slide 9 do `ROTEIRO.md`. A história segue a conta: **antes**
(planejar), **durante** (lançar e dividir) e **depois** (entender,
acertar e fechar). Dados todos fictícios, do cenário do teste de
usabilidade (`panela-app/scripts/teste-usabilidade.mjs`). Nomes de
botões e telas conferidos no código do app (`panela-app/panela_flutter/lib`)
em 2026-10-17.

## O cenário (o que o reset cria)
- Você é o **Alex Souza** (`participante@panela.test` / `teste123`).
- Panela **"Aniversário da Bruna"**, criada pela Bruna, com Alex, Bruna e
  Caio. Despesas: "Bolo e salgados" R$ 300,00 (Bruna) e "Refrigerantes"
  R$ 60,00 (Caio). Cada um tem R$ 120,00 de parte.
- Resultado: **Alex deve R$ 120,00 à Bruna** (saldo do Início −R$ 120,00).
  A Bruna tem chave Pix cadastrada; o Alex não.
- O reset **não cria planejamento**: ele é montado à mão na preparação
  (abaixo).
- Só quem criou a panela pode encerrá-la. No cenário, quem criou é a
  **Bruna**, não o Alex. Por isso o passo 7 tem duas versões.

## Preparação (até 30 minutos antes)

### Ambiente
- [ ] Docker Desktop aberto.
- [ ] Em `panela-app/`: `node scripts/teste-usabilidade.mjs reset`. No fim
  ele imprime "Saldo do participante: R$ -120 (esperado: -120)".
- [ ] Chave de IA ativa (`panela-app/.env`, fora do git), testada com um
  resumo (ver "Dados da demo", último item).
- [ ] Wi-Fi do local funcionando no notebook (a IA e o push precisam de
  internet).
- [ ] **Celular real:** precisa enxergar a API do notebook. O app tem que
  ter sido gerado com `--dart-define=PANELA_API_URL=http://<IP do
  notebook>:8080`, os dois na mesma rede e a porta 8080 liberada. Se o
  Wi-Fi do local isolar os aparelhos, ligar o notebook no roteador do
  celular. Opção mais segura: rodar o app no **emulador** do próprio
  notebook (usa `10.0.2.2`, sem depender da rede entre aparelhos).
- [ ] Notificações do app ligadas e **modo não perturbe desligado**. Se o
  push não chegar no emulador, reiniciar o Google Play Services
  (`adb shell am force-stop com.google.android.gms`), armadilha anotada em
  `panela_flutter/PROGRESS.md`.
- [ ] Brilho no máximo; espelhamento da tela testado no projetor.

### Login (depois de cada reset)
O reset recria o banco: os usuários ganham IDs novos e a sessão antiga não
vale mais. Sempre **sair e entrar de novo** depois do reset.
- [ ] Aparelho principal: `participante@panela.test` / `teste123`.
- [ ] Opcional, recomendado para o passo 7: segundo aparelho (o emulador
  do notebook, por exemplo) com `bruna@panela.test` / `teste123`, já
  aberto na panela "Aniversário da Bruna", aba Resumo, rolado até
  "Fechar a panela". Tem que aparecer no projetor junto com o principal.

### Dados da demo (montar no app, como Alex, depois do login)
Valores fictícios escolhidos para a demo. Se mudar algum, refazer a conta
do alerta do passo 4.
- [ ] Panela "Aniversário da Bruna" → aba Resumo → "Planejar esta panela".
- [ ] Evento: "Data prevista" (qualquer data próxima), "Local" (escolher
  uma sugestão do OpenStreetMap ou escrever livre) e **"Orçamento total"
  R$ 500,00**.
- [ ] "Reservar valor" → "Decoração", categoria Outros, R$ 90,00,
  responsável Bruna.
- [ ] "Reservar valor" → "Gelo", categoria Bebida, R$ 50,00, responsável
  Alex (Você).
- [ ] Não tocar em "Sugerir itens com IA" (deixa sugestões pendentes na
  tela).
- [ ] Teste da IA: aba Resumo → "Entender as contas com IA" → "Gerar
  resumo". Conferir que o texto sai e fechar a folha. Não lançar nenhuma
  despesa (o alerta do passo 4 depende de o gasto estar em R$ 360,00).
- [ ] Voltar para o **Início** e deixar o app parado ali.

Conta do alerta (feita a partir da regra do backend, `ExpenseService`): o
gasto da panela está em R$ 360,00 de R$ 500,00 (72%). O gelo de R$ 45,00
leva a R$ 405,00 (81%): cruza 80% e dispara "Orçamento quase no limite"
para os três. Depois do gelo, a parte de cada um vira R$ 135,00 e o acerto
sugerido fica: Alex paga R$ 90,00 à Bruna e Caio paga R$ 75,00 à Bruna.

## Os 7 passos

| # | Momento | Passo | Tempo | Acumulado |
| :-- | :-- | :-- | :-- | :-- |
| 1 | Abertura | Início com o saldo | 0:15 | 0:15 |
| 2 | Antes | Planejamento com reservas | 0:25 | 0:40 |
| 3 | Durante | Nova despesa: categoria e reserva pela descrição | 0:25 | 1:05 |
| 4 | Durante | Divisão e alerta de orçamento | 0:20 | 1:25 |
| 5 | Depois | Acerto sugerido e resumo por IA | 0:25 | 1:50 |
| 6 | Depois | Acerto com o código Pix | 0:15 | 2:05 |
| 7 | Fim | Encerrar a panela e compartilhar o relatório PDF | 0:25 | 2:30 |

Total: **2:30**. Se atrasar, cortar primeiro a fala do passo 2 sobre a IA
e depois a parte de "Ver relatório" do passo 7.

### 1. Início com o saldo (0:15)
- **Tocar:** nada. Apontar o saldo e o cartão "Pagar Bruna Lima".
- **Falar:** "Este é o Alex: o app abre dizendo que ele deve R$ 120 e para
  quem."
- **Deve aparecer:** saldo −R$ 120,00; o cartão "Pagar Bruna Lima" com
  "Copiar código Pix"; a panela "Aniversário da Bruna" entre as abertas.
- **Depende de:** API no ar.

### 2. Antes: planejamento com reservas (0:25)
- **Tocar:** panela "Aniversário da Bruna" → aba Resumo → cartão
  "Orçamento" → tela "Planejamento".
- **Falar:** "Antes de gastar, o grupo combina: orçamento de R$ 500 e
  reservas por tipo de gasto, cada uma com responsável. É o achado de
  Gneezy virando tela. A IA também sugere reservas, e o local vem do
  OpenStreetMap."
- **Deve aparecer:** PLANEJADO e REALIZADO no topo; cartão "Evento" com
  data, local e "Orçamento total" R$ 500,00; "Reservas" com "Decoração"
  (R$ 90,00) e "Gelo" (R$ 50,00); o bloco "Sugerir itens com IA" (só
  mostrar, não tocar).
- **Depende de:** API no ar.

### 3. Durante: nova despesa, categoria e reserva pela descrição (0:25)
- **Tocar:** voltar para a panela → "Nova despesa" → valor **45** →
  descrição **Gelo**.
- **Falar:** "O Alex comprou o gelo. Só pela descrição, o app escolhe a
  categoria e a reserva; se errar, um toque desfaz. Quando a palavra é
  desconhecida, quem sugere é a IA."
- **Deve aparecer:** categoria Bebida marcada; no cartão "Descontar de uma
  reserva", a reserva "Gelo" marcada e a frase "Escolhida pela descrição.
  Toque na reserva pra desfazer."
- **Depende de:** nada externo ("gelo" está nas palavras-chave do app; a
  IA não é chamada aqui).

### 4. Durante: divisão e alerta de orçamento (0:20)
- **Tocar:** no cartão "Como dividir", mostrar "Igual", "Porcentagem",
  "Valor fixo" e o interruptor "Dividir com a panela"; deixar "Igual" →
  "Salvar despesa".
- **Falar:** "Divido igual, R$ 15 para cada um; podia ser por porcentagem,
  valor fixo ou só de quem pagou. Ao salvar, a panela passou de 80% do
  orçamento, e todo mundo recebe o aviso."
- **Deve aparecer:** R$ 15,00 por pessoa; aviso de despesa salva;
  notificação "Orçamento quase no limite" com 81% (R$ 405,00 de R$ 500,00).
  O push pode levar alguns segundos: não esperar parado, seguir para o
  passo 5 e apontar quando chegar.
- **Depende de:** API no ar; push (Firebase e internet).

### 5. Depois: acerto sugerido e resumo por IA (0:25)
- **Tocar:** aba Resumo → mostrar "Acerto sugerido" → "Entender as contas
  com IA" → "Gerar resumo" (ou "Gerar de novo", se o teste da preparação
  deixou um resumo aberto).
- **Falar:** "O acerto é conta do sistema: o mínimo de transferências. A
  IA só explica, e já com o gelo que acabei de lançar, sem ninguém digitar
  nada. O próprio app avisa que os valores exatos estão no acerto."
  (É a resposta do slide 6 na prática.)
- **Deve aparecer:** no acerto, R$ 90,00 do Alex para a Bruna e R$ 75,00
  do Caio para a Bruna; a folha "Resumo da panela" com as frases de espera
  e depois o texto; o aviso "Texto gerado por IA. Os valores exatos estão
  no "Acerto sugerido"."
- **Depende de:** IA (internet e chave). Se passar de uns 10 s, fechar a
  folha e ir para o print.

### 6. Depois: acerto com o código Pix (0:15)
- **Tocar:** aba Início → "Copiar código Pix" no cartão "Pagar Bruna Lima".
  **Não** tocar "Já paguei" (registra o acerto e muda o cenário).
- **Falar:** "O saldo do Alex caiu para R$ 90. Um toque e o código Pix
  copia e cola sai com o valor e a chave da Bruna; é só colar no banco."
- **Deve aparecer:** saldo −R$ 90,00; aviso "Código Pix de R$ 90,00 para
  Bruna Lima copiado (chave ...). Cole no app do seu banco."; a faixa
  "Código copiado. Toque em "Já paguei" quando enviar".
- **Depende de:** API no ar (o código Pix é montado no próprio app).

### 7. Fim: encerrar a panela e compartilhar o relatório PDF (0:25)
**Com dois aparelhos (recomendado):**
- **Tocar:** no aparelho da Bruna, "Encerrar panela" → no diálogo
  "Encerrar a panela?", "Encerrar panela". No aparelho do Alex, abrir a
  panela: cartão "Panela encerrada" → "Compartilhar relatório" → mostrar a
  folha de compartilhar do Android e fechar.
- **Deve aparecer:** no Alex, a notificação de fechamento (gasto total,
  a parte dele e quanto ainda deve); o cartão "Panela encerrada" com
  "Gasto total" R$ 405,00, "Sua parte" R$ 135,00 e "Você paga" R$ 90,00;
  o arquivo `relatorio-aniversario-da-bruna.pdf` na folha de compartilhar.

**Com um aparelho só (Alex):**
- **Tocar:** aba Resumo → rolar até "Fechar a panela" (o texto diz que
  quem criou, a Bruna, encerra) → "Compartilhar" (relatório parcial) →
  mostrar a folha e fechar. O encerramento fica no print.
- **Deve aparecer:** o arquivo `relatorio-parcial-aniversario-da-bruna.pdf`
  na folha de compartilhar.

**Falar (as duas versões):** "Quando a festa acaba, quem criou a panela
encerra: ninguém lança mais nada, cada um recebe o resumo final e o
relatório em PDF sai pronto para mandar no grupo. Encerrar não apaga
dívida: o Pix continua valendo."

**Depende de:** API no ar; o PDF leva alguns segundos (o backend monta na
hora e inclui o resumo da IA); push para a notificação de fechamento.

## Plano B por passo
Se um passo falhar, não insistir: dizer "vou mostrar no print" e seguir. Os
prints são do tema claro, em `imagens/telas/claro/` (descrição de cada um
em `imagens/telas/LEIA-ME.md`), com dados de outro momento do mesmo
cenário fictício: o Início mostra −R$ 60,00, e os prints `10`, `17`, `18`,
`20`, `23` e `24` são da panela "Viagem de fim de semana", não do
"Aniversário da Bruna". Dizer "num exemplo parecido".

| # | Falha provável | Mostrar |
| :-- | :-- | :-- |
| 1 | API fora, app sem carregar | `03_inicio.png` |
| 2 | API fora | `10_planejamento.png` (orçamento e reservas); para a busca de local e a data, `17_evento_data_local.png`; para a IA, `10b_sugestoes_ia.png` |
| 3 | API fora | `18_nova_despesa_reserva_auto.png` ("Gasolina" marcou sozinha a reserva Combustível e a categoria Transporte) |
| 4 | Push atrasado ou API fora | `11_nova_despesa.png` (divisão igual, R$ 40,00 para cada um); `19_despesa_so_sua.png` (divisão desligada); para o alerta, `20_alertas_orcamento.png` (o alerta nas Novidades; não há print do push do alerta, então o push só aparece ao vivo) |
| 5 | IA fora ou lenta | `06_panela_resumo.png` (acerto sugerido) e `06b_panela_resumo_ia.png` (resumo da IA) |
| 6 | API fora | `03_inicio.png` (botão "Copiar código Pix") ou `12_amigos.png` |
| 7 | PDF lento, encerrar falhou ou push atrasado | Versão com dois aparelhos: `21_fechar_panela.png` (quem criou), `22_encerrar_confirmacao.png`, `23_panela_encerrada.png` e `20_alertas_orcamento.png` (resumo de encerramento). Versão com um aparelho: `21_fechar_panela_membro.png`. Relatório: `24b_relatorio_parcial.png` (o melhor para mostrar: Pix de quem recebe e texto da IA) ou `24_relatorio_pdf.png` (final). A folha de compartilhar do Android não tem print: só aparece ao vivo |

Plano B geral (sem projetor do celular, API ou rede): um vídeo de um
ensaio completo que deu certo, gravado da tela do aparelho:
`[VÍDEO A GRAVAR: demo_completa.mp4]`. Deixar o arquivo aberto no
notebook antes de começar.

## O que nunca fazer ao vivo
- **Ler cupom com a câmera:** depende de luz, foco e rede. Se a banca
  pedir, mostrar depois, nas perguntas.
- **Cadastro novo:** gasta tempo e cria dado fora do cenário.
- **Digitação longa:** só "Gelo" e "45". Nada de descrever panela ou
  reserva na frente da banca.
- **"Sugerir itens com IA"** dentro dos 2:30: leva segundos e não é
  essencial; fica para as perguntas.
- **"Já paguei"** no passo 6: registra o acerto e muda os números dos
  passos seguintes.
- Mostrar dados que não sejam do cenário fictício (outra conta, outro
  banco).

## Resetar entre ensaios
1. Em `panela-app/`: `node scripts/teste-usabilidade.mjs reset`.
2. Sair e entrar de novo no app (Alex e, se usar, Bruna).
3. Remontar os "Dados da demo" (evento, orçamento R$ 500,00, reservas
   "Decoração" e "Gelo") e voltar para o Início.

O reset também desfaz o encerramento da panela e as despesas lançadas no
ensaio. Depois da apresentação, `node scripts/teste-usabilidade.mjs voltar`
religa a API no banco de desenvolvimento.
