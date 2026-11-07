# Status: 2026-11-07 (coleta fechada com n = 10, revisão geral feita)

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

## Código pronto e no GitHub, mas NÃO no servidor
- resumo da IA com 6 por lado (`5abf1c2`);
- e-mail em pt-BR/UTF-8 (`896ef03`);
- consentimento da IA no backend (`d1cd39a`): `ConsentimentoIaEm`, migration `AddConsentimentoIa`, 428 sem aceite; busca por e-mail com 20/min;
- folha "Antes de usar a IA", Perfil > Uso de IA e Termos versão 2026-11-05 (`fda9c0d`);
- saldo no cabeçalho, "Seu acerto", rascunho do planejamento, aviso de data, tutorial e "Primeiros passos";
- **guia do primeiro evento (07/11)**: destaque por cima das telas de verdade, da criação da panela ao acerto (27 passos), oferecido na boas-vindas e em Perfil > Como usar o Panela; visão geral com 8 passos; "Abrir e planejar agora" agora recarrega a panela ao voltar. Percorrido inteiro no emulador. O TCC (Resultados e trabalhos futuros) diz só "um tutorial na primeira entrada": continua verdadeiro, mas dá para detalhar se o autor quiser.
- Testes: 74 do backend, 300 do app, funcionais 20/20 (92/92) no local.
- O SMTP do servidor já foi corrigido em 05/11 (Hostinger, porta 587).

## Próximos passos
- **Deploy** (precisa do OK e da VPN do autor). Com a coleta fechada, pode ser antes de 09/11.
  - backup do banco antes; a migration nova roda sozinha;
  - **APK novo no mesmo dia**, porque o APK de 31/10 não tem a folha de consentimento e vai receber 428 na IA;
  - depois, confirmar a data de publicação no TCC (página auxiliar) e ensaiar a demo.
- **10 e 11/11:** ajustes do orientador.
- **12/11:**
  - rotacionar chaves: Anthropic, Firebase, JWT, senha da VM e senha do SMTP;
  - remover a página auxiliar e gerar o PDF final, com o commit final do repositório.
- **13/11:** entrega. **19/11, 21h:** defesa (Banca 2, Mini 2 AMF 3).

## Pendências com o autor ou o orientador
- **Notas de rodapé da abertura** (o modelo da AMF exige): currículo curto e e-mail do autor e do orientador (`\curriculoautor`, `\curriculoorientador` vazios).
- **Data de acesso do Splitwise e do Tricount** (hoje 15 mar. 2026): confirmar com o autor.
- **Folha de aprovação:** preenchida com 19/11/2026 ou em branco? Pergunta feita ao orientador.
- **Repositório:** usuário do orientador no GitHub para dar acesso.
- **Opcional:** restringir no Google Cloud a chave do Firebase ao app Android; tirar `bangorKortumMiller2008` do .bib (sem uso).
- O backup em `Desktop/backup-git-TCC/` tem nomes: não compartilhar, apagar depois da defesa.
