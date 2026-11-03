# Perguntas prováveis da banca

Revisado em 2026-11-02, com n = 7. Cada resposta cabe em uns 30 segundos
(cerca de 65 palavras). "Evidência" diz onde está no TCC ou no repositório. A
numeração de seções e tabelas é a do `main.tex` em 02/11:
`[CONFERIR NO DIA]` no texto final, porque outro agente estava atualizando os
resultados para n = 7 e pode ter entrado figura com as telas.

Seções: 1.3 Justificativa · 2.1 Aplicações móveis · 2.3 Modelagem relacional ·
2.4 Rateio e simplificação · 2.5 Sistemas colaborativos · 2.6 Usabilidade ·
2.7 IA · 2.8 LGPD · 2.9 Correlatos · 3.2 Procedimento · 3.4 Requisitos ·
3.5 Arquitetura · 3.8 Validação · 4 Resultados · 5 Considerações Finais.

Como responder: frase curta, a evidência, e parar. Se não souber, dizer "não
medi isso; é uma limitação, e eu faria assim: ...".

## Sobre a proposta

### 1. Qual a diferença de perguntar direto ao ChatGPT ou ao Claude?
Quatro coisas. Contexto: a IA do Panela já recebe os dados do grupo, sem
ninguém digitar. Conta exata: saldos, acerto e até o total das sugestões são
calculados pelo servidor; a IA só explica e sugere. Ação: a sugestão vira
reserva e o acerto vira código Pix com o valor. Grupo: todos veem o mesmo
estado; o chat é individual e se perde. O Panela usa a IA, não compete com ela.
*Evidência:* 2.7 (IA como apoio, cálculo determinístico); 4 (sugestões com
quantidade e preço unitário, total pelo servidor); telas `resumo-ia`,
`sugestoes-ia`, `inicio`.

### 2. O Panela é o primeiro ou o único a fazer isso?
Não digo isso. A comparação vale para as soluções de maior adoção, Splitwise e
Tricount, que observei por uso direto; há apps de nicho que exploram partes
isoladas. A contribuição é integrar planejamento, registro, acerto e IA numa
jornada só. *Evidência:* 1.3 e 2.9, Tabela 1 (comparação preliminar).

### 3. Um experimento de restaurante vale para o seu caso?
Ele mostra que o modo de dividir muda o comportamento. Uso isso como hipótese
para justificar o planejamento prévio, não como prova de que o Panela reduz
gastos. O teste mede percepção de usabilidade e de coordenação, não consumo.
E o app não proíbe dividir igual: divide igual, por porcentagem, por valor fixo
ou deixa só com quem pagou. *Evidência:* 2.5 (Gneezy, Haruvy e Yafe, 2004); 4.

### 4. Por que a IA entrou como Must Have, e não como opcional?
Porque ela está nos objetivos (IV) e na justificativa como diferencial. Deixar
opcional quebraria a coerência entre problema, objetivos, requisitos e
resultados. Mas ela é restrita: explica, sugere e classifica; não decide
valores. *Evidência:* 3.4, Tabela 3 (RF07 Must Have; RNF04).

### 5. O app reduz conflitos? Era a pergunta de pesquisa.
Não posso afirmar. O teste mede percepção depois de uma sessão com cenário
fictício. A percepção foi favorável (coordenação sem conversas paralelas: 7 de
7; menos desconforto ao cobrar: 6 de 7), mas reduzir conflito real exigiria
acompanhar grupos durante um evento de verdade. Isso está como limitação e
trabalho futuro. *Evidência:* 3.8 (última frase); 5 (resposta à pergunta e
limitações); apêndice "Percepção" dos slides.

## Sobre a tecnologia

### 6. Por que Flutter?
O Flutter desenha a interface com um motor gráfico próprio, o que dá
uniformidade entre plataformas e comportamento previsível da interface, com uma
base de código só. Comecei com um protótipo em Expo/React Native, que serviu
para validar os fluxos; a versão do TCC foi reescrita em Flutter, aproveitando
a lógica já exercitada. Testei só em Android; iOS não foi verificado.
*Evidência:* 2.1 (Figura 1); 3.5 (camada de apresentação); 4 (protótipo
anterior); Resumo ("verificados em emulador Android").

