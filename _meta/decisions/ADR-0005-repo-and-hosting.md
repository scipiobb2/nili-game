---
title: ADR-0005 The repo stays public; test builds move to itch.io later
type: decision
status: accepted
date_added: 2026-12-02
---

# ADR-0005: The repo stays public; test builds move to itch.io later

**Decision.** The GitHub repo stays public for now. Test builds keep deploying to GitHub
Pages from it. Once the game has something worth playing, test builds move to itch.io,
and that move is its own block.

**Why.** Public costs nothing and keeps the working Pages deploy. Recordings and locating
details stay out of the repo (core-rule 5), and raw material stays local (core-rule 6), so
privacy does not need a private repo today.

**What it means for pushing.** Core-rule 7 still holds: while the repo is public, each
push needs the owner's yes for that push. `playtests/` stays out of git.

**Alternatives weighed.**
- Private repo on GitHub Team, $4 a month: Pages still serves a public site, so it hides
  the code but not the build.
- itch.io now: free, with draft and password-protected pages. Deferred because there is
  not yet a build worth a page.

**Forecloses.** Nothing. The repo can go private, and builds can move, at any time.

**Reversible?** Yes.

**Source.** Bootstrap block 1.1; the owner chose this on 2026-12-02.
