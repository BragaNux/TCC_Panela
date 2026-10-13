# Avaliação heurística do Panela (10 heurísticas de Nielsen)

> **Avaliação heurística feita por um agente de IA a partir de capturas reais do app.** Serve para melhoria interna e não teve participação de usuários. Não é dado de pesquisa do TCC e não substitui o teste com pessoas.

- Data: 2026-10-13. Material: 61 capturas do teste piloto (`piloto/`, Pixel 10 Pro emulado, Android 17, build Flutter `host.panela.panela_flutter`) e 10 capturas de abertura e ícone (`branding/`).
- Referência de consistência: `panela-app/design_handoff_panela_redesign/README.md`, com os tokens, as 9 telas e a regra semântica de que o verde só aparece em "a receber", na marca e na ação primária.
- Avaliador único (agente). O ideal na técnica são 3 a 5 avaliadores, então é provável que alguns problemas tenham passado. Não usei o emulador nem li código: julguei só pelo que aparece nas capturas. Quando um comportamento não aparece em nenhuma captura, o texto diz isso.

---

## 1. Método

Percorri cada captura e confrontei com as 10 heurísticas de Jakob Nielsen:

| Cód. | Heurística |
|---|---|
| H1 | Visibilidade do status do sistema |
| H2 | Correspondência entre o sistema e o mundo real |
| H3 | Controle e liberdade do usuário |
| H4 | Consistência e padrões |
| H5 | Prevenção de erros |
| H6 | Reconhecimento em vez de memorização |
| H7 | Flexibilidade e eficiência de uso |
| H8 | Estética e design minimalista |
| H9 | Ajudar a reconhecer, diagnosticar e recuperar erros |
| H10 | Ajuda e documentação |

**Escala de severidade (Nielsen):** 0 = não é problema de usabilidade; 1 = cosmético, corrigir se sobrar tempo; 2 = menor, prioridade baixa; 3 = maior, prioridade alta; 4 = catástrofe, corrigir antes de liberar.

**Origem de cada achado (coluna "Origem"):**
- **HE**: achado novo desta avaliação.
- **Lote**: coincide com o lote de correções em andamento (resumo por IA visível, convidados pendentes, campo de valor em reais, valores desatualizados, placeholders escondidos, rótulos de Pix). Está marcado como **já em correção**.
- **Piloto**: já aparecia no `RELATORIO_PILOTO.md` e não entrou no lote. Está aqui só para a tabela ficar completa por heurística e não conta como descoberta desta avaliação.

Cada achado entra na contagem pela heurística principal. A segunda heurística, quando existe, vem entre parênteses.

---

## 2. Tabela de achados

