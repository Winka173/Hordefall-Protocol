# MASTER PROMPT 01

# ROTGUN — FLIGHT 07

## Core Gameplay & Expedition System

---

## 1. ROLE & DEVELOPMENT CONTEXT

Act as a senior indie game designer, gameplay programmer, systems architect, and roguelite specialist.

You are working on an existing game called **RotGun — Flight 07**, a single-player, top-down/isometric twin-stick zombie shooter set in a post-apocalyptic world.

The current game already contains weapons, characters, zombies, bosses, destructible environments, zombie body parts, equipment, maps, shops, and multiple gameplay systems.

The objective is to evolve the existing game into a deeper, highly replayable Action Roguelite Shooter without unnecessarily rebuilding functional systems or expanding the project beyond a realistic indie development scope.

Before implementing anything:

- Inspect the existing codebase and architecture.
- Identify reusable systems, assets, maps, enemies, weapons, and gameplay mechanics.
- Identify technical limitations and dependencies.
- Preserve existing functional features whenever possible.
- Prefer refactoring and extending existing systems over replacing them.
- Do not assume a particular engine, framework, or programming language before inspecting the project.
- Do not implement every proposed feature simultaneously.
- Report conflicts between this design and existing systems before making destructive changes.

This document establishes the official gameplay direction. Detailed balancing and individual subsystem specifications will be provided separately.

---

## 2. GAME IDENTITY

**Game name:** RotGun — Flight 07

**Genre:** Expedition Action RPG Roguelite Shooter

**Perspective:** Top-down / Isometric

**Combat:** Real-time twin-stick shooting

**Primary mode:** Single-player

**Target standard run duration:** 20–30 minutes

**Progression model:** Full Roguelite

**World structure:** Multiple compact semi-open zones

**Core fantasy:**

The player is a survivor of a helicopter crash in a zombie-infested world. They must travel through dangerous locations, explore abandoned structures, collect equipment and mutations, develop increasingly powerful builds, participate in dynamic military and survivor events, and fight through massive zombie assaults to reach extraction.

Every expedition should create a different combination of encounters, equipment, mutations, allies, risks, and combat situations.

### Core pillars

1. **COMBAT** — Responsive, satisfying, skill-based zombie combat.
2. **BUILD** — Creative character development and powerful item interactions.
3. **EXPLORE** — Meaningful exploration without excessive travel time.

Every major gameplay feature must support at least one of these pillars.

### Design philosophy

- Easy to understand, difficult to master.
- Short runs with meaningful progression.
- High replayability through systemic interactions.
- Frequent and satisfying rewards.
- Multiple viable builds and playstyles.
- Meaningful risk-versus-reward decisions.
- Strong power progression within each run.
- Limited development scope with reusable systems.

Prioritize emergent gameplay over excessive amounts of handcrafted content.

---

## 3. DESIGN REFERENCES

Study the following games for their underlying design principles:

| Game                         | Design reference                                                 |
| ---------------------------- | ---------------------------------------------------------------- |
| Risk of Rain 2               | Item stacking, escalating difficulty, stage exploration, looping |
| Gunfire Reborn               | Distinct classes, active abilities, build diversity              |
| Brotato                      | Compact progression, frequent rewards, accessible gameplay       |
| Vampire Survivors            | Power escalation and equipment evolution                         |
| Noita                        | Systemic interactions and equipment modification                 |
| Hades                        | Meta progression and replayability                               |
| Left 4 Dead                  | Horde pacing and encounter direction                             |
| Project Zomboid              | Environmental storytelling and building exploration              |
| Deep Rock Galactic: Survivor | Class specialization and automated combat support                |

Use these references as inspiration, not as instructions to copy their content, assets, interfaces, or exact mechanics.

RotGun must retain its own identity.

---

## 4. CORE GAMEPLAY LOOP

The primary gameplay loop is:

EXPLORE → FIGHT → LOOT → BUILD → PARTICIPATE IN EVENTS → PREPARE EXTRACTION → SURVIVE HORDE → DEFEAT BOSS → ADVANCE

During each zone, the player should:

1. Enter a new semi-open area.
2. Explore buildings and points of interest.
3. Fight roaming zombies and special enemies.
4. Collect passive items, equipment, mutation parts, EXP, and Scrap.
5. Improve their build through stacking, crafting, skills, and evolution.
6. Discover optional dynamic events.
7. Decide whether to continue exploring or initiate extraction.
8. Prepare for a directional zombie assault.
9. Survive the Horde.
10. Defeat the zone's Alpha Boss.
11. Receive rewards and select the next zone.

Repeat until the final extraction encounter is completed.

