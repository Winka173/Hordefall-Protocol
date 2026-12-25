# Bodies of the infected

Told apart at the play camera (about 50 px tall) by outline, size and bearing, not by colour. Pictures only: speed, health, damage, hit width and rules do not read any of it.

## Ordinary kinds

A seed picks the body, so a crowd of one kind is no longer a row of twins.

| Body | Reads as | Kinds |
|---|---|---|
| Fat | round belly, thick legs | 1, 2 |
| Gaunt | thin, hanging arms | 1, 4 |
| Bent | folded forward, hump | 1, 4 |
| Broad | wide shoulders, arms held out | 1, 2 |
| Small | about four fifths of a man, big head | 1 |
| Long legs | tall, stilted | 1, 2 |
| One arm | old stump, strikes with the other arm | 1, 4 |
| Sprinter | thin, leaning into the run | 3 |
| Spitter | swollen throat and chest | 5 |

## Roles

- Every species has its own height and width, and one part that breaks the outline: Riot a shield as tall as itself, Hammer one huge stone arm, Electrician a mast, Bone Shooter a bow, Titan Spawn two tusks, Sprinter on all fours, Tesla an arc between coils, Bio-Mechanical a crane arm.
- The twenty Story and Arcade mutations and their specialist species now share one outline per role, so a Bomber looks the same in every mode.
- Elites carry a larger crest, and each of the 32 has its own shape and frame.
- Fixed on the way: the special bodies of breeds, beasts and horrors built on kinds 1-5 were covered with town clothes on their first live frame.

## Files

`game/builds.gd` (new), `forms.gd`, `rags.gd`, `strains.gd`, `feral.gd`, `breed_rig.gd`, enemy branches of `actor.gd`. New check: `qa/crowd_shapes.gd`.

## Measured

Shape distance is 1 minus the overlap of two black outlines at play size, 0 is the same shape.

| Set | Closest pair before | after | Pairs under the limit, before | after |
|---|---|---|---|---|
| Story and Arcade roles (35) | 0.052 | 0.291 | 19 under 0.22 | 0 |
| Specialist species (70) | 0.086 | 0.290 | 14 under 0.24 | 0 |
| Breeds, beasts, horrors (30) | 0.208 | 0.300 | 4 under 0.30 | 0 |
| Elites (33) | 0.083 | 0.222 | 164 under 0.20 | 0 |

A crowd of 25: 502 draw calls before, 504 after; the same 214 parts; 153 and 155 meshes; 89,048 and 89,568 triangles. A frame of 25 walking 425 and 363 us (one run each, so no real change). Mesh memory of the whole test run 36 and 41 MB.

Among 80 ordinary ones the mean distance rose from 0.476 to 0.541. The nearest twin did not improve (0.204 and 0.187), because the bodies are a fixed set of shared meshes.

Pictures: `qa/crowd-before-after-*.png`, before on top.

## Tests

Passed: crowd_shapes, specimens, gore, feel, motion, families, beasts, horrors, alphas.

`spectacle` fails with "no alarm". The car placement in `garage.gd` and `district.gd` changed, so the first car the test finds is a burnt-out wagon (state 3), and those never sound an alarm. The test should skip cars in state 3.

## Left

- The painted photos in the codex (`art/hosts*.jpg`) still show the old bodies of the redrawn species.
- Not tried on a phone.