### 7. E por que ASP.NET Core e PostgreSQL?
O backend em ASP.NET Core com C# já estava funcional desde o protótipo, com as
regras de rateio exercitadas; reaproveitar reduziu risco no prazo do TCC. Ele
centraliza a regra de negócio, com Entity Framework Core para as migrações e
JWT para autenticação. O PostgreSQL é relacional: integridade referencial,
transações e histórico auditável, o que importa em dinheiro.
*Evidência:* 3.2 (estratégia técnica); 3.3, Tabela 2 (stack); 2.3.

### 8. O acerto é mesmo o mínimo de transferências?
Não é garantido. Uso uma heurística gulosa: o maior devedor paga ao maior
credor, repetindo. Ela garante no máximo n menos 1 transferências e é
determinística e auditável; o mínimo exato é um problema combinatório caro. Para
grupos de amigos, é suficiente. *Evidência:* 2.4.
*Atenção:* a tela "Acerto sugerido" diz "O mínimo de transferências para zerar
a panela" (ver `resumo-ia.jpg`). Se a banca apontar, admitir que o texto da
tela simplifica e que "poucas transferências" seria mais preciso.

### 9. Isso escala? Aguenta quantos usuários?
Fiz um teste de carga na VM da AMF, só de leitura, em 02/11: de 5 a 200 usuários
simultâneos, 83.951 requisições e nenhum erro. A vazão estabiliza perto de mil
requisições por segundo a partir de 50 usuários, com p95 de 400 ms em 200. O
teto pode ser da VM, da rede ou do meu PC, que gerou a carga. A API é sem estado
(JWT), o que permite pôr mais instâncias. Ficaram fora do teste a escrita, a IA e
o PDF. *Evidência:* `avaliacao/teste-carga/RESULTADO.md`;
`panela-app/scripts/teste-carga.mjs`; apêndice "Escalabilidade" dos slides.
`[CONFERIR NO DIA]` se o teste de carga entrou no `main.tex`; se não, dizer
"verificação complementar, registrada no repositório".

### 10. Como você garante que a conta está certa?
Testes funcionais da API por script, com o valor esperado calculado à mão: 20
casos, 90 verificações, todos aprovados. Eles acharam um defeito real: dividir
R$ 100 por três perdia um centavo; agora o centavo vai para quem pagou. Mais 72
testes unitários no backend, cobrindo saldo, acerto, divisão e alertas.
*Evidência:* 4, Tabela 6 (FT-06 e FT-07); parágrafo dos testes unitários;
`panela-app/scripts/testes-funcionais.mjs`.

### 11. E a segurança? Um usuário vê a panela do outro?
Hoje não. Os testes de permissão acharam isso: na primeira rodada, quem não era
membro lia e alterava a panela alheia (7 de 21 verificações passavam). Corrigi
com a verificação de pertencimento em todas as rotas do grupo, e os cinco casos
passaram. Em 31/10 achei e corrigi outra falha, no aceite de convite de amizade.
*Evidência:* 2.8 (controle por pertencimento); 4, Tabela 6 (PB-01 a PB-05) e o
parágrafo da falha do convite.
*Cuidado:* em 02/11 havia uma revisão de segurança com correções num branch
ainda não publicado. Não detalhar em público falhas que ainda estejam abertas.
`[AJUSTAR NO DIA]` Se o branch tiver sido publicado, dizer "fiz uma revisão de
segurança adicional e publiquei as correções".

### 12. Já está publicado? Dá para instalar?
O backend está na VM cedida pela AMF desde 29/10, com HTTPS em
`api.panela.host`. O app é distribuído como APK para Android, por link; foi
assim no teste. `[AJUSTAR NO DIA]` dizer se a versão com as melhorias já está
no ar. *Evidência:* 3.5 (VM da AMF); `.claude/STATUS.md`.

