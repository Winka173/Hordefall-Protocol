# New regions: 30 Red Mesa, 31 Salt Strand, 32 Vesper Hill
Wired: plans, landmarks, props, coats, rooms, hordes, bosses, supports, rewards, route cards, atlas/codex, logs, weather, ambience, hazards.
New runs carry `s.far`; saves without it keep ids 0-29. Dawn Field (29) stays last.

Tested: qa/biomes.gd, qa/sectors.gd (3 seeds). See the last lines for the rest.
Files: game/sector_wild.gd, far_props.gd, far_town.gd, landmarks_far.gd, perils.gd, qa/biomes.gd
Hooks: sector, outskirts, region, monuments, street_props, facades, rooms, operation, departure, routes, tactics, front, interface, logs, catalog, weather, ambience, locale, art/paint.gdshaderinc (red rock); qa landmarks, sectors, layout, routes, check.ps1

Not done: route card portraits (game/art/far0.jpg, 4x4 sheet, tiles 0-2; the card stays blank without it), collapse/night/phone/room picture review.
