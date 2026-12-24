# Light, atmosphere and ground (24 Dec 2026)

Principles, before and after: docs/study/light.md. Picture tool: `qa/light_shot.gd` (QA_MAPS, QA_HOURS, QA_SPOT, QA_ACT, QA_COST).

## Written
- `ground.gdshader`: distinct floors with cut borders, kerbs, repaired tar, coloured sky shadows, true colour under lamps, `lean` for the low setting.
- `weather.gd`: new hour table, cast per region (`GRADE`, `CAST`).
- `air.gd`, `air_puff.gdshader`, `low_mist.gdshader`: clear air by day, dust at the feet, stronger lamps, sun bands only when the sun is low.
- `ambience.gd` `floor_of`: name and colour of the floor on planned maps, used for steps, dust and splashes.

## Seen in pictures
- Maps 12 and 8 at four hours, and old street map 1 at four hours, each before later tuning.
- Map 2, layout 5, dusk: the shader up to the crisp aprons, dust when rolling and shooting, blood, soot, crows.

## Unfinished
- After those pictures: smaller, dimmer puddles in `ground.gdshader` and stronger dust on tar in `air.gd`. Not seen on screen.
- Final mud, earth and needle values on planned maps, `lean` on the low setting, snow and ash edges: not seen.
- Phone aspect was not pictured.
- By day the hero is about as bright as the floor (99 to 102 % on map 8) and reads by colour only.
- Backlog A13, A16 and A18 stay open. A05 is ticked for tar only. No layer was timed.
- The last picture run stopped on a script error outside these files: `street_props.gd` line 497, `reeds` with a text option ("low", "bush") that has no prepared stamp.

- The last two shader edits were not compiled.

## To run later (NOT RUN)
- qa/weather.gd, air.gd, atmosphere.gd, paint.gd, layout.gd, biomes.gd
- `QA_COST=1 QA_FIRE=1` with qa/light_shot.gd, high and QA_LOW=1, on an idle machine
- `RES=2400x1080` pictures of maps 12, 8 and 2
