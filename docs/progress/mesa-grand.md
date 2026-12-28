# Red Mesa, grand size (region 30) — switched on 28 Dec

About 500 x 390 m, grown like Dawn Field (dawn-grand.md): the first plan stays in place, new land lies round it. Runs that begin with frame 5 load it, older runs keep `game/area_mesa.gd` (`GROWN` in `game/area.gd`).

## What exists
- `game/area_mesa_grand.gd` (plan) and `game/area_mesa_grand_parts.gd` (models).
- Eleven districts: dry lake with a speed track, buried Cadillacs, meteor crater, copper pit with conveyor and tip, wind towers, canyon ford, rodeo, film street, trailer park, weigh station, arch table. 12 new roads, five old ones made longer, three more lifts, nine machines (`RIDES`).
- Raised and sunk ground: arch table +2.6 m, crater rim +2.3 and bowl -3.9, two mine benches of -2.2 each with ramps, tip +3.2, rodeo bank +1.7, ford -1.7.

## Checked
- `qa/regions.gd`; `qa/clinic_reach.gd` with two seeds: every way can be walked; pictures of all new districts by day.
- The ford and the seeps in the pit are clear water in sheets of their own (`sheet`, `streaks` in the parts file). No ledges stand in the ford. Ground tints no longer fall into the kitchen rows of the shader.
- Loading: about 3 s on this laptop, see perf.md.

## Not checked
- Night and phone pictures, a drive over the whole map, a run saved and loaded there, the set piece Gusher.

## Good to know
- Wrecks on Route 30 shift about 59 m west, because the road begins earlier.

Line Nine (region 9) has not been started.
