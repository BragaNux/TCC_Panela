# Status: 2026-11-07 (coleta fechada, deploy e APK 1.1.0 no ar)

## Onde estamos
- **Coleta do teste de usabilidade fechada em 07/11**, um dia antes do previsto, porque o autor confirmou com os convidados que mais ninguém vai fazer. **n = 10 é final.**
  - P7, P8, P11, P12 e P14 não usaram as contas: só têm o grupo "Aniversário da Bruna" criado na preparação.
  - As senhas dessas 5 contas foram trocadas em 07/11; as dos 10 que terminaram, em 05/11. Todas estão em `panela-app/secrets/senhas-contas-teste.txt`, fora do git.
  - As contas são apagadas depois da defesa e da entrega da versão final, conforme diz o Método.
- **Monografia, 65 páginas** (`TCC_Final/main.tex`), compila sem aviso. A cópia para enviar está em `Desktop/TCC_Panela_Brayan_Martins_de_Oliveira.pdf`. A versão com o CEP já foi para o orientador.
  - Sem azul (`\revisaofalse`), edições em `\novo`.
  - A página auxiliar (dentro de `\iffalse`) tem a "Atualização de 05 nov. 2026" com tudo o que mudou e as pendências.
- **Revisão geral de 07/11:**
  - forma ABNT/AMF: legendas em 10 pt, logo da AMF na capa, palavras-chave com ";", siglas, itálicos;
  - referências: dados de evento, DOIs (11 novos, conferidos na Crossref), arXiv com acesso;
  - apresentação: slide 7 (a IA recebe só saldos), nota do "sem internet" (são os 5), títulos e frases iguais em slides, roteiro e caderno, CEP nas limitações.
- **Números (n = 10):**
  - SUS: média 82,3 (A), mediana 87,5, DP 18,0, IC 95% de 69,4 a 95,1;
  - tarefas: 6 de 8 pelo critério pré-registrado, 3 de 8 pelo estrito;
  - autorrelatos contraditos pelo servidor: 8.
- **CEP:** a avaliação não foi submetida. O texto diz isso, explica por que a Res. 510/2016 não dispensa (art. 1º, § 1º; inciso I não cabe) e registra como limitação. Nunca afirmar dispensa.
- **Banca:** Prof. Me. Daniel Visentini de Barcelos e Prof. Me. Rhauani Weber Aita Fazul na folha de aprovação; a data (`\datadefesa`) está vazia.

## No ar desde 07/11 (deploy com o OK do autor)
- Backup do banco antes: `~/panela/backups/panela_db_20261107_antes_deploy.sql.gz` (e o código anterior em `backups/panela_backend_antes_20261107`). Migration `AddConsentimentoIa` aplicada; 428 conferido em produção com a conta P7 (só leitura).
- **APK 1.1.1 (código 3, 09/11)** em `Desktop/panela-apk/panela.apk`, apontando para o servidor: só corrige o ícone do calendário que saía do campo de data, sem mudar a API. O de 07/11 ficou como `panela-1.1.0-2026-11-07.apk` e o de 31/10 como `panela-1.0.0-2026-10-31.apk`. O TCC cita `3da0570` como a versão publicada em 07/11: rever a frase na rodada final.
- Também entraram: dica do e-mail no login, mensagem do 428 apontando para Perfil > Uso de IA, folhas e barras de baixo que não ficam sob os três botões do Android.
- resumo da IA com 6 por lado (`5abf1c2`);
- e-mail em pt-BR/UTF-8 (`896ef03`);
- consentimento da IA no backend (`d1cd39a`): `ConsentimentoIaEm`, migration `AddConsentimentoIa`, 428 sem aceite; busca por e-mail com 20/min;
- folha "Antes de usar a IA", Perfil > Uso de IA e Termos versão 2026-11-05 (`fda9c0d`);
- saldo no cabeçalho, "Seu acerto", rascunho do planejamento, aviso de data, tutorial e "Primeiros passos";
- **guia do primeiro evento (07/11)**: destaque por cima das telas de verdade, da criação da panela ao acerto (27 passos), oferecido na boas-vindas e em Perfil > Como usar o Panela; visão geral com 8 passos; "Abrir e planejar agora" agora recarrega a panela ao voltar. Percorrido inteiro no emulador. O TCC (Resultados e trabalhos futuros) diz só "um tutorial na primeira entrada": continua verdadeiro, mas dá para detalhar se o autor quiser.
- Testes: 74 do backend, 300 do app, funcionais 20/20 (92/92) no local.
- O SMTP do servidor já foi corrigido em 05/11 (Hostinger, porta 587).

## Próximos passos
- **Feito em 07/11:** deploy, APK 1.1.0 e a data de publicação no TCC (Seção 4.2 e página auxiliar). Falta ensaiar a demo com o APK novo no celular.
- **10 e 11/11:** ajustes do orientador.
- **12/11:**
  - remover a página auxiliar e gerar o PDF final, com o commit final do repositório.
- **13/11:** entrega. **19/11, 21h:** defesa (Banca 2, Mini 2 AMF 3).

## Pendências com o autor ou o orientador
- **Orientador (aguardando resposta em 08/11):** se há ajustes e se já pode entregar. Depois disso o autor envia à banca, antes de 13/11: PDF, APK e convite ao repositório.
- **E-mail do orientador** para o rodapé: o currículo saiu do Lattes, que não traz e-mail; o rodapé está sem ele.
- **Folha de aprovação:** data em branco, por decisão do autor (08/11). Grafia "Emílio" veio do pedido do orientador; o Lattes escreve "Emilio".
- **Chaves (decisão do autor em 08/11):** só a da Anthropic muda; SMTP, Firebase, JWT e senha da VM ficam como estão. A chave nova dura 30 dias (até cerca de 08/12) e está no ar desde 08/11, com backup do `.env` em `~/panela/backups/env.202611090054`. O resumo da IA pelo app ainda não foi testado com ela (ensaio da demo). Para trocar de novo: `secrets/novas-chaves.env` + `node deploy/vm/trocar-chave-ia.mjs`, com a VPN ligada.
- **Antes de convidar a banca (o autor envia o convite à mão):** tirar a página auxiliar do `main.tex`, gerar o PDF final e dar o push. Push até `ac4a0ab` feito em 08/11; histórico sem chaves, conferido. O autor autorizou os pushes, mas a pergunta 40 fica só local até ele validar.
- **Uso de IA:** o professor da disciplina de TCC pediu um parágrafo curto; está no fim da subseção 3.2 do Método (08/11, PDF na área de trabalho). O autor confirmou esse parágrafo e o rascunho da pergunta 40 em `apresentacao/PERGUNTAS.md`, e os dois foram publicados em 08/11. O orientador ainda tem o PDF sem esse parágrafo.
- **Chave do Firebase no APK:** restrição descartada em 08/11; é pública por natureza e o autor preferiu não mexer.
- O backup em `Desktop/backup-git-TCC/` tem nomes: não compartilhar, apagar depois da defesa.
