# Relatório — teste piloto de usabilidade do Panela

> **Teste piloto conduzido por agente de IA via adb no emulador; não é participante da pesquisa nem dado do TCC.**

- Data: 2026-10-13, das 06:10 às 06:27 (horário do host). Emulador `emulator-5554` (Pixel 10 Pro, 1280×2856), app `host.panela.panela_flutter`.
- Conta: `participante@panela.test` (Alex Souza). Cenário inicial: panela "Aniversário da Bruna" (Bruna pagou R$ 300, Caio pagou R$ 60, Alex deve R$ 120).
- Método: o agente agiu como alguém que nunca viu o app, sem ler código-fonte nem documentação. Interagiu só pela tela (capturas + árvore de acessibilidade do `uiautomator`).
- Capturas: `piloto/` (`tNN_*` = tarefas, `tela_*` = exploração livre).
- Os tempos valem só como referência: cada ação via adb leva 1–3 s a mais do que levaria para uma pessoa.
- **Viés do agente:** mirar toques pela árvore de acessibilidade deixa os botões mais fáceis de achar do que para um humano. Por outro lado, o agente não tem nenhum hábito de uso de apps de banco ou de rateio.

**Mudanças que o teste deixou no servidor** (relevante caso o mesmo banco `panela_teste` seja usado com pessoas, porque vai precisar ser recriado):
- foi criada a panela "Viagem de fim de semana", com orçamento de R$ 600 e um envelope "Combustivel" de R$ 200;
- foi registrada a despesa "Decoracao" de R$ 90 em "Aniversário da Bruna";
- foi cadastrada a chave Pix `alex@email.com`;
- foram enviados convites para Caio e Duda;
- o tema escuro foi ligado e desligado.

---

## 1. Resultado por tarefa

| # | Tarefa | Concluiu | Tempo aprox. | Passos/toques | Caminhos errados / dificuldades | Resultado observado vs. esperado |
|---|---|---|---|---|---|---|
| 1 | Entrar com e-mail e senha | Sozinho | ~10 s | 5 (campo, digitar, campo, digitar, Entrar) | Nenhuma. | Entrou e caiu na aba Saldo com −R$ 120,00. OK. |
| 2 | Criar a panela "Viagem de fim de semana" com Caio e Duda | Sozinho, com ressalva | ~1 min (+1 recomeço) | ~7 | 1ª tentativa perdida: com o formulário preenchido, o BACK (dado para fechar o teclado) fechou a tela "Nova panela" e **descartou tudo sem perguntar** (`t02b_nome.png`). O placeholder "Churrasco do fim de semana", grande e em cinza, parece texto já preenchido (`t02c`). | A panela foi criada, mas o app mostra **"1 pessoa"**: Caio e Duda não aparecem nas abas Resumo, Pessoas ou na lista da inicial. Só um toast passageiro diz "2 convites enviados — cada pessoa entra quando aceitar" (`t02e`, `tela_viagem_pessoas`). Para o usuário, fica parecendo que os dois não foram adicionados. |
| 3 | Orçamento total de R$ 600 e reservar R$ 200 para combustível | Com dificuldade (leve) | ~1,5 min | ~9 | (a) Nenhum lugar fala em "reservar": é preciso deduzir que reservar = "Envelopes > Adicionar item". (b) **No campo de valor, digitar "600" vira R$ 6,00** (máscara que preenche pelos centavos, `t03c`). Só percebi olhando de novo e completei com "00". Um usuário desatento salvaria R$ 6. | Orçamento R$ 600,00 e envelope "Combustivel" de R$ 200 (categoria Transporte) salvos com toast de confirmação (`t03g`). OK. |
| 4 | Registrar em "Aniversário da Bruna" que você pagou R$ 90 de decoração, dividido igualmente | Sozinho | ~1 min | ~6 | (a) **Não existe campo "Quem pagou"**: o app assume que foi você e não diz isso no formulário. Só depois, na lista, aparece "Você pagou" (`t04b`, `t06b`). (b) O cabeçalho "Como dividir" diz **"fecha em R$ 0,00"** mesmo com R$ 90 divididos em 3×30 (`t04c`). O texto é ambíguo e parece errado. (c) Os chips de atalho (Carne / Bebidas / Mercado) são de churrasco; ao digitar "Decoracao", o chip **Mercado ficou marcado sozinho** e a despesa ganhou ícone de cesta de mercado. (d) No formulário você aparece como "Alex Souza", e no resto do app como "Você". | Total da panela R$ 450, sua parte R$ 150, acerto "Você → Bruna Lima R$ 60,00" (`t04d`). Contas corretas. |
| 5 | Descobrir quanto você deve e para quem | Sozinho | ~20 s | 0–1 | A resposta já estava na tela que apareceu depois de salvar. Risco de confusão: o cabeçalho mostra **"SUA PARTE R$ 150,00" grande e em verde**. Como o verde é a cor de "a receber", dá para ler como "tenho R$ 150 a receber" ou "devo R$ 150". | **R$ 60,00 para Bruna Lima** aparece em "Acerto sugerido" (`t04d`), na inicial ("Pagar Bruna Lima R$ 60,00", `t05a`) e em Pessoas. Bate com o esperado. |
| 6 | Pedir ao app um resumo das despesas e ler | **Não concluiu** | ~4 min (desisti) | ~14 | Tentei, em ordem: aba "Resumo" (é um painel de números, não um resumo por IA); aba Despesas; menu "⋯" → "Resumo em PDF" (**"Tela ainda não implementada"**) e "Configurações da panela" (**não implementada**); aba Pessoas; botão compartilhar (**"Compartilhar panela ainda não está disponível."**); toque numa despesa (não abre nada); sino; aba Panelas; "Planejar com IA". | Não encontrei nenhum resumo de despesas por IA. Não há texto para transcrever. O único recurso de IA, "Planejar com IA", **dispara sozinho** uma sugestão de envelopes que **não combina com a panela**: lista de churrasco para "10 convidados" (carnes R$ 420, carvão etc.) numa panela de aniversário com 3 pessoas que já gastou R$ 450 (`t06f`, `t06g`). Descartei as sugestões. |
| 7 | Pegar no app o que precisa para pagar a Bruna pelo Pix | Sozinho | ~20 s | 1 | Muito fácil: o card "Resolver agora → Pagar Bruna Lima → Copiar código Pix" é o destaque da inicial. Em compensação, **não dá para ver a chave ou o código** antes de copiar, só a mensagem "chave Pix cadastrada". Na aba Amigos o botão equivalente se chama "Pagar com Pix" e copia a "chave Pix", não o "código" (`tela_amigo_pagar_pix`). Ver a nota sobre o conteúdo copiado. | Feedback duplo: card verde "Código copiado — marque como pago quando enviar" mais um toast "Código Pix copiado — cole no app do seu banco." (`t07a`). Não consegui ver o conteúdo copiado porque colar via adb não funcionou (limitação do teste). |
| 8 | Cadastrar a chave Pix "alex@email.com" no perfil | Sozinho | ~35 s | 4 | Nenhuma. O card "SUA CHAVE PIX — Nenhuma chave cadastrada" com o lápis fica no topo do Perfil. | Chave salva, toast "Chave Pix atualizada." (`t08c`). OK. |

