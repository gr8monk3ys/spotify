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

3. MCP server answers over stdio. Use the SDK's client: piping raw JSON-RPC into
   the server closes stdin early and sometimes drops the `tools/list` reply.

   ```bash
   uv run python - <<'PY'
   import asyncio

   from mcp import ClientSession, StdioServerParameters
   from mcp.client.stdio import stdio_client


   async def main():
       server = StdioServerParameters(command="spotifyforge", args=["mcp"])
       async with stdio_client(server) as streams, ClientSession(*streams) as s:
           print((await s.initialize()).server_info.name)
           print([t.name for t in (await s.list_tools()).tools])


   asyncio.run(main())
   PY
   # spotifyforge
   # ['liked_genres', 'search_liked', 'records_vs_streams', 'list_playlists', 'get_playlist', 'create_playlist', 'deduplicate_playlist', 'plan_catalogue_preview', 'audience_stats', 'top_tracks', 'recently_played', 'listening_history', 'playlist_usage_report', 'upcoming_shows', 'liked_vs_played_report']
   ```

   A tool you added or renamed must appear in that list.

Anything that calls Spotify (`auth login`, `curate`, `playlist`, calling an MCP tool) needs `SPOTIFYFORGE_SPOTIFY_CLIENT_ID` and `SPOTIFYFORGE_SPOTIFY_CLIENT_SECRET` in `.env` and a completed `uv run spotifyforge auth login`. Those paths are covered offline by `make test`, which runs the real client against `tests/fake_spotify.py`.
