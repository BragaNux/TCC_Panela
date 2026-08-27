# 📘 Guia de Transição e Contexto - Projeto Panela Rateio

Olá! Este documento foi criado para dar o contexto completo do projeto **Panela Rateio** (TCC) e facilitar o seu onboarding como o próximo assistente de IA. Ele detalha a arquitetura atual, o status do deploy, as credenciais de acesso à VPS e as alterações recentes.

---

## 🚀 1. Visão Geral do Projeto
O **Panela** é um aplicativo mobile e web API de rateio de despesas entre amigos, onde é possível criar grupos, cadastrar contas, dividir valores (rateio) e gerenciar saldos (quem deve a quem).

* **Backend:** .NET 8 Web API, Entity Framework Core, PostgreSQL, Caddy (Proxy Reverso com HTTPS/TLS).
* **Mobile:** React Native (Expo) com TypeScript.
* **VPS de Produção:** VM Linux Ubuntu em `134.209.71.200`.
* **Domínio Ativo:** `api.panela.host` (apontando para a VPS).

---

## 🔑 2. Credenciais de Acesso e Conexão com a VPS
Para acessar, monitorar e fazer novos deploys na VPS, utilize as seguintes credenciais SSH:

*   **IP do Servidor:** `134.209.71.200`
*   **Porta:** `22` (padrão)
*   **Usuário:** `root`
*   **Senha:** `P1*47uw7bPGEwzANy!!23a`

### Comandos Úteis de Terminal para Conexão (SSH):
Se precisar se conectar diretamente pelo seu terminal local, use:
```bash
ssh root@134.209.71.200
# Insira a senha acima quando solicitada
```

---

## 🛠️ 3. Infraestrutura e Deploy Atual

O projeto está rodando em uma infraestrutura **totalmente contida e automatizada via Docker Compose** na VPS:

```mermaid
graph TD
    User([App Mobile]) -- HTTPS / Port 443 --> Caddy[Caddy Proxy Container]
    Caddy -- Proxy Pass / Port 80 --> API[ASP.NET Web API Container]
    API -- EF Core / Port 5432 --> DB[(PostgreSQL Container)]
    API -- HTTP API Request --> Claude[Anthropic Claude API]
```

### Contêineres Rodando na VPS:
1. **`deploy-api-1` (Web API):** Compilada em produção usando .NET 8 SDK.
2. **`panela-db` (PostgreSQL 16):** Banco de dados relacional. Persiste os dados na VPS utilizando o volume Docker `deploy_pgdata`.
3. **`deploy-caddy-1` (Reverse Proxy):** Servidor Caddy que intercepta as portas `80` e `443`, faz o redirecionamento automático de HTTP para HTTPS e gerencia automaticamente certificados SSL Let's Encrypt para `api.panela.host`.

### Comandos de Operação na VPS (diretório `/root/panela/deploy`):
*   **Ver contêineres rodando:** `docker ps`
*   **Ver logs da API:** `docker logs deploy-api-1 -f`
*   **Ver logs do Caddy (SSL):** `docker logs deploy-caddy-1 -f`
*   **Restartar serviços:** `docker-compose restart`
*   **Rebuildar e subir alterações:** `docker-compose down && docker-compose up -d --build`

---

## ⚙️ 4. Variáveis de Ambiente (`.env` na VPS)
Localizado em `/root/panela/deploy/.env`:

* `DATABASE_URL`: `postgresql://postgres:PanelaSecDbPass_987!@db:5432/panela_db`
* `JWT_SECRET`: Chave secreta para geração dos tokens JWT dos usuários.
* `DOMAIN`: `api.panela.host`
* `EMAIL`: `smtp@panela.host` (usado no Caddyfile para expiração do SSL)
* `ANTHROPIC_API_KEY`: Chave de API da Anthropic para chamadas do Claude.

---

## 📝 5. Alterações Recentes Importantes (O que foi feito)

### A. Remoção da Extensão Postgres `uuid-ossp`
* **Antes:** A criação de tabelas manuais (como `PasswordResets`) usava `DEFAULT uuid_generate_v4()`, exigindo a extensão de sistema `uuid-ossp`. Isso causava falha de compilação/inicialização do DB caso a extensão não estivesse carregada ou faltassem privilégios na VPS.
* **Depois:** Atualizei a lógica no Program.cs para usar a função padrão do Postgres **`gen_random_uuid()`**. Esta função é nativa (PostgreSQL 13+) e roda sem necessidade de instalar extensões, permitindo que a API inicialize de forma limpa e rode as migrations logo no startup.

