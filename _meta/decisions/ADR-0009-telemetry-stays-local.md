---
title: ADR-0009 Telemetry stays on the device until after the first playtest
type: decision
status: accepted
date_added: 2026-12-03
---

# ADR-0009: Telemetry stays on the device until after the first playtest

**Decision.** Web builds keep their telemetry on the device, as desktop builds do: the
local sink writes to `user://telemetry/`, which a browser keeps in its own storage. No
endpoint receives it. Bootstrap block 3.4 (web sink) is parked, not built.

**Why.** The owner sits with the player in the first playtests, so the evidence is there
without sending a child's play data anywhere. A hosted endpoint would also need the
privacy check that `ADR-0003` (Open) requires before any data leaves the device.

**Alternative weighed.** A hosted endpoint now (a form, a small backend, an analytics
service): it collects from remote sessions but adds hosting, a privacy check and a
third party before anyone needs it.

**Forecloses.** Collecting from sessions the owner does not attend, for now.

**Reopens.** After the first playtest (block 5.2), or when other children play remotely.
A way to export the local file may come first.

**Reversible?** Yes.

**Source.** The owner's answer on 2026-12-03 ("keep local").
