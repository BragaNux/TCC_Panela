# Referências-chave do TCC (apoio à defesa)

Levantamento feito sobre `TCC_Final/main.tex` e `TCC_Final/referencias.bib`,
conferido em 2026-10-15 e com o estado atualizado em 2026-11-02. Só entra
aqui o que o texto do TCC efetivamente diz sobre cada fonte. Se o `main.tex`
mudar, refazer a conferência antes da defesa.

Estado do trabalho em 2026-11-02: app em Flutter com backend ASP.NET Core e
PostgreSQL, no ar na VM da AMF desde 29/10. Implementados: grupos; despesas
com divisão igual, por porcentagem, por valor fixo ou só de quem pagou;
saldos com acerto sugerido via Pix; planejamento com orçamento e reservas;
busca de local; IA (resumo, sugestão de reservas, cupom, categoria); push
com alertas de orçamento; encerramento e relatório PDF no app; Termos de Uso
e Política de Privacidade com aceite obrigatório. Falta a edição de
despesas. **Teste de usabilidade feito com n = 7** (SUS médio 79,3, nota A−;
mediana 87,5; 6 de 8 tarefas no critério): números e respostas em
`PERGUNTAS.md` e `ROTEIRO.md`. Os trechos abaixo que falam do teste ou do
termo "a fazer" foram corrigidos nesta data.

Numeração das seções (como sai no PDF): 1 Introdução (1.1 Problema, 1.2
Objetivos, 1.3 Justificativa); 2 Fundamentação (2.1 Aplicações móveis,
2.2 Cliente-servidor e REST, 2.3 Modelagem relacional, 2.4 Rateio e
simplificação, 2.5 Sistemas colaborativos, 2.6 Usabilidade, 2.7 IA, 2.8
LGPD, 2.9 Soluções correlatas); 3 Método (3.1 Classificação, 3.2
Procedimento, 3.3 Stack, 3.4 Requisitos e priorização, 3.5 Arquitetura,
3.6 Modelagem, 3.7 Fluxo de navegação, 3.8 Validação, 3.9 Etapas, 3.10
Artefatos); 4 Resultados e Discussão; 5 Considerações Finais (ainda não
redigida).

## As referências centrais

Escolhidas pelo peso no argumento: cada uma sustenta uma decisão de
projeto ou de método, ou responde a uma cobrança da banca.

### 1. Gneezy, Haruvy e Yafe (2004), "The Inefficiency of Splitting the Bill"
- **Onde:** Introdução e 2.5 (Sistemas colaborativos).
- **O que diz (segundo o TCC):** em experimento de campo num restaurante,
  grupos que dividiram a conta por igual gastaram significativamente mais
  do que sob pagamento individual (o "dilema do comensal inescrupuloso"),
  e a maioria, consultada antes, preferia pagar individualmente. O TCC não
  cita valores numéricos do experimento.
- **Por que importa para o Panela:** é a base da hipótese que sustenta o
  planejamento prévio (RF03): a divisão igualitária, padrão em Splitwise e
  Tricount, não é neutra, então vale tornar explícitas, antes do gasto, as
  responsabilidades e expectativas de cada um. A banca pediu esse
  embasamento.
- **Perguntas prováveis:**
  - *"Um experimento de restaurante vale para o seu caso?"* Ele mostra que
    o modo de dividir muda o comportamento. O TCC usa isso como hipótese
    para justificar o planejamento, não como prova de que o Panela reduz
    gastos; o teste mede percepção dos usuários, não consumo.
  - *"Então o Panela proíbe dividir igual?"* Não. O app divide por igual,
    por porcentagem, por valor fixo ou deixa a despesa só com quem pagou
    (Resumo e seção 4). O que muda é que o grupo pode combinar orçamento,
    reservas e responsáveis antes de gastar.

