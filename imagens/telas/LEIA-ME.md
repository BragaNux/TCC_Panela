# Capturas de tela do Panela (versão atual para o TCC)

- **Dispositivo:** Google Pixel 10 Pro **emulado** (Android 17 / API 37), tela 1280 × 2856 px.
- **Data das capturas:** tema claro em 14/10/2026 e 17/10/2026; tema escuro em 14/10/2026. Em 17/10 foram refeitas no claro as telas `06`, `06b`, `10`, `10b` e `11` (reservas no lugar de envelopes, campos com R$, divisão que pode ser desligada) e entraram as telas `17` a `24b` (busca de local, reserva pela descrição, despesa só sua, alerta de orçamento, encerramento e relatório em PDF). O escuro ainda está na versão de 14/10.
- **Arquivos:** PNG gerados direto pelo `adb exec-out screencap`, no tamanho exato da tela, sem recorte nem edição.
- **Barra de status:** "modo demo" do Android (relógio fixo 9:41, bateria cheia, sem notificações). Exceção: `16_notificacao_push`, que mostra a bandeja de notificações de propósito.
- **Dados:** **fictícios, só para demonstração**, gerados pelo `panela-app/scripts/teste-usabilidade.mjs reset` e completados por script (despesa "Decoração" de R$ 90 paga pelo Alex, chave Pix do Alex e a panela "Viagem de fim de semana" com planejamento e dois convites pendentes). Nenhuma pessoa real aparece. Os textos de IA foram gerados na hora pela API da Anthropic, então mudam a cada geração e diferem entre o claro e o escuro.
- **Pastas:** `claro/` (tema claro) e `escuro/` (tema escuro), com os mesmos nomes de arquivo. `15_icone_gaveta`, `16_notificacao_push` e as telas `17` a `24b` existem só no claro.
- **Versão anterior** (13/10/2026, login antigo): `legado_2026-10-13/`.

## O que cada arquivo mostra (serve de base para a legenda)

