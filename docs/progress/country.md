# Red Mesa and Salt Strand on free ground plans

Stopped early on request to save tokens. Vesper Hill (32) was not started: it has no plan file, is not in `PLANS` and keeps the old street layout.

**Not switched on.** Maps 30 and 31 are written but have never loaded in the game: the only picture run hit its 120 s limit without an image. They are not in `PLANS`, so both still use the old street layout. To switch on, add `30:"res://area_mesa.gd",31:"res://area_strand.gd"` to `PLANS` in `game/area.gd` and look at one map per run.

## Written
- `game/area_mesa.gd`, `game/area_mesa_parts.gd` (map 30): square around the first well, mud-brick motel court, drive-in with an aeroplane through the screen, yard of sign letters, roofless mission, oil field with tar seeps, circle of trailers, canyon with a rope bridge, aeroplane boneyard.
- `game/area_strand.gd`, `game/area_strand_parts.gd` (map 31): drained harbour with the trawler, salt pans, net lane and cannery, houses on piles, sea wall plugged with buses, bathing huts as cells, lighthouse point, whale beach, yard of anchors, fallen fair wheel.
- `game/area_country_parts.gd`: closed adobe, stone and board houses, walls along a line, walk around an outline.

## Edits in shared files
- `area.gd`: `fold()` uses `plan.depth(p)` when a plan has it (canyon floor, looks only).
- `area_build.gd`: `coast()` hands over to `plan.shoreline(b)` when a plan has it.
- `perils.gd`: tar and brine lie at `plan.PERIL` when a plan lists it.

## Checked
- Whole-project parse check only. Coordinates were compared with roads and outline by a small script outside the game.

## To run later (NOT RUN)
- First load and pictures of 30 and 31, by day and by night, with the list of pieces that found no room.
- Reach test for 30 and 31, modelled on `qa/clinic_reach.gd` (not written): start, doors, caches, relay, exits.
- `qa/regions.gd`, `qa/sectors.gd`, `qa/lots.gd`, `qa/landmarks.gd`, draw calls and build time for both maps.