| ID | Tela | Heurística | Descrição | Captura | Sev. | Recomendação | Origem |
|---|---|---|---|---|---|---|---|
| HE01 | Panela › Despesas | H3 | Uma despesa lançada não pode ser editada nem excluída. Tocar no cartão não faz nada e não existe menu de contexto. Um valor ou uma divisão errada mexe no saldo de todos e não tem como desfazer. | `t06b_aba_despesas`, `t06j_detalhe_despesa` | 3 | Tocar na despesa abre um detalhe com "Editar" e "Excluir" (para quem lançou). Excluir pede confirmação e mostra um toast com "Desfazer" por alguns segundos. | HE |
| HE02 | Saldo › Resolver agora | H5 (H3) | O botão que marca a dívida como paga é só um ✓, ao lado do botão primário, sem rótulo. Ele muda um estado financeiro compartilhado. Nenhuma captura mostra confirmação nem "desfazer" depois do toque. O design 1d previa os rótulos "Já paguei" → "Pago". | `t01b_apos_login`, `t07a_copiar_pix` | 3 | Trocar por um botão com texto "Já paguei" e, depois do toque, mostrar o estado "Pago" com um toast que tenha "Desfazer". | HE |
| HE03 | Perfil › Sua chave Pix | H5 | O campo da chave Pix é texto livre ("E-mail, telefone, CPF ou aleatória"). Não tem seletor de tipo, máscara, validação de formato nem pré-visualização. Uma chave digitada errada faz os amigos copiarem a chave errada, e o pagamento falha ou vai para outra pessoa. | `t08b_editar_pix` | 3 | Detectar o tipo enquanto o usuário digita (CPF/telefone/e-mail/EVP), aplicar a máscara, validar antes de salvar e mostrar "Tipo: e-mail · alex@email.com" para conferir. | HE |
| HE04 | Nova despesa / Novo envelope | H4 | O app usa duas listas de categoria diferentes. Na despesa: Carne · Bebidas · Mercado. No envelope: Comida · Bebida · Mercado · Transporte · Hospedagem · Ingresso · Outros. "Bebidas" e "Bebida" mudam de número, e "Carne" não existe no envelope. Um envelope "Transporte" não tem categoria equivalente na despesa. | `t04c_despesa_preenchida`, `t03f_envelope_preenchido` | 2 | Usar uma única lista de categorias nas duas telas (a do envelope é a mais completa), com os mesmos nomes e ícones. | HE |
| HE05 | Panela › Resumo | H8 (H4) | Há três pontos de entrada de planejamento com nomes parecidos: "Planejar esta panela" e "Planejar com IA" (ambos na aba Resumo) e "Sugerir itens com IA" (dentro do Planejamento, como título e de novo como botão). Os dois cartões tracejados ficam em volta do conteúdo principal e empurram "Acerto sugerido" para baixo, mesmo numa panela que já gastou R$ 450. | `t04a_aniversario`, `t06a_resumo_rolado`, `t03a_planejar` | 2 | Juntar tudo num cartão "Planejar" (a IA vira uma opção lá dentro), colocado depois de "Acerto sugerido" quando já houver despesas. No Planejamento, deixar só o botão e tirar o título repetido. | HE |
| HE06 | Planejamento › Evento | H2 (H6) | O orçamento total é editado pelo lápis do cartão "Evento", junto com local, data e hora. O dinheiro fica escondido num diálogo de evento. Além disso, a mesma ideia tem cinco nomes: "Planejado" (cabeçalho), "Orçamento total" (cartão), "Teto" (ajuda), "Previsto" (envelope) e "sem teto — usa a soma dos envelopes". | `t03a_planejar`, `t03b_toque_orcamento`, `t03g_envelope_criado` | 2 | Separar o "Orçamento" num cartão próprio, tocável, com edição direta. Padronizar dois termos só: "Orçamento" (o teto) e "Reservado" (a soma dos envelopes). | HE |
| HE07 | Planejamento › Envelopes | H4 | O botão diz "Adicionar item", o diálogo que abre se chama "Novo envelope", e o contador mostra "1 item". "Item" e "envelope" são usados como a mesma coisa. Complementa o M7 do piloto, que tratava do verbo "reservar". | `t03e_adicionar_item`, `t03f_envelope_preenchido`, `t03g_envelope_criado` | 2 | Escolher um termo só ("Envelope") no botão, no diálogo e no contador. | HE |
| HE08 | Planejamento | H1 | O cabeçalho mostra "REALIZADO R$ 450,00" somando todas as despesas, mas o cartão "Por categoria" avisa que "só conta o que foi vinculado a um envelope". Os dois números de "realizado" seguem regras diferentes. Com "PLANEJADO R$ 0,00" e "REALIZADO R$ 450,00" não aparece nenhum aviso de estouro. | `t06f_planejar_com_ia`, `t06g_sugestoes_ia_churrasco` | 2 | Usar uma só definição de "realizado" ou rotular como "Gasto total" e "Gasto por envelope". Quando o realizado passar do orçado, mostrar um aviso em `pagar`. | HE |
| HE09 | Planejamento › diálogo Evento | H5 | Data e hora são campos de texto com a máscara "dd/mm/aaaa" e "hh:mm", sem seletor nativo. Isso permite datas inválidas e obriga a digitar. | `t03b_toque_orcamento` | 2 | Usar `showDatePicker` e `showTimePicker`, com o campo só para leitura. | HE |
| HE10 | Planejamento › Sugestões da IA | H5 (H6) | As 6 sugestões já vêm todas marcadas, e um toque em "Adicionar 6 itens" cria R$ 1.110 em envelopes. Os nomes e as justificativas ficam truncados com "…" ("Carnes para o churrasco (picanha, li…", "para 10 convidados a uma …") e não dá para ler o texto inteiro antes de aceitar. | `t06g_sugestoes_ia_churrasco` | 2 | Começar com as sugestões desmarcadas, ou mostrar o total antes de confirmar ("Adicionar 6 itens · R$ 1.110"). Deixar expandir o texto de cada item com um toque. | HE |
| HE11 | Nova panela / Nova despesa | H9 (H1) | Os botões principais ficam desabilitados sem explicar por quê. Em Nova panela, "Abrir panela" aparece cinza enquanto o rodapé diz "Só você por enquanto — pode convidar depois", o que sugere que já dá para abrir. O motivo real é que o nome está vazio, e o placeholder grande parece texto preenchido. Em Nova despesa, "Salvar despesa" fica esmaecido sem dizer que falta o valor ou a descrição. | `t02c_nova_panela`, `tela_viagem_nova_despesa` | 2 | Mostrar o requisito que falta perto do botão ("Dê um nome à panela", "Informe o valor") ou deixar tocar e destacar o campo. Diminuir o contraste do placeholder do nome. | HE |
| HE12 | Novidades | H4 (H2) | As notificações dizem "entrou no **grupo**" e "convidou você para o **grupo**", enquanto o resto do app chama tudo de **panela**. É o conceito central do produto com dois nomes. | `t06k_sino` | 2 | Trocar "grupo" por "panela" nos textos das notificações (provavelmente vêm do backend). | HE |
| HE13 | Panelas (aba) | H4 | O cartão da aba Panelas é diferente do cartão de "Panelas abertas" da inicial para o mesmo objeto. Ele não mostra pessoas e despesas, nem "você deve R$ X", nem a barra de participação, e acrescenta um chip "ABERTA" verde. A aba que deveria ser a lista completa mostra menos informação que o resumo da inicial. | `t06l_aba_panelas`, `t01b_apos_login` | 2 | Usar o mesmo componente de cartão nos dois lugares. Na aba, acrescentar um filtro Abertas/Finalizadas em vez do chip em cada cartão. | HE |
| HE14 | Transversal (cor) | H4 | O verde aparece em valores neutros em vários lugares além do "SUA PARTE" já apontado no piloto (M4): "realizado R$ 0,00" no envelope, "3 amigos" no Perfil, "Pix cadastrado" e "Pix: alex@…" em Pessoas, o chip "ABERTA" na lista, chips de seleção (categoria e responsável) com fundo `receberBg` e avatares em tons de verde. O verde deixa de significar "a receber". | `t03g_envelope_criado`, `t08a_perfil`, `t06e_aba_pessoas`, `tela_viagem_pessoas`, `t06l_aba_panelas`, `t03f_envelope_preenchido` | 2 | Revisar tela por tela: valores e contagens neutros em `text`, e estado selecionado em `ink`/`surfaceAlt`. Guardar o verde para "a receber", marca e botão primário. Corrigir também o handoff, que pede "amigos" em `#4ec294`. | HE (amplia piloto M4) |
| HE15 | Panela › Acerto sugerido / Pessoas | H7 | As linhas "Você → Bruna Lima R$ 60,00" e o saldo em Pessoas não têm ação. Para pagar, é preciso sair da panela e voltar à inicial ou ir a Amigos. Quem está olhando a panela não tem atalho. | `t04d_despesa_salva`, `t06e_aba_pessoas` | 2 | Quando a linha envolve o usuário, mostrar "Copiar Pix" e "Já paguei" nela mesma, como no design 1d (Acerto final). | HE |
| HE16 | Amigos | H4 | O cartão de Amigos tem "Pagar com Pix" e "Ver contas", mas não tem o "marcar como pago" (✓) que existe no cartão da inicial. A mesma dívida tem dois fluxos de pagamento diferentes. | `tela_amigo_pagar_pix`, `t07a_copiar_pix` | 2 | Usar o mesmo par de ações (copiar + "Já paguei") nos dois cartões. | HE (parte dos rótulos está no lote) |
| HE17 | Criar conta / Trocar senha | H5 | Não aparecem os requisitos de senha (tamanho mínimo, caracteres), nem antes nem durante a digitação. Criar conta não pede confirmação de senha. Trocar senha pede, mas também não mostra as regras. | `tela_criar_conta`, `tela_perfil_senha` | 2 | Colocar uma ajuda abaixo do campo ("mínimo 8 caracteres") com validação em tempo real. | HE |
| HE18 | Transversal | H10 | O app não tem nenhuma ajuda contextual. Termos como "Acerto sugerido", "Sua parte", "Envelope", "Realizado" e "Vincular a um envelope" não têm "?", glossário nem primeiro uso guiado. O único apoio são os subtítulos dos cartões, que são bons mas curtos. | `t04a_aniversario`, `t03a_planejar`, `tela_viagem_nova_despesa` | 2 | Pôr um ícone "?" nos 3 ou 4 conceitos centrais, com folha explicativa de 2 linhas, e um onboarding curto de 3 telas no primeiro login. | HE |
| HE19 | Panela › menu ⋯ | H3 (H7) | Não aparece nenhum caminho para encerrar ou finalizar a panela. O menu tem Configurações, Resumo em PDF e Convidar. O chip "ABERTA" e a aba "abertas e finalizadas" sugerem esse ciclo, e o design 1d prevê "Acerto final · encerrada". Pode ser que isso esteja dentro de Configurações, que hoje é placeholder. | `t06c_menu_tres_pontos`, `t06l_aba_panelas` | 2 | Colocar "Encerrar panela" visível no menu ou no fim do Acerto, com confirmação. | HE |
| HE20 | Novidades | H7 (H1) | Os itens das notificações não levam a lugar nenhum (nada indica que são tocáveis) e o cabeçalho diz "tudo lido" sem marcar o que era novo. O piloto já tinha notado que faltam botões de Aceitar/Recusar. A lente heurística acrescenta que não dá para ir da notificação até a despesa ou a panela. | `t06k_sino` | 2 | Fazer cada item abrir a panela ou a despesa e marcar os não lidos com o ponto `receber` previsto no design 1i. | HE (amplia piloto) |
| HE21 | Panela › Despesas / Sugestões IA | H6 | Os ícones de categoria não ajudam a reconhecer o gasto. "Bolo e salgados" e "Decoracao" usam a mesma cesta. Na sugestão da IA, "Bolo de aniversário" leva o ícone de carne e "Decoração" o de caixa. | `t06b_aba_despesas`, `t06g_sugestoes_ia_churrasco` | 1 | Com a lista única de categorias (HE04), mapear um ícone por categoria e usar "Outros" como fallback. | HE |
| HE22 | Planejamento › Evento | H4 | O cartão mostra Data → Local → Orçamento, e o diálogo pede Local → Data → Hora → Orçamento. A hora preenchida nunca aparece no cartão. | `t03a_planejar`, `t03b_toque_orcamento` | 1 | Usar a mesma ordem nos dois e exibir a hora junto da data. | HE |
| HE23 | Transversal (avatares) | H4 | A mesma pessoa aparece com cores diferentes: em Resumo cada membro tem um tom do `share[]`, em Pessoas todos são neutros, Alex é verde na inicial e cinza escuro no Perfil. A pilha do cabeçalho muda de ordem entre visitas ("BL CR +1" → "BL AS +1"). | `t04a_aniversario`, `t04d_despesa_salva`, `t06e_aba_pessoas`, `t08a_perfil` | 1 | Dar uma cor estável por pessoa (hash do id) e ordem fixa na pilha. | HE |
| HE24 | Transversal (números) | H4 (H8) | Os valores negativos usam hífen ("-R$ 60,00"), mas o design pede o sinal de menos tipográfico ("−R$ 157,50"). Em Space Grotesk grande, o hífen fica curto e alto. | `t07a_copiar_pix`, `t06b_aba_despesas`, `tela_amigos` | 1 | Formatar os negativos com U+2212 no formatador de moeda. | HE |
| HE25 | Saldo › Resolver agora | H6 | O subtítulo corta exatamente o dado que habilita a ação: "Aniversário da Bruna · chave Pix cad…". | `t01b_apos_login`, `t07a_copiar_pix` | 1 | Quebrar em 2 linhas ou abreviar para "Pix ok". | HE (talvez mude com o lote de Pix) |
| HE26 | Saldo › copiar Pix | H8 | O feedback sai em dobro: a faixa inline "Código copiado — marque como pago quando enviar" e mais um toast "Código Pix copiado — cole no app do seu banco". O toast ainda cobre o cartão de panela logo abaixo. | `t07a_copiar_pix` | 1 | Manter só a faixa inline, como previsto no handoff, e levar o "cole no app do seu banco" para dentro dela. | HE |
| HE27 | Amigos | H2 | Duda, com "Nenhuma panela juntos ainda", aparece na seção "EM DIA". Para quem nunca dividiu nada, "em dia" não descreve a relação. | `tela_amigos` | 1 | Criar uma terceira seção, "Sem contas ainda", ou mudar o rótulo para "Sem pendências". | HE |
| HE28 | Amigos › busca | H3 | O campo de busca não tem botão para limpar (×). Para voltar à lista completa é preciso apagar letra por letra. | `tela_amigos_busca` | 1 | Mostrar um × quando houver texto. | HE |
| HE29 | Amigos › Convidar amigo | H10 | "Envie um convite pelo e-mail cadastrado no Panela" não explica o que acontece se a pessoa não tiver conta, nem existe outra forma de convidar (link ou WhatsApp). | `tela_adicionar_amigo` | 1 | Explicar o caso sem conta e oferecer "Compartilhar link de convite". | HE |
| HE30 | Transversal (formulários) | H4 | O campo opcional é marcado de três jeitos: "opcional" em minúsculas (Nova panela), "OPCIONAL" em badge maiúsculo (Nova despesa) e "pode deixar pra depois" (Criar conta). | `t02c_nova_panela`, `tela_viagem_nova_despesa`, `tela_criar_conta` | 1 | Usar um componente de badge "opcional" padronizado. | HE |
| HE31 | Nova despesa › Vincular a um envelope | H1 | O chip do envelope mostra só "previsto R$ 200,00". Não diz quanto já foi gasto nem quanto resta, que é justamente o que importa na hora de lançar. | `tela_viagem_nova_despesa` | 1 | Mostrar "R$ 200 · restam R$ 140" no chip. | HE |
| HE32 | Saldo › Panelas abertas | H8 | Depois de criar a "Viagem", a panela vazia e "em dia" passou a aparecer acima do "Aniversário", que tem dívida. A ordem não segue a prioridade de ação. | `t07a_copiar_pix`, `tela_saldo_tema_escuro` | 1 | Ordenar com pendência primeiro e depois por atividade recente. | HE |
| HE33 | Novidades | H8 | Há texto redundante: "Nova despesa em **Aniversário da Bruna**: …" e, na linha de baixo, "há 8 min · Aniversário da Bruna". | `t06k_sino` | 1 | Tirar o nome da panela de um dos dois lugares. | HE |
| L1 | Panela | H6 (H10) | O resumo de despesas por IA não é encontrável (a tarefa 6 do piloto falhou). | `t06a_resumo_rolado`, `t06c_menu_tres_pontos` | 4 | (ver piloto A1) | **Lote, já em correção** |
| L2 | Panela nova | H1 | Os convidados pendentes não aparecem em lugar nenhum ("1 pessoa"). | `t02e_panela_criada`, `tela_viagem_pessoas` | 3 | (ver piloto A3) | **Lote, já em correção** |
| L3 | Campos de valor | H5 | Digitar "600" vira R$ 6,00. | `t03c_orcamento_digitado` | 3 | (ver piloto A4) | **Lote, já em correção** |
| L4 | Panelas / Amigos / Perfil | H1 | Os valores ficam desatualizados depois de lançar despesa. | `t06l_aba_panelas`, `tela_amigos`, `t08a_perfil` | 3 | (ver piloto M1/B1) | **Lote, já em correção** |
| L5 | Transversal | H3 | Seis entradas levam a "Tela ainda não implementada" ou "não disponível". | `t06d_resumo_pdf`, `t06h_config_panela`, `t06i_botao_compartilhar` | 3 | (ver piloto M5) | **Lote, já em correção** |
| L6 | Saldo / Amigos | H4 (H6) | "Copiar código Pix" e "Pagar com Pix" são rótulos diferentes para a mesma ação, e a chave não aparece antes de copiar. | `t07a_copiar_pix`, `tela_amigo_pagar_pix` | 2 | (ver piloto M8) | **Lote, já em correção** |
| P1 | Nova despesa | H1 (H6) | Não existe o campo "Quem pagou": o app assume que foi você e não diz isso. | `t04b_nova_despesa` | 3 | (ver piloto M2) | Piloto, fora do lote |
| P2 | Nova panela | H3 (H5) | O BACK descarta o formulário preenchido sem perguntar. | `t02b_nome` | 3 | (ver piloto M6) | Piloto, fora do lote |
| P3 | Planejar com IA | H2 (H3) | A sugestão sai fora de contexto (churrasco para 10 pessoas) e dispara sozinha. | `t06f_planejar_com_ia`, `t06g_sugestoes_ia_churrasco` | 3 | (ver piloto A2) | Piloto, fora do lote |
| P4 | Nova despesa | H9 (H1) | "fecha em R$ 0,00" é ambíguo e não muda. | `t04c_despesa_preenchida` | 2 | (ver piloto M3) | Piloto, fora do lote |
| P5 | Perfil | H5 | "Sair" desloga sem confirmação. | `tela_sair` | 2 | (ver piloto, baixa) | Piloto, fora do lote |
| P6 | Abas raiz | H4 | O BACK numa aba raiz fecha o app em vez de voltar para Saldo. | — | 2 | (ver piloto, baixa) | Piloto, fora do lote |
| P7 | Transversal | H6 | Os botões só com ícone (sino, ✓, +, compartilhar) não têm rótulo de acessibilidade. | `t01b_apos_login` | 2 | (ver piloto, baixa) | Piloto, fora do lote |