### B. Integração do Claude (Anthropic) no lugar do Gemini
* O serviço AiService.cs foi totalmente reescrito. 
* Ele lia a chave `GEMINI_API_KEY` e chamava o Google Gemini API. Agora ele consome a chave **`ANTHROPIC_API_KEY`** do ambiente e dispara requisições para a API de Mensagens da Anthropic (`https://api.anthropic.com/v1/messages`), utilizando o modelo **`claude-3-5-haiku-20241022`** para gerar resumos amigáveis do rateio de um grupo.

### C. Seed de Dados de Teste (atualizado em 2026-06-30 para gravação do vídeo do TCC)
Script gerador em `generate_seed.js` (scratchpad da sessão, não versionado no repo) — roda um `BEGIN`/`COMMIT` direto no Postgres da VPS via `docker exec panela-db psql`. Pode ser regenerado e reaplicado a qualquer momento; é seguro rodar de novo (a limpeza só apaga Groups/Friendships/FriendRequests/Notifications, nunca os usuários).
* **Usuário Principal (Brayan):** `brayan@gmail.com` (senha original, cadastrado pelo celular).
* **Amigos (todos com senha `panela123`):** Lucas Silva (`lucas@gmail.com`), Maria Souza (`maria@gmail.com`), Pedro Santos (`pedro@gmail.com`), Ana Costa (`ana@gmail.com`), Carlos Mendes (`carlos@gmail.com`), Julia Lima (`julia@gmail.com`) — todos amigos de Brayan.
* **5 grupos criados** (com descrições detalhadas propositalmente, já que a IA agora usa a descrição do grupo como contexto):
  1. `Viagem para a Serra` (ativo) — Brayan, Lucas, Maria, Pedro. 4 despesas, R$ 1.596,00 total.
  2. `Apartamento Compartilhado` (ativo) — Brayan, Pedro, Ana. 4 despesas, R$ 2.640,00 total.
  3. `Churrasco de Sábado` (finalizado) — Brayan, Lucas, Maria, Ana. 3 despesas, R$ 350,00 total.
  4. `Festa de Aniversário da Julia` (ativo, criado pela Julia) — Brayan, Julia, Carlos, Maria, Lucas. 5 despesas, R$ 2.360,00 total.
  5. `Compras do Mês` (finalizado) — Brayan, Carlos. 3 despesas, R$ 765,00 total.
* Todos os splits, saldos e notificações já estão vinculados e batendo (conferido via PDF gerado). Bom cenário para demonstrar: gráfico "Quem Gastou Mais", aba Pagamentos (Pix), resumo/planejamento de IA com contexto real, e grupos finalizados vs. ativos.

---

## 🎨 6. Estrutura do App Mobile (Expo)
A URL de conexão do Axios fica em `panela_mobile/src/config/api.ts` e aponta para:
* `https://api.panela.host/api` (em produção/fallback)
* `http://localhost:8080/api` (desenvolvimento / auto-detecção)

---

## 🔮 7. Próximos Passos & Sugestões de Melhorias

Aqui estão áreas do projeto que você (próxima IA) pode sugerir ou implementar para melhorar o TCC:

### Frontend (Mobile):
1. **Design System & Estética:** Melhorar o visual das telas aplicando mais contraste (Dark Mode / Glassmorphism), micro-animações nas transições de saldos e gráficos de pizza/barras de despesas usando bibliotecas como `react-native-chart-kit` ou `victory-native`.
2. **Push Notifications:** Integrar notificações via Expo Notifications para que o usuário seja alertado em tempo real quando for adicionado a um grupo ou quando uma nova conta for cadastrada.
3. **Upload de Imagens:** Permitir adicionar comprovantes de despesa tirando foto pela câmera ou escolhendo da galeria.

