# Guns (section G)
## Done, tested and seen (qa/guns.gd PASS, windowed and headless)
- G01-G03, G05-G08, G10, G11, G14. 33 models, two-hand IK, moving parts, reload families, cases and magazines that stay, spare gun on back/hip, dropped guns, 4 tiers, 4 finishes.
- Pictures: qa/arms-14-after, -after-side, -after-turn, -reload, -tiers, -finishes, -organs, -ground (.png).
## Done, not confirmed by picture
- G09 smoke (glow is visible). G12 gun tier per ally role (squad.gd uniform). Real guns on Story and salvage crates (litter.gd lay): code runs, crate height not looked at.
## Not done
- G04 extended magazine. G13 hammer, chainsaw, grenade, molotov, mine models (main.gd place_tool / lob still use old props).
- No timing taken on a phone. 33 models build in 10-35 ms each on this PC, on first use.
## Test round 24/12
- PASS: guns, kits, persistence, marks. destruction ended with Errors [] but logs freed-object errors from air.gd:241.
- FAIL, cause not traced: outfits "equipment after disk"; operation "rescue, supply, resumed support" (also listed in events.md); companions "second strike after cooldown"; specialists "permanent protection"; paint "gallery cache"; words: 3 biome strings. Shader error "Redefinition of 'phase'" comes through wreckage.gd:178.
- Not run: legacy, survive, soak, recovery, aftershock, prestige, departure.
## Files
- New: game/arsenal.gd, smith.gd, arm_pose.gd, gun_rig.gd, gun_dress.gd, litter.gd, ember.gdshader; qa/guns.gd (in qa/check.ps1).
- Hooks: weapons, actor, gun_fx, outfit, recovery, main, salvage, story, squad (.gd); qa/outfits.gd.
- qa/armory_sheet.gd still refers to the removed Arms.meshes and will not run.
## Next step
- Add tool props (G13), extended magazine on the mag part (G04), close ally picture (G12).
