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
                       (openssl rand), ANTHROPIC_API_KEY copiada do .env local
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

## Exposição pública

Ainda não existe. O IP é interno, então celular no 4G não alcança a API e o
Caddy não consegue tirar certificado. Depende de a AMF liberar acesso
externo ou autorizar um túnel de saída (Cloudflare Tunnel ou Tailscale
Funnel).
