# Status: 2026-10-14 (IA em folha, "reserva", decisões do TCC aplicadas)

## Onde parei
Tudo do dia está commitado; **`main` está 4 commits à frente de
`origin/main`** (checkpoint, prints novos, IA em folha + "reserva", TCC).
Push só quando o autor pedir.
1. **Login** (boas-vindas com o cupom cortado em 3 + folha) e **push FCM**
   prontos e pushados. Detalhes em `panela_flutter/PROGRESS.md`.
2. **Resumo da IA e sugestões do planejamento abrem numa folha própria**
   (`core/widgets/ai_sheet.dart`), validado no emulador.
3. **"Envelope" virou "reserva"** em todos os textos do app.
4. **Prints novos** em `imagens/telas/claro|escuro/` (20 + 18, com
   `LEIA-ME.md`); os antigos em `imagens/telas/legado_2026-10-13/`.
5. **TCC** (agente `tcc-latex`): LGPD art. 33, Nielsen e Landauer (1993) +
   Sauro e Lewis pro n≥5, Codd (1970), NBR 6023/10520 no Método, Resultados
   com push, cupom, acesso novo e "reservas". 29 páginas, compila limpo.
   O agente também ajustou a linha "Planejamento prévio" da tabela de
   status do MVP.
6. `git stash` do selo recusado descartado.

230 testes, `flutter analyze` limpo.

## Bloqueios
Nenhum técnico. API local no banco **`panela_teste`** (cenário do teste,
`node scripts/teste-usabilidade.mjs reset` volta ao saldo −120). Chaves em
`panela-app/.env` e `panela-app/secrets/` (fora do git).

## Pendências com o autor
- TCC: data de "Acesso em" da LGPD na referência; citar o manual da AMF só
  com os dados reais de publicação.
- Pierre (CloudWalk, finanças pessoais com IA): o autor gostou; ideias
  levantadas na conversa, falta escolher quais entram.
- Alerta de orçamento por reserva (push quando passar de X%), opcional.

## Próximo passo sugerido
1. **Servidor + APK** (decisão/investimento do autor). Domínio Hostinger
   vence 30/11; entrega 20/11; apresentações a partir de 25/11.
2. **Teste de usabilidade** com ~5 colegas da faculdade (depois do 1).
3. TCC: Resultados e Considerações Finais depois do teste.
4. Antes da entrega: rotacionar chaves (Anthropic, Firebase, JWT_SECRET).
