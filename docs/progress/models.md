# Models: characters, infected, Alphas, props

Study and sources: docs/study/models.md.

Written: game/forms.gd, growths.gd, alpha_forms.gd, evac_craft.gd, qa/study_models.gd (line-up pictures).
Changed: rags.gd (outfit per ordinary infected), actor.gd (form hook), alpha_rig.gd, art/headgear.gd, art/surface.gdshader (glow of growths), attire.gd, trappings.gd (eye), combo_look.gd (`underside` 2 and 3), reactions_body.gd (Alpha sway), departure.gd (train, boat), scenery.gd (`tale`, layout 6 and up).
Hooks elsewhere: specimens.gd, strains.gd, wreckage.gd, mastery.gd (class colours).

Mesh keys: `form%d`, `crest%d`, `mantle%d` and `mantle%d/part`. wreckage.gd rebuilds them from the key. `mantle%d` without a slash is kept for debris in older saves.

## To run later (all NOT RUN)

roster, families, alphas, alpha_art, outfits, wardrobe, specimens, motion, departure, consequences (cold Alpha debris), feel, look, soak.
Draw calls and triangles with 25 foes: not measured before or after.

## Seen in pictures (one run each, layout 5, day)

Infected 0-59, elites 0-31, Alphas 0-39, the sixteen classes, the eye on the hero's head. Infected 40-59 and elites were seen before the glow was toned down.

Not seen: infected 60-79, night, train and boat, boomstick and torch on a gun, Alpha sway in motion, prop variants of layout 6, the brighter prisoner orange.
The parse check timed out before it reached all scripts. The picture run loaded the game with these files; two small edits came around or after it (prisoner colour, `mantle%d` key).

## Still weak

Ordinary infected share one swipe attack. The weak-point growths on Alphas look much alike.
