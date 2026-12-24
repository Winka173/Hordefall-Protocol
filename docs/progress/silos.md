# Silos (map 13)

Files: `game/area_silos.gd` (plan), `area_silos_parts.gd` (elevator, crops, machines, fences), `area_silos_plots.gd` (fenced plots), shared `area_lots.gd` and `area_plots.gd`.

About 330 x 280 m, rural, 8 districts, 7 gates, a rail siding, a reservoir in the east and a dugout one can walk down into. The elevator court is the one modern plot, on its own concrete behind wire.

| District | Idea | Ground and boundary |
|---|---|---|
| Grain Elevator | a burst silo drowning the court in wheat, hopper wagons behind | concrete, wire fence |
| Golden Acres | fort of round bales with a lookout; crashed crop duster nearby | wheat, stubble, plough |
| Corn Rows | ring of scarecrows in the family's clothes | maize with wheel tracks through it |
| Hollis Farm | barn, orchard, grain bin | trodden earth, dry stone wall |
| Pond Pasture | dried dugout and the cattle that came for water | cracked mud, post and rail |
| Machine Yard | row of dead harvesters; ammonia tanks | gravel, mesh |
| Stockyard | people sorted by letter in cattle pens | mud and a concrete alley, steel pens |
| Tunnel Gardens | polytunnels where some lived on | gravel and beds, stone wall |

## Run
On the earlier, smaller version (about 255 x 216 m, 6 districts): regions, sectors (6 seeds), landmarks (seed 4415), silos_reach (3 seeds), lots, rooms and layout passed. **These results do not cover the present version.** Build time was 3.2-5.1 s against 2.9-6.4 s for Dry Dock in one run, slower than Dry Dock in the next, both on a loaded machine.

On the present version: the parse check of all scripts, before the tunnel plot moved 3 m east (numbers only). A small Node script read the plan: outline does not cross itself, points lie on land, road ends meet, plots lie clear of roads, one fill list per district.

## To run later: NOT RUN on the present version
regions, layout, lots, rooms, landmarks, sectors (all QA_ONLY=13), silos_reach (3 seeds), suburb_bench with QA_MAPS="8,13", all pictures.

## Still weak
- **The enlarged map has never been loaded.** Two tries at an overhead picture failed: the first hit the 110 s limit, the second met a half-saved script of another helper (`stage.gd`). `qa/silos-over.png` is the old map. Load it once before relying on it.
- `qa/silos-day-13.png` and `silos-night-13.png` show the old version. The elevator, crops, train and barn in them are unchanged apart from ground tints.
- The new plots and roads are unproven for path finding.
- More fields mean more triangles; build time has not been measured since the map grew.