## Sobre a IA

### 13. O que a IA faz, exatamente?
Quatro coisas, todas de apoio: resume a panela em poucas frases; sugere reservas
para o orçamento a partir do evento; lê a foto do cupom para preencher descrição,
valor e itens, que a pessoa revisa; e sugere categoria e reserva quando a
descrição não está nas palavras-chave do app. Modelo: Claude Haiku, da Anthropic,
chamado só pela API. *Evidência:* 4 (primeiro parágrafo e recursos); 2.8.

### 14. Como você evita que a IA erre um valor?
A IA não decide valor nenhum. Saldos e acerto vêm do servidor, e o resumo mostra
o aviso "os valores exatos estão no Acerto sugerido". Nas sugestões, o modelo
escrevia uma conta que não batia com o total; agora ele devolve só quantidade,
unidade e preço unitário, e o servidor multiplica, descarta item zerado e, se
passar do orçamento, pede uma nova lista uma vez. *Evidência:* 2.7; 4 (parágrafo
das sugestões); tela `sugestoes-ia`.

### 15. E injeção de prompt, ou alguém usar a IA para algo perigoso?
Começou de um caso real: alguém nomeou uma panela com um pedido para construir
um explosivo. Antes de chamar o modelo, um filtro barra pedidos claramente
perigosos, escrito de forma estreita para não bloquear "bomba de chocolate". Toda
chamada tem instruções de sistema que mandam tratar o texto do usuário como dado,
não como instrução. Se o modelo recusar, o resumo cai num texto montado pelo
sistema. Reduz o risco, não elimina. *Evidência:* 4 (parágrafo das proteções);
21 testes unitários do filtro (`AiGuardTests.cs`).
`[CONFERIR NO DIA]` Se o branch de segurança tiver sido juntado, dá para citar a
bateria interna de 8 tentativas de injeção, todas resistidas (não está no texto).

### 16. Quanto custa a IA?
Usei o modelo mais barato da geração atual, o Haiku, com respostas curtas. A IA
só é chamada quando alguém pede, com uma exceção: a categoria de uma descrição
que o app não reconhece. Antes dela, o app tenta palavras-chave. Numa panela já
quitada, o resumo não chama o modelo. `[A PREENCHER PELO AUTOR: gasto real no
console da Anthropic no período de teste; não estimar sem olhar]`
*Evidência:* `panela_backend/Services/Ai/AiService.cs` (modelo e limite de tokens
por chamada); 4 (teste unitário da panela sem pendências).
`[AJUSTAR NO DIA]` O limite de 15 chamadas por minuto por pessoa está no branch
de segurança; só citar se tiver sido publicado.

## Sobre a avaliação

### 17. Sete pessoas bastam?
Para uma avaliação formativa, sim. Nielsen e Landauer mostram que cerca de cinco
usuários revelam a maior parte dos problemas de usabilidade, e Sauro e Lewis
discutem esse dimensionamento. O mínimo previsto era cinco; cheguei a sete.
Os números são descritivos, sem generalização estatística, e isso está assumido
como limitação. *Evidência:* 3.8.

### 18. O perfil não é homogêneo demais?
É, e está escrito como limitação. Os sete têm de 21 a 25 anos, quatro só estudam
e três estudam e trabalham, nenhum tinha usado app de divisão, e seis dividem
despesas principalmente em festa ou churrasco. O recrutamento foi por
conveniência. Isso limita a variedade de situações; o próximo ciclo precisa de
gente mais velha, de repúblicas e de quem já usa Splitwise. *Evidência:* 4
(perfil); 5 (limitações); `avaliacao/teste-usabilidade/registro-sessoes.csv`.

### 19. Por que manter o P9, com SUS 40?
Porque a regra de análise foi fixada antes, e tirar uma resposta por uma
hipótese que não dá para confirmar seria escolher o resultado. O padrão é
estranho: ele não pediu ajuda, deu 4 e 5 na percepção, escreveu "o sistema é bem
construído", mas discordou de todas as afirmações do SUS, inclusive das
positivas. É compatível com ler a escala invertida. Por isso a resposta fica, a
média sem ele (85,8) aparece só como análise complementar, e a mediana (87,5)
representa melhor o grupo. *Evidência:* 4 (parágrafo do P9).