---

## 3. Resumos

### Números gerais
- **46 achados** no total: 33 novos (HE), 6 que coincidem com o lote em correção (L) e 7 do piloto que ficaram fora do lote (P).
- Por severidade: **sev. 4: 1** (L1) · **sev. 3: 10** · **sev. 2: 22** · **sev. 1: 13** · sev. 0: 0.
- Só entre os 33 achados novos: sev. 3: 3 · sev. 2: 17 · sev. 1: 13.

### Por heurística

| Heurística | Achados | Sev. máx. | IDs |
|---|---|---|---|
| H1 Visibilidade do status | 5 | 3 | HE08, HE31, L2, L4, P1 |
| H2 Correspondência com o mundo real | 3 | 3 | HE06, HE27, P3 |
| H3 Controle e liberdade | 5 | 3 | HE01, HE19, HE28, L5, P2 |
| H4 Consistência e padrões | **12** | 2 | HE04, HE07, HE12, HE13, HE14, HE16, HE22, HE23, HE24, HE30, L6, P6 |
| H5 Prevenção de erros | 7 | 3 | HE02, HE03, HE09, HE10, HE17, L3, P5 |
| H6 Reconhecimento vs. memorização | 4 | **4** | HE21, HE25, L1, P7 |
| H7 Flexibilidade e eficiência | 2 | 2 | HE15, HE20 |
| H8 Estética e minimalismo | 4 | 2 | HE05, HE26, HE32, HE33 |
| H9 Recuperação de erros | 2 | 2 | HE11, P4 |
| H10 Ajuda e documentação | 2 | 2 | HE18, HE29 |

