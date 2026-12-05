# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/navidrome-4?utm_campaign=navidrome)

![Navidrome web player](https://raw.githubusercontent.com/INAPP-Mobile/navidrome/main/assets/navidrome-ui.png)

Navidrome is a self-hosted personal music streaming service — your own Spotify for the music you already own. This template ships Navidrome 0.65.0 (GPL-3.0) pinned by digest as a single service with its database and music library on a persistent volume — no companion database, no setup wizard, and the deploy form has zero fields.

## About Hosting

One click deploys a single Navidrome service with a persistent volume at `/data`. The first boot seeds one tagged sample track into the music folder, so the library has something to scan and play immediately; add your own music to the same folder and hit scan. The first account you create in the web UI becomes the admin — there is no email step and no separate setup wizard. Railway's injected `PORT` is mapped onto Navidrome's `ND_PORT` on every boot, and the public URL is derived from the live domain.

What gets deployed:

- **navidrome** — Navidrome 0.65.0 (single Go binary, SQLite) with volume `/data`

## Why Deploy

- **Your music, your server:** stream FLAC, MP3, Ogg and more from your own library — no subscription, no catalogue gaps, no ads.
- **Zero-fuss start:** no database to wire up, no deploy-form fields — the first boot is already a working music server with a sample track.
- **Plays everywhere:** the web player works in any browser, and the Subsonic API means your phone apps (DSub, play:Sub, Symfonium) connect with the same account.
- **Light on resources:** a single Go binary with an embedded SQLite database — it idles on a few tens of megabytes.

## Common Use Cases

- Stream a personal music collection to your phone and desktop from one place.
- Replace a music subscription for the albums you already own.
- Share a family library with separate accounts and per-user playlists.
- Run a lightweight music server alongside other self-hosted apps on the same Railway project.

## Dependencies for Navidrome Hosting

- The navidrome service with a volume at `/data`, created by the template. A custom domain is optional.

### Deployment Dependencies

| Setting | Value |
|---|---|
| Runtime | Navidrome 0.65.0 (single Go binary on Alpine, SQLite) |
| Plan | Hobby; one service |
| Port | Railway's injected `PORT`, mapped onto `ND_PORT` on every boot (default 4533) |
| Persistence | One Railway volume at `/data` |
| Healthcheck | `/app/` (login page, unauthenticated 200) |

| Variable | Value | Notes |
|---|---|---|
| `PORT` | _(injected by Railway)_ | Mapped onto `ND_PORT` on every boot |
| `RAILWAY_PUBLIC_DOMAIN` | _(derived at boot)_ | `ND_BASEURL` is re-derived from it on every boot |
| `ND_MUSICFOLDER` | `/data/music` | Baked in the image; lives under the single data volume |
| `ND_DATAFOLDER` | `/data` | Baked in the image; config, database, cache, playlists |

Optional upstream knobs: `ND_SESSIONTIMEOUT` (default `24h`), `ND_ENABLETRANSCODINGCONFIG` (default `false` — the image ships ffmpeg + mpv, so transcoding profiles work when enabled), `ND_SCAN_SCHEDULE` (default `@every 1h`), `ND_LOGLEVEL` (default `info`).
