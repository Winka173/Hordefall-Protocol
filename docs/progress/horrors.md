# Horrors (100-109) and two flesh Alphas (44, 45)

## Written
- `game/horrors.gd`: how the ten fight. `game/horror_rig.gd`: their bodies, movement and death poses, and the bodies of the two Alphas.
- Rows and dispatches in breeds, beasts (`natives`), threat, actor, feel, voices, reactions_body, wreckage, catalog, names_vi, adaptation, specimens, last_hits, interface (codex totals), tactics, alpha, alpha_rig, titan_rig, titan_moves.
- `qa/horrors.gd`, and new counts in `qa/roster.gd`, `qa/families.gd`, `qa/bestiary_shot.gd`.

| id | name | idea | answer |
|---|---|---|---|
| 100 | Sewn Twins | tear into two at half health | one big last blow |
| 101 | Corpse Heap | eats bodies and grows | fire, lure it away |
| 102 | Long Walker | moves only while not faced | keep facing it |
| 103 | Larva Matron | gives birth behind the line | shoot the straining belly |
| 104 | Skinless Infant | scream, three rolls, helpless | cover, then punish |
| 105 | Post Bearer | pole falls straight ahead | step aside |
| 106 | Crow Man | scatters when shot, gathers on you | leave the mark, blasts |
| 107 | Gallows Lurker | drops from above, grabs | step away, ice |
| 108 | Two-Headed Convict | second lash leads the runner | stop after the first |
| 109 | Flesh Wall | blocks the way, turns slowly | shoot the back |
| 44 | The Kennel Mother | three bites in turn, calls hounds | stay behind it |
| 45 | The Charnel Hill | wave of dead, thrown bodies | leave the front, change direction |

## Checked
- Last parse check: no error in these files. The one failing script is `area_strand.gd` (not part of this work): `WATER` already exists in its parent `area_fill_lots.gd`.
- One picture run of all twelve standing bodies, looked at once. After it the open hip joint of the Gallows Lurker was fixed, not photographed again. Attack and death poses were not looked at.
- Nothing was played: fights, spawning, saves and Alpha attacks are written, not run.

## Unfinished
- No portraits: hosts6.jpg (96-111) is missing and tiles 4, 5 of titan0.jpg are blank. The gallery shows nothing there.
- Health, damage and pace are first guesses.
- Thorn Stag (98) has body kind 5, so the common acid spit in main.gd also applies to it. Not changed.

## To run later (NOT RUN)
- `qa/horrors.gd`, `qa/roster.gd`, `qa/prestige.gd`, `qa/families.gd`.
- `qa/telegraphs.gd` still loops over 44 Alphas (lines 88, 376, 399, 426). Raise it to 46 first.
- Portrait bake with `qa/families_shot.gd` (QA_BAKE), then an import.
