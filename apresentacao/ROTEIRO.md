# Roteiro da apresentação (10 minutos)

Esqueleto inicial, criado antes do teste de usabilidade. Os slides de
resultado ficam com `[PENDENTE]` até existirem dados reais. Tempo total
planejado: **9:40** (20 s de folga). Ritmo de referência: cerca de 130
palavras por minuto (0:30 comporta umas 65 palavras de fala).

As citações curtas (autor, ano) seguem o que está em `TCC_Final/main.tex`.
O detalhe de cada referência, o papel no argumento e as perguntas da banca
sobre elas estão em `REFERENCIAS_CHAVE.md`.

| # | Slide | Tempo | Acumulado |
|---|---|---|---|
| 1 | Abertura | 0:20 | 0:20 |
| 2 | O problema | 0:45 | 1:05 |
| 3 | Pergunta e objetivo | 0:30 | 1:35 |
| 4 | O que já existe e o que falta | 0:45 | 2:20 |
| 5 | Bases do trabalho | 0:30 | 2:50 |
| 6 | Por que não só perguntar ao ChatGPT | 0:50 | 3:40 |
| 7 | Método | 0:35 | 4:15 |
| 8 | Arquitetura | 0:25 | 4:40 |
| 9 | Demo do app | 2:30 | 7:10 |
| 10 | Resultados do teste de usabilidade | 1:20 | 8:30 |
| 11 | Privacidade e LGPD | 0:30 | 9:00 |
| 12 | Conclusão, limitações e próximos passos | 0:40 | 9:40 |

De onde saíram os 30 s do slide novo: Problema (-5 s), Pergunta e
objetivo (-10 s), O que já existe (-5 s), Método (-5 s, porque as fontes
do método já foram apresentadas no slide 5) e Arquitetura (-5 s). Demo,
Resultados, LGPD e Conclusão ficaram intactos.

---

## 1. Abertura (0:20)
**Visual:** marca do Panela, título do trabalho, autor, orientador, AMF.
**Fala:** apresentação pessoal e o título em uma frase.

## 2. O problema (0:45)
**Visual:** uma situação do dia a dia (viagem, churrasco, república) com as
dores: quem pagou o quê, cobrança constrangedora, conta que não fecha.
Rodapé: "Gneezy, Haruvy e Yafe (2004)".
**Fala:** dividir despesas em grupo gera conflito e desconforto de
cobrança. E dividir igualmente não é neutro: num experimento em
restaurante, Gneezy, Haruvy e Yafe (2004) mostraram que, quando a conta é
dividida por igual, cada um gasta mais do que gastaria pagando sozinho.
Por isso o Panela aposta em combinar antes quanto e com quem se gasta.

## 3. Pergunta e objetivo (0:30)
**Visual:** a pergunta de pesquisa e o objetivo geral, curtos.
**Fala:** como o suporte integrado ao planejamento prévio e ao registro de
despesas pode reduzir conflitos e melhorar a coordenação financeira do
grupo. O objetivo é um app que torne esse processo mais organizado e
transparente.

## 4. O que já existe e o que falta (0:45)
**Visual:** tabela simples Splitwise / Tricount / Panela: registrar,
calcular saldos, planejar antes, IA com os dados do grupo. Rodapé:
"Análise do autor (uso direto dos apps); Alenazi e Sas (2023)".
**Fala:** os apps de maior adoção resolvem bem o acerto depois do gasto;
no uso direto, ambos levam direto ao registro, sem planejar antes. Essa
lacuna aparece também em outra área: Alenazi e Sas (2023) avaliaram 45
apps de orçamento pessoal e acharam pouco apoio a planejar, comparado a
registrar. É evidência adjacente, de finanças individuais, mas converge.
Não dizer "único" nem "primeiro": apps de nicho fazem partes isoladas.

## 5. Bases do trabalho (0:30)
**Visual:** cinco linhas no formato "referência → decisão que ela
sustenta", sem texto extra:
- Gneezy, Haruvy e Yafe (2004) → planejar antes de gastar (RF03)
- Alenazi e Sas (2023) → a lacuna entre registrar e planejar
- Clegg e Barker (1994), MoSCoW → o que entra no MVP (planejamento e IA
  como *Must Have*)
- Lima e Sá (2020), LGPD → enviar à IA só o necessário, avisar o usuário
  (RNF04), conta fora da IA
