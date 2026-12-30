# SpotifyForge

Sorts your Spotify Liked Songs into genre playlists and puts each one in an order
that flows. A command line tool, and an MCP server so an assistant can do it with
you.

![Eight playlist covers drawn by the tool: jazz fusion, city pop, dungeon synth, italo disco, 70s spiritual jazz, rock en espanol, 90s shoegaze and bossa nova, each in its own colours](docs/covers.webp)

I wrote it for my own 3,001 liked songs, which became 221 playlists. The covers are
drawn by `curate covers`. A genre always gets the same colours.

The hard part was knowing when two songs are the same song. The first playlist it
ever made held "Lamento Boliviano" twice, the album cut and the remaster.
Collapsing those took out 377 duplicates, 12.5% of the library. The rules came from
what went wrong:

| These two | Count as |
|---|---|
| `Bocanada` and `Bocanada - Remasterizado 2007` | one song |
| `四面道歌` and `四面道歌 - 2019 Remastering` | one song |
| `Song` and `Song (Reprise)` | two songs |
| `Song` and `Song (Part 2)` | two songs |
| `Song` and `Song (Live)` | one song, like it or not |

## Quick start

You need Python 3.11 or newer, [`uv`](https://docs.astral.sh/uv/) and a Spotify app
from the [developer dashboard](https://developer.spotify.com/dashboard). Register
`http://127.0.0.1:8000/api/auth/callback` on it as a redirect URI. Nothing listens
there; you paste the address your browser lands on.

```bash
git clone https://github.com/gr8monk3ys/spotify.git
cd spotify
uv sync --all-extras
cp .env.example .env                       # then edit it, see below
uv run spotifyforge auth login

uv run spotifyforge curate plan            # preview; writes nothing
uv run spotifyforge curate forge --limit 5 --private
```

In `.env`, set your app's client ID and secret, and change
`SPOTIFYFORGE_SPOTIFY_REDIRECT_URI` to the address you registered. The example file
says `localhost`, which Spotify
[no longer accepts](https://developer.spotify.com/documentation/web-api/concepts/redirect_uri).

`forge` makes public playlists unless you pass `--private`. Run it again to make the
next batch. Tokens go to the OS keyring.

## What it does

- **Genres.** Spotify tags artists, never songs, so a song takes the genres of its
  main artist. Taking them from guests too put a Rico Nasty song on an acid techno
  playlist.
- **Order.** By key and tempo where they are known, otherwise from the familiar
  songs down to the deep cuts and back. The same artist twice in a row is avoided
  before anything else.
- **Upkeep.** `curate reflow` puts existing playlists in a new order without changing
  their links. `playlist deduplicate` cleans up any playlist you own.
- **History.** Spotify remembers your last 50 plays. `history sync` keeps the rest,
  on your disk.
- **Pages.** `export page` and `export wrapped` write your library or your play log
  as one HTML file that fetches nothing.
- **Shows.** `discover shows` lists concerts near you by artists you play.

## With an assistant

`spotifyforge mcp` serves the same code over stdio, with the login you already have.
Claude Code finds it through the [`.mcp.json`](.mcp.json) here. For another client
the command is `uv run spotifyforge mcp`, run from this directory.

"Make me a 25-track late-night jazz fusion playlist from my liked songs" becomes
three calls: read the genres, pick the songs, create the playlist in order.

Playlist names and song titles are written by strangers, and a model reads them. So
playlists it creates are always private, it can only change playlists you own, and
the bulk commands are not offered to it at all.

<details>
<summary>The 15 tools</summary>

| Tool | What it does |
|---|---|
| `liked_genres` | Genres across your liked songs, with counts |
| `search_liked` | Liked songs by genre, artist, title or year, with BPM and key where known |
| `records_vs_streams` | The Discogs collection and wantlist against liked songs and plays |
| `create_playlist` | Create a private playlist from chosen tracks, sequenced by key and tempo |
| `list_playlists`, `get_playlist` | Read your playlists |
| `deduplicate_playlist` | Remove repeated tracks from one of your own playlists |
| `plan_catalogue_preview` | The genre catalogue `curate plan` would show |
| `audience_stats` | Follower counts for the account and each owned playlist |
| `top_tracks`, `recently_played` | What Spotify itself reports |
| `listening_history` | Plays counted from the local log `history sync` keeps |
| `playlist_usage_report` | Which of your own playlists were played, and how many never were |
| `upcoming_shows` | Concerts near home by the artists you play most, from Ticketmaster |
| `liked_vs_played_report` | Songs you play but have not liked, and liked songs no record has heard |

</details>

## Limits

- Spotify closed its tempo and key data to new apps. Both come from elsewhere, and
  key was found for about half of my library.
- There is no scheduler. Run what you want on a timer from cron.
- It is built for one person's account at a time. There is no hosted version.

## Reference

<details>
<summary>The commands</summary>

```bash
spotifyforge curate plan                 # preview the catalogue; writes nothing
spotifyforge curate forge --limit 25     # create the next 25; re-run to continue
spotifyforge curate features             # fetch tempo/key by ISRC, cached on disk
spotifyforge curate genres               # genres for artists Spotify left untagged
spotifyforge curate reflow --harmonic    # re-sequence in place, URLs preserved
spotifyforge curate curators             # people whose public playlists overlap yours

spotifyforge playlist list
spotifyforge playlist deduplicate <playlist_id>
spotifyforge playlist export <playlist_id> -f csv -o tracks.csv
spotifyforge discover deep-cuts <artist_id> --threshold 25
spotifyforge discover shows --days 60    # concerts near home by artists you play (Ticketmaster)

spotifyforge history sync                # append recent plays to a local log (run hourly)
spotifyforge history show --days 30      # what you actually played
spotifyforge history playlists           # which of your own playlists you play
spotifyforge history likes               # played but not liked; liked but not heard lately

# Other platforms (shared files in MUSIC_DIR, default ~/.music)
spotifyforge export library                         # Write ~/.music/music-library.json for discogs
spotifyforge export page --out taste.html           # One self-contained HTML page of your library
spotifyforge export wrapped --out wrapped.html      # Your own Wrapped from the log (local only)
spotifyforge library save --from-discogs            # Dry run: Discogs collection -> Spotify saved albums
spotifyforge library save --from-discogs --apply    # Save the unambiguous matches (needs a re-login once)
spotifyforge library records                        # Discogs shelves vs liked songs and plays (read-only)
spotifyforge library soundtracks                    # Dry run: soundtracks of films rated 4.5+ on Letterboxd
spotifyforge library soundtracks --apply            # Write them to one private playlist
```

The groups are `auth`, `playlist`, `discover`, `curate`, `history`, `export`,
`library` and `config`; `spotifyforge <group> --help` lists the rest. The bulk
`curate` commands skip work already done.

`curate curators` is read-only on purpose: auto-following listeners for
follow-backs is the engagement pattern Spotify's rules prohibit.
`curate follow-artists` does follow, but only artists your own liked songs already
point at, and it is a dry run until you pass `--apply`.

`--exclusive` files a song under its rarest genre only, for fewer and sharper
playlists.

</details>

<details>
<summary>Where tempo and key come from</summary>

Spotify withdrew `GET /v1/audio-features` for new apps, so tempo and key come
from Deezer and AcousticBrainz, looked up by ISRC (`core/audio_features.py`).
On my library that covered key for 52% of recordings, enough for 97 of the
221 playlists to be sequenced by Camelot-wheel key distance; the rest fall
back to a popularity arc. Same-artist separation always outranks harmony.

Tempo had a bigger hole: only 62% of my 2,665 unique liked songs had a BPM.
Deezer answers 0 for much of its recent catalogue, AcousticBrainz stopped
collecting in 2022, and 172 tracks Deezer did know had been cached as misses
because its quota error arrives as HTTP 200. With the optional `tempo` extra
(`pip install 'spotifyforge[tempo]'`, numpy and soundfile), `curate features`
estimates the rest from Deezer's 30-second previews (`core/tempo.py`); on 200
held-out songs with a known BPM the estimate lands within 3 BPM 64.5% of the
time and within an octave 79%. Coverage is now 96.8%, 728 of it estimated.
Half and double time count as the same pulse when sequencing, since even
Deezer and AcousticBrainz disagree by an octave on 8% of songs.

</details>

<details>
<summary>Artists Spotify never tagged</summary>

Spotify also leaves a lot of artists with no genres at all: 753 of my 2,662
unique liked songs had nowhere to go but a "beyond genre" playlist.
`curate genres` asks MusicBrainz about those artists (`core/genre_fallback.py`),
finding each one by the ISRC of a liked song rather than by name, so "Part
Time" never inherits the tags of some other act called Part Time. A tag is
only accepted as a genre if Spotify already uses it elsewhere in the library,
which keeps one vocabulary and filters out "seen live". That placed 424 of
the 753; the other 329 stay unclassified rather than guessed.

</details>

<details>
<summary>Keeping a listening history</summary>

Spotify offers no way to get older plays back, so the log in
`~/.spotifyforge/listening_history.jsonl` is the only history there is. Fifty plays
is about two and a half hours of music; hourly is enough:

```cron
0 * * * *  cd /path/to/spotify && uv run spotifyforge history sync
```

A run that finds all 50 plays are new says so, because it cannot know whether a 51st
was missed, and records the possible gap in `listening_history.gaps.jsonl` beside the
log.

</details>

<details>
<summary>The two pages</summary>

`export page` writes your library as a single HTML file: a table of your
busiest genres against the decades the songs came out, a second table of
genres against the year you liked each song (with songs that arrived in one
bulk import set aside, since their date is the import's), then the artists and
albums you have liked most of, and a note on how it was counted. It is a
summary, with no track list and no play history. The file fetches nothing when
opened (its three fonts are embedded), so it works from disk, by email or on
any host, in light and dark and on a phone. The command only writes the file;
publishing it is up to you. The look follows my own site's design system; see
`DESIGN.md`.

`export wrapped` writes a second page in the same style from the listening log:
top songs, artists and albums, the hours and weekdays you listen, where plays
start, and songs played hard then dropped. It says when the log starts and
flags every possible gap `history sync` recorded. Unlike the taste page it holds
play history, so treat it as private: the default `wrapped.html` is ignored by
git and the command publishes nothing.

</details>

<details>
<summary>Concerts</summary>

`discover shows` needs a free Ticketmaster key
(`SPOTIFYFORGE_TICKETMASTER_API_KEY`, from developer.ticketmaster.com) and a
home (`SPOTIFYFORGE_HOME_LOCATION`, "lat,long" or a city, with
`SPOTIFYFORGE_HOME_RADIUS_MILES`). It checks your top artists over all three
Spotify time ranges, plus anyone the local log shows you playing, and only
takes a Ticketmaster act when it links to that Spotify artist or is the one
act with that exact name. Name-only matches are flagged, and names several
acts share are listed rather than guessed.

</details>

<details>
<summary>Settings, files and layout</summary>

Settings are `SPOTIFYFORGE_*` environment variables or `.env`; [`.env.example`](.env.example) lists them all. `SPOTIFYFORGE_MUSIC_DIR` (or `MUSIC_DIR`, default `~/.music`) is the shared directory `export library` writes `music-library.json` to. [media-core](https://github.com/gr8monk3ys/media-core) defines that file.

There is no database. Tokens live in the OS keyring; everything else is a handful of JSON files in `~/.spotifyforge`.

```
spotifyforge/
├── cli/           Typer app; one module per command group, helpers in _shared.py
├── core/          curation, audio_features, discovery, playlist_manager, stats
├── auth/          Spotify OAuth, keyring token store, the logged-in session
└── mcp_server.py  the MCP tools, over the same core as the CLI
tests/fake_spotify.py   the in-memory Spotify API the whole suite runs against
```

</details>

## Development

```bash
make check    # ruff, mypy, pytest
```

The tests need no network and no account. `tests/fake_spotify.py` is a Spotify Web
API that lives in memory, so the real client builds every request and parses every
reply. It rejects any token it did not issue, which is how login and refresh get
tested. `tests/test_core/test_curation.py` records the decisions that came out of
real data.

## Licence

[GPL-3.0](LICENSE). Made by [Lorenzo Scaturchio](https://lscaturchio.xyz).
