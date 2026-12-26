# Skinned bodies

Builds `game/bodies/`: one hero, three infected and the shared clips, all on the
same 23 bones. `game/flesh.gd` wears them over the joints of `game/actor.gd`.
Still a sample: the game shows them only when started with `-- --flesh`.

Needs Blender 5.3 (`blender -b -t 4 -P`) and Python with numpy
(`uv run --no-project --with numpy python`). Downloads go to `tools/dl/`, which
git ignores: `style/` (100STYLE takes as .bvh and its two .csv), `base/`
(Universal Base Characters), `ual1/`, `ual2/` (Universal Animation Library).
`RIG_LIBRARY` is the folder of the owner's RigLibrary, `E:/RigLibrary` by default.

1. `loops.py` cuts one steady repeating stride out of each take into `loops/`.
2. `moves.py` picks the clips and writes `moves.glb` and `moves.json`
   (uses `pack.py` for the skeleton, `rigl.py` for RigLibrary).
3. In Blender: `hero.py`, and `zed.py -- zed1` (also `zed2`, `zed3`); `kit.py`
   holds the clothing tools. `shot.py -- hero.glb CLIP 0.5 hero` takes a picture.
4. `install.py ../../game/bodies hero zed1 zed2 zed3` copies everything into the
   game and writes `moves.gd`. Import again in Godot afterwards, with
   `generate_lods` and `create_shadow_meshes` off, or far shadows lose their legs.

Looking at it: `qa/flesh_shot.gd` takes pictures, `qa/flesh_clip.gd` records a few
seconds of play. `frames.py` splits the recorded .avi, `mp4.py` joins the frames.

Sources and terms: `game/bodies/CREDITS.md`.
