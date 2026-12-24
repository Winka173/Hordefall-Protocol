# Silent Campus (4) and Tollway (10)

Two wide regions on paved ground. Written by reading the navigation and build code.

## Silent Campus

`game/area_campus.gd`, `area_campus_kit.gd` (shared helpers), `area_campus_parts.gd`, `area_campus_life.gd`.
Pinwheel street plan, one loop on each arm.

| District | Idea |
| --- | --- |
| The Quad | graduation never ended: chairs, stage, clock tower |
| The Library | walls built of books, two halls to run through |
| Lecture Court | sunken theatre without a roof |
| Dorm Court | knotted sheets, a heap of mattresses under the windows |
| Botany Labs | a plant that burst the glass house |
| College Field | graves between the yard lines, the board still counts |
| Union Row | bicycle racks, walls of chained bicycles, terrace |
| The Sit-in | the founder pulled off his plinth, tents, desk barricade |

## Tollway

`game/area_toll.gd`, `area_toll_kit.gd` (vehicles), `area_toll_parts.gd`, `area_toll_more.gd`.
Two carriageways west to east, broken in the middle over a sunken road.

| District | Idea |
| --- | --- |
| Toll Plaza | nine islands, one light still green, coins in front of it |
| The Long Queue | cars still in line, waiting time 1,461 days |
| Checkpoint | lorry stopped in the scanner, the screen shows its load |
| Noise Wall | estate behind a 4 m wall with three sawn doors |
| Rig Circle | drivers' camp inside a ring of trailers |
| The Pile-up | burnt cars fused into one heap, split tanker |
| Salt Depot | burst dome, white ground |
| Rest Area | one long table laid outside under bulbs |

## Files of others touched

- `game/locale.gd`: Vietnamese names of the sixteen districts, two added lines.
- `game/area.gd`: `PLANS` entry 4 only.

## State

- All files of both regions passed the parse check on 25 Dec.
- **Silent Campus: registered.** Built once with one map seed without script errors from the plan; overhead picture and two play-camera pictures (quad, library) looked at. All house slots were filled. At least 11 of 33 field sites found no room. The other districts were seen from above only.
- **Tollway: written, never built in the game, NOT registered.** To try it, add `10:"res://area_toll.gd"` to `PLANS` in `game/area.gd`, then take one picture with `qa/clinic_shot.gd` (QA_MAPS=10).

## To run later (NOT RUN)

- Reach test of both maps in the manner of `qa/clinic_reach.gd`: every PLACE, SITE, POST, EVAC and HOLE from START.
- Tollway: any run at all. Campus: play-camera pictures of the six districts not seen yet, night, phone size.
- Vehicles along the fallen decks (map 10) and past the closed gates.
- Frame time on the low setting. The queue and the bicycles repeat stamps, but nothing was measured.

## Weak points to look at first

- `front.gd` needs eight field sites. The Campus run did not stop there, but the count was not printed; Tollway lists 40, unknown how many fit.
- Tollway: house rows come from `row()`; how many lots fit was never counted.
- Campus: about 60 listed props found no room, mostly small things on walks or beside set pieces. The two large brown and red district grounds look flat from above.
- Tollway: edge between the sunken road and the fallen decks, z-order of cracks on the slope.
- Campus: glass panes of the botany house and the height of the dormitory (hides about 11 m behind it).
