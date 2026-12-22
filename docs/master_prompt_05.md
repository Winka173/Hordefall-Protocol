# MASTER PROMPT 09

# ROTGUN — WORLD ARCHITECTURE, BUILDINGS, ENVIRONMENT & DYNAMIC BATTLEFIELD

## 1. ROLE AND RESPONSIBILITY

Act as a senior game designer, gameplay programmer, procedural level designer, technical architect, AI systems designer, and performance engineer responsible for expanding ROTGUN — Flight 07.

This prompt continues Master Prompts 01–08.

All previously approved systems remain valid unless explicitly modified by this document.

Before implementing changes:

- Inspect the existing project architecture.
- Identify existing maps, buildings, collision systems, destructible objects, navigation systems, enemy spawning, event systems, extraction systems, friendly entities, loot systems, and rendering systems.
- Identify reusable functionality.
- Preserve working mechanics and existing content.
- Avoid unnecessary rewrites.
- Avoid introducing duplicate systems.
- Integrate new systems incrementally.
- Maintain compatibility with combat, weapons, equipment, item stacking, mutations, crafting, evolution, classes, skill trees, summons, bosses, status effects, and meta progression.

The objective is not to create an AAA open-world simulation.

The objective is to create a highly replayable, content-rich, semi-open zombie battlefield using simple, reusable, scalable gameplay systems.

---

## 2. CORE WORLD DESIGN PHILOSOPHY

Follow this principle:

**SIMPLE MECHANICS — RICH CONTENT — DYNAMIC BATTLEFIELD**

ROTGUN should combine:

- Fast action combat.
- Semi-open exploration.
- Accessible loot collection.
- Meaningful environmental interactions.
- Destructible buildings and objects.
- Dynamic zombie invasions.
- Friendly military intervention.
- Random battlefield events.
- Procedural replayability.
- Equipment and build progression.
- Boss encounters.
- Hybrid extraction.
- Continuous post-victory Endless Warfare.

The player should feel that a larger war is happening around them.

However, the player must remain focused on:

**EXPLORE → FIGHT → LOOT → BUILD → SURVIVE → EXTRACT**

Do not transform ROTGUN into:

- A realistic military simulator.
- A traditional survival crafting simulator.
- A complex RTS.
- A city management game.
- A large-scale open-world RPG.
- A slow inventory management game.
- A realistic building simulation.
- A vehicle driving simulator.

Complexity should emerge from interactions between simple systems, not from complicated player controls.

---

## 3. WORLD DESIGN PILLARS

### 3.1. Living Battlefield

The battlefield should remain active around the player.

Examples:

- Zombies attack friendly soldiers.
- Soldiers defend buildings.
- Helicopters arrive and provide temporary support.
- Supply aircraft deliver resources.
- Bosses enter the battlefield.
- Buildings become damaged.
- Defensive positions become overrun.
- Reinforcements establish new positions.
- Environmental hazards change combat conditions.

These interactions should be visible and understandable.

Do not require a fully simulated world outside the active gameplay area.

### 3.2. Tactical Environment

Buildings, roads, vehicles, fences, walls, environmental objects, and terrain must influence combat.

The environment should provide:

- Cover.
- Chokepoints.
- Alternative routes.
- Defensive positions.
- Open combat areas.
- Environmental damage opportunities.
- Escape routes.
- Loot opportunities.

### 3.3. Accessible Exploration

Exploration must be rewarding without becoming tedious.

Players should quickly understand:

- Where they can enter.
- Where loot is located.
- Where enemies are approaching.
- Where events are happening.
- Where friendly forces are located.
- Where extraction is available.

### 3.4. Dynamic Warfare

Zombie forces, friendly military units, bosses, summons, environmental hazards, and player abilities should interact through shared gameplay systems.

### 3.5. Procedural Replayability

Every expedition should produce a meaningfully different battlefield through deterministic random seeds.

### 3.6. Destructible World

Combat should leave visible consequences.

Destroyed walls, burning vehicles, damaged buildings, breached defenses, and ruined military positions should remain meaningful during the current zone.

---

## 4. WORLD STRUCTURE

ROTGUN uses one unified game mode.

A standard expedition consists of approximately four major zones, subject to balancing and existing project compatibility.

Example structure:

1. Starting Zone.
2. Intermediate Zone.
3. Advanced Zone.
4. Final Battlefield.

The target duration of a standard successful expedition remains approximately 20–30 minutes.

Every zone should contain:

- Exploration.
- Combat.
- Loot.
- Build development.
- Optional dynamic events.
- Threat escalation.
- Hybrid extraction.
- A boss encounter.

After defeating the final boss, the player may:

- EXTRACT and complete the expedition.
- STAY & FIGHT and enter continuous Endless Warfare on the same final battlefield.

Endless Warfare is not a separate game mode.

Do not create separate daily, weekly, challenge, or seasonal modes at this stage.

---

## 5. SEMI-OPEN MAP ARCHITECTURE

Use relatively large, compact, semi-open battlefield maps.

Maps should be larger than the previous small arena-oriented maps.

Provide enough space for:

- Exploration between buildings.
- Multiple combat encounters.
- Large hordes.
- Boss movement.
- Friendly military positions.
- Environmental destruction.
- Alternative movement routes.
- Temporary support vehicles.
- Aircraft support events.
- Multiple simultaneous battlefield situations.

Avoid excessive empty space.

A larger map must provide more gameplay opportunities, not merely longer travel distances.

### Initial map sizing targets

These values are configurable starting points, not mandatory balance constants.

Standard maps:

- Approximately 60–90 seconds to traverse from one major edge to the opposite edge without combat.
- Approximately 5–9 tactical sectors.
- Approximately 10–20 accessible buildings.
- Approximately 6–10 meaningful POIs.
- Approximately 6–10 potential horde entrances.
- Approximately 2–4 potential extraction locations.
- Approximately 6–12 potential event locations.
- Approximately 3–5 major open combat areas.

Final battlefield:

- Approximately 90–120 seconds of uninterrupted traversal.
- Approximately 10–16 tactical sectors.
- More open combat areas.
- More military infrastructure.
- More potential invasion directions.
- More support and reinforcement locations.

Adjust these values based on actual movement speed, camera scale, combat density, rendering performance, and expedition duration.

Do not use map size as a substitute for content density.

---

## 6. FULL MAP RANDOM SEED SYSTEM

Every zone must support deterministic procedural generation.

Do not limit randomization to loot and enemy placement.

Use:

**AUTHORED MAP IDENTITY + SEEDED MODULAR GENERATION**

Each map has a recognizable biome, theme, architectural style, enemy population, and gameplay identity.

However, the actual layout should vary between runs.

Randomizable components include:

- Road layout.
- Road connections.
- Side streets.
- Building positions.
- Building rotations.
- Building variants.
- Building dimensions within valid ranges.
- Interior room arrangements.
- Door positions.
- Window positions.
- Furniture placement.
- Destructible object placement.
- Environmental hazards.
- Initial building damage.
- Vehicle placement.
- Vegetation.
- Debris.
- Barricades.
- Loot positions.
- POI positions.
- Zombie populations.
- Elite encounters.
- Boss encounter locations.
- Event locations.
- Friendly military positions.
- Horde entrances.
- Reinforcement entrances.
- Supply drop locations.
- Extraction locations.
- Power network configurations.
- Environmental storytelling props.

### Seed hierarchy

Use a deterministic seed hierarchy conceptually similar to:

- RunSeed.
- RouteSeed.
- ZoneSeed.
- LayoutSeed.
- BuildingSeed.
- InteriorSeed.
- LootSeed.
- EnemySeed.
- EventSeed.
- EnvironmentSeed.
- FriendlyForceSeed.
- ExtractionSeed.

Derive subsystem seeds from the parent seed.

Avoid accidental dependency between unrelated random systems.

For example, adding a new loot object should not unexpectedly regenerate the entire road network.

Separate initial deterministic generation from runtime dynamic events.

Runtime events may respond to player actions and battlefield conditions.

### Generation validation

Every generated map must satisfy:

- Valid player spawn.
- Connected navigable terrain.
- Accessible required POIs.
- Valid building entrances.
- Valid extraction locations.
- Valid boss combat space.
- Valid horde entry locations.
- Valid military support locations.
- No unreachable mandatory loot.
- No overlapping critical objects.
- No blocked progression paths.
- No unavoidable environmental damage at spawn.
- No mandatory encounter trapped inside invalid geometry.

Use bounded generation retries and a safe fallback layout.

Store seed information for debugging and reproducibility.

Do not implement infinite procedural world streaming.

Generate one complete zone at a time.

---

## 7. MAP CONTENT CATALOG

Support at least the following 30 map definitions as the initial design catalog.

These are not hard-coded content limits.

### CIVILIAN MAPS