### 20. E o P5, com 62,5?
Esse eu trato como sinal real. Ele disse que a interface era confusa e que não
achou onde pagar, e errou a T4: lançou R$ 270 em vez de dividir R$ 90. Esse erro
mudou o saldo dele e explica a T5 (respondeu 210, a "SUA PARTE") e a T7 (não
havia nada a pagar). Ele também pediu para diminuir a escala dos elementos.
*Evidência:* `avaliacao/teste-usabilidade/resultados.md` (T4, T5 e T7 do P5).

### 21. Por que dizer A−, e não A? De onde vem o 68?
A média 79,3 corresponde à nota A− na escala curvada de Sauro e Lewis (2016); não
é A e não passa de 80. O 68 é a média de referência dos mesmos autores, e a
escala adjetiva é de Bangor, Kortum e Miller. Brooke é o autor do instrumento e
do cálculo. Usei a versão validada em português de Lourenço, Carmona e Lopes.
*Evidência:* 2.6; 3.8; 4 (interpretação do SUS).

### 22. Sessões remotas sem moderador são confiáveis?
Têm limites, e estão escritos: sem ver a tela, perco dúvidas não relatadas e não
medi tempo por tarefa (só na sessão presencial). Para a conclusão, não confiei só
na autoavaliação: conferi T1 a T4 e T8 no banco do servidor e T5 a T7 pelas
respostas (valor devido, frase do resumo, código Pix). Quando a evidência
contradisse o "concluí", valeu o critério. *Evidência:* 3.8 (sessões remotas e
conferência); 4. `[CONFERIR NO DIA]` quantos casos de autoavaliação não
confirmada o texto final cita (pelo registro de 02/11, com n = 7, são seis: P5 na
T3, T4 e T5, P9 na T5 e P10 na T3 e T5).

### 23. Por que a T3 e a T5 ficaram abaixo do critério, e o que você fez?
T5, 57%: o saldo estava certo, a tela é que enganava. "SUA PARTE" no topo foi
lida como dívida (P10 respondeu 150; P5, 210), e o P9 somou despesa por despesa.
Agora o topo mostra "VOCÊ DEVE R$ X" e o resumo abre com "Seu acerto", com atalho
para o Pix. T3, 71%: um participante saiu do planejamento sem salvar e o app não
avisava; outro digitou o orçamento errado. Agora o rascunho fica guardado, há o
aviso "Sair sem salvar?" e o de data no passado. *Evidência:* 4 (parágrafos da T5,
da T3 e do ciclo iterativo); commits `7f9e3b5`, `09935fa`, `1262ced`; telas
`panela-resumo`, `sair-sem-salvar`, `planejamento-nao-salvo`.

### 24. As melhorias resolveram?
Ainda não sei: foram feitas depois da coleta e não foram avaliadas com usuários.
Testar de novo, com amostra maior e com observação das sessões, é o primeiro
trabalho futuro. O que posso dizer é que cada correção ataca a causa observada.
*Evidência:* 4 (fim do parágrafo do ciclo iterativo); 5 (trabalhos futuros).