### 2. Alenazi e Sas (2023), "Evaluating Budgeting Apps: Limited Support for Budgeting Compared to Tracking"
- **Onde:** 1.3 (Justificativa) e 2.9 (Soluções correlatas).
- **O que diz (segundo o TCC):** ao avaliar 45 aplicativos de orçamento
  pessoal, as autoras constatam suporte limitado ao planejamento
  orçamentário em comparação ao registro de gastos.
- **Por que importa para o Panela:** dá respaldo externo à lacuna
  "rastrear x planejar" que o autor observou no uso direto de Splitwise e
  Tricount. O texto a trata como evidência adjacente (finanças
  individuais), mas convergente.
- **Perguntas prováveis:**
  - *"Mas isso é orçamento pessoal, não rateio."* Correto, e o texto
    assume isso. A observação sobre rateio vem da análise direta dos
    apps (Tabela de correlatos, 2.9); Alenazi e Sas mostram que a mesma
    lacuna aparece num domínio vizinho.
  - *"Sua comparação de correlatos é sistemática?"* É preliminar, por uso
    direto, e vale para as soluções de maior adoção. Por isso não digo
    que o Panela é o único ou o primeiro: há apps de nicho que exploram
    partes isoladas (1.3).

### 3. Clegg e Barker (1994), "CASE Method Fast-Track" (técnica MoSCoW)
- **Onde:** 3.4 (Requisitos e priorização).
- **O que diz (segundo o TCC):** origem difundida da técnica MoSCoW, com
  as categorias *Must*, *Should*, *Could* e *Won't Have*.
- **Por que importa para o Panela:** define o escopo do MVP: os requisitos
  *Must Have* (incluindo planejamento prévio, RF03, e resumo por IA, RF07)
  são os que precisam ser implementados e validados.
- **Perguntas prováveis:**
  - *"Por que a IA é Must Have e não opcional?"* Porque ela aparece nos
    objetivos e na justificativa como diferencial. Deixá-la opcional
    quebraria a coerência entre problema, objetivos, requisitos e
    resultados (3.4).
  - *"O que ficou fora do núcleo?"* Como *Should Have*: relatórios
    exportáveis (RF08), notificações com chave Pix (RF09) e histórico para
    rastreabilidade (RNF03). Como *Could Have*: amizades (RF10). Mesmo
    fora do núcleo, as notificações já foram entregues (push, alertas de
    orçamento, resumo de fechamento) e o relatório PDF pode ser visto e
    compartilhado no app (seção 4).

### 4. Lima e Sá (2020), "Inteligência artificial e Lei Geral de Proteção de Dados Pessoais: o direito à explicação nas decisões automatizadas"
- **Onde:** 2.8 (Proteção de dados e LGPD).
- **O que diz (segundo o TCC):** a LGPD define tratamento de forma ampla
  (inclui transmissão), então gerar resumo por API externa de modelo de
  linguagem é tratamento de dados pessoais; destaca os princípios de
  finalidade, necessidade e transparência (art. 6º) e o direito à revisão
  de decisões automatizadas (art. 20).
- **Por que importa para o Panela:** vira restrição de projeto: enviar à
  IA só o necessário, informar o usuário (RNF04, *Must Have*) e manter o
  cálculo de saldos determinístico e auditável, sem decisão automatizada
  da IA, para que o usuário possa conferir e contestar. Responde à
  cobrança de LGPD da banca do pré-projeto.
