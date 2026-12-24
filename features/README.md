# Feature map

Run from the repo root after `uv sync --frozen --all-extras`. No check talks to Spotify.

| Feature | Check | Expect |
|---|---|---|
| CLI | `uv run spotifyforge --version` | `SpotifyForge version 0.1.0` |
| MCP server over stdio | step 3 of `.claude/skills/verify/SKILL.md` | `spotifyforge` and a list of 15 tools |
| Local listening history | `D=$(mktemp -d); echo "{\"played_at\":\"$(date -u +%FT%T+00:00)\",\"track_id\":\"t1\",\"name\":\"Song\",\"artists\":[\"Band\"],\"artist_ids\":[],\"album\":\"LP\",\"album_id\":null,\"duration_ms\":180000}" > $D/listening_history.jsonl; SPOTIFYFORGE_DATA_DIR=$D uv run spotifyforge history show` | `Plays: 1`, `Listening time: 0h 3m`, `Song` by `Band` |
| Curate playlists (against the fake Spotify) | `uv run pytest tests/test_core/test_curation.py -q` | all pass |
| Taste page and Wrapped | `uv run pytest tests/test_core/test_taste_page.py tests/test_core/test_wrapped.py -q` | all pass |
