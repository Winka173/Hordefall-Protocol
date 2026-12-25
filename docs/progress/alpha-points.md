# Alpha weak points, portraits, old models (25 Dec)

## Weak points: `game/alpha_points.gd`, `alpha_point.gdshader`
- 11 kinds for 46 Alphas (heart, sac, reactor, brain, tank, eyes, nest, ice, magma, maw, lantern); the table `KIND` holds kind and colours, `SPOT` the place on the body.
- One language: lids open and the core pulses amber when a shot counts; shut and coal dark when it does not; a burst point sprays, then stays as an open wound. No circles, no markers.
- `exposed()` asks the same things as `Alpha.resist()` (flank, rest after an attack, the Warden's shield). Change one, change both. Damage numbers and rules are untouched.
- Fixed on the way: the pair was listed the wrong way round, so shots from the right broke the point on the far side. `qa/alphas.gd` checks it ("wrong side burst").
- One mesh and one draw call per point; lids and pulse move in the shader.
- See all: `qa/alpha_points.gd` (QA_IDS, QA_TURNS, QA_DARK=1, QA_OUT).

## Portraits: `qa/portraits.gd`
- Lights and renders the real models into the sheets in `game/art` (4x4 tiles of 256 px). They show on the death page, run history, base page and class icon. The collection shows the live model.
- `operators0.jpg`: all sixteen classes, new bodies and headgear, rifle in hand.
- `hosts5.jpg`, `hosts6.jpg`, `titan0.jpg`: ids 80-109 and Alphas b40-b45. There are no bodies 110 and 111, those two tiles stay black.
- `hosts0-4.jpg`: 20 species whose painting lacked the part that now tells them apart: 11, 15-18, 21, 27, 29, 34, 35, 38, 39, 43, 55, 57, 60, 64, 73, 76, 78 (list `REDRAWN`). They get muted colours and inked edges (`mute`) to sit beside the paintings. The other 60 paintings stay; 37, 47 and 71 also changed outline, but their ice still matches.
- Run again after bodies change, with a window (hidden desktop, not headless): `godot --path game --script ../qa/portraits.gd`, then `godot --headless --path game --import`.
- QA_IDS=96,b44,c0 picks tiles (c0-c15 classes). With QA_OUT=file.png it gives a contact sheet only and writes no art. `FRAME` holds the crop per body.

## Train, boat, class smoke
- `evac_craft.gd`: rust runs and roof flakes on engine, coach and boat; new `freight()` for the Story crossing (shunter, ore hopper, box van with wheels, buffers, couplings) in place of three plain boxes in `district.gd`.
- `departure.gd`: real rail section with a polished head, spikes and ballast, no yellow road line beside the track.
- `wake.gdshader`: foam sheet that breaks up behind the boat, one plane.
- `powers_fx.gd`: the faceted puffs are gone, class smoke uses the soft smoke of `air.gd`.
- Pictures: `qa/evac_film.gd` (QA_PART=4,5), `qa/feel.gd` (QA_PART=classes).

## Checks
- PASS: alphas, specimens, departure, paint, spectacle, story (headless), feel (QA_PART=classes), evac_film (parts 4 and 5). All scripts in `game/` load.
- Looked at: contact sheets of every new portrait, death page, run history, base page, the Story train crossing at night.
- Departure film: at most 46 draws and 147,000 triangles with the train, 39 and 35,300 with the boat.

## Left
- The redrawn species are real low-poly models and look blockier than the painted heads beside them.
- The class portraits on the class page in low graphics were not looked at. Nothing here was tried on a phone.
