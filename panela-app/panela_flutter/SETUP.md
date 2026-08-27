# Setup — o que instalar pra continuar este projeto

Checklist do que precisa estar instalado numa máquina nova pra continuar o
trabalho. Separado por frente (Flutter é a frente ativa hoje; backend e
app RN legado só se for mexer neles).

## 1. Essencial pra trabalhar no `panela_flutter` (frente ativa)

| Ferramenta | Versão usada nesta máquina | Onde baixar |
| --- | --- | --- |
| **Git** | 2.53.0 | https://git-scm.com/downloads |
| **Flutter SDK** (canal stable) | 3.38.9 (inclui Dart 3.10.8) | https://docs.flutter.dev/get-started/install |
| **Android Studio** (traz o SDK Manager, emulador e um JDK compatível) | — | https://developer.android.com/studio |
| **Android SDK** — via SDK Manager do Android Studio, instalar: | | |
| &nbsp;&nbsp;• Android SDK Platform 36 | build-tools 36.1.0 | |
| &nbsp;&nbsp;• Android SDK Command-line Tools | latest | |
| &nbsp;&nbsp;• Android Emulator | 36.5.10.0 | |
| &nbsp;&nbsp;• Android SDK Platform-Tools | — | |
| &nbsp;&nbsp;• Um system image p/ emulador (usei `android-36`, `google_apis_playstore`, `x86_64`) | | |
| **Um editor** — VS Code (com extensão Flutter) ou Android Studio | — | https://code.visualstudio.com |

### Passo a passo

1. Instalar o Git.
2. Instalar o Flutter SDK e colocar `flutter/bin` no `PATH`.
3. Instalar o Android Studio — ele já resolve JDK, SDK Manager e o
   emulador na mesma instalação.
4. Abrir o SDK Manager (dentro do Android Studio, ou `flutter doctor`
   aponta o caminho) e instalar os componentes da tabela acima.
5. Criar um emulador (AVD Manager → "Create Device"). Qualquer Pixel com
   uma imagem `google_apis_playstore` recente serve; usei um "Pixel 9
   Pro". **Dê pelo menos uns 4–6GB de espaço interno ao criar o AVD** — o
   padrão às vezes vem baixo e a instalação do APK de debug falha por
   falta de espaço (aconteceu aqui, resolvido com
   `emulator -avd <nome> -wipe-data`, que reseta o emulador).
6. Rodar `flutter doctor -v` e resolver o que aparecer com `[!]` ou `[x]`.
   Se aparecer aviso de licenças Android não aceitas:
   `flutter doctor --android-licenses` (aceitar todas).
7. Clonar o repositório, entrar em `panela-app/panela_flutter`, rodar
   `flutter pub get`.
8. `flutter analyze` e `flutter test` devem passar limpos — é o primeiro
   check antes de continuar qualquer coisa.
9. `flutter devices` pra ver o que está disponível (emulador Android,
   Chrome, Windows/macOS desktop) e `flutter run -d <device>` pra rodar.

`flutter doctor -v` nesta máquina hoje mostra também Chrome (pra rodar
web) e Visual Studio 2022 (pra build Windows desktop) — nenhum dos dois é
obrigatório, o Android é o alvo real do app.

## 2. Só se for mexer no backend C# (`panela_backend`)

| Ferramenta | Versão usada nesta máquina | Onde baixar |
| --- | --- | --- |
| **.NET SDK** | o `Dockerfile` usa a imagem `mcr.microsoft.com/dotnet/aspnet:8.0` — instalar o **SDK .NET 8** | https://dotnet.microsoft.com/download |
| **Docker Desktop** (se for rodar via `docker-compose.yml`) | — | https://www.docker.com/products/docker-desktop |
| **PostgreSQL** (se for rodar sem Docker) | — | https://www.postgresql.org/download |

Esta máquina tem SDKs 9.0.312 e 10.0.400 instalados (mais novos que o
alvo `net8.0` do projeto) — funcionam pra build/rodar localmente, mas o
Dockerfile de produção usa a imagem 8.0, então pra bater exatamente com
produção instale o SDK 8 também.

## 3. Só se for mexer no app RN legado (`panela_mobile`)

Não é o foco agora (a migração é pra Flutter), mas se precisar tocar nele:

| Ferramenta | Onde baixar |
| --- | --- |
| **Node.js** (LTS) | https://nodejs.org |
| **Expo CLI** | `npm install -g expo-cli` (ou usar `npx expo` direto, não precisa instalar global) |

## 4. Acesso ao GitHub

O repositório é `BragaNux/TCC_Panela` (público — dá pra `git clone` sem
autenticação). Pra `git push`, a máquina precisa estar autenticada:
- No Windows, o **Git Credential Manager** (já vem com o Git for
  Windows) abre um popup de login do GitHub no primeiro `git push` — não
  precisa configurar nada antes.
- Em outras plataformas, `gh auth login` (GitHub CLI) ou uma chave SSH
  cadastrada na conta funcionam.

## 5. Checklist rápido pra saber se está tudo certo

```
git --version
flutter doctor -v
flutter devices
```

Se `flutter doctor` não mostrar erro em vermelho pro Android toolchain e
`flutter devices` listar pelo menos um emulador ou o Chrome, dá pra
continuar. Depois disso, seguir o `PROGRESS.md` a partir de "Onde
paramos".