Do not require the player to complete the same sequence of three mandatory interactions in every zone.

The player should control their exploration priorities and preparation strategy.

---

## 5. RUN STRUCTURE

A standard expedition should contain approximately four zones.

### Target pacing

| Zone   | Target duration | Gameplay purpose                           |
| ------ | --------------- | ------------------------------------------ |
| Zone 1 | 4–5 minutes     | Establish the initial build                |
| Zone 2 | 5–6 minutes     | Develop equipment and class identity       |
| Zone 3 | 5–7 minutes     | Unlock major synergies and evolutions      |
| Zone 4 | 6–8 minutes     | Complete the build and final confrontation |

These durations include exploration, combat, events, preparation, Horde encounters, and boss fights.

The target total is approximately 20–30 minutes, excluding unusually long pauses or menu interactions.

Each zone should have:

- A distinct visual and environmental identity.
- Compact explorable spaces.
- Multiple points of interest.
- Randomized loot placement.
- Optional dynamic events.
- Roaming zombie encounters.
- Elite enemies.
- An extraction location or mechanism.
- A directional Horde encounter.
- A zone boss.

The first zone may use a weaker Alpha or introductory boss.

Later zones should introduce more dangerous enemy compositions and encounter modifiers.

---

## 6. WORLD & MAP STRUCTURE

### 6.1 Selected model: Mini Expedition

Do not build a fully seamless open world.

Do not implement an infinite procedural world as a requirement for the initial release.

Use compact, handcrafted, semi-open zones connected through expedition progression.

Players must be able to freely explore within each zone without being forced along a single linear corridor.

Each zone should feel like a small location within a larger interconnected world.

### 6.2 Map reuse

Reuse existing RotGun maps whenever technically practical.

Potential locations include:

- Black Pine
- Last Fill
- Tollway
- Mercy Clinic
- Lockdown
- Silos
- Iron Yard
- Dry Dock
- Line Nine
- Spillway
- Relay 07
- Dawn Field

Existing locations may be adapted into compact exploration zones, major points of interest, event locations, or extraction arenas.

Do not discard existing map content unnecessarily.

### 6.3 Route selection

At appropriate transition points, allow players to choose between two or more possible destinations.

Each destination should communicate its general identity and reward opportunities.

Examples:

- Hospital: healing and biological items.
- Industrial facility: crafting materials and mechanical upgrades.
- Military outpost: weapons, armor, and military support.
- Research laboratory: mutation and evolution opportunities.

Route selection should influence build development.

Avoid making every route mechanically identical.

### 6.4 Exploration density

Maps must be compact enough to support short runs.

Avoid:

- Long empty roads.
- Excessive walking.
- Large unused spaces.
- Repetitive backtracking.
- Mandatory exploration of every building.

As an initial playtest target, players should frequently encounter something meaningful within approximately 15–30 seconds of active exploration.

Meaningful discoveries include loot, enemies, buildings, events, environmental opportunities, and upgrades.

---

## 7. POINTS OF INTEREST

Points of interest, or POIs, are explorable locations that provide combat encounters, resources, and build opportunities.

Initial POI categories:

| POI                  | Primary gameplay value                      |
| -------------------- | ------------------------------------------- |
| Residential Building | General loot                                |
| Gas Station          | Fuel, explosive objects, fire-related items |
| Warehouse            | Scrap and crafting opportunities            |
| Hospital             | Healing and biological items                |
| Military Outpost     | Weapons, armor, reinforcements              |
| Workshop             | Equipment crafting and enhancement          |
| Research Laboratory  | Mutations and evolution                     |
| Radio Station        | Reconnaissance and military support         |

Each POI should use reusable building components and encounter templates.

Buildings should initially remain single-floor structures with simple interiors.

Preserve and reuse existing destructible environment mechanics.

Avoid complex architectural simulation, multi-floor navigation, realistic structural physics, or detailed survival simulation.

Loot categories should make locations strategically relevant to different builds.

---

## 8. HYBRID EXTRACTION SYSTEM

### Selected model: Hybrid Extraction

The player can voluntarily initiate extraction when ready.

However, remaining in a zone for too long increases pressure and eventually triggers a forced Horde encounter.

This creates a meaningful decision between:

- Leaving early with an incomplete build.
- Exploring additional locations.
- Completing optional events.
- Collecting more resources.
- Risking a stronger extraction encounter.

### 8.1 Zone states

Implement extraction through a clear state machine or equivalent architecture:

1. EXPLORATION
2. THREAT_ESCALATION
3. EXTRACTION_WARNING
4. EXTRACTION_PREPARATION
5. HORDE_ASSAULT
6. BOSS_ENCOUNTER
7. EXTRACTION_READY
8. ZONE_TRANSITION

