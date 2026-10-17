# Testes funcionais da API do Panela

Execução de 17/10/2026, 13:25:13 (rodada `20261017162513`), API em `http://localhost:8080`, código no commit `41cbdb0`. Gerado por `panela-app/scripts/testes-funcionais.mjs`; cada verificação compara a resposta da API com um valor esperado calculado à mão no script.

**Resultado:** 20 de 20 casos passaram; 90 de 90 verificações.

## Parte A: fluxos críticos e recursos

| Caso | Fluxo | O que verifica | Resultado | Verificações |
| :-- | :-- | :-- | :-- | :-- |
| FT-01 | Autenticação | Cadastro, login e acesso a área protegida | passou | 6/6 |
| FT-02 | Criação de grupo | Criar panela, convidar e aceitar | passou | 5/5 |
| FT-03 | Inclusão de participantes | Convidado pendente não entra no rateio | passou | 5/5 |
| FT-04 | Planejamento prévio | Evento, orçamento e reservas com progresso | passou | 5/5 |
| FT-05 | Cadastro de despesa | Divisões igual, valor fixo e só de quem pagou; validações | passou | 8/8 |
| FT-06 | Cálculo de saldos | Saldos e acerto mínimo conferidos à mão | passou | 6/6 |
| FT-07 | Cálculo de saldos | Divisão automática fecha no centavo (R$ 100 entre 3) | passou | 3/3 |
| FT-08 | Visualização de saldo | Saldo consolidado do Início soma todas as panelas | passou | 3/3 |
| FT-09 | Geração de relatório | Relatório em PDF e resumo financeiro | passou | 3/3 |
| FT-10 | Resumo por IA | Resumo em linguagem natural do grupo | passou | 3/3 |
| FT-11 | Planejamento prévio | Alerta de orçamento em 80% e ao passar de 100% | passou | 4/4 |
| FT-12 | Cadastro de despesa | Categoria: reserva, valor inválido e IA | passou | 3/3 |
| FT-13 | Cadastro de despesa | Notificação só para quem entrou na divisão | passou | 3/3 |
| FT-14 | Encerramento | Encerrar: regras, resumo de fechamento e acerto depois | passou | 9/9 |
| FT-15 | Planejamento prévio | Busca de local (OpenStreetMap) | passou | 3/3 |

## Parte B: permissões (o que quem não é membro não pode fazer)

| Caso | Fluxo | O que verifica | Resultado | Verificações |
| :-- | :-- | :-- | :-- | :-- |
| PB-01 | Permissões | Quem não é membro não lê dados da panela | passou | 9/9 |
| PB-02 | Permissões | Quem não é membro não altera a panela | passou | 5/5 |
| PB-03 | Permissões | Ninguém entra numa panela sem convite | passou | 2/2 |
| PB-04 | Permissões | Só quem criou exclui a panela | passou | 3/3 |
| PB-05 | Permissões | Rotas de diagnóstico não ficam abertas | passou | 2/2 |

## Detalhe de cada verificação

### FT-01: Cadastro, login e acesso a área protegida (passou, 1178 ms)

- [ok] cadastro devolve token: token com 575 caracteres
- [ok] login correto devolve token: HTTP 200
- [ok] senha errada é recusada (401): HTTP 401
- [ok] e-mail repetido é recusado: HTTP 400
- [ok] rota protegida sem token = 401: HTTP 401
- [ok] rota protegida com token = 200: HTTP 200

### FT-02: Criar panela, convidar e aceitar (passou, 245 ms)

- [ok] panela criada com id: 6a834593-726e-4ef7-9f71-04310fb6dadb
- [ok] aparece na lista de quem criou: 1 panelas na lista
- [ok] convidado recebe a notificação de convite: Ana Prado convidou você para o grupo 'Churrasco FT 20261017162513'. Aceite ou recuse o convite.
- [ok] convidado fica pendente (status 0) até aceitar: status 0
- [ok] após aceitar, os 3 são membros ativos: 3 ativos

### FT-03: Convidado pendente não entra no rateio (passou, 274 ms)

