# Dry Dock (map 8) on a free ground plan, and path finding in slices

## Second plan: a modern port on concrete (written, not run)
Everything below this section about pictures, pass results, draw calls and load time belongs to the FIRST plan. The path finding part still holds.

- `game/area_dock.gd` is rewritten: about 330 x 277 m, 15 roads in three widths, 8 districts, 20 ways in. It holds places only, in eight numbered sections that other plans can follow.
- `game/area_dock_parts.gd` is new: one function for each district. `Site.at()` and `Site.yaw()` turn drawing metres into the world, `lay()` draws a piece once and copies it.
- `game/locale.gd`: four Vietnamese district names.

| District | Idea |
|---|---|
| Customs Gate | six inspection lanes under one canopy, one sign still shows an arrow |
| Dry Dock | half a ship, cut open, with a way through her hull |
| Ship Berths | the boarded freighter, a 21 m crane as landmark, a fallen crane as bridge |
| Harbour Square | bus lanes A to F with the coaches that never left, the relay |
| Dockers' Canteen | the shelter of 41 days: tally wall, cots, tipped tables |
| Container Yard | a container maze under a gantry crane |
| Cold Store | four halls with fog, and the dead between ice and fish |
| Fuel Jetty | tank farm, burnt tank, a ring over the water, one arm still burning |

### Checked
- A drafting script outside the project (Node) read the plan and approximated walls from the drawing. In it all walkable ground hangs together from the start, and entries, holes, ride pads, halls, house doors, all 20 caches and all 25 field sites are reached. This is an estimate, not a run of the game.
- Parse check: area_dock.gd, area_dock_parts.gd and locale.gd load without errors. Nothing was run in the game.

### To run later (NOT RUN)
- qa/dock_reach.gd, dock_flow.gd, dock_sheet.gd (ground sheet has a new size), layout, lots, regions, rooms, routes, landmarks, sections, destruction, expedition_save.
- No picture of the new plan was taken: look from above, by day, by night, inside the ship, the maze and the cold store, and in phone format.
- Build time, draw calls and primitives.

### Weak or unfinished
- qa/dock_reach.gd does not yet ask for the halls and district points of the new plan.
- The maze boxes all lie in one direction. The ground south-east of the yard (x 108-150, y 36-62) and between customs and the square is thin.
- Runs saved on the first plan load the new ground; how that behaves was not tried.

## What changed (first plan)
- New files `game/area.gd` (roads, outline, ground sheets, wall squares), `game/area_dock.gd` (the plan as data), `game/area_build.gd`, `game/area_parts.gd`. A map with an entry in `PLANS` uses its plan; the others keep their street. Only new runs and new travel use it (`op.s.frame`), old saves keep the old map.
- The plan is turned 37.2 degrees (`TURN` in area_dock.gd). Eight districts, eight roads, ship, dry dock basin, four rides, eight ways in. The seed shuts one gate and one inner road and shuffles houses, props and caches.
- The map page (atlas.gd) now shows a planned map the way it lies on screen, so the arrow can be followed as it points.
- Ground colours follow docs/Color-guide.md: joints and slab differences about half as strong, tar in the same grey violet as the streets, less foam on the water.

## Path finding (main.gd), for every map
- A broken wall no longer rebuilds the grid. `reroute()` marks it stale, `patch_navigation()` compares the walls by value and judges only the cells near those that changed. `follow_flow()` spreads this and the search over frames, 1.8 ms each. Foes use the last finished flow meanwhile.
- `refresh_flow(dest)` still does it all at once for tests. `recent_flow(dest)` is for callers that only ask what can be reached (loot, events, encounters, horde). `lead(from,to)` finds one path without touching the horde's flow.
- Neighbour lists are made when first asked for.

| ms | before, one frame | now, worst frame of 420 | mean |
|---|---|---|---|
| Street, slow clock (22%) | 295-324 | 3.5-4.1 | 1.8 |
| Street, full clock | 70-77 | 2.1-2.3 | 0.7 |
| Dock, slow clock | 880-930 | 4.4-4.8 | 1.8 |
| Dock, full clock | 152-156 | 2.7-4.3 | 0.9-1.4 |

"Before" is a whole rebuild and search timed in the same run (lists are already made lazily there, so the old code was slower still).

## How it was tested (one Godot at a time, much of it on the slow clock)
- PASS: regions (all 33 maps, in parts), layout, lots, routes, rooms, expedition (needs a window, headless it hangs on its pictures), expedition_save, landmarks (all maps on one seed, in parts), legacy, navigation (patched grid equals the resolver, 0 of 53,082 cells differ), sections, destruction, advance, builds, companions, allies, encounters, survive.
- Layouts 2-5: landmarks compares fingerprints of every map with those taken before layout 6; all equal.
- New: `qa/dock_flow.gd` (frame times on a street and the dock, patched grid equals a rebuilt one, 0 cells differ), `qa/dock_reach.gd` (four seeds: every item, porch, object, ride and way in can be walked to; caches have at least 71% free ground within 2.2 m and room for three guns), `qa/dock_sheet.gd` (stored ground sheets equal painted ones).
- Edited tests: rooms (skips caches that bag.gd clears, scrap pays half now), landmarks and layout (QA_ONLY takes a list, QA_OLD picks old layouts; the detour check is for streets).
- Pictures: qa/dock-turned.png (from above, as it lies on screen), dock-day.png, dock-night.png (with the phone buttons), dock-atlas.png.
- Play camera: 76-111 draw calls, 221-271 thousand primitives.

## Load time
3.9-12 s in the tests on the slow clock with other games running, against 0.9-2.5 s for a street. Painting the ground sheets is 1.0-1.2 s of it; `area.gd` now keeps them in `user://ground-<map>-<hash>.bin` (130 KB, read in 14 ms, the hash changes with the plan).

## Missing
- The 2-3 s load is not confirmed: no quiet run at full clock was possible. Not tried on a phone.
- landmarks ran on seed 53808 only; seeds 7292 and 190411 were not run. legacy_world and telegraphs were not run.
- Slices are measured by the clock, so on a slow phone a foe may follow a flow that is up to half a second old.