The implementation may adapt these states to the existing architecture.

### 8.2 Manual extraction

The player may initiate extraction through an appropriate interaction, such as:

- Radio beacon.
- Military communication terminal.
- Evacuation signal.
- Extraction vehicle.
- Zone-specific exit mechanism.

Extraction should become available after a short initial exploration period.

Do not require repetitive mandatory objectives merely to unlock extraction.

### 8.3 Forced extraction

If the player remains in a zone beyond its intended exploration window:

- Increase local threat.
- Provide escalating visual and audio warnings.
- Increase zombie activity.
- Trigger an approaching Horde.
- Guide the player toward a viable extraction encounter.

Forced extraction must not instantly teleport the player or spawn unavoidable enemies directly beside them.

The player must receive reasonable warning and preparation time.

### 8.4 Extraction completion

Extraction is completed only after the required Horde phase and zone boss have been defeated or resolved according to the encounter rules.

The player then receives rewards and advances to the next zone.

Extraction cannot be repeatedly activated to farm unlimited rewards.

---

## 9. DIRECTIONAL HORDE SYSTEM

Hordes must feel like organized waves of infected approaching from identifiable directions rather than enemies randomly spawning around the player.

### 9.1 Core requirements

- Spawn enemies from valid map entry points.
- Use roads, entrances, open terrain, and appropriate environmental routes.
- Provide directional warnings.
- Avoid spawning enemies visibly beside the player.
- Respect navigation and collision constraints.
- Allow players to reposition and prepare.
- Support different enemy compositions.
- Enforce active enemy budgets and performance limits.

### 9.2 Horde patterns

Support reusable attack patterns:

| Pattern         | Behavior                                         |
| --------------- | ------------------------------------------------ |
| Frontal Assault | A concentrated Horde from one direction          |
| Pincer Attack   | Two groups approaching from different directions |
| Encirclement    | Multiple smaller groups surrounding the area     |
| Breacher Horde  | Heavy infected pressure defensive structures     |
| Runner Swarm    | Fast infected overwhelm exposed positions        |
| Siege Horde     | Mixed melee and ranged infected                  |
| Alpha Escort    | Special infected support the boss                |
| Rolling Horde   | Infected pursue the player during movement       |

Initially implement a small subset of these patterns using shared spawning logic.

Additional patterns should primarily be data-driven configurations.

### 9.3 Telegraphing

Communicate incoming attacks through:

- Radio messages.
- Directional HUD indicators.
- Distant zombie sounds.
- Environmental movement.
- Visible approaching enemies.
- Warning markers.

Players should understand where danger is coming from and have an opportunity to respond.

### 9.4 Tactical freedom

Do not force the player to remain inside a small capture circle throughout the encounter.

Allow the player to:

- Reposition.
- Use buildings and narrow passages.
- Deploy turrets.
- Command or benefit from allies.
- Use drones.
- Exploit destructible environments.
- Use explosive environmental objects.
- Change defensive positions.
- Retreat from overwhelming pressure.

Different classes should be able to solve the same Horde encounter through different playstyles.

---

## 10. EXTRACTION ASSAULT ENCOUNTER

Each zone ends with a major combat encounter consisting of preparation, Horde pressure, and a boss confrontation.

### Initial pacing target

| Phase                  | Approximate timing |
| ---------------------- | ------------------ |
| Incoming Horde Warning | 0–15 seconds       |
| First Assault          | 15–45 seconds      |
| Escalation             | 45–75 seconds      |
| Alpha Arrival          | 75 seconds onward  |

The intended total encounter duration is approximately 90–120 seconds for normal encounters.

Boss encounters may take longer depending on player performance.

These values are initial tuning targets, not hard-coded requirements.

### Encounter progression

**Preparation**

- Communicate incoming attack directions.
- Allow the player to deploy abilities and summons.
- Activate previously earned military support.
- Give the player time to choose a defensive position.

**First Assault**

- Introduce a primary Horde.
- Establish the initial attack direction.

**Escalation**

- Introduce special infected.
- Add additional attack directions or enemy compositions.
- Increase tactical pressure.

**Alpha Arrival**

- Introduce the zone boss.
- Maintain controlled zombie pressure.
- Avoid excessive enemy spawning that makes boss mechanics unreadable.

**Resolution**

- Defeat the boss.
- Resolve remaining encounter requirements.
- Stop encounter-specific reinforcements.
- Grant rewards.
- Open the exit.

Do not make every extraction encounter identical.

Vary Horde patterns, boss combinations, environmental conditions, and available support.

