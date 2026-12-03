---
title: ADR-0006 Records may name the player and give her age
type: decision
status: accepted
date_added: 2026-12-02
---

# ADR-0006: Records may name the player and give her age

**Decision.** Tracked files may name the player (Nili, the game's namesake) and give her
age, wherever that helps explain the game: the vision, the curriculum, levels, playtest
records. Photos, video and voice recordings of any child, her school, and anything that
locates her stay out of tracked files. Other children are "player 2", "player 3".
Telemetry keeps its own stricter rules (`ADR-0003`).

**Why.** The game is built for one child and named after her, so her name is already
public in the repo name. Her age is core to the design: it sets the reading level, the
pace of new ideas and the target band. The first rule, which banned both, cut design
facts from the vision ingest without protecting anything.

**Alternative weighed.** "The player" everywhere, no age: the scaffold's rule. Rejected
by the owner on 2026-12-02 as stricter than the value it protected.

**Reversible?** Yes, but anything already pushed stays in the repo's history.

**Source.** The owner's correction on 2026-12-02, after the vision ingest.
