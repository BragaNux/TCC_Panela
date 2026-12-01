# Status: 2026-11-28 (TCC finalizado)

## Onde estamos
- **TCC concluído.** Defesa em 19/11/2026, aprovado com 9,6. A revisão pedida pela banca (21 itens, ver `TCC_Final/REVISAO_BANCA.md`) foi aplicada, revisada pelo autor e aprovada em 28/11. O azul está desligado (`\revbancafalse`) e o PDF final tem 59 páginas: `entregas/TCC_Panela_Brayan_Martins_de_Oliveira_versao_final.pdf`. Commit `854cd73`, com push feito.
- **Modelo AMF 2026 (30/11):** os três professores assinaram a versão final pelo gov.br em 30/11 (`entregas/..._versao_final_assinados.pdf`). Depois disso, o autor trouxe o "Modelo de TCC Artigo 2026" e pediu para aplicá-lo: capa, folha de rosto ("Artigo apresentado..."), folha de aprovação em coluna, resumo em espaçamento simples e seções secundárias em maiúsculas sem negrito. O conteúdo e as 59 páginas foram mantidos, por decisão dele. Commit `3e19710`. **Falta:** os três assinarem de novo o PDF `entregas/TCC_Panela_Brayan_Martins_de_Oliveira_modelo2026_para_assinar.pdf`.
- Em `entregas/` (fora do git) ficam: o PDF final; o PDF entregue à banca em 12/11 (registro do que foi avaliado); o APK 1.3.0; as telas de `telas-novas/`; as pendências da banca; e as respostas brutas do formulário em `dados-avaliacao/`, com texto livre dos participantes, que não deve ser publicado.
- **Números que não mudam (n = 10):** SUS 82,3 (A), mediana 87,5, IC 95% de 69,4 a 95,1; 6 de 8 tarefas pelo critério prévio e 3 de 8 pelo estrito; 3 de 10 erraram a T5; 91 de 91 verificações funcionais; 83.951 requisições sem erro; 219 de 219 valores da IA. CEP não submetido, registrado como limitação (nunca afirmar dispensa).
- O autor está de férias. Qualquer ajuste futuro no Panela é feito sob pedido.

## App e servidor
- **Servidor da AMF:** no ar em `https://api.panela.host:9443`, com a edição de despesas (deploy de 24/11). Imagem anterior: `panela-api-backup:antes-20261124`; banco em `~/panela/backups/panela_db_20261124_antes_deploy.sql.gz`.
- **App 1.3.0** (CRUD completo de despesas): APK em `entregas/apk/panela-1.3.0.apk`. O APK no Drive, do QR code da defesa, ainda é o 1.2.0.
- **Testes:** 93 da API e 345 do app, passando em 24/11.

## Máquina do autor (limpeza de 28/11)
- **Docker Desktop, WSL, Android Studio, Android SDK, emulador e Gradle foram removidos**, e a virtualização do Windows foi desligada. Para gerar APK, usar o emulador ou subir `docker-compose.dev.yml`, é preciso reinstalar (ver `panela_flutter/SETUP.md`). O Flutter continua instalado.
- Os restos de compilação do Flutter (`build/` e `.dart_tool/`) foram apagados e são recriados no próximo build.
- A pasta `apresentacao/` (slides, treinador e kit da defesa) e o subagente `tcc-apresentacao` saíram do repositório em 28/11; estão no histórico do git. O kit da defesa também foi apagado de `entregas/`.

## Pendências (nenhuma urgente)
- Renovar a chave da Anthropic por volta de 08/12 (`panela-app/deploy/vm/trocar-chave-ia.mjs`); depois disso, o resumo da IA para de funcionar.
- O domínio na Hostinger vence em 30/11 (o autor renova).
- Conferir se as fotos de perfil são servidas sem token (apontado na revisão de segurança, não verificado).
- O APK no Drive segue aberto para qualquer pessoa com o link; atualizar para o 1.3.0 ou fechar, se o autor pedir.
- `panela-app/secrets/senhas-contas-teste.txt` ficou sem uso (as contas de teste foram apagadas em 20/11).

## Decisões do autor que continuam valendo
- Só a chave da Anthropic foi trocada (08/11). Não insistir em trocar as outras.
- Push e mudanças no servidor sempre com o OK do autor.