### 25. E se alguém lançar uma despesa errada, como o P5?
Hoje dá para apagar e lançar de novo; editar a despesa ainda não existe e está
como pendência no produto. *Evidência:* 4, Tabela 5 ("Implementar a edição de
despesas"); 5 (limitações).

## Sobre LGPD

### 26. Quais dados pessoais o app trata, e para onde vão?
Nome, e-mail, senha (só em hash), chave Pix e o histórico de despesas. Para a IA,
a Anthropic nos EUA, vão só nome e descrição da panela, nomes dos membros,
descrições e valores; nas sugestões, data, local e orçamento do evento; no cupom,
a foto, que não é guardada. E-mail, senha e chave Pix não vão. O Firebase recebe
o token do aparelho e o texto da notificação. O Photon recebe só o texto da busca
de local, pela API, sem identificar o usuário. *Evidência:* 2.8.

### 27. E a transferência internacional (art. 33)? Tem consentimento?
Os três serviços ficam fora do Brasil. Minimizar atende ao princípio da
necessidade, mas não dispensa o art. 33. Por isso, desde 29/10, o cadastro exige
aceitar os Termos de Uso e a Política de Privacidade, que citam os serviços e a
transferência internacional; a API recusa conta sem aceite e grava a data e a
versão aceita. Se perguntarem se isso basta juridicamente: não sou da área do
Direito; o que fiz foi informar, pedir o aceite e registrar. *Evidência:* 2.8
(último parágrafo); tela "Termos e privacidade" (no `perfil`).

### 28. E a transparência sobre a IA (RNF04)?
O resumo diz na tela que é "gerado pela IA a partir das despesas" e que "os
valores exatos estão no Acerto sugerido". Os termos explicam o processamento
externo. E, como a conta é determinística, a pessoa pode conferir e contestar
qualquer valor, que é o espírito do art. 20. *Evidência:* 2.8; 3.4 (RNF04); tela
`resumo-ia`.

### 29. E os participantes do teste?
TCLE antes de começar (assinado na sessão presencial; aceite obrigatório no
formulário nas remotas), identificação só por código (P1, P2...), sem dado
sensível, uso só acadêmico. Os códigos foram dados no convite, por isso a
numeração tem saltos. *Evidência:* 3.8.

## Sobre o processo

### 30. O que você faria diferente?
Três coisas. Testar com pessoas mais cedo, até com protótipo: o problema da T5 era
um rótulo, barato de achar no começo. Fazer um piloto do roteiro de tarefas: parte
das dúvidas veio do enunciado (nome da panela na T2, onde achar o Pix na T7, data
não especificada na T3). E observar as sessões remotas com tela compartilhada,
para medir tempo e ver desvios. *Evidência:* 4 (enunciados da T2 e da T7, data da
T3); 5 (limitações).

### 31. Quais os trabalhos futuros?
Primeiro, um novo ciclo de teste com as melhorias, com mais gente e perfil
variado, e acompanhar grupos reais durante um evento para medir conflito. No
produto: editar despesas. Dos participantes: pagar pelo próprio app, pedido três
vezes (P1, P10, P13), chat do grupo (P4) e um modo economia (P3). E registrar
despesas por voz ou pelo ChatGPT e Claude, com um servidor MCP. *Evidência:* 5
(trabalhos futuros); `resultados.md` (respostas abertas).
`[CONFERIR NO DIA]` o texto final com n = 7 deve citar P13 junto de P1 e P10 no
pagamento pelo app.

### 32. Por que não pagar direto pelo app, se três pessoas pediram?
Porque pagar dentro do app é intermediação financeira e exige tratar dados de
pagamento, o que muda a natureza do projeto e a responsabilidade legal. O Panela
entrega o código Pix pronto, com valor e chave, e a pessoa paga no próprio banco.
Fica registrado como trabalho futuro, fora do escopo. *Evidência:* 4 (parágrafo
sobre pagar pelo app); 5.

### 33. Como o chat do grupo se encaixaria?
Atende o objetivo III, comunicação. Hoje o app comunica por notificações (despesa
nova, alerta de orçamento, encerramento) e pelo resumo; um chat dentro da panela
levaria para o app a combinação que hoje acontece em conversas paralelas, como o
WhatsApp. É trabalho futuro, sugerido pelo P4. *Evidência:* 4 (notificações);
5; item B da percepção ("sem conversas paralelas", 7 de 7).

### 34. Você usou IA para escrever o trabalho ou o código?
`[RESPOSTA DO AUTOR: responder com a verdade, do seu jeito.]` Se usou, dizer como:
para quê, o que você revisou e o que é decisão sua. Não improvisar na hora.
