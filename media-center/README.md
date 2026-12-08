# Media center di famiglia

Jellyfin raggiungibile da casa e da fuori, con:

- **Jellyfin**: il media center (film, serie, musica, foto). App per Smart TV, Android/iOS, browser.
- **DuckDNS**: nome gratuito tipo `famiglia.duckdns.org` che **non scade** e non chiede conferme. Il container aggiorna l'IP ogni 5 minuti.
- **Caddy**: HTTPS automatico con Let's Encrypt. Da Internet si entra solo da qui (porta 443).
- **fail2ban**: blocca per 1 ora un IP che sbaglia la password 5 volte in 10 minuti.

## 0. Prima di tutto: controlla il CGNAT

Con il CGNAT (comune su FWA e su alcune fibre) nessun DDNS funziona. Leggi l'IP WAN nella pagina di stato del router e lancia:

```bash
./scripts/check-cgnat.sh <IP_WAN_DEL_ROUTER>
```

Se dice che sei dietro CGNAT, chiedi al provider un IP pubblico (spesso gratis o pochi euro) oppure usa Tailscale.

## 1. Requisiti

- Linux (Ubuntu Server / Debian) con Docker e il plugin compose: `curl -fsSL https://get.docker.com | sh`
- Una cartella con i contenuti, ad esempio `/srv/media/{film,serie,musica,foto}`

## 2. DuckDNS

1. Vai su <https://www.duckdns.org>, accedi (Google/GitHub) e crea un sottodominio.
2. Copia il **token** in alto nella pagina.

## 3. Configurazione

```bash
cd media-center
cp .env.example .env
nano .env        # sottodominio, token, email, MEDIA_PATH, PUID/PGID (comando: id)
docker compose up -d
docker logs duckdns   # deve dire "Your IP was updated"
```

## 4. Router

Inoltra (port forwarding) verso l'IP del server:

| Porta esterna | Porta interna | Perché |
|---|---|---|
| 443 TCP | 443 | Accesso HTTPS a Jellyfin |
| 80 TCP | 80 | Solo per ottenere/rinnovare il certificato |

**Non** inoltrare la 8096: serve solo in casa. Dai al server un IP fisso (prenotazione DHCP sul router).

## 5. Jellyfin

1. In casa apri `http://IP-DEL-SERVER:8096` e completa la procedura guidata. Aggiungi le librerie da `/media/...`.
2. **Dashboard → Rete → Proxy noti**: inserisci `caddy`. Così Jellyfin vede l'IP reale di chi si collega e fail2ban funziona.
3. Crea un utente per ogni familiare **senza** permessi di amministratore e con password robusta. L'admin usalo solo in casa.
4. Da fuori: `https://<sottodominio>.duckdns.org`.

### Transcodifica hardware (consigliata su Intel N100 e simili)

Nel `docker-compose.yml` togli il commento al blocco `devices`/`group_add` di Jellyfin, metti `RENDER_GID` nel `.env`, poi in **Dashboard → Riproduzione → Transcodifica** scegli *Intel QuickSync (QSV)* o *VAAPI*.

## 6. Controllo automatico

`scripts/check-ddns.sh` verifica che il dominio punti all'IP attuale e che l'HTTPS risponda. Per lanciarlo ogni ora:

```bash
crontab -e
0 * * * * /percorso/server_family/media-center/scripts/check-ddns.sh >> /var/log/check-ddns.log 2>&1
```

Nota: se il router non supporta il "NAT loopback", il controllo HTTPS dall'interno può fallire anche se da fuori funziona. Provalo dal telefono in 4G.

## 7. Aggiornamenti

```bash
docker compose pull && docker compose up -d && docker image prune -f
```

## Sicurezza in breve

- Solo la 443 (e la 80 per i certificati) è aperta verso Internet, sempre in HTTPS.
- Niente admin usato da remoto, password robuste per tutti.
- fail2ban blocca i tentativi ripetuti. Vedi i ban con `docker exec fail2ban fail2ban-client status jellyfin`.
- Il file `.env` contiene il token DuckDNS: non va mai committato (è già in `.gitignore`).
