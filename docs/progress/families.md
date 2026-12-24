# New enemy and Alpha families
Done, wired into play
- Enemies 80-84 (drowned) and 85-89 (fused): bodies in game/breed_rig.gd, behaviour in game/breeds.gd.
- Alphas 40-43: bodies in game/titan_rig.gd, eight own attacks and phase decks in game/titan_moves.gd, hooks in alpha.gd.
- Hordes 20 and 21, regional spawn tables (Breeds.NATIVE/TIDE/COLUMN), hunts, Endless, encounter lab lists.
- Codex totals, tips, names, loot, organs, portraits (art/hosts5.jpg, art/titan0.jpg), sounds gurgle/splash/servo/jet.
- Saves: enemy meta "breed" (plain values). New world content only when op.tactics.paired(g).
Tests: see the hand-back; qa/families.gd covers the behaviour, qa/families_shot.gd draws the contact sheet.
Not done: pictures of live fights by day and night, balance.
Next step: play one flood region and one military region, then tune Breeds.KIT and Titan.TIME.