- [ok] membro adiciona convidado: HTTP 200
- [ok] convidado aparece como pendente: status 0
- [ok] despesa com divisão automática criada: HTTP 200
- [ok] rateio só entre os 3 ativos (pendente fora): 3 participantes
- [ok] convite recusado sai da lista: 3 membros

### FT-04: Evento, orçamento e reservas com progresso (passou, 249 ms)

- [ok] evento salvo (local e orçamento): Sítio do Léo, Santa Maria, R$ 600,00
- [ok] membro vê as 4 reservas: 4 reservas
- [ok] soma das reservas = R$ 510,00: R$ 510,00
- [ok] responsável registrado na reserva: Bebidas: Beto
- [ok] categoria fora da lista é recusada: HTTP 400

### FT-05: Divisões igual, valor fixo e só de quem pagou; validações (passou, 142 ms)

- [ok] divisão automática igual (Ana paga R$ 300): HTTP 200
- [ok] valor fixo 30 + 30 + 30 (Beto paga R$ 90): HTTP 200
- [ok] só de quem pagou (Caio 100%, Ana 0%): HTTP 200
- [ok] cota de 0% não conta como participação: 1 participante(s)
- [ok] categoria e reserva gravadas na despesa: comida, reserva vinculada
- [ok] valor zero é recusado: HTTP 400
- [ok] cota para quem não é membro é recusada: HTTP 400
- [ok] divisão só com cotas zeradas é recusada: HTTP 400

### FT-06: Saldos e acerto mínimo conferidos à mão (passou, 56 ms)

- [ok] Ana: +R$ 170,00: R$ 170,00
- [ok] Beto: -R$ 40,00: R$ -40,00
- [ok] Caio: -R$ 130,00: R$ -130,00
- [ok] soma dos saldos = 0: R$ 0,00
- [ok] acerto em 2 transferências (o mínimo): Caio->Ana R$ 130,00; Beto->Ana R$ 40,00
- [ok] Caio paga R$ 130,00 e Beto R$ 40,00 para Ana: Caio->Ana R$ 130,00; Beto->Ana R$ 40,00

### FT-07: Divisão automática fecha no centavo (R$ 100 entre 3) (passou, 86 ms)

- [ok] despesa criada: HTTP 200
- [ok] soma dos saldos = 0 (nenhum centavo some): R$ 66,66 / R$ -33,33 / R$ -33,33 (soma R$ 0,00)
- [ok] quem pagou recebe R$ 66,66 ou R$ 66,67: R$ 66,66

### FT-08: Saldo consolidado do Início soma todas as panelas (passou, 65 ms)

- [ok] Caio deve R$ 163,33 no total (±1 centavo): R$ -163,33
- [ok] uma pendência por panela, com o id da panela: 2 pendências
- [ok] Ana recebe o que Beto e Caio devem somados: R$ 236,66 = R$ 163,33 + R$ 73,33

### FT-09: Relatório em PDF e resumo financeiro (passou, 1870 ms)

- [ok] PDF gerado para membro (200): HTTP 200
- [ok] arquivo é PDF de verdade (%PDF): application/pdf, 83231 bytes
- [ok] resumo traz as transferências com nomes: 2 transferências

### FT-10: Resumo em linguagem natural do grupo (passou, 1103 ms)

- [ok] resposta 200 com texto: 165 caracteres
- [ok] não é mensagem de erro da IA: Pra fechar a conta do churrasco de sábado: a Ana tem R$ 170,00 pra receber, enqu
- [ok] cita pessoas do grupo: Pra fechar a conta do churrasco de sábado: a Ana tem R$ 170,00 pra receber, enquanto o Caio precisa pagar R$ 130,00 e o Beto, R$ 40,00, e assim todo mundo sai q

### FT-11: Alerta de orçamento em 80% e ao passar de 100% (passou, 219 ms)

- [ok] 85% da reserva: 1 alerta: A reserva 'Bebidas' da panela 'Alertas FT 20261017162513' chegou a 85%: R$ 85,00 de R$ 100,00.
- [ok] passou de 100%: novo alerta de estouro: 2 alertas
- [ok] acima do limite não repete o aviso: 2 alertas
- [ok] acerto via Pix não conta como gasto (sem alerta novo): 2 alertas

