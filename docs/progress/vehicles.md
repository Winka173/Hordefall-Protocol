# Vehicles (section V)

Live in operation regions with layout_version 6. Story, Arcade, Range and layouts 2-5 keep their old cars.

## Done, seen in a picture and tested
- 25 models x 4 states: game/garage.gd, vehicle.gdshader(inc), coat support in breach.gdshader. Sheet qa/vehicles-sheet.png.
- Placement by seed and region behind "car", "truck", "fleet"; bikes and drones in corners. qa/vehicles-streets-before/after.png.
- Destruction per section with doors, wheels, bonnets, bumpers, glass. qa/vehicles-destruction.png (qa/vehicle_break.gd).
- Six drivables in game/driving.gd + convoy.gd: fuel, noise, wear, smoke, fire, explosion, ramming, mounted gun, passengers who shoot, save. qa/vehicles-driving.png, vehicles-crew.png.
- Sirens on police, ambulance and fire engine pull the horde.
- Reinforcement and escort machines: arrival() in garage.gd. qa/vehicles-arrivals.png.

## Not done
- Lean and skid marks are measured in qa/vehicles.gd. The picture of them was hidden by smoke.
- Fuel, ram damage and gun rounds are first guesses. Tune once all features exist.

## Tests
qa/vehicles.gd (in check.ps1), qa/garage_shot.gd, qa/vehicle_break.gd.

## Evacuation machines (V13, G12), 24/12/2026
- Helicopter: game/heli_model.gd. One table of cross sections draws the skin, panel lines, rivets and the torn wreck. Three liveries (SAR, rescue, gunship), open cabin with seats and harness, hoist, engine deck. flight.gd places it.
- Crash: tail, turbine, cowling, both skids, three blades and the tail rotor fly off and stay after the film, on skip and on reload. The cockpit frame is burnt bare.
- Truck and APC: game/transport_rig.gd. Truck door slides and a step folds down, APC door opens in two halves. Headlamp and cabin light at night.
- Wheels and tracks: game/transport_gear.gd, one MultiMesh each, turned by the distance covered. Used by arrival() (all kinds) and the evacuation scenes. Escort and armour contracts in evac.gd use the army truck and APC.
- Low setting: helicopter 7.3k triangles instead of 12k, scene 67k instead of 101k drawn. 40 draw calls in the scene on both settings.
- Squad: all 18 soldiers and 10 class allies carry a gun that fits the role. Grip and scale needed no fix.
- Pictures: qa/evac-crash.png, evac-crash-night.png, evac-park.png, evac-01-night.png, evac-27.png, evac-squad0.png to evac-squad4.png, evac-models.png, evac-models2.png. Made by qa/evac_shot.gd, evac_film.gd, evac_squad.gd.
- Passed: departure (extended), destruction, sections, advance, military, paint, reinforcements, encounters.
- Failed: vehicles "lane" (the test measures from Road.FORWARD, the new area maps place the car by area.verge()). persistence "gunship missed" (nearest awake target 20 m away in the 3 s window on the new map, range is 13 m; it fires later).
- Weak: the Story lift-off was only filmed in the first zone, not on Dawn Field. The train and the patrol boat keep their old models. Low setting saves triangles, not draw calls.
