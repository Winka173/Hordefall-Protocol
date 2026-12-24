# Dead Suburb (map 0)

Files: `game/area_suburb.gd` (plan), `area_suburb_parts.gd` (houses, drain, school, market), `area_suburb_plots.gd` (fenced plots), shared `area_lots.gd` (lots measured from the kerb) and `area_plots.gd` (fences, kerbs, painted ground, bus). Homes in three districts take their style from `area_modern.gd` through `MODERN`.

About 330 x 280 m, 9 districts, 7 gates, 2 closes, a dry storm drain one can walk through.

| District | Idea | Ground and boundary |
|---|---|---|
| Orchard Lanes | back gardens with pools and sheds; chapel hill to the north, whose dead outran the graves | lawn, brick, hedge or railing along the footway; stone wall and lychgate |
| Sealed Street | houses wrapped whole in fumigation sheets | lawn |
| Hill School | yellow buses closing off the yard | concrete, wire mesh with open gates |
| Corner Shops | counter ringed by chained trolleys; coach park with luggage in line | tar with bays, kerb and brick wall |
| Burnt Row | the substation where the fire began | ash; gravel and concrete behind steel palisade |
| New Plots | building land used as a grave, excavator left there | bare earth, hoarding |
| Willow Park | playground with notes for the missing | sand, railing |
| Swim Club | drained pool used as a ward | tiled deck, railing |
| Fire House | engine driven through its own door, hose tower | concrete apron, palisade and bollards |

## Run
On the earlier, smaller version (about 250 x 210 m, before the plots): regions, sectors (6 seeds), suburb_reach (3 seeds), landmarks, lots, rooms and layout passed. **These results do not cover the present version.**

On the present version: the parse check of all scripts, and one overhead picture (`qa/suburb-over.png`). The same Node reading of the plan as for Silos found nothing open, except that one corner of the fire house forecourt reaches into Station Road (the fence stops there). The picture is older than the moved school buses, the coach park and the new ground tints.

## To run later: NOT RUN on the present version
regions, layout, lots, rooms, landmarks, sectors (all QA_ONLY=0), suburb_reach (3 seeds), suburb_bench, play camera pictures day and night, phone, indoors.

## Still weak
- `qa/suburb-day-0.png`, `suburb-night-0.png` and `suburb-phone.png` show the old version.
- Nobody has walked the new plots: gates, pool slope and coach park are unproven for path finding.
- The far north-east, past Burnt Row, is mostly dead trees.
- Build time will be higher than Dry Dock's; not measured since the map grew.