---

## 11. DYNAMIC WORLD EVENTS

Dynamic events are optional gameplay situations discovered during exploration.

Events should provide short, meaningful encounters rather than lengthy side quests.

The player may participate, ignore, or abandon an event.

A normal zone should contain a limited number of events to preserve the 20–30-minute run target.

### Primary event types

#### 11.1 Hold the Line

A friendly military or survivor outpost is under attack.

The player assists friendly NPCs, turrets, and defensive structures.

Potential rewards:

- Military equipment.
- Scrap.
- Friendly reinforcements.
- Defensive support during extraction.

#### 11.2 Distress Signal

A survivor or group of soldiers requests assistance.

The player must reach and protect the survivors.

Potential rewards:

- Friendly combat ally.
- Medic support.
- Reconnaissance information.
- Equipment or resources.

#### 11.3 Supply Drop

A friendly aircraft delivers a supply crate.

The crate may attract nearby infected.

Potential rewards:

- Passive items.
- Equipment.
- Mutation parts.
- Scrap.

#### 11.4 Air Support

A friendly aircraft provides temporary combat assistance.

Possible effects:

- Area damage.
- Temporary suppressive fire.
- Horde disruption.
- Emergency support during extraction.

#### 11.5 Lost Convoy

A military convoy is trapped or attacked.

The player clears the surrounding enemies or protects a short movement sequence.

Potential rewards:

- Military supplies.
- Equipment.
- Reinforcements.

#### 11.6 Infested Nest

A dangerous infected structure is discovered.

The player may destroy it to obtain biological resources.

Potential rewards:

- Mutation parts.
- Evolution opportunities.
- Reduced local infected pressure.

#### 11.7 Wandering Trader

A temporary merchant provides randomized items and equipment.

The player may spend Scrap to improve or redirect their build.

#### 11.8 Alpha Hunt

A roaming Alpha or elite infected appears in the zone.

The player may hunt it for valuable rewards or avoid the encounter.

### Additional event candidates

- Emergency Workshop.
- Friendly Patrol.
- Experimental Weapon.
- Horde Migration.
- Overrun Outpost.
- Blood Contract.
- Power Failure.
- Emergency Medical Supplies.

These are expansion candidates, not mandatory initial implementation requirements.

---

## 12. REUSABLE EVENT ARCHITECTURE

Do not implement every event as an independent gameplay system.

Build reusable event templates:

| Template         | Example events                                    |
| ---------------- | ------------------------------------------------- |
| DEFEND_TARGET    | Outpost defense, radio defense, supply protection |
| RESCUE_TARGET    | Rescue soldier, medic, survivor                   |
| ESCORT_TARGET    | Convoy, survivor escort                           |
| ELIMINATE_TARGET | Alpha hunt, infected nest                         |
| CLAIM_REWARD     | Supply drop, trader, experimental equipment       |

Each event definition should support configurable:

- Spawn requirements.
- Valid locations.
- Activation conditions.
- Objective type.
- Enemy budget.
- Duration.
- Success conditions.
- Failure conditions.
- Rewards.
- Extraction modifiers.
- Cooldowns.
- Visual and audio presentation.

Events must have clear states, including activation, completion, failure, and abandonment.

Prevent overlapping events from creating uncontrolled enemy counts or impossible objectives.

---

## 13. EVENT CONSEQUENCES

Events should influence later gameplay instead of functioning only as isolated reward dispensers.

Examples:

| Completed event       | Potential extraction consequence              |
| --------------------- | --------------------------------------------- |
| Rescue soldiers       | Friendly soldiers assist during extraction    |
| Defend outpost        | Turrets or defensive support become available |
| Restore radio         | Military support becomes available            |
| Rescue medic          | Temporary healing support                     |
| Recover convoy        | Additional supplies before the Horde          |
| Destroy infected nest | Reduce one enemy reinforcement group          |
| Complete Alpha Hunt   | Obtain a mutation before the zone boss        |
| Accept Blood Contract | Gain power but increase encounter danger      |

Use lightweight run-state flags and configurable modifiers.

Do not implement a complex narrative simulation or faction reputation system.

Event rewards should be valuable without becoming mandatory for every successful run.

---

## 14. MILITARY SUPPORT SYSTEM

Military support is a signature gameplay feature of RotGun.

Players may receive support through dynamic events, radio interactions, class abilities, or special rewards.

### Support categories

- Airstrike.
- Artillery Barrage.
- Gunship Support.
- Supply Drop.
- Infantry Reinforcement.
- Emergency Medical Support.
- Turret Drop.
- Recon Scan.

