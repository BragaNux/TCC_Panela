# Status: 2026-11-13 (TCC enviado à banca; apresentação refeita do zero)

## Onde estamos
- **Coleta fechada em 07/11, n = 10 final.** As contas de teste têm as senhas em `panela-app/secrets/senhas-contas-teste.txt` (fora do git) e são apagadas depois da defesa e da entrega final.
- **Monografia, 65 páginas** (`TCC_Final/main.tex`), compila sem aviso. A cópia para enviar está em `Desktop/TCC_Panela_Brayan_Martins_de_Oliveira.pdf` (09/11).
  - Sem azul (`\revisaofalse`), edições em `\novo`.
  - A página auxiliar continua dentro de `\iffalse`. Ela sai na rodada final.
- **Mudanças de 08 e 09/11 no TCC:**
  - rodapés `*`/`**` da abertura;
  - parágrafo do uso de IA no fim da 3.2 (pedido do professor da disciplina);
  - aba Plano na 3.7 (texto e Figura 6) e na 4.4, como melhoria pós-teste não avaliada;
  - prints novos `panela-resumo.jpg`, `panela-despesas.jpg` e `panela-plano.jpg` (4 abas);
  - três ideias do autor em trabalhos futuros: lista de compras pela IA, nota fiscal com subdespesas e panela individual para meta.
- **Números (n = 10):**
  - SUS: média 82,3 (A), mediana 87,5, IC 95% de 69,4 a 95,1;
  - tarefas: 6 de 8 pelo critério prévio, 3 de 8 pelo estrito;
  - autorrelatos contraditos: 8.
- **CEP:** não submetido, registrado como limitação. Nunca afirmar dispensa.

## App e servidor
- **Servidor:** novo deploy em 11/11 (commit `f254cbf`), com quatro correções da revisão:
  - não mostra a chave Pix de quem foi só convidado;
  - o "realizado" da aba Plano não soma o "Já paguei";
  - o resumo cai no texto do sistema se a IA falhar;
  - as rotas de IA têm limite de tamanho, e o `POST /api/ai/plan` saiu.
- **Para voltar à versão anterior:** a imagem anterior está na VM com a tag `panela-api-backup:antes-20261111`.
- **Chave da Anthropic:** trocada em 08/11; vale cerca de 30 dias (até ~08/12). O backup do `.env` está em `~/panela/backups/env.202611090054`.
- **APK 1.2.0 (código 4, 09/11)** em `Desktop/panela-apk/panela.apk`.
  - **O que mudou:** a aba **Plano** na panela (Resumo, Despesas, Plano, Pessoas) e o ícone do calendário que saía do campo de data (1.1.1). O backend não mudou.
  - **Versões antigas:** `panela-1.1.0-2026-11-07.apk` e `panela-1.0.0-2026-10-31.apk`.
- **Testes:** 321 do app passando, 79 do backend (5 novos em 11/11).
- **Ainda não testado:** o resumo da IA pelo app com a chave nova (fazer no ensaio da demo).
- **Docker e emulador:** a stack dev local e o emulador podem estar ligados (dá para parar). O emulador está com `wm size 1080x2400` e densidade 440: rodar `adb shell wm size reset` e `adb shell wm density reset`.

## Apresentação (refeita do zero em 13/11)
- **Por quê:** o professor da disciplina de TCC orientou pouco texto e gatilhos no slide, nomes técnicos (como o do método) na tela e o último slide como resumo do trabalho (sem "obrigado"), porque ele fica na tela durante as perguntas. Na sala, o notebook fica longe: só passador ou mouse, sem teclas.
- **`slides.html`:** 20 slides (15 principais e 5 extras), um arquivo só (fontes e imagens embutidas, funciona offline). De 12:30 (extras só na frase curta) a 14:25 (extras completos).
  - Ordem: capa, problema, correlatos, pergunta e objetivos, método, requisitos (MoSCoW), arquitetura, solução, demo (6 cliques com as telas reais), testes técnicos, usuários, achado principal (T5 antes e depois), limitações, futuros, conclusão.
  - Extras, a pedido do autor (13/11), como reserva de tempo: 06.1 modelo de dados, 06.2 privacidade e LGPD, 08.1 cálculo do acerto, 09.1 proteções da IA, 10.1 percepção. A numeração com ponto é o sinal para o autor; o `ROTEIRO` traz, para cada um, a frase curta e o horário-limite do cronômetro para falar completo.
  - Navegação: passador, clique esquerdo/direito, setas, Page Up/Down; F5 põe em tela cheia (não recarrega); B tela preta; o último slide não avança. Testada com `fonte/nav-test.mjs` (37 de 37, com o cronômetro).
  - Demo (slide 11): se existir `demo.mp4` ao lado do `slides.html`, o slide toca o vídeo no lugar dos prints (ver `DEMO.md`).
  - Cronômetro (15/11, a pedido do autor): canto superior direito, começa no primeiro clique, amarelo com 30 s de atraso sobre o fim planejado do slide, vermelho com 1 min (ou após 14:30), piscando após 15:00; nos extras mostra COMPLETO ou CURTA; some no slide final; Z zera. Tempos vêm de `fonte/falas.cjs`.
