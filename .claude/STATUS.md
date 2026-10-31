# Status: 2026-10-31 (revisão do autor de 31/10 feita)

## Onde parei
Os 18 pedidos do WhatsApp de 31/10 estão feitos e commitados em 8 commits
(`16fc337` a `d3705e0`). Ainda **sem push**: 14 commits à frente de
`origin/main`. Testes: app 277, backend 72. Endpoints novos conferidos na
API local; telas novas vistas no emulador. Detalhes em
`panela_flutter/PROGRESS.md` (última seção).

## Precisa do autor
1. **OK para subir no servidor** (VM da AMF). Há 2 migrations novas,
   `AddPlanoDataFim` e `AddGroupFoto`, que rodam sozinhas no start da API.
   Depois do deploy, gerar o APK novo em `Desktop/panela-apk/panela.apk`.
2. **OK para o push** dos 14 commits.
3. Conferir a correção de segurança no aceite de amizade: só o
   destinatário aceita ou recusa, e o remetente recebe push.
   Vale citar no TCC?
4. Pendências antigas: ler o azul do TCC; "Acesso em" da LGPD.

## Bloqueios
Nenhum. API local no banco `panela_teste`
(`node scripts/teste-usabilidade.mjs reset` volta ao saldo -120). Chaves em
`panela-app/.env` e `panela-app/secrets/` (fora do git).

## Servidor (VM da AMF)
`https://api.panela.host:9443`, com tudo até 29/10 (sem os pedidos de
31/10). Deploy: `git archive` de `panela_backend` por SSH e depois
`docker compose up -d --build api` (guia em `panela-app/deploy/vm/README.md`).
Contas do teste de usabilidade: `p1..p6@panela.test` / `teste123`.
Certificado vence em 27/01/2027. Trocar a senha da VM (passou pelo chat).

## Próximo passo sugerido
1. Deploy e APK novo (com o OK), testar no celular.
2. Teste de usabilidade com os colegas (kit em `avaliacao/teste-usabilidade/`).
3. TCC em azul: planejamento em etapas, data de término, guardas da IA,
   busca de pessoas e foto da panela; depois Resultados do teste e
   Considerações Finais.
4. Prazos: **entrega 13/11**; apresentações na semana de 20/11 (sorteio);
   domínio vence 30/11.
5. Antes da entrega: rotacionar chaves (Anthropic, Firebase, JWT_SECRET) e
   trocar `\revisaotrue` por `\revisaofalse`.

## Lembretes fixos
- TCC de uma colega em `tcc_amigos/`: fora do git, nunca commitar.
- Azul de revisão no TCC: tudo que mudou desde `f02a98c` sai em azul.
