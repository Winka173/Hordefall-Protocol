# Sixteen class bodies

Each class has its own build, one big part that breaks the outline from above, one colour area and its own bearing. Pictures only: speed, hit width, damage and the line of a shot do not read any of it.

| Class | Body | Signature | Colour |
|---|---|---|---|
| Assault | square, fit, feet apart | breaching shield slung askew on the back | brick red |
| Engineer | short, sturdy | hydraulic crane arm over the left shoulder, own left arm is a machine | yellow |
| Drone operator | slim | four-rotor drone docked on the back, mast | teal |
| Commander | tall, upright | coat to the boots, shoulder cape, banner over the head | khaki, rust banner |
| Juggernaut | 1.1 tall, widest, small head | shoulder plates, furnace with two stacks | steel |
| Mutant | bent double | one overgrown shoulder and arm, long spines | pale green |
| Sniper | 1.1 tall, thin | wrapped barrel from calf to over the head, ragged cape | dark moss |
| Demolitionist | round, waddles | four shells fanned out, shells round the belly | rust brown, orange |
| Medic | light | bag in the shape of a cross, wider than the shoulders | white |
| Berserker | V shape, thick arms | crossed double axes, fur, big horns | skin and fur |
| Necromancer | gaunt, stooped | bell-shaped robe, ring of ribs with a lit skull | purple |
| Alchemist | short, pot belly, leans back | glowing round flask, copper pipes in a loop | acid yellow |
| Phantom | thin, crouched | long scarf to one side, blades across the hips | night blue, ice scarf |
| Technomancer | upright | two tesla coils with an arc | blue, copper |
| Scavenger | 0.86 tall, bent | basket twice his width, mat, tyre, pots | beige |
| Gambler | lean, leans back | metre-wide hat, two long coat tails | emerald |

## Files

- `game/physique.gd` (new): the numbers. Clothes and found gear are drawn for one plain body and bent to the build while the mesh is made, so a belly carries its plates and pouches. Still one cached mesh per bone.
- `attire.gd` (packs, tails, machine arm, colours), `heads.gd` (hat, cap, horns), `wardrobe.gd` (hook, cache key per class).
- `actor.gd`, hero branch only: height, stoop, sink, feet apart, waddle; a roll goes higher with a tall load; the spare gun hangs behind the pack.
- `arm_pose.gd`: the gun keeps its size and is pushed out by a big chest, elbows and working hands go round a belly.
- `stage.gd`: the class page steps back for tall loads.
- `qa/silhouette.gd` (new): line-ups at the play camera, black shapes, distance of every pair of shapes from four sides (1 - overlap, feet aligned, no gun), grip of every class on every gun. `QA_SET=infected QA_IDS=...` does the same for the infected.

## Checks

| Run | Result |
|---|---|
| silhouette | PASS. Closest pair 0.31 (Assault / Demolitionist, Assault / Medic), mean 0.47, limit 0.30. Before: 0.06 (Assault / Medic), mean 0.25, 107 of 120 pairs under the limit. The first measurement used smaller cells that cut off a few tall parts. |
| grips, 16 classes x 33 guns | worst slip 0.040 m, limit 0.05 |
| guns, roster (headless), outfits, wardrobe, companions | PASS |
| motion | exit 0, empty error list (this test prints no PASS line) |

Looked at: line-up front and back at play size, black shapes, close-ups, walking, shooting and rolling of all sixteen, throwing, healing, leaping and three deaths of two classes, full gear on all classes, the class page for all sixteen.
Not looked at: the line-up at night, severed limbs on the new bodies, a reload in hand on the wide classes.
Pictures: `qa/silhouette-classes-before-*.png` and `qa/silhouette-classes-*.png`.

## Left

- The painted portraits (`game/art/operators0.jpg`) still show the old heads: records, end page and the small class icon.
- Fully upgraded armour (tier 4 shoulders, frame coils) covers part of the build. The signature parts stay visible.
- Lying dead on the back, a big pack sinks into the ground.
- Allies, story pilots and civilians keep the plain body.
- Not measured on a phone. First dressing of a class takes about 20 ms on the test PC, 3900 to 5800 triangles for a bare class.
