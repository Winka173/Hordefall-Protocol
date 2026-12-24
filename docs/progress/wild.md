# Wild regions: Toxic Marsh (14), Stone Pit (15), Ashland (17)

Stopped early on request, to save tokens.

## Written
- `game/area_wild_parts.gd`: shared helpers (boardwalks, platform skirts, rims, graves, gates, scatter).
- 14 `game/area_marsh.gd`, `area_marsh_parts.gd`: a horseshoe of land round a black lagoon, relay green in the middle. 8 districts: drowned wood with a chemical spill, church green with a sunken nave as a crossing, stilt village, eel farm, pump house with a drainage mill, peat cuttings, smoke row, airboat shoal.
- 15 `game/area_pit.gd`, `area_pit_parts.gd`: two 1.2 m steps with 8 ramps down to a lake. 8 districts: benches, crusher plant, blue hole, blasting face, tunnel mouth, miners' row, saint's yard, spoil heaps.

## Edits in shared files
- `area.gd`: optional plan members `ISLES`, `SPURS`, `STILTS` (dry ground on a map that is mostly water) and `SEA` (depth of the water floor).
- `area_build.gd`: `wet()` and `coast()` know `ISLES`.

## Not started
- 17 Ashland. No file and no PLANS entry, so it keeps its old layout.
  Idea: flame-shaped outline, chimneys standing alone round the relay, a fire line with a dead engine, ember fields, a lodge half saved, ash drifts, a mill pond everyone ran to, a green camp.

## Checked
- Parse: all new files, `area.gd` and `area_build.gd` load; both plan scripts create their data (9 and 7 lot groups).
- A small script outside the project checked the plan points: inside the land, clear of roads, road links, 17 and 15 houses.
- The one picture run gave no picture and no script error, probably out of time. Neither region has ever been seen or built in the game.

## Not switched on
Because of that, 14 and 15 are NOT in `PLANS`, and the maps keep their old layouts. To try them, add to PLANS in `game/area.gd`:
`14:"res://area_marsh.gd",15:"res://area_pit.gd"`. Then take one overhead and one play picture of each before leaving them on.

## To run later (NOT RUN)
- Walk from the start to every house, place, evac and gate: a `suburb_reach.gd` child with `id=14` and `id=15`.
- `qa/regions.gd`, `qa/sectors.gd`, `qa/landmarks.gd`, `qa/lots.gd` on 14 and 15; layouts 2-5 unchanged.
- Fights and loot below ground level in the pit; frame time on both maps; night and phone pictures.

## Weak
- Reachability was only reasoned from outlines and road gaps, without the walls of props.
- Region names and signs are English only, as in the other regions.