Resumo: 7 de 8 tarefas concluídas (5 sem dificuldade, 2 com dificuldade ou ressalva) e 1 não concluída (tarefa 6).

**Nota sobre o conteúdo copiado (tarefa 7):** não consegui ler o que foi para a área de transferência, porque `KEYCODE_PASTE` não colou no campo Flutter. Recomendo conferir à mão se o "código Pix" copiado é um código copia-e-cola (BR Code) com o valor de R$ 60 ou só a chave da Bruna. Se for só a chave, o rótulo "Copiar código Pix" promete mais do que entrega.

---

## 2. Problemas priorizados (clareza e usabilidade)

### Alta

**A1 — Não existe um "resumo das despesas por IA" que o usuário consiga achar (tarefa 6 falhou)**
- **Onde:** tela da panela (abas Resumo, Despesas e Pessoas, menu ⋯, compartilhar).
- **O que aconteceu:** depois de ~4 min e 14 toques não encontrei a função. A aba se chama "Resumo", mas é um painel de números. "Resumo em PDF" leva a "Tela ainda não implementada". O único item com "IA" é "Planejar com IA", que é outra coisa.
- **Capturas:** `t06a`, `t06c`, `t06d`, `t06h`, `t06i`.
- **Sugestão:** pôr na aba Resumo um card bem visível "Resumo com IA → Gerar", com o ícone de brilho já usado no app. Também evitar que a aba e a função tenham o mesmo nome ("Resumo"). Se a função ainda não existe no app, a tarefa 6 do roteiro não pode ser feita por participantes reais.