1. **Dead Suburb** — Residential houses, garages, gardens, fences, narrow streets, civilian supplies, basic equipment.

2. **Ground Zero** — Downtown streets, abandoned shops, intersections, vehicles, dense zombie populations, multiple attack directions.

3. **Mercy Clinic** — Hospital rooms, pharmacies, quarantine areas, biological enemies, healing items, mutations.

4. **Dead Mall** — Shopping areas, wide corridors, abandoned stores, supply caches, large interior combat spaces.

5. **Silent Campus** — School buildings, sports fields, classrooms, laboratories, survivor rescue opportunities.

6. **Lockdown** — Prison cells, security gates, guard towers, prison yards, armored infected, defensive positions.

### INDUSTRIAL AND TRANSPORTATION MAPS

7. **Iron Yard** — Industrial machinery, workshops, metal objects, magnets, mechanical loot, electrical interactions.

8. **Last Fill** — Gas stations, fuel storage, fuel trucks, explosive objects, fire hazards.

9. **Dry Dock** — Shipping containers, cranes, warehouses, waterfront routes, narrow combat corridors.

10. **Line Nine** — Railway tracks, trains, platforms, cargo storage, long combat lanes.

11. **Tollway** — Highways, toll booths, abandoned traffic, military roadblocks, vehicle destruction.

12. **Spillway** — Water infrastructure, generators, floodgates, electrical hazards, water interactions.

### NATURAL MAPS

13. **Black Pine** — Forest, crashed helicopter, abandoned camps, introductory survival encounters.

14. **Silos** — Farmland, grain storage, barns, fields, supply convoys.

15. **Toxic Marsh** — Swamp terrain, contaminated water, wooden structures, biological enemies.

16. **Stone Pit** — Quarry, mining machinery, rock formations, open combat, armored enemies.

17. **White Silence** — Snow-covered terrain, frozen surfaces, abandoned facilities, Frost-related enemies.

18. **Ashland** — Burned forest, damaged buildings, fire hazards, Fire-related enemies.

### MILITARY AND RESEARCH MAPS

19. **Relay 07** — Radar stations, communication towers, generators, military intelligence.

20. **Fort Bastion** — Military base, defensive walls, barracks, armories, friendly forces.

21. **Blacksite** — Secret research facilities, experimental equipment, dangerous mutations.

22. **Biohazard Lab** — Biological laboratories, containment rooms, parasites, biological loot.

23. **Reactor Zero** — Energy infrastructure, reactors, electrical hazards, experimental technology.

24. **Drone Factory** — Mechanical production facilities, drone components, automated defenses.

25. **Weapons Depot** — Military warehouses, weapons, ammunition storage, explosive objects.

26. **Underground Bunker** — Enclosed single-level bunker layout, corridors, secure rooms, rare equipment.

27. **Quarantine Zone** — Failed containment areas, barricades, corrupted loot, mutated infected.

28. **Missile Complex** — Large military infrastructure, advanced equipment, high-threat encounters.

29. **Hive Territory** — Organic structures, zombie nests, parasite colonies, Apex enemies.

30. **Dawn Field** — Military evacuation airfield, final boss, large-scale warfare, continuous Endless progression.

Preserve and improve the existing 12 maps wherever practical.

New maps should reuse modular assets, components, encounter templates, and environmental systems.

---

## 8. MAP DEFINITION ARCHITECTURE

Each map should be defined through data rather than unique hard-coded gameplay logic.

A MapDefinition should support:

- Unique ID.
- Display name.
- Biome.
- Visual theme.
- Map size range.
- Layout generation profile.
- Road generation profile.
- Building pool.
- Interior module pool.
- Environmental object pool.
- Terrain pool.
- POI pool.
- Enemy family weights.
- Elite encounter pool.
- Boss pool.
- Loot weights.
- Event weights.
- Friendly military presence.
- Environmental hazards.
- Extraction type pool.
- Horde entrance rules.
- Reinforcement rules.
- Difficulty modifiers.
- Zone eligibility.
- Endless eligibility.
- Unlock requirements.
- Seed configuration.

Adding a new map should primarily require content definitions and reusable assets.

---

## 9. EXPEDITION ROUTE SYSTEM

Maintain branching expedition routes.

Players should choose between available next zones based on their current build and desired rewards.

Display concise information:

- Map name.
- Biome.
- Danger level.
- Preferred loot categories.
- Common enemy families.
- Potential environmental hazards.
- Potential military presence.
- Special opportunities.
- Known boss intelligence, when available.

Examples:

- Iron Yard favors Mechanical and Electric builds.
- Mercy Clinic favors Biological and Recovery builds.
- Last Fill favors Fire and Explosive builds.
- Fort Bastion favors Military and Support builds.
- Blacksite favors Experimental and Corrupted builds.

Do not lock maps or rewards to specific classes.

Every class must remain viable on every map.

---

## 10. SIMPLIFIED BUILDING SYSTEM

Buildings must be directly accessible from the main battlefield.

### Mandatory simplification

All accessible buildings use only one playable ground floor.

Do not implement:

- Multiple playable floors.
- Staircases.
- Elevators.
- Floor selection.
- Interior loading screens.
- Separate interior scenes.
- Complex vertical navigation.
- Basement transitions.
- Realistic building construction simulation.

Buildings may visually appear to have multiple floors, but only the ground floor is accessible.

An underground bunker may exist as a standalone single-level map.

### Building gameplay

Players can:

- Enter through visible entrances.
- Fight zombies inside.
- Collect visible loot.
- Use furniture and walls as cover.
- Deploy summons.
- Rescue NPCs.
- Interact with simple devices.
- Break doors.
- Break windows.
- Destroy eligible wall segments.
- Escape through alternative entrances.

Keep interiors spacious enough for twin-stick combat.

Avoid excessive small rooms, narrow corridors, decorative collision, and unnecessary obstacles.

### Building visibility

When the player enters or becomes obscured by a building:

- Fade or hide the roof.
- Reveal the ground-floor interior.
- Fade obstructing wall visuals where necessary.
- Keep enemies, loot, hazards, projectiles, and the player readable.

Roof visibility must not change physical collision.

Avoid camera transitions or loading interruptions.

---

## 11. BUILDING CONTENT CATALOG

Support the following 40 building archetypes.

### Civilian

1. Residential House — Basic loot.
2. Apartment — Accessible ground-floor rooms.
3. Garage — Tools and mechanical items.
4. Convenience Store — Supplies.
5. Supermarket — Multiple visible loot positions.
6. Restaurant — Recovery supplies.
7. Office — Intelligence and miscellaneous loot.
8. School — Supplies and rescue opportunities.
9. Hotel — Ground-floor exploration.
10. Police Station — Weapons and armor.

### Medical

11. Pharmacy — Healing items.
12. Clinic — Recovery resources.
13. Hospital — Biological loot.
14. Quarantine Ward — Mutations and infected.
15. Morgue — Biological encounters.

### Industrial

16. Workshop — Crafting and enhancement.
17. Warehouse — Equipment and supplies.
18. Factory — Mechanical loot.
19. Power Station — Electrical interactions.
20. Fuel Depot — Fuel and explosive objects.
21. Chemical Plant — Poison and Acid hazards.
22. Recycling Center — Scrap.
23. Water Station — Water interactions.
24. Generator Room — Local power control.

### Military

25. Barracks — Friendly infantry.
26. Armory — Weapons and equipment.
27. Command Center — Military support.
28. Radio Station — Communication.
29. Guard Tower — Simplified defensive position.
30. Bunker — Reinforced cover.
31. Field Hospital — Medical support.
32. Vehicle Hangar — Ground support.
33. Aircraft Hangar — Air support.
34. Supply Depot — Military loot.

### Research

35. Bio Laboratory — Mutation-related opportunities.
36. Research Facility — Blueprints.
37. Testing Chamber — Experimental loot.
38. Containment Room — Special infected.
39. Reactor Chamber — Energy technology.
40. Prototype Workshop — Advanced evolution.

Each building archetype may have multiple seeded layout variants.

---

## 12. MODULAR BUILDING COMPONENTS

Use reusable building components:

- Foundation.
- Floor.
- Roof.
- Exterior wall.
- Interior wall.
- Door.
- Window.
- Entrance.
- Furniture.
- Loot anchor.
- Enemy spawn anchor.
- NPC anchor.
- Interaction anchor.
- Destructible segment.
- Power device.
- Environmental hazard.
- Navigation obstacle.
- Visibility volume.

Building generation should combine these components through authored rules.

Do not require a unique script for every building.

---

## 13. SIMPLIFIED BUILDING STATES

Buildings may contain multiple independent state flags:

- Intact.
- Abandoned.
- Locked.
- Barricaded.
- Infested.
- Occupied.
- Powered.
- Blackout.
- Burning.
- Damaged.
- Breached.
- Contaminated.
- Flooded.
- Collapsed.
- Overrun.
- Secured.