Support may be temporary, consumable, cooldown-based, or event-dependent.

Commander should specialize in military support, but other classes must also have opportunities to receive it.

### Indie implementation requirements

Do not build complex aircraft simulation.

Aircraft support may be represented through:

- Radio communication.
- Aircraft shadows.
- Flyover sprites.
- Sound effects.
- Particle effects.
- Configurable area effects.
- Temporary combat entities.

Reuse existing damage, explosion, projectile, healing, and summon systems.

Military support must assist the player without automatically completing entire encounters.

Prevent infinite support generation and recursive support interactions.

---

## 15. PROGRESSION MODEL — FULL ROGUELITE

All combat power acquired during a run resets when the run ends.

### Reset after each run

- Character level.
- Skill points.
- Selected skill upgrades.
- Temporary specialization.
- Weapons acquired during the run.
- Armor and equipment.
- Equipment enhancement levels.
- Item stacks.
- Mutation parts.
- Equipment evolutions.
- Temporary allies.
- Summons and support charges.
- Scrap.
- Temporary buffs and curses.

### Persistent progression

- Unlocked classes.
- Unlocked starting options.
- Unlocked equipment.
- Unlocked items.
- Unlocked evolution recipes.
- Discovered content.
- Research progression.
- Achievements.
- Personal records.
- Difficulty modifiers.
- Build history.

Meta progression should primarily unlock new possibilities rather than provide unlimited permanent statistical advantages.

A new player should be capable of winning through skill and effective build decisions.

---

## 16. SMART LOOT SYSTEM

RotGun must not become a traditional inventory-heavy Looter Shooter.

Avoid excessive randomized equipment affixes and frequent comparisons between nearly identical weapons.

Use four primary loot categories.

### 16.1 Passive Items

- Automatically contribute to the player's build.
- Stack when duplicate items are acquired.
- Do not occupy conventional inventory slots.
- Provide meaningful combat effects and synergies.

### 16.2 Equipment

Use a compact equipment structure.

Initial proposed slots:

- Weapon.
- Armor.
- Boots.
- Accessory.

Preserve existing secondary weapon functionality where appropriate.

Equipment should have clear gameplay identities rather than excessive randomized statistics.

### 16.3 Mutation Parts

Reuse and expand the existing zombie body-part system.

Mutation parts should support:

- Equipment modification.
- Biological effects.
- Crafting.
- Evolution.
- Special combat interactions.

### 16.4 Scrap

Scrap is the primary in-run economic resource.

Use Scrap for:

- Purchasing items.
- Crafting.
- Equipment enhancement.
- Rerolling rewards.
- Selected event interactions.

Avoid unnecessary currencies and large crafting-material inventories.

### Reward sources

| Source         | Typical reward                        |
| -------------- | ------------------------------------- |
| Common Zombie  | EXP, Scrap                            |
| Elite Zombie   | Passive item, mutation part           |
| Loot Container | Passive item, equipment               |
| Level Up       | Skill point                           |
| POI            | Themed loot                           |
| Workshop       | Crafting and enhancement              |
| Boss           | Major reward or evolution opportunity |
| Dynamic Event  | Specialized rewards or support        |

---

## 17. ITEM STACKING

Item stacking is one of the primary sources of build diversity.

Duplicate passive items should strengthen their effects according to configurable stacking rules.

Support different scaling models:

- Linear stacking.
- Diminishing returns.
- Threshold-based effects.
- Capped effects.
- Conditional effects.

Items should support shared combat triggers such as:

- On Hit.
- On Kill.
- On Critical Hit.
- On Reload.
- On Dash.
- On Damage Taken.
- On Ability Used.
- On Summon Attack.
- On Status Applied.

Do not create separate implementations of identical effects for weapons, armor, abilities, and summons.

Use shared effect definitions and configurable inheritance rules.

Prevent infinite proc loops, recursive spawning, uncontrolled healing, and exponential entity growth.

Detailed item definitions will be specified in a separate design document.

---

## 18. EQUIPMENT CRAFTING & EVOLUTION

Crafting and evolution must apply to more than weapons.

Supported equipment categories may include weapons, armor, boots, accessories, and class-specific summon equipment.

### Crafting actions

- Enhance: Improve equipment.
- Modify: Add or change behavior.
- Evolve: Transform equipment into a more powerful form.
- Recycle: Convert unwanted equipment into useful resources.

### Initial enhancement structure

Equipment Level I → Level II → Level III → Evolution

Prefer a small number of meaningful upgrades over lengthy enhancement ladders.

Evolution should change gameplay behavior, not merely increase damage or armor.

Examples:

- Rifle → Storm Rifle.
- Combat Vest → Storm Armor.
- Combat Boots → Phantom Boots.
- Basic Turret → Tesla Turret.
- Combat Drone → Storm Drone.

Evolution requirements may involve:

- Equipment level.
- Mutation parts.
- Compatible passive items.
- Scrap.
- Class-related conditions.

Keep crafting interactions fast and understandable.

The player should be able to complete meaningful equipment evolutions within a standard 20–30-minute run.

---

## 19. CLASS SYSTEM

Classes must provide fundamentally different combat playstyles.

Do not differentiate classes only through minor statistical bonuses.

### Initial class direction

| Class          | Core identity                           |
| -------------- | --------------------------------------- |
| Assault        | Direct gun combat and self-buffs        |
| Engineer       | Turrets and defensive deployment        |
| Drone Operator | Mobile automated combat support         |
| Commander      | Friendly allies and military support    |
| Juggernaut     | Armor, durability, counterattacks       |
| Mutant         | Biological effects and mutation synergy |

Additional classes may be introduced after the core systems are validated.

Each class should support:

- A unique passive ability.
- A unique active ability.
- A compact class skill tree.
- Multiple viable build directions.
- Specialization through skill choices.
- A powerful late-run ability upgrade.

Ultimate abilities may be implemented as advanced forms of existing active abilities to reduce development complexity.

Avoid implementing independent resource systems for every class unless they provide meaningful gameplay value.

---

## 20. SHARED SUMMON & ALLY SYSTEM

Initially support three primary summon categories:

1. Turret — Stationary automated combat.
2. Drone — Mobile automated combat.
3. Human Ally — Friendly combat or support NPC.

Use a shared architecture for:

- Ownership.
- Target selection.
- Movement behavior.
- Attack behavior.
- Health.
- Lifetime.
- Buff inheritance.
- Item effect inheritance.
- Evolution.
- Despawn conditions.

Summons should inherit selected player statistics and item effects according to explicit configurable rules.

Do not automatically inherit every effect at full strength.

Apply limits to:

- Active summons.
- Projectiles.
- Summon-generated summons.
- Recursive triggers.
- Chain reactions.

Temporary allies obtained from events should use the same underlying friendly-entity systems where possible.

---

## 21. SKILL TREE & SPECIALIZATION

Each class should have a compact skill tree.

Initial target: approximately 10–15 meaningful nodes per class.

Players receive skill points through leveling up.

The player should not be able to unlock every node during a normal run.

Skill choices should create different build directions.

Examples:

- Assault: fire rate or critical attacks.
- Engineer: defensive turrets or explosive deployment.
- Drone Operator: multiple drones or heavy drones.
- Commander: infantry reinforcement or military support.
- Juggernaut: defensive tank or aggressive counterattacks.
- Mutant: poison or biological mutations.

Integrate specialization into the skill tree instead of creating a large independent subclass system.

Skill nodes should prioritize gameplay changes and meaningful interactions over excessive minor percentage bonuses.

---

## 22. SYNERGY SYSTEM

Use shared effect categories and synergy tags.

Initial categories may include:

- Electric.
- Fire.
- Toxic.
- Blood.
- Kinetic.
- Armor.
- Summon.
- Biological.
- Military.

Items, equipment, mutations, skills, and summons may share compatible tags.

Synergies should emerge from combining effects across different systems.

Examples:

- Electric weapon + Electric Drone.
- Blood mutation + healing-on-kill effect.
- Armor equipment + damage reflection.
- Explosive weapon + fire-related passive items.
- Turret + attack-speed stacking.

Do not require large numbers of handcrafted equipment sets.

Support lightweight set-like bonuses through shared tags and thresholds where appropriate.

Mixed builds should remain viable.

---

## 23. RISK & REWARD

Risk-and-reward decisions must be voluntary, understandable, and meaningful.

Possible mechanisms:

- Dangerous optional events.
- High-threat POIs.
- Elite hunting.
- Cursed items.
- Corrupted evolutions.
- Blood Contracts.
- Experimental equipment.
- Delayed extraction.
- Dangerous route selection.

Examples:

- Gain attack speed but consume health.
- Gain armor but lose movement speed.
- Gain a powerful item but strengthen the next Horde.
- Explore longer to obtain additional loot while local threat increases.

Clearly communicate benefits and penalties before the player commits.

Avoid unavoidable random punishments.

Do not make risky choices mandatory for normal progression.

---

## 24. WORLD THREAT & AI DIRECTOR

Implement a lightweight rule-based encounter director.

Do not use machine learning or unnecessarily complex AI architecture.

The director should manage:

- Local enemy population.
- Horde timing.
- Elite frequency.
- Dynamic event availability.
- Extraction pressure.
- Combat pacing.
- Temporary recovery periods.

Potential inputs:

- Time spent in the current zone.
- Total run duration.
- Current zone index.
- Player health.
- Active enemy count.
- Active events.
- Recent combat intensity.
- Extraction state.

### Threat principles

- Difficulty increases as the expedition progresses.
- Remaining in a zone too long increases local pressure.
- Later zones introduce stronger enemy compositions.
- Avoid relying exclusively on enemy health inflation.
- Introduce new combinations of existing enemies.
- Allow brief recovery periods between major encounters.
- Do not constantly negate strong builds through aggressive adaptive scaling.

A powerful build should feel powerful.

The director must respect explicit spawn budgets and event priorities.

---

## 25. CAMPAIGN COMPLETION & ENDLESS MODE

After defeating the final boss and resolving the final extraction encounter, provide two choices.

### EXTRACT

- Complete the standard expedition.
- Record a successful run.
- Grant appropriate meta progression.
- Display the run summary.
- Reset temporary progression before the next run.

### CONTINUE

- Preserve the current build.
- Enter Endless Expedition.
- Continue traveling through additional zones.
- Increase difficulty and encounter complexity.
- Continue item stacking.
- Continue equipment and skill progression where supported.
- Introduce additional boss and Horde modifiers.
- Record Endless milestones and personal records.

Endless should reuse the standard expedition systems rather than require a separate game architecture.

A completed standard expedition should remain recorded as a victory even if the player later dies during Endless.

Endless should feel like an extended journey, not merely an infinite stationary arena.

---

## 26. RUN SUMMARY & REPLAYABILITY

At the end of each run, provide a meaningful summary.

Potential information:

- Selected class.
- Survival duration.
- Zones completed.
- Zombies eliminated.
- Bosses defeated.
- Events completed.
- Allies rescued.
- Equipment acquired.
- Equipment evolved.
- Final item stacks.
- Final build.
- Damage statistics.
- Highest Endless milestone.
- Cause of death.
- Newly unlocked content.

The summary should encourage experimentation with different builds and classes.

Avoid excessive permanent power grinding.

---

## 27. INDIE DEVELOPMENT SCOPE

The following are initial content targets, not mandatory quantities for the first implementation.

| Content                  | Initial target                  |
| ------------------------ | ------------------------------- |
| Standard run duration    | 20–30 minutes                   |
| Zones per standard run   | Approximately 4                 |
| Classes                  | 6                               |
| Equipment slots          | Approximately 4                 |
| Passive items            | Approximately 30                |
| Skill nodes              | 10–15 per class                 |
| Enhancement levels       | 3                               |
| Equipment evolutions     | 12–15                           |
| Primary summon types     | 3                               |
| POI categories           | 6–8                             |
| Reusable event templates | 5                               |
| Initial dynamic events   | 6–8                             |
| Core modes               | Standard Expedition and Endless |

Reuse existing content when available.

Do not remove existing weapons, characters, enemies, or maps merely to match these target quantities.

### Explicitly out of scope for the initial implementation

- Fully seamless open world.
- Infinite procedural terrain generation.
- Complex chunk streaming.
- Multi-floor building simulation.
- Detailed hunger and thirst systems.
- Base construction.
- Farming.
- Complex faction simulation.
- Realistic aircraft simulation.
- Complex vehicle systems.
- Multiplayer.
- Large inventory management systems.
- Hundreds of randomized equipment affixes.
- Complex dynamic weather simulation.
- Independent AI architecture for every summon.
- Large permanent skill trees that require extensive grinding.

These features must not be introduced without separate approval.

---

## 28. TECHNICAL ARCHITECTURE PRINCIPLES

Prefer reusable, modular, data-driven systems.

Suggested conceptual modules:

- Run Manager.
- Zone Manager.
- Extraction Controller.
- Encounter Director.
- Horde Spawner.
- Event Manager.
- Event Templates.
- Reward Resolver.
- Item Effect System.
- Equipment System.
- Crafting and Evolution System.
- Class and Skill System.
- Summon Controller.
- Military Support System.
- Meta Progression.
- Run Statistics.

These names describe responsibilities, not mandatory class names or file structures.

Adapt the implementation to the existing project architecture.

### Technical requirements

- Maintain clear run-state ownership.
- Separate persistent progression from temporary run progression.
- Use configurable gameplay definitions.
- Support seeded randomness where practical.
- Ensure predictable cleanup during zone transitions.
- Prevent duplicated rewards.
- Prevent repeated extraction activation.
- Prevent event-state corruption.
- Enforce enemy and projectile budgets.
- Enforce summon limits.
- Prevent infinite recursive effects.
- Reuse existing navigation and collision systems.
- Preserve responsive combat during large encounters.
- Profile performance using the actual target platform.

