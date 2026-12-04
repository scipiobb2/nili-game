---
title: ADR-0012 Rule cards fade from pictures to symbols to words to code
type: decision
status: accepted
date_added: 2026-12-03
---

# ADR-0012: Rule cards fade from pictures to symbols to words to code

**Decision.** A rule is shown as a card with a WHEN half and a DO half.

- **Face:** a picture of the situation (the hero and the tiles round it) where one can be
  drawn, with the condition's symbol in the corner, like the suit on a playing card.
- **Back:** the words and the Simulated Python line. Clicking a card flips it.
- **View switch:** the whole program can be seen as Pictures, Symbols, Words or Code. One
  stored program; switching never changes it.
- **Fading:** easy conditions have pictures. Complex later ones arrive with a symbol only,
  which is itself worth getting used to. Nothing hides a picture automatically.

**Why.** The owner's direction of 2026-12-03: start with pictures, keep the symbol there,
turn the card over to see words, and let the player switch between picture, symbol and
word assembly, so the representations help each other and the transition. It matches
"concreteness fading" (concrete, then iconic, then abstract) from learning research; the
name and gist are from memory and were not re-checked on 2026-12-03.

**Alternatives weighed.**
- Pictures only: clearest at first, but they run out as conditions grow complex.
- Symbols only: compact, but every symbol must be learned cold.
- Word blocks: familiar from block-coding games, but they bring back reading.
- Hiding pictures after a number of uses: a guess; a playtest can justify it later.

**Forecloses.** Nothing; each view is a rendering of the same rules.

**Reversible?** Yes.

**Source.** The owner's answer to design question 1 of `design/visual-language.md`.
