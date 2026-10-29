#!/bin/sh
# Pede (ou renova) o certificado de api.panela.host por validação DNS.
# Roda na VM, em ~/panela:  sh certificado.sh
# O certbot gera um valor de TXT e espera até 30 min ele aparecer no DNS.
# O valor fica em ~/panela/letsencrypt/txt-pendente.txt: criar na Hostinger o
# registro TXT  _acme-challenge.api  com esse conteúdo.
set -e
cd "$(dirname "$0")"
mkdir -p letsencrypt

cat > letsencrypt/hook.sh <<'HOOK'
#!/bin/sh
echo "$CERTBOT_VALIDATION" > /etc/letsencrypt/txt-pendente.txt
nome="_acme-challenge.$CERTBOT_DOMAIN"
i=0
while [ $i -lt 180 ]; do
  # Os servidores da Hostinger (dns-parking) são anycast e uma cópia pode
  # demorar a atualizar; confere nos resolvedores públicos e dá folga no fim.
  for ns in 8.8.8.8 1.1.1.1; do
    if nslookup -type=TXT "$nome" "$ns" 2>/dev/null | grep -q "$CERTBOT_VALIDATION"; then
      ok=1
    else
      ok=0; break
    fi
  done
  [ "$ok" = 1 ] && { sleep 90; rm -f /etc/letsencrypt/txt-pendente.txt; exit 0; }
  i=$((i+1)); sleep 10
done
echo "TXT não apareceu em 30 min" >&2; exit 1
HOOK
chmod +x letsencrypt/hook.sh

docker run --rm -v "$PWD/letsencrypt:/etc/letsencrypt" certbot/certbot:latest \
  certonly --manual --preferred-challenges dns \
  --manual-auth-hook /etc/letsencrypt/hook.sh \
  -d api.panela.host --agree-tos --register-unsafely-without-email \
  --non-interactive --keep-until-expiring
