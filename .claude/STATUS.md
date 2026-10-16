# Status: 2026-10-14 (ideias do Pierre no ar)

## Onde parei
Tudo do dia está commitado. Pushado até `665ecb1`; depois disso, commits
locais (ideias do Pierre + checkpoints). Push só quando o autor pedir.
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
7. **Revisão do autor** (data por partes com calendário, R$ nos valores,
   reservas em largura total, despesa só sua, bug do "+R$ 165,50")
   corrigida e validada no emulador. Busca de local pelo OpenStreetMap
   (Photon, via `GET /api/places/search`) no Evento; "fora do acerto" no
   lugar de "R$ 0,00".
8. **Ideias do Pierre** (escolhidas pelo autor): alerta de reserva/orçamento
   (80% e 100%) por push, categoria e reserva escolhidas pela descrição
   (IA quando as palavras-chave não reconhecem) e resumo de fechamento por
   pessoa. Tudo validado no emulador.

251 testes, `flutter analyze` limpo.

**16/10:** encerrar a panela (só o criador) + relatório PDF reformulado com
ver/compartilhar no app; relatórios só para membros; encerrar não apaga
dívida (saldo do Início e acerto Pix continuam). 255 testes.

## Bloqueios
Nenhum técnico. Chave da Anthropic renovada em 2026-10-14 (a antiga dava 401).

API local no banco **`panela_teste`** (cenário do teste,
`node scripts/teste-usabilidade.mjs reset` volta ao saldo −120). Chaves em
`panela-app/.env` e `panela-app/secrets/` (fora do git).

## Pendências com o autor
- TCC: data de "Acesso em" da LGPD na referência; citar o manual da AMF só
  com os dados reais de publicação.
- TCC: citar o Photon/OpenStreetMap (busca de local) na parte de LGPD,
  junto de Anthropic e Firebase (o texto digitado no "Local" sai pra eles).
- Pierre: ideia 1 (perguntar à IA sobre a panela) não foi escolhida.

## Próximo passo sugerido
1. **Servidor + APK** (decisão/investimento do autor). Domínio Hostinger
   vence 30/11; entrega 20/11; apresentações a partir de 25/11.
2. **Teste de usabilidade** com ~5 colegas da faculdade (depois do 1).
3. TCC: Resultados e Considerações Finais depois do teste.
4. Antes da entrega: rotacionar chaves (Anthropic, Firebase, JWT_SECRET).

## TCC e apresentação (15/10)
31 páginas, compila limpo. LGPD com Photon, Resumo/Abstract com o que está
pronto, migração para Flutter como concluída, figura do percurso
metodológico (Figura 2) e tabela de situação do MVP atualizadas. Única seção
vazia: **Considerações Finais** (roteiro na página auxiliar: por objetivo, 3
contribuições, limitações; escrever só depois do teste).
Apresentação: `apresentacao/ROTEIRO.md` revisado (12 slides, 9:40, títulos
que concluem, prints reais; slide do teste como placeholder).
TCC de uma colega em `tcc_amigos/`, só referência: fora do git
(`.git/info/exclude`), nunca commitar.
**Azul de revisão:** tudo que mudou no TCC desde `f02a98c` sai em azul
(`\novo{}`/`novobloco`, referências novas com `keywords={novo}`); removidos
listados na página auxiliar. Antes de gerar o PDF da entrega, trocar
`\revisaotrue` por `\revisaofalse` no preâmbulo.