### FT-12: Categoria: reserva, valor inválido e IA (passou, 945 ms)

- [ok] categoria inválida sem reserva fica vazia: categoria null
- [ok] categoria inválida com reserva herda a da reserva: categoria bebida
- [ok] IA classifica "Posto Shell" como transporte: HTTP 200, transporte

### FT-13: Notificação só para quem entrou na divisão (passou, 23 ms)

- [ok] Beto é avisado da picanha com a cota dele (R$ 100,00): Nova despesa em 'Churrasco FT 20261017162513': Picanha e linguiça por Ana Prado | R$ 100,00
- [ok] Beto não é avisado do gelo (despesa só do Caio): nenhuma
- [ok] quem pagou não recebe aviso da própria despesa: ok

### FT-14: Encerrar: regras, resumo de fechamento e acerto depois (passou, 175 ms)

- [ok] quem não criou não encerra (403): HTTP 403
- [ok] panela sem despesa não encerra (400): HTTP 400
- [ok] criador encerra (200): HTTP 200
- [ok] Beto recebe o resumo com total, parte e saldo: A panela 'Churrasco FT 20261017162513' foi encerrada. Gasto total de R$ 440,00. Sua parte foi R$ 130,00 e você ainda deve R$ 40,00. | R$ -40,00
- [ok] panela encerrada não aceita gasto novo (400): HTTP 400
- [ok] panela encerrada não deixa apagar gasto (400): HTTP 400
- [ok] dívida da panela encerrada continua no saldo do Início: 2 pendências
- [ok] acerto via Pix é aceito na panela encerrada: HTTP 200
- [ok] depois do acerto, a pendência some: 1 pendência(s)

### FT-15: Busca de local (OpenStreetMap) (passou, 988 ms)

- [ok] responde 200 com sugestões: 5 sugestões
- [ok] primeira sugestão traz nome e texto pra preencher: Parque Farroupilha, Porto Alegre
- [ok] menos de 3 letras não consulta (lista vazia): 0

### PB-01: Quem não é membro não lê dados da panela (passou, 132 ms)

- [ok] bloqueado: detalhes da panela: HTTP 403
- [ok] bloqueado: membros (e-mail e chave Pix): HTTP 403
- [ok] bloqueado: lista de despesas: HTTP 403
- [ok] bloqueado: saldos: HTTP 403
- [ok] bloqueado: transferências sugeridas: HTTP 403
- [ok] bloqueado: relatório em PDF: HTTP 403
- [ok] bloqueado: rateio (rota antiga): HTTP 403
- [ok] bloqueado: planejamento: HTTP 403
- [ok] bloqueado: resumo por IA: HTTP 403

### PB-02: Quem não é membro não altera a panela (passou, 66 ms)

- [ok] bloqueado: renomear a panela: HTTP 403
- [ok] bloqueado: lançar despesa: HTTP 403
- [ok] bloqueado: apagar despesa de outra panela: HTTP 403
- [ok] bloqueado: alterar o planejamento: HTTP 403
- [ok] bloqueado: encerrar a panela: HTTP 403

### PB-03: Ninguém entra numa panela sem convite (passou, 97 ms)

- [ok] bloqueado: entrar direto como membro: HTTP 403, 2 ativos
- [ok] bloqueado: se convidar para a panela: HTTP 403, 2 membros

### PB-04: Só quem criou exclui a panela (passou, 144 ms)

- [ok] bloqueado: quem não é membro excluir: HTTP 403
- [ok] bloqueado: membro que não criou excluir: HTTP 403
- [ok] quem criou consegue excluir: HTTP 204

### PB-05: Rotas de diagnóstico não ficam abertas (passou, 14 ms)

- [ok] bloqueado sem login: teste de envio de e-mail: HTTP 401
- [ok] bloqueado sem login: checagem do banco: HTTP 403

## Resumo gerado pela IA no FT-10 (evidência)

> Pra fechar a conta do churrasco de sábado: a Ana tem R$ 170,00 pra receber, enquanto o Caio precisa pagar R$ 130,00 e o Beto, R$ 40,00, e assim todo mundo sai quite.

O PDF gerado no FT-09 fica em `relatorio-exemplo.pdf`, nesta pasta.
