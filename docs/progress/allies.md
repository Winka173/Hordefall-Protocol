# Allies and class sides (25 Dec)

## Nine machines that used to be out of reach
Rule in `game/variety.gd` `need()`: a helper comes because of something the player can see. One of a kind at a time, everything else still follows the gun.

| Seen | Turret | Drone |
| --- | --- | --- |
| Health below 42% | Medical: +4 HP every 4 s, also the worst wounded friend | same |
| 4 bodies within 3.3 m | Shockwave: blows all within 3.9 m away every 3.2 s | |
| Last armor plate lost (30 s) | Bastion: draws the horde, one plate every 15 s, shields for friends | Shield |
| 2 friends below 70% | Repair: +9 machines, +5 the living, every 4 s | same |
| Fog, storm or darkness | | Scout: marks the worst foe, +15% gun damage on it |
| 15 bodies within 12 m | | Carrier: sends out swarms, two at most |

- Order of the table is the order of importance.
- The lasting drone of the Drone Operator keeps such a body at least 18 s and rests 8 s after it. Only low health may interrupt, after 5 s.
- Bastion and Carrier also come from the great skill (Fortress Engineer, Drone Swarm) and from the card "Mechanical / Drone Evolution".
- Every class meets them: every second radio answer is the turret that is needed, and the drone pilot and turret specialist among the soldiers use the same rule.
- A body biting a friend can now be pushed off it (`squad.gd` `intercept()`). Before, no shove moved it, also not the one of a shotgun or dash.
- Models in `squad.gd` `helper()`, one shared mesh for each kind.

## Class sides
- `game/crest.gd`: a sign and a colour for each of the 32 sides. Left is round and amber, right a diamond in teal.
- On the card, on top of the card page (one pip for each card taken), on the skill button and in the bag when nothing is selected.
- Eight classes had no difference between their sides (Assault, Engineer, Commander, Demolitionist, Berserker, Necromancer, Alchemist, Scavenger). Each side now changes the great skill, texts in `identity.gd` `TEXT`.

## Colour of the gun on friends
- Turrets, squad and risen shoot in the colour of the element they share, drones in light blue when they share a shape (`calling.gd` `tint()`).
- Bounce, pierce and split of a drone used to look and work alike. Now two hops, a line through the pack, three splinters.

## Tests
- `qa/helpers.gd`: PASS headless (last state) and in a window (before the last fix to `intercept()`). Each of the nine appears by the rule and does its work; also radio, shot colour, sides, texts, card page. In the headless run the Drone Operator's drone turned at most twice in 24 s of swinging health.
- `identity`, `calling`, `talents`: PASS headless before that last fix, `allies` after it.
- Pictures: `qa/allies-helpers.png` (nine machines at play distance), `qa/allies-cards-*.png`, `allies-bag*.png`, `allies-button.png`.
- The test switches off biting and new arrivals and sets health, armor and fog by hand. No full region was played.

## Open
- Limits (42% health, 4 and 15 bodies, +15% on a marked foe) and the eight new ultimate forms are first guesses, not balanced.
- The 32 signs were not looked at one by one, only those of the Drone Operator.
- Not tried on a phone. Nobody listened to the horn (`pw_slam`).
