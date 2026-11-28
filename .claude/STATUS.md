# Status: 2026-11-20 (TCC aprovado com 9,6; limpeza pós-defesa feita)

## Onde estamos
- **TCC entregue.** Enviado à banca em 12/11 (PDF de 67 páginas e APK 1.2.0), depois do ok do orientador. O PDF está em `entregas/TCC_Panela_Brayan_Martins_de_Oliveira.pdf`. Não mexer mais no `main.tex`. A folha de aprovação fica com a data em branco, por decisão do autor.
- **Defesa feita em 19/11/2026, às 21:00: aprovado com nota 9,6.** A banca pediu ajustes no texto, quase todos para enxugar (o trabalho ficou completo demais e dá para resumir). O orientador vai mandar a lista; aí ajustar o `main.tex` (edições em `\novo`, sem travessão). Além disso, restam as tarefas de "Depois da defesa", abaixo.
- **Números que não mudam (n = 10):** SUS 82,3 (A), mediana 87,5, IC 95% de 69,4 a 95,1; 6 de 8 tarefas pelo critério prévio e 3 de 8 pelo estrito; 3 de 10 erraram a T5; 91 de 91 verificações funcionais; 79 testes unitários; 83.951 requisições sem erro; 219 de 219 valores da IA. CEP não submetido, registrado como limitação (nunca afirmar dispensa).
- **A banca ainda não usou o app.** Consultas de leitura ao banco de produção em 13, 14 e 15/11: nenhuma conta nova e nada gravado depois do uso do autor em 11/11 às 19h40. A consulta exige a VPN da AMF, que desvia toda a internet do computador do autor: ligar só para consultar e desligar em seguida.

## Pré-apresentação ao professor Rhauani (16/11)
- Ele avisou que vai perguntar duas coisas: **por que o trabalho só "se aproxima" da Design Science Research** e **o Open Finance**.
- As respostas foram conferidas em fonte primária em 16/11:
  - Hevner et al. (2004), que está nas referências do TCC: as sete diretrizes, a frase de que cada uma deve ser atendida de alguma forma, e a diferença entre projeto de rotina e pesquisa em design.
  - Resolução Conjunta nº 1/2020 do Banco Central e do CMN, texto consolidado de dezembro de 2025: só participam instituições autorizadas pelo Banco Central (art. 1º e 6º); definições de iniciação de pagamento e de consentimento (art. 2º); parceria com empresa não autorizada para dados (art. 36).
