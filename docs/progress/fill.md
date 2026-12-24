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
