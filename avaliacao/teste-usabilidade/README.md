# Teste de usabilidade do Panela

Kit para aplicar a avaliação de usabilidade descrita na seção "Método de
Validação do Sistema" do TCC (no mínimo 5 participantes, 8 tarefas, SUS e
percepção sobre coordenação financeira).

| Arquivo | Para que serve |
| :-- | :-- |
| `kit-sessao.pdf` | Tudo que se imprime numa sessão (gerado do `kit-sessao.html`). |
| `kit-sessao.html` | Fonte do PDF. Para regerar: abra no Chrome e Ctrl+P, "Salvar como PDF", sem cabeçalho e rodapé. |
| `registro-sessoes.csv` | Planilha de registro (P1 a P5 já na primeira coluna). Abre no Excel; separador `;`. |
| `apurar.mjs` | Calcula SUS, taxa de conclusão, tempos, erros e percepção, e gera `resultados.md` e `resultados.json`. |
| `remoto/` | Sessões remotas pelo Google Forms (a partir da P2): `FORMS.md` (texto pronto para montar o formulário), `MENSAGEM.md` (convite com a conta de cada um) e `conferir.mjs` (confere no servidor, pela VPN, o que cada conta fez e os horários). |
| `exemplo/` | Registro **fictício** só para testar o `apurar.mjs`. Não é resultado e não deve ser citado. |

## O kit (7 páginas)

1. Roteiro do moderador (não entregar): preparo, fala de abertura, como
   marcar S/A/N, erros e dúvidas, critérios do Método.
2. Tarefas T1 a T8 (2 páginas, um jogo por participante): texto lido
   literalmente, quando a tarefa conta como concluída, campos de registro.
3. TCLE (imprimir duas vias; preencher o contato do pesquisador).
4. Ficha do participante, anônima, com o cartão de acesso para recortar.
5. SUS, versão brasileira.
6. Percepção (itens A a D) e as três perguntas abertas.

## Uma sessão, passo a passo

1. No servidor (padrão desde 29/10): cada participante tem a própria conta
   com o mesmo cenário (Alex deve R$ 120 à Bruna), `p1@panela.test` a
   `p6@panela.test`, senha `teste123`. Criadas com
   `PANELA_API=https://api.panela.host:9443 node scripts/teste-usabilidade.mjs servidor 6`
   (em `panela-app/`; contas que já existem ficam como estão). Sem servidor,
   o modo local continua: Docker aberto e `node scripts/teste-usabilidade.mjs reset`.
2. App aberto na tela de boas-vindas, sem login.
3. TCLE assinado, ficha, abertura lida, tarefas cronometradas, SUS,
   percepção, perguntas abertas.
4. No mesmo dia, passar para `registro-sessoes.csv`:
   - `T1` a `T8`: `S` (sem ajuda), `A` (com ajuda) ou `N` (não concluiu);
   - `Tn_tempo` em segundos, `Tn_erros` em número, `Tn_notas` com as dúvidas;
   - `SUS1` a `SUS10` e `A` a `D`: o número marcado (1 a 5);
   - `ajudou`, `confundiu`, `mudaria`, `observacoes`: texto.
5. `node apurar.mjs` gera `resultados.md` (tabelas prontas para a seção
   Resultados) e `resultados.json`.
6. Ao fim de todas as sessões: `node scripts/teste-usabilidade.mjs voltar`.

## Sobre os instrumentos

- **SUS**: texto dos 10 itens e da escala (1 "Discordo completamente" a 5
  "Concordo completamente") conforme o material de aplicação publicado
  pelas autoras da adaptação brasileira (Lourenço, Carmona e Lopes, 2022) no
  Repositório de Dados de Pesquisa da Unicamp, doi:10.25824/redu/8LAJ7Q,
  arquivo "Instrucoes_escala_de_usabilidade_SUS.pdf". O texto do artigo
  cita formulações de versões anteriores (por exemplo, o item 7 com "muito
  rapidamente"); o kit segue o material de aplicação. O protocolo antigo
  (de 13/10) usava outra redação, não verificada, e foi substituído.
- **Cálculo do SUS** (Brooke, 1996): ímpares = resposta − 1; pares = 5 −
  resposta; soma × 2,5.
- **Escala de notas** usada no `apurar.mjs`: curvada de Sauro e Lewis (2016)
  (A+ ≥ 84,1; A ≥ 80,8; A− ≥ 78,9; B+ ≥ 77,2; B ≥ 74,1; B− ≥ 72,6;
  C+ ≥ 71,1; C ≥ 65,0; C− ≥ 62,7; D ≥ 51,7; F abaixo). Conferir os limites
  na tabela do livro antes de citar.
- **Itens A a D**: elaboração própria, exploratórios, sem validação
  psicométrica (como o Método já declara). O item B foi escrito no
  condicional ("facilitaria") porque a sessão é única e não há coordenação
  real de um grupo.
- **Critério de sucesso por tarefa**: ao menos 80% concluem sem ajuda.

## Tarefas e o que cada uma verifica

| Tarefa | Requisito | Conta como concluída quando |
| :-- | :-- | :-- |
| T1 Entrar no app | RF01 | a tela inicial (saldo) aparece |
| T2 Criar uma panela | RF02 | a panela abre com Caio e Duda convidados |
| T3 Planejar antes de gastar | RF03 | orçamento de R$ 600 e reserva de R$ 200 |
| T4 Lançar despesa dividida | RF04 | a despesa de R$ 90 aparece na panela |
| T5 Consultar o saldo | RF05, RF06 | responde "R$ 60 para a Bruna" |
| T6 Resumo por IA | RF07 | abre e lê o resumo |
| T7 Pagar pelo Pix | RF09 | copia o código Pix ou a chave da Bruna |
| T8 Cadastrar chave Pix | RNF02 | o perfil mostra a chave |

## Para imprimir

`impressao/` tem o kit separado por parte (gerado do `kit-sessao.pdf` com
`pdfseparate`/`pdfunite`; refazer se o kit mudar). O mais prático é
`0_KIT_POR_PARTICIPANTE`: tarefas, TCLE em duas vias, ficha, SUS e percepção
em 7 páginas, uma cópia por pessoa; o roteiro do moderador vai à parte.
