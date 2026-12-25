# Missile Complex (map 27)

## Draft, not switched on: `game/area_missile.gd` + `area_missile_parts.gd` (356 x 268 m)
A launch base in open steppe, seven seconds before the first shot. Ring roads round the shaft, the radar pyramid and the assembly hall are joined by a crawler way that only the carrier used.
Districts and landmarks: Silo One (open shaft dug into the ground, the missile still in it, lid run back on rails, clock T - 00:07), The Pyramid (radar in a concrete pyramid), Assembly (hall with three stages on cradles, gantry crane), Field Two (seven hatches: shut, half open, burnt out), The Dishes (four aerials, a fifth lies on its face), Fuel Farm (ball tanks, orange spill), Test Stand (engine bay over a black flame trench by the lake), Crew Village (flats, school bus), Impact (the one that came back: three stages in a burnt field), The Steppe round it.
Ten districts, seven gates, nine field sites or more to choose eight from.
- PASS: qa/clinic_reach.gd with QA_ID=27 (seeds 4415, 53808, 9021): 21 houses, 8 field sites, at most .17 % cut-off ground.
- PASS: qa/regions.gd with QA_ONLY=27 (seeds 53808 and 11), no issues.
- Play view 72 to 122 draw calls, 169 beside the open shaft. Build 5.7 to 6.9 s with two other games running; not measured on an idle machine.
- Seen in play view: 21 places by day, 12 by night, and from above.
Left: no fight played round the shaft. The steppe north-west is thin on purpose. The clock does not count.
