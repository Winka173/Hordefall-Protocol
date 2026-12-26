# Skinned bodies

Builds `game/bodies/`: the 16 classes and other living people, 22 infected, six
four-legged beasts and the shared clips. `game/flesh.gd` wears the people and the
infected over the joints of `game/actor.gd`, `game/pelt.gd` the beasts. This is the
standard look since 26 Dec 2026; `-- --old` starts the game with the old make.

Needs Blender 5.3 (`blender -b -t 4 -P`) and Python with numpy
(`uv run --no-project --with numpy python`). Downloads go to `tools/dl/`, which
git ignores: `style/` (100STYLE takes as .bvh and its two .csv), `base/`
(Universal Base Characters), `ual1/`, `ual2/` (Universal Animation Library).
`RIG_LIBRARY` is the folder of the owner's RigLibrary, `E:/RigLibrary` by default.

1. `loops.py` cuts one steady repeating stride out of each take into `loops/`.
2. `moves.py` picks the clips and writes `moves.glb` and `moves.json`
   (uses `pack.py` for the skeleton, `rigl.py` for RigLibrary).
3. In Blender: `hero.py`, `people.py -- j0 ...` for classes and people, and
   `zed.py -- zed1 ...` for the infected; `kit.py` holds the clothing tools,
   `skeleton.py` the bones. `lineup.py -- out.jpg names ...` pictures them.
4. `beast.py [dog hound mastiff tusker bear stag]` grows the beasts out of soft
   shapes, without Blender (`uv run --no-project --with
   numpy,scikit-image,fast-simplification python`). `strides.py
   game/bodies/strides.gd` fits walks and runs of real animals to their legs: run
   it again when a leg changes. `zoo.py -- out.jpg beast90 ...` (Blender) pictures them.
5. `install.py game/bodies names ...` copies bodies into the game and writes
   `moves.gd`. Import again in Godot afterwards, with `generate_lods` and
   `create_shadow_meshes` off, or far shadows lose their legs.

Looking at it: `qa/flesh_zeds.gd` shows rows of infected and beasts, `qa/pelt.gd`
beasts losing limbs, `qa/flesh_shot.gd` takes pictures, `qa/flesh_clip.gd` records a few
seconds of play. `frames.py` splits the recorded .avi, `mp4.py` joins the frames.

Sources and terms: `game/bodies/CREDITS.md`.
