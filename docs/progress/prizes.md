# A reason to walk to far districts

- `game/prizes.gd`: every visit has one or two prizes, 70 to 165 m from the start (rarely farther), in another district than the start, away from exits, field sites, houses' doors, spawn mouths, events and set pieces. The seed chooses. No menu, text, mark or button.
- `TABLE` in that file gives each of the 33 regions two pairs of sign and guard. Signs: parachute, burnt helicopter with smoke, lamp mast with a turning beam, crows, balloon, flag. Guards: a sleeping den, a feast, one big holder, a den beside red drums.
- What lies there: a choice of two parts for the gun (element, form or grip, same rarity) or of two pieces of gear for the bag, and 12 scrap. A second prize is 24 scrap.
- The run gets no richer: the piece is taken out of the plan of the bag (`horde` row in rooms 2 and 3, else a `house` row, marked `sold`; `bag.gd` `find()` pays scrap there), the scrap out of the salvage spots, farthest first. Who never goes there gets one plain piece after the Alpha, as before.
- Seen from afar: every 8.5 to 12 s, 15 to 82 m away, something comes into the picture from that side (crows fly over, smoke, at night sparks, leaflets, the beam of the lamp) with one faint sound from there. Quiet once it is taken.
- Saved in `op.s.prize`. A run saved in a region already begun keeps it as it was dealt, without a prize.
- Hooks: four lines in `haunt.gd`. The scripted tests see no prizes unless `Prizes.always` or `QA_PRIZES` is set.

## Checked (25 Dec)
- `qa/prizes.gd` headless: PASS on all 33 maps, one seed each, and four visits played by script (saving, guards asleep, taking one of two, late payment, old save). Dealing takes 37 ms, at worst 120.
- After the last changes of the look again on seven maps: PASS.
- Pictures of 18 regions by day and night: `QA_OUT=dir QA_ONLY=… QA_LIGHT=mix QA_FROM=6.5,24`. From 24 m the word is seen for all signs but the lamp by day (map 27: not made out).
- Found on the way: the box of the puffs and light pools in `air.gd` ended 90 m from the middle, so smoke and lamp pools went out farther away on every wide map. It is 400 m now.

## Open
- Not walked by a person, not seen on a phone, fog and low graphics not looked at.
- Draw calls beside a prize 116 to 164, but 247 in the caravan park of map 7. From 24 m eight of 20 regions seen are over 160 (up to 228): the prize is then outside the picture, the place itself is dear.
- Cold Store in Dry Dock lies 216 m away: no nearer free ground was found with that seed.
