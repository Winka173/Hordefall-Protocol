# clothes (section O)
Done and tested: O01-O13. Table of every worn piece: docs/Wardrobe.md.
- Looks: game/wardrobe.gd (data, one mesh per bone, dirt, wounds), attire.gd, heads.gd, trappings.gd, tailor.gd, art/wear.gdshader.
- Moves and six deaths, ally bodies stay (10 at most): game/poses.gd.
- Fitting room behind the workshop: game/fitting.gd.
- Hooks: actor, mastery, main, squad, story, evac, departure, auxiliary, encounter_props, interface, hud, locale. outfit.gd removed.
- Tests: qa/wardrobe.gd (in check.ps1), qa/outfits.gd. Sheets: qa/wardrobe_shot.gd, qa/poses_shot.gd -> qa/clothes-*.png.
Limits: a leap only shows over bodies, pits and fire; a hero wearing all 30 items is crowded; fallen allies are not saved; not measured on a phone.
