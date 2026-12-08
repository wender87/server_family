#!/usr/bin/env bash
# Controlla che il dominio DuckDNS punti all'IP pubblico attuale e che
# l'HTTPS risponda. Pensato per cron: esce con 1 se qualcosa non va.
# Uso: ./check-ddns.sh  (legge DUCKDNS_SUBDOMAIN da ../.env)
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck disable=SC1091
source .env
domain="${DUCKDNS_SUBDOMAIN}.duckdns.org"

public_ip=$(curl -4 -fsS https://api.ipify.org)
dns_ip=$(curl -fsS "https://dns.google/resolve?name=${domain}&type=A" \
  | grep -oE '"data": ?"[0-9.]+"' | grep -oE '[0-9.]+' | head -n1 || true)

status=0
if [[ "$dns_ip" == "$public_ip" ]]; then
  echo "DNS OK: $domain -> $dns_ip"
else
  echo "DNS NON ALLINEATO: $domain -> ${dns_ip:-nessuno}, IP pubblico $public_ip"
  echo "Controlla: docker logs duckdns"
  status=1
fi

if curl -fsS -o /dev/null --max-time 10 "https://${domain}/health"; then
  echo "HTTPS OK: https://${domain}"
else
  echo "HTTPS NON RAGGIUNGIBILE (porta 443 inoltrata? Caddy acceso?)"
  status=1
fi
exit $status
