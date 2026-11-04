# Status: 2026-11-02 (manhã: teste com n = 5, TCC escrito, pente fino de segurança)

## 03/11 (mais recente)
- **P2 ([nome omitido]) lançado, n = 10:** T3 = N (só a reserva de 200, sem orçamento; criou pela nova despesa) e T8 = N (sem chave no perfil), embora tenha marcado tudo como feito sozinho. SUS 97,5. **Com n = 10: SUS 82,3 (A pela escala, que começa em 80,8), mediana 87,5; 6 de 8 no critério (T3 70%, T5 70%, T8 no limite com 80%).** Os números ainda podem mudar até 08/11.
- **P6 lançado, n = 9:** fez tudo sozinho; T3 com a data 10/11/1920 (segunda data no passado, depois do P9). SUS 82,5, D = 2. Pediu um tutorial na primeira entrada. **Com n = 9: SUS 80,6 (A−), mediana 87,5; 6 de 8 no critério (T3 78%, T5 67%).**
- **Defesa: qui 19/11 às 21:00**, Banca 2, sala Mini 2 AMF 3. Banca: Daniel Visentini, Fernando Puntel e Rhauani Weber. Atualizar na apresentação (ROTEIRO, PERGUNTAS) e na página auxiliar do TCC.
- **Backend de segurança no ar desde 03/11, 18:44** (merge `f8a449b`, aprovado pelo autor). Backup antes: `~/backups/panela_db_20261103_1843_antes_seguranca.sql.gz`. Funcionais 20/20 contra a VM, porta 8080 só local, `users/search` com 404, forgot-password com resposta igual. App e APK continuam iguais aos de 31/10.
- **Coleta estendida até dom 08/11** (decisão do autor em 03/11, antes de ver mais resultados: muitos convidados só podem no fim de semana). Fechar nessa data independente da nota.
- **Plano até a entrega:**
  - seg 09/11: deploy das melhorias + APK novo, TCC com números finais (trocar "até cerca de 05/11" por 08/11) e slides;
  - 10 e 11/11: folga para o orientador;
  - 12/11: rotacionar chaves, remover a página auxiliar, PDF final;
  - 13/11: entrega;
  - depois disso, ensaios.
- **Não fazer deploy do app nem gerar APK antes de 08/11** (versões misturadas no teste). O backend de segurança já subiu (03/11).
- **P15 ([nome omitido], [relação omitida]) lançada, n = 8:** mais de 30 anos, trabalha, moradia. A filha (P1)
  ajudou: T2 e T8 = A; T7 = S (o autor confirmou, mas ela não colou o código).
  SUS 87,5. **Com n = 8: SUS médio 80,3 (A−), mediana 87,5;** 6 de 8 tarefas no critério (T3 com 75%,
  T5 com 63%). Média sem o P9: 86,1. O **TCC enviado ao orientador está com n = 7**: atualizar
  (macros, Tabelas 8 e 9, perfil, agora não mais homogêneo) quando a coleta fechar, por volta de 05/11.
- **Limitação do método remoto, para o TCC:** parte dos participantes respondeu o Forms no
  computador e usou o app no celular. O código Pix copiado na T7 ficava no celular e não
  tinha como ser colado no Forms. Por isso, na T7, a ausência do código não indica falha
  (P3, P4 e P15 contam pelo autorrelato). Citar no Método e nas limitações.
- A planilha do Drive não foi atualizada para a P15 (o conector do Google caiu): o autor marca à mão.

## 02/11 à noite
- **Push feito até `4b1d9c5`** (o autor aprovou). O servidor continua sem atualização até 05/11.
- **Monografia aprovada pelo autor.**
  - Agora com n = 7: SUS 79,3 (A−), mediana 87,5; 6 de 8 tarefas no critério (T3 e T5 abaixo).
  - 4 figuras com telas do app (`TCC_Final/Imagens/app/`, versão nova) e teste de carga. São 46 páginas.
  - A tabela de carga é a 7, então as de usabilidade viraram as Tabelas 8 e 9.
