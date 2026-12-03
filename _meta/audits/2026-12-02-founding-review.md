# Nili game — founding review

Date: 2026-12-02. Author: Claude (Opus 5.5), from the sources listed at the end.
Status: final. The owner's answers are at the end; where they differ from a finding, the answer wins.

## What exists

| Source | What it is | State |
|---|---|---|
| `~/PycharmProjects/nili-game` | Godot 4.5 repo, public on GitHub (`scipiobb2/nili-game`), web build live on GitHub Pages | 88 commits, 2025-12-24 to 2026-01-25. Sprint 1 closed. |
| Drive export `Nili game/` (22 docx) | Vision, framework search, ChatGPT and Gemini reports, TPM spec, upstream spec, backlog, sprint prompts, setup notes | Written 2025-12 to 2026-01 |
| Drive export `Planning agent/` (8 docx) | A five-stage planning pipeline of system prompts | General; the run log is from another project |
| Drive export `Coding Agent/` (44 files) | The DDD (Documentation-Driven Development) guide, research reports, role prompts | General |

### What the game does today

- One fixed demo level. The hero moves one tile per arrow or WASD key. Walls block.
- An action log prints each move, including blocked ones. A "bonk" animation plays on a blocked move.
- Reaching the goal shows a win overlay. Restart resets the level.
- No art or sound assets. No recorder, no blocks, no code view, no levels list, no save.

### What it cost

- About 550 lines of game GDScript, 640 lines of tests and test runner.
- About 5,700 lines of documentation added against 1,900 lines of GDScript: three doc lines per code line.
- 9 of 54 non-merge commits fix tabs or indentation.
- Calendar: one month of evenings for Phase 1 of the roadmap ("The Toy"), without the juice.

## Findings

### 1. Goals

The original brief (2025, "Initial planning prompt") had one goal: a game that teaches a
young child to code, ready for Steam or Armor Games, built with production standards.

Today's request adds three: the owner's own enjoyment, a learning example of small-scale
game development, and maybe Steam. It also leaves open how the daughter learns:

- **Reading A — she plays it.** The game teaches programming. This is what every document assumes.
- **Reading B — she helps build it.** She learns by making levels, art, or code with the owner.

The two readings need different things. A needs a polished teaching game. B needs a
project a child can touch: a level editor, a simple data format, maybe Scratch-like steps.
They can combine (she designs levels in a level file; later she writes GDScript for a hero).
No document records which one is meant.

### 2. Technology — keep Godot 4 and GDScript

Why it still fits:
- Exports desktop (Windows, macOS, Linux) and web from one project. Steam takes the desktop builds.
- Free, MIT licence, no royalties. Fits "small fixed costs, no strong dependencies".
- GDScript reads like Python, so the owner's Python fluency transfers.
- 2D tools (tilemaps, UI containers, tweens) cover everything in the vision.
- Steam integration exists as a community add-on (GodotSteam). Not needed until a store build.

Alternatives weighed:
- Python (Pygame or Arcade): native to the owner, but weak web export and awkward Steam packaging.
- Web stack (Phaser, TypeScript): best web story, but desktop and Steam need a wrapper, and it adds a new language.
- Unity: heavier, licence history, C#. Nothing in the vision needs it.

What to change inside the stack:
- **Test runner.** A 183-line hand-rolled runner. The global standard asks for an established library
  where one exists. Godot has two: GUT and gdUnit4. Pick one at the start of the build (a small decision, with evidence).
- **Godot is not installed on this machine.** Only `/usr/bin/godot3` exists. The project needs 4.5.x.
  The current latest 4.x release is not verified here; check before pinning.
- **Editor.** PyCharm has weak GDScript support. With agents writing most code, the Godot editor
  (scenes) plus any text editor is enough. Low stakes.
- **"Simulated Python"** (a Python-looking instruction language the game interprets itself) is the right call.
  Keep it. Real Python in a web build is a known trap.

### 3. Structure — keep the deterministic core, drop the ceremony

Keep:
- The split between a deterministic core (grid, rules, later the interpreter) and the Godot
  presentation (scenes, input, animation). The replay and step-through debugger depend on it.
- Levels as data (a Godot `Resource`, `demo_level.tres`). Kid-editable levels later depend on it.

Change:
- `domain / app / adapters` with use cases and DTOs is enterprise hexagonal architecture.
  For 550 lines it adds files without adding safety. Map it to the global standard's
  layered packages, named for the game: for example `entities/` (Hero, Level, GridPos),
  `logic/` (movement, later the interpreter), `views/` (scenes and UI), `data/` (level loading, saves), `config/`.
