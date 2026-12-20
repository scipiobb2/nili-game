---
title: ADR-0011 The player sees the whole maze; the hero senses only its neighbours
type: decision
status: accepted; amended by ADR-0046 (2026-12-20)
date_added: 2026-12-03
---

# ADR-0011: The player sees the whole maze; the hero senses only its neighbours

> **Amended 2026-12-20 by `ADR-0046`:** the game opens in the remembered lamp; the full map is one click away. **To be superseded by `ADR-0047` when block 4.32 lands:** the hero's rules will read the map the lamp has shown, not only the neighbouring tiles. Until then the hero's senses are as below.

**Decision.** Mazes are drawn whole, from above, like a maze-book page: the player can
solve them by eye. The hero's rules, when they arrive, can sense only the tiles next to
it, and the tile it came from (`ADR-0030`; facing, `ADR-0010`, is kept for later). Programming is teaching a short-sighted hero
what the player can see.

**Why.** Solving a hard maze by eye is the fun the owner described. The gap between what
the player sees and what the hero senses gives rules their reason, and makes memory (chalk
marks, then thread) necessary for far dead ends (`design/concept.md`).

**Alternative weighed.** Fog of war, as in a classic dungeon crawler: stronger exploration,
but it loses solving by eye and makes the first memory problems harder for the player.

**Forecloses.** Nothing: dark levels with a torch can arrive later as a twist.

**Reversible?** Yes; levels built on it would need redesign.

**Source.** The owner's answer on 2026-12-03 ("visible"), to proposal 1 of
`design/concept.md`.
