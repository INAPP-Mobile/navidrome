# Navidrome

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/navidrome-4?utm_campaign=navidrome)

![Navidrome web player](assets/navidrome-ui.png)
*Screenshot: upstream Navidrome repository (`.github/screenshots/ss-desktop-player.png`), GPL-3.0.*

Navidrome is a self-hosted personal music streaming service — your own Spotify for the music you already own. It reads your audio files, indexes them into a browsable library with artists, albums and playlists, and streams them to any browser or Subsonic-compatible app (play:Sub, DSub, Ultrasonic, Symfonium and more). This template ships Navidrome 0.65.0 (GPL-3.0) pinned by digest as a single service with its database and music library on a persistent volume — no companion database, no setup wizard, no deploy-form fields.

## Source Repository

[https://github.com/INAPP-Mobile/navidrome](https://github.com/INAPP-Mobile/navidrome)

## Deploy and Host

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

## Configuration

The deploy form has no fields. Everything is baked in or derived at boot:

| Variable | Value | Notes |
|---|---|---|
| `PORT` | _(injected by Railway)_ | Mapped onto `ND_PORT` on every boot |
| `RAILWAY_PUBLIC_DOMAIN` | _(derived at boot)_ | `ND_BASEURL` is re-derived from it on every boot |
| `ND_MUSICFOLDER` | `/data/music` | Baked in the image; lives under the single data volume |
| `ND_DATAFOLDER` | `/data` | Baked in the image; config, database, cache, playlists |
| `ND_CONFIGFILE` | `/data/navidrome.toml` | Baked in the image; created on first boot |

Optional upstream knobs (see [Navidrome configuration options](https://www.navidrome.org/docs/usage/configuration-options/)): `ND_SESSIONTIMEOUT` (default `24h`), `ND_ENABLETRANSCODINGCONFIG` (default `false` — the image ships ffmpeg + mpv, so transcoding profiles work when enabled), `ND_SCAN_SCHEDULE` (default `@every 1h`), `ND_LOGLEVEL` (default `info`).

### Deployment Dependencies

- One Railway service (`navidrome`) with a volume at `/data`, created by the template. A custom domain is optional.
- Hobby plan is enough: the binary idles on a few tens of MB of RAM and a fraction of a vCPU; transcoding a track briefly uses more CPU.
- Healthcheck is `/app/` (the login page, unauthenticated 200).
