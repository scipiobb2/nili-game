---
title: Release standard, how a web build is published
type: note
status: active
date_added: 2026-12-02
source: _meta/archive/2026-01-sprint-era/docs/release_process.md (ingested 2026-12-02)
---

# Release standard

How a tested commit becomes a playable web build. The workflows are the authority for the
mechanics; this file says how to use them.

## Two workflows

- **CI** (`.github/workflows/ci.yml`) runs on every pull request and every push to `main`.
  It runs the test suite and the tabs-only indentation check. It never deploys.
- **Release** (`.github/workflows/deploy-web.yml`) runs only when a tag matching `v*` is
  pushed. It refuses to run unless CI passed on that exact commit, writes the version from
  the tag into `game/project.godot` (`config/version`), exports the web build and publishes
  it to the `gh-pages` branch, which GitHub Pages serves (`ADR-0005`).

## Releasing

1. CI is green on the commit (`gh run list --limit 3`). If anything changed since, run
   `./game/run_tests.sh` locally too.
2. The working tree is clean, on the commit to release.
3. Tag it with the next version: `git tag vX.Y.Z`. Versions follow SemVer, starting at
   `v0.1.0` for the first playable build: patch for fixes, minor for new levels or
   features, `v1.0.0` when the game is finished (the Steam gate, `ADR-0002`).
4. Push the tag: `git push origin vX.Y.Z`. A plain `git push` does not send tags. A tag push
   is a push, so it needs the owner's yes while the repo is public (core-rule 7).
5. Watch the run (`gh run watch`) until the export and deploy steps pass.
6. Smoke-test the live build (below), then note the version, date and run link in the
   session record.

Never edit `config/version` by hand: the release workflow owns it. The telemetry field
`app_version` reads it (`design/telemetry.md`).

## Smoke test, on the web build

Every result must be the same on every run (core-rule 9).

1. The page loads: hero, walls and goal render; the browser console shows no errors.
2. Each arrow key moves the hero exactly one tile in that direction.
3. Moving into a wall leaves the hero in place and shows the bonk.
4. Reaching the goal shows the win screen.
5. Restart returns the hero, the log and the state to the start.

The list grows with the game: each block that adds something the player sees adds its
check here.

## Rolling back

- Tag the last good commit with a new patch version and push that tag. The release
  workflow republishes it. Re-pushing an old tag does nothing, and the workflow has no
  manual trigger.
- Delete a bad tag so nobody releases it by mistake:
  `git tag -d vX.Y.Z && git push origin :refs/tags/vX.Y.Z` (a push: the owner's yes).
- If `gh-pages` itself is broken, the last good run's `web-export` artifact (kept 7 days)
  holds the files to restore.

## Desktop

No desktop export exists yet. It arrives with the Steam gate (`ADR-0002`), and its tag
pattern and steps are added here then.