- **Perguntas prováveis:**
  - *"Mandar os dados do grupo para a Anthropic é legal?"* É tratamento de
    dados pessoais e está sujeito à LGPD (2.8). Quando o usuário aciona a
    IA, vão nome e descrição do grupo, nomes dos membros, descrições e
    valores das despesas e, na leitura de cupom, a foto (não armazenada).
    Na categoria automática, sem acionamento explícito, vão só a descrição
    digitada e os nomes e categorias das reservas. E-mail, senha e chave
    Pix não vão. No teste, há TCLE e anonimização por código (P1, P2...),
    seção 3.8.
  - *"E a transferência internacional (art. 33)?"* **O texto trata o
    art. 33 na 2.8**, citando a própria lei (Brasil, 2018), não Lima e Sá.
    Três serviços recebem dados fora do Brasil: Claude Haiku (Anthropic,
    EUA), Firebase Cloud Messaging (Google: token do aparelho e texto da
    notificação) e Photon (Komoot, Alemanha, sobre dados do
    OpenStreetMap: só o texto da busca de local, intermediado pela API do
    Panela, sem identificar o usuário, com cache de 12 h e uso opcional).
    A minimização atende ao princípio da necessidade, mas não dispensa uma
    das hipóteses do art. 33. Desde 29/10/2026 o app tem a tela "Termos e
    privacidade" e o cadastro exige o aceite dos Termos de Uso e da
    Política de Privacidade (a API recusa sem aceite e grava data e
    versão), ligado no texto à responsabilização do art. 6º. Não afirmar
    decisão de adequação da ANPD para a Alemanha ou a União Europeia.

### 5. Brooke (1996), "SUS: A 'Quick and Dirty' Usability Scale"
- **Onde:** 2.6 (Usabilidade), 3.1 (Classificação) e 3.8 (Validação).
- **O que diz (segundo o TCC):** o SUS tem dez afirmações em escala Likert
  de cinco pontos e gera uma pontuação de 0 a 100; é um dos instrumentos
  mais usados; o cálculo da pontuação segue o procedimento do autor.
- **Por que importa para o Panela:** é o instrumento padronizado de
  percepção de usabilidade do teste (objetivo específico V). Aplicado com
  n = 7: média 79,3 (nota A− de Sauro e Lewis), mediana 87,5.
- **Perguntas prováveis:**
  - *"SUS com cinco pessoas faz sentido?"* O mínimo de cinco
    participantes é justificado no texto (3.8) por Nielsen e Landauer
    (1993), segundo os quais cerca de cinco usuários tendem a revelar a
    maior parte dos problemas numa avaliação formativa, e pela discussão
    de Sauro e Lewis (2016) sobre o tamanho da amostra para descobrir
    problemas. Os números são descritivos, sem generalização estatística,
    e isso está assumido como limitação.
  - *"De onde vem o 68?"* De Sauro e Lewis (2016), não de Brooke. A
    escala adjetiva vem de Bangor, Kortum e Miller (2008). Brooke não é
    usado sozinho para justificar os cinco participantes nem o limiar 68.

### 6. Lourenço, Carmona e Lopes (2022), "Translation and Cross-Cultural Adaptation of the System Usability Scale to Brazilian Portuguese"
- **Onde:** 2.6 (Usabilidade) e 3.8 (Validação).
- **O que diz (segundo o TCC):** versão do SUS traduzida e adaptada ao
  português brasileiro.
- **Por que importa para o Panela:** é a versão a ser aplicada aos
  participantes; evita usar uma tradução própria, sem validação, num
  instrumento padronizado.
- **Pergunta provável:**
  - *"Por que não traduziu você mesmo?"* Porque uma tradução caseira muda
    o instrumento e a comparação com as referências de leitura do SUS
    perde sentido. Uso a versão publicada com tradução e adaptação
    transcultural.

### Reserva (não estão no slide "Bases", mas podem aparecer)
- **Lee e Bellini (2025)**, CHI '25: analisam 31 apps de tecnologia
  financeira colaborativa e mostram que o desenho dessas ferramentas media
  confiança, autoridade sobre a informação e responsabilidade (Introdução
  e 2.5). Útil se a banca perguntar por que tratar rateio como problema
  social, e não só matemático.
- **Sauro e Lewis (2016)** e **Bangor, Kortum e Miller (2008)**: leitura
  da pontuação SUS (média 68, faixas de graus, escala adjetiva). Sauro e
  Lewis também apoiam o dimensionamento da amostra (3.8). Entram no slide
  de resultados.
