# Sources of the bodies and their moves

| Source | Used for | Terms |
| --- | --- | --- |
| Universal Base Characters, Quaternius | base meshes and hair of `hero.glb`, `zed1..3.glb` | CC0 |
| Universal Animation Library 1 and 2, Quaternius | clips `U_*` | CC0 |
| The 100STYLE Dataset, Ian Mason | gaits `Zombie_*`, `Drunk_*`, `DragLeftLeg_*`, `DragRightLeg_*`, `BentForward_*`, `Heavyset_*`, `LimpLeft_*`, `Rushed_*`, `Swat_*`, `Neutral_*`, cut into loops and moved to our skeleton | CC BY 4.0: name the author and say that it was changed |
| Meshy clips from the owner's RigLibrary | `Mummy`, `Limp`, `Stumble`, `Unsteady`, falls `D_*`, `M_Scream` | depend on the owner's Meshy plan, NOT CHECKED |

Before a release:
- the 100STYLE line must be readable inside the game;
- the owner confirms the Meshy plan, or those 12 clips are dropped from `tools/bodies/moves.py`.
