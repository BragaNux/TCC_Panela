# Panela na VM da AMF

VM cedida pela faculdade (Ubuntu 26.04, 2 vCPU, 3,3 GB de RAM + 3 GB de swap,
15 GB no `/`). IP **interno** `192.168.49.54`, usuário `usuario`; de fora da
AMF só pela VPN da faculdade (OpenVPN, `AMF.ovpn`). Senhas ficam com o autor,
nunca no repositório.

## O que está na VM

```
~/panela/
  docker-compose.yml   cópia de deploy/vm/docker-compose.yml
  panela_backend/      código da API (git archive do commit implantado)
  secrets/             firebase-service-account.json (600)
  .env                 POSTGRES_PASSWORD e JWT_SECRET gerados na VM
                       (openssl rand), ANTHROPIC_API_KEY copiada do .env local,
                       SMTP_USER=smtp@panela.host e SMTP_PASS (caixa da
                       Hostinger; host, porta 587 e STARTTLS já têm padrão
                       no compose). Sem SMTP_* o "Esqueci a senha" não envia.
```

Docker 29 e Compose v2 vêm do repositório do Ubuntu (`docker.io`,
`docker-compose-v2`); `usuario` está no grupo `docker`. A VM acessa a
internet (Anthropic, Firebase, Photon, Docker Hub).

## Atualizar a API

Do repositório, com a VPN ligada:

```bash
git archive HEAD:panela-app panela_backend \
  | ssh usuario@192.168.49.54 'cd ~/panela && rm -rf panela_backend && tar -x'
ssh usuario@192.168.49.54 'cd ~/panela && docker compose up -d --build api'
```

As migrations rodam sozinhas quando a API sobe. O banco fica no volume
`pgdata`; os avatares no volume `avatars`.

## Conferir

```bash
ssh usuario@192.168.49.54 'curl -s localhost:8080/api/health; docker compose -f ~/panela/docker-compose.yml ps'
```

## HTTPS público

As portas 80/443 do IP público principal da AMF (`177.86.167.218`) são do
portal da faculdade. A TI deu outro IP com uma porta alta. Por isso:

- **Porta:** a AMF redireciona `177.86.167.221:9443` para `192.168.49.54:443`
  (conferido com tcpdump na VM em 29/10). O Caddy escuta 9443 no container,
  publicado na 443 da VM. O app usa `https://api.panela.host:9443`.
- **DNS (Hostinger):** registro A `api` -> `177.86.167.221`.
- **Certificado:** sem 80/443, o Caddy não tira sozinho. `certificado.sh` pede
  pelo certbot com validação DNS: ele grava o valor em
  `letsencrypt/txt-pendente.txt` e espera até 30 min o registro TXT
  `_acme-challenge.api` aparecer na Hostinger. Vale 90 dias; para renovar,
  rodar o script de novo e trocar o TXT.
- **Subir o Caddy:** `docker compose --profile https up -d` (lê o certificado
  de `letsencrypt/`, encaminha para a API).

**No ar desde 29/10/2026.** Certificado emitido em 29/10, vence em
27/01/2027. O APK é gerado com
`flutter build apk --release --dart-define=PANELA_API_URL=https://api.panela.host:9443`.

Testar de fora (com a VPN desligada):
`curl https://api.panela.host:9443/api/health`.
