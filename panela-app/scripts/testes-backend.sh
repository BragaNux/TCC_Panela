#!/usr/bin/env bash
# Roda os testes unitários da API (panela_backend_tests) num contêiner do
# SDK .NET 8, sobre uma cópia do código: não precisa de SDK instalado e não
# deixa obj/bin na pasta da API (o Dockerfile dela copia tudo).
#   bash scripts/testes-backend.sh
set -euo pipefail
APP="$(cd "$(dirname "$0")/.." && pwd -W 2>/dev/null || pwd)"
MSYS_NO_PATHCONV=1 docker run --rm -v "$APP:/repo:ro" -e DOTNET_CLI_TELEMETRY_OPTOUT=1 -e DOTNET_NOLOGO=1 \
  mcr.microsoft.com/dotnet/sdk:8.0 bash -c '
    mkdir /work && cp -r /repo/panela_backend /repo/panela_backend_tests /work/ &&
    rm -rf /work/panela_backend/obj /work/panela_backend/bin &&
    cd /work/panela_backend_tests && dotnet test --logger "console;verbosity=normal"'
