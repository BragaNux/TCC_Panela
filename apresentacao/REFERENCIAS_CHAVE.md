# Referências-chave do TCC (apoio à defesa)

Levantamento feito sobre `TCC_Final/main.tex` e `TCC_Final/referencias.bib`
em 2026-10-13. Só entra aqui o que o texto do TCC efetivamente diz sobre
cada fonte. Se o `main.tex` mudar, refazer a conferência antes da defesa.

Numeração das seções (como sai no PDF): 1 Introdução (1.1 Problema, 1.2
Objetivos, 1.3 Justificativa); 2 Fundamentação (2.1 Aplicações móveis,
2.2 Cliente-servidor e REST, 2.3 Modelagem relacional, 2.4 Rateio e
simplificação, 2.5 Sistemas colaborativos, 2.6 Usabilidade, 2.7 IA, 2.8
LGPD, 2.9 Soluções correlatas); 3 Método (3.1 Classificação, 3.2
Procedimento, 3.3 Stack, 3.4 Requisitos e priorização, 3.5 Arquitetura,
3.6 Modelagem, 3.7 Fluxo de navegação, 3.8 Validação, 3.9 Etapas, 3.10
Artefatos); 4 Resultados e Discussão; 5 Considerações Finais.

---

## As referências centrais

Escolhidas pelo peso no argumento: cada uma sustenta uma decisão de
projeto ou de método, ou responde a uma cobrança da banca.

### 1. Gneezy, Haruvy e Yafe (2004), "The Inefficiency of Splitting the Bill"
- **Onde:** Introdução e 2.5 (Sistemas colaborativos).
- **O que diz (segundo o TCC):** em experimento de campo num restaurante,
  grupos que dividiram a conta por igual gastaram significativamente mais
  do que sob pagamento individual (o "dilema do comensal inescrupuloso"),
  e a maioria, consultada antes, preferia pagar individualmente.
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
  - *"Então o Panela proíbe dividir igual?"* Não. O app tem divisão
    igualitária e personalizada (seção 4). O que muda é que o grupo pode
    combinar orçamento e responsáveis antes de gastar.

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
    partes isoladas.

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
    rastreabilidade (RNF03). Como *Could Have*: amizades (RF10).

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
    dados pessoais e está sujeito à LGPD (2.8). As respostas de projeto
    são minimização, aviso ao usuário (RNF04) e cálculo fora da IA. No
    teste, há TCLE e anonimização por código (P1, P2...), seção 3.8.
  - *"E a transferência internacional (art. 33)?"* **Atenção: o texto do
    TCC não trata o art. 33.** Resposta honesta: o trabalho se concentrou
    em finalidade, necessidade, transparência e no art. 20; a
    transferência internacional é um ponto a aprofundar. Não atribuir o
    art. 33 a Lima e Sá.

### 5. Brooke (1996), "SUS: A 'Quick and Dirty' Usability Scale"
- **Onde:** 2.6 (Usabilidade), 3.1 (Classificação) e 3.8 (Validação).
- **O que diz (segundo o TCC):** o SUS tem dez afirmações em escala Likert
  de cinco pontos e gera uma pontuação de 0 a 100; é um dos instrumentos
  mais usados; o cálculo da pontuação segue o procedimento do autor.
- **Por que importa para o Panela:** é o instrumento padronizado de
  percepção de usabilidade do teste (objetivo específico V).
- **Perguntas prováveis:**
  - *"SUS com cinco pessoas faz sentido?"* É avaliação formativa: amostra
    pequena serve para achar problemas de interação. Os números são
    descritivos, sem generalização estatística, e isso está assumido como
    limitação (3.8).
  - *"De onde vem o 68?"* De Sauro e Lewis (2016), não de Brooke. A
    escala adjetiva vem de Bangor, Kortum e Miller (2008). A página
    auxiliar do TCC pede que Brooke não seja usado sozinho para justificar
    os cinco participantes nem o limiar de 68.

### 6. Lourenço, Carmona e Lopes (2022), "Translation and Cross-Cultural Adaptation of the System Usability Scale to Brazilian Portuguese"
- **Onde:** 2.6 (Usabilidade) e 3.8 (Validação).
- **O que diz (segundo o TCC):** versão do SUS traduzida e adaptada ao
  português brasileiro.
- **Por que importa para o Panela:** é a versão aplicada aos
  participantes; evita usar uma tradução própria, sem validação, num
  instrumento padronizado.
- **Pergunta provável:**
  - *"Por que não traduziu você mesmo?"* Porque uma tradução caseira muda
    o instrumento e a comparação com as referências de leitura do SUS
    perde sentido. Usei a versão publicada com tradução e adaptação
    transcultural.

