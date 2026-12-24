# Secret gun recipes (25-12-2026)

A certain gun with a certain element and shape gets its own name, look and one behaviour. No button, screen or currency was added. Data and behaviour: `game/recipes.gd` (all numbers in `LIST` at the top). Pictures and gun pieces: `game/recipes_look.gd`.

## State
- Done: twelve recipes, two pieces under the barrel, hooks, collection page, Vietnamese names, test scripts.
- Checked: a load check of the nine game files touched and both `qa` scripts, all parse (25-12, 00:35). The check of the whole project ran out of time without a result.
- **Written, not run**: everything else. Two picture runs with `qa/recipes_look.gd` hit their time limit and made no picture. No recipe has been seen in play, and no strength was measured.
- Unfinished: looking at the pictures, tuning.

| No. | Name | Guns | Element + shape | Also needs | What happens | On the gun |
|---|---|---|---|---|---|---|
| 0 | Flame Wheels / Bánh Xe Lửa | Flamethrower | Fire + bounce | | Burning wheels roll down the road, bounce off walls, leave strips of fire | Spinning wooden wheel with coals |
| 1 | Slow Fuse / Ngòi Nổ Chậm | Pistol, burst carbine, lever action | Fire + spread | | A spark runs along a cord from body to body, each one pops | Three sticks and a burning cord |
| 2 | Catherine Wheel / Pháo Hoa Xoay | Saw launcher | Fire + split | | The saw spins in place, three spiral arms of fire | Pinwheel on the side |
| 3 | Clothesline / Dây Phơi Xác | Lever action, longshot, rail lance | Shock + pierce | | A sagging live wire stays between two bodies, holds and shocks whoever touches it | Two insulators and a wire with a rag |
| 4 | Private Storm / Cơn Giông Riêng | Auto shotgun, shotgun, double barrel, shard fan | Shock + spread | | A small thundercloud follows the pack and strikes six times | Lightning rod with a weather vane |
| 5 | Rolling Thunder / Sấm Lăn | Arc rifle, fork coil | Shock + burst | | A ball of lightning rolls on, shocks those nearby, then bursts | Plasma globe |
| 6 | Icicle Nails / Đinh Băng | Recall bow, nail gun | Ice + split | | Drives the body back up to 6 m and nails it to the wall, icicles grow around | Row of ice nails, frosted muzzle |
| 7 | Snowball / Cầu Tuyết | Belt fed LMG, cryo gun, frost buck | Ice + burst | | Rolls, carries bodies along, grows, breaks on a wall or on a giant | A small snowman |
| 8 | Ice Barricade / Lũy Băng | Shotguns, scrap cannon, frost buck | Ice + pierce | | A wall of ice across the way for 2.8 s. Alphas break it | Ice cheeks on both sides |
| 9 | Sixth Round / Viên Thứ Sáu | Revolver, cinder six | Acid + burst | | Every sixth round melts a real pit that drags bodies in | Ring of six rounds, the green one comes up last |
| 10 | Jumping Jelly / Thạch Nhảy | Rifle, twin SMG, burst carbine, leech carbine | Acid + bounce | Tendon or Tentacle | A lump of acid with eyes hops from head to head and grows | The jelly sits on the gun |
| 11 | Bubble Gun / Súng Bong Bóng | Air rifle, sonic cannon | Acid + split | Lung | Lifts up to three bodies in bubbles, then bursts | Bubble ring and a bottle |

## Choices
- A recipe is found when its trick happens the first time: name, one line, sound. From then on the gun carries the name and the piece. Each round about to trigger it is drawn differently in flight.
- Kept as `mix.20` to `mix.31` in the account. In the collection, page GUN COMBINATIONS, the square shows the name in gold ("?" while unknown). The second page of the same group lists all twelve with gun, name and line. The total there is now 32.
- Between two tricks the ordinary combination goes on at 85%. Strength follows part rank, cards and super elements, as for the other pairs. Alphas and giants are not lifted, nailed, pulled or carried.
- The firing range announces recipes but does not save them, and needs no Tendon or Lung there because its table has no slot for them.
- Reduced graphics draw fewer flames, bolts, icicles and drops.

## Two new pieces under the barrel (items 36 and 37)
- Bug Zapper / Vợt Muỗi, fine: 50, 34, 22 to three bodies and a short stun.
- Spring Glove / Găng Lò Xo, common: 62, throws the body, 28 to those right behind it.
- They join the three ordinary pieces a searched house can hold (`enter` in bag.gd), so the number of parts per region is unchanged. The part page has ten columns now.

## Hooks
combo.gd: `forget, sweep, title, mark, cone, skips, takes, lane, under, tick`, one line each, plus two names in UNDER. combo_look.gd: draw, dress, underside, glove reach. Also bag.gd (two rows, house list), post_bag.gd (two icons), codex.gd, interface.gd (totals), names_vi.gd, qa/check.ps1.

## To run later
- `qa/recipes_look.gd` with `QA_LOOK=recipes`: picture sheet. Needs more than 115 s on a busy machine.
- `qa/recipes.gd` NOT RUN. `QA_RECIPE=n` for one recipe, `QA_POWER=1` prints clear times with and without the trick. With a window it saves `qa/p19-recipe-N-a.png` and `-b.png`.
- NOT RUN after the hooks: combos_a, combos_b, combos_c, combos_live, bag, bag_look, bag_screen, items, screens, prestige.
- To look at: gun pieces against optics and grips (they may overlap), cloud height above the hero, glare of many flame wheels, how the jelly's eyes read from the play camera.
- Unmeasured: strength against the BAL table. Expected strongest: Slow Fuse and Catherine Wheel in dense packs.
