# Six prompts against the code (25 Dec 2026)

Reading only. Result and larger gaps: `docs/Prompt-status.md`.

## Done (written, not run)
- `game/variety.gd` (new): `help` picks the support that comes by itself, `kind` the turret, drone, soldier or minion, `tick` rebuilds the operator's own drone when the parts change, `calls` the extra events of Endless.
- `game/honors.gd` (new): the thirty badges for runs with a bag, with how to earn them. Shown in the collection book.
- `events.gd plain`, `front.gd next_event`: in Endless `pick` used one fixed random stream, so the same event came every time and chains were dropped.
- `operation.gd`: hooks for the above; support also comes in Endless; history rows keep `fit` and `cards`.
- `skills.gd`: summons ask `Variety.kind`. `identity.gd side`: counts cards when there are no nodes, else the second branch never applied.
- `post_bag.gd`, `post_desk.gd`: shop and merge on the bag page after the win, a gold hint for a waiting card, the memorial opens the history. `archive.gd fitted`: parts and cards of a past run.
- `feats.gd`, `cosmetics.gd`: conditions that asked for removed systems. `bag.gd NATIVE`: maps 30-32.

## Unfinished
- The eight larger gaps at the top of `docs/Prompt-status.md`.

## To run later (NOT RUN)
- qa/endless.gd, supports.gd, allies.gd, companions.gd, reinforcements.gd, service.gd, screens.gd, bag_screen.gd, persistence.gd, prestige.gd, ascend.gd.
- By hand: win, stay, buy and merge from pause. Three Endless events in a row must differ. A fire part on the Drone Operator changes the drone once. The memorial opens a run with a bag and one without.

## Weak or unsure
- Balance: turrets and drones have other ranges and rates than the plain ones. Flame, swarm and rapid kinds reach only 5.5 m.
- Vehicles may now arrive during the assault in the regions.

## Parse check
- The first one named no error in these files, but it stopped on unfinished area files of other work and never reached PASS. `identity.gd` and one line of `variety.gd` changed after it.
- A second check ran out of time without output, so those two late edits were only re-read.
