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
- P10 (02/11, madrugada): fez acompanhado pelo autor em chamada, sem ajuda.
  Na T2 nomeou a panela "Teste 01" de propósito, para não digitar o nome
  todo (não foi por não entender). Anotar assim ao lançar, sem contar
  como dificuldade.
- Quando chegarem respostas:
  1. baixar o CSV do Forms;
  2. com a VPN ligada, rodar `node avaliacao/teste-usabilidade/remoto/conferir.mjs 2 3 4 5 6 7 8 9`;
  3. passar as linhas para `registro-sessoes.csv` (sozinho = S, com ajuda = A,
     não consegui = N), acrescentando linhas P6 a P9;
  4. rodar `apurar.mjs`;
  5. atualizar o TCC: Método (sessões remotas, sem moderador, tempo estimado
     pelo servidor) e as Tabelas 7 e 8.
- Em 02/11: P3, P4 e P9 feitos e lançados no registro (commit `48bf897`),
  junto com a P1, n = 4. Faltam P2, P5, P6, P7 e P8.
  - P9 marcou "P6" no Forms (sem opção P9): a resposta de 31/10 19:42 com
    código P6 é dele.
  - P9: T5 respondida errada, contada como N pelo critério (com 4
    participantes isso deixa a T5 em 75%, abaixo de 80%). O SUS dele (40)
    destoa do resto e foi mantido como respondido, com nota.
  - P3 e P9 não usaram o nome de panela pedido na T2; P9 pôs 2011 na data
    da T3 (o app aceita data no passado sem aviso).
- O conferir.mjs roda pelo Claude com a VPN ligada.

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
