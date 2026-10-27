# Status: 2026-10-17 (noite de testes, prints e TCC)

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

## VM da AMF (27/10)
No ar: Postgres + API em `~/panela` na VM (IP interno 192.168.49.54, entra
pela VPN da AMF; chave SSH do PC já autorizada). Testes funcionais contra a
VM: 20/20 (`avaliacao/testes-funcionais/relatorio-vm-amf.md`); banco zerado
depois. Como atualizar: `panela-app/deploy/vm/README.md`. Falta: acesso
público (pergunta enviada à TI da AMF: liberar 443 ou autorizar túnel).
Trocar a senha da VM (passou pelo chat).

## Próximo passo sugerido
1. Resposta da AMF sobre acesso externo; aí HTTPS (túnel ou Caddy).
2. **APK** apontando pra VM (ou plano B: API no notebook, se a VM atrasar
   além de ~25/10). Domínio Hostinger vence 30/11; **entrega 13/11**
   (antecipada); apresentações na semana de 20/11 (sorteio).
3. **Teste de usabilidade** com ~5 colegas usando o kit pronto.
4. TCC: Resultados do teste e Considerações Finais (roteiro na página
   auxiliar do `main.tex`).
5. Antes da entrega: rotacionar chaves (Anthropic, Firebase, JWT_SECRET) e
   trocar `\revisaotrue` por `\revisaofalse`.

## Lembretes fixos
- TCC de uma colega em `tcc_amigos/`: fora do git, nunca commitar.
- Azul de revisão no TCC: tudo que mudou desde `f02a98c` sai em azul;
  removidos listados na página auxiliar.
