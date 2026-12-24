# Live dismemberment

Everything below is **written, not run**. Nobody has seen it on screen yet. Only a parse check of the ten touched scripts was run, 25 Dec 00:20: all load.

## Files
- `game/sever.gd`: all of it. The table of numbers is at the top. (`game/gore.gd` already existed: it draws blood pools and wall marks for `feel.gd`, and was left alone.)
- Hooks: `main.gd` (`damage`: one line for the living, one for the dead; bite reach), `feel.gd` (setup, tick, pose, fall, one warmed shader), `actor.gd` (`var lost`), `expedition.gd` (save and load), `wreckage.gd` (cut meshes by name, coats, blood off).
- Removed because replaced: `shatter_enemy` in main.gd, `stump` in reactions_body.gd.

## What it does
- Hand, forearm, arm, shin, leg, jaw, half the head. The part follows the side the shot came from, the height of the hit reaction, the gun and chance.
- Hands, forearms, jaws, half heads and the waist are cut from the real body mesh (outfit included), once per mesh, then shared.
- One arm gone: 13 cm less reach and a lopsided walk. Both: 22 cm less, it strikes with the head. Shin or leg gone: it crawls. Head shot off in a kill: it may stagger on for 1-1.7 s.
- Blasts: the upper half may crawl on for 2.4-3.6 s. It is already dead, cannot bite and counts as killed.
- Blades cut two-legged bodies in two at the belt.
- Fire chars and smokes, ice breaks clean with shards, shock keeps the limb hopping, acid drips. Coats stay on parts at rest and in saves.
- Blood off: dry dark parts, no spray, no trail. Low settings: fewer particles, same parts.

| gun class | lost while alive, per full health bar | kill tears something |
|---|---|---|
| light | .20 (about 1 in 6 before death) | .14, critical .4 takes the head |
| pierce | .45 | .60 |
| scatter | .60 | .80, .22 whole body |
| heavy | .70 | .85, .32 whole body |
| blade | .90 | .94, .55 cut in two |
| blast | 1.0 | .95, .42 whole body, .32 crawling half |

## Limits
- Breeds 80-89 never lose legs alive, because the legs and stance warn of their attacks.
- Horrors (breeds 20 and up, still being built by another helper) lose nothing alive and come apart on death.
- Rat kings lose nothing alive. Bats lose legs only. Specialists 21-28 only come apart on death. Alphas shed plates and horns, never limbs.
- **Balance changed:** before, almost every ordinary zombie under 41 % health was crippled or lost an arm. Now that is rare, so more of them reach the player at full speed.
- Heavy guns used to burst every body. Now about a third, the rest lose single parts.
- The first cut of each new mesh reads it back from the graphics driver. The cost was not measured.

## To run later (NOT RUN)
1. `qa/gore.gd`, headless, then windowed for `qa/feel-sever.png`. It is in the list of `qa/check.ps1`.
2. `qa/destruction.gd` and `qa/feral_hits.gd`: one assertion each changed to the new rules (blood off still breaks bodies; a heavy hit cripples by chance).
3. `qa/feel.gd`, `qa/expedition_save.gd`, `qa/persistence.gd`, `qa/sections.gd`, `qa/alphas.gd`.
4. Look at stump size on Grave Bear and Dread Tusker, jaw cuts on masked heads, and long coats cut at the belt.
5. Balance bots at danger 3 and 8, because of the change above.