- **O TCC não cita o Open Finance pelo nome.** Ele trata do assunto como pagamento dentro do app (RF12, Won't Have). As respostas dizem isso.
- **Cuidado de vocabulário:** dado bancário não é "dado pessoal sensível" na LGPD. Dizer "dados bancários".
- Respostas, âncoras e aprofundamentos: `apresentacao/fonte/falas.cjs` (PERGUNTAS com `anunciada`, e SEGUIMENTOS) e `apresentacao/PERGUNTAS.md` (R1 a R7, no topo).

## Apresentação
- **Por que é assim:** o professor da disciplina orientou pouco texto e gatilhos no slide, nomes técnicos na tela e o último slide como resumo (sem "obrigado"), porque ele fica na tela nas perguntas. Na sala, o notebook fica longe: só passador ou mouse.
- **`slides.html`:** 20 slides de fala (15 principais e 5 extras), de 11:25 (extras só na frase curta) a 13:20 (extras completos), e depois da conclusão a lista de apoio e 8 slides de apoio. Um arquivo só, funciona offline.
  - Extras (número com ponto): 06.1 modelo de dados, 06.2 privacidade e LGPD, 08.1 cálculo do acerto, 09.1 proteções da IA, 10.1 percepção.
  - **Apoio (17/11, a pedido do autor):** DSR e Open Finance saíram da fala, porque ele quer que o professor pergunte, e viraram A1 e A2 depois da conclusão; A3 ChatGPT, A4 IA no trabalho, A5 dez participantes, A6 critério estrito, A7 ética, A8 antes e durante o TCC. Da conclusão, 1 clique mostra a lista e cada clique seguinte entra no próximo apoio; depois do A8 volta à conclusão. Os apoios ficam fora do tempo da fala; a resposta de cada um vem de PERGUNTAS (campo `perg`).
  - O celular do slide final troca de tela sozinho a cada 4,5 s (seis telas do app), a pedido do autor.
  - Também de 17/11: "Pagar pelo app" em trabalhos futuros; linha "Resposta" (9 de 10 perceberam clareza) no slide final; título das limitações "O estudo tem limites claros"; conserto do "0 erros".
  - Cronômetro no canto: começa ao sair da capa (e recomeça do zero a cada vez), amarelo com 30 s de atraso sobre o fim planejado do slide, vermelho com 1 min ou após 14:30, piscando após 15:00; nos extras mostra COMPLETO ou CURTA; some no slide final e não volta nos apoios; Z zera.
  - Demo: slide 11, seis cliques com telas reais; toca `demo.mp4` se existir ao lado do arquivo (`DEMO.md`).
- **Para decorar (17/11):**
  - `treino.html`: treinador. Mostra o slide, o autor fala, pede dica (as batidas) ou confere a fala e marca Travei, Quase ou Falei bem. Abas Ordem (pontes), Números, Perguntas (anunciadas primeiro) e Plano. O progresso fica no navegador.
  - `COLA.pdf`: cola de mão. Frente com uma linha por slide (batidas e ponte); verso com as perguntas anunciadas e os números.
  - `ROTEIRO.md` e `ROTEIRO.pdf`: fala completa, com as duas respostas anunciadas no começo.
  - `PARA_O_CLAUDE_CONVERSA.md`: treino por voz no Claude, começando pelas anunciadas.
- **Tudo é gerado de `apresentacao/fonte/`** (ver `fonte/LEIA.md`). Um comando gera, testa e monta o kit: `node apresentacao/fonte/tudo.cjs`. A fonte única de falas, tempos, perguntas, números e plano é `fonte/falas.cjs`. Testes dos slides (com apoios e carrossel) e do treinador passando em 17/11.
- **Kit:** `entregas/Kit_Defesa_Panela/` e o `.zip` (7,6 MB), com o treinador e a cola.
- **`ESTUDO.md`, `PERGUNTAS.md` e `REFERENCIAS_CHAVE.md`** continuam valendo como material de estudo.
- **Regra mantida:** nada entra no slide que contradiga o TCC. O que não está no texto (Open Finance) entra como elaboração do RF12 e é dito assim.

## App e servidor
- **Servidor:** deploy de 11/11 (commit `f254cbf`). Imagem anterior na VM: `panela-api-backup:antes-20261111`.
- **APK 1.2.0** em `entregas/apk/panela-1.2.0.apk` (os antigos foram apagados em 20/11). Se um aparelho abrir com erro 401 depois de instalar por cima, é login antigo: sair e entrar de novo.
- **Chave da Anthropic:** trocada em 08/11, vale até cerca de 08/12. O resumo da IA pelo app com a chave nova ainda não foi testado pelo autor.
- **Testes:** 321 do app e 79 do backend.
- **Computador do autor (15/11):** o Steam estava com a aceleração por GPU desligada e o disco C com 13% livre (149 GB de jogos no C, 385 GB livres no D). Foi só diagnóstico; nada foi alterado.

## Próximos passos
- **Autor, até a defesa:** seguir o plano do `treino.html` (aba Plano) ou do `ROTEIRO.md`; imprimir a `COLA.pdf`; convidar para o repositório quem mandar o usuário do GitHub.
- **Perguntar ao autor:** quanto tempo levou a pré-apresentação e se o professor comentou mais alguma coisa. Com isso dá para recalibrar os tempos.
- **Feito em 20/11, com o OK do autor:**
  - push de tudo até `bc5f547`;
  - `Desktop/backup-git-TCC/` apagada (era o histórico de antes da limpeza dos nomes);
  - no servidor: backup em `~/panela/backups/panela_db_20261120_antes_limpeza.sql.gz` e, numa transação com travas, apagadas as 73 contas `@panela.test` e as 51 panelas sem nenhum membro real (inclusive a "Teste de push", criada por conta de teste). Ficaram 11 contas reais (as do autor, do professor Rhauani, de conhecidos e uma criada em 19/11, provavelmente pelo QR code) e 15 panelas. API ok depois.
- **Ainda pendente:**
  - ajustes de texto pedidos pela banca (enxugar), quando o orientador mandar a lista;
  - renovar a chave da Anthropic por volta de 08/12 (`panela-app/deploy/vm/trocar-chave-ia.mjs`);
  - domínio na Hostinger vence em 30/11 (o autor renova);
  - o APK no Drive segue aberto para "qualquer pessoa com o link" (QR code do slide final); fechar se o autor pedir;
  - `panela-app/secrets/senhas-contas-teste.txt` ficou sem uso (as contas não existem mais).

## Decisões do autor que continuam valendo
- `apresentacao/` pode ficar visível para a banca. A senha `teste123` das contas de demonstração fica até as contas serem apagadas.
- Só a chave da Anthropic foi trocada (08/11). Não insistir em trocar as outras.
- Slide final estático, sem GIF (recomendação aceita na prática; o autor não pediu animação).

## Arquivos fora do git (20/11)
A área de trabalho foi limpa: tudo do Panela fica dentro de `TCC_Panela/`. A pasta `entregas/` está no `.gitignore` e guarda o PDF entregue, o APK 1.2.0, as telas de `telas-novas/` (13 delas não estão em outro lugar), as respostas brutas do formulário da avaliação (`dados-avaliacao/`, com texto livre dos participantes: não publicar) e o kit da defesa. O `vpn.txt` foi para `panela-app/secrets/`. Apagados: o rascunho `main.pdf` de outubro e os APKs 1.0.0 e 1.1.0.

## Revisão pedida pela banca (24/11)
- Pendências originais em `entregas/pendencias-banca/`; plano e situação item por item em `TCC_Final/REVISAO_BANCA.md`.
- **Texto:** todos os 21 itens aplicados, em azul (`\revbancatrue`; na entrega, trocar por `\revbancafalse`). 67 para 59 páginas, compila limpo. PDF para o autor revisar: `entregas/TCC_Panela_revisao_banca_EM_AZUL.pdf`. Commit `ef2dff1`.
- **Código:** edição de despesas (CRUD completo), API e app 1.3.0, commit `d352bbf`; 93 testes da API e 345 do app passando. APK em `entregas/apk/panela-1.3.0.apk`.
- **Deploy feito em 24/11** (com o OK do autor): imagem anterior guardada como `panela-api-backup:antes-20261124` e banco em `~/panela/backups/panela_db_20261124_antes_deploy.sql.gz`; API respondendo, sem erros. Push feito até `509527f`.
- **Versão final (28/11):** o autor revisou o azul e aprovou; `\revbancafalse` ligado, PDF de 59 páginas sem nenhuma cor de revisão, commit `854cd73`. Cópia em `entregas/TCC_Panela_Brayan_Martins_de_Oliveira_versao_final.pdf` (o PDF de 12/11 e o em azul continuam lá).
- **Falta:** push dos commits da versão final (pedir OK); conferir se as fotos de perfil são servidas sem token (apontado na revisão de segurança, não verificado); o APK no Drive (QR code) ainda é o 1.2.0.
