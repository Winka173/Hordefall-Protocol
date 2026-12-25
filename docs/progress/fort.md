# Fort Bastion (map 19)

## In play since 25 Dec: `game/area_fort_wide.gd` + `area_fort_parts.gd`, `area_fort_kit.gd` (about 340 x 285 m)
Star fort with five bastions, two gates, breaches and a dry ditch, eight districts: parade ground, barrack rows, tank park, helicopter field, missile battery, six-lane checkpoint with hospital and triage yard, married quarters with chapel, ferry landing. Modern houses, kerbed concrete plots, fences with gates.
- PASS: qa/clinic_reach.gd with QA_ID=19 (seeds 4415, 53808, 9021; one entry moved in from the ferry bridge, seed 4415 run again after that), landmarks, sectors, layout, lots.
- Seen in play view by day, 12 places: 74-151 draw calls. Not looked at by night yet.
- The smaller first layout was removed from the tree, it is in git before that date.

## Framework edits
- area.gd: PLANS entries 19 and 22.
- area_build.gd, raise(): the fourth lot is only placed when the sector has one (map 22 has none).