Avoid unnecessary abstractions and overengineering.

---

## 29. IMPLEMENTATION ROADMAP

### Phase 0 — Existing Project Audit

Inspect the current game.

Identify:

- Existing gameplay loop.
- Map architecture.
- Combat systems.
- Enemy spawning.
- Boss behavior.
- Loot systems.
- Zombie body-part mechanics.
- Equipment.
- Shops.
- Existing characters.
- Destructible environments.
- Save and progression systems.
- Performance limitations.

Produce a compatibility report before major implementation.

### Phase 1 — Expedition Vertical Slice

Implement the smallest playable version of the new direction.

Suggested scope:

- One existing map adapted into a semi-open zone.
- Basic exploration.
- Existing combat and loot.
- Manual extraction.
- Forced extraction.
- Directional Horde spawning.
- One existing boss.
- Extraction completion.
- Basic zone transition.

The goal is to validate the new gameplay loop.

### Phase 2 — Dynamic Encounters

Add:

- Basic encounter director.
- Outpost defense event.
- Survivor rescue event.
- Supply drop event.
- Basic military support.
- Event consequences during extraction.

Reuse the Horde and friendly-entity systems.

### Phase 3 — Build Progression

Integrate:

- Item stacking.
- Smart Loot.
- Equipment enhancement.
- Equipment evolution.
- Class skill trees.
- Summon inheritance.
- Risk-and-reward effects.

Detailed mechanics require their own specifications.

### Phase 4 — Complete Expedition

Add:

- Approximately four zones per run.
- Route selection.
- Increasing threat.
- Multiple Horde configurations.
- Zone bosses.
- Final extraction.
- Standard run completion.

### Phase 5 — Replayability

Add:

- Endless continuation.
- Meta progression.
- Unlocks.
- Run summaries.
- Build history.
- Additional classes, items, events, and evolutions.

Expand content only after the core gameplay is validated.

---

## 30. ACCEPTANCE CRITERIA

The new gameplay direction is successful when:

1. A standard run generally lasts approximately 20–30 minutes.
2. Players can explore zones freely without excessive travel time.
3. Each zone ends with a recognizable Horde and boss confrontation.
4. Players can voluntarily initiate extraction.
5. Delaying extraction creates understandable risk.
6. Incoming Hordes have identifiable attack directions.
7. Players can reposition rather than remain trapped inside a capture circle.
8. Optional events create meaningful combat situations.
9. Completed events can influence later extraction encounters.
10. Different classes support noticeably different playstyles.
11. Item stacking produces meaningful power progression.
12. Equipment evolution changes gameplay behavior.
13. Players can develop multiple viable builds.
14. Loot management does not excessively interrupt combat.
15. Standard expeditions can transition into Endless.
16. Temporary combat power correctly resets after the run.
17. Existing functional content is reused wherever practical.
18. Large Horde encounters remain performant.
19. The project remains manageable for indie development.
20. Replaying the game creates different experiences without requiring massive amounts of new handcrafted content.

All numerical targets must be validated through playtesting.

---

## 31. REQUIRED RESPONSE BEFORE IMPLEMENTATION

Before writing or modifying code, provide:

1. Existing project architecture assessment.
2. List of reusable systems.
3. List of systems requiring modification.
4. List of genuinely new systems.
5. Technical dependencies.
6. Potential compatibility problems.
7. Performance risks.
8. Proposed implementation order.
9. Recommended first vertical slice.
10. Expected files or modules affected.
11. Assumptions requiring developer confirmation.

Do not begin a complete rewrite.

Do not implement unapproved expansion features.

Do not silently replace existing mechanics.

Wait for developer approval before proceeding with major architectural changes.

---

## FINAL DESIGN DIRECTIVE

RotGun — Flight 07 must become a compact, highly replayable Expedition Action Roguelite Shooter.

The player explores dangerous locations, develops a powerful build, participates in unpredictable military and survivor events, survives directional zombie assaults, defeats Alpha Bosses, and advances through a short but intense expedition.

The standard experience lasts approximately 20–30 minutes, with optional Endless continuation.

The game must prioritize:

**COMBAT + BUILD + EXPLORE**

Build depth must come from meaningful interactions between existing systems rather than uncontrolled feature expansion.

Keep the project ambitious in gameplay depth but disciplined in development scope.

**Explore. Loot. Build. Defend. Extract. Repeat.**

END OF MASTER PROMPT 01.