- The tabs problem: a CI grep plus repeated fix commits. A formatter (gdtoolkit's `gdformat`) or editor
  settings make it a non-issue. Decide with the test framework.

### 4. Strategy — the roadmap is right, the process was too heavy

Right:
- The teaching spine: Manual, then Recorder (queue moves, press Go), then Editor (fix a broken
  program), then Automation (if, repeat). It matches how children move from concrete to abstract.
- "Bonk, not syntax error": failure is visible and playful.
- Fun first: "Phase 1 — The Toy" must be fun with no code at all.

Wrong for a one-person hobby project:
- A Technical Product Manager spec, a team-lead sprint plan with roles and capacity,
  sprint YAML contracts, an A–F report format, and a task-at-a-time agent protocol.
  That was built for a team. It produced three lines of docs per line of code.
- A telemetry schema that says "maximize useful telemetry" for a children's game.
  It is not implemented. For a child audience it is a legal and trust liability (children's privacy rules such as COPPA in the US),
  and Steam does not need it. Playtest notes answer the same questions for one or a few kids.
- Success metrics such as "median time-to-first-win" need a population. With one player,
  a dated playtest note ("got stuck on level 3, didn't see the Go button") is the metric.
- No record shows the daughter playing any build. The cheapest, most important test has not run.

### 5. Requirements — mostly right, three to resize

Keep: grid world, deterministic steps, Manual and Recorder modes, step highlight, replay,
a small tutorial campaign (8–12 levels), local save, web build for playtests.

Resize:
- **Procedural mazes**: the brief leads with them. For teaching, hand-made levels beat generated ones:
  each level teaches one idea. Move generation to after the campaign.
- **The block editor** is the biggest engineering risk ("scope creep into an IDE", every report says it).
  The Recorder delivers the key idea (plan, then run) without drag and drop. Build the editor only after the Recorder is played.
- **Steam** is a release target, not a requirement today. It adds a store page, a fee per game,
  Steamworks setup and desktop builds. Make it a gate in the plan ("Steam readiness") after the campaign is fun.

### 6. Is it clear and connected? No — the knowledge is scattered and partly wrong

- The real vision lives in a Drive docx. The repo's `docs/product/vision.md` is a 22 KB TPM spec built from it.
  Two copies, already different.
- **The repo's `AGENTS.md` has an uncommitted change that replaces it with another project's file**
  (from an unrelated project). It must not be committed, least of all to a public repo.
  The planning-agent "Practical instructions" doc mixes the same two projects.
- The old prompt library is mostly superseded by the current setup (a lean router plus `_meta/` plus the global rules).
  Five ideas survive: a close-out routine (test, playtest, record, prune), a short task brief,
  a visual smoke-playtest checklist, timeboxed spikes, and decision-forcing questions.

### 7. Gaps and contradictions found in the old documents

- **Godot was a leaning, not a finding.** The brief already said "Godot 4.x"; the reports endorsed it. It still holds (finding 2).
- **Desktop first or web first.** The owner asked for desktop first; the specs made web the MVP and added Chromebooks, which nobody asked for. With Steam in view, desktop is the release target and web is the playtest channel.
- **Publish or family-only was never decided.** About half the process weight (privacy, telemetry, Chromebook support, accessibility gates) follows from "publish".
- **The teaching design is missing.** Only the concept order exists. No level list, no "this level teaches X", no test of whether she understood.
- **No art, sound, story or characters plan.** "Momo" and "doggy" are examples only. For Steam this is the largest unbudgeted cost.
- **Fictional team.** Sprint plans assume "Backend (3 engineers)", QA and DevOps staff, a readiness gate and six agent roles.
- **Duplicated specs.** High-level goals, upstream spec, TPM spec and backlog YAML repeat each other.
- **Working method reversed.** The 2025 brief said "I don't like AI direct help"; by 2026-01 the owner was "mainly coding with AI agents". The new project should be built for that second way.
- **Git plugin binaries** (`.so`, `.dll`, `.dylib`) are committed under `game/addons/` and then excluded again in CI.
- **Seven open questions** (age band, signs in MVP, touch, hosting, analytics, level count and session length, local-model content) were listed in "High level goals" and never answered.

## Sources

- Code: `~/PycharmProjects/nili-game` at `1833a93`, plus `git log`.
- Docs: `~/Downloads/Nili game-20261202T210636Z-1-001/`, `Planning agent-…/`, `Coding Agent-…/`, read as text extracts.
- Long documents (TPM spec, reports, sprint plans, research reports) were digested by two reader agents; their reports are summarized above, not quoted.

## The owner's answers, 2026-12-02

| # | Question | Answer | Recorded in |
|---|---|---|---|
| 1 | Who is it for | A: a game she plays; Steam is a later gate | `_meta/decisions/ADR-0002-goal.md` |
| 2 | Technology | Keep Godot 4, GDScript, Simulated Python. Install Godot locally (done: 4.5.1) | `ADR-0001-engine.md` |
| 3 | Code | Keep the repo and history; reshape into game-named packages | `_meta/architecture.md`, bootstrap Phase 2 |
| 4 | Process | Replace the sprint pipeline with the project layer | `ADR-0004-governance.md` |
| 5 | Milestone and telemetry | Milestone accepted. **Telemetry kept**: it is the main evidence for improving a teaching game, and building it is part of the owner's learning. Finding 4's telemetry point is withdrawn | `ADR-0003-telemetry.md` |
| 6 | Repo visibility and hosting | Open. Public only because GitHub Pages needed it; a few dollars a month is acceptable | bootstrap Phase 1 |
| 7 | Stray `AGENTS.md` and the old meta layer | Clean it. All old meta is re-evaluated and recreated, not copied | core-rule 2, `_meta/ingestion-standard.md` |

Correction from the owner: the old pipeline was set up for coding agents, not a team; the
team vocabulary came from classical planning prompts. Finding 4 is read with that in mind.