### Backend (Web API):
1. ✅ **Integração com PIX (feito em 2026-06-29):** Implementado em `panela_mobile/src/utils/pix.ts` — gera o payload Pix Copia e Cola (BR Code estático) direto no app a partir da chave Pix do membro e do valor do saldo, sem depender de API externa de banco. Usado no botão "Pagar com Pix" da `ExpensesSummaryScreen.tsx`.
2. ✅ **Relatório PDF (reescrito do zero em 2026-06-30):** `PdfService.cs` foi totalmente refeito (não é só ajuste de cor) — header escuro tipo "relatório financeiro premium" com badge da logo e código do grupo, hero strip com o total movimentado em destaque, gráfico de barras horizontal "Quem Gastou Mais" por membro, bolha de resumo de IA com avatar roxo, tabela de membros com indicador de status (bolinha verde/vermelha) e timeline numerada "Como Acertar as Contas" com conectores entre os pagamentos. Também corrigido: formatação de moeda (`PdfFormat.Money`, já que `decimal.ToString("C")` quebrava no Linux por falta de cultura pt-BR) e sanitização do texto da IA (remove markdown literal e emojis que o QuestPDF não renderiza). Deploy confirmado na VPS com teste visual do PDF gerado.
3. **Caching de Saldos:** Para grupos com centenas de despesas, implementar uma camada de cache no cálculo dos saldos (com Redis ou memória) para evitar reprocessar a lógica de rateio a cada requisição.

---

## 📦 8. Como gerar uma nova versão do App Mobile (APK)

Sempre que houver alterações no código do `panela_mobile`, siga este passo a passo para publicar uma nova versão instalável (.apk):

### 8.1 Atualize o número de versão
Edite **dois arquivos** (os dois precisam ficar sincronizados, pois o projeto tem uma pasta `android/` nativa commitada — o EAS build usa ela diretamente, não regenera a partir do `app.json` sozinho):

1. `panela_mobile/app.json` → campo `"version"` (ex.: `"1.0.2"` → `"1.0.3"`).
2. `panela_mobile/android/app/build.gradle` → dentro de `defaultConfig`:
   - `versionName` → mesmo valor do `app.json` (ex.: `"1.0.3"`).
   - `versionCode` → **incrementar em +1** a cada novo build enviado (é um inteiro sequencial, ex.: `2` → `3`). O Android usa esse número para saber se uma APK é "mais nova" que outra instalada no aparelho.

> ⚠️ Identidade do pacote: o `applicationId`/`namespace` do app é **`com.anonymous.panela`** (em 2026-06-29 cheguei a corrigir para `com.panela.rateio`, mas revertemos de volta pois o app já estava instalado com `com.anonymous.panela` nos celulares de teste — trocar o ID faz o Android tratar como um app diferente). Não altere esse valor sem necessidade.

> ⚠️ **Pegadinha crítica do `jsEngine` (causou crash "abre e fecha na hora"):** o `app.json` tem `"jsEngine": "hermes"` dentro de `android`. **Nunca mude para `"jsc"`** — o projeto está com `newArchEnabled=true` (New Architecture do React Native), que **exige Hermes**. Se o `jsEngine` for trocado pra `jsc` e a pasta `android/` for regenerada (`expo prebuild --clean`), o app builda normal mas crasha ao abrir no celular com o erro `SoLoaderDSONotFoundError: couldn't find DSO to load: libhermestooling.so`. Se isso acontecer de novo: confira `android/gradle.properties` → `hermesEnabled` precisa estar `true`; se estiver `false`, corrija o `jsEngine` no `app.json` e rode `expo prebuild --clean` de novo.

> ⚠️ Toda vez que rodar `expo prebuild --clean`, ele **reseta `versionCode` para `1`** no `build.gradle` (porque o `app.json` não fixa esse número). Sempre confira/reincremente o `versionCode` manualmente depois — veja o histórico de builds em https://expo.dev/accounts/braganux/projects/panela/builds para saber qual foi o último número usado.

### 8.2 Gere o build via EAS (build na nuvem, recomendado)
Não é necessário ter Android SDK instalado localmente — o build roda nos servidores da Expo.

```bash
cd panela_mobile
npx eas whoami          # confirma que está logado (conta: braganux / brayamartins9@gmail.com)
npx eas build --platform android --profile preview --non-interactive
```