- Brooke (1996) + Lourenço, Carmona e Lopes (2022) → SUS na versão
  validada em português

**Fala (cerca de 65 palavras):** cinco fontes sustentam as decisões do
trabalho. Gneezy, Haruvy e Yafe: dividir igualmente faz o grupo gastar
mais, então o Panela planeja antes. Alenazi e Sas: apps de finanças
registram mais do que planejam, e essa é a lacuna. O MoSCoW definiu o
MVP. Lima e Sá, sobre a LGPD, limitaram o que vai para a IA. E o SUS, na
versão validada em português, mede a usabilidade.

## 6. Por que não só perguntar ao ChatGPT (0:50)
**Visual:** dois lados: "chat genérico" vs. "IA dentro do Panela".
Rodapé do item 2: "Lima e Sá (2020)".
**Fala:** pergunta que a banca já fez. Quatro diferenças:
1. a IA do Panela já recebe os dados reais do grupo, sem digitar nada;
2. a conta é exata, feita pelo sistema, e a IA só explica. Isso também
   vem da leitura da LGPD (Lima e Sá, 2020): o valor não depende de
   decisão automatizada, e o usuário pode conferir e contestar;
3. o resultado vira ação (envelopes de orçamento, Pix com o valor);
4. o grupo inteiro vê o mesmo estado, não fica numa conversa individual.

## 7. Método (0:35)
**Visual:** linha do tempo: revisão, requisitos (MoSCoW: Clegg e Barker,
1994), modelagem, desenvolvimento incremental, teste funcional, teste de
usabilidade (SUS: Brooke, 1996; versão pt-BR: Lourenço, Carmona e Lopes,
2022).
**Fala:** pesquisa aplicada, exploratória e descritiva (Gil, 2019).
Requisitos priorizados com MoSCoW. Avaliação com pelo menos 5
participantes, tarefas orientadas, SUS na versão traduzida e validada
para o português e perguntas próprias, de caráter exploratório. Sucesso
de tarefa: 80% concluem sem ajuda; critério definido antes do teste.

## 8. Arquitetura (0:25)
**Visual:** diagrama cliente (Flutter) → API REST (ASP.NET Core) →
PostgreSQL, e o serviço de IA (Claude) ao lado.
**Fala:** cálculo determinístico e auditável no servidor; IA só para
explicar e sugerir.

## 9. Demo do app (2:30)
**Visual:** app ao vivo (ver `DEMO.md`, a criar) com plano B em prints de
`imagens/telas/claro/`.
**Fala sugerida (sequência):** Início com o saldo e a pendência → panela
aberta → resumo por IA → planejamento com orçamento e sugestão da IA →
nova despesa vinculada a um envelope → copiar o Pix com o valor.
Ao abrir o planejamento, uma frase de ligação (sem acrescentar tempo):
"é aqui que entra o achado de Gneezy: combinar antes".

## 10. Resultados do teste de usabilidade (1:20)
**Visual:** `[PENDENTE: número de participantes, SUS médio e por
participante, taxa de conclusão por tarefa, 2 ou 3 falas marcantes]`.
Linha de referência no gráfico do SUS: média 68 (Sauro e Lewis, 2016);
faixas adjetivas de Bangor, Kortum e Miller (2008).
**Fala:** `[PENDENTE]`. Interpretar com cautela: amostra pequena,
avaliação formativa, resultados descritivos. A leitura do SUS usa a média
de referência de 68 e as faixas de Sauro e Lewis (2016), não Brooke
(1996) sozinho.

## 11. Privacidade e LGPD (0:30)
**Visual:** o que é tratado, o que vai para a IA e como foi minimizado.
Rodapé: "LGPD, art. 6º (finalidade, necessidade, transparência); Lima e
Sá (2020)".
**Fala:** gerar o resumo por uma API externa já é tratamento de dados
pessoais (Lima e Sá, 2020). Por isso: só os dados necessários vão para a
IA, o usuário é informado (RNF04), e no teste houve consentimento (TCLE)
e anonimização por código (P1, P2...).

## 12. Conclusão, limitações e próximos passos (0:40)
**Visual:** 3 frases de conclusão `[PENDENTE: depende dos resultados]`,
limitações (amostra, sessão única) e trabalhos futuros (notificações push,
pagamento integrado, comparação de preços em mercados próximos).
**Fala:** fechar respondendo a pergunta de pesquisa.
