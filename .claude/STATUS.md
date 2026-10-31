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
- Forms criado pelo  (link de
  resposta em ). Convites enviados por WhatsApp para P2 a P9.
- Planilha de controle no Drive do autor: "Panela - teste de usabilidade (logins)"
  (nomes ficam só lá; no repo e no TCC só códigos).
- Contas p1 a p9 no servidor (p1 já usada). O Forms lista P2 a P8; o autor
  precisa acrescentar P9 na pergunta "Seu código".
- Quando chegarem respostas:
  1. baixar o CSV do Forms;
  2. com a VPN ligada, rodar P2: T1 não, T2 não, T3 não, T4 não, T8 não
P3: T1 não, T2 não, T3 não, T4 não, T8 não
P4: T1 não, T2 não, T3 não, T4 não, T8 não
P5: T1 não, T2 não, T3 não, T4 não, T8 não
P6: T1 não, T2 não, T3 não, T4 não, T8 não
P7: T1 não, T2 não, T3 não, T4 não, T8 não
P8: T1 não, T2 não, T3 não, T4 não, T8 não

Detalhes em C:UsersrayaDesktopTCC_Panelaavaliacao	este-usabilidadeemotoconferencia.md;
  3. passar as linhas para  (sozinho = S, com ajuda = A, não consegui = N), acrescentando linhas P6 a P9;
  4. rodar ;
  5. atualizar o TCC: Método (sessões remotas, sem moderador, tempo estimado pelo servidor) e as Tabelas 7 e 8.
- Leituras do banco de produção pelo Claude foram bloqueadas pelo auto mode:
  quem roda o conferir.mjs é o autor (ou ele libera a permissão).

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
- Contas do teste: `p1..p6@panela.test` / `teste123`.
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