- **Gerados de `apresentacao/fonte/`** (ver `fonte/LEIA.md`): `slides.html`, `slides.pdf` (reserva), `ROTEIRO.md` e `ROTEIRO.pdf` (fala por slide, para passar a limpo no caderno), `PARA_O_CLAUDE_CONVERSA.md` (treino no Claude).
- **`ESTUDO.md`:** números, "como funciona" e perguntas longas (as Partes 2 a 5 do antigo `CADERNO.md`). `PERGUNTAS.md` e `REFERENCIAS_CHAVE.md` continuam valendo.
- **Apagados:** `LEITURA.md` e `CADERNO.md` (eram da apresentação antiga; estão no histórico do git).
- **Kit para baixar (13/11):** `fonte/kit.cjs` monta `Desktop/Kit_Defesa_Panela/` e o `.zip` (slides, PDFs, roteiro, material de estudo de 23 páginas, TCC e imagens). Enviado ao autor. Gerar de novo depois de qualquer mudança nos slides.
- **Em aberto:** o autor ainda não respondeu se quer a linha "Resposta à pergunta" (9 de 10 perceberam clareza; transparência depende de como o saldo é mostrado) no slide final, no lugar da linha "Achado". A recomendação foi manter o slide final estático, sem GIF.

## Próximos passos
- **12/11, rodada final feita (o orientador liberou o envio):**
  - página auxiliar removida do `main.tex`;
  - marca de rascunho da pergunta 40 removida;
  - resposta 10 das "10 perguntas" alinhada com a 3.2 do TCC (implementação e revisão de código e testes, redação e revisão do texto).
- **PDF final:** 67 páginas, sem avisos, em `Desktop/TCC_Panela_Brayan_Martins_de_Oliveira.pdf`. A folha de aprovação segue com a data em branco, por decisão do autor.
- **12/11: TCC enviado à banca** (PDF e APK 1.2.0), depois do ok do orientador. Falta só o convite do repositório para quem mandar o usuário do GitHub.
- **19/11, 21h:** defesa. O autor ensaia com o `PARA_O_CLAUDE_CONVERSA.md` numa conversa com o Claude.
- **Depois da defesa:**
  - apagar as contas de teste do servidor;
  - apagar a pasta `Desktop/backup-git-TCC/`;
  - renovar a chave da Anthropic, que vence por volta de 08/12.

## Pendências com o autor ou o orientador
- **E-mail do orientador:** já está no rodapé (`fernandopuntel@gmail.com`, enviado por ele em 10/11; commit a0b6b6a).
- **Orientador:** deu o ok final; o TCC foi enviado à banca em 12/11.
- **Revisões com o Fable (10 e 11/11):** os relatórios estão no scratchpad desta sessão, em `revisao-fable-tcc.md` e `revisao-fable-codigo.md`.
  - **Aplicado no TCC** (commit a03cc2e, 67 páginas): SUS "oito das dez", T5 com dois erros pelo cabeçalho, ressalvas do teste de exatidão da IA, commit do app 1.2.0 (`9f300d2`), nove sessões remotas, CNS 510 só no inciso VIII, chave Pix possivelmente real em duas contas, ressalva da sessão de P15, intervalo t e português.
  - **Aplicado nos docs** (commit d0ae8b0): README na raiz e cabeçalho do relatório de segurança.
  - **74 de 74 testes do backend passando** em 11/11.
- **Decisões do autor em 11/11:**
  - push e deploy autorizados, os dois feitos;
  - `apresentacao/` pode ficar visível para a banca;
  - a senha `teste123` das contas de demonstração fica, porque as contas serão apagadas depois da defesa;
  - **as confirmações já entraram no TCC:**
    - sessões remotas com o app no celular e o formulário no computador;
    - "take3" e "take6" são o número de posições enviadas;
    - RNF01 "Atendido", com dois pontos abertos;
    - "Ciência da Computação".
  - **Divergência:** o autor lembrava que a API recebeu as correções de segurança só depois da coleta. Pelo git, o deploy foi às 15h44 de 03/11, antes das sessões de P6 e P2, e o TCC agora diz isso.
- **Avisar o orientador** de que o PDF dele não tem o parágrafo da IA nem a aba Plano.
- **Folha de aprovação:** data em branco, por decisão do autor. "Emílio" veio do pedido do orientador; o Lattes escreve "Emilio".
- **Chaves:** só a da Anthropic mudou, por decisão do autor (08/11). Não insistir em trocar as outras.
- O backup em `Desktop/backup-git-TCC/` tem nomes: não compartilhar e apagar depois da defesa.
