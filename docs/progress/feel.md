# Section F, combat feel and sound
Done and tested by qa/feel.gd (windowed): F01-F16. Pictures: qa/feel-*.png, qa/feel-sheet-{death,hit}.png, qa/p19-feel-{hints,loot}.png.
Measured: 97 source samples, rms -26.9 to -6.5 dB; 30 voices at most in a burst; 18 gun groups; 4 bed pairs; music mood 0 to 1 and back.
Not tested: vibration on a real phone, sound by ear, cost on a phone.
Open, outside this scope:
- qa/soak.gd: static memory still grows about 8 MiB per run (limit 4). Zombie outfits are trimmed per region in rags.gd; the rest was not traced.
- qa/pressure.gd "stress coverage": the squad peaks at 11 allies, the test expects exactly 8.
Weak spots: puffs of class skills look faceted up close; shell casing sound is baked but not played (gun_fx.gd).
Files: game/{feel,reactions_body,entrances,rags,gore,ambience,powers_fx,machines_fx,audio}.gd,
game/{gore,remains,loot_beam}.gdshader, game/sounds/, qa/{feel,bake_sounds}.gd.
Hooks: main, actor, hud, wreckage, skills, horde, tactics, lots, expedition, squad.
game/rags.gd dresses zombies; game/wardrobe.gd belongs to the hero.

# Feel pass (24 Dec, evening)
Study, numbers and changes: docs/study/feel.md. New tests: qa/feel_time.gd (response times), qa/stall.gd (first-time frame hitches).
Ran: qa/feel_time.gd headless, PASS, before the bite wind-up check, the pictures, the wider kindle(), dim() and the leap reset were added. No picture was taken.
Outside the module: main.gd (input, handle_player, track, shoot, dash, ordinary bite in update_enemies), horde.gd seen(), qa/bake_sounds.gd answers(), four new game/sounds files, tests phone, mobile, incoming, last_hits adapted to the new rules.
## To run later (NOT RUN after the changes)
- feel, guns, combos_a, combos_live, reactions, mobile, motion, preferences, drill, builds.
- phone, incoming, last_hits, companions, allies, talents, boss_moves: they touch aim assist, the bite and the dash.
- feel_time in a window: pictures p19-feel-flash, p19-feel-low, p19-feel-lean, bite timing and wall time from press to drawn frame.
- stall with an emptied shader_cache: the warm-up was never measured, neither the old nor the new one. The probe never finished.
Weak: the first shot took 4974 ms once before the change and its cause is not proven. Nobody listened to the new sounds. Nothing tried on a phone or gamepad.
- pc.sh with full output: the one finished check showed errors only in area_campus, area_pine and area_prison, but its output was cut after six lines, so feel.gd, main.gd and touch.gd are not confirmed in their last state.
