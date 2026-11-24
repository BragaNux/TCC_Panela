# Revisão pedida pela banca (defesa de 19/11/2026, nota 9,6)

Fontes: `entregas/pendencias-banca/Pendencias_Rhauani.txt` e `Pendencias_Puntel.txt` (fora do git).
Sem prazo apertado (o autor ainda não é formando). Decisões do autor em 24/11:
CRUD de despesas implementado de verdade; "tirar o artigo" = trocar "Artigo apresentado" na folha de rosto.

Regras da revisão:
- Toda alteração desta rodada entra em azul com um comando próprio (`\rev{}` e o ambiente `revbloco`),
  separado do `\novo` antigo, para o autor ver só o que mudou agora. Na entrega, desligar.
- Sem travessão. Não inventar dado nem referência: as referências novas abaixo foram conferidas no Crossref
  ou na página oficial em 24/11.
- A banca pediu para **enxugar**: cortar descrição técnica, não acrescentar volume.

## Itens e o que fazer

| # | Quem | Pedido | Ação |
| -: | :-- | :-- | :-- |
| 1 | ambos | Panela no título | Título: "Panela: desenvolvimento e avaliação de um aplicativo móvel para gestão e divisão de despesas compartilhadas" (e o título em inglês equivalente). O autor pode trocar. |
| 2 | Puntel | Tirar o artigo da parte inicial | Folha de rosto (duas ocorrências): "Artigo apresentado como requisito parcial" vira "Trabalho de Conclusão de Curso apresentado como requisito parcial". |
| 3 | Rhauani | Resumo: problema antes de "Este trabalho" | Abrir o resumo (e o abstract) com o problema e a lacuna; depois o que foi feito. |
| 4 | ambos | Pergunta de pesquisa direta e respondível | Uma pergunta só, que a avaliação responde: "Em que medida um aplicativo móvel que integra o planejamento prévio ao registro e à divisão de despesas é utilizável e percebido como claro por usuários que compartilham gastos em grupo?" Ajustar a resposta nas Considerações. |
| 5 | Rhauani | Objetivos específicos ligados a funcionalidades | Reescrever como objetivos de investigação: identificar lacunas (literatura e correlatos); desenvolver o protótipo integrado; verificar a correção dos cálculos e dos valores da IA; avaliar a usabilidade (tarefas e SUS), incluindo o planejamento; analisar a percepção de clareza do registro e dos saldos. As Considerações passam a responder a esses objetivos. |
| 6 | Rhauani | Planejamento como diferencial mais evidente no problema | Introdução e problema: deixar o planejamento prévio como a lacuna central. |
| 7 | Rhauani | Fundamentação muito descritiva (Flutter, REST, banco) | Condensar 2.1, 2.2 e 2.3 numa subseção curta sobre a base técnica. |
| 8 | ambos | Mais fundamentação sobre finanças em grupo | Nova subseção sobre gestão financeira em grupo: contabilidade mental (Thaler), dinheiro como relação social (Zelizer), constrangimento de cobrar valores exatos entre amigos (Kim, Zhang e Norton), conflitos por dinheiro (Papp et al.), orçamento e planejamento das finanças (Banco Central), mais o que já existe (Gneezy et al.; Lee e Bellini; Alenazi e Sas; Kaye et al.). |
| 9 | Rhauani | Correlatos: condições diferentes de análise | Deixar explícito que Splitwise e Tricount foram usados e os demais só vistos nas páginas oficiais; no Quadro 1, "Não" só para o que foi observado ausente no uso direto; o resto vira "n.i.". |
| 10 | Rhauani | Não afirmar que um recurso não existe no concorrente | Revisar o texto dos correlatos com "não identificado nas fontes consultadas". |
| 11 | ambos | DSR | Tirar a aproximação com a Design Science Research. Usar a frase sugerida: "Esta pesquisa caracteriza-se como aplicada, de caráter exploratório e descritivo, tendo como procedimento o desenvolvimento de um protótipo tecnológico, acompanhado de testes funcionais e avaliação de usabilidade com usuários." Tirar a referência de Hevner se ficar sem citação. |
| 12 | Rhauani | Quali-quantitativa: quais dados qualitativos | Dizer quais: as respostas abertas do formulário (categorizadas por tema) e a análise da causa dos erros nas tarefas; ou retirar o termo. Manter e explicar. |
| 13 | Rhauani | MoSCoW: como as prioridades foram definidas | Dizer que foi decisão do autor, a partir dos objetivos, do problema e da análise dos correlatos, sem participação de usuários (limitação). |
| 14 | Rhauani | Desenvolvimento muito técnico, parece documentação | Enxugar a 3.x e a 4.1: manter o que sustenta a discussão, cortar detalhes de implementação. |
| 15 | Rhauani | CRUD completo de despesas | Implementado em 24/11 (servidor, app 1.3.0 e testes). RF11 sai de Won't Have; registrar como feito depois da avaliação com usuários (não avaliado). Atualizar limitações e trabalhos futuros. |
| 16 | Rhauani | Segurança dos dados financeiros | Um parágrafo objetivo com as medidas implementadas (autenticação JWT, HTTPS, senha com hash, permissões por membro testadas, chave Pix restrita, limites de tamanho e de consultas, segredos fora do código, permissão da IA), conferidas no código. |
| 17 | Rhauani | Amostra: deixar claro o limite | Dizer logo no início dos resultados: 10 pessoas, da rede do autor, sem experiência com apps do gênero; resultados não generalizáveis. |
| 18 | Rhauani | Planejamento não avaliado especificamente | Discutir abertamente: o diferencial teve a tarefa com pior resultado (T3) e não teve item de percepção próprio; é a principal lacuna da avaliação e o primeiro trabalho futuro. |
| 19 | Rhauani | 6 de 8 x 3 de 8: discutir a diferença | Dar à análise de sensibilidade o mesmo peso do SUS na discussão. |
| 20 | Rhauani | Considerações finais mais diretas | Três blocos: o que foi desenvolvido, o que foi demonstrado, quais as limitações. |
| 21 | Rhauani | Trabalhos futuros separados | Separar melhorias técnicas do aplicativo e oportunidades de pesquisa. |

