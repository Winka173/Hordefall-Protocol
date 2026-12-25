# Hive Territory (map 28)

## Draft, not switched on: `game/area_hive.gd` + `area_hive_parts.gd` (about 340 x 270 m)
A lake town that something grew over. The square has sunk into the maw (ground goes down 1.9 m), ribs of bone close above it and veins run from it along the streets.
Districts: the maw, old town (market under cocoons), the hills (mounds the colony builds), bone garden, the orchard (pickers hang in the trees), seed fields (eggs in furrows), school, ferry quay with the ferry still on its ramp, lake end gardens, the burn line where the army burnt a front and lost it.
Growth and glow are two own meshes per square of 32 m, see layer() and seal().
- PASS: qa/clinic_reach.gd with QA_ID=28 (seeds 4415, 53808, 9021), 23 houses, 8 field sites, .25 % cut-off ground. Run again after the doorway rule went into area_build.gd.
- PASS: qa/regions.gd with QA_ONLY=28 (seeds 53808 and 11), no issues.
- Play view 76 to 161 draw calls. Build 2.4 to 4.2 s on a loaded machine, 5.8 to 7.6 s with two other games running.
- Seen in play view: nine places by day and six by night on the last version.
Left: no fight played in the bowl of the maw, no sound of its own.
