# Spillway (map 11)

## Switched on: `game/area_spillway.gd` + `area_spillway_parts.gd`, `area_spillway.gdshader` (about 345 x 280 m)
A curved dam stands across the middle and one walks along its crest, five metres above both sides (first map with raised ground: `height()` is positive there). Behind it the lake has run dry, below it the river splits round an island with the relay.
Districts: the big wall, low lake (cracked bed, drowned hamlet with its church, stranded dredger), boat club (yachts on cradles, piers in the air), water works (two round basins, filter house, water tower), hatchery (raceways), workers' village (ring road, canteen, playing field), turbine hall (three round machines, one open with its runner on the crane, three penstocks over the road), switchyard, gate works (gantry, spare leaves), flood meadow (heap of cars).
Landmark: five gates, one jammed open, with running water. Hazard: transformers electrify the puddles in the switchyard (`area_reactor_yard.gd`), chlorine and oil drums.
Flank routes: crest road, foot path under the wall, weir walk, float bridge over the lake channel, river walk.
- PASS: qa/clinic_reach.gd with QA_ID=11 (seeds 4415, 53808, 9021), 22 houses, 8 field sites, under .5 % cut-off ground.
- PASS: qa/regions.gd with QA_ONLY=11 (seeds 53808 and 11), no issues.
- Build 2.9 s on a loaded machine, where Reactor Zero took 4.8 s. Play view 62 to 159 draw calls.
- Seen in play view: 36 places by day, 12 by night.
Shared edits: `terrain.gd` draws tiles up to 8 m high; `qa/layout.gd` takes QA_PLAN="11=res://...".
- PASS: the checks of qa/landmarks.gd for map 11 (seed 53808): landmark clear of roads, all 8 horde lanes open before and after demolition.
Dead on the start island come over the bridge and along the west bank (two mouths added in HOLES).
Left: no fight played on the crest yet; the falls make no sound of their own.
