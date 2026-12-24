# Black Pine, second plan (25 Dec)

Map id 12, the first region of every run. The old strip of six districts was replaced after the owner's verdict on `qa/pine-day.png`.

## Built
- `game/area_pine.gd`: plan data, about 334 x 279 m, eight districts: Crash Site, Antler Lodge, Pine Sawmill, The Giants, Mirror Lake, Last Camp, Ranger Post (the only concrete, behind its own fence) and Hollow Lane. 20 roads and paths that form loops, six gates, an island and six ways over the water.
- `game/area_pine_sets.gd`: one strong set piece per district. Tail boom with its strobe and a lantern boardwalk at the start, log lodge with a laid table, trunk hanging from a cable, giant stumps and a hollow log to walk through, island with SOS and a sunken seaplane, ranger post, ring of sharpened stakes, ring of house doors.
- `game/area_pine_parts.gd`: grove density per new district, tower height as an argument, log pond placed from its box, border forest one row thinner, unused ford removed.

## Edits outside area_pine*
- `operation.gd` restore: the loop over story spots is bounded by the save, so a save with fewer spots does not crash.
- `locale.gd`: Vietnamese names of the eight districts.

## Checked
- A Node script over the plan data: every district, door, site, exit and gate is reachable on a grid like the game's (longest way 227 m), six houses lie in range for the first guns.
- The three area_pine files load (25 Dec).
- One overhead picture, one seed: the map builds without a script error and all eight districts stand. The forest floor was almost black, so NEEDLES and DARK were lightened afterwards. That change has not been looked at.

## To run later (NOT RUN)
- `qa/pine_reach.gd` (its door range 30-48 m is older than bag.gd's 36-64 m), `qa/pine_houses.gd`, `qa/regions.gd`, `qa/sectors.gd`, `qa/lots.gd`, `qa/landmarks.gd` for map 12.
- Pictures: `qa/pine_shot.gd` with the play camera by day, night and at phone size. The PNGs in `qa/` still show the old plan.
- Build time and draw calls. Loading a save made on the old plan: positions in it belong to the old ground.

## Weak or open
- Nobody has seen this map at play distance yet. Expect floating or clipping parts in the hollow log, the seaplane and the lodge roof.
- 107 listed items found no room in that run, among them both tables of the Last Camp and three mission sites (22 remain, 8 are needed).
- Signs in the world ("MILL", "RANGERS", "ANTLER LODGE") are English only.
