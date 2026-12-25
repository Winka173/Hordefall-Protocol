# Ashland (map 17)

## Switched on: `game/area_ashland.gd` + `area_ashland_parts.gd`, `area_ashland_fire.gd` (about 345 x 280 m)
The fire came from the north-west, took the forest, the ridge and half the town. A water bomber lies broken between square and church, with a lane of felled trees behind it and red retardant all around (great landmark, one can walk through the hull).
Districts: town square (burnt bandstand, boards of the missing), red field (wreck), Maple Court (chimneys and slabs of burnt houses, every third house stands), lookout rock (a real hill, 4.6 m, tower on top), black wood, fire break (cut line, berms, dozers, hoses, crew camp), last pump (blast crater, split tanker, fallen canopy), shelter (school with cots, tents, bus), sawmill (hall, broken conveyor, smouldering burner), green hollow (live trees, camp, jetty, lake).
Hazard: beds of embers that never went out. Only the two or three nearest burn openly and hurt the living and the dead; fuel and gas drums.
Flank routes: rock path over the hill, scar of the wreck, deer path, saw lane, valley lane.
- PASS: qa/clinic_reach.gd with QA_ID=17 (seeds 4415, 53808, 9021), 26 houses, 8 field sites, 166 of 115641 cells cut off.
- PASS: qa/regions.gd with QA_ONLY=17 (seeds 53808 and 11), no issues.
- PASS: qa/fire_beds.gd (new): 1 to 3 beds burn within 11 m of the player, none at the square.
- Build 3.9 to 6.4 s on a loaded machine. Play view 58 to 207 draw calls, over 160 only at the edges of the square.
- Seen in play view: 30 places by day, 6 by night.
- PASS: the checks of qa/landmarks.gd for map 17 (seed 53808): landmark clear of roads, all 8 horde lanes open before and after demolition.
Left: no fight or helper run played among the embers.