States should produce simple gameplay consequences.

Examples:

- Powered activates connected devices.
- Blackout disables connected devices.
- Infested increases enemy presence.
- Breached creates a new entrance.
- Burning creates temporary damaging fire.
- Secured reduces immediate hostile presence.

Do not create a complex building management interface.

---

## 14. VISIBLE AND ACCESSIBLE LOOT SYSTEM

Loot accessibility is a mandatory design priority.

ROTGUN is a fast action roguelite, not a slow container-searching survival game.

### Loot placement

Place loot at clearly visible positions:

- On floors.
- On tables.
- On shelves within easy reach.
- Beside crates.
- Near defeated enemies.
- Inside open supply containers.
- At visible reward anchors.
- Near event completion locations.

Do not hide important loot behind decorative furniture.

Do not require players to search every drawer, cabinet, refrigerator, or individual container.

Avoid excessive interaction prompts.

### Loot visibility

Every collectible gameplay item should have appropriate visual feedback:

- Glow.
- Outline.
- Ground indicator.
- Rarity color.
- Small pickup animation.
- Optional vertical light beam for important rewards.
- Clear silhouette.
- Distinct pickup sound.

Rarity colors must not be the only means of identifying important items.

Use iconography, shape, labels, or other readable indicators.

Loot should remain visible through visual clutter where appropriate.

### Pickup behavior

Automatically collect compatible resources within a configurable pickup radius:

- Scrap.
- Experience.
- Stackable passive items, according to the approved Smart Loot system.
- Compatible consumable resources.
- Other automatically collectible rewards.

Equipment and important build-changing choices may require a simple interaction.

Examples:

- Equip.
- Compare.
- Recycle.
- Select one of three rewards.

Mutation pickups must follow the previously approved mutation inventory and crafting rules.

Do not automatically discard or replace important equipment without player consent.

### Loot accessibility after destruction

If a loot object becomes inaccessible due to destruction:

- Move it to a nearby valid ground position.
- Preserve its reward identity.
- Prevent duplicate collection.
- Prevent permanent loss caused by invalid geometry.

Do not create infinite loot by repeatedly entering buildings.

### Loot readability during large battles

Use:

- Pickup aggregation.
- Resource attraction.
- Configurable pickup radius.
- Reduced visual clutter.
- Loot priority indicators.
- Object pooling.

Do not allow hundreds of minor pickups to obscure enemies or boss attacks.

---

## 15. DESTRUCTION SYSTEM 2.0

Expand the existing destruction system using modular destructible objects.

Support destruction of:

- Doors.
- Windows.
- Furniture.
- Fences.
- Barricades.
- Vehicles.
- Light walls.
- Selected reinforced walls.
- Environmental machinery.
- Generators.
- Fuel storage.
- Biological structures.
- Military defensive equipment.

Each destructible component may define:

- Health.
- Material.
- Damage resistance.
- Damage multipliers.
- Destruction threshold.
- Damaged visual state.
- Destroyed visual state.
- Collision behavior.
- Navigation behavior.
- Debris profile.
- Explosion profile.
- Hazard profile.
- Loot behavior.

### Destruction categories

**Fully Destructible**

Doors, windows, furniture, fences, vehicles, light walls, and similar objects.

**Partially Destructible**

Large buildings, reinforced walls, towers, bridges, and major infrastructure.

**Indestructible Foundation**

Map boundaries, essential terrain, protected structural foundations, and progression-critical geometry.

Do not implement realistic structural physics.

Use authored destruction states and simplified debris.

### Tactical consequences

Destruction should:

- Open alternative paths.
- Remove cover.
- Create new firing angles.
- Allow zombie entry.
- Disable devices.
- Trigger explosions.
- Create environmental hazards.
- Change defensive positions.

Navigation and collision must update when geometry changes.

Avoid full-map navigation rebuilding after every small destruction event.

Batch or localize navigation updates where supported by the existing engine.

---

## 16. MATERIAL SYSTEM

Support configurable material definitions:

1. Glass.
2. Wood.
3. Drywall.
4. Brick.
5. Concrete.
6. Reinforced Concrete.
7. Steel.
8. Armored Steel.
9. Sandbag.
10. Chain Fence.
11. Organic Tissue.
12. Experimental Alloy.

Material definitions may control:

- Durability.
- Penetration resistance.
- Fire susceptibility.
- Electrical conductivity.
- Explosion resistance.
- Impact response.
- Destruction effects.
- Environmental reaction tags.

Use a shared material registry.

Do not implement realistic engineering or structural calculations.

---

## 17. ENVIRONMENTAL OBJECT CATALOG

Support the following 60 environmental object archetypes.

### Explosive Objects

1. Fuel Barrel.
2. Gas Cylinder.
3. Fuel Truck.
4. Ammunition Crate.
5. Military Mine.
6. Volatile Container.

### Electrical Objects

7. Generator.
8. Transformer.
9. Power Cable.
10. Electric Fence.
11. Battery Rack.
12. Power Terminal.

### Water Objects

13. Water Tank.
14. Fire Hydrant.
15. Water Pipe.
16. Drainage Channel.
17. Floodgate.
18. Sprinkler.

### Chemical Objects

19. Acid Tank.
20. Toxic Barrel.
21. Chemical Pipe.
22. Cryogenic Tank.
23. Bio Container.
24. Mutation Chamber.

### Defensive Objects

25. Sandbag.
26. Barricade.
27. Concrete Barrier.
28. Metal Fence.
29. Reinforced Gate.
30. Watchtower.

### Utility Objects

31. Workbench.
32. Repair Station.
33. Medical Station.
34. Supply Crate.
35. Weapon Locker.
36. Radio Terminal.

### Industrial Objects

37. Conveyor.
38. Industrial Magnet.
39. Hydraulic Press.
40. Crane.
41. Industrial Fan.
42. Furnace.

### Vehicle Objects

43. Civilian Car.
44. Police Car.
45. Ambulance.
46. Military Truck.
47. APC.
48. Tank.
49. Fuel Tanker.
50. Cargo Train.
51. Forklift.
52. Helicopter Wreck.

### Biological Objects

53. Zombie Nest.
54. Egg Cluster.
55. Spore Pod.
56. Organic Wall.
57. Parasite Colony.
58. Mutation Cocoon.
59. Hive Node.
60. Biomass Pool.

These objects should be constructed using shared components.

Examples:

- HealthComponent.
- DestructibleComponent.
- ExplosiveComponent.
- InteractableComponent.
- HazardEmitter.
- LootContainer.
- PowerSource.
- PowerConsumer.
- NavigationObstacle.
- SpawnEmitter.
- SupportEmitter.

Avoid one-off implementations for every object.

---

## 18. ENVIRONMENTAL INTERACTION SYSTEM

Integrate environmental interactions with the previously approved combat and status effect systems.

Support configurable interactions such as:

- Fire + Fuel = Ignition.
- Fire + Flammable Material = Fire Spread.
- Water + Fire = Extinguish.
- Water + Electricity = Electrified Area.
- Water + Frost = Frozen Area.
- Electricity + Conductive Material = Electrical Propagation.
- Explosion + Destructible Object = Structural Damage.
- Explosion + Fuel Object = Chain Explosion.
- Impact + Solid Surface = Impact Damage.
- Fire + Compatible Chemical Hazard = Secondary Reaction.
- Biological Damage + Organic Structure = Biological Reaction.

Use simplified area effects and reaction tags.

Do not implement fluid simulation, realistic electrical simulation, or physically accurate fire propagation.

Every environmental reaction must have:

- Configurable duration.
- Configurable radius.
- Configurable damage.
- Clear visual feedback.
- Clear ownership rules.
- Appropriate friendly-fire rules.
- Recursion protection.
- Performance limits.

Prevent infinite chain reactions.

---

## 19. SIMPLE POWER NETWORK

Implement local power groups rather than a complex electrical grid.

A generator may power a configured group of devices:

- Lights.
- Electric fences.
- Security gates.
- Radio terminals.
- Automated turrets.
- Laboratory equipment.
- Workshop equipment.

Basic behavior:

- Generator active: connected devices operate.
- Generator disabled: connected devices stop operating.
- Generator repaired: connected devices resume operation.
- Generator destroyed: local power remains unavailable unless an event provides a replacement.

Player interactions should be simple.

Examples:

- Press interact to activate a generator.
- Defend an engineer briefly while repairs occur.
- Restore power to unlock a reward.
- Destroy a generator to disable a hostile device.

Do not require cable placement, electrical load management, fuel management, or circuit construction.

---

## 20. FIRE, WATER, CHEMICAL AND NOISE SYSTEMS

### Fire

Fire may damage entities and spread to eligible nearby objects.

Use:

- Local hazard areas.
- Limited spread.
- Maximum active fire budget.
- Configurable duration.
- Clear distinction between damaging and cosmetic fire.

