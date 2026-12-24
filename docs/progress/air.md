# Air (section A: smoke, dust, mist, local light)
State: wired into the game and running. See the last lines for test status.

Seen working in pictures (qa/air_shot.gd, day and night, high):
mist sheets parting around the player, torch and lamp shafts, lamp halos, lit ground pools, blast dust and smoke, collapse dust, fire glow, drain steam, danger tint, contact shadows, per-region litter.

Files: game/air.gd (manager, `g.air`), air_puff/air_light/air_ground/air_heat.gdshader, air_pools.gdshaderinc, low_mist.gdshader, pyro.gd (wind, tone), plume.gdshader (tone).
Hooks: main.gd, scenery.gd, street_props.gd, field.gd, wreckage.gd, gun_fx.gd, ground.gdshader.
Tools: qa/air_shot.gd (sheets; QA_LIGHT, QA_LOW, QA_AIR=off, QA_SHOTS), qa/air.gd (test).
`g.air.skip` switches single layers off for cost measuring.
