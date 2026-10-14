# Status: 2026-10-14 (ideias do Pierre no ar)

## Onde parei
Tudo do dia está commitado. Pushado até `665ecb1`; depois disso, 3 commits
locais (ideias do Pierre + este checkpoint). Push só quando o autor pedir.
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
7. **Ideias do Pierre** (escolhidas pelo autor): alerta de reserva/orçamento
   (80% e 100%) por push, categoria e reserva escolhidas pela descrição
   (IA quando as palavras-chave não reconhecem) e resumo de fechamento por
   pessoa. Validado no emulador, menos a IA de categoria (ver Bloqueios).

242 testes, `flutter analyze` limpo.

## Bloqueios
**Chave da Anthropic recusada (401 Unauthorized)**: toda a IA está fora
(resumo, sugestões, cupom e a categoria nova). Renovar a linha
`ANTHROPIC_API_KEY` em `panela-app/.env` e subir a API de novo; aí validar
a categoria por IA na Nova despesa ("Posto Shell").

API local no banco **`panela_teste`** (cenário do teste,
`node scripts/teste-usabilidade.mjs reset` volta ao saldo −120). Chaves em
`panela-app/.env` e `panela-app/secrets/` (fora do git).

## Pendências com o autor
- TCC: data de "Acesso em" da LGPD na referência; citar o manual da AMF só
  com os dados reais de publicação.
- Pierre: ideia 1 (perguntar à IA sobre a panela) não foi escolhida.

## Próximo passo sugerido
1. **Servidor + APK** (decisão/investimento do autor). Domínio Hostinger
   vence 30/11; entrega 20/11; apresentações a partir de 25/11.
2. **Teste de usabilidade** com ~5 colegas da faculdade (depois do 1).
3. TCC: Resultados e Considerações Finais depois do teste.
4. Antes da entrega: rotacionar chaves (Anthropic, Firebase, JWT_SECRET).
