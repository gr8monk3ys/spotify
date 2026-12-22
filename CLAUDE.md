# spotify

## How we work

`.claude/settings.json` loads four plugins from the `lorenzos-claude-code`
marketplace (gr8monk3ys/skills), in every clone and every cloud session. Use
them every time, not only when one happens to trigger:

- **Matt Pocock's skills** (`mattpocock-skills`) for the engineering process:
  `grilling` before building something new, `tdd` for any behaviour change,
  `diagnosing-bugs` for bugs, `code-review` before calling work done and `pr`
  for the PR body. Prefer them over overlapping skills from other plugins.
- **Impeccable** for any UI, layout, styling or on-screen copy: run
  `/impeccable critique` or `/impeccable audit` on it before you're done.
- **Ponytail** is always on: the simplest code that works, no unrequested
  abstractions or dependencies. Run `ponytail-review` on the diff before
  opening a PR and cut what the task didn't need. Simplest correct fix at the
  root cause, not the smallest diff.
- **Corrections become checks:** a mistake corrected twice becomes a lint,
  type or test whose error names the fix; delete the prose once it lands.
  `scripts/agent_ratchet.py` fails any new suppression or uncited TODO.
- **Plan first:** anything bigger than a quick fix starts as a one-page plan
  in `docs/plans/` (skill `plan-first`), then a fresh context builds from it.
- **Prove it:** a failing test first, `./scripts/verify` green, and the change
  seen running, with desktop and phone screenshots for UI (skill `prove-it`).
  Set up what is missing yourself; stop only for a credential, API key or device.
- **Merging:** a green PR merges itself through the merge gate once
  `./scripts/verify` is green and the Claude review passed its head. Register
  the repo in orchestrator's `repos.yml` with `allow_reviewed: true`.
- **Point of view:** if the project has a UI, `DESIGN.md` says what it looks
  like and what it refuses to look like; read it before styling anything.
- **Secrets:** `.claude/settings.json` denies reading `.env` files and keys
  (examples and templates stay readable). Ask for a value; never work around
  the rule with a shell command.
- **Personal notes** go in `CLAUDE.local.md` (gitignored).
- **Tests:** `./scripts/verify` is the one gate: `make check` (ruff lint and
  format check, mypy, pytest), the same steps as CI's lint, type-check and
  test jobs. A hook runs it before a session can finish and won't let it end
  while it fails. Never skip, weaken or delete a test to get it green.

## Agent skills

### Issue tracker

GitHub Issues on `gr8monk3ys/spotify`, via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical roles, label string equal to role name. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Media fleet: the join is alive, the engines are frozen (2026-08-30)

Five repos fed the cross-platform join; the keep-alive review measured cost
(tracked Python) against rows actually delivered into `~/.music`, `~/.movies`,
`~/.books`:

| repo | cost | delivered | call |
|---|---|---|---|
| spotify | 19,455 | 1,736 albums + 172 discoveries | **invest** — public, live CI, spine of the join |
| letterboxd | 30,098 | 1,633 films + 831 watchlist | data leg only; review + follow engines frozen |
| goodreads | 7,520 | 1,063 books (78 read) | export only |
| discogs | 10,379 | 147 rows | export only — worst ratio, irreplaceable rows |
| rym | 3,522 | **0 rows, ever** | **retired + archived** |

**Do not re-grow the review engine.** The ~7,300 lines of letterboxd
review/tone/campaign/follow code and goodreads `post-reviews` stay in their
repos but are unwired from `media_sync.sh`. 34 posted AI reviews drew 0 likes —
and so did the account's own reviews, so this does not condemn the AI; it means
the account has no audience and **volume buys nothing**. Aim at
representativeness (118 films rated ≥4.5 with no review), never coverage.

This deliberately sacrifices "good-looking accounts", one of the four stated
purposes, because it is the only one with a measurement and the measurement is
zero. Portfolio, personal utility and enjoyment are untouched.

RYM was never in `repos.yml` — which is *why* it never ran: no loop ever fed it,
so its hand-rating queue sat at `rated 0 / queued 1633` from the day it was
built. It could not have been fixed by registering it, either (orchestrator #39,
closed): RateYourMusic prohibits automated access and names `ClaudeBot` in its
robots.txt, so `rym` could never carry a `data_refresh` loop. Hand-feeding was
the only path in, and it was never once used. `~/.music/rym.json` is set aside as `rym.json.retired-2026-08-30`.
Reversible: `gh repo unarchive gr8monk3ys/rym` + revert the sync-script commit.

_Moved here from `~/code/CLAUDE.md` on 2026-09-01; the same section lives in spotify, letterboxd, goodreads and discogs. It survived only on the `local-wip/2026-07-27` branches and was restored from there on 2026-09-13._