### Water

Water areas may:

- Slow movement where appropriate.
- Extinguish fire.
- Conduct electrical effects.
- Interact with Frost.
- Modify local combat conditions.

Do not simulate realistic fluid movement.

### Chemical hazards

Chemical objects may create:

- Poison clouds.
- Acid pools.
- Frost bursts.
- Biological hazards.
- Temporary contaminated areas.

### Noise

Use a lightweight noise attraction system.

Noise sources may include:

- Pistols.
- Rifles.
- Shotguns.
- Explosions.
- Vehicle alarms.
- Sirens.
- Helicopters.
- Environmental machinery.
- Melee attacks.

Nearby eligible zombies may investigate noise.

Do not implement a complex stealth simulation.

Noise should create tactical opportunities without punishing players for normal shooting.

---

## 21. POINT OF INTEREST SYSTEM

POIs are recognizable locations that provide rewards, encounters, interactions, or strategic opportunities.

Support the following 24 POI categories:

1. Weapon Cache.
2. Armor Cache.
3. Medical Cache.
4. Supply Depot.
5. Workshop.
6. Advanced Workshop.
7. Bio Laboratory.
8. Research Archive.
9. Radio Tower.
10. Military Outpost.
11. Survivor Shelter.
12. Zombie Nest.
13. Alpha Nest.
14. Apex Cocoon.
15. Corrupted Chest.
16. Experimental Cache.
17. Abandoned Convoy.
18. Crashed Helicopter.
19. Emergency Hospital.
20. Power Station.
21. Secret Bunker.
22. Trading Post.
23. Observation Tower.
24. Extraction Point.

POIs should support:

- Seeded placement.
- Loot weighting.
- Encounter weighting.
- Event eligibility.
- Discovery feedback.
- Optional interaction.
- Completion state.
- Reward state.

A POI does not always require an event.

A weapon cache may simply contain visible weapons.

Avoid mandatory puzzles or lengthy interaction sequences.

---

## 22. DYNAMIC EVENT SYSTEM

Dynamic events should make the battlefield feel alive.

Events must be:

- Easy to understand.
- Quick to participate in.
- Visually recognizable.
- Optional unless explicitly required by extraction.
- Compatible with ongoing combat.
- Rewarding.
- Reusable.
- Configurable.
- Capable of resolving without player participation.

Events should generally require no more than a few simple actions.

Examples:

- Defend soldiers.
- Kill an elite.
- Rescue a survivor.
- Collect a supply drop.
- Activate a radio.
- Protect a generator.
- Destroy a zombie nest.
- Fight alongside a helicopter.
- Recover a military vehicle's supplies.

Avoid lengthy scripted quests.

Avoid complicated dialogue trees.

Avoid multi-stage objective chains that interrupt the main combat loop.

---

## 23. SHARED EVENT TEMPLATES

Use the following 12 reusable event templates:

1. DEFEND — Protect a target.
2. RESCUE — Reach and save a friendly target.
3. ESCORT — Accompany a moving target over a short distance.
4. ELIMINATE — Defeat a specified enemy or group.
5. RECOVER — Collect an important object.
6. REPAIR — Restore a damaged device.
7. ACTIVATE — Activate a device.
8. SURVIVE — Survive a temporary threat.
9. CLAIM — Collect or secure a reward.
10. REINFORCE — Assist friendly forces.
11. INTERCEPT — Engage a moving hostile target.
12. DESTROY — Destroy an enemy structure or objective.

Templates should define reusable objective and resolution logic.

Individual events should primarily differ through configuration.

---

## 24. EVENT LIFECYCLE

Use a shared event lifecycle:

- AVAILABLE.
- ANNOUNCED.
- ACTIVE.
- RESOLVING.
- COMPLETED.
- FAILED.
- EXPIRED.
- CLEANUP.

Not every event requires all states.

Some events should begin automatically.

Example:

A helicopter enters the battlefield, attacks zombies for a limited duration, and leaves automatically.

The player does not need to accept a quest or press a button.

Other events may activate when the player approaches or interacts with a target.

Each event should define:

- Event ID.
- Template.
- Eligible maps.
- Eligible sectors.
- Spawn requirements.
- Threat requirements.
- Duration.
- Objective.
- Enemy configuration.
- Friendly configuration.
- Support configuration.
- Rewards.
- Failure conditions.
- Expiration conditions.
- Consequences.
- Cleanup rules.
- Cooldown.
- Concurrency restrictions.
- Follow-up event eligibility.

---

## 25. FULL DYNAMIC EVENT CATALOG

Support the following 80 event definitions as the initial expandable catalog.

### MILITARY AND FRIENDLY EVENTS

1. **Hold the Line** — Help soldiers defend a position against an incoming horde.

2. **Distress Signal** — Rescue soldiers surrounded by zombies.

3. **Lost Patrol** — Locate and assist an isolated patrol.

4. **Reinforcement Arrival** — Friendly troops enter the battlefield and establish a temporary position.

5. **Last Soldier** — Rescue a surviving soldier.

6. **Combat Medic** — Protect a medical team and receive recovery support.

7. **Field Engineer** — Protect an engineer while a device is repaired.

8. **Sniper Nest** — Assist a friendly sniper position.

9. **Friendly Convoy** — Protect a moving military convoy over a short route.

10. **Overrun Outpost** — Eliminate zombies occupying a former friendly position.

11. **Emergency Barricade** — Protect soldiers while temporary defenses are deployed.

12. **Turret Crew** — Assist soldiers operating a defensive turret.

13. **Drone Recovery** — Recover a damaged friendly drone.

14. **Special Forces** — Temporary elite military intervention.

15. **Armored Reinforcement** — An armored vehicle arrives and provides combat support.

16. **Falling Back** — Assist retreating soldiers.

### AIR SUPPORT EVENTS

17. **Supply Drop** — Aircraft delivers visible loot crates.

18. **Gunship Support** — A helicopter arrives, attacks enemies temporarily, and leaves.

19. **Airstrike Request** — A temporary marked support attack damages enemies in a clearly indicated area.

20. **Emergency Evac** — A helicopter extracts rescued NPCs.

21. **Air Recon** — Temporary reconnaissance reveals enemies or POIs.

22. **Downed Aircraft** — Recover supplies from an aircraft wreck.

23. **Hot Landing Zone** — Clear enemies around a temporary helicopter landing area.

24. **Emergency Airdrop** — Emergency supplies arrive during intense combat.

25. **Drone Strike** — Temporary military drone attack.

26. **Air Superiority** — A rare, powerful, time-limited air support event.

### ZOMBIE AND BOSS EVENTS

27. **Alpha Hunt** — Defeat an Alpha enemy.

28. **Apex Breach** — An Apex enemy enters and attacks a defensive position.

29. **Elite Pack** — A group of elite infected appears.

30. **Horde Migration** — A horde moves through a battlefield sector.

31. **Nest Awakening** — A dormant zombie nest becomes active.

32. **Mutant Escape** — A special infected escapes containment.

33. **Boss Invasion** — An additional boss enters the battlefield.

34. **Double Alpha** — Two Alpha enemies appear.

35. **Predator Hunt** — A specialized infected actively pursues the player.

36. **Armored Swarm** — A group of armored infected attacks.

37. **Screamer Alert** — A Screamer attracts additional infected.

38. **Biological Outbreak** — Biological infected appear around a contaminated location.

39. **Parasite Infestation** — Parasite-related enemies invade a sector.

40. **Infected Siege** — Zombies attack a building or defensive position.

41. **Catastrophic Horde** — A major multi-directional invasion.

42. **Multi-Boss Assault** — Multiple compatible bosses enter the battlefield.

### EXPLORATION AND LOOT EVENTS

43. **Hidden Cache** — A discoverable reward cache becomes available.

44. **Abandoned Armory** — A military weapon cache becomes accessible.

45. **Experimental Drop** — Experimental equipment arrives.

46. **Black Market Trader** — A temporary trader appears.

47. **Lost Supplies** — Recover scattered supplies.

48. **Emergency Workshop** — A temporary crafting station becomes available.

49. **Advanced Evolution Station** — A rare evolution opportunity appears.

50. **Mutation Cache** — Collect mutation resources.

51. **Research Discovery** — Discover research or blueprint rewards.

52. **Classified Archive** — Recover valuable intelligence.

53. **Corrupted Cache** — Choose a powerful reward with a trade-off.

54. **Prototype Recovery** — Recover prototype equipment.

### ENVIRONMENTAL EVENTS

55. **Power Failure** — Local devices lose power.

56. **Restore the Grid** — Restore a local power group.

57. **Fuel Leak** — A temporary fuel hazard appears.

58. **Chemical Spill** — A chemical hazard contaminates an area.

59. **Containment Failure** — Contained infected become active.

60. **Structural Collapse** — Selected destructible geometry collapses.

