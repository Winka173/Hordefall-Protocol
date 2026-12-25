# Blacksite (map 20)

## Draft, not switched on: `game/area_blacksite.gd` + `area_blacksite_parts.gd` (about 345 x 280 m)
On paper a weather station on an empty moor. The roof of the laboratory below fell in, and what broke it stands in the hole with its limbs out over the base (great landmark). One walks down into the hole over three broken slabs, 3.2 m deep, between tanks, cells and lab walls.
Districts: motor court (convoy bays, pad, freight lift forced from below, a limb out of the slabs that holds a lorry), the breach (hole, open laboratories left and right of the way in), vivarium (cells face to face under a feeding rail), sled range (rocket sled, burst catch wall, observation gallery), long ears (three dishes, one fallen), cold store (tanks of cold, one burst, frost on the ground), staff village (houses, court, mess), gate one (weather station sign, checks, screening ward), glasshouses (five, one overgrown and torn open), blind moor (patrol track, pines).
Hazard: fuel, gas and cold tanks, chemical drums. Flank routes: patrol track, array track, moor path, sled walk, curfew lane, pen walk.
The ground shader paints the old airfield strip on this zone: switched off in `furnish`, as Dawn does.
- PASS: qa/clinic_reach.gd with QA_ID=20 (seeds 4415, 53808, 9021), 26 houses, 8 field sites, under .5 % cut-off ground, floor of the hole reached.
- PASS: qa/regions.gd with QA_ONLY=20 (seeds 53808 and 11), no issues.
- Build 4.5 to 8.7 s on a loaded machine. Play view 72 to 140 draw calls, about 180 at the yard's middle right after loading.
- Seen in play view: 30 places by day, 6 by night.
Left: no fight played in the hole.
