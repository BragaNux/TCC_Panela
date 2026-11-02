# Status: 2026-10-31 (noite: servidor atualizado, push feito, 1a sessão do teste)

## Onde parei
- Todos os pedidos do autor de 31/10 estão feitos, no servidor da AMF e com push
  (até `197cc4c`). App 279 testes, backend 72, funcionais 20/20 contra a VM.
  APK final em `Desktop/panela-apk/panela.apk`.
- Últimos ajustes de 31/10:
  - datas de início e término lado a lado; término no mesmo dia com hora
    (ex.: 19h às 23h);
  - avisos no topo da tela;
  - toque em qualquer parte do campo reabre a edição;
  - foto do "Você" na Nova panela.
- **Teste de usabilidade: 1a sessão feita (P1, 31/10).**
  - 8/8 tarefas sem ajuda, SUS 85,0.
  - Registro em `avaliacao/teste-usabilidade/registro-sessoes.csv` (anônimo,
    sem nome) e apuração em `resultados.md`.
  - O autor usa "N" na folha para "não precisou de ajuda": conferir o código
    a cada sessão (no kit, N = não concluiu).
- TCC: agente `tcc-latex` incluindo em azul as mudanças de 31/10 e os
  resultados parciais (n = 1).

## Teste remoto (a partir da P2), em andamento desde 31/10
- Forms criado pelo `avaliacao/teste-usabilidade/remoto/criar-forms.gs` (link de
  resposta em `MENSAGEM.md`). Convites enviados por WhatsApp para P2 a P9.
- Planilha de controle no Drive do autor: "Panela - teste de usabilidade (logins)"
  (nomes ficam só lá; no repo e no TCC só códigos).
- Contas p1 a p15 no servidor (p1 já usada); o Forms lista P2 a P15
  (autor acrescentou em 02/11). P10 = [nome omitido]; P11 a P15 livres.
- P10 (02/11, madrugada) lançado: em chamada com o autor, sem ajuda. T2 com
  nome curto de propósito (não conta). T3 = N: preencheu e saiu sem salvar
  (nada no banco). T5 = N: respondeu 150 (o que a Bruna recebe).
- Com P10, n = 5: SUS médio 78,5 (mediana 87,5); 7 de 8 tarefas no
  critério, T5 em 60% (P9 e P10 erraram). Depois dos testes, olhar a tela
  de saldo (a pessoa não acha o quanto ela deve) e o rascunho do
  planejamento (se perde ao sair).
- O conferir.mjs roda pelo Claude com a VPN ligada.
- Melhoria já no código (commit `09935fa`), **sem deploy e sem APK** até os
  testes acabarem: rascunho do planejamento guardado no aparelho e aviso
  "Planejamento não salvo" (achado da P10). E a da T5: cabeçalho da panela
  com o saldo final ("VOCÊ DEVE") no lugar de "SUA PARTE" e cartão "Seu
  acerto" no topo do Resumo. Prints do TCC com "SUA PARTE" ficam
  desatualizados quando publicar.

## Precisa do autor
1. Próximas sessões do teste (P2 em diante): passar os dados como na P1 e
   rodar `node avaliacao/teste-usabilidade/apurar.mjs`.
2. Ler o azul do TCC.
3. Pendências antigas: "Acesso em" da LGPD.

## Bloqueios
Nenhum. Depois de reiniciar o PC: abrir o Docker Desktop e
`DATABASE_URL=postgresql://postgres:postgres@postgres:5432/panela_teste docker compose -f docker-compose.dev.yml up -d`
em `panela-app/`. Servidor só pela VPN da AMF.

## Servidor (VM da AMF)
- Endereço: `https://api.panela.host:9443`, com tudo até 31/10.
- Backups do banco em `~/backups/` na VM (um antes de cada deploy de 31/10).
- Deploy: guia em `panela-app/deploy/vm/README.md`.
- Contas do teste: `p1..p15@panela.test` / `teste123` (p10 a p15 criadas em 02/11).
- Certificado vence em 27/01/2027. Trocar a senha da VM (passou pelo chat).

## Próximo passo sugerido
1. Teste de usabilidade com os outros participantes.
2. TCC: Resultados finais do teste e Considerações Finais.
3. Prazos: **entrega 13/11**; apresentações na semana de 20/11 (sorteio);
   domínio vence 30/11.
4. Antes da entrega:
   - rotacionar as chaves (Anthropic, Firebase, JWT_SECRET);
   - trocar `\revisaotrue` por `\revisaofalse`;
   - remover a página auxiliar do `main.tex`.

## Lembretes fixos
- TCC de uma colega em `tcc_amigos/`: fora do git, nunca commitar.
- Azul de revisão no TCC: tudo que mudou desde `f02a98c` sai em azul.