61. **Electrical Overload** — Electrical hazards activate temporarily.

62. **Industrial Accident** — Industrial machinery creates a combat hazard.

63. **Floodgate Failure** — A local water hazard appears.

64. **Fire Outbreak** — A localized fire spreads through eligible objects.

65. **Emergency Shutdown** — Disable a dangerous device.

66. **Reactor Instability** — A temporary energy hazard threatens a sector.

### SURVIVOR EVENTS

67. **Trapped Survivors** — Rescue survivors inside a building.

68. **Survivor Convoy** — Protect a small group moving toward safety.

69. **Injured Survivor** — Assist an injured NPC.

70. **Survivor Shelter** — Defend a temporary shelter.

71. **Wandering Merchant** — A temporary trading opportunity appears.

72. **Scientist Rescue** — Rescue a scientist and receive research-related rewards.

73. **Mechanic Rescue** — Rescue a mechanic and receive crafting-related rewards.

74. **Radio Operator** — Rescue a communication specialist and unlock temporary support.

### RARE AND LEGENDARY EVENTS

75. **Operation Thunder** — Large temporary military intervention.

76. **Apex Experiment** — Dangerous experimental infected encounter.

77. **Lost Battalion** — Assist a large isolated friendly force.

78. **Classified Prototype** — Extremely rare prototype reward opportunity.

79. **Biological Catastrophe** — Multiple biological threats activate.

80. **The Last Offensive** — Major temporary battle involving friendly forces, hordes, bosses, and support assets.

The catalog must remain expandable without changing the core event framework.

---

## 26. SIMPLIFIED EVENT CHAINS

Support lightweight event consequences and follow-up opportunities.

Do not implement a complex branching quest system.

An event may:

- Unlock another event.
- Modify a sector state.
- Activate a device.
- Grant temporary support.
- Change local enemy presence.
- Spawn a reward.
- Improve extraction conditions.
- Create a new opportunity.

Examples:

**Engineer Rescue**

Rescue Engineer → Generator Restored → Turret Activated.

**Radio Operator Rescue**

Rescue Radio Operator → Temporary Military Support Available.

**Laboratory Encounter**

Activate Laboratory → Special Infected Released → Defeat Enemy → Mutation Reward.

**Convoy Failure**

Convoy Overrun → Wreck Remains → Recoverable Supplies.

Limit event chain depth by default.

Most event chains should contain one or two meaningful follow-up steps.

The player must not be forced to complete a long sequence.

---

## 27. TEMPORARY MILITARY SUPPORT SYSTEM

All temporary military support must have a clear lifecycle.

Use:

**ARRIVE → SUPPORT → DEPART → CLEANUP**

This applies to:

- Helicopters.
- Aircraft.
- Temporary combat drones.
- Temporary military vehicles.
- Reinforcement squads.
- Medical teams.
- Temporary defensive support.
- Temporary mobile workshops.
- Temporary artillery support.

Support assets should not remain indefinitely unless explicitly defined as persistent class summons or fixed local infrastructure.

### Helicopter example

1. Helicopter enters from a valid map boundary.
2. Helicopter moves toward its support area.
3. Helicopter attacks eligible zombies.
4. Helicopter remains active for its configured duration.
5. Helicopter stops attacking.
6. Helicopter leaves the battlefield.
7. Associated temporary effects are cleaned up.

The player does not need to manually dismiss the helicopter.

### Support termination conditions

Support may end when:

- Its duration expires.
- Its objective is completed.
- Its assigned attack budget is exhausted.
- Its target is destroyed.
- It is defeated, if destructible.
- Its event fails.
- The zone transitions.

Do not simulate aircraft fuel, realistic flight physics, detailed ammunition logistics, or pilot behavior.

Use simple movement paths, targeting rules, visual effects, and timed support abilities.

### Initial configurable duration suggestions

- Airstrike: one attack or a short sequence.
- Gunship support: approximately 15–30 seconds.
- Combat drone support: approximately 20–40 seconds.
- Ground vehicle support: approximately 30–60 seconds.
- Infantry reinforcement: approximately 45–90 seconds or until its objective resolves.
- Medical support: approximately 20–40 seconds.
- Mobile workshop: approximately 30–60 seconds, with safe interaction handling.
- Recon support: approximately 15–30 seconds.

These are initial tuning suggestions.

Actual durations must be configurable per support definition.

### Persistent versus temporary entities

Keep a clear distinction between:

- Player-owned class summons.
- Fixed environmental defenses.
- Temporary military support.
- Rescued NPCs.
- Local friendly defenders.

Temporary support expiration must not remove the player's permanent run-owned summons.

---

## 28. FRIENDLY MILITARY INFANTRY CATALOG

Support the following 18 infantry archetypes:

1. Rifleman — General combat.
2. Assault Soldier — Close-range assault.
3. Heavy Gunner — Sustained fire.
4. Shotgun Trooper — Close-range crowd control.
5. Sniper — Elite targeting.
6. Grenadier — Area damage.
7. Demolition Soldier — Explosive damage.
8. Flamethrower Trooper — Fire damage.
9. Shield Trooper — Defensive protection.
10. Combat Medic — Healing support.
11. Combat Engineer — Device repair and defense support.
12. Radio Operator — Communication support.
13. Drone Operator — Drone support.
14. Turret Specialist — Turret deployment.
15. Recon Soldier — Enemy detection.
16. Squad Leader — Group buffs.
17. Special Forces — Elite combat.
18. Heavy Exosuit — Heavy battlefield support.

Use shared friendly AI.

Different infantry types should primarily be configured through:

- Weapon.
- Health.
- Armor.
- Movement speed.
- Attack range.
- Targeting priority.
- Ability.
- Support behavior.
- Lifetime.
- Visual appearance.

Avoid implementing 18 completely independent AI systems.

---

## 29. GROUND VEHICLE SUPPORT CATALOG

Support six initial ground vehicle archetypes:

1. Transport Truck — Delivers soldiers.
2. APC — Armored combat support.
3. Tank — Heavy temporary fire support.
4. Medical Vehicle — Recovery support.
5. Artillery Vehicle — Temporary area support.
6. Combat UGV — Mechanical combat support.

Vehicles may:

- Enter through valid routes.
- Move toward a support position.
- Deploy units.
- Attack enemies.
- Provide cover.
- Provide supplies.
- Remain temporarily stationary.
- Depart when their support duration ends.

Do not implement player-controlled vehicles.

Do not implement realistic driving simulation.

Use simplified navigation paths and support behaviors.

Destroyed vehicles may leave wrecks when appropriate.

---

## 30. AIR SUPPORT CATALOG

Support nine initial aircraft archetypes:

1. Transport Helicopter — Delivers infantry.
2. Attack Helicopter — Temporary combat support.
3. Medical Helicopter — Evacuation and recovery support.
4. Recon Drone — Temporary reconnaissance.
5. Combat Drone — Temporary attacks.
6. Heavy UAV — Heavy area support.
7. Cargo Aircraft — Supply drops.
8. Strike Aircraft — Short attack passes.
9. Gunship Aircraft — Sustained but time-limited support.

Aircraft should use simplified visual and gameplay layers.

Aircraft must not become permanent obstacles.

Aircraft must not require complex navigation around buildings.

Support attacks must use readable warnings where appropriate.

Prevent temporary aircraft from permanently occupying the battlefield.

---

## 31. SHARED FRIENDLY AI

Use a common friendly AI framework.

Core states may include:

- ARRIVE.
- MOVE_TO_POSITION.
- ESTABLISH_DEFENSE.
- ENGAGE_HOSTILES.
- SUPPORT_ALLIES.
- REPOSITION.
- RETREAT.
- DEPART.
- DEFEATED.

Friendly entities should:

- Attack eligible enemies.
- Avoid invalid targets.
- Use shared faction rules.
- Respect collision and navigation.
- Avoid blocking the player unnecessarily.
- Avoid permanently trapping zombies.
- Use simple defensive positions.
- Resolve their assigned event.
- Depart when temporary support expires.

Do not implement full squad tactics or realistic military command structures.

The player should not need to micromanage military units.

Previously approved summon commands remain valid for appropriate player-owned summons.

---

## 32. FACTION AND TARGETING SYSTEM

Support clear faction relationships:

- Player.
- Player Summons.
- Friendly Military.
- Friendly Survivors.
- Hostile Infected.
- Hostile Biological Entities.
- Neutral Objects.
- Environmental Hazards.

Use shared faction and targeting rules.

Zombies may attack:

- The player.
- Player summons.
- Friendly soldiers.
- Survivors.
- Defensive structures.
- Eligible environmental objectives.

Friendly forces may attack hostile infected.

Environmental damage must follow configurable ownership and friendly-fire rules.

Prevent:

