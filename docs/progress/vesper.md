# Vesper Hill (map 32)

## Switched on: `game/area_vesper.gd` + `area_vesper_parts.gd` (about 340 x 275 m)
A wine village between three terraced slopes, the morning after a harvest feast nobody cleared away. The slopes are real ground: stone steps of 1.5 m, four on the bell hill and the great terraces, three on the cellar bank, each with three stepped ramps (`height()`).
Great landmark: the broken bell tower with the ruined church on the summit that still rings.
Districts: piazza (fountain, market stalls, cafe), old lanes (closed stone houses close together), bell hill, great terraces (vines, hut on top), cellar bank (doors in the slope, casks), the estate (press house, burst vat, open hall), olive grove, harvest ground (long tables under arbours, strings of lamps, treading vat), cypress rest (graves, tombs), vesper fields.
Hazard: fuel and gas drums. Flank routes: back track behind the hill, chestnut path, press lane, olive track, feast path.
- PASS: qa/clinic_reach.gd with QA_ID=32 (seeds 4415, 53808, 9021), 28 houses, 8 field sites, under 1 % cut-off ground, summit and crowns reached.
- PASS: qa/regions.gd with QA_ONLY=32 (seeds 53808 and 11), no issues.
- Build about 10 s in the reach run on a loaded machine; the pieces of this map themselves take .7 s of it. Play view 73 to 155 draw calls.
- Lanes: Via Campana and Bell Steps each join Church Lane, so the piazza has several ways out.
- Seen in play view: 22 places by day, 6 by night.
- PASS: the checks of qa/landmarks.gd for map 32 (seed 53808): landmark clear of roads, all 8 horde lanes open before and after demolition.
Left: no fight played on the terraces.
