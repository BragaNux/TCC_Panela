# Referências-chave do TCC (apoio à defesa)

Levantamento feito sobre `TCC_Final/main.tex` e `TCC_Final/referencias.bib`,
conferido em 2026-11-07 (versão final de 65 páginas, a que foi enviada ao
orientador, n = 10). Só entra aqui o que o texto do TCC efetivamente diz sobre
cada fonte. Se o `main.tex` mudar até a entrega, refazer a conferência.

Estado do trabalho em 2026-11-07: app em Flutter com backend ASP.NET Core e
PostgreSQL, no ar na VM da AMF desde 29/10. Implementados: grupos; despesas com
divisão igual, por porcentagem, por valor fixo ou só de quem pagou; saldos com
acerto sugerido via Pix; planejamento com orçamento e reservas; busca de local;
IA (resumo, sugestão de reservas, cupom, categoria) com permissão própria antes
do primeiro uso; push com alertas de orçamento; encerramento e relatório PDF;
Termos de Uso e Política de Privacidade com aceite obrigatório. Falta a edição de
despesas (RF11, Won't Have). Teste de usabilidade com n = 10: SUS médio 82,3
(nota A), mediana 87,5, IC 95% de 69,4 a 95,1; 6 de 8 tarefas pelo critério
prévio e 3 de 8 pelo estrito.

**Numeração (do `main.aux`):** 1 Introdução (1.1 Problema, 1.2 Objetivos, 1.3
Justificativa); 2 Fundamentação (2.1 Aplicações móveis, 2.2 Cliente-servidor e
REST, 2.3 Modelagem relacional, 2.4 Rateio e simplificação, 2.5 Sistemas
colaborativos, 2.6 Usabilidade, 2.7 IA, 2.8 LGPD, 2.9 Soluções correlatas); 3
Método (3.1 Classificação, 3.2 Procedimento, 3.3 Stack, 3.4 Requisitos, 3.5
Arquitetura, 3.6 Modelagem, 3.7 Fluxo de navegação, 3.8 Validação); 4 Resultados
e Discussão (4.1 Solução, 4.2 Dados pessoais, 4.3 Testes técnicos, 4.4
Usabilidade, 4.5 Percepção, 4.6 Requisitos não funcionais, 4.7 Discussão); 5
Considerações Finais; Apêndices A (TCLE), B (tarefas) e C (questionários).

## As referências centrais

Escolhidas pelo peso no argumento: cada uma sustenta uma decisão de projeto ou de
método, ou responde a uma cobrança da banca.

### 1. Gneezy, Haruvy e Yafe (2004), "The Inefficiency of Splitting the Bill"
- **Onde:** Introdução e 2.5.
- **O que diz (segundo o TCC):** experimento de campo num restaurante, com
  quatro tratamentos (pagamento individual, divisão igualitária, refeição
  gratuita e pagamento de um sexto do próprio consumo). O gasto médio sob
  divisão igualitária foi significativamente maior do que sob pagamento
  individual (o dilema do comensal inescrupuloso). Consultados, 19 de 24
  participantes, cerca de 80%, preferiam o pagamento individual; a leitura de
  que anteciparam o aproveitamento é interpretação, não dado.
- **Como o TCC usa (mudou em 05/11):** como **inspiração, e não como apoio
  empírico** ao planejamento. O estudo não trata de planejamento nem de app, o
  Panela também divide por igual e não mediu efeito sobre o consumo. Ele indica
  que o jeito de dividir não é neutro e motiva tornar explícitos, antes do gasto,
  orçamento, reservas e responsáveis; o efeito disso é hipótese.
- **Perguntas prováveis:** "Vale para o seu caso?" e "O Panela proíbe dividir
  igual?" (`PERGUNTAS.md`, 11).

### 2. Alenazi e Sas (2023), "Evaluating Budgeting Apps"
- **Onde:** 1.3 e 2.9.
- **O que diz (segundo o TCC):** ao avaliar 45 aplicativos de orçamento pessoal,
  as autoras constatam suporte limitado ao planejamento orçamentário em
  comparação ao registro de gastos.
- **Por que importa:** respaldo externo à lacuna "rastrear x planejar". O texto
  a trata como evidência adjacente (finanças individuais), mas convergente. No
  plano acadêmico, o TCC diz que os trabalhos mais próximos são auditorias de
  apps (esta e a de Lee e Bellini), não propostas de artefato.

### 3. Splitwise, Tricount, Splid, Settle Up e Wanderlog (sites, 2026)
- **Onde:** Introdução, 1.3, 2.4 e 2.9 (Quadro 1).
- **O que diz o TCC:** Splitwise e Tricount, por uso direto do autor; Splid,
  Settle Up e Wanderlog, pelas páginas oficiais consultadas em 05/11/2026. No
  Quadro 1, Splitwise e Tricount têm divisão desigual, simplificação das
  transferências e uso sem conexão; nenhum dos dois tem Pix (o acerto é
  registrado no app e a transferência é por fora); IA, só no Splitwise Pro
  (leitura de nota fiscal), e o Tricount não tem. A data e a versão exatas desse
  uso não estão registradas no texto. O
  Wanderlog é a solução mais próxima: associa orçamento de viagem, categorias,
  quem deve a quem e uso sem conexão, com parte em plano pago. "A combinação de
  orçamento e divisão de despesas não é exclusiva do Panela." Não identificado
  nas analisadas: reservas por tipo de gasto com responsáveis e previsto x
  realizado, junto com Pix e resumo por IA. O Panela não funciona sem conexão.
- **Cuidado:** a comparação indica presença do recurso, não qualidade;
  "n.i." quer dizer não identificado nas fontes, não inexistente.

### 4. Clegg e Barker (1994), "CASE Method Fast-Track" (MoSCoW)
- **Onde:** 3.4.
- **O que diz:** origem difundida da técnica MoSCoW.
- **Por que importa:** define o MVP. Must Have inclui RF03 (planejamento) e RF07
  (IA); Should Have: RF08 (relatórios) e RF09 (notificações com Pix); Could
  Have: RF10 (amizades); Won't Have: RF11 (editar despesa) e RF12 (pagar no
  app). RNF04 (privacidade) é Must Have.