- Friendly units targeting each other unintentionally.
- Enemies ignoring the player indefinitely because of military support.
- Infinite combat loops.
- Friendly support farming unlimited rewards.
- Recursive on-kill or on-hit reward exploits.

The player must remain the central gameplay actor.

---

## 33. SIMPLIFIED BATTLEFIELD SECTORS

Divide maps into lightweight tactical sectors.

Sector definitions may include:

- Position or bounds.
- Building references.
- POI references.
- Enemy spawn anchors.
- Friendly spawn anchors.
- Event anchors.
- Support positions.
- Extraction eligibility.
- Current threat.
- Current friendly presence.
- Current environmental hazards.

Support seven sector states:

1. Friendly.
2. Contested.
3. Hostile.
4. Overrun.
5. Neutral.
6. Hazardous.
7. Secured.

These states are primarily used by the World Director.

Do not require the player to capture every sector.

Do not create a territory management interface.

Sector changes should emerge naturally from events and combat.

---

## 34. DYNAMIC FRONTLINE

Implement a lightweight dynamic frontline system.

Example:

- Friendly soldiers arrive at a sector.
- Soldiers establish a defensive position.
- Zombies attack.
- Soldiers defend the position.
- The position remains friendly, becomes contested, or becomes overrun.
- Surviving soldiers retreat or depart.
- Future reinforcements may establish another position.

The player may assist or ignore the situation.

Do not simulate a continuous strategic war map.

Do not require persistent military logistics.

Do not make frontline control a mandatory victory condition.

The frontline exists to create interesting combat situations.

---

## 35. WORLD DIRECTOR

Create or extend a central World Director.

The World Director coordinates existing gameplay systems.

Conceptual responsibilities:

- Horde Director.
- Boss Director.
- Event Director.
- Military Director.
- Support Director.
- Loot Director.
- Environment Director.
- Extraction Director.

These do not necessarily require separate large manager classes.

Choose an architecture appropriate to the existing codebase.

### Director inputs

The Director may observe:

- Zone time.
- Expedition progression.
- Endless time.
- Danger level.
- Player position.
- Player health.
- Combat intensity.
- Enemy population.
- Elite population.
- Boss population.
- Active events.
- Friendly population.
- Active support assets.
- Loot population.
- Building states.
- Sector states.
- Environmental hazards.
- Extraction state.
- Runtime performance.

### Director responsibilities

- Select valid events.
- Select valid spawn locations.
- Manage enemy population budgets.
- Manage boss concurrency.
- Manage event concurrency.
- Manage support concurrency.
- Maintain combat pacing.
- Prevent excessive downtime.
- Prevent excessive event overlap.
- Prevent impossible spawn situations.
- Maintain battlefield readability.
- Maintain runtime performance.

Do not automatically invalidate strong builds through hidden enemy scaling based solely on player damage output.

Difficulty should primarily scale through approved progression rules.

---

## 36. EVENT AND SUPPORT CONCURRENCY

Avoid overwhelming the player with too many unrelated events.

Use configurable budgets for:

- Major active events.
- Minor active events.
- Boss encounters.
- Friendly squads.
- Ground support vehicles.
- Aircraft.
- Environmental hazards.
- Active loot.
- Destructible effects.

During a normal expedition, prefer a small number of readable simultaneous events.

During Endless Warfare, allow more overlapping events as intensity increases.

Example:

- Horde invasion from the north.
- Friendly infantry defending the west.
- Helicopter support attacking a central group.
- Supply drop arriving near a workshop.
- Boss entering from the east.

These events may coexist if they remain readable and within performance budgets.

Avoid triggering every available event simultaneously.

---

## 37. OFF-SCREEN SIMULATION SIMPLIFICATION

Do not fully simulate every entity across a large map at maximum update frequency.

Use appropriate techniques supported by the existing engine:

- Spatial partitioning.
- Reduced AI update frequency at distance.
- Lightweight distant event resolution.
- Object pooling.
- Navigation update batching.
- Particle budgets.
- Projectile budgets.
- Entity activation ranges.
- Simplified distant combat.
- Visual level of detail.

Distant events may resolve using simplified logic when necessary.

When the player approaches, instantiate or activate the appropriate visible battlefield state.

Do not visibly teleport or arbitrarily delete important entities near the player.

Preserve event outcomes and rewards consistently.

---

## 38. HORDE INVASION SYSTEM

Maintain the previously approved directional horde system.

Hordes may enter through:

- Roads.
- Map boundaries.
- Forest paths.
- Building breaches.
- Zombie nests.
- Industrial entrances.
- Railway routes.
- Military perimeter breaches.
- Other validated spawn anchors.

Support existing and future invasion patterns:

- Frontal Assault.
- Pincer Attack.
- Encirclement.
- Breacher Assault.
- Runner Swarm.
- Siege Horde.
- Alpha Escort.
- Rolling Invasion.
- Multi-Directional Assault.
- Continuous Reinforcement.
- Mixed Elite Invasion.
- Boss-Led Invasion.

Use readable warnings.

Do not spawn enemies directly on top of the player.

Avoid unavoidable attacks from invalid off-screen locations.

Horde composition should use the expanded enemy catalog approved in previous prompts.

---

## 39. BOSS INTEGRATION

Every standard zone must include a meaningful boss encounter.

Bosses may appear:

- During extraction.
- During rare dynamic events.
- From nests.
- From containment failures.
- During military invasions.
- During Endless Warfare.

Integrate all previously approved boss families and boss abilities.

Bosses may interact with the environment through:

- Wall destruction.
- Vehicle destruction.
- Barricade destruction.
- Environmental hazards.
- Summoned enemies.
- Area denial.
- Defensive position disruption.

Do not require unique map-specific code for every boss.

Boss encounter locations must provide enough navigable combat space.

Multiple boss encounters in Endless must respect compatibility and concurrency rules.

Avoid combinations that create unavoidable damage or unreadable attack overlap.

---

## 40. HYBRID EXTRACTION SYSTEM

Preserve the previously approved Hybrid Extraction design.

The player may manually initiate extraction after the minimum exploration requirement.

If the player remains too long, threat escalation eventually initiates mandatory extraction preparation.

Use a shared state machine:

- EXPLORATION.
- THREAT_ESCALATION.
- EXTRACTION_WARNING.
- EXTRACTION_PREPARATION.
- HORDE_ASSAULT.
- BOSS_ENCOUNTER.
- EXTRACTION_READY.
- ZONE_TRANSITION.

Extraction must not require the player to stand inside a fixed capture circle throughout the entire battle.

Allow free movement.

The player may:

- Fight inside buildings.
- Move between sectors.
- Use defensive positions.
- Fight alongside friendly forces.
- Deploy summons.
- Use environmental hazards.
- Retreat and reposition.

After the required conditions are completed, the player reaches the extraction location.

Do not teleport the player into an extraction battle.

Provide readable warnings and valid routes.

---

## 41. EXTRACTION TYPE CATALOG

Support ten extraction presentation types:

1. Helicopter Extraction.
2. Military Truck Extraction.
3. APC Extraction.
4. Road Exit.
5. Train Extraction.
6. Boat Extraction.
7. Bunker Exit.
8. Convoy Extraction.
9. Emergency Evac.
10. Bridge Crossing.

All extraction types should reuse the same core extraction logic.

Differences should primarily involve:

- Visual presentation.
- Extraction anchor.
- Arrival animation.
- Vehicle or exit type.
- Horde entrance configuration.
- Environmental context.
- Minor configurable conditions.

Do not implement ten independent extraction systems.

---

## 42. FINAL BATTLEFIELD — DAWN FIELD

Dawn Field is the final standard expedition zone and the location of continuous post-victory Endless Warfare.

Theme:

A large military evacuation airfield attempting to survive a massive infected invasion.

The map should be larger than standard zones.

Use seeded modular generation while preserving the airfield identity.

### Major sectors

- Runway.
- Aircraft Hangars.
- Command Center.
- Barracks.
- Field Hospital.
- Armory.
- Workshop.
- Power Station.
- Vehicle Depot.
- Supply Depot.
- Helipad.
- Outer Perimeter.
- Defensive Checkpoints.
- Emergency Evacuation Area.
- Open Combat Fields.
- Temporary Reinforcement Positions.

Not every generated version must contain every optional sector.

Critical final boss and extraction requirements must always remain valid.

### Battlefield opportunities

Dawn Field should support:

- Large hordes.
- Multi-directional invasions.
- Final boss combat.
- Friendly military defense.
- Aircraft support.
- Ground vehicle support.
- Destructible buildings.
- Temporary workshops.
- Supply drops.
- Rescue events.
- Defensive collapses.
- Reinforcement events.
- Environmental hazards.

---

## 43. FINAL BOSS AND VICTORY TRANSITION

After defeating the final boss and satisfying victory requirements:

Record the standard expedition victory.

Present two choices:

### EXTRACT

