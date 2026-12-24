# Menus 2

## Done (written)
- `game/stage.gd`, `stage_sky.gdshader`, `stage_glow.gdshader`: live scene behind title and class choice. Night road, burning car, ruin, wires, firs, infected in the haze, one Alpha far off. Rain or ash, changing with the number of runs. The chosen class stands there with its outfit and gun, turns on the class page, and is dark while locked. A kept run shows its own class and gun.
- `game/post_front.gd`: larger logo with claw marks, three or four big entries, larger pause buttons. DETAILS also shows time and money.
- `game/post_desk.gd` (`brief`): class page over the scene, one line about the class, three difficulties with an explanation, START first in focus.
- `game/post_end.gd`: defeat with killer, gun with its combination and kills. Victory with place, road and numbers that count up. PLAY AGAIN uses the new action `again`: same class and difficulty, no crash film. `retry` is unchanged.
- `game/post_card.gd`: loading card with picture, name and one tip, no bar. Also the frame of the film between regions.
- `game/post_motion.gd`: short push and fade between pages, veil, pressed state, sounds, focus marker for keys on touch devices.
- `game/hud.gd`: menu buttons answer in at least 88 px at 1280x720 (`close_to`), `press`, hooks for the above.
- Small hooks in `main.gd` (`menu`, `_process`, `load_level`, `choice`, Enter key, `prepare_materials`), `interface.gd` (`again`, no panel on `brief`, back to the title without a reload), `departure.gd` (`finish`), `post.gd` (`focused`, `slab`).

## Unfinished
- Settings page was not redrawn, only the shared motion, sounds and hit areas apply.
- Layout was calculated by hand for 1280x720, 1600x720, 1024x768 and 2400x1080, not measured with text in both languages.
- Small buttons of the bag page rely on the larger hit area.

## Checks
- Parse check of the eleven changed or new scripts and `qa/menus2.gd`: PASS. A parse check of everything showed errors only in `area_strand.gd` and `area_toll_more.gd`, which belong to others.
- One picture run at 1280x720 in Vietnamese, `qa/ui-14-menus2-0.png`: title, class page, locked class and loading card look right. The run ended after the card, probably at its time limit, before `deploy` was through. **Pause, defeat, victory, details and `again` were never seen or run.**

## To run later (NOT RUN)
- `qa/menus2.gd` (new, pictures of these pages and the `again` action)
- `qa/bag_screen.gd`, `screens.gd`, `startup.gd`, `last_hits.gd`, `operation.gd`, `paint.gd`, `expedition.gd`, `departure.gd`, `mobile.gd`, `phone.gd`, `drill.gd`, `protocols.gd`
- By hand: shader warm-up of the first fight after the new title camera, frame rate of the title on a phone, sound levels.
