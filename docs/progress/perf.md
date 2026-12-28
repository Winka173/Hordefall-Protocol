# Load time and draw calls

State of 25 Dec, evening. Laptop with 32 cores, headless for times, seed 4415. Numbers of one run compare, numbers of different days do not.

## Load time
Cold = ground sheets painted anew. Again = the same region once more with stored sheets.

| region | cold before | cold now | again before | again now |
|---|---|---|---|---|
| 29 grand (not switched on) | 10.8 s | 3.5 s | 5.5 s | 2.0-2.7 s |
| 29 | 5.6 | 1.3 | 1.8 | .7 |
| 7 | 7.7 | 2.2 | 1.9 | .9 |
| 30 | 7.7 | 2.1 | 2.1 | 1.2 |
| 1 | 5.7 | 1.5 | 1.7 | .9-1.2 |

What took the time and what was done:
- **Too many threads.** With a task for every mesh the threads fought over memory: 12 at once were 3 to 7 times slower each than 4. Now three workers take meshes from one list (`Geo.crew`), and a mesh nobody has begun is made by whoever needs it. 2, 3, 4 or 6 workers take equally long. Relief and sheets run in 3 or 4 tasks: 3-4 s became .3-.5 s.
- **Workers are on** (`Geo.threads=true`). They also fill the meshes, not only the lists.
- **Look-ups.** `area.lines()` alone cost 2.1 s of the grand map. Roads, blocks and polygons are now found through squares of 8, 32 and 128 m; `room()`, `gap()`, `kerbs()`, `close_back()` and `clear()` ask the cheap questions first.
- **Boxes and prisms** are made by one transform instead of corner by corner.
- Worn cars get their dents on a worker (`Geo.later`).
- Sheets of the last two regions stay in memory.

### Nothing else changed
Fingerprints of the code before (walls, drums, targets, fixtures, random state, every vertex, normal and colour) against now, seeds 4415 and 9021: equal for 29 (both plans), 7, 30, 13 and for 1 with seed 4415. Region 1 with seed 9021 has one drum 17 cm further, from another edit (`clear_of_walls` in area_yards.gd). Layouts 2 to 5 keep their exact sums (`Geo.exact`).

### Not reached
The game thread still stands still for the whole load (1-3 s), so the .3 s limit is not met. On Android the picture only changes once the main loop returns; that needs `begin()`, `start()` and travel as coroutines, with every caller waiting for them.

## Draw calls
`qa/calls.gd` stands every 22 m, no foes, HUD on, 1280 x 720. Worst ten:

| region | before | now | places over 160 |
|---|---|---|---|
| 7 | 201 178 177 176 166 160 158 158 158 156 | 188 171 167 166 154 149 147 146 144 144 | 5 -> 4 of 73 |
| 30 | 185 174 173 172 171 167 167 166 164 161 | 174 168 162 161 159 159 159 156 156 153 | 10 -> 4 of 72 |
| 1 | 227 191 190 184 184 181 178 173 172 171 | 203 171 171 170 169 165 165 162 161 158 | 19 -> 9 of 74 |

- **bundle.gd**: fences, sandbags, lamps, pumps, yard scenes, low parts of houses are drawn with their 32 m square until the first hit. `loosen(t)` empties their place in the square and shows the thing itself. Whoever moves or changes a part of a target must call it first (wreckage.gd `refresh`, omens.gd do).
- **crowd.gd**: parts of foes and of the fallen that share a mesh are drawn in one go. The nodes stay and move as before, only with `layers=0`. Whoever copies such a node must call `Crowd.out(z)` first (feel.gd `dim`, sever.gd `take` do). Region 7 with 18 foes: 449 -> 319 calls, low setting 445 -> 315, same picture (only the rain differs). Costs .25 ms of script on the laptop.

What the rest is made of: 40 % are shadows. Player 13 parts x 2, HUD about 20, every house 2-4 parts x 2, four materials for every square x 2, cars x 2.

Left out: one shadow mesh for each square would save about 10 calls and cost 12 bytes a vertex. All sheets in one texture array would make one draw out of four, but touches every surface shader. Trunks of foes are the next big part, since eight body types rarely meet their like.

## Loading (28 Dec)
Laptop, `QA_WHAT=load`: region 12 2.6 -> 1.3 s, region 30 (grand) 4.4 -> 3.0 s, region 8 2.1 s.

- **area.gd `ahead(ids)`**: while the routes are on the table, the ground of the regions on offer is painted on a thread and kept on the disk; `start()` finds it there. The menu does the same for the first region. `settle()` waits for the thread and must run before anything else touches the sheets. Test: `qa/ahead.gd`.
- **ground_life.gd** sows leaves, grass and crumbs square by square during play, nearest first (26 ms for what is in sight, 1.8 ms for the rest) and no longer while loading.

## Commands
- `QA_ONLY=7,30,1 QA_TOP=3 … --script ../qa/calls.gd` (window): draw calls all over a map and what they are. `QA_FRAME=4 QA_ONLY=29` for the grand plan.
- `… --script ../qa/crowd.gd` (window): crowd together against one by one, then a fight. `QA_SHOT=name` writes both pictures.
- `… --script ../qa/bundle.gd` (window): every kind of thing in a square, hit and loaded from a save.
- `QA_WHAT=load QA_BOTH=1 QA_ONLY=7 … --headless --script ../qa/perf.gd`: one thread against workers.

## Tests on this state
PASS: destruction, sections, layout, annex, persistence, gore, feel, reactions, timber, story, bundle (regions 7, 29, 1), crowd (region 7), landmarks with `QA_OLD=2,3` and `4,5` (saves of layouts 2-5 keep their maps). Not run: phone, regions, a long play through several regions.

## Memory (28 Dec)
`QA_RUNS=8 qa/soak.gd`: 330 -> 396 MiB and rising before, now level at 365 MiB from the fourth run on. Every load left the set piece of the last map behind with its forty drawings, because frame and piece held each other; `setpiece.gd close()` parts them when the map goes.