### 5. Lima e Sá (2020) e Brasil (2018), LGPD
- **Onde:** 2.8 e 4.2.
- **Lima e Sá:** tratamento é definido de forma ampla, então gerar resumo por API
  externa de modelo de linguagem é tratamento de dados pessoais; princípios de
  finalidade, necessidade e transparência (art. 6º); direito à revisão de
  decisões automatizadas (art. 20).
- **Brasil (2018), a própria lei:** art. 6º (segurança, responsabilização);
  art. 33, com os incisos I, II, VIII e IX; art. 7º, V; art. 8º, § 5º
  (revogação). O TCC diz que "um aceite genérico de termos de uso não se
  confunde" com o consentimento específico do inciso VIII.
- **Enquadramento adotado (4.2):** login com Google, e-mail (Hostinger),
  notificações (Firebase) e busca de local (Photon) pelo inciso IX com o art. 7º,
  V; a IA, opcional, pelo consentimento destacado do inciso VIII, com a folha
  "Antes de usar a IA" (Figura 10), gravação da data, 428 sem permissão e
  revogação em Perfil, "Uso de IA". Definido pelo autor, **sem análise
  jurídica**; o inciso II (cláusulas contratuais) não foi documentado;
  implementado depois do teste, não avaliado com usuários.

### 6. Brooke (1996), Sauro e Lewis (2016) e Lourenço, Carmona e Lopes (2022)
- **Onde:** 2.6, 3.1, 3.8 e 4.4.
- **Brooke:** o instrumento SUS e o cálculo da pontuação.
- **Sauro e Lewis:** média de referência de 68 e faixas de graus (a média 82,3
  corresponde à nota A); também apoiam o dimensionamento da amostra.
- **Lourenço, Carmona e Lopes:** a versão traduzida e adaptada ao português
  brasileiro, a aplicada no teste.
