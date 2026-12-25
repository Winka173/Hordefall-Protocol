# White Silence (map 16)

Rural mountain valley, about 342 x 280 m, eight districts. Files: `game/area_snow.gd` (plan), `game/area_snow_parts.gd` (set pieces).

| District | Ground | Boundary | The one thing to remember |
|---|---|---|---|
| The Ice | dark lake ice, white cracks, packed snow | shore, pressure ridge | a reindeer herd frozen in mid-step; trucks nose down in their hole; the steamer S.S. Patience |
| Timber Village | setts, trodden earth, snow | pickets, shovelled banks | lit midwinter tree, tables laid for a feast |
| Cable Station | gravel, planks, snow | forest, road | a cable car that crosses the whole lake, one cabin fallen on the ice |
| Buried Church | snow, avalanche rubble | banks of a dug trench | only steeple and ridge look out; search rods in a strict grid |
| Deep Core Station | poured slabs, steel, tar | chain-link with two gates and more gaps | the only modern plot: derrick, ice cores, the last ones not clear |
| Warm Springs | bare earth, mud, moss, planks | lime terraces | the only place without snow; clothes folded at the rim |
| Boat Yard | shingle, planked slip | nets, hulls on trestles | pier with boats frozen on both sides |
| Black Edge | needles, snow | forest | dead tree hung with skis and antlers |

## Shared edits
- `ground.gdshader`: a YARD floor with a clearly blue tint (blue over 1.45 times red) is drawn as lake ice. No other plan has such a tint.

## State, 25 Dec 00:25: written, NEVER RUN, not switched on
- Map 16 still plays as the old street. To switch it on, add `16:"res://area_snow.gd",` to PLANS in `game/area.gd`.
- Neither file has been compiled and no picture exists. Expect errors and overlaps on the first run.
- The ice in `ground.gdshader` has not been seen. The shader loaded on map 12 without an error in the log.

## To run later (NOT RUN)
`qa/snow_reach.gd` (3 seeds), regions, layout, lots, rooms, landmarks, sectors, all pictures (`qa/clinic_shot.gd` with QA_MAPS=16 QA_NAME=snow), draw calls, build time.

## Height (25 Dec, map round two)
- A stone terrace (2 m) under snow and icicles north of the shore road, one ramp, and the sledging hill (2.2 m) between the church and the drilling station with two worn lanes.
- Shapes and ways up are listed in the plan (`relief`, see `game/area_relief.gd`); houses, doors, field sites, exits and the start stand on level ground.