## Referências novas (conferidas em 24/11)
- THALER, R. H. Mental accounting and consumer choice. Marketing Science, v. 4, n. 3, p. 199-214, 1985. DOI 10.1287/mksc.4.3.199.
- THALER, R. H. Mental accounting matters. Journal of Behavioral Decision Making, v. 12, n. 3, p. 183-206, 1999. DOI 10.1002/(SICI)1099-0771(199909)12:3<183::AID-BDM318>3.0.CO;2-F.
- KIM, T.; ZHANG, T.; NORTON, M. I. Pettiness in social exchange. Journal of Experimental Psychology: General, v. 148, n. 2, p. 361-373, 2019. DOI 10.1037/xge0000463.
- KAYE, J. J.; MCCUISTION, M.; GULOTTA, R.; SHAMMA, D. A. Money talks: tracking personal finances. In: CHI 2014. p. 521-530. DOI 10.1145/2556288.2556975.
- PAPP, L. M.; CUMMINGS, E. M.; GOEKE-MOREY, M. C. For richer, for poorer: money as a topic of marital conflict in the home. Family Relations, v. 58, n. 1, p. 91-103, 2009. DOI 10.1111/j.1741-3729.2008.00537.x.
- ZELIZER, V. A. The social meaning of money: pin money, paychecks, poor relief, and other currencies. Princeton: Princeton University Press, 2017 (edição com prefácio de Nigel Dodd; original de 1994).
- BANCO CENTRAL DO BRASIL. Caderno de educação financeira: gestão de finanças pessoais. Brasília: BCB, 2013. https://www.bcb.gov.br/pre/pef/port/caderno_cidadania_financeira.pdf

Cada uma só entra no texto com uma afirmação que ela de fato sustenta (ver o resumo de cada uma neste arquivo, se for preciso, ou ler a fonte).

## Situação (24/11/2026)
- Aplicados no `main.tex` (em azul, com `\rev{}` e `revbloco`; desligar com `\revbancafalse` na entrega): itens 1 a 14 e 16 a 21.
- **Pendente: item 15** (edição de despesas). O texto ainda diz que a edição ficou fora: RF11 *Won't Have* no Quadro de requisitos funcionais e no parágrafo logo abaixo do Quadro de requisitos não funcionais; "sem edição de despesas" no Quadro de situação do MVP; última frase do RNF03; "a edição de despesas não foi implementada" nas limitações das Considerações; "a edição de despesas" no início das melhorias técnicas (trabalhos futuros).
- Hevner (2004) saiu do texto e do `referencias.bib`. Nominatim deixou de ser citado (o parágrafo foi cortado) e não aparece mais nas referências.
- PDF: 67 páginas antes, 59 depois.
