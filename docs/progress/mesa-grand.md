# Red Mesa, grand size (region 30) — 26 Dec, unfinished, NOT switched on

About 500 x 390 m, grown like Dawn Field (dawn-grand.md): the first plan stays in place, new land lies round it. Work stopped before the tests, because the owner ended all test runs. Nothing loads these files yet; region 30 still uses `game/area_mesa.gd`.

## What exists
- `game/area_mesa_grand.gd` (plan) and `game/area_mesa_grand_parts.gd` (models).
- Eleven districts: dry lake with a speed track, buried Cadillacs, meteor crater, copper pit with conveyor and tip, wind towers, canyon ford, rodeo, film street, trailer park, weigh station, arch table. 12 new roads, five old ones made longer, three more lifts, nine machines (`RIDES`).
- Raised and sunk ground: arch table +2.6 m, crater rim +2.3 and bowl -3.9, two mine benches of -2.2 each with ramps, tip +3.2, rodeo bank +1.7, ford -1.7.

## What was seen
- The plan loads and builds without script errors (one overhead picture, twelve play pictures by day). Draw calls in those views 58-110.
- NOT run: `qa/regions.gd`, `qa/clinic_reach.gd`, a drive, saving, landmarks, build time, night, phone, the set piece Gusher on this plan.

## To do before switching on
1. Water: the ford and the pond in the pit are drawn with the earth sheet and look like camouflage. Use a transparent flat sheet instead, with the streaks of `area_spillway.gdshader` for the ford.
2. Ground tints with green >= red get the kitchen rows of `ground.gdshader`: the pit floor `6f8378` shows stripes, the tip `76806a` will too. Take for example `87806f` and `827c6a`. The heart of the lake uses SLAB and looks like brickwork, BALLAST fits.
3. In `area_mesa_parts.gd`, `edge()` leaves out the rim ledges only inside `shapes[1]`. The ford is `shapes[2]`, so test all of `b.area.shapes.slice(1)`; otherwise ledges stand in the ford.
4. Pieces that found no place: read the "missed" line of `qa/dawn_shot.gd` again, positions were moved after the last look.
5. Add `30:[5,"res://area_mesa_grand.gd"]` to `GROWN` in `game/area.gd`, run the tests above with `QA_PLAN="30=res://area_mesa_grand.gd"` (`qa/fleet.gd` is written for region 29 and needs a variant), then set `s.frame=5` in both places of `game/operation.gd`.
- Wrecks on Route 30 shift about 59 m west, because the road begins earlier.

Line Nine (region 9) has not been started.
