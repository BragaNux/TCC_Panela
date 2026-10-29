# Status: 2026-10-29 (servidor no ar + revisão do autor)

## Onde parei
Tudo commitado e pushado na `main` (até `5d39d7e`, em 17/10). Commits
da noite:
- `5152d4f` testes funcionais da API (`avaliacao/testes-funcionais/`) +
  correção do centavo perdido na divisão igual
- `d1cfc41` testes unitários do backend (`panela_backend_tests/`, rodar com
  `panela-app/scripts/testes-backend.sh`; 35 passando)
- `aa09763` kit do teste de usabilidade (`avaliacao/teste-usabilidade/`:
  roteiro, TCLE, tarefas, SUS oficial, planilha e apuração)
- `5e427f4` TCC (agente): Figuras 3 a 5 em TikZ (arquitetura, ER, fluxo),
  tabela dos testes funcionais, texto dos testes unitários. Tudo em azul.
  Figuras conferidas contra os models: batem.
- `c7c170e` resumo da IA com panela quite (antes saía "não recebi valores"
  no PDF) e valores no prompt como "R$ 150,00"
- `287ca54` prints 17 a 24b no claro + 06/06b/10/10b/11 refeitos
  (`imagens/telas/LEIA-ME.md`); escuro continua o de 14/10
- `16e8722` `apresentacao/DEMO.md` (demo ao vivo com print reserva por
  passo) + slide 9 do ROTEIRO com os prints novos
- `ddf5832` PROGRESS.md

Detalhes técnicos de tudo isso em `panela_flutter/PROGRESS.md` (última
seção). Cenário do teste resetado (saldo −120), modo demo do emulador
desligado.

## Precisa do autor
1. (feito 17/10) Branch `fix/permissoes-panela` integrada com OK do autor
   (merge `41cbdb0`): testes funcionais 20/20 e unitários 35/35 na `main`.
   Parte B indo pro TCC em azul pelo agente `tcc-latex`.
2. (feito: push em 17/10)
3. Ler o azul do TCC (32 páginas). Pendências antigas: "Acesso em" da LGPD;
   manual da AMF só com dados reais de publicação.

## Bloqueios
Nenhum técnico. API local no banco **`panela_teste`**
(`node scripts/teste-usabilidade.mjs reset` volta ao saldo −120). Chaves em
`panela-app/.env` e `panela-app/secrets/` (fora do git).

## Servidor (VM da AMF), no ar desde 29/10
`https://api.panela.host:9443` (AMF redireciona 177.86.167.221:9443 para a
443 da VM; Caddy + certificado Let's Encrypt por DNS, vence 27/01/2027).
Postgres + API em `~/panela` na VM (IP interno 192.168.49.54, SSH pela VPN
da AMF com a chave do PC). Testes funcionais contra a VM: 20/20. APK final
em `Desktop/panela-apk/panela.apk`, testado no emulador (login + push
registrado). Conta de teste no servidor: `vm@panela.test` / `teste123`.
Guia: `panela-app/deploy/vm/README.md`. Trocar a senha da VM (passou pelo
chat).

## Revisão do autor (29/10), feita e commitada (7 commits sem push)
Botões destrutivos em vermelho; planejamento e nova panela em 3 etapas;
notificações abrindo o lugar certo e com texto completo; Termos e Política
de Privacidade com aceite obrigatório no cadastro (migration nova). Detalhes
em `panela_flutter/PROGRESS.md` (última seção). App 262 testes, backend 39,
funcionais 20/20. Kit do teste: T2/T3 atualizadas (data na fala da T3).

## Últimos ajustes (29/10, no servidor e no APK do Desktop)
Recorte da foto de perfil e foto no topo do Saldo (toque leva ao Perfil);
"Sair da conta" no fim do Perfil; maiúsculas nos rótulos soltos; relatório
PDF com logo, "Panela" e tabelas mais legíveis. App 265 testes, backend 44.

## Precisa do autor (29/10)
- (feito) E-mail da LGPD: devbrayancomercial@gmail.com nos Termos.
- (feito) Servidor da AMF atualizado (migration dos Termos aplicada) e APK
  novo em `Desktop/panela-apk/panela.apk` (https://api.panela.host:9443).
- **Login com Google**: implementado e commitado (`32f39e9`; SHA-1 já
  cadastrada pelo autor). Testado: unidade (backend 44, app 265) e no emulador
  até a escolha de conta (emulador sem conta Google). No servidor desde 29/10
  e APK novo no Desktop; falta o autor testar no celular.
- Push dos commits.
- TCC: Método/Resultados citam o planejamento e as tarefas antigas.

## Próximo passo sugerido
1. Montar o cenário do teste de usabilidade no servidor (o script hoje só
   roda no Docker local) e testar o APK num celular real (push).
2. Prazos: **entrega 13/11**; apresentações na semana de 20/11 (sorteio);
   domínio Hostinger vence 30/11.
3. **Teste de usabilidade** com ~5 colegas usando o kit pronto.
4. TCC: Resultados do teste e Considerações Finais (roteiro na página
   auxiliar do `main.tex`).
5. Antes da entrega: rotacionar chaves (Anthropic, Firebase, JWT_SECRET) e
   trocar `\revisaotrue` por `\revisaofalse`.

## Lembretes fixos
- TCC de uma colega em `tcc_amigos/`: fora do git, nunca commitar.
- Azul de revisão no TCC: tudo que mudou desde `f02a98c` sai em azul;
  removidos listados na página auxiliar.
