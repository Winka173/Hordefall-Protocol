# World maps: state when the work was stopped

The user rejected the ground plans on 24 Dec 2026: every map is still a long rectangle, and that misreads the game's concept.
None of the map work is in the live tree. T03 in docs/Visual-backlog.md stays open. A new brief is coming.

## In the live tree
- No code from this work. qa/map-plans-1.png shows the rejected plans for maps 8 and 32.

## Private copy, not merged
Path: C:\Users\LEGION\AppData\Local\Temp\claude\s\821924552244\scratchpad\world\tree (temporary, a cleanup can remove it).
Merge helper: `node sync.cjs pull|push` one folder up. It changes a live file only if that file is unchanged since the last pull.
Overhead sheet of all 33 maps: `world\pic\all.png`. Newer edits to maps 14, 18, 20, 25 and 27 are not in it and were never looked at.

Last test run of the copy:
- regions FAIL: map 14 has 9 buildings (needs 10) and one blocked door; the way round is blocked on maps 9 and 15.
- annex FAIL: no way to a back door on map 4. sectors FAIL: map 14 has 9 buildings.
- Not run on these plans: landmarks, survive, legacy, lots, encounters, advance, persistence, front, words, operation, telegraphs. layout passed before the last changes only.

## Reusable without a strip
- geometry.gd: box and solid builders about 2-3 times faster with the same triangles (compared 49,146 vertices). Independent of the maps; an earlier version of this note wrongly read as if it were live.
- Chunked Geo (blocks.gd `mats`, `own`): each part of a map has its own meshes, so the renderer culls it. Repeated props are built once and copied (`put`, `copy`). Play camera at last count: 51-116 draw calls, 186-453k triangles; level build about 0.3-0.9 s.
- Limited flow (main.gd `refresh_flow`, `nav_reach` 90): cost no longer grows with map size. A foe outside the window must not count as astray (`recover`).
- Spawn entries that follow the player (horde.gd, reinforcement.gd, auxiliary.gd). The idea carries over, but entries are still points along the street.
- Lots at any angle (quarters.gd `raise`): retries, door corridors kept clear, roof overhang checked against roads as the camera sees it.
- Plan data (quarters.gd PLANS, CENTRES): roads as polylines, ground areas, houses, gutted L/U/row/hall/court shells, fences, grids, caches. Coordinates are "out along the street, across it" and need a free 2D frame.
- Ground sheet (quarters.gd `trace`, ground.gdshader `plan`): distance to tar, soil, paving and water in one small texture. It works for any shape once the size and the `bends` offset are changed.

## Where the code assumes a strip
- Walkable area: main.gd `within_map` clamps to +-`world_limit` along the road and about +-27 m across; quarters.gd `low`/`high` hold only one interval per metre. This is what makes the rectangle.
- Length as map size: `half_length` or `world_limit` in 17 files, most in main.gd (12 lines), scenery.gd (6), reinforcement.gd (3), and also annex, atlas, convoy, encounters.
- One road axis: `District.FORWARD` in 34 files, `street(x,y)` in 23. Most lines are in district.gd (14 and 29), blocks.gd, field.gd, scenery.gd, encounters.gd.
- Curved-street helpers `arena.at/local/heading(x)` give one road position per x, so the street cannot turn back, fork or end.
- Outer edge: outskirts.gd, street_props.gd (rear strip, horizon) and quarters.gd `rim` build two parallel edges.
- detour.gd: one way round, on one side of the street. convoy.gd, evac.gd, front.gd `sites` and garage.gd place things by distance along the road.
- atlas.gd: scale from `world_limit`, landscape frame, main road drawn as a single line.
- Tests: layout, sectors, lots and annex measure setback, lanes and doors against that one street. Layouts 2-5 must stay identical (qa/landmarks.gd).
