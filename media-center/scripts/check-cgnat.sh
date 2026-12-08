#!/usr/bin/env bash
# Verifica se la connessione e' dietro CGNAT (in quel caso il DDNS non basta).
# Uso: ./check-cgnat.sh [IP_WAN_DEL_ROUTER]
#   L'IP WAN si legge nella pagina di stato del router (es. 192.168.1.1).
set -euo pipefail

public_ip=$(curl -4 -fsS https://api.ipify.org)
echo "IP pubblico visto da Internet: $public_ip"

wan_ip=${1:-}
if [[ -z "$wan_ip" ]]; then
  echo "Passa l'IP WAN del router come argomento per il confronto completo."
  exit 0
fi
echo "IP WAN del router:             $wan_ip"

in_cgnat_range() { # 100.64.0.0/10
  local a b; IFS=. read -r a b _ _ <<<"$1"
  [[ $a -eq 100 && $b -ge 64 && $b -le 127 ]]
}
is_private() {
  [[ $1 =~ ^10\. || $1 =~ ^192\.168\. || $1 =~ ^172\.(1[6-9]|2[0-9]|3[01])\. ]]
}

if [[ "$wan_ip" == "$public_ip" ]]; then
  echo "OK: niente CGNAT. DuckDNS + port forwarding della 443 funzioneranno."
elif in_cgnat_range "$wan_ip" || is_private "$wan_ip"; then
  echo "ATTENZIONE: sei dietro CGNAT. Chiedi al provider un IP pubblico"
  echo "oppure usa Tailscale per l'accesso remoto."
  exit 2
else
  echo "Gli IP non coincidono: probabile doppio NAT o CGNAT. Controlla col provider."
  exit 2
fi
