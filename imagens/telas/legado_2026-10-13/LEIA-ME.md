# Capturas de tela do Panela (versão final para o TCC)

- **Dispositivo:** Google Pixel 10 Pro **emulado** (Android 17 / API 37), tela 1280 × 2856 px.
- **Data das capturas:** 13/10/2026, com o app recompilado depois dos commits `4d235b6` (cabeçalhos e contraste do tema escuro) e `063eaa3` (sugestões de IA respeitando o orçamento).
- **Arquivos:** PNG gerados direto pelo `adb exec-out screencap`, no tamanho exato da tela, sem recorte nem edição.
- **Barra de status:** feita no "modo demo" do Android (relógio fixo 9:41, bateria cheia, sem notificações).
- **Dados:** são **fictícios, só para demonstração**. Foram gerados pelo `panela-app/scripts/teste-usabilidade.mjs reset` e completados depois (despesa "Decoração" de R$ 90, panela "Viagem de fim de semana" com planejamento e chave Pix do Alex). Nenhuma pessoa real aparece. Os textos de IA foram gerados na hora pela API da Anthropic, então mudam a cada geração e diferem entre o claro e o escuro.
- **Pastas:** `claro/` (tema claro) e `escuro/` (tema escuro), com os mesmos nomes de arquivo. O `15_icone_gaveta` existe só no claro.

## O que cada arquivo mostra (serve de base para a legenda)

| Arquivo | Conteúdo |
|---|---|
| `01_splash` | Tela de abertura nativa com o ícone do Panela (segue o tema do sistema). |
| `02_login` | Tela de acesso, com as abas "Entrar"/"Criar conta" e os campos de e-mail e senha vazios. |
| `03_inicio` | Início (Saldo): saldo geral do usuário (−R$ 60,00), a pendência "Pagar Bruna Lima" com o botão de copiar o código Pix e as panelas abertas. |
| `04_panelas` | Lista de panelas do usuário com o total e o status de cada uma. |
| `05_nova_panela` | Criação de panela preenchida: nome, descrição e amigos marcados, com divisão igual entre 4. |
| `06_panela_resumo` | Detalhe da panela "Aniversário da Bruna", aba Resumo: total, parte do usuário, quem pagou o quê e o acerto sugerido (mínimo de transferências). |
| `06b_panela_resumo_ia` | Mesma aba rolada até o card "Entender as contas com IA", com o resumo gerado pela IA. |
| `07_panela_despesas` | Aba Despesas: as despesas do dia, com o pagador e o impacto de cada uma no saldo do usuário. |
| `08_detalhe_despesa` | Detalhe de uma despesa em bottom sheet: valor, quem pagou, data, entre quantos foi dividida e a opção de excluir. |
| `09_panela_pessoas` | Aba Pessoas: o saldo de cada membro na panela e a situação da chave Pix. |
| `09b_pessoas_convites_pendentes` | Aba Pessoas da "Viagem de fim de semana": o organizador e os convites ainda pendentes. |
| `10_planejamento` | Planejamento da viagem: data, local (Gramado), orçamento de R$ 600,00 e envelopes por categoria (Combustível R$ 200, Hospedagem R$ 300; R$ 100 ainda sem envelope). |
| `10b_sugestoes_ia` | Itens sugeridos pela IA para cobrir os R$ 100,00 que faltam no orçamento, que o usuário revisa antes de adicionar. |
| `11_nova_despesa` | Registro de despesa preenchido: R$ 120,00, descrição, categoria Comida e divisão igual (R$ 40,00 para cada um). |
| `12_amigos` | Amigos: quem tem conta aberta com o usuário (com o botão do Pix) e quem está em dia. |
| `13_novidades` | Novidades (notificações): despesas novas, convites, entradas em panela e pedidos de amizade já aceitos ("Vocês já são amigos"). |
| `14_perfil` | Perfil: chave Pix cadastrada, estatísticas, dados da conta e o seletor de tema escuro. |
| `15_icone_gaveta` | Gaveta de aplicativos do Android com o ícone "Panela" instalado (só no tema claro). |

## Problemas visuais restantes (não corrigidos, só registrados)

1. **Chip "Transporte" cortado na borda direita** em Nova despesa (`11_nova_despesa`, nos dois temas). A lista de categorias rola na horizontal e isso é intencional, mas na captura o chip aparece cortado.
2. **Textos cortados com reticências.** Na pendência do Início, a chave Pix aparece como "Pix: bruna@pa…" (`03_inicio`, nos dois temas). Nas sugestões da IA (`10b_sugestoes_ia`), os títulos longos são cortados em 3 linhas e as justificativas também ("…para o tra…", "…e reduz…").

Não apareceu nenhum problema visual novo nesta rodada.

## Corrigido desde a rodada anterior (já aparece certo nas capturas)

- O cabeçalho escuro (`ink`) agora vai até o topo da tela, sem a faixa clara embaixo da barra de status no tema claro.
- No tema escuro, a aba ativa do detalhe da panela fica bem visível.
- No tema escuro, os botões principais ("Abrir panela", "Nova despesa") e o "+" central têm fundo claro com texto escuro e não parecem mais desativados.
- Em Novidades, os pedidos de amizade já aceitos mostram "Vocês já são amigos".
- As sugestões de IA respeitam o orçamento. As duas gerações somaram exatamente os R$ 100,00 que faltavam (claro: 2 itens; escuro: 3 itens) e não repetiram os envelopes que já existiam.

## Observações de bastidor (não são do app)

- A saudação ("Bom dia") usa o fuso do aparelho. Para as capturas, o fuso do emulador foi trocado para America/Sao_Paulo, e voltou para GMT no final.
- Os teclados do emulador (Gboard e voz) ficaram desativados durante as capturas para não aparecerem nas imagens. No final foram reativados.
