# Line Nine (map 9) on a free ground plan

## What is there
- `game/area_rail.gd` (plan), `area_rail_parts.gd` (tracks, trains, station, roundhouse, signals, cottages, wreck) and `area_rail_more.gd` (outer districts). Shares `area_fill_lots.gd`, `area_fill_yards.gd` and `area_fill_town.gd` with Last Fill.
- About 345 x 295 m between the outermost corners, twelve districts, modern industry: concrete houses (`MODERN`) everywhere except Stoker Street and the carriage camp.
- One idea per place: station with platforms over the night train, goods yard with four rows of wagons and lanes between them, roundhouse with turntable, bonded stores on their siding, workers' street, carriages people live in, coal wharf with the derailed night mail. New after the owner's verdict: BOX TERMINAL (portal crane, a container swinging open above a drift of parcels), NEW CAR YARD (rows of cars still in white film, two-deck wagons), FEEDER STATION (transformers under bus bars, two arcs that never went out), PARCEL CENTRE (docks, belts, trailers).
- Four level crossings. Trains are cover, every row has gaps, wagons are pushed apart where the bend shortens the track.
- Hazard: transformers and the live arcs, tank wagons, red drums, the spill at the wreck.

## To run later (NOT RUN at all for this map)
`qa/rail_reach.gd` (3 seeds), regions, layout, lots, rooms, landmarks (3 seeds), sectors with `QA_ONLY=9`; fill_probe with `QA_MAPS=9`; build time against Dry Dock; night, phone and indoor pictures.

## Unfinished
- `qa/rail-over.png` still shows the first, smaller version (24 Dec 23:18). No picture of the extended map exists: four attempts ended without one (twice while a shared file was being edited by others, twice at the 120 s limit). Nobody has seen the four outer districts, so their set pieces are written, not looked at.
- `qa/rail_shot.gd` loads the region once and takes all pictures; `QA_VIEW=load` only lists what found no room.
- Loading: on 24 Dec 23:58 the whole extended map was generated once without a stop. Its only script error (`live` missing for the transformers) is fixed since. The load check after the fix was cut off at 120 s on the busy machine, so the fix is not confirmed by a run.

## Height (25 Dec, map round two)
- A loading platform (1.3 m, 64 m long) between the box terminal and Shed Road with three ramps, a slope at its back, and the stump of an old embankment (2 m) between Carriage Road and the parcel centre.
- Shapes and ways up are listed in the plan (`relief`, see `game/area_relief.gd`); houses, doors, field sites, exits and the start stand on level ground.