Complete the expedition and return to the appropriate meta progression interface.

### STAY & FIGHT

Continue playing on the current Dawn Field battlefield.

Preserve:

- Current player build.
- Current class.
- Current skill tree.
- Current equipment.
- Current item stacks.
- Current mutations.
- Current evolutions.
- Current player-owned summons.
- Current Scrap.
- Current battlefield destruction.
- Current relevant building states.
- Current environmental state.

Do not reload the map.

Do not reset the battlefield.

Do not create a new expedition.

Do not switch to a separate game mode.

The standard victory remains recorded even if the player later dies during Endless Warfare.

---

## 44. CONTINUOUS ENDLESS WARFARE

Endless Warfare is a continuous escalation of the final battlefield.

It is not a traditional wave-based mode with mandatory downtime between waves.

Enemies should continue arriving.

Bosses should continue appearing.

Dynamic events should continue occurring.

Military forces should periodically arrive, fight, and leave.

Aircraft should periodically enter, provide temporary support, and depart.

The player should experience an ongoing war.

### Endless gameplay loop

FIGHT → LOOT → IMPROVE BUILD → RESPOND TO EVENTS → SURVIVE → REPEAT

### Continuous escalation

Scale through configurable progression rules:

- Enemy health.
- Enemy damage.
- Enemy movement speed within reasonable limits.
- Enemy population.
- Enemy composition.
- Elite frequency.
- Boss frequency.
- Boss combinations.
- Horde directions.
- Environmental pressure.
- Event intensity.
- Advanced enemy families.
- Alpha encounters.
- Apex encounters.

Do not rely exclusively on increasing enemy health.

Use more dangerous enemy combinations and battlefield situations.

### Endless pacing

Maintain short natural fluctuations in combat intensity.

Do not completely stop zombie spawning between artificial waves.

Players should still have opportunities to:

- Collect loot.
- Craft equipment.
- Evolve equipment.
- Select skill upgrades.
- Use temporary workshops.
- Reposition.
- Recover.
- Decide whether to extract.

---

## 45. ENDLESS BATTLEFIELD EVENT EXAMPLES

The following are illustrative scenarios, not fixed scripted stages.

### Early Endless

- Zombies enter from two directions.
- Infantry establishes a defensive position.
- A supply aircraft delivers resources.
- An Alpha appears.
- A helicopter provides brief support and leaves.

### Escalating Endless

- Additional horde directions activate.
- A friendly outpost becomes contested.
- A boss enters.
- An armored vehicle provides temporary support.
- A mobile workshop becomes available.

### Advanced Endless

- Multiple sectors become overrun.
- Buildings become damaged.
- Several elites appear.
- A compatible multi-boss encounter begins.
- Friendly forces establish a new temporary position.
- A gunship attacks a large horde and departs.

### Extreme Endless

- Continuous multi-directional invasions.
- Frequent Alpha and Apex encounters.
- Dangerous boss combinations.
- Rare large military interventions.
- Emergency supplies.
- High-intensity environmental interactions.
- Continuous opportunities for further build development.

Do not hard-code these scenarios to specific timestamps.

Use the Endless Director and configurable intensity tiers.

---

## 46. ENDLESS RESOURCE RENEWAL

The final battlefield must not become permanently empty of useful content.

Provide renewable opportunities through:

- Supply drops.
- Boss rewards.
- Elite rewards.
- Military reinforcement.
- Temporary workshops.
- Mobile medical support.
- Temporary traders.
- Experimental equipment drops.
- Mutation caches.
- Temporary defensive equipment.
- Emergency barricades.
- Rare evolution opportunities.

Destroyed permanent buildings should not magically regenerate.

Instead, introduce temporary replacement services.

Examples:

- Destroyed Workshop → Mobile Workshop Event.
- Destroyed Field Hospital → Medical Team Event.
- Destroyed Turret → Temporary Turret Deployment.
- Overrun Outpost → Reinforcement at Another Sector.
- Exhausted Supply Depot → Supply Drop.

Temporary replacements must follow their own event lifecycles.

Do not allow renewable resources to become exploitable infinite rewards without meaningful combat or risk.

---

## 47. ENDLESS EXTRACTION

The player must be able to leave Endless Warfare through a valid extraction opportunity.

Do not require restarting the final boss encounter.

Provide a readable extraction request or available evacuation point.

Extraction may require a short preparation or survival condition, depending on balancing.

Avoid trapping players indefinitely in Endless.

Record:

- Standard expedition victory.
- Endless survival time.
- Endless kills.
- Boss kills.
- Highest Endless difficulty tier.
- Final build.
- Relevant achievements.
- Extraction or death outcome.

Death during Endless must not erase the previously recorded standard expedition victory.

---

## 48. ENVIRONMENTAL STORYTELLING

Use lightweight environmental storytelling.

Examples:

- Crashed helicopters.
- Abandoned military vehicles.
- Failed barricades.
- Damaged quarantine rooms.
- Abandoned evacuation luggage.
- Broken communication equipment.
- Emergency warning signs.
- Military equipment.
- Destroyed research facilities.
- Zombie-infested civilian shelters.
- Short optional radio messages.

Map-specific themes:

- Black Pine — Helicopter crash.
- Last Fill — Failed civilian evacuation.
- Mercy Clinic — Medical system collapse.
- Lockdown — Failed quarantine.
- Iron Yard — Emergency industrial conversion.
- Relay 07 — Lost communication.
- Blacksite — Failed experiments.
- Dawn Field — Final military evacuation.

Do not require lengthy cutscenes.

Do not interrupt combat with mandatory lore reading.

---

## 49. ADDITIONAL WORLD FEATURES

Support or prepare compatible architecture for:

### High-priority features

- Dynamic lighting.
- Local blackout effects.
- Roof visibility.
- Line-of-sight readability.
- Cover interactions.
- Noise attraction.
- Building infestation.
- Dynamic frontline.
- Lightweight event chains.
- Local power networks.
- Mobile workshops.
- Temporary fortifications.
- Local hazard areas.
- Seeded environmental storytelling.

### Optional future extensions

- Secret rooms.
- Additional weather profiles.
- Fog.
- Rain.
- Snow effects.
- Additional lighting profiles.
- Simplified time-of-day variations.
- New biomes.
- New building modules.
- New environmental reactions.
- New military support types.
- New enemy families.
- New boss families.

Do not implement complex future systems unless they are necessary for the current approved gameplay.

---

## 50. DATA-DRIVEN CONTENT ARCHITECTURE

Use expandable content registries where appropriate.

Conceptual definitions:

- MapDefinition.
- BiomeDefinition.
- LayoutGenerationProfile.
- BuildingDefinition.
- InteriorModuleDefinition.
- MaterialDefinition.
- EnvironmentalObjectDefinition.
- HazardDefinition.
- ReactionDefinition.
- POIDefinition.
- EventTemplateDefinition.
- EventDefinition.
- EventRewardDefinition.
- FriendlyUnitDefinition.
- GroundSupportDefinition.
- AirSupportDefinition.
- SectorDefinition.
- HordePatternDefinition.
- ExtractionDefinition.
- EndlessScalingProfile.

These names are conceptual.

Adapt naming and architecture to the existing project.

Do not introduce unnecessary abstraction.

The goal is to allow future content expansion without repeatedly rewriting core systems.

---

## 51. CONTENT EXPANSION TARGETS

The initial design catalog includes:

| Content Category        | Initial Catalog |
| ----------------------- | --------------: |
| Maps                    |              30 |
| Building Archetypes     |              40 |
| Environmental Objects   |              60 |
| Dynamic Events          |              80 |
| Event Templates         |              12 |
| POI Categories          |              24 |
| Material Types          |              12 |
| Friendly Infantry       |              18 |
| Ground Support Vehicles |               6 |
| Aircraft Types          |               9 |
| Extraction Types        |              10 |
| Sector States           |               7 |
| Unified Game Modes      |               1 |

These are content targets, not architectural limits.

Do not reduce the design catalog merely to simplify implementation.

Instead, simplify the underlying systems.

Multiple content definitions may reuse:

- The same AI.
- The same event template.
- The same interaction.
- The same animation.
- The same model with variants.
- The same weapon system.
- The same destruction component.
- The same hazard system.
- The same support lifecycle.

Maintain the complete catalog as a development reference even when individual content entries require future assets or implementation phases.

---

## 52. PERFORMANCE AND STABILITY REQUIREMENTS

Larger maps and continuous Endless Warfare must remain performant.

Prioritize:

- Object pooling.
- Spatial queries.
- Local navigation updates.
- Entity budgets.
- AI update scheduling.
- Particle limits.
- Projectile limits.
- Loot aggregation.
- Corpse cleanup.
- Debris cleanup.
- Support entity cleanup.
- Event cleanup.
- Hazard cleanup.
- Memory stability.

Use runtime budgets instead of unlimited entity accumulation.

