# flesh: skinned bodies (26 Dec 2026)
Approved by the owner on 26 Dec 2026 with the closer camera (15). Standard look since then; `-- --old` shows the old make.

Done
- 16 classes, pilots, allies and townspeople; 22 infected bodies for all common outfits and species 10-79; breeds and Alphas keep their parts and walk by recorded gaits.
- The stray and five beasts (90, 91, 93, 94, 98): one smooth skin, walks and runs of real animals, torn hide, limbs that come off (`pelt.gd`).
- Rats, centipede, spider, maw, bat, horrors and titans keep their built bodies; the old vein pattern on them is faint now.
- Ground: weeds, leaves, pebbles, paper and twigs by the painted floor.
- Sources named in the licence page; a class not yet hired is dark all over.

Round shapes for what is still drawn from blocks (`game/soft.gd`)
- `Geometry.soft` turns prisms into lumps, rods into limbs, boxes into worn blocks. On for every infected, elite, Alpha and breed (`actor.gd`, `breed_rig.gd`), off for heroes and buildings.
- New heads, arms, talons and spider body for mutations 21 to 28 (`feral.gd`).
- `Soft.leaves`: crowns, hedges and bushes of leaf sprays, in place of boulders of green.
- Impact cracks are dark fissures with a thin seam of light, lasting spills carry veins, the action button is as wide as its words.

Checked in hidden runs
- Rows of all bodies standing and walking; 16 classes rolling, throwing, loading, dying; lost limbs and their meshes cut again as after a load; `qa/beasts.gd` (fights of the ten beasts); play clips with infected and with beasts.
- Regions 0 to 29 by day, four of them by night; since the new trees only 4, 7, 9, 11, 22, 23 and 26 to 29.
- All species, 32 elites, 9 Alphas and 8 breeds in rows; a six second fight with special infected; `qa/flesh_pieces.gd`, `qa/timber.gd`, the picture part of `qa/telegraphs.gd`.
- First meeting with a breed costs 8 to 20 ms once (3 to 7 before). A crowd of 25 special infected: 0.93 against 0.74 million triangles in the picture, same frame time on this machine.
- 25 infected: 3.2 ms a frame against 1.9, 164 draw calls against 530. 25 beasts: 2.6 against 2.0 ms, 136 against 702.

28 Dec
- `Flesh.nod()` gives the pose of a head and stands for the one shot off; before, a headless body raised a script error in each frame.
- Plates of the fourth gear tier carry the colour of the class, not one orange for all, so classes stay apart from afar.
- Lost limbs are the same after a load (`qa/gore.gd`), a lying body lies (`qa/feel.gd`).

Not checked: phone.
