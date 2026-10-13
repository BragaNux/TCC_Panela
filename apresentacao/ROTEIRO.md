# Roteiro da apresentação (10 minutos)

Esqueleto inicial, criado antes do teste de usabilidade. Os slides de
resultado ficam com `[PENDENTE]` até existirem dados reais. Tempo total
planejado: **9:40** (20 s de folga).

| # | Slide | Tempo | Acumulado |
|---|---|---|---|
| 1 | Abertura | 0:20 | 0:20 |
| 2 | O problema | 0:50 | 1:10 |
| 3 | Pergunta e objetivo | 0:40 | 1:50 |
| 4 | O que já existe e o que falta | 0:50 | 2:40 |
| 5 | Por que não só perguntar ao ChatGPT | 0:50 | 3:30 |
| 6 | Método | 0:40 | 4:10 |
| 7 | Arquitetura | 0:30 | 4:40 |
| 8 | Demo do app | 2:30 | 7:10 |
| 9 | Resultados do teste de usabilidade | 1:20 | 8:30 |
| 10 | Privacidade e LGPD | 0:30 | 9:00 |
| 11 | Conclusão, limitações e próximos passos | 0:40 | 9:40 |

---

## 1. Abertura (0:20)
**Visual:** marca do Panela, título do trabalho, autor, orientador, AMF.
**Fala:** apresentação pessoal e o título em uma frase.

## 2. O problema (0:50)
**Visual:** uma situação do dia a dia (viagem, churrasco, república) com as
dores: quem pagou o quê, cobrança constrangedora, conta que não fecha.
**Fala:** dividir despesas em grupo gera conflito e desconforto de
cobrança. Dividir igualmente ainda muda o comportamento de quem consome
(Gneezy, Haruvy e Yafe, 2004): por isso planejar antes importa.

## 3. Pergunta e objetivo (0:40)
**Visual:** a pergunta de pesquisa e o objetivo geral, curtos.
**Fala:** como integrar planejamento prévio, registro colaborativo e
síntese por IA para melhorar a coordenação financeira do grupo.

## 4. O que já existe e o que falta (0:50)
**Visual:** tabela simples Splitwise / Tricount / Panela: registrar,
calcular saldos, planejar antes, IA com os dados do grupo.
**Fala:** os apps de maior adoção resolvem bem o acerto depois do gasto;
o planejamento antes e a IA integrada aparecem, no máximo, isolados em
apps de nicho. Não dizer "único" nem "primeiro".

## 5. Por que não só perguntar ao ChatGPT (0:50)
**Visual:** dois lados: "chat genérico" vs. "IA dentro do Panela".
**Fala:** pergunta que a banca já fez. Quatro diferenças:
1. a IA do Panela já recebe os dados reais do grupo, sem digitar nada;
2. a conta é exata, feita pelo sistema, e a IA só explica;
3. o resultado vira ação (envelopes de orçamento, Pix com o valor);
4. o grupo inteiro vê o mesmo estado, não fica numa conversa individual.

## 6. Método (0:40)
**Visual:** linha do tempo: revisão, requisitos (MoSCoW), modelagem,
desenvolvimento incremental, teste funcional, teste de usabilidade (SUS).
**Fala:** pesquisa aplicada, exploratória e descritiva; avaliação com
pelo menos 5 participantes, tarefas orientadas, SUS e perguntas próprias.

## 7. Arquitetura (0:30)
**Visual:** diagrama cliente (Flutter) → API REST (ASP.NET Core) →
PostgreSQL, e o serviço de IA (Claude) ao lado.
**Fala:** cálculo determinístico e auditável no servidor; IA só para
explicar e sugerir.

## 8. Demo do app (2:30)
**Visual:** app ao vivo (ver `DEMO.md`, a criar) com plano B em prints de
`imagens/telas/claro/`.
**Fala sugerida (sequência):** Início com o saldo e a pendência → panela
aberta → resumo por IA → planejamento com orçamento e sugestão da IA →
nova despesa vinculada a um envelope → copiar o Pix com o valor.

## 9. Resultados do teste de usabilidade (1:20)
**Visual:** `[PENDENTE: número de participantes, SUS médio e por
participante, taxa de conclusão por tarefa, 2 ou 3 falas marcantes]`.
**Fala:** `[PENDENTE]`. Interpretar com cautela: amostra pequena,
avaliação formativa.

## 10. Privacidade e LGPD (0:30)
**Visual:** o que é tratado, o que vai para a IA e como foi minimizado.
**Fala:** consentimento e anonimização no teste; dados do grupo enviados ao
provedor de IA só no necessário; usuário informado (RNF04).

## 11. Conclusão, limitações e próximos passos (0:40)
**Visual:** 3 frases de conclusão `[PENDENTE: depende dos resultados]`,
limitações (amostra, sessão única) e trabalhos futuros (notificações push,
pagamento integrado, comparação de preços em mercados próximos).
**Fala:** fechar respondendo a pergunta de pesquisa.
