# Menus, bag screen and fight HUD (24 Dec 2026, evening)

Pictures: `qa/ui-14-b1-*.png` (menus), `qa/ui-14-b2-*.png` (pause, decision, collection), `qa/ui-15-bag-*.png` (bag screen and fight).

## Before a run
- Title, then one screen (`post_desk.gd` brief): class picture with arrows, one line, three difficulties, START. A locked class shows the deed that opens it and HIRE for 35.
- Difficulties set `g.danger` to 0, 3, 8 (`interface.gd` LEVELS). The choice is kept in `account.level`.
- Base (`archive`): classes and looks, collection, firing range, settings. One currency (credits). An old arcade save still gets a continue button.
- Collection pages: `interface.gd` BOOK. New groups `mix` (20 formulas) and `part` (36 parts, old `mutation.N` entries count). The other groups are still recorded, not shown.
- Settings: five on the first page, controls and display behind it. Stick size, clearness and left hand are in the layout editor.
- The firing range opens from the base while a run is saved. The run comes back on leaving.

## Bag (`game/post_bag.gd`)
- State `paths`: gun with five slots, bag, leftovers, upgrades, two regions. On top, one at a time: card choice, merge, bag choice, leave question.
- State `bag`: the same without upgrades, cards and regions. From the pause page and the final decision.
- Tap an item, then a lit place, or tap the item twice. A full bag swaps and loses nothing.
- Kept items go into the bag on leaving. Without room the helicopter waits and says why.
- `hud.step(way)`: nearest button in a direction, for keys and pad.

## Fight HUD (`hud.gd` carried)
- Skill, dash, grenade with regrow time, gun card. The picture or the small gun above swaps, the number reloads. Scrap top left, medkits beside the health bar.
- Gone in runs with a bag: skill points, rewards, squad order, support call, tools, carried organs.

## Hidden, code and saved data still there
Research, goals and records, run history, starting kit, find-more-of, rules, seed, tool and gun choice, workshop, skill tree, synergies, fitting room, advanced gear, relics of the old reward screen. Samples stay in the account.

## Tests
- `qa/bag_screen.gd` presses the drawn buttons (needs a window). Options: QA_LANG=0, QA_TEXT=1.16, QA_SHEET. Passed at 1280x720, 1024x768, 2400x1080, English, large text.
- Changed on purpose: `lab.gd` and `prestige.gd` (every run starts with a pistol and no kit), `words.gd` (one dropped phrase), `screens.gd` (new flow), `paint.gd` (counts region buttons only with a window: headless never draws).

## Open
- Not tried on a real phone.
- Merged guns can have long names. They wrap to two lines on the bag screen and shrink in the fight.
- The old classic screens (shop, armory, journal) keep the old layout. Nothing in the menus opens them.
