# Navidrome — Railway wrapper
#
# Upstream: navidrome/navidrome v0.65.0 (GPL-3.0), 25,177 stars.
# Pinned by manifest-list digest (amd64 sha256:318fc74c90d9483804c937c1e7c3481430f5e55f737026677413dc2f9183c975,
# arm64 sha256:a04f8142fd13ad2acbecfd2245734622822a3195b41ed40248e254f17c39f3ac).
# Digest-only FROM (no tag): Railpack fails to detect a Dockerfile whose
# FROM carries both a tag and a digest, so the digest-only form is required
# for redeploys to keep building.
#
# WHY A PLAIN WRAP, NOT A RE-BASE: the upstream image is Alpine 3.22.8
# with a shell, curl, ffmpeg, mpv and sqlite — it already runs as root
# (no USER set), so Railway's root-owned volumes are writable as-is and
# the entrypoint can stay a plain shell script.
#
# Ports: Navidrome does NOT read Railway's injected PORT — it listens on
# ND_PORT (viper env prefix ND_, conf/configuration.go, default 4533).
# The entrypoint sets ND_PORT=$PORT on every boot, never hardcodes it.
#
# Data: upstream defaults are ND_DATAFOLDER=/data (config file, SQLite
# database, cache, playlists) and ND_MUSICFOLDER=/music. Railway allows
# ONE volume per service, so the music folder is redirected under the
# data volume: ND_MUSICFOLDER=/data/music. The entrypoint seeds one
# tagged sample track there on first boot so a fresh deploy has something
# to scan and play; user music goes in the same folder (or they point
# ND_MUSICFOLDER elsewhere and attach their own storage).
#
# BaseURL: Navidrome generates absolute URLs (Subsonic responses, share
# links, the web player) from ND_BASEURL. The entrypoint derives it from
# RAILWAY_PUBLIC_DOMAIN when unset; the domain only exists after the
# first deploy, so it is resolved on every boot, not baked at build time.
#
# Transcoding: the image ships ffmpeg + mpv, so Navidrome's optional
# transcoding profiles work out of the box; none is enabled by default
# (ND_ENABLETRANSCODINGCONFIG=false upstream default) and direct play
# needs no transcoding.
#
# No Docker HEALTHCHECK: the Alpine base has curl, but Railway's external
# healthcheckPath /app/ (the login page, unauthenticated 200) is the probe.
# NOTE: "/" 302-redirects to /app/ and Railway's healthcheck does not follow
# redirects, so "/" as the probe marks a healthy deploy FAILED.

# Navidrome v0.65.0
FROM docker.io/navidrome/navidrome@sha256:9e53a54af883627d7c4ca54a7a11c804e4b89844544eb715656fa93badce0ce4

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/navidrome"

# Music lives under the single data volume (see header comment).
ENV ND_MUSICFOLDER=/data/music \
    ND_DATAFOLDER=/data \
    ND_CONFIGFILE=/data/navidrome.toml

COPY entrypoint.sh /entrypoint.sh
COPY sample.mp3 /app/sample.mp3
RUN chmod +x /entrypoint.sh

EXPOSE 4533

ENTRYPOINT ["/entrypoint.sh"]
