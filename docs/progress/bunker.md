# Underground Bunker (map 25)

## Switched on: `game/area_bunker.gd` + `area_bunker_parts.gd` (361 x 272 m)
A town for ten thousand inside a mountain. The whole map is rock; the halls in ROOMS and the roads between them are cut out of it, see carve(). Rock is high where one looks at its face and knee high on the near side, so it never hides anybody. Move a road or a hall and the walls follow.
Districts and landmarks: The Well (stuck lift with a lorry on it), Main Street (small town, plastic lawns, painted sky), The Gardens (racks under violet tubes), Vault Gate (round door opened from inside), The Station (platform, trains, tunnels both ways), Command (map table, wall of screens), The Diesels (six engines), Dormitories (rows of bunks), The Dig (boring machine in bare rock), The Lake, and Stores and Infirmary among the service tunnels. A blast door with its name on the floor where each tunnel begins.
No rain falls here: one row for 25 in SKIES of `game/weather.gd`.
- PASS: qa/clinic_reach.gd with QA_ID=25 (seeds 4415, 53808, 9021): 17 houses, 8 field sites, at most .7 % cut-off ground.
- PASS: qa/regions.gd with QA_ONLY=25 (seeds 53808 and 11), no issues.
- Play view 68 to 140 draw calls; 197 beside the lift, 156 to 181 on Main Street. Build 5 to 18 s with two other games running, once 34 and once 78 s while the machine was choked; not measured on an idle one.
- Seen in play view: 25 places by day, 15 by night, and from above.
Light: `game/underground.gd` gives the region one steady light from the ceiling at every hour (dark .8), no weather and no birds. Whatever would fly in comes up a freight hoist in the floor (`game/hoist.gd`: guns, rockets, medic, crew, scan, crate), and the way out is a freight lift (`departure.gd` kind 10).
- PASS: qa/departure.gd with QA_BELOW=1 (lift film, all seven hoists, gun lift out of a save). Seen: lift film, gun, rocket, crew and crate hoist.
Left: measure the build time on an idle machine and thin Main Street. No fight played by a person.
