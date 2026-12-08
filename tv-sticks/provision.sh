#!/usr/bin/env bash
# Prepara una chiavetta Android TV / Google TV (Onn 4K Pro, Fire TV con Fire OS, ecc.)
# per il server di famiglia: installa Jellyfin e apre l'app all'avvio.
# Uso: ./provision.sh <IP_CHIAVETTA> [apk-jellyfin]
# Requisiti: adb (sudo apt install adb), debug USB/ADB di rete attivo sulla chiavetta.
set -euo pipefail

IP="${1:?Uso: $0 <IP_CHIAVETTA> [apk]}"
APK="${2:-}"
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$HERE/tv.env" ] && . "$HERE/tv.env"
: "${JELLYFIN_URL:?Imposta JELLYFIN_URL in tv.env (copia tv.env.example)}"

adb connect "$IP:5555" >/dev/null
DEV="$IP:5555"
adb -s "$DEV" get-state >/dev/null || { echo "Chiavetta non raggiungibile (autorizza il debug sulla TV)."; exit 1; }

if [ -z "$APK" ]; then
  APK="$HERE/jellyfin-androidtv.apk"
  if [ ! -f "$APK" ]; then
    echo "Scarico l'ultima APK ufficiale di Jellyfin per Android TV..."
    URL=$(curl -fsSL https://api.github.com/repos/jellyfin/jellyfin-androidtv/releases/latest \
      | grep -o 'https://[^"]*release[^"]*\.apk' | grep -v -i debug | head -1)
    [ -n "$URL" ] || { echo "APK non trovata: scaricala a mano e passala come 2o argomento."; exit 1; }
    curl -fsSL -o "$APK" "$URL"
  fi
fi

echo "Installo Jellyfin..."
adb -s "$DEV" install -r "$APK"

# Tailscale (facoltativo): per usare la chiavetta fuori casa senza aprire porte sul router
if [ -n "${TAILSCALE_APK:-}" ] && [ -f "$TAILSCALE_APK" ]; then
  echo "Installo Tailscale..."
  adb -s "$DEV" install -r "$TAILSCALE_APK"
elif [ "${INSTALL_TAILSCALE:-0}" = "1" ]; then
  echo "Apro la pagina Tailscale sul Play Store: premi Installa col telecomando."
  adb -s "$DEV" shell am start -a android.intent.action.VIEW -d "market://details?id=com.tailscale.ipn" >/dev/null 2>&1 || true
fi

# Disattiva alcune app inutili (facoltativo, reversibile con: pm enable-user)
for p in ${DISABLE_PACKAGES:-}; do
  adb -s "$DEV" shell pm disable-user --user 0 "$p" >/dev/null 2>&1 || true
done

adb -s "$DEV" shell monkey -p org.jellyfin.androidtv -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 || true
cat <<MSG

Fatto. Sulla TV, al primo avvio di Jellyfin:
  Server:  $JELLYFIN_URL
  Utente:  quello dell'utente di famiglia (profilo con foto)
Poi: Impostazioni > Jellyfin > "Avvia all'accensione" sul telecomando (vedi README).
MSG