### Reserva (não estão no slide "Bases", mas podem aparecer)
- **Lee e Bellini (2025)**, CHI '25: analisam 31 apps de tecnologia
  financeira colaborativa e mostram que o desenho dessas ferramentas media
  confiança, autoridade sobre a informação e responsabilidade (Introdução
  e 2.5). Útil se a banca perguntar por que tratar rateio como problema
  social, e não só matemático.
- **Sauro e Lewis (2016)** e **Bangor, Kortum e Miller (2008)**: leitura
  da pontuação SUS (média 68, faixas de graus, escala adjetiva). Entram no
  slide de resultados.

---

## Lista completa das referências citadas no texto

31 entradas citadas (via `\parencite` e `\textcite`). Título curto.

| Referência | Título curto | Seção do TCC | Papel no argumento |
|---|---|---|---|
| Alenazi e Sas (2023) | Evaluating Budgeting Apps | 1.3, 2.9 | Lacuna planejar x registrar em apps de orçamento (evidência adjacente) |
| Bangor, Kortum e Miller (2008) | Empirical Evaluation of the SUS | 2.6 | Escala adjetiva para interpretar o SUS |
| Bommasani et al. (2021) | Opportunities and Risks of Foundation Models | 2.7 | Base conceitual de modelos de linguagem / *foundation models* |
| Brooke (1996) | SUS: A "Quick and Dirty" Usability Scale | 2.6, 3.1, 3.8 | Instrumento SUS e cálculo da pontuação |
| Clegg e Barker (1994) | CASE Method Fast-Track | 3.4 | Origem da técnica MoSCoW (escopo do MVP) |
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
| Krug (2014) | Don't Make Me Think, Revisited | 2.1, 2.6 | Interface autoexplicativa; erro de interface gera cobrança indevida |
| Lakatos e Marconi (2017) | Fundamentos de metodologia científica | 3.1 | Pesquisa aplicada; procedimentos (revisão, comparação, protótipo) |
| Lee e Bellini (2025) | In the Balance (CHI '25) | Introdução, 2.5 | Fintech colaborativa media confiança e responsabilidade |
| Lima e Sá (2020) | IA e LGPD: direito à explicação | 2.8 | LGPD: tratamento, art. 6º, art. 20; restrições do resumo por IA (RNF04) |
| Lourenço, Carmona e Lopes (2022) | SUS em português brasileiro | 2.6, 3.8 | Versão validada do SUS usada no teste |
| Norman (2013) | The Design of Everyday Things | 2.1, 2.6 | Design centrado no humano: affordances, feedback, mapeamento |
| Oliveira et al. (2016) | Mobile Payment: Determinants of Customer Adoption | Introdução | Fatores de adoção de pagamento móvel |
| Pressman e Maxim (2020) | Software Engineering: A Practitioner's Approach | 2.1, 2.2, 2.3, 3.2 | Escolha arquitetural, separação de camadas, desenvolvimento incremental |
| Sauro e Lewis (2016) | Quantifying the User Experience | 2.6, 3.8 | Média 68 e faixas de graus para ler o SUS |
| Schmidt e Bannon (2013) | Constructing CSCW | 2.5 | Articulação, percepção do estado do grupo, visibilidade das ações |
| Severino (2016) | Metodologia do trabalho científico | 3.1 | Abordagem qualitativa com elementos quantitativos |
| Sommerville (2025) | Software Engineering | 2.1, 2.2, 2.3, 3.2 | REST, modelo relacional/ACID, desenvolvimento incremental |
| Splitwise (2026) | site oficial | Introdução, 2.4 | Solução correlata; diferentes critérios de rateio |
| Tricount (2026) | site oficial | Introdução | Solução correlata |
| Venkatesh et al. (2003) | Toward a Unified View (UTAUT) | Introdução | Aceitação de tecnologia |
| Zhao et al. (2023) | A Survey of Large Language Models | 2.7 | Base conceitual de LLMs |

## Entradas do `.bib` que não são citadas no texto
- `abnt10520_2023` (NBR 10520, citações) e `abnt6023_2025` (NBR 6023,
  referências). Não há `\nocite` no `main.tex`, então hoje não aparecem na
  lista de referências do PDF. Decisão do autor: manter só como normas
  seguidas (sem citar) ou remover do `.bib`.

## Pontos de atenção encontrados na conferência
- O texto menciona "Codd em 1970" (2.3) sem referência própria; a
  citação da frase é Sommerville (2025). Se a banca perguntar, a fonte
  usada é o Sommerville.
- O número mínimo de cinco participantes (3.8) é justificado pela
  "prática de avaliações formativas", sem citação. Não inventar fonte na
  defesa; responder com o argumento formativo e a limitação assumida.
- O art. 33 da LGPD (transferência internacional) não aparece no texto.
