# Collection showroom (25 Dec 2026)

`game/showcase.gd`, written. `showcase.gd` and `interface.gd` pass a load check in Godot. The pages were never opened or seen on screen.

## Done
- List on the left (8 rows), real model in the middle, name and short facts on the right. English and Vietnamese.
- Pages: combinations (20 pairs and the 12 secret guns), parts, guns, zombies, Alphas, vehicles (39, all visible from the start), places (photo, no model). Black boxes and badges keep the old list.
- The model turns by itself, walks, rests and attacks every 6 seconds or so. Drag with finger or mouse, right stick on a pad, wheel to come closer. Reduced effects: no turning, no shadows.
- Guns show the element and form of the saved run, or what they are born with. Two fields on the page try others on. Nothing is saved.
- Not met yet: black outline, `?????`, and where it lives.
- List pictures of zombies, Alphas and vehicles are taken once from the model (112 px, 32 kept).
- Built in slices of 2.6 ms a frame, creature and vehicle meshes on worker threads (`Geo.lazy`). Ten models kept, one shown. The node frees itself when the page closes, finishes meshes still pending and takes the meshes it added out of the shared stores.

## Hooks
`game/interface.gd`: `BOOK` has 30 (vehicles), `Showcase` and `show`, one guard line before `"database":`, one line in `choose`.

## Adding things
- New infected or Alpha: nothing, if it is in `C.ENEMIES`/`Threat.BODIES` or `C.BOSSES` and builds through `Specimens.mount` or `alpha_rig.attach`. Attack names for breeds come from `KIT` in breeds, beasts and horrors (`kit()`).
- New vehicle: a row in `FLEET`, and a branch in `assemble()` if it is not a Garage kind.

## To run later (NOT RUN)
- Any picture of the pages: layout, camera fit, long Vietnamese texts, large text, 1024x768.
- `qa/screens.gd` with QA_ONLY=codex, `qa/paint.gd`, `qa/specimens.gd`, `qa/items.gd`: they page through the collection.
- Frame times while paging. Drag on a phone, right stick on a pad.

## Weak or unfinished
- One build step cannot be split. The first call of a large Alpha, or a gun with a painted finish, may take longer than the slice.
- Ordinary infected use the plain walk here, without the limps and gaits of the field.
- High leaps of Alphas are lowered to stay in the picture.
- No test script of its own.
- `Codex.portraits`, `Codex.parts` and `Codex.mixes` are no longer reached from the collection.