- **Cuidado:** Bangor, Kortum e Miller (2008) continua no `.bib`, mas não é
  mais citado no corpo do texto em 05/11. Não citar na defesa.

### 7. Nielsen e Landauer (1993)
- **Onde:** 3.8.
- **O que diz:** cerca de cinco usuários tendem a revelar a maior parte dos
  problemas de usabilidade numa avaliação formativa. Base do mínimo de cinco; a
  avaliação reuniu dez.

### Reserva (podem aparecer)
- **Lee e Bellini (2025), CHI '25:** auditam 31 apps de consumo, selecionados
  entre 55, e mostram que o desenho de fintechs colaborativas media confiança,
  autoridade sobre a informação e responsabilidade (Introdução, 2.5 e 2.9).
- **Verhoeff (2004):** encontrar o número mínimo de transferências é NP-difícil;
  por isso a heurística gulosa (no máximo n menos 1) (2.4).
- **Hevner et al. (2004):** o trabalho se aproxima da Design Science Research
  (3.1).
- **Fielding (2000):** origem do estilo REST (2.2).
- **Codd (1970):** modelo relacional (2.3).
- **Gil (2019), Lakatos e Marconi (2017), Severino (2016):** classificação da
  pesquisa (aplicada, quali-quantitativa, exploratória e descritiva) (3.1).
- **Krug (2014):** interface que não faz pensar; erro de interpretação gera
  cobrança indevida (2.1, 2.6, 4.5 e 4.7).
- **CNS 510/2016 (no texto, Brasil, 2016):** citada na 3.8 (cuidados éticos) e
  nomeada na 4.7. O TCC diz que a resolução exclui os TCC das hipóteses de
  dispensa e pede que apresentem o protocolo ao sistema CEP/Conep (art. 1º,
  § 1º), e que a dispensa da pesquisa de opinião com participantes não
  identificados (art. 1º, parágrafo único, inciso I) não cabe, porque os
  participantes eram conhecidos do pesquisador. A avaliação não foi submetida, e
  isso é limitação (3.8, 4.7 e Considerações Finais). Nunca falar em dispensa
  (`PERGUNTAS.md`, 4).

## Lista das referências citadas no corpo do texto

46 entradas, todas presentes no `.bib`. Título curto.

