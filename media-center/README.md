# Media center di famiglia

Jellyfin con transcodifica hardware Intel Quick Sync (N100/N150) e accesso remoto.

| Servizio | Ruolo | Quando è attivo |
|---|---|---|
| **Jellyfin** | media center (film, serie, musica) | sempre |
| **Tailscale** | accesso da fuori casa, VPN privata, **nessuna porta aperta** sul router | sempre (via predefinita) |
| **DuckDNS + Caddy + fail2ban** | indirizzo pubblico HTTPS tipo `famiglia.duckdns.org` | solo con `--profile ddns` |

Percorsi sul server (Debian 13 + Docker Compose): questa cartella in `/opt/stack/jellyfin/`, contenuti in `/srv/media/{film,serie,musica}` (dataset ZFS).

## 1. Installazione base (Tailscale)

```bash
sudo mkdir -p /opt/stack && sudo chown $USER /opt/stack
git clone https://github.com/wender87/server_family /opt/stack/server_family
cd /opt/stack/server_family/media-center
cp .env.example .env
nano .env
```

Nel `.env`:
- `PUID`/`PGID`: output di `id`.
- `RENDER_GID`: `getent group render | cut -d: -f3` (serve a Quick Sync).
- `TS_AUTHKEY`: da <https://login.tailscale.com/admin/settings/keys> → *Generate auth key*.

```bash
docker compose up -d
docker compose ps
```

Verifica che il server compaia nella lista dei dispositivi su <https://login.tailscale.com/admin/machines>.

## 2. Jellyfin

1. In casa apri `http://IP-DEL-SERVER:8096` e completa la procedura guidata. Librerie da `/media/film`, `/media/serie`, `/media/musica`.
2. **Dashboard → Riproduzione → Transcodifica**: accelerazione hardware *Intel QuickSync (QSV)*, dispositivo `/dev/dri/renderD128`. Abilita HEVC e AV1 dove proposto.
3. Verifica che il driver funzioni: `docker exec jellyfin /usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128`
4. Un utente per ogni familiare, **senza** permessi di amministratore e con password robusta. L'admin usalo solo in casa.

## 3. Accesso da fuori casa con Tailscale

Su ogni telefono/PC/TV di famiglia: installa l'app Tailscale e accedi (o invita la persona nella tua tailnet da <https://login.tailscale.com/admin/users>). Poi usa l'app Jellyfin con indirizzo `http://server-casa:8096` (o l'IP `100.x.y.z` del server).

Se una Smart TV non supporta Tailscale: usa uno streamer che lo supporta (Fire TV, Android/Google TV) oppure il profilo DuckDNS qui sotto.

## 4. Opzionale: indirizzo pubblico con DuckDNS (`--profile ddns`)

Apre la porta 443 sul router. Usalo solo se serve davvero.

**Prima di tutto controlla il CGNAT** (se c'è, nessun DDNS funziona):

```bash
./scripts/check-cgnat.sh <IP_WAN_DEL_ROUTER>
```

Poi:
1. Su <https://www.duckdns.org> crea un sottodominio e copia il token.
2. Compila `DUCKDNS_SUBDOMAIN`, `DUCKDNS_TOKEN`, `ACME_EMAIL` nel `.env`.
3. `docker compose --profile ddns up -d` e `docker logs duckdns` (deve dire che l'IP è aggiornato).
4. Router: inoltra **443 TCP** e **80 TCP** (solo certificati) verso il server, che deve avere IP fisso. **Non** inoltrare la 8096.
5. In Jellyfin, **Dashboard → Rete → Proxy noti**: inserisci `caddy`, così fail2ban vede l'IP reale.
6. Controllo periodico: `0 * * * * /opt/stack/server_family/media-center/scripts/check-ddns.sh >> /var/log/check-ddns.log 2>&1` (se il router non fa NAT loopback il controllo HTTPS da casa può fallire anche se da fuori funziona).

fail2ban banna per 1 ora chi sbaglia 5 volte la password in 10 minuti: `docker exec fail2ban fail2ban-client status jellyfin`.

## 5. Aggiornamenti

```bash
docker compose pull && docker compose up -d && docker image prune -f
```
(aggiungi `--profile ddns` se lo usi)

## Sicurezza in breve

- Predefinito: nessuna porta aperta verso Internet, accesso solo dai dispositivi nella tua tailnet.
- Niente admin usato da remoto, password robuste per tutti.
- `.env` contiene chiavi (Tailscale, DuckDNS): non va mai committato (è in `.gitignore`).
