# Chiavette per le TV di casa

Scelta: **Android TV / Google TV economico** con l'app ufficiale **Jellyfin**, che parla col server di famiglia.

## Cosa comprare (prezzi indicativi, da ricontrollare)
| Modello | Prezzo | Note |
|---|---|---|
| **Onn 4K Pro** (Walmart, import) | ~50 $ | HDR10+, Dolby Vision, AV1, Android TV pulito: consigliato |
| Onn 4K Box | ~20 $ | Basta per TV in camera, niente AV1/Dolby Vision |
| Fire TV Stick 4K Max (Fire OS) | ~60 € | Ok, ma Dolby Vision incerto con Jellyfin |
| Google TV Streamer | 169 € | Migliore, ma costoso |

**Attenzione:** i Fire TV Stick nuovi con **Vega OS** non eseguono app Android: l'app Jellyfin ufficiale e lo script non funzionano. Compra solo modelli con Fire OS/Android TV e controlla la confezione.

Telecomando: quello incluso (con CEC accende e spegne anche la TV). Pile incluse.

## Preparazione di una chiavetta
1. Sulla chiavetta: Impostazioni > Info > clicca 7 volte su "Build" > Opzioni sviluppatore > attiva **Debug USB** e **Debug ADB di rete**.
2. Sul PC (stessa rete): `sudo apt install adb`, poi `cp tv.env.example tv.env` e metti l'indirizzo di Jellyfin.
3. `./provision.sh <IP_CHIAVETTA>` (accetta il popup sulla TV).
4. Nell'app inserisci server e utente. Fine.

## Fuori casa con Tailscale
A casa la chiavetta raggiunge il server direttamente in LAN (`JELLYFIN_URL`). Tailscale serve solo se la porti fuori (nonni, vacanza):
1. Con `INSTALL_TAILSCALE=1` lo script apre la pagina Tailscale sul Play Store: installa e accedi con l'account di famiglia (la TV mostra un codice o un QR da approvare dal telefono).
2. Fuori casa, in Jellyfin usa `JELLYFIN_URL_TAILSCALE` come indirizzo del server. Nessuna porta aperta sul router.
3. Sul server Tailscale deve essere attivo. Nella console Tailscale disattiva la scadenza chiave per la chiavetta, cosi' non va riautenticata.

## Server
Sul server abilita la transcodifica Quick Sync in `media-center/docker-compose.yml` (`/dev/dri`) per i file che la chiavetta non decodifica.
