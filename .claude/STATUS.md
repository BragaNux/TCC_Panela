# Status: 2026-11-09 (APK 1.2.0 com a aba Plano, apresentação refeita)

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
- **Servidor:** o mesmo desde o deploy de 07/11. A chave da Anthropic foi trocada em 08/11; ela vale cerca de 30 dias (até ~08/12). O backup do `.env` está em `~/panela/backups/env.202611090054`.
- **APK 1.2.0 (código 4, 09/11)** em `Desktop/panela-apk/panela.apk`.
  - **O que mudou:** a aba **Plano** na panela (Resumo, Despesas, Plano, Pessoas) e o ícone do calendário que saía do campo de data (1.1.1). O backend não mudou.
  - **Versões antigas:** `panela-1.1.0-2026-11-07.apk` e `panela-1.0.0-2026-10-31.apk`.
- **Testes:** 321 do app passando, 74 do backend.
- **Ainda não testado:** o resumo da IA pelo app com a chave nova (fazer no ensaio da demo).
- **Docker e emulador:** a stack dev local e o emulador podem estar ligados (dá para parar). O emulador está com `wm size 1080x2400` e densidade 440: rodar `adb shell wm size reset` e `adb shell wm density reset`.

## Apresentação (refeita em 09/11)
- **`slides.html`:** 20 slides principais, planejado 13:35 e limite 15:00.
  - **Slides novos:** objetivos, metodologia, referências, a IA por dentro (para o professor Rhauani), o método da avaliação, as melhorias depois do feedback e os trabalhos futuros.
  - **Contador discreto no alto:** começa ao sair do slide 1; amarelo em 12:30, vermelho em 14:00, pisca em 15:00. A tecla Z zera.
  - **Apêndice técnico da IA:** tecla I.
  - **Modo apresentador (tecla A, desde 09/11):** a fala inteira de cada slide, para ler, numa janela no notebook, sincronizada com o projetor. A tecla L abre o roteiro para imprimir, e o `LEITURA.md` tem o mesmo texto para o celular.
  - **De onde vem a fala:** do bloco `<script id="falas">` do `slides.html`, que segue o `CADERNO.md`, Parte 1. Se mudar a fala, mude nos três.
- **`CADERNO.md`:** é o que o autor copia à mão.
  1. A fala completa de cada slide.
  2. Os números de cor.
  3. "Como funciona": login e JWT, saldo, centavo, heurística gulosa, Pix, SUS, LGPD.
  4. 14 perguntas do professor de IA.
  5. As perguntas gerais.
  6. O mapa.

  Na resposta 1 da Parte 4 (por que o Haiku), o autor precisa confirmar o próprio motivo.
- **Outros arquivos:**
  - `ROTEIRO.md`: só logística, porque a fala está no caderno;
  - `DEMO.md`: o passo 2 agora usa a aba Plano, e a demo tem 2:20.
- **`PERGUNTAS.md`:** a pergunta 40 ainda tem a marca `[RASCUNHO]`. Ela sai na rodada final.

## Próximos passos
- **10 e 11/11:** ajustes do orientador, se ele pedir.
- **Rodada final, quando o orientador disser "pode entregar":**
  - tirar a página auxiliar e a marca da pergunta 40;
  - rever a frase do commit publicado (`3da0570`, de 07/11). O APK que a banca recebe é o 1.2.0;
  - gerar o PDF final e dar o push.
- **Depois:** o autor envia à banca o PDF, o APK e o convite do repositório (ele faz o convite à mão).
- **13/11:** entrega. **19/11, 21h:** defesa.

## Pendências com o autor ou o orientador
- **E-mail do orientador:** já está no rodapé (`fernandopuntel@gmail.com`, enviado por ele em 10/11; commit a0b6b6a).
- **10/11:** o orientador disse que está tudo certo. O autor fica de mandar o documento final e esperar o ok dele para enviar.
- **Revisões com o Fable (10 e 11/11):** os relatórios estão no scratchpad desta sessão, em `revisao-fable-tcc.md` e `revisao-fable-codigo.md`.
  - **Aplicado no TCC** (commit a03cc2e, 67 páginas): SUS "oito das dez", T5 com dois erros pelo cabeçalho, ressalvas do teste de exatidão da IA, commit do app 1.2.0 (`9f300d2`), nove sessões remotas, CNS 510 só no inciso VIII, chave Pix possivelmente real em duas contas, ressalva da sessão de P15, intervalo t e português.
  - **Aplicado nos docs** (commit d0ae8b0): README na raiz e cabeçalho do relatório de segurança.
  - **74 de 74 testes do backend passando** em 11/11.
- **Decisões pendentes do autor:**
  - **push** dos três commits locais;
  - **deploy de quatro correções pequenas do backend:**
    - a chave Pix de um convidado pendente aparece para quem o convidou;
    - o "realizado" da aba Plano soma o "Já paguei";
    - um erro da Anthropic vira o texto do resumo;
    - as rotas de IA não têm limite de tamanho do texto;
  - **a pasta `apresentacao/`**, com o caderno e as respostas ensaiadas, fica visível para a banca no repositório;
  - **trocar a senha `teste123`** das contas de demonstração e das contas auxiliares no servidor;
  - **confirmar no TCC:** as execuções "take3" e "take6" do teste de exatidão, P3 e P4 "no computador" na T7, se o RNF01 fica como "Atendido", a API corrigida em 03/11 durante a coleta (sessões de P15, P6 e P2) e a grafia "Ciências da Computação" do orientador.
- **Avisar o orientador** de que o PDF dele não tem o parágrafo da IA nem a aba Plano.
- **Folha de aprovação:** data em branco, por decisão do autor. "Emílio" veio do pedido do orientador; o Lattes escreve "Emilio".
- **Chaves:** só a da Anthropic mudou, por decisão do autor (08/11). Não insistir em trocar as outras.
- O backup em `Desktop/backup-git-TCC/` tem nomes: não compartilhar e apagar depois da defesa.
