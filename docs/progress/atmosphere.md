# Night, dark houses, habits, last run, one hand (step 9, 24 Dec 2026)

Pictures: `qa/air2-*.png`. Test: `qa/atmosphere.gd` (QA_SHOTS picks parts, QA_HERDS=all does seven herds, pictures need a window).

## How it works
- **Hours**: `weather.gd` ARRIVAL. Region 1 afternoon, 2 dusk, 3 dark, 4 deep night. The sunrise on Dawn Field is gone. A region that was already saved keeps its hour.
- **`game/haunt.gd`** (`g.feel.haunt`), only in runs with a bag, not in Endless. State in `op.s.haunt`.
- **Dark houses**: every INFESTED lot. At least one in a region, `lots.gd` turns a quiet lot when none was rolled. 2 to 4 sleepers appear when the player is within 13 m, before the roof opens. Shots, a dash within 4.6 m, a hit or a touch wake them, and one that wakes calls the others. The hero slows to half by himself while they sleep, so there is no button. The region's `item` row of `bag.s.house` lies behind them.
- **Darkness**: `gloom.gdshader`, one sheet over the house that the torch cuts open. `main.gd track` raises the torch by `haunt.dim`.
- **Habits**: metas `sleep` and `habit`. Eat, knock on a door, bang on a car, stand, walk. Newcomers keep one for 18 to 30 s or until they notice the player.
- **Herd**: one per region, 4 to 6 bodies, shape by HABITAT (SHAPES).
- **Last run**: `account.fallen`, set in `operation.finish`. One body, 12 scrap and 4 more per region.
- **Radio**: way to the nearest gun, then to the nearest dark house.
- **Memorial**: `post_desk.gd memorial`, from the lost runs in the history.
- **One hand**: option `one_hand` (More settings, Controls, touch only). `touch.gd` single, auto, pack, big. The big button throws at a pack, an elite or an Alpha, otherwise it dashes. The class skill keeps its own button.
- **Saving**: `main.gd keep()` on app pause, focus loss and closing, also from the pause, bag and region screens.
- **Smoke**: the smoke layers of plume, fire_burst, fire_wind and air_puff are nearly clear around the hero.

## Not checked
- Sound by ear, a real phone, low graphics, balance with the quieter opening.
