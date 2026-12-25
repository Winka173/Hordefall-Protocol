# Dawn Field, grand size (region 29, pilot) — 25 Dec

About 500 x 390 m instead of 345 x 280, 179,000 m2 of land. Switched on 26 Dec: new runs have `s.frame=4`.
- `game/area_dawn_grand.gd` extends the old plan and only adds: `grow()` pushes the outline out, keeps start, middle, field sites and exits. `game/area_dawn_grand_parts.gd` holds the new models. The old gates stay as inner checkpoints.
- New: the last jam (two rows of hulks, the middle can be driven), Radar Hill, the arsenal in a cutting, solar field, tent city, cargo city with a sunk dock, boneyard, family quarters. 14 roads, five more closed exits, two more lifts out.
- Eight machines (`RIDES`) share one driver in `convoy.gd`; their places are saved (`data.fleet`).

## Switch on
Set `s.frame=4` in both places of `game/operation.gd`. `GROWN` in `game/area.gd` then gives new runs the grand plan. Saved runs keep frame 3 and the old plan, so their wrecks and positions fit.

## Numbers (this laptop, old map -> grand)
- Build cold 3.5 s, same region again 2.0-2.7 s after the work in perf.md (first 10.8 and 5.5 s; the old plan now 1.3 and .7 s).
- 620 -> 1232 nodes, 1.05 -> 2.39 M triangles in all, 1584 -> 3560 walls, video 122 -> 195 MB.
- Draw calls in play view 79-158 -> 61-167 by day, 63-102 at night. The 167 is the old start spot (158 before). Triangles in view as before.
- On foot from the start: gates 24-65 s, new lifts 49 and 58 s, west to east 489 m = 94 s. The runway by car: 35 s.

## For another region of this size
- `grow()` first in `_init`, lists it touches as var; ground sheet at most 1024 texels a side; |y| up to 195; entries and holes about one per 27 m of fence.
- Raised ground needs the height fade in `low_mist.gdshader`, else the mist draws a hard line. Hulks on a road only outside its crown: the crown is kept clear.
- `late(b)` in the plan runs after the yards and before the fill, for scenes on bare ground.

## Tests
PASS on the final state: whole project parses; `qa/regions.gd` with `QA_PLAN` seeds 53808 and 11; `qa/clinic_reach.gd` seeds 4415, 53808, 9021 (about 300 of 251,000 cells cut off); `qa/fleet.gd` (machines, runway drive, save and load, distances). The old plan still passes regions, seed 53808. Overhead, day and night pictures looked at.

## Weak
- The meadows between the solar field and the crash, and west of the arsenal, are quiet.
- Next to gain from this size: Red Mesa (30, a desert crossing on Route 30) and Line Nine (9, a main line through two level crossings, not started). Red Mesa is begun, see mesa-grand.md.
- Not tried on a phone. Map page not looked at. `qa/landmarks.gd` not run.
