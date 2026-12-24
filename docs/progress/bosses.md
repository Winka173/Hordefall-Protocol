# Bosses (audit gaps 7, 8, 15): done
In play
- New attacks: grab with struggle, thrown wreck (lands as breakable obstacle), fuel drum, fan and two-wave volley of slow shots that can be shot down, sweeping beam, quake line, fire or acid trail, falling rocks, spike pillars, regrow (interruptible), signal jam (interruptible).
- Chains without a pause: stampede, batter, frenzy, reap, pounce, undermine, stalk, flicker.
- Every Alpha 0-39 has two phase-three entries that phase two lacks. RAGE in alpha_moves.gd, FINAL in alpha.gd. Alphas 40-43 belong to titan_moves.gd.
- Phases also start on a lost organ, broken armour, dead escorts, 55 s of fight, or meals (CAUSE). Health still works alone.
- Behemoth from phase two: a wall it breaks lets 6-7 infected in, at most 3 times. Signal Eater: 10 s jam, at most 3 times, 4 s left after its death. It stops the evac contract, the relay and the helicopter clock.
- Shots, wrecks, holds, routes and the jam are saved (optional key "moves").
Files: game/alpha_moves.gd, alpha.gd, telegraph.gd and .gdshaderinc (FAN, SWEEP), one-line hooks in threat, operation, main, wreckage, evac, expedition, hud, last_hits, locale.
Tests: qa/boss_moves.gd (new), qa/alphas.gd, qa/telegraphs.gd (extended). Pictures qa/boss-*-day.png, qa/boss-*-night.png.
Known: soak fails its memory limit (13.3 MiB per run), the same figure items.md reports. Not tried on a phone.