**A2 — "Planejar com IA" gera sugestões fora de contexto e roda sem o usuário pedir**
- **Onde:** card "Planejar com IA" da panela → tela Planejamento.
- **O que aconteceu:** o card já promete "Quantas carnes, quanto de bebida…" em qualquer panela, inclusive na "Viagem" e no "Aniversário". Ao tocar, a sugestão começou sozinha e propôs churrasco para 10 convidados (R$ 1.110 no total) numa panela de aniversário com 3 pessoas. Quem cair aqui procurando o "resumo" pode achar que é isso e ler bobagem.
- **Capturas:** `t02e`, `t06f`, `t06g`.
- **Sugestão:** usar texto genérico no card ("Sugerir orçamento e itens com IA"), só gerar quando o usuário tocar em "Sugerir" e mandar para a IA o número real de membros e o tipo do evento.

**A3 — Os convidados da panela nova somem da interface**
- **Onde:** panela "Viagem de fim de semana" (Resumo, Pessoas, card da inicial "1 pessoa").
- **O que aconteceu:** marquei Caio e Duda ao criar a panela, mas eles não aparecem em lugar nenhum, nem como "convite pendente". Só um toast de poucos segundos explica isso. Um participante acharia que errou a tarefa 2. Além disso, enquanto ninguém aceita, a divisão é "igual entre 1" e o envelope só aceita "Você" como responsável.
- **Capturas:** `t02e`, `tela_viagem_pessoas`, `tela_viagem_nova_despesa`.
- **Sugestão:** listar na aba Pessoas os convidados com o selo "Convite pendente" e contar "1 membro + 2 convidados" no card.

**A4 — Campo de dinheiro transforma "600" em R$ 6,00**
- **Onde:** todos os campos de valor (orçamento, envelope, despesa).
- **O que aconteceu:** a máscara preenche pelos centavos, então digitar "600" dá R$ 6,00. Quem digita o valor "como fala" grava um valor 100 vezes menor, e no orçamento isso passa sem nenhum aviso.
- **Capturas:** `t03c`.
- **Sugestão:** interpretar os dígitos como reais inteiros até o usuário digitar vírgula, ou pelo menos destacar bem o valor formatado e confirmar valores muito baixos. Vale observar isso com atenção nos testes reais.

### Média

**M1 — Valores desatualizados em outras abas depois de registrar despesa** (é bug técnico, ver B1)
- **Onde:** abas Panelas, Amigos e Perfil.
- **O que aconteceu:** depois da despesa de R$ 90, a aba Panelas ainda mostrava "Aniversário da Bruna R$ 360,00", Amigos mostrava "Bruna Lima −R$ 120,00 você deve" e Perfil mostrava "R$ 360,00 movimentados". Só a inicial e a própria panela estavam certas. Os números só atualizam ao puxar a tela para baixo ou ao reabrir a panela.
- **Capturas:** `t06l_aba_panelas`, `tela_amigos`, `t08a_perfil`.
- **Sugestão:** recarregar ao voltar para a aba ou invalidar o cache depois de criar uma despesa.

**M2 — Formulário de despesa não mostra nem permite escolher "quem pagou"**
- **Onde:** Nova despesa.
- **O que aconteceu:** o app assume que foi você, mas isso não aparece em lugar nenhum do formulário. A tarefa 4 depende exatamente dessa informação, e o usuário fica sem confirmação até ver "Você pagou" na lista. Também não dá para registrar algo que outra pessoa pagou.
- **Capturas:** `t04b`, `t04c`.
- **Sugestão:** acrescentar a linha "Pago por: Você ▾".

**M3 — "fecha em R$ 0,00" em "Como dividir"**
- **Onde:** Nova despesa.
- **O que aconteceu:** o texto fica igual com valor 0 ou com R$ 90 totalmente dividido. Não dá para saber se significa "falta R$ 0" ou "total R$ 0", e parece um valor errado.
- **Capturas:** `t04c`.
- **Sugestão:** "Dividido: R$ 90,00 de R$ 90,00 ✓" ou "Faltam R$ X para fechar".

**M4 — "SUA PARTE" em verde no cabeçalho da panela**
- **Onde:** cabeçalho da panela.
- **O que aconteceu:** o valor que mais chama atenção ali é "SUA PARTE R$ 150,00", em verde. Isso confunde com "a receber" e com "quanto devo" (que na verdade é R$ 60). O mesmo acontece com "REALIZADO R$ 0,00" em verde na tela de Planejamento.
- **Capturas:** `t04d`, `t03f`, `t03g`.
- **Sugestão:** mostrar no cabeçalho o saldo do usuário ("você deve R$ 60" em vermelho) ou deixar "sua parte" em cor neutra.

