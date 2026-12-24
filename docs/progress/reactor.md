# Reactor Zero (map 22)

## Active: `game/area_reactor.gd` + `area_reactor_parts.gd`, `area_reactor_yard.gd` (about 240 x 215 m)
Open containment around the landmark, two cooling towers and a fallen one to walk through, turbine hall, basin and canal with deck and catwalk, switchyard, workers' town, cask siding, pump quay.
Hazard: a transformer shot to pieces charges, bursts and electrifies the coolant pools beside it.

- PASS, 24 Dec, on this layout before the owner's stop on test runs: reactor_reach (3 seeds), regions (map 22), landmarks (seed 4415), sectors (4 seeds), lots, rooms, layout, reactor_spark (charge, spark, live water, a foe in the pool hurt).
- Build 3.0-4.8 s against 2.6-4.8 s for the Dry Dock in the same runs. Draw calls 73-102.
- Pictures (four houses and one prop moved since): qa/reactor-over.png (middle part), qa/reactor-play-22.png (day), qa/reactor-night-22.png, qa/reactor-phone-22.png.
- Weak: too small for the owner's later rule, timber houses, town on grass, pools look pale at night (tint darkened since, not looked at).

## Unfinished: `game/area_reactor_wide.gd` + `area_fort_kit.gd` (about 345 x 275 m)
Not in PLANS. Adds the evacuation plaza with buses, offices and clinic, a drained pool full of cots, a dry store with ranks of casks, a graveyard of machines, decontamination tents; modern houses, kerbed plots, fences with gates.
- Never built or seen. An earlier state passed the parse check; small edits after that are not checked.

## To run later (NOT RUN)
For the wide file, after pointing PLANS 22 at it: one overhead picture first, then reactor_reach, reactor_spark, regions, landmarks, sectors, lots, rooms, layout; draw calls and build time.
Framework edits: see fort.md.