Leitura: o maior volume está em **consistência (H4)**: vocabulário, categorias, cores e componentes que mudam entre telas. Os problemas mais graves estão em **prevenção de erros e controle (H5/H3)**, porque ações financeiras não têm validação nem caminho de volta.

### Por tela

| Tela | Achados | Sev. máx. |
|---|---|---|
| Transversal (várias telas) | 10 | 3 |
| Panela (Resumo/Despesas/Pessoas/menu) | 9 | 4 |
| Planejamento (Evento, envelopes, sugestões IA) | 6 | 2 |
| Saldo (inicial) | 4 | 3 |
| Nova despesa | 4 | 3 |
| Amigos | 4 | 2 |
| Novidades | 3 | 2 |
| Nova panela | 2 | 3 |
| Perfil | 2 | 3 |
| Login / Criar conta | 1 | 2 |
| Panelas (aba) | 1 | 2 |

---

## 4. Pontos fortes observados

- **H1/H8 na inicial:** o objetivo do redesenho foi alcançado. A tela abre respondendo "quanto devo e o que faço" (saldo grande, "Você deve" e "Vão te pagar" lado a lado, e "Resolver agora" com o Pix logo na primeira dobra). A tarefa 7 do piloto levou 1 toque.
- **Feedback de divisão antes de salvar (H1/H5):** Nova despesa mostra a cota de cada pessoa e a barra de participação em tempo real, e não deixa salvar com valor zero (`tela_viagem_nova_despesa`).
- **Contadores que explicam a consequência (H1):** Nova panela mostra "Você + 2 pessoas · divisão igual entre 3", e "Você" aparece fixo como organizador (`t02d_preenchido`).
- **Estados vazios bem escritos (H1/H10):** "Tudo certo por aqui — ninguém deve nada no momento", "Nenhum envelope ainda. Adicione um item à mão ou peça sugestões pra IA…" e "Sem envelopes ainda — as categorias aparecem aqui…" dizem o que fazer em seguida (`t02e`, `t03a`).
- **IA sob controle do usuário (H3):** as sugestões chegam com valores editáveis e um "Descartar" claro, e nada é gravado sem confirmação (`t06g`). O problema está no conteúdo e na pré-seleção, não no controle.
- **Impacto pessoal em cada despesa (H6):** "Você pagou · dividido entre 3" com "+R$ 60,00" ou "−R$ 20,00" logo abaixo do total poupa a conta de cabeça (`t06b`).
- **Cor de dívida coerente:** "a pagar" aparece sempre em `pagar` (vermelho-tijolo) na inicial, no acerto, em Pessoas, em Amigos e nas Novidades. O "Você" em destaque no acerto ajuda a achar a própria linha.
- **Diálogos padronizados (H4):** Evento, Envelope, Pix, Nome/e-mail, Senha e Convidar amigo têm o mesmo esqueleto (ícone em bolha, título, campos rotulados, Cancelar à esquerda e ação verde à direita).
- **Login e cadastro na mesma tela (H3/H7):** trocar Entrar ↔ Criar conta mantém o e-mail e a senha já digitados. Os campos de senha têm o botão de mostrar/ocultar. A chave Pix no cadastro é opcional e diz por quê.
- **Tema escuro e identidade:** os tokens do handoff foram respeitados nos dois temas, com tipografia tabular nos valores, alvos de 44px e cartões com borda em vez de sombra. Splash, loader e ícone são coerentes com o fundo `paper` (`branding/`).
- **Amigos organizados por estado:** "Contas abertas" e "Em dia", com busca incremental por nome ou e-mail.

