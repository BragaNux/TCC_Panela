# Status: 2026-11-05 (revisão do orientador aplicada, n = 10)

## Onde estamos
- **Monografia, 65 páginas** (`TCC_Final/main.tex`, commit `c30e655`). A revisão do orientador de 05/11 (93 comentários na versão de 46 p.) foi aplicada, e o teste de usabilidade está com n = 10. A cópia para enviar está em `Desktop/TCC_Panela_Brayan_Martins_de_Oliveira.pdf`. Está sem azul (`\revisaofalse`), e as edições estão em `\novo`. A página auxiliar (dentro de `\iffalse`, não sai no PDF) tem a entrada "Atualização de 05 nov. 2026" com tudo o que mudou e as pendências.
- **Números (n = 10):**
  - SUS: média 82,3 (A), mediana 87,5, DP 18,0, IC 95% de 69,4 a 95,1;
  - tarefas: 6 de 8 pelo critério pré-registrado e 3 de 8 pelo estrito (análise de sensibilidade);
  - autorrelatos contraditos pelo servidor: 8.

  Se entrar alguém até 08/11, refazer as macros, tabelas, perfil, resumo e abstract (roteiro na página auxiliar).
- **Art. 33 da LGPD (decisão do autor, 05/11):**
  - login, e-mail, push e busca de local pelo inciso IX com o art. 7º, V;
  - IA pelo consentimento destacado do inciso VIII, implementado no app;
  - redação conferida no Planalto.
- **Mensagem para o orientador** com as perguntas pendentes já redigida. O autor ia mandar com o PDF.

## Feito em 05/11
- **Histórico do git reescrito** com o OK do autor (push forçado):
  - saíram os 213 "Co-Authored-By: Claude" e os nomes de participantes do STATUS antigo;
  - datas e autoria foram mantidas;
  - backup e mapa de hashes em `Desktop/backup-git-TCC/`. O backup ainda tem nomes: não compartilhar.
  - **Commits sem coautoria daqui em diante.**
- **Exatidão do resumo por IA** (`scripts/teste-exatidao-ia.mjs`, `avaliacao/ia-exatidao/`):
  - 30 cenários deram 108/108 valores certos, mas 2 resumos omitiam uma pessoa (o prompt só levava as 3 maiores de cada lado);
  - subiu para 6 por lado: 30/30 e 111/111.
- **E-mail em produção:**
  - a VM nunca repassou `SMTP_*`, então o "Esqueci a senha" não mandava nada;
  - corrigido no servidor em 05/11 com a caixa `smtp@panela.host` (Hostinger, porta 587). Backup `*.bak_20261105_0533` em `~/panela`;
  - teste real chegou na caixa de entrada do Gmail;
  - senha em `panela-app/secrets/smtp.env` e no `.env` da VM.
- **Senhas das contas de teste trocadas** (via API) para os 10 que terminaram. Estão em `panela-app/secrets/senhas-contas-teste.txt`. P7, P8, P11, P12 e P14 seguem com teste123 até 08/11.
- **Fotos do TCC:**
  - planejamento com as despesas ligadas às reservas;
  - resumo e despesas refeitas;
  - `panela-resumo-versao-teste.jpg` (build de 31/10 com "SUA PARTE");
  - `consentimento-ia.jpg`.
- **Código pronto e no GitHub, mas NÃO no servidor:**
  - resumo da IA com 6 por lado (`5abf1c2`);
  - e-mail em pt-BR/UTF-8 (`896ef03`);
  - consentimento da IA no backend (`d1cd39a`): `ConsentimentoIaEm`, migration `AddConsentimentoIa`, 428 sem aceite;
  - busca por e-mail com 20/min (`d1cd39a`);
  - folha "Antes de usar a IA", Perfil > Uso de IA e Termos versão 2026-11-05 (`fda9c0d`);
  - mais o que já esperava o deploy: saldo no cabeçalho, "Seu acerto", rascunho do planejamento, aviso de data, tutorial e "Primeiros passos".
  - Testes: 74 do backend, 300 do app e funcionais 20/20 (92/92) no local.

## Próximos passos
- **Até 08/11:** se mais alguém testar, lançar no registro. Ao fechar a coleta, trocar as senhas de P7, P8, P11, P12 e P14 (`scratchpad/trocar-senhas.mjs` ou refazer: login com teste123 e `PUT /api/auth/password`).
- **09/11** (precisa do OK e da VPN do autor):
  - deploy do backend; a migration nova roda sozinha;
  - **APK novo no mesmo dia**, porque o APK de 31/10 não tem a folha de consentimento e vai receber 428 na IA;
  - números finais no TCC; slides (`apresentacao/`) com a nova numeração e os números;
  - confirmar no TCC a data de publicação (página auxiliar).
- **10 e 11/11:** ajustes do orientador.
- **12/11:**
  - rotacionar chaves: Anthropic, Firebase, JWT, senha da VM e senha do SMTP;
  - remover a página auxiliar e gerar o PDF final.
- **13/11:** entrega. **19/11, 21h:** defesa (Banca 2, Mini 2 AMF 3).

## Pendências com o autor ou o orientador
- **CEP:** a frase com a CNS 510/2016 está comentada no .tex, aguardando o orientador.
- **Repositório:** adicionar o orientador como colaborador (usuário dele no GitHub). Commit final na entrega.
- **Folha de aprovação:** títulos (Me./Dr.) de Visentini e Weber, e se vai preenchida ou em branco.
- **Splitwise e Tricount** no quadro comparativo: o autor chegou a usar? Hoje está "não identificado".
- **Contas de teste:** quando apagar (proposta: depois da defesa). O TCC precisa dizer.
- **Opcional:** restringir no Google Cloud a chave do Firebase (`google-services.json`) ao app Android.