- **Apresentação pronta** em `apresentacao/`: `slides.html`, `ROTEIRO.md` (cerca de 12:30, regra de 10 a 15 min),
  `DEMO.md` e `PERGUNTAS.md`. Ainda não foi aberta num navegador; o autor precisa ensaiar e
  preencher os marcadores [AJUSTAR NO DIA] e [CONFERIR NO DIA].
- **App (no main, sem APK nem deploy):**
  - nenhum botão contornado: token `tonal` (areia), `receberTonal` em "Lembrar" e "Cobrar",
    `iaTonal` em "Gerar resumo" e "Sugerir", e os blocos tracejados viraram cards;
  - campos de descrição que crescem;
  - data da despesa no fuso do aparelho (antes caía no dia seguinte depois das 21h).
  - Visual aprovado pelo autor? Ele pediu "mais bonito"; mostrar os prints em
    `Desktop/panela-telas-novas/monografia/`.
- **Participantes:** P5 ([nome omitido]) e P13 ([relação omitida]; a conta era da mãe) lançados. P11 = [nome omitido],
  P12 = [nome omitido], P14 = [nome omitido] (provavelmente não vai fazer); P15 livre.
- Se mais gente responder: rodar o apurar e pedir ao `tcc-latex` para atualizar as macros, as Tabelas 8 e 9 e
  os textos. Se a média mudar, os slides e o ROTEIRO também mudam.

## Onde parei
- **Sem push desde 31/10.** O autor quer revisar as mudanças antes. Tudo está
  em commits locais no `main` e no branch `seguranca-pente-fino`.
- **Servidor e APK sem mudança desde 31/10.** Não publicar nada até os testes
  de usabilidade acabarem (prazo de respostas: cerca de 05/11), para todos os
  participantes testarem a mesma versão.
- **02/11 à tarde: P5 lançado, n = 6.** Ele lançou R$ 270 na T4 (90 x 3), e isso derrubou a T5
  (respondeu 210, a SUA PARTE) e a T7 (não tinha o que pagar). Com isso: SUS 75,8
  (B), mediana 86,3; 6 de 8 tarefas no critério (T3 com 67%, T5 com 50%). O **TCC
  ainda está com n = 5**: atualizar as macros, as tabelas e os textos da T3. P11 =
  [nome omitido] ([relação omitida]). O conferir agora lista as despesas de outro valor.
- **Teste de usabilidade (n = 5):** P1, P3, P4, P9 e P10 lançados em
  `avaliacao/teste-usabilidade/registro-sessoes.csv`.
  - SUS: média 78,5 (B+), mediana 87,5. O P9 deu 40 com um padrão de escala
    invertida; o valor fica como respondido.
  - Tarefas: 7 de 8 no critério. A T5 ficou em 60% (P9 e P10 erraram o
    "quanto você deve").
  - P13 foi usado pelo [relação omitida] (válido, 21 a 25 anos). Faltam P2, P6, P7, P8, P11
    ([nome omitido]), P12 ([nome omitido]) e P14 ([nome omitido], [relação omitida]); P15 livre. O
    `apurar.mjs` agora recusa linha com colunas a mais ou a menos.
- **TCC:** resultados com n = 5, Considerações Finais escritas e Tabela 5
  atualizada, tudo em azul. São 42 páginas.
  - Os números do SUS estão nas macros `\sus...`. Se mais gente responder,
    rodar o `apurar.mjs` e atualizar as macros, as Tabelas 7 e 8 e os
    parágrafos indicados na página auxiliar.
  - **Não escrever "A" nem "acima de 80" sem a apuração mostrar isso.** O
    autor pediu, e foi recusado.

## Melhorias no app (no `main`, sem deploy nem APK)
- Rascunho do planejamento guardado no aparelho, com o aviso "Sair sem
  salvar?" e o card "Planejamento não salvo" (`09935fa`). Corrige o bug do X
  na 1a etapa, que perdia o que estava só digitado.
