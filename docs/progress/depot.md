# Weapons Depot (map 24)

## Draft, not switched on: `game/area_depot.gd` + `area_depot_parts.gd` (about 340 x 280 m)
Magazine number nine went up in the first winter: a black bowl lies in the middle with its vault around it in pieces.
Districts: magazine field, number nine, barrel stores, ammunition rail, burning ground, lorry park, garrison streets, fire basin.
Shared by the maps that extend it: `area_depot_base.gd` (plan) and `area_depot_kit.gd` (pieces).
- PASS: qa/clinic_reach.gd (seeds 4415, 53808, 9021), 22 houses, 8 field sites, .39 % cut-off ground at most.
- PASS: qa/regions.gd (seeds 53808 and 11), no issues.
- Seen in play view by day and by night. 64 to 143 draw calls once a view has settled (the first frames after loading count about 120 more).
Left: no fight played.
