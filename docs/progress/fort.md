# Fort Bastion (map 19)

## Active: `game/area_fort.gd` + `area_fort_parts.gd` (about 240 x 220 m)
Star fort with five bastions, two gates, breaches and a dry ditch, parade ground, barrack rows, magazines, motor pool, shelled range, ferry landing, village with chapel.

- PASS, 24 Dec, on this layout before the owner's stop on test runs: fort_reach (3 seeds), regions (map 19), landmarks (seed 4415), sectors (4 seeds), lots, rooms, layout.
- Build 4.8-5.2 s against 4.0-5.6 s for the Dry Dock in the same runs, on a loaded machine. Draw calls 68-135.
- Pictures (small house and lane moves since): qa/fort-over.png, qa/fort-play-19.png (day), qa/fort-night-19.png, qa/fort-phone-19.png.
- Does NOT meet the owner's later rules: too small, a village on grass, timber houses.

## Unfinished: `game/area_fort_wide.gd` + `area_fort_kit.gd` (about 340 x 285 m)
Not in PLANS. Eight districts: adds a six-lane checkpoint with hospital and triage yard, tank park, helicopter field, missile battery; modern houses, kerbed concrete plots, fences with gates (area_modern.gd).
- Never seen running. Three picture runs of it hit their 150 s limit without a picture and the cause was not found (heavy load or a slow or endless step in the plan). Later tries stopped on other files being edited or never got a place in the queue.
- An earlier state passed the parse check; small edits after that are not checked.

## To run later (NOT RUN)
1. One overhead picture with `LOOK_MAP=19` and qa/fort_look.gd. It draws whatever PLANS names, so point 19 at the wide file first. This script itself has never completed.
2. For the wide file: fort_reach, regions, landmarks, sectors, lots, rooms, layout; draw calls and build time.

## Framework edits
- area.gd: PLANS entries 19 and 22.
- area_build.gd, raise(): the fourth lot is only placed when the sector has one (map 22 has none).