| Arquivo | Conteúdo |
|---|---|
| `01_splash` | Tela de abertura nativa com o ícone do Panela (segue o tema do sistema). |
| `02_boas_vindas` | Boas-vindas: a ilustração do cupom dividido em três partes, uma para cada pessoa, a frase "Divida a conta, não a amizade." e os botões "Criar conta" e "Já tenho conta". |
| `02b_entrar` | Formulário de acesso numa folha que sobe por cima da boas-vindas: e-mail, senha e o atalho para criar conta. |
| `03_inicio` | Início (Saldo): saldo geral do usuário (−R$ 60,00), a pendência "Pagar Bruna Lima" com o botão de copiar o código Pix e as panelas abertas. |
| `04_panelas` | Lista de panelas abertas, com pessoas, despesas, total, a situação do usuário em cada uma e a barra de quem pagou o quê. |
| `05_nova_panela` | Criação de panela preenchida: nome, descrição e amigos marcados, com divisão igual entre 3. |
| `06_panela_resumo` | Detalhe da panela "Aniversário da Bruna", aba Resumo: total, parte do usuário, quem pagou o quê e o acerto sugerido (mínimo de transferências). |
| `06b_panela_resumo_ia` | Mesma aba rolada até o card "Entender as contas com IA", com o resumo gerado pela IA. |
| `07_panela_despesas` | Aba Despesas: as despesas do dia, com o pagador e o impacto de cada uma no saldo do usuário. |
| `08_detalhe_despesa` | Detalhe de uma despesa em bottom sheet: valor, quem pagou, data, entre quantos foi dividida e a opção de excluir. |
| `09_panela_pessoas` | Aba Pessoas: o saldo de cada membro na panela e a chave Pix de cada um. |
| `09b_pessoas_convites_pendentes` | Aba Pessoas da "Viagem de fim de semana": o organizador e os convites ainda pendentes. |
| `10_planejamento` | Planejamento da viagem: data (14/11/2026), local (Gramado), orçamento de R$ 600,00 e as reservas por tipo de gasto (Combustível R$ 200, Hospedagem R$ 300), com o aviso de R$ 100,00 do orçamento ainda sem reserva. |
| `10b_sugestoes_ia` | Itens sugeridos pela IA para cobrir os R$ 100,00 que faltam no orçamento, que o usuário revisa antes de adicionar. |
| `11_nova_despesa` | Registro de despesa preenchido: R$ 120,00, "Pizza da festa", categoria Comida, "Dividir com a panela" ligado e divisão igual (R$ 40,00 para cada um). |
| `12_amigos` | Amigos: quem tem conta aberta com o usuário (com o botão do Pix) e quem está em dia. |
| `13_novidades` | Novidades (notificações dentro do app): despesas novas, convites, entradas em panela e pedidos de amizade. |
| `14_perfil` | Perfil: chave Pix cadastrada, estatísticas, dados da conta e o seletor de tema escuro. |
| `15_icone_gaveta` | Gaveta de aplicativos do Android com o ícone "Panela" instalado (só no tema claro). |
| `16_notificacao_push` | Notificação push recebida com o app fechado: "Nova despesa em Aniversário da Bruna", com quem pagou e a parte do usuário (só no tema claro). |
| `17_evento_data_local` | Diálogo do evento no planejamento: o campo Local sugerindo lugares do OpenStreetMap enquanto se digita ("Gramado lago negro"), a data em partes (dia, mês, ano) com o calendário ao lado, a hora opcional e o orçamento com R$. |
| `18_nova_despesa_reserva_auto` | Nova despesa "Gasolina" de R$ 180,00 na viagem: o app marcou sozinho a reserva Combustível e a categoria Transporte pela descrição, com a legenda "Escolhida pela descrição. Toque na reserva pra desfazer." |
| `19_despesa_so_sua` | Nova despesa com "Dividir com a panela" desligado: entra no total da panela, mas ninguém fica devendo ("só você"). |
| `20_alertas_orcamento` | Novidades com o alerta de orçamento ("A reserva Combustível ... chegou a 90%: R$ 180,00 de R$ 200,00") e o resumo de encerramento enviado a cada pessoa (total, parte dela e saldo). |
| `21_fechar_panela` | Fim da aba Resumo para quem criou a panela: card "Fechar a panela" com "Ver relatório", "Compartilhar" e "Encerrar panela". |
| `21_fechar_panela_membro` | O mesmo card para quem não criou a panela: explica que quem criou (Bruna Lima) encerra e deixa o relatório parcial disponível. |
| `22_encerrar_confirmacao` | Confirmação antes de encerrar: o que acontece (ninguém mais lança despesa, cada um recebe o resumo final, relatório pronto). |
| `23_panela_encerrada` | Panela encerrada: selo "ENCERRADA", card com a data, gasto total, parte e saldo do usuário e os botões do relatório; sem o botão de nova despesa. |
| `24_relatorio_pdf` | Relatório final em PDF da viagem encerrada, aberto no leitor do Android: totais, "Como fechar a conta", quem pagou e quem consumiu, categorias, planejado e realizado, despesas. |
| `24b_relatorio_parcial` | Relatório parcial em PDF da panela aberta "Aniversário da Bruna" (3 pessoas): as transferências com a chave Pix de quem recebe, o resumo da IA e a tabela de saldos. |

## Observações

- No `16_notificacao_push`, a bandeja também mostra notificações do próprio Android do emulador ("Set a screen lock", "Virtual SD card"), que não são do app.
- Na descrição da `05_nova_panela` não há acentos: o texto foi digitado pelo `adb`, que não envia caracteres acentuados.
- A saudação ("Bom dia") usa o fuso do aparelho; durante as capturas o fuso do emulador foi trocado para America/Sao_Paulo e voltou para GMT no final.
- O cenário do teste de usabilidade foi resetado depois das capturas (saldo do participante: −R$ 120,00).
- Para as telas `17` a `24b` a viagem ganhou uma despesa "Gasolina" de R$ 180,00 (para disparar o alerta de 90% da reserva) e foi encerrada pelo Alex. A `13_novidades` é anterior e não mostra esses avisos; a `20_alertas_orcamento` mostra.
- Os relatórios em PDF (`24`, `24b`) foram gerados pela API local no momento da captura; o texto da IA no `24b` muda a cada geração.