**M5 — Vários botões levam a "Tela ainda não implementada" ou "ainda não está disponível"**
- **Onde:** "Resumo em PDF", "Configurações da panela", "Convidar para a panela" (menu ⋯ e aba Pessoas), "Ver contas" (Amigos), "Esqueci a senha" e o botão compartilhar.
- **O que aconteceu:** num teste com pessoas, essas telas são becos sem saída que geram frustração e consomem tempo de tarefa.
- **Capturas:** `t06d`, `t06h`, `tela_convidar_panela`, `tela_amigo_ver_contas`, `tela_esqueci_senha`, `t06i`.
- **Sugestão:** esconder esses itens no build usado nos testes.

**M6 — Fechar telas de formulário descarta tudo sem confirmação**
- **Onde:** Nova panela (e provavelmente Nova despesa, que tem o mesmo padrão de "X").
- **O que aconteceu:** um BACK e o formulário inteiro sumiu.
- **Capturas:** `t02b_nome`.
- **Sugestão:** "Descartar alterações?" quando houver algo preenchido.

**M7 — "Reservar" ≠ "Envelope / Adicionar item"**
- **Onde:** Planejamento.
- **O que aconteceu:** o vocabulário "envelope" e "item" não é óbvio. Achei porque era o único bloco com valores, mas um participante pode não fazer essa ligação.
- **Capturas:** `t03a`.
- **Sugestão:** subtítulo "Envelopes — reserve uma parte do orçamento para cada tipo de gasto". Mostrar também "R$ 400 ainda não reservados" junto ao orçamento.

**M8 — Rótulos de Pix diferentes para a mesma ação**
- **Onde:** inicial ("Copiar código Pix") e Amigos ("Pagar com Pix", que copia a "chave Pix").
- **O que aconteceu:** "Pagar com Pix" sugere que o pagamento vai acontecer, mas só copia a chave. Não dá para ver a chave ou o código antes de copiar.
- **Capturas:** `t07a`, `tela_amigo_pagar_pix`.
- **Sugestão:** usar o mesmo rótulo e mostrar a chave e o valor (ex.: "bruna@… · R$ 60,00") antes de copiar.

### Baixa (resumo)

- **Visual e textos de interface**
  - Ícones da barra de status do Android ficam brancos sobre fundo creme no tema claro, quase invisíveis (todas as capturas em tema claro). No tema escuro ficam ok.
  - Avatares sobrepostos no cabeçalho ("BL AS +1"): o "AS" fica cortado pelo "+1" (`t04d`).
  - Na tela de login com o teclado aberto, o cabeçalho escuro não encolhe. As abas "Entrar / Criar conta" ficam cortadas e o botão Entrar fica escondido sob o teclado. O Enter do teclado não envia o login.
  - "1 panelas" (plural errado) no Perfil, que além disso deveria mostrar 2 (`t08a`).
  - "Visível para os membros das suas panelas", com ícone de check verde, aparece mesmo sem chave cadastrada (`t08a`).
  - O link "Style Guide (dev)" está visível no Perfil (`tela_style_guide_dev`).
  - Erro "Email ou senha inválidos" sem hífen (o resto do app usa "E-mail") e a mensagem continua na aba "Criar conta" (`tela_criar_conta`).
  - Placeholder do nome da panela parece texto preenchido ("Churrasco do fim de semana").
  - No tema escuro, o botão "Nova despesa" é preto sobre quase preto (`tela_panela_tema_escuro`).
- **Comportamento de toque e navegação**
  - Toque numa despesa ou num amigo "em dia" não faz nada, sem feedback (`t06j`, `tela_amigo_toque_linha`).
  - "Sair" desloga direto, sem confirmação.
  - BACK em qualquer aba raiz (ex.: Amigos) fecha o app em vez de voltar para Saldo.
  - Notificações dizem "Aceite ou recuse o convite" e "solicitação de amizade" sem botões de ação, e se referem a convites já aceitos (`t06k`).
- **Conteúdo e acessibilidade**
  - Chips de atalho na despesa são só de churrasco (Carne / Bebidas / Mercado) e a categoria é escolhida sozinha (Decoração → Mercado).
  - Botões só com ícone (sino, ✓ "marcar como pago", "+", compartilhar) não têm rótulo de acessibilidade (TalkBack lê "botão").
  - O botão "+" central abre "Nova panela", não "Nova despesa" como a maioria esperaria num app de despesas. Neste roteiro ajudou (tarefa 2).
  - "Bom dia," fixo (não conferi outros horários).

---

## 3. Bugs técnicos (separados dos problemas de clareza)

