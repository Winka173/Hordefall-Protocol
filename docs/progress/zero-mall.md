# Ground Zero (map 1) and Dead Mall (map 3) as wide regions

## Files
- `game/area_city.gd`: shared kit (cars, blocks, light boxes, sunken floors, roadblocks, city past the fence).
- `game/area_zero.gd`, `game/area_zero_parts.gd`: Clock Square, Gridlock, Broken Metro, Paper Street, Glass Plaza, Fallen Tower, Neon Lane, Crane Yard.
- `game/area_mall.gd`, `game/area_mall_parts.gd`: Glass Hall with food court, Loading Street, Cinema, Sunken Deck, Cart Fort, Garden Centre, Last Orders.

## Checked
- All five files parse, both plans can be made and turned (one headless run, 25 Dec).

## Unfinished: NOT REGISTERED
- Neither map is in `PLANS` in game/area.gd, so both still use their old street. The code is written in full, but no region has ever been built in the game.
- One picture run was tried in a private copy with both maps registered. It hit the 120 s limit before the first picture. No script error was logged, but the log does not show how far it got. No picture of either region exists.
- Next step: in a private copy add `1:"res://area_zero.gd",3:"res://area_mall.gd"` to `PLANS`, load ONE map per run, read the log for script errors and `missed`, look at one overhead and one play-camera picture. Register each map only after that.

## To run later (NOT RUN)
- No tests were run on these maps: regions, layout, lots, routes, rooms, landmarks, destruction, sections.
- Reachability was only reasoned from the code. A test like `qa/clinic_reach.gd` with ids 1 and 3 is not written.
- Night, phone frame, load time and draw calls were not looked at.

## Known weak points
- Row slots with no place: Lower Ninth (Zero) and Drive-In Loop (Mall) found no lot, so there is one house less in the first and two less in the second.
- The gnome ranks and seated dead are drawn; only coarse low walls stop bodies there.
- `Kit.parking` in area_modern.gd seems to set its own cars crosswise in the bays; these maps use `City.bays` instead.