- O profile `preview` (definido em `panela_mobile/eas.json`) gera um `.apk` direto (instalável manualmente, ideal para testes/TCC).
- O profile `production` gera `.aab` (app bundle, formato exigido pela Google Play Store).
- O comando imprime/retorna uma URL de download do `.apk` ao final do build (geralmente leva de 5 a 15 minutos). Também pode ser consultado em https://expo.dev (projeto `panela`, conta `braganux`).

### 8.3 (Alternativa) Build local com Gradle
Só use se tiver Android SDK + JDK configurados na máquina:
```bash
cd panela_mobile/android
./gradlew assembleRelease
# APK gerado em: android/app/build/outputs/apk/release/app-release.apk
```

### 8.4 Se precisar regenerar a pasta `android/` do zero
Caso a pasta `android/` nativa fique corrompida ou precise ser resincronizada com o `app.json` (ex.: mudou ícone, nome, permissões, applicationId):
```bash
cd panela_mobile
npx expo prebuild --clean --platform android
```
Isso recria a pasta inteira a partir do `app.json` — **depois disso, sempre confira se `versionCode`/`versionName` no `build.gradle` não voltaram para `1`/desatualizados**, porque o `prebuild --clean` reseta esses valores se eles não estiverem explicitados no `app.json`.

---

## 🔧 9. Como fazer deploy de uma alteração no Backend (.NET) na VPS

Passo a passo completo usado para colocar mudanças do `panela_backend` em produção:

### 9.1 Conectar na VPS
```bash
ssh root@134.209.71.200
# senha: P1*47uw7bPGEwzANy!!23a
```
> No Windows, o `ssh` já vem embutido (OpenSSH Client do Windows 10+) e funciona normalmente em modo interativo (vai pedir a senha no prompt).
> **Atenção para automações não-interativas** (ex.: uma IA rodando comandos via shell sem conseguir digitar senha em um prompt): este servidor só aceita senha, não há chave SSH cadastrada. Nesse cenário, não há `sshpass`/`plink`/`expect`/`python` disponíveis por padrão nesta máquina Windows — a solução que funcionou foi instalar o pacote `ssh2` via `npm install ssh2` e escrever um script Node.js simples usando `Client` (para exec) e `.sftp().fastPut()` (para upload de arquivo) com autenticação por senha.
> **Pegadinha do Git Bash (MSYS):** se for rodar esse script Node a partir do Git Bash no Windows, qualquer argumento de linha de comando que comece com `/` (mesmo sendo um caminho *remoto* do SFTP, tipo `/root/panela/Services/Foo.cs`) é silenciosamente convertido para um caminho Windows pelo MSYS antes de chegar no Node — quebrando o upload com erro "No such file". Corrige prefixando o comando com `MSYS_NO_PATHCONV=1`.

### 9.2 Enviar o arquivo alterado para a VPS
Os arquivos do backend ficam em `/root/panela/` na VPS, espelhando a estrutura do repositório local `panela_backend/` (ex.: `panela_backend/Services/PdfService.cs` → `/root/panela/Services/PdfService.cs`). Use `scp` (interativo) ou SFTP:
```bash
scp panela_backend/Services/PdfService.cs root@134.209.71.200:/root/panela/Services/PdfService.cs
```

### 9.3 Rebuildar e subir o container da API
```bash
cd /root/panela/deploy
docker-compose build api
docker-compose up -d api
```
(Use `docker-compose build api` + `up -d api`, não `down && up --build`, para evitar derrubar `db` e `caddy` à toa.)

### 9.4 Validar que subiu corretamente
```bash
docker logs deploy-api-1 --tail 40
```
Procure por: tabelas do banco OK, `Now listening on: http://0.0.0.0:80`, `Application started`, `Hosting environment: Production`, sem exceptions. Não existe rota `/health` no projeto — para testar se a API está respondendo de fato, chame uma rota real (ex.: `POST /api/auth/login` deve responder `415` se chamado sem `Content-Type: application/json`, o que já confirma que a API está de pé e roteando).

### 9.5 Rollback rápido (se algo quebrar)
```bash
cd /root/panela/deploy
docker-compose logs api --tail 100   # investigar o erro primeiro
docker-compose restart api           # reinicia sem rebuildar, útil se foi só um erro transitório de conexão
```
Se o restart não resolver, reenvie a versão anterior do arquivo (mantenha sempre uma cópia local antes de sobrescrever em produção) e repita 9.3.