- **Nielsen e Landauer (1993)**: modelo de descoberta de problemas de
  usabilidade; base do mínimo de cinco participantes (3.8).
- **Brasil (2018)**, Lei nº 13.709 (LGPD): fonte do art. 33 na 2.8.
- **Codd (1970)**: origem do modelo relacional, citado em 2.3 junto de
  Sommerville (2025).

## Lista completa das referências citadas no texto

40 entradas citadas (via `\parencite` e `\textcite`), todas presentes no
`.bib`. Título curto.

| Referência | Título curto | Seção do TCC | Papel no argumento |
| :-- | :-- | :-- | :-- |
| ABNT (2023), NBR 10520 | Citações em documentos | 3 (abertura) | Norma seguida nas citações |
| ABNT (2025), NBR 6023 | Referências: elaboração | 3 (abertura) | Norma seguida nas referências |
| Alenazi e Sas (2023) | Evaluating Budgeting Apps | 1.3, 2.9 | Lacuna planejar x registrar em apps de orçamento (evidência adjacente) |
| Bangor, Kortum e Miller (2008) | Empirical Evaluation of the SUS | 2.6 | Escala adjetiva para interpretar o SUS |
| Bommasani et al. (2021) | Opportunities and Risks of Foundation Models | 2.7 | Base conceitual de modelos de linguagem / *foundation models* |
| Brasil (2018) | Lei nº 13.709 (LGPD) | 2.8 | Art. 33: transferência internacional (Anthropic, Firebase, Photon) |
| Brooke (1996) | SUS: A "Quick and Dirty" Usability Scale | 2.6, 3.1, 3.8 | Instrumento SUS e cálculo da pontuação |
| Clegg e Barker (1994) | CASE Method Fast-Track | 3.4 | Origem da técnica MoSCoW (escopo do MVP) |
| Codd (1970) | A Relational Model of Data | 2.3 | Formalização do modelo relacional |
| Cooper et al. (2014) | About Face | 2.6 | Histórico da usabilidade e desafios do toque/mobile |
| Dahlberg et al. (2008) | Past, Present and Future of Mobile Payments Research | Introdução | Confiança, utilidade e conveniência na adoção de pagamentos móveis |
| Dahlberg, Guo e Ondrus (2015) | Critical Review of Mobile Payment Research | Introdução | Digitalização dos pagamentos como contexto do problema |
| Davis (1989) | Perceived Usefulness, Perceived Ease of Use | Introdução | TAM: intenção de uso depende de facilidade e utilidade percebidas |
| Ellis, Gibbs e Rein (1991) | Groupware: Some Issues and Experiences | 2.5 | Dificuldade de produtos coletivos está na coordenação entre pessoas |
| Flutter (2026) | Flutter architectural overview | 2.1 (Figura 1) | Arquitetura em camadas do Flutter |
| Gil (2019) | Métodos e técnicas de pesquisa social | 3.1 | Pesquisa aplicada, exploratória e descritiva |
| Gneezy, Haruvy e Yafe (2004) | The Inefficiency of Splitting the Bill | Introdução, 2.5 | Divisão igualitária aumenta o gasto; sustenta o planejamento prévio (RF03) |
| Grudin (1994) | CSCW: History and Focus | 2.5 | Fundamentos de trabalho cooperativo apoiado por computador |
| ISO (2018) | ISO 9241-11 | 2.6 | Definição de usabilidade (eficácia, eficiência, satisfação) |
| Komoot (2026) | Photon | 2.8, 4 | Geocodificador da busca de local; uso moderado sem limite divulgado |
| Krug (2014) | Don't Make Me Think, Revisited | 2.1, 2.6 | Interface autoexplicativa; erro de interface gera cobrança indevida |
| Lakatos e Marconi (2017) | Fundamentos de metodologia científica | 3.1 | Pesquisa aplicada; procedimentos (revisão, comparação, protótipo) |
| Lee e Bellini (2025) | In the Balance (CHI '25) | Introdução, 2.5 | Fintech colaborativa media confiança e responsabilidade |
| Lima e Sá (2020) | IA e LGPD: direito à explicação | 2.8 | LGPD: tratamento, art. 6º, art. 20; restrições do resumo por IA (RNF04) |
| Lourenço, Carmona e Lopes (2022) | SUS em português brasileiro | 2.6, 3.8 | Versão validada do SUS a ser usada no teste |
| Nielsen e Landauer (1993) | Finding of Usability Problems | 3.8 | Base do mínimo de cinco participantes (avaliação formativa) |
| Norman (2013) | The Design of Everyday Things | 2.1, 2.6 | Design centrado no humano: affordances, feedback, mapeamento |
| Oliveira et al. (2016) | Mobile Payment: Determinants of Customer Adoption | Introdução | Fatores de adoção de pagamento móvel |
| Open Data Commons (2026) | ODbL v1.0 | 4 | Licença que exige a atribuição "Sugestões do OpenStreetMap" |
| OpenStreetMap (2026) | OpenStreetMap | 2.8 | Dados abertos sobre os quais o Photon opera |
| OpenStreetMap Foundation (2026) | Nominatim usage policy | 4 | Por que o Nominatim público foi preterido (1 req/s, sem autocompletar) |
| Pressman e Maxim (2020) | Software Engineering: A Practitioner's Approach | 2.1, 2.2, 2.3, 3.2 | Escolha arquitetural, separação de camadas, desenvolvimento incremental |
| Sauro e Lewis (2016) | Quantifying the User Experience | 2.6, 3.8 | Média 68, faixas de graus e dimensionamento da amostra |
| Schmidt e Bannon (2013) | Constructing CSCW | 2.5 | Articulação, percepção do estado do grupo, visibilidade das ações |
| Severino (2016) | Metodologia do trabalho científico | 3.1 | Abordagem qualitativa com elementos quantitativos |
| Sommerville (2025) | Software Engineering | 2.1, 2.2, 2.3, 3.2 | REST, modelo relacional/ACID, desenvolvimento incremental |
| Splitwise (2026) | site oficial | Introdução, 2.4 | Solução correlata; diferentes critérios de rateio |
| Tricount (2026) | site oficial | Introdução | Solução correlata |
| Venkatesh et al. (2003) | Toward a Unified View (UTAUT) | Introdução | Aceitação de tecnologia |
| Zhao et al. (2023) | A Survey of Large Language Models | 2.7 | Base conceitual de LLMs |

## Entradas do `.bib` que não são citadas no texto
Nenhuma. As normas NBR 6023 e NBR 10520 passaram a ser citadas uma vez no
início do Método.

## Pontos de atenção encontrados na conferência
Resolvidos no texto desde a conferência anterior: Codd (1970) agora é
citado em 2.3; o mínimo de cinco participantes agora tem fonte (Nielsen e
Landauer, 1993; Sauro e Lewis, 2016); o art. 33 da LGPD agora está na 2.8.

Resolvidos depois (conferido em 2026-11-02): o ER (Figura 4) e o fluxo
(Figura 5) já mostram o planejamento; a arquitetura (Figura 3) mostra
Firebase, Claude e Photon; a Tabela 5 foi refeita com os resultados; o MCP
está nos trabalhos futuros das Considerações Finais.

Ainda abertos em 2026-11-02 (são do TCC; não corrigir pela apresentação, só
não contradizer):
- O texto diz que o aviso de data no passado é trabalho futuro, mas ele já
  está no código (commit `dad8435`), ainda não publicado.
- A tela "Acerto sugerido" diz "O mínimo de transferências", enquanto a 2.4
  descreve uma heurística que não garante o mínimo (ver `PERGUNTAS.md`, 8).
- O teste de carga e a contagem de testes do app não estão no texto.
