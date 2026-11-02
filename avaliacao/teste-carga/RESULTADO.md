# Teste de carga da API na VM da AMF (02/11/2026)

**Objetivo:** saber se a VM cedida pela AMF aguenta o uso do app com folga.

**Como foi feito:** `node panela-app/scripts/teste-carga.mjs`, rodado a partir
do PC do autor, pela internet, contra `https://api.panela.host:9443`. O teste
foi autorizado pelo autor e feito de madrugada (por volta das 5h30), fora do
horário em que os participantes do teste de usabilidade usam o app.

- **Só leitura:** nada é gravado no banco.
- **Conta:** p15, uma conta de teste sem uso.
- **Rotas:** a mesma mistura de quem abre o app (saúde, saldo do Início,
  lista de panelas, uma panela, despesas, saldos e acerto sugerido).
- **Execução:** cada degrau dura 20 s, com uma pausa de 5 s entre eles. O
  teste para sozinho se o erro passar de 5% ou o p95 passar de 5 s.

## Resultado

| Usuários simultâneos | Requisições | Requisições/s | p50 | p95 | p99 | Erros |
| --: | --: | --: | --: | --: | --: | --: |
| 5 | 3.128 | 156 | 28 ms | 44 ms | 54 ms | 0 |
| 10 | 7.188 | 359 | 27 ms | 39 ms | 43 ms | 0 |
| 25 | 17.811 | 889 | 27 ms | 39 ms | 48 ms | 0 |
| 50 | 20.494 | 1.022 | 45 ms | 85 ms | 132 ms | 0 |
| 100 | 19.981 | 996 | 92 ms | 202 ms | 316 ms | 0 |
| 200 (15 s) | 15.349 | 1.012 | 185 ms | 400 ms | 544 ms | 0 |

**Total:** 83.951 requisições, **nenhum erro**. Logo depois do último degrau,
a API respondia em 78 ms, o normal.

## Leitura

- A vazão para de crescer perto de **1.000 requisições por segundo**, a partir
  de 50 usuários simultâneos. Daí em diante só a latência sobe, e mesmo com
  200 usuários o p95 ficou em 400 ms.
- Esse teto pode ser da VM, da rede da AMF ou do próprio PC que gerou a
  carga: o teste não separa os três. De qualquer forma, é um piso do que o
  servidor aguenta.
- Para comparar: uma pessoa usando o app faz poucas requisições por minuto.
  Mil por segundo equivalem a milhares de pessoas com o app aberto ao mesmo
  tempo. Para um TCC com grupos de amigos, a VM sobra.
- **Fora do teste:** as rotas de escrita, a IA (cada chamada custa e depende
  da Anthropic) e o PDF. Com a IA, o limite real é o da Anthropic e o de 15
  chamadas por minuto por pessoa (branch `seguranca-pente-fino`).
