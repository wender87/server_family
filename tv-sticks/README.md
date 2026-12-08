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

## Server
Con Tailscale (scelta principale) installa Tailscale anche sulla chiavetta dal Play Store e usa l'indirizzo Tailscale del server come `JELLYFIN_URL` per le TV fuori casa (es. seconda casa). Per le TV in casa basta l'IP di rete locale.
Sul server abilita la transcodifica Quick Sync in `media-center/docker-compose.yml` (`/dev/dri`) per i file che la chiavetta non decodifica.
