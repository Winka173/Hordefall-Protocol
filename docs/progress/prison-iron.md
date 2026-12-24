# Map 5 Lockdown and map 6 Iron Yard as wide regions

Files: game/area_prison.gd, game/area_prison_parts.gd, game/area_iron.gd, game/area_iron_parts.gd.

## Done (written)
- Lockdown, 338 x 284 m: four roofless cell blocks in a fan around a watch tower, nine-sided wall with a razor fence inside, lorry lock, breach, yard with count squares, infirmary, workshops, visiting hall, warden's garden, numbered graves, prison farm.
- Iron Yard, 340 x 294 m, bent around a reservoir: frozen tap at the call point, blast furnace and stoves, casting hall, ore heaps under a conveyor, deck across the water, slag basins, scrap canyon, crusher with magnet crane, strike camp.
- Offline geometry script (Node, plan data only): roads connect, houses keep off the tar, listed points lie on land. Walls and set pieces are not covered by it.

- Parse check run once: these four files parse.

## Not registered
Both plans were taken out of PLANS in game/area.gd again. The one picture run (maps 5 and 6 together) was cut at 115 s with no script error and no picture, so it is unknown whether either region loads, hangs or is only slow. Load each map alone first. To switch on, add to PLANS:
`5:"res://area_prison.gd",6:"res://area_iron.gd"`

## Unfinished
- No picture of either region has been seen, by day or night or at phone size.
- Reachability was reasoned from the code only. Weak spots: cells of the blocks, press yard, rims of the slag basins.
- No reach test file was written. Copy qa/clinic_reach.gd with id 5 and 6.
- Sign texts drawn in the world are English only, like other regions. District names have no Vietnamese entry yet.

## To run later (NOT RUN)
- reach test for 5 and 6, qa/layout.gd, lots, rooms, regions, landmarks, sectors, persistence
- qa/clinic_shot.gd with QA_MAPS=5 and QA_MAPS=6, day and night
- load time and frame rate of both regions