| ID | Tipo | Descrição | Evidência |
|---|---|---|---|
| B1 | Valor desatualizado | Abas Panelas, Amigos e Perfil mostram totais e saldos antigos depois de criar uma despesa (R$ 360 em vez de R$ 450; −R$ 120 em vez de −R$ 60). Só corrige com "puxar para atualizar" ou reentrando. | `t06l_aba_panelas`, `tela_amigos`, `t08a_perfil` |
| B2 | Contagem errada | Perfil: "1 panelas" com o usuário em 2 panelas (talvez conte só as panelas com movimento, ou o valor esteja em cache). | `t08a_perfil`, `t08c_pix_salvo` |
| B3 | Texto/valor incorreto | "fecha em R$ 0,00" não muda com a divisão preenchida. | `t04c` |
| B4 | Estado residual | Mensagem de erro do login continua visível depois de trocar para a aba "Criar conta". | `tela_criar_conta` |
| B5 | Contexto da IA | A sugestão de envelopes ignora o tipo e o tamanho da panela ("10 convidados", churrasco, em aniversário de 3 pessoas). | `t06g` |
| B6 | Categoria automática | Despesa "Decoracao" foi classificada como Mercado sem ação do usuário. | `t04c`, `t06b` |
| B7 | Não implementado | 6 pontos de entrada levam a placeholder (ver M5). | ver M5 |
| B8 | Status bar | Ícones claros sobre fundo claro no tema claro. | qualquer `t0*` |

O app não teve crash, travamento nem erro de rede. O `logcat` não mostrou exceções do Flutter. As contas do rateio estão corretas em todas as telas que recarregam (total R$ 450, parte de R$ 150, Alex → Bruna R$ 60, Caio → Bruna R$ 90).

**Artefatos do ambiente, não do app:** o pop-up "Try out your stylus" e a barra flutuante do teclado vêm do Gboard do emulador. Também foi do ambiente a ida ao Google Lens: um BACK meu fechou o app e o toque seguinte caiu no launcher.

---

## 4. Inventário das telas capturadas (`piloto/`)

**Tarefas**
- `t00_inicio`: login.
- `t01a`/`t01b`: login preenchido e inicial (Saldo).
- `t02a`–`t02e`:
  - `t02a`: "+" → Nova panela, com o pop-up do Gboard;
  - `t02b`: formulário perdido;
  - `t02c`: Nova panela vazia;
  - `t02d`: preenchida;
  - `t02e`: panela criada.
- `t03a`–`t03g`:
  - `t03a`: Planejamento vazio;
  - `t03b`: diálogo Evento/Orçamento;
  - `t03c`: máscara 6,00;
  - `t03d`: orçamento salvo;
  - `t03e`/`t03f`: Novo envelope;
  - `t03g`: envelope criado.
- `t04a`–`t04d`: panela Aniversário, Nova despesa vazia, Nova despesa preenchida, despesa salva com acerto.
- `t05a`: inicial atualizada.
- `t06a`–`t06l`:
  - `t06a`: Resumo rolado;
  - `t06b`: aba Despesas;
  - `t06c`: menu ⋯;
  - `t06d`: Resumo em PDF (placeholder);
  - `t06e`: aba Pessoas;
  - `t06f`/`t06g`: Planejar com IA e sugestões;
  - `t06h`: Configurações (placeholder);
  - `t06i`: compartilhar (indisponível);
  - `t06j`: toque em despesa;
  - `t06k`: Novidades (sino);
  - `t06l`: aba Panelas com valor desatualizado.
- `t07a`: Copiar código Pix.
- `t08a`–`t08c`: Perfil, diálogo da chave Pix, chave salva.

**Exploração livre**
- **Saldo e Panelas:** `tela_saldo_inicio`, `tela_saldo_tema_escuro`, `tela_ver_todas` (Panelas via "ver todas").
- **Panela:** `tela_panela_pessoas`, `tela_panela_tema_escuro`, `tela_convidar_panela` (placeholder), `tela_viagem_pessoas`, `tela_viagem_despesas_vazia`, `tela_viagem_nova_despesa` (com "Vincular a um envelope").
- **Amigos:** `tela_amigos` (valor desatualizado), `tela_amigos_busca`, `tela_amigo_toque_linha`, `tela_amigo_pagar_pix`, `tela_amigo_ver_contas` (placeholder), `tela_adicionar_amigo`.
- **Perfil:** `tela_perfil`, `tela_perfil_nome_email`, `tela_perfil_senha`, `tela_perfil_tema_escuro`, `tela_perfil_foto` (abre o seletor de fotos do sistema), `tela_style_guide_dev`.
- **Autenticação:** `tela_sair` (volta ao login), `tela_login_senha_errada`, `tela_esqueci_senha` (placeholder), `tela_criar_conta` (com o erro residual).

Estado final: o app ficou aberto e logado como Alex Souza, na aba Saldo (−R$ 60,00), com o tema claro restaurado.