---

## 5. Os 10 achados mais importantes fora do lote de correções

Ordenados por severidade e, dentro da mesma severidade, pelo impacto no fluxo principal (lançar → dividir → pagar). Esta lista só tem achados **novos** desta avaliação.

1. **HE01 (sev. 3, H3): despesa sem editar nem excluir.** Um lançamento errado fica no saldo de todos para sempre. Recomendação: detalhe da despesa com Editar/Excluir, confirmação e "Desfazer".
2. **HE02 (sev. 3, H5/H3): "marcar como pago" é só um ✓ sem rótulo e sem desfazer.** O botão muda um estado financeiro compartilhado e fica colado no botão primário. Recomendação: botão "Já paguei" → estado "Pago" com toast de desfazer (como no design 1d).
3. **HE03 (sev. 3, H5): chave Pix sem validação nem detecção de tipo.** Um erro de digitação faz os amigos pagarem a chave errada. Recomendação: detectar o tipo, aplicar máscara, validar e pré-visualizar antes de salvar.
4. **HE11 (sev. 2, H9/H1): botões principais desabilitados sem dizer o motivo.** Em Nova panela, o rodapé ("pode convidar depois") ainda aponta a causa errada. Recomendação: mostrar o requisito que falta junto ao botão.
5. **HE05 (sev. 2, H8/H4): três entradas de planejamento/IA com nomes parecidos, empurrando o "Acerto sugerido" para baixo.** Recomendação: um cartão "Planejar" único, posicionado depois do acerto quando já houver gastos. Atenção: o lote que deixa o resumo por IA visível vai pôr mais um cartão de IA nessa mesma aba, então vale decidir a hierarquia junto.
6. **HE06 (sev. 2, H2/H6): orçamento escondido no diálogo "Evento" e cinco nomes para a mesma ideia** (planejado, orçamento, teto, previsto, soma dos envelopes). Recomendação: cartão "Orçamento" próprio e vocabulário reduzido a "Orçamento" e "Reservado".
7. **HE15 (sev. 2, H7): o acerto sugerido e Pessoas mostram a dívida, mas não deixam pagar ali.** Recomendação: "Copiar Pix" e "Já paguei" na própria linha em que o usuário aparece.
8. **HE14 (sev. 2, H4): o verde aparece em valores e estados neutros em pelo menos 7 lugares além do "SUA PARTE"** (realizado, "3 amigos", "Pix cadastrado", chip ABERTA, chips selecionados, avatares). Isso quebra a regra semântica do projeto. Recomendação: varredura de cor tela por tela e correção também no handoff.
9. **HE10 (sev. 2, H5/H6): as sugestões da IA vêm todas pré-marcadas e truncadas.** Um toque adiciona R$ 1.110 sem que dê para ler os itens. Recomendação: começar desmarcado ou mostrar o total no botão, e permitir expandir o texto.
10. **HE04 (sev. 2, H4): duas listas de categorias diferentes** (despesa: Carne/Bebidas/Mercado; envelope: Comida/Bebida/…/Outros). Isso também atrapalha vincular despesa a envelope. Recomendação: uma lista única, com o mesmo nome e ícone nas duas telas.

Logo abaixo do corte ficaram **HE12** ("grupo" × "panela" nas notificações), **HE19** (sem caminho visível para encerrar a panela), **HE08** ("realizado" com duas regras e sem alerta de estouro) e **HE18** (nenhuma ajuda contextual).

**Fora do lote, mas vindos do piloto (não contam como descoberta desta avaliação):** pela lente heurística continuam com severidade 3 o **P1** (sem "Quem pagou"), o **P2** (BACK descarta formulário sem perguntar) e o **P3** (IA fora de contexto e disparando sozinha). Se o objetivo for limpar tudo o que for sev. ≥ 3 antes do teste com pessoas, esses três entram junto com HE01–HE03.
