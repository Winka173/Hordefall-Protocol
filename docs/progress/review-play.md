# Review of the gameplay part (reading only)

All fixes below are written, not run. No tests, builds or pictures. The parse check named no error in the files changed here, but it did not pass: `area_campus_life.gd:494` (`sign()` with two arguments) and missing `area_pine_sets.gd` and `area_zero_parts.gd` stopped it, so scripts that depend on them were not fully checked. Line numbers are those of the time of writing.

## Fixed, worst first

1. `game/evac.gd:23` `setup()`. The reactor has four landing fields besides the relay, but only four contracts were dealt for five sites. Standing at the fourth field, opening the map or calling the helicopter there read past the end of the list, so extraction from that field did not work. Extra contracts are now dealt; the first four stay the same, so old saves match.
2. `game/combo.gd:980` `guard()`. A finished reload leaves `reload_time` just under zero, and the check `reload_time<0` then blocked the under-barrel slot. After the first reload the saw, boomstick, torch, jaw and the shove stayed dead until the gun was switched. Check removed.
3. `game/auxiliary.gd:42` `refuse()`. With the bag on, support is called by itself. When a truck, dozer or drop had no free road the call came back with no wait, so it was planned again every frame, with a click and "NO CLEAR ROAD" each time. It now waits 8 seconds and stays silent. Without the bag nothing changed.
4. `game/beast_rig.gd:733` `lie()`. A leg or head shot off a dying beast flies on its own and is freed on landing, but the falling pose still wrote to it: script errors, and a severed limb twitching in the air. Limbs no longer on the body are skipped.
5. `game/haunt.gd:137` `gone()`. A sleeper chosen to carry a gun part was removed when the player walked away, and the part was lost. It returns to the front of the plan and the next body carries it.
6. `game/alpha.gd:310` and `:409` (feed), `game/instincts.gd:140` (Devourer). Both could eat the carrier of a part, so it never dropped. The Devourer could also eat the pursuer, which pays its gold part, and the hoarder. Those are skipped now.
7. `game/post_bag.gd:310` `render()`. Cards could only be picked on the helicopter page, which never comes back after the win. "+1 CARD" from the last Alpha and from every endless Alpha was therefore worthless. After the win the bag page now offers them.
8. `game/operation.gd:302` `leave()`. Maps 30-32 are in the early and the late pool, so a region already cleared could be offered again. Visited regions are left out, as `routes.gd` `reroll()` already did.
9. `game/interface.gd:6` `CODEX`. The enemy total was 90 with 100 enemies in the catalogue. Now 100.

## Open, worst first

1. Book pictures of enemies 90-99. `game/art/hosts5.jpg` is black from cell 10 on (90-95) and `hosts6.jpg` does not exist (96-99, plain grey frame). Needs a new contact sheet and an import. Names, tips and organs are there.
2. A living carrier left behind when the player flies off takes its part with it. Only parts not handed out yet are paid at the Alpha (`game/bag.gd:701`).
3. `game/auxiliary.gd`: a support that never finds a road keeps the call for the whole fight. Falling back to air support would be a design choice.
4. `game/threat.gd:225`: a seventh warning on the ground is dropped without a word, so some mines and blows do nothing.
5. `game/combo.gd:119`: the grenade count is not saved. A load always starts with one.

## Suspected, then cleared by reading

- `entrances.gd` `parts[0]`: every registered car has a part and none is removed from the list.
- Endless events: `events.gd` `pick()` only draws from `POOL`, which holds no traders.
- Training: `bag.setup()` runs on every start, so `bag.on` is right after entering and leaving.
- `touch.gd` `locked_target` and squad targets are checked with `is_instance_valid` before use.
- `LINEAGE`, `BODIES` and `COST` all reach id 99.

## To run later (NOT RUN)

`qa/prestige.gd`, `qa/bag.gd`, `qa/bag_screen.gd`, `qa/beasts.gd`, `qa/supports.gd`, `qa/combos.gd`, `qa/alphas.gd`, `qa/endless.gd`, `qa/persistence.gd`, `qa/routes.gd` if present.
By hand: reload once, then let a zombie come close with an empty slot and with the saw. Win, stay, open the bag from pause and pick the card.
