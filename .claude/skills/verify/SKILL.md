---
name: verify
description: Installs SpotifyForge, runs the CLI and performs an MCP stdio handshake with `spotifyforge mcp`, checking that the server lists its 15 tools. Needs no Spotify credentials.
---

# Verify SpotifyForge

Neither check talks to Spotify, so no `.env` or login is needed.

1. Install: `uv sync --frozen --all-extras`
2. CLI starts:

   ```bash
   uv run spotifyforge --version
   # SpotifyForge version 0.1.0
   ```

3. MCP server answers over stdio (it exits when stdin closes, so there is nothing to stop):

   ```bash
   printf '%s\n' \
     '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"verify","version":"0"}}}' \
     '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
     '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
     | uv run spotifyforge mcp \
     | jq -c 'if .id==1 then .result.serverInfo else [.result.tools[].name] end'
   # {"name":"spotifyforge","version":""}
   # ["liked_genres","search_liked","records_vs_streams","list_playlists","get_playlist","create_playlist","deduplicate_playlist","plan_catalogue_preview","audience_stats","top_tracks","recently_played","listening_history","playlist_usage_report","upcoming_shows","liked_vs_played_report"]
   ```

   A tool you added or renamed must appear in that list.

Anything that calls Spotify (`auth login`, `curate`, `playlist`, calling an MCP tool) needs `SPOTIFYFORGE_SPOTIFY_CLIENT_ID` and `SPOTIFYFORGE_SPOTIFY_CLIENT_SECRET` in `.env` and a completed `uv run spotifyforge auth login`. Those paths are covered offline by `make test`, which runs the real client against `tests/fake_spotify.py`.
