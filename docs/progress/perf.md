# Load time and frame cost

Work stopped on 24 Dec when the owner ruled out tests and measuring. Little of what follows was tested.

## Ground sheets follow the plan (area.gd, terrain.gd)
- `measure()` sizes the sheets from the outline plus 44 m. 308 x 294 m stays the smallest size, so Dry Dock and Black Pine keep 440 x 420 texels and the same cache names (seen in a run). Cells grow only beyond 512 m, no sheet is wider than 1024 texels.
- The shader reads sizes from uniforms and the map page scales by the outline, so neither needed an edit. The page was not looked at with a large plan.
- `area.limit` replaces the fixed 180 m in main.gd, the mist scales with it. Terrain goes from 5 to 7 tiles a side when needed.
- Run once, `qa/big_sheet.gd`, PASS: Black Pine stretched 1.5 times (348 x 321 m) got 560 x 526 texels, 784 x 736 floors, 673 x 673 terrain points, and a crater at the far corner. Picture: qa/big-sheet.png. That was before the painting and lookup changes below.
- That first painting took 7.4 s for the sheets and 3.8 s for the relief on the loaded machine.

## Measured: Black Pine, headless, loaded machine, one run, seeds 4415 and 9021
| | total ms | set pieces | border wood | fill | tufts | annex | homes |
|---|---|---|---|---|---|---|---|
| one thread | 53421, 31525 | 26393, 9150 | 6381, 6350 | 3100, 2863 | 3023, 3068 | 4107, 2420 | 2483, 3019 |
| worker threads | 25769, 22562 | 6155, 4664 | 5619, 5847 | 2563, 2531 | 3157, 2781 | 3192, 2583 | 480, 488 |

- From the start of a map to its first frame, threads on: 26-46 s in the same run.
- These are far above the 2.6-8.7 s in pine.md, from other runs. Only numbers inside one run compare, and one-thread builds came first.
- **The comparison failed:** walls, triangles and nodes had the same counts, but the fingerprint of the threaded map differed. The cause is unknown. It was never checked whether two one-thread builds agree with each other.
- No draw calls and no frame times were measured by me.

## Changed
- **Worker threads for meshes** (geometry.gd): a load notes its pieces, workers make the triangles. Because of the failed comparison this is **switched off** (`Geo.threads=false`), so the game gets none of the gain above.
- Final state: one picture run of Black Pine built the map (24 houses) with no parse or script error in its log, then hit its 110 s limit before writing a picture. So the code loads. That the map is unchanged was **not** checked, by picture or fingerprint. Two full parse checks ended without a verdict.
- Changed after the measurements, never compared with the old code:
  - sheets and relief are painted on workers, the relief is kept in `user://relief-*`
  - `near_road`, `laid`, `district`, `wet` and `gap_to` look in squares or stored outlines instead of searching everything. They are meant to return the same as before
  - tufts and litter keep their density on plans larger than the usual sheet
- Edits outside my files: main.gd (one line), scenery.gd (mist, timing marks, `generate` split in two), sector.gd and annex.gd (`filled()`), area_pine_parts.gd (`stamp`).

## Not done
Fewer draw calls for people and foes, cheaper low setting, distant houses built late, the many placement tries, and the loops over all walls (wreckage.gd `shot`, barrage.gd, telegraph.gd, main.gd), which grow with the map.

## To run later, on a quiet machine
All from the project folder, with G = `bash <scratchpad>/gd.sh qa/profile-perf/profile-exp19 800 --path game`.
gd.sh now cuts every run at 120 s. That is too short for steps 2 to 4, raise its limit first.
1. `G --headless --script ../qa/big_sheet.gd --quit-after 40000`: sheets painted on workers equal the stored ones, quick lookups equal a plain search. Do this first, the new lookups decide where things stand.
2. `QA_WHAT=load QA_BOTH=1 QA_ONLY=12,8 G --headless --script ../qa/perf.gd --quit-after 400000`: twice on one thread, once on workers. "differing parts" lists what is not equal. Set `threads=true` in geometry.gd only if the first two agree and the third agrees with them.
3. `QA_ONLY=12,8 QA_WHAT=entry,frame,horde G --resolution 1280x720 --script ../qa/perf.gd --quit-after 400000`: start, draw calls, triangles, frame times with 25 foes, full and low. Three times. The frame and horde parts have never run, and the last edits to perf.gd and big_sheet.gd were not parsed.
4. regions, layout, lots, sections, destruction, survive, pine_reach, dock_reach, and landmarks with `QA_OLD=2,3`, `QA_OLD=4,5` and `QA_OLD=- QA_ONLY=8,12`. **None of these ran on this code**, so layouts 2-5 are not confirmed identical.

## Cause of the different fingerprint (25 Dec, found by reading, not run)
`_loft` ended with `tri()` instead of `_tri()`. While a load is lazy, `tri()` only notes the cap triangles down again, so they were drawn after everything else in that mesh: same counts, other order. A mesh handed over by a worker could even lose those caps. Fixed in geometry.gd. `threads` stays off until command 2 above shows equal fingerprints; then set `threads=true`, which halved the load in the only comparison so far.