- Cabeçalho da panela com "VOCÊ DEVE R$ X" no lugar de "SUA PARTE", e cartão
  "Seu acerto" com o atalho para o Pix (`7f9e3b5`).
- Aviso "Essa data já passou" no planejamento (`1262ced`). O TCC ainda diz
  que isso é trabalho futuro: ajustar o texto se for publicado antes da
  entrega.
- Prints dessas telas no emulador em `Desktop/panela-telas-novas/`.
- App com 287 testes passando.

## Pente fino de segurança (branch `seguranca-pente-fino`, não juntado)
- Relatório em `avaliacao/seguranca/RELATORIO.md` (só no branch, porque
  descreve falhas abertas no servidor).
  - **Alta gravidade:**
    - código de redefinição de senha sem limite de tentativas;
    - login sem limite de tentativas;
    - pacotes NuGet vulneráveis.
  - **Média gravidade:**
    - Pix exposto por `users/search`;
    - IA sem limite e com `?model=`;
    - `smtp-test`;
    - porta 8080 aberta na VM.
  - Corrigidos todos, menos o token que continua valendo depois de trocar a
    senha (precisa mudar o app junto).
- Mexe em endpoint de autenticação: **precisa do OK do autor** para ir ao
  `main` e ao servidor. Ao publicar, copiar também o
  `deploy/vm/docker-compose.yml`, que deixa a porta 8080 só local.
- Backend com 74 testes passando e funcionais 20/20 no local. A IA resistiu
  a 8 de 8 injeções de prompt.

## Teste de carga da VM (02/11, só leitura, conta p15)
- 83.951 requisições, de 5 a 200 usuários simultâneos, **zero erros**. A
  vazão estabiliza perto de 1.000 req/s, com p95 de 400 ms em 200 usuários.
  Detalhes em `avaliacao/teste-carga/RESULTADO.md`; script em
  `panela-app/scripts/teste-carga.mjs`.

## Precisa do autor
1. Revisar as mudanças, dar o OK para o push e decidir sobre o branch de
   segurança.
2. Depois de 05/11: OK para o deploy (VPN ligada). Eu publico o branch de
   segurança e as melhorias, gero o APK e refaço os prints.
3. Ler o azul do TCC. Pontos abertos:
   - MCP e voz sem referência na bibliografia;
   - o tom de "parcialmente atendido" no Objetivo II.
4. Pendência antiga: o "Acesso em" da referência da LGPD.

## Bloqueios
Nenhum. Depois de reiniciar o PC:
- abrir o Docker Desktop e rodar, em `panela-app/`:
  `DATABASE_URL=postgresql://postgres:postgres@postgres:5432/panela_teste docker compose -f docker-compose.dev.yml up -d`;
- o servidor só é acessível pela VPN da AMF;
- **emulador:** o Steam ocupa `127.0.0.1:8080`, então o `10.0.2.2` cai nele.
  Gerar o APK de dev com `--dart-define=PANELA_API_URL=http://<IP do PC>:8080`.

## Servidor (VM da AMF)
- Endereço: `https://api.panela.host:9443`, com tudo até 31/10.
- Backups do banco em `~/backups/` na VM.
- Deploy: guia em `panela-app/deploy/vm/README.md`.
- Contas do teste: `p1..p15@panela.test` / `teste123`.
- Certificado vence em 27/01/2027. Trocar a senha da VM, que passou pelo chat.

## Prazos e antes da entrega
- **Entrega 13/11**; apresentações na semana de 20/11 (sorteio); o domínio
  vence em 30/11.
- Antes da entrega:
  - rotacionar as chaves (Anthropic, Firebase, JWT_SECRET);
  - trocar `\revisaotrue` por `\revisaofalse`;
  - remover a página auxiliar do `main.tex`.

## Lembretes fixos
- TCC de uma colega em `tcc_amigos/`: fora do git, nunca commitar.
- Azul de revisão no TCC: tudo que mudou desde `f02a98c` sai em azul.
