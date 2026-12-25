# Last Fill (map 7) on a free ground plan

## What is there
- `game/area_fill.gd` (plan), `area_fill_parts.gd` and `area_fill_town.gd` (set pieces), shared with Line Nine: `area_fill_lots.gd` (houses along a kerb) and `area_fill_yards.gd` (floors, fences with gates, a lot for every house).
- About 340 x 300 m between the outermost corners, twelve districts, two carriageways through the middle.
- One idea per place: truck stop with two diagonal pump canopies (reference 04), tank farm with a split burning tank, spheres and flare, drive-in, motel court with a full pool, caravan ring, scrapyard with magnet crane, weigh station. New after the owner's verdict: FILLMORE (closed shops, a stopped clock tower, three parade floats, flags over the street), DINO GULCH (long-neck, hunter with its head off, smoking hill, putting greens), BALE FORT (ring of straw bales, harvester, windpump, standing corn), THE FALLEN BRIDGE (deck broken over the interstate, bus hanging from the end, washing tents).
- Rural and small town. Only the truck stop and the checkpoint use the concrete houses (`MODERN`).
- Hazard: pumps, tankers and red drums by the pumps, tanks and rack.

## Pictures
`qa/fill-day-7.png` (new districts, play camera, day). `qa/fill-over.png` is the extended map before the fences were moved to the end and before the colours beyond the outline were fixed. `qa/fill-night-7.png` and `qa/fill-phone-7.png` show the smaller first version.
Draw calls at the play camera in the new districts 45 to 77, 80 to 203 thousand primitives (without HUD).

## Tested, first smaller version only
fill_reach (3 seeds), regions, layout, lots, rooms, sectors (1 seed), landmarks (seed 53808), fill_probe. These results do NOT cover the extended map.

## To run later (NOT RUN on the extended map)
fill_reach, regions, layout, lots, rooms, landmarks (3 seeds), sectors with `QA_ONLY=7`; fill_probe with `QA_MAPS=7`; build time against Dry Dock; night, phone and indoor pictures.

- The sand pit with ribs, the bee boxes, the zebra crossings, the standing corn and the painted floats were added after the last picture: written, not looked at.

## Weak
- Dino Gulch and the meadow west of the weigh station are thin between the big pieces.
- Shop fronts use the shared plank and sheet surfaces, not brick.

## Height (25 Dec, map round two)
- Both carriageways climb onto a bank (1.8 m) north of Fillmore: a wall with two flights of steps towards the town, a grass slope on the other side, a roadblock on top. The median between the crossovers is a ditch (.9 m).
- Painted lines and guard rails follow the ground. Cars, sandbags, lamps and billboards are only placed at height nought, so the bank carries hulks only.
- Shapes and ways up are listed in the plan (`relief`, see `game/area_relief.gd`); houses, doors, field sites, exits and the start stand on level ground.

## Yard scenes on bare ground (25 Dec, all wide regions but 7, 9, 16, 29, 30, 31)
- `qa/bare.gd` measures it without the game: m2 that lie in an empty round of 14 m, worst ten places, and what cannot be walked to. `qa/yards.gd` draws every scene on contact sheets.
- `game/area_yards.gd` holds the places (`SPOTS`), the rounds kept open for fights (`ROUNDS`, floor marks only) and the theme of every district. `area_yards_sets.gd` holds 59 scenes and 10 floor marks. The seed picks scene and version.
- Regions 1, 2, 3, 4, 5, 6, 8, 10 get them before `fill()`, the rest after it. When a plan moves streets or houses, run `qa/bare.gd` again and renew SPOTS of that region; a place that no longer fits is skipped.
- Gas bottles and red drums explode, water tanks wet the ground, freezers and dewars freeze (`area_yards_react.gd`).
- m2 bare before -> after, seed 53808: 1: 20795 -> 9090, 2: 21696 -> 11768, 3: 17220 -> 8544, 4: 18745 -> 8945, 5: 13842 -> 7585, 6: 22387 -> 9956, 8: 6269 -> 3287, 10: 11537 -> 6133. What is left is mostly the fighting rounds. The other 19 regions were at 0 to 3800 already and changed little.
