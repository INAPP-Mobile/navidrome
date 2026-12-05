#!/bin/sh
# Navidrome Railway entrypoint (runs as root; upstream image is Alpine).
#
# 1. Map Railway's injected PORT onto ND_PORT. Navidrome never reads
#    PORT itself — its config key is `port` (default 4533) with the ND_
#    env prefix, so the wrapper must do the translation on every boot.
# 2. Derive ND_BASEURL from the Railway public domain when unset, so
#    absolute URLs (Subsonic responses, share links) use the real origin.
# 3. Create the volume dirs and seed one tagged sample track into the
#    music folder on first boot, so a fresh deploy has a library with
#    something to scan and play. The marker file keeps the seed from
#    reappearing after the user deletes it.
# 4. Exec the upstream binary exactly as the upstream image does.
set -eu

export ND_PORT="${PORT:-4533}"

if [ -z "${ND_BASEURL:-}" ] && [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  export ND_BASEURL="https://${RAILWAY_PUBLIC_DOMAIN}"
fi

mkdir -p /data/music

if [ ! -f /data/music/.seeded ]; then
  cp /app/sample.mp3 "/data/music/Navidrome Demo - Sample Track.mp3" 2>/dev/null || true
  touch /data/music/.seeded
fi

# Data dirs live under /data (volume): navidrome.toml, navidrome.db,
# cache, playlists, and the music folder at /data/music.
exec /app/navidrome "$@"