| Referência | Título curto | Onde | Papel no argumento |
| :-- | :-- | :-- | :-- |
| ABNT (2023), NBR 10520 | Citações | 3 (abertura) | Norma das citações |
| ABNT (2025), NBR 6023 | Referências | 3 (abertura) | Norma das referências |
| Alenazi e Sas (2023) | Evaluating Budgeting Apps | 1.3, 2.9 | Lacuna planejar x registrar (evidência adjacente) |
| Bommasani et al. (2021) | Foundation Models | 2.7 | Base conceitual de modelos de linguagem |
| Brasil (2016), CNS | Resolução nº 510 | 3.8 (nomeada na 4.7) | Por que a avaliação deveria ter ido ao CEP/Conep; registrada como limitação |
| Brasil (2018) | Lei nº 13.709 (LGPD) | 2.8, 4.2 | Arts. 6º, 7º, 8º e 33 |
| Brooke (1996) | SUS | 2.6, 3.1, 3.8, 4.4 | Instrumento e cálculo |
| Clegg e Barker (1994) | CASE Method Fast-Track | 3.4 | MoSCoW |
| Codd (1970) | A Relational Model of Data | 2.3 | Modelo relacional |
| Cooper et al. (2014) | About Face | 2.6 | Histórico da usabilidade |
| Dahlberg et al. (2008) | Mobile Payments Research | Introdução | Adoção de pagamento móvel |
| Dahlberg, Guo e Ondrus (2015) | Critical Review of Mobile Payment | Introdução | Digitalização dos pagamentos |
| Davis (1989) | Perceived Usefulness (TAM) | Introdução | Aceitação de tecnologia |
| Ellis, Gibbs e Rein (1991) | Groupware | 2.5 | Dificuldade está na coordenação |
| Fielding (2000) | Architectural Styles (REST) | 2.2 | Estilo REST |
| Flutter (2026) | Architectural overview | 2.1 (Figura 1) | Camadas do Flutter |
| Gil (2019) | Métodos e técnicas de pesquisa social | 3.1 | Classificação da pesquisa |
| Gneezy, Haruvy e Yafe (2004) | Splitting the Bill | Introdução, 2.5 | Inspiração para o planejamento |
| Grudin (1994) | CSCW | 2.5 | Trabalho cooperativo |
| Hevner et al. (2004) | Design Science in IS Research | 3.1 | Aproximação com DSR |
| ISO (2018) | ISO 9241-11 | 2.6 | Definição de usabilidade |
| Komoot (2026) | Photon | 4.1, 4.2 | Busca de local |
| Krug (2014) | Don't Make Me Think | 2.1, 2.6, 4.5, 4.7 | Interface autoexplicativa |
| Lakatos e Marconi (2017) | Metodologia científica | 3.1 | Pesquisa aplicada e procedimentos |
| Lee e Bellini (2025) | In the Balance (CHI '25) | Introdução, 2.5, 2.9 | Fintech colaborativa |
| Lima e Sá (2020) | IA e LGPD | 2.8 | Tratamento, arts. 6º e 20 |
| Lourenço, Carmona e Lopes (2022) | SUS em português | 2.6, 3.8 | Versão aplicada |
| Nielsen e Landauer (1993) | Finding Usability Problems | 3.8 | Mínimo de cinco |
| Norman (2013) | Design of Everyday Things | 2.1, 2.6 | Design centrado no humano |
| Oliveira et al. (2016) | Mobile Payment Adoption | Introdução | Adoção |
| Open Data Commons (2026) | ODbL | 4.1 | Atribuição do OpenStreetMap |
| OpenStreetMap (2026) | OpenStreetMap | 4.2 | Dados do Photon |
| OpenStreetMap Foundation (2026) | Nominatim usage policy | 4.1 | Por que não o Nominatim |
| Pressman e Maxim (2020) | Software Engineering | 2.1 a 2.3, 3.2 | Camadas, incremental |
| Sauro e Lewis (2016) | Quantifying the User Experience | 2.6, 3.8, 4.4, 5 | 68, graus, amostra |
| Schmidt e Bannon (2013) | Constructing CSCW | 2.5 | Articulação e visibilidade |
| Settle Up (2026) | site oficial | 2.9 | Correlato |
| Severino (2016) | Metodologia do trabalho científico | 3.1 | Quali-quantitativa |
| Sommerville (2016) | Software Engineering | 2.1 a 2.3, 3.2 | REST, relacional, incremental |
| Splid (2026) | site oficial | 2.9 | Correlato |
| Splitwise (2026) | site oficial | Introdução, 2.4, 2.9 | Correlato; critérios de rateio |
| Tricount (2026) | site oficial | Introdução, 2.9 | Correlato |
| Venkatesh et al. (2003) | UTAUT | Introdução | Aceitação de tecnologia |
| Verhoeff (2004) | Settling multiple debts | 2.4 | Mínimo é NP-difícil |
| Wanderlog (2026) | site oficial | 1.3, 2.9 | Correlato mais próximo |
| Zhao et al. (2023) | Survey of LLMs | 2.7 | Base conceitual de LLMs |

No `.bib`, mas fora do corpo em 07/11: Bangor, Kortum e Miller (2008).

## Pontos de atenção (são do TCC; não corrigir pela apresentação, só não contradizer)
- A tela "Acerto sugerido" diz "O mínimo de transferências", enquanto a 2.4
  descreve uma heurística que não garante o mínimo (`PERGUNTAS.md`, 26).
- A Tabela 1 traz 91 de 91 verificações (execução de 29/10); a execução de 05/11,
  citada no parágrafo acima da tabela, deu 92 de 92. Os slides usam a de 05/11 e
  citam a origem.
- O deploy das melhorias e da permissão da IA estava previsto para 09/11; o texto
  diz que a publicação foi "reservada para depois do fim da coleta".