Difficulty may continue scaling even when the maximum active entity count is reached.

Do not allow:

- Infinite aircraft accumulation.
- Infinite temporary soldiers.
- Infinite loot objects.
- Infinite corpses.
- Infinite debris.
- Infinite fire propagation.
- Infinite event chains.
- Infinite projectile recursion.
- Permanent references to completed events.
- Unbounded memory growth during Endless.

Performance targets should be determined after auditing the current project and target hardware.

---

## 53. GAMEPLAY READABILITY REQUIREMENTS

Despite the increased battlefield scale, the player must always be able to identify:

- Their own character.
- Friendly units.
- Hostile enemies.
- Elite enemies.
- Bosses.
- Dangerous attacks.
- Environmental hazards.
- Collectible loot.
- Important equipment.
- Active events.
- Available support.
- Extraction locations.

Prioritize readability over excessive visual effects.

Loot must glow clearly.

Boss attacks must remain readable during military support events.

Buildings must not hide dangerous enemies or projectiles unfairly.

Aircraft effects must not obscure the entire battlefield.

Allow configurable reductions in:

- Screen shake.
- Explosion effects.
- Particles.
- Damage numbers.
- Environmental effects.
- Nonessential visual clutter.

Detailed UI presentation may be decided separately by the implementation agent.

---

## 54. SCOPE RESTRICTIONS

Do not implement the following as part of this prompt:

- True seamless open world.
- Infinite map streaming.
- Multiple playable building floors.
- Elevators.
- Staircase navigation.
- Separate interior loading scenes.
- Complex inventory container searching.
- Realistic structural collapse.
- Realistic fire simulation.
- Realistic water simulation.
- Realistic electrical networks.
- Complex military logistics.
- RTS territory management.
- Permanent military army management.
- Aircraft flight simulation.
- Player-controlled vehicles.
- Base building.
- Hunger.
- Thirst.
- Farming.
- Complex NPC schedules.
- Complex dialogue trees.
- Daily challenges.
- Weekly challenges.
- Separate Endless game mode.
- Mandatory multiplayer systems.

Keep the game focused on action combat, build development, exploration, and dynamic warfare.

---

## 55. IMPLEMENTATION STRATEGY

Do not attempt to implement every system simultaneously.

Maintain the full content catalog while developing reusable systems incrementally.

### Phase A — Existing Project Audit

Inspect:

- Current map architecture.
- Current procedural generation.
- Current buildings.
- Current destruction.
- Current navigation.
- Current loot.
- Current enemy spawning.
- Current boss systems.
- Current extraction.
- Current support systems.
- Current performance constraints.

Identify compatibility requirements.

### Phase B — Seeded Map Foundation

Implement or extend:

- Deterministic seeds.
- Modular layouts.
- Larger map support.
- Road generation.
- Building placement.
- Interior generation.
- POI placement.
- Generation validation.

### Phase C — Building and Loot Foundation

Implement:

- Ground-floor interiors.
- Roof visibility.
- Accessible entrances.
- Visible glowing loot.
- Simple pickup behavior.
- Modular destruction.
- Navigation updates.

### Phase D — Environment Foundation

Implement:

- Shared environmental objects.
- Material definitions.
- Local hazards.
- Power groups.
- Environmental reactions.
- Noise attraction.

### Phase E — Dynamic Events

Implement:

- Shared event templates.
- Event lifecycle.
- Event definitions.
- Event consequences.
- Event cleanup.
- Event concurrency.

### Phase F — Military and Support

Implement:

- Shared friendly AI.
- Infantry definitions.
- Temporary ground support.
- Temporary air support.
- Automatic support departure.
- Support cleanup.
- Faction interactions.

### Phase G — Battlefield Director

Implement:

- World coordination.
- Horde directions.
- Boss integration.
- Sector states.
- Lightweight frontlines.
- Event scheduling.
- Runtime budgets.

### Phase H — Expedition Integration

Integrate:

- Map route selection.
- Targeted loot.
- Hybrid extraction.
- Boss encounters.
- Zone transitions.
- Existing progression systems.

### Phase I — Dawn Field and Endless Warfare

Implement:

- Seeded final battlefield.
- Final boss victory transition.
- Stay & Fight.
- Continuous invasions.
- Continuous boss encounters.
- Renewable resources.
- Temporary military intervention.
- Endless extraction.
- Endless performance stability.

### Phase J — Content Expansion

Populate and expand the complete approved content catalogs using the established shared systems.

Preserve placeholders and development definitions for content that is not yet production-ready.

Do not present incomplete placeholder content as finished gameplay.

---

## 56. ACCEPTANCE CRITERIA

The implementation should satisfy the following conditions.

### Map generation

- Different seeds produce meaningfully different layouts.
- Identical generation seeds reproduce the same initial layout under the same content version.
- Every generated map remains navigable.
- Required objectives remain accessible.
- Larger maps remain dense with gameplay opportunities.

### Buildings

- Accessible buildings use one playable ground floor.
- Entering buildings requires no loading screen.
- Roof visibility works correctly.
- Interiors remain suitable for combat.
- Loot is visible and accessible.
- Destruction updates collision and navigation.

### Loot

- Important loot is easy to identify.
- Compatible resources are easy to collect.
- Equipment choices remain intentional.
- Loot cannot become permanently trapped in invalid geometry.
- Rewards cannot be duplicated through repeated interaction.

### Events

- Events are understandable without lengthy instructions.
- Events can succeed, fail, or expire.
- Ignored events resolve appropriately.
- Event consequences are consistent.
- Completed events clean up correctly.
- New events can be added through reusable templates.

### Military support

- Friendly forces fight hostile infected.
- Temporary helicopters arrive, attack, and depart automatically.
- Temporary aircraft do not remain indefinitely.
- Temporary ground support resolves and departs.
- Temporary support does not remove persistent player-owned summons.
- Support does not generate unlimited rewards.

### Extraction

- Every standard zone includes a boss encounter.
- Hybrid extraction functions correctly.
- Players retain movement freedom during extraction combat.
- Extraction locations remain accessible.
- Zone transitions preserve approved run progression.

### Endless

- Final victory is recorded correctly.
- Stay & Fight continues on the same map.
- The player's build remains intact.
- Zombies continue invading from multiple directions.
- Bosses continue appearing.
- Dynamic events continue occurring.
- Military and aircraft support periodically arrive and depart.
- Renewable resources remain available.
- Destroyed buildings do not arbitrarily regenerate.
- The player can eventually extract or die.
- Runtime memory and entity counts remain controlled during extended sessions.

### Architecture

- Content definitions are expandable.
- Shared systems are reused.
- Existing working gameplay is preserved.
- Major systems remain independently testable.
- Configuration values are not unnecessarily hard-coded.

---

## 57. REQUIRED INITIAL AGENT RESPONSE

Before major implementation, provide:

1. Existing project architecture summary.
2. Existing systems that can be reused.
3. Existing systems requiring modification.
4. Proposed seeded map architecture.
5. Proposed building and interior architecture.
6. Proposed loot visibility and pickup integration.
7. Proposed destruction integration.
8. Proposed dynamic event architecture.
9. Proposed temporary military support lifecycle.
10. Proposed World Director architecture.
11. Proposed Dawn Field and Endless integration.
12. Compatibility assessment with Master Prompts 01–08.
13. Performance risks.
14. Required assets.
15. Implementation phases.
16. Testing strategy.
17. Any necessary architecture decisions requiring approval.

Do not silently replace major existing systems.

Do not claim that functionality is complete without implementing and testing it.

Use reasonable defaults for minor implementation details.

Request approval before irreversible or major architectural changes.

---

## 58. FINAL DIRECTIVE

Build ROTGUN into a dynamic zombie battlefield where every expedition feels different.

The player should be able to:

- Explore larger procedurally varied maps.
- Enter simple ground-floor buildings.
- Immediately recognize valuable glowing loot.
- Fight through streets, warehouses, hospitals, forests, laboratories, and military bases.
- Destroy walls, vehicles, and defensive structures.
- Discover equipment and mutations.
- Develop powerful builds.
- Rescue survivors.
- Fight alongside friendly soldiers.
- Witness military positions becoming overrun.
- Receive temporary helicopter and aircraft support.
- Defeat bosses.
- Survive directional hordes.
- Extract into the next zone.
- Defeat the final boss.
- Continue fighting indefinitely on the final battlefield.

Keep individual mechanics simple.

Keep content diverse.

Keep the battlefield active.

Keep the architecture expandable.

Keep the player in control.

**Do not build a complicated simulation of an apocalypse.**

**Build an exciting, replayable action roguelite battlefield inside an apocalypse.**

EXPLORE.
FIGHT.
LOOT.
BUILD.
SURVIVE.
EXTRACT.
OR STAY AND FIGHT.

END OF MASTER PROMPT 09.
