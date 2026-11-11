# Panela

Repositório do Trabalho de Conclusão de Curso "Desenvolvimento de um Aplicativo
Móvel para Gestão e Divisão de Despesas Compartilhadas", de Brayan Martins de
Oliveira, com orientação do Prof. Me. Fernando Emílio Puntel. É do curso de
Sistemas de Informação da Antonio Meneghetti Faculdade (AMF), 2026.

O Panela é um aplicativo para um grupo planejar, registrar e acertar as
despesas que divide. Antes de gastar, o grupo define orçamento e reservas com
responsável. Durante, registra as despesas e escolhe como dividir. Depois, vê
quem deve a quem e gera o código Pix com o valor. Um modelo de linguagem
explica os saldos e sugere reservas, mas toda conta de dinheiro é feita pelo
servidor.

## Onde está cada coisa

| Pasta | O que tem |
| :-- | :-- |
| `panela-app/panela_backend/` | API em ASP.NET Core 8 (C#), EF Core, PostgreSQL 16 e JWT |
| `panela-app/panela_backend_tests/` | Testes unitários da API (xUnit) |
| `panela-app/panela_flutter/` | Aplicativo em Flutter (MVVM com Provider) |
| `panela-app/scripts/` | Scripts das avaliações: testes funcionais, segurança, carga, exatidão e injeção na IA, preparo do teste de usabilidade |
| `panela-app/deploy/vm/` | Configuração do servidor na VM da AMF (Docker Compose e Caddy) |
| `panela-app/design_handoff_panela_redesign/` | Tokens de design e telas de referência do aplicativo |
| `avaliacao/` | Registros e resultados das avaliações citadas na monografia |
| `TCC_Final/` | Monografia em LaTeX (`main.tex`) e imagens |
| `apresentacao/` | Slides e roteiro da defesa |

A integração com o modelo de linguagem fica em
`panela-app/panela_backend/Services/Ai/` (`AiService.cs` monta os pedidos e
`AiGuard.cs` tem a instrução de sistema e o filtro de pedidos nocivos). Só o
backend chama o modelo, e a chave fica no servidor.

## Como rodar localmente

Requisitos: Docker Desktop, Flutter 3.38 e um emulador ou celular Android. O
passo a passo de uma máquina nova está em `panela-app/panela_flutter/SETUP.md`.

1. **API e banco** (em `panela-app/`):
   ```
   docker compose -f docker-compose.dev.yml up -d
   ```
   A API fica em `http://localhost:8080`. A chave da IA é opcional: sem ela,
   o resumo e as sugestões usam um texto montado pelo sistema.
2. **Aplicativo** (em `panela-app/panela_flutter/`):
   ```
   flutter run
   ```
   No emulador Android, o aplicativo já procura a API em `10.0.2.2:8080`, que é
   o endereço do computador visto de dentro do emulador. Para outro endereço,
   como um celular na mesma rede ou o servidor publicado, use
   `--dart-define=PANELA_API_URL=<endereço>`; o APK entregue à banca foi gerado
   assim, apontando para o servidor.

## Testes

- **Aplicativo:** `flutter test`, em `panela-app/panela_flutter/`.
- **API:** `bash scripts/testes-backend.sh`, em `panela-app/`. Roda os testes
  num contêiner do SDK .NET 8, sem precisar instalar o SDK.
- **Avaliações da monografia:** os scripts em `panela-app/scripts/` rodam
  contra o backend local. Cada um explica o uso no cabeçalho, e os resultados
  estão em `avaliacao/`.

## Servidor

A API está publicada em `https://api.panela.host:9443`, numa VM cedida pela
AMF. A configuração está em `panela-app/deploy/vm/`. As credenciais ficam fora
do repositório.
