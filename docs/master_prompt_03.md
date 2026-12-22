# MASTER PROMPT 06

# ROTGUN — FLIGHT 07

## Enemy Ecosystem, Tactical Zombie AI, Directional Hordes, Bosses, Dynamic Events & Extraction Encounters

---

## 1. ROLE AND PROJECT CONTEXT

Act as a senior enemy designer, combat designer, gameplay AI programmer, encounter designer, roguelite systems designer, and technical game architect.

Develop the complete enemy and encounter ecosystem of RotGun — Flight 07.

Follow and maintain compatibility with:

- MASTER PROMPT 01 — Core Gameplay & Expedition.
- MASTER PROMPT 02 — Combat Depth & Game Feel.
- MASTER PROMPT 03 — Loot, Items & Economy.
- MASTER PROMPT 04 — Equipment, Crafting & Evolution.
- MASTER PROMPT 05 — Classes, Skill Trees & Summons.

RotGun is a single-player, top-down/isometric Expedition Action RPG Roguelite Shooter featuring:

- Standard expeditions lasting approximately 20–30 minutes.
- Approximately four semi-open exploration zones per standard expedition.
- Full Roguelite progression.
- Directional zombie hordes.
- Boss encounters during zone extraction.
- Dynamic military and survivor events.
- Item stacking.
- Equipment enhancement and evolution.
- Biological mutation crafting.
- Diverse character classes.
- Turrets, drones, human allies, and biological minions.
- Destructible environments.
- Optional Endless continuation.

This specification describes the complete intended enemy and encounter ecosystem, including content designed for future expansion.

Do not reduce the intended content catalog merely to create a minimal prototype.

However, implement the architecture through reusable systems, configurable definitions, shared behaviors, and modular content registration.

Inspect the existing project before modifying functional systems.

Preserve existing enemies, bosses, animations, assets, and encounter mechanics wherever compatible.

---

## 2. CORE ENEMY DESIGN PHILOSOPHY

The enemy ecosystem must support Tactical Zombie Warfare.

Enemies should create different combat problems rather than merely possess different health and damage values.

The player should encounter:

- Large groups of ordinary infected.
- Fast pursuit enemies.
- Armored enemies.
- Enemies that destroy defensive positions.
- Ranged biological threats.
- Environmental hazards.
- Enemies that support other infected.
- Enemies that disrupt mechanical summons.
- Elite infected with randomized modifiers.
- Advanced biological mutations.
- Distinct bosses.
- Coordinated directional hordes.
- Dynamic battlefield events.

Zombie behavior should remain recognizable as infected creature behavior.

Do not make every zombie behave like an intelligent human soldier.

Coordination should emerge from simple biological instincts, specialized infected roles, environmental conditions, and Horde-level encounter logic.

The enemy ecosystem must support multiple player strategies:

1. Sustained gunfire.
2. Precision shooting.
3. Defensive fortification.
4. Close-range aggression.
5. Summoner warfare.
6. Military support.
7. Environmental destruction.
8. Elemental damage.
9. Biological mutation builds.
10. Tank and counterattack builds.
11. Mobility and evasion.
12. Crowd control.

No single enemy type should completely invalidate an entire class or build.

---

## 3. DESIGN REFERENCES

Study relevant design principles from:

- Left 4 Dead: AI Director and specialized infected.
- World War Z: large-scale directional Horde pressure.
- Killing Floor: distinct enemy combat roles.
- Risk of Rain 2: elite modifiers and Endless scaling.
- Deep Rock Galactic: mixed enemy compositions and swarm encounters.
- Days Gone: environmental Horde combat.
- Resident Evil: mutations, weak points, and boss transformations.
- They Are Billions: defensive pressure and infected attraction.
- Helldivers: battlefield support and armored enemy interactions.
- The Last Stand: Aftermath: exploration combined with infected threats.

Use these as design references rather than copying proprietary characters, assets, names, or exact encounter implementations.

---

## 4. SHARED ENEMY ARCHITECTURE

All enemies should use a shared configurable enemy framework.

Enemy definitions should support:

- Unique ID.
- Display name.
- Enemy family.
- Combat archetype.
- Faction.
- Threat cost.
- Spawn weight.
- Biome eligibility.
- Zone eligibility.
- Difficulty eligibility.
- Health.
- Armor.
- Shield.
- Movement speed.
- Acceleration.
- Attack damage.
- Attack range.
- Attack cooldown.
- Attack wind-up.
- Attack recovery.
- Detection radius.
- Hearing sensitivity.
- Targeting profile.
- Navigation profile.
- Stagger resistance.
- Knockback resistance.
- Damage resistance.
- Status resistance.
- Weak points.
- Destructible body components.
- Ability definitions.
- Passive effects.
- Death effects.
- Loot profile.
- Mutation drop profile.
- Elite modifier compatibility.
- Boss eligibility.
- Visual definitions.
- Audio definitions.
- Animation references.

Do not create an independent AI implementation for every enemy.

Enemy content should primarily consist of combinations of shared behavior modules, ability definitions, statistics, visual assets, and reward profiles.

---

## 5. ENEMY BEHAVIOR LIBRARY

Implement reusable behavior modules.

### Movement behaviors

- Direct pursuit.
- Slow pursuit.
- Fast pursuit.
- Burst sprint.
- Crawling.
- Flanking.
- Leaping.
- Charging.
- Retreating.
- Burrowing.
- Short-range repositioning.
- Obstacle traversal.
- Wall climbing where supported.
- Flying or hovering where supported.
- Position guarding.
- Group following.
- Territory roaming.

### Attack behaviors

- Basic melee.
- Heavy melee.
- Sweeping melee.
- Repeated melee.
- Charge attack.
- Leap attack.
- Grab attack.
- Ground slam.
- Ranged projectile.
- Biological spray.
- Beam attack.
- Area attack.
- Shockwave.
- Explosion.
- Delayed hazard.
- Summon attack.
- Defensive counterattack.

### Utility behaviors

- Heal allies.
- Shield allies.
- Buff allies.
- Call reinforcements.
- Create nests.
- Destroy obstacles.
- Disrupt mechanical entities.
- Apply status effects.
- Protect a priority target.
- Absorb nearby infected.
- Regenerate body components.
- Change combat phase.
- Spawn temporary hazards.

### Defensive behaviors

- Frontal armor.
- Directional shield.
- Temporary barrier.
- Retreat during recovery.
- Burrow during repositioning.
- Defensive stance.
- Armor regeneration.
- Temporary resistance.
- Weak-point protection.

Each behavior must define valid conditions, cooldowns, interruption rules, targeting requirements, and performance costs.

---

## 6. ENEMY AI STATE MACHINE

Support a shared state machine or equivalent behavior architecture.

Principal states:

1. Dormant.
2. Idle.
3. Roaming.
4. Investigating.
5. Alerted.
6. Acquiring Target.
7. Pursuing.
8. Repositioning.
9. Attacking.
10. Recovering.
11. Supporting.
12. Defending.
13. Breaching.
14. Staggered.
15. Retreating.
16. Transforming.
17. Dying.
18. Dead.

Not every enemy requires every state.

Ordinary infected should use simplified behavior.

Special infected and bosses may use more advanced state combinations.

Avoid expensive decision-making on every frame for every enemy.

---

## 7. COMPLETE ENEMY CATALOG

The following catalog defines 80 intended enemy archetypes and variants.

Preserve existing RotGun enemies and map them to appropriate definitions.

Visual variants may share identical behavior when appropriate.

Functional variants must have meaningful combat identities.

### 7.1 Common Infected — 10 Types

| Enemy             | Combat identity                         |
| ----------------- | --------------------------------------- |
| Walker            | Standard pursuing infected              |
| Shambler          | Slow infected with greater durability   |
| Crawler           | Low-profile crawling infected           |
| Infected Civilian | Common infected with varied appearances |
| Infected Worker   | Increased impact resistance             |
| Infected Soldier  | Light military protection               |
| Infected Police   | Protective equipment                    |
| Infected Prisoner | Aggressive close-range infected         |
| Dormant Infected  | Initially inactive until disturbed      |
| Starved Infected  | Fragile but aggressive infected         |

Common infected should provide the majority of Horde population.

They should remain satisfying to eliminate even during advanced builds.

### 7.2 Hunter Infected — 10 Types

| Enemy        | Combat identity                                         |
| ------------ | ------------------------------------------------------- |
| Runner       | Fast pursuit                                            |
| Sprinter     | Temporary movement acceleration                         |
| Leaper       | Telegraphed jumping attack                              |
| Stalker      | Flanking and indirect approach                          |
| Pouncer      | Rapid lunging attack                                    |
| Burrower     | Repositions underground                                 |
| Wall Crawler | Traverses compatible obstacles                          |
| Night Hunter | More aggressive under specific environmental conditions |
| Ripper       | Repeated close-range attacks                            |
| Apex Hunter  | Advanced pursuit and attack combinations                |

Hunter enemies should pressure stationary players without automatically disabling defensive builds.

### 7.3 Heavy Infected — 10 Types

| Enemy           | Combat identity                                   |
| --------------- | ------------------------------------------------- |
| Brute           | High health and heavy melee                       |
| Riot Zombie     | Frontal shield protection                         |
| Juggernaut      | Heavy armor and impact resistance                 |
| Crusher         | Destroys barricades and weak structures           |
| Charger         | Telegraphed charge attack                         |
| Armored Soldier | Destructible protective armor                     |
| Bone Guard      | Biological armor                                  |
| Hammer Mutant   | Powerful ground impacts                           |
| Siege Infected  | Prioritizes defensive structures when appropriate |
| Titan Spawn     | Large advanced heavy infected                     |

Heavy infected should create pressure against defensive positions and low-penetration weapons.

They must retain accessible counterplay.

### 7.4 Ranged and Disruptor Infected — 10 Types

| Enemy           | Combat identity                     |
| --------------- | ----------------------------------- |
| Spitter         | Acid projectile attacks             |
| Webber          | Slowing biological projectiles      |
| Needle Infected | Biological projectile bursts        |
| Acid Lobber     | Arcing corrosive projectiles        |
| Electrician     | Electrical attacks                  |
| Disruptor       | Temporary mechanical interference   |
| Screech Hunter  | Directional staggering sound attack |
| Frost Spitter   | Cold and slowing projectiles        |
| Flame Spitter   | Biological incendiary attacks       |
| Bone Shooter    | Piercing bone projectiles           |

Ranged infected should force movement and target prioritization.

All dangerous ranged attacks require readable warning indicators.

### 7.5 Hazard Infected — 10 Types

| Enemy             | Combat identity                     |
| ----------------- | ----------------------------------- |
| Bloater           | Explodes on death or proximity      |
| Plague Carrier    | Creates toxic areas                 |
| Fire Carrier      | Spreads burning hazards             |
| Acid Carrier      | Leaves corrosive material           |
| Volatile Infected | Unstable explosive mutation         |
| Spore Carrier     | Releases biological spores          |
| Shock Carrier     | Periodic electrical discharge       |
| Frost Carrier     | Creates slowing areas               |
| Parasite Host     | Releases limited parasites          |
| Gasbag            | Expanding temporary hazardous cloud |

Hazard enemies should interact with the environment and nearby infected.

Hazards must have controlled durations, areas, and chain-reaction limits.

### 7.6 Support and Commander Infected — 10 Types

| Enemy              | Combat identity                         |
| ------------------ | --------------------------------------- |
| Screamer           | Attracts nearby infected                |
| Commander Infected | Strengthens nearby infected             |
| Shield Carrier     | Protects nearby infected                |
| Regenerator        | Restores infected health                |
| Brood Mother       | Produces limited additional infected    |
| Beacon Infected    | Attracts Horde groups                   |
| War Howler         | Temporarily accelerates nearby infected |
| Bone Weaver        | Provides biological armor               |
| Parasite Shepherd  | Coordinates biological minions          |
| Hive Node          | Stationary infected support organism    |

Support effects must not stack without practical limits.

Reinforcement abilities must consume encounter spawn budgets.

### 7.7 Specialized Mutants — 10 Types

| Enemy          | Combat identity                            |
| -------------- | ------------------------------------------ |
| Chimera        | Combines multiple biological behaviors     |
| Mimic          | Appears inactive before attacking          |
| Berserk Mutant | Becomes aggressive after losing health     |
| Flesh Shifter  | Changes attack profile                     |
| Bone Golem     | Heavy biological protection                |
| Leech Mutant   | Recovers health through successful attacks |
| Gravity Mutant | Creates localized pulling effects          |
| Phase Mutant   | Performs telegraphed short repositioning   |
| Splitter       | Produces limited smaller infected on death |
| Devourer Spawn | Absorbs eligible nearby infected           |

Specialized mutants should appear more frequently in advanced zones and Endless.

### 7.8 Experimental and Apex Infected — 10 Types

| Enemy                   | Combat identity                           |
| ----------------------- | ----------------------------------------- |
| Tesla Mutant            | Advanced electrical attacks               |
| Cryogenic Mutant        | Advanced cold effects                     |
| Inferno Mutant          | Advanced fire attacks                     |
| Corrosion Mutant        | Advanced acid effects                     |
| Blood Mutant            | Bleeding and recovery interactions        |
| Symbiote                | Multiple biological support effects       |
| Bio-Mechanical Infected | Integrated mechanical components          |
| Apex Guardian           | Protects advanced infected                |
| Apex Reaper             | High-threat pursuit and execution attacks |
| Proto-Alpha             | Advanced elite with boss-like abilities   |

Experimental infected should expand the biological horror identity of RotGun.

They should not replace the majority of ordinary zombies.

---

## 8. ENEMY FACTIONS AND BIOLOGICAL FAMILIES

Support lightweight faction and family tags.

Suggested families:

- Common Infected.
- Military Infected.
- Industrial Infected.
- Toxic Infected.
- Electrical Infected.
- Flame Infected.
- Cryogenic Infected.
- Bone Mutants.
- Parasite Colony.
- Hive Organisms.
- Experimental Infected.
- Apex Mutants.

Families influence:

- Spawn composition.
- Biome compatibility.
- Mutation rewards.
- Visual appearance.
- Resistance profiles.
- Elite compatibility.
- Boss association.
- Environmental interactions.

Faction tags may support special encounters involving competing infected groups.

Do not implement a complex persistent faction simulation.

Rival infected behavior should primarily exist in explicitly configured encounters.

---

## 9. ENEMY TARGETING SYSTEM

Enemies should select valid targets using configurable priorities.

Potential targets:

- Player.
- Turret.
- Drone.
- Human ally.
- Biological minion.
- Decoy.
- Defensive barricade.
- Event objective.
- Convoy.
- Military support entity.

Target scoring may consider:

- Distance.
- Visibility.
- Accessibility.
- Threat.
- Recent damage.
- Target type.
- Enemy specialization.
- Current encounter objective.

Ordinary infected should generally pursue accessible nearby living targets.

Special enemies may have additional target preferences.

Avoid constant target switching.

Use target persistence, cooldowns, and hysteresis where appropriate.

Flying drones should only be attackable by enemies with compatible attack profiles.

---

## 10. ENVIRONMENTAL AI

Enemies must interact with relevant environmental features.

Support:

- Door detection.
- Obstacle avoidance.
- Barricade attacks.
- Weak-wall destruction.
- Alternative route selection.
- Chokepoint traversal.
- Navigation updates after destruction.
- Environmental hazard awareness.
- Water traversal where appropriate.
- Building entry.
- Local crowd separation.

Ordinary infected may ignore dangerous hazards.

Advanced infected may avoid selected hazards or choose alternative routes.

Do not make all infected perfectly avoid player-generated damage zones.

Environmental builds must remain effective.

Use existing navigation and destruction systems where practical.

---

## 11. NOISE AND DETECTION

Support a lightweight local noise system.

Potential noise sources:

- Gunfire.
- Explosions.
- Destroyed structures.
- Screamer calls.
- Machinery.
- Extraction signals.
- Military support.
- Dynamic events.

Noise events should define:

- Position.
- Detection radius.
- Intensity.
- Duration.
- Source.
- Eligible responding enemies.

Noise may attract dormant or roaming infected.

Noise should not continuously generate unlimited additional enemies.

Avoid turning RotGun into a mandatory stealth game.

Aggressive builds must remain viable.

---

## 12. ENEMY ARMOR AND WEAK POINTS

Support configurable enemy body regions.

Potential weak points:

- Head.
- Arms.
- Legs.
- Back.
- Exposed torso.
- Armor plate.
- Biological organ.
- Fuel container.
- Electrical organ.
- Mutation core.
- Parasite chamber.
- Shield generator.

Weak-point destruction may cause:

- Additional damage.
- Reduced movement.
- Reduced attack effectiveness.
- Disabled ability.
- Lost armor.
- Temporary stagger.
- Environmental reaction.
- Changed mutation reward.
- Boss phase transition.

Common infected may use simplified hit regions.

Special infected and bosses may use explicit component health.

Do not require detailed anatomical simulation for every enemy.

---

## 13. MUTATION HARVESTING

Enemy families should provide identifiable mutation opportunities.

| Enemy family          | Potential mutation rewards            |
| --------------------- | ------------------------------------- |
| Common Infected       | Spare Arm, Tendon                     |
| Hunter Infected       | Hunter Eye, Tendon, Fang              |
| Heavy Infected        | Marrow, Spine, Chitin Plate           |
| Screamer Family       | Screamer, Lung                        |
| Toxic Infected        | Bile Sac, Parasite Core               |
| Electrical Infected   | Nerve                                 |
| Flame Infected        | Flame Gland, Volatile Organ           |
| Cryogenic Infected    | Frost Organ                           |
| Regenerating Infected | Second Heart, Regeneration Tissue     |
| Berserk Infected      | Adrenal Gland                         |
| Hive Organisms        | Parasite Core, Alpha Brain            |
| Apex Mutants          | High-tier compatible mutation rewards |

Selected enemies may support organ preservation.

Players may choose between:

- Destroying an organ to disable a dangerous ability.
- Preserving the organ to improve mutation harvesting opportunities.

This mechanic must remain optional.

Ordinary progression should not require precision harvesting.

Provide readable visual feedback and mutation reward information.

---

## 14. ELITE MODIFIER SYSTEM

Elite modifiers add reusable behavior and effects to compatible enemies.

Elite definitions should support:

- Modifier ID.
- Name prefix or suffix.
- Visual effect.
- Statistical changes.
- Ability changes.
- Passive effect.
- Threat cost increase.
- Reward multiplier.
- Compatibility rules.
- Exclusion rules.
- Maximum stack count.
- Difficulty eligibility.
- Boss compatibility.

Do not implement each Elite combination as an independent enemy.

---

## 15. COMPLETE ELITE MODIFIER CATALOG

### Elemental modifiers

| Modifier    | Effect                                 |
| ----------- | -------------------------------------- |
| Burning     | Creates burning effects                |
| Electrified | Periodic electrical discharge          |
| Toxic       | Creates toxic hazards                  |
| Frozen      | Applies cold and slowing effects       |
| Corrosive   | Applies armor corrosion                |
| Volatile    | Creates controlled elemental reactions |
| Bloodbound  | Applies bleeding interactions          |
| Sporebound  | Releases biological spores             |

### Defensive modifiers

| Modifier     | Effect                                         |
| ------------ | ---------------------------------------------- |
| Armored      | Additional armor                               |
| Shielded     | Temporary protective barrier                   |
| Regenerating | Controlled health regeneration                 |
| Reflective   | Limited damage reflection                      |
| Fortified    | Increased stagger and impact resistance        |
| Adaptive     | Temporary resistance to repeated damage types  |
| Bonebound    | Additional biological armor                    |
| Resilient    | Improved resistance to selected status effects |

### Offensive modifiers

| Modifier   | Effect                                     |
| ---------- | ------------------------------------------ |
| Frenzied   | Faster attack behavior                     |
| Berserk    | Increased aggression at low health         |
| Vampiric   | Recovers health through successful attacks |
| Explosive  | Controlled death explosion                 |
| Crushing   | Increased impact and stagger               |
| Relentless | Reduced attack recovery                    |
| Predatory  | Increased pursuit pressure                 |
| Rupturing  | Creates secondary attack effects           |

### Utility and advanced modifiers

| Modifier   | Effect                               |
| ---------- | ------------------------------------ |
| Splitting  | Produces limited smaller infected    |
| Gravity    | Creates localized pulling effects    |
| Commander  | Strengthens nearby infected          |
| Summoner   | Creates limited reinforcements       |
| Disruptive | Temporary mechanical interference    |
| Phantom    | Telegraphed repositioning            |
| Parasitic  | Applies biological infection effects |
| Apex       | Enhances selected core abilities     |

Total intended Elite modifiers: 32.

---

## 16. ELITE COMBINATION RULES

Standard expeditions should primarily use one modifier per Elite.

Advanced zones may introduce selected two-modifier combinations.

Endless may introduce:

- Two compatible modifiers.
- Three compatible modifiers.
- Apex variants.
- Boss-compatible modifiers.

Examples:

- Burning Charger.
- Armored Runner.
- Electrified Brute.
- Toxic Screamer.
- Shielded Regenerator.
- Frenzied Bone Guard.
- Corrosive Siege Infected.
- Apex Predatory Hunter.
- Armored Electrified Juggernaut.
- Volatile Splitting Bloater.

Prevent combinations that create:

- Permanent invulnerability.
- Infinite regeneration.
- Unlimited enemy generation.
- Unavoidable damage.
- Unreadable hazard stacking.
- Permanent ability disruption.
- Excessive damage reflection.
- Uncontrolled chain reactions.

Reflective enemies must use capped reflection and readable feedback.

Adaptive enemies must not become completely immune to a player's principal damage type.

---

## 17. THREAT BUDGET SYSTEM

Each enemy should have a configurable threat cost.

Example relative costs:

- Common infected: 1.
- Hunter: 2–3.
- Ranged infected: 3–4.
- Heavy infected: 4–6.
- Support infected: 4–7.
- Advanced mutant: 6–10.
- Elite infected: base cost plus modifier cost.
- Boss: dedicated encounter budget.

These values are initial examples.

The Director should construct encounters within an available threat budget.

Budget inputs may include:

- Zone index.
- Elapsed run time.
- Selected difficulty.
- Encounter type.
- Horde phase.
- Endless tier.
- Existing active enemies.
- Performance limits.

Threat budgets must distinguish encounter difficulty from raw entity count.

---

## 18. AI DIRECTOR

Implement a lightweight encounter Director.

The Director is responsible for combat pacing, not intelligent control of every zombie.

It should manage:

- Ambient enemy population.
- Roaming groups.
- Encounter activation.
- Horde composition.
- Special infected frequency.
- Elite frequency.
- Dynamic events.
- Reinforcement timing.
- Extraction pressure.
- Recovery opportunities.
- Spawn budgets.
- Performance limits.

The Director may observe:

- Current zone.
- Elapsed time.
- Player health.
- Recent damage taken.
- Recent combat intensity.
- Active enemy count.
- Current event.
- Current extraction phase.
- Available navigation routes.

Do not directly scale enemy health according to current player DPS.

Do not automatically counter the player's chosen build.

A powerful build should remain powerful.

---

## 19. DIRECTOR PACING STATES

### Relax

- Lower enemy pressure.
- Exploration.
- Loot collection.
- Equipment management.
- Preparation.

### Build Up

- Increasing infected presence.
- Warning indicators.
- Special infected introductions.
- Rising encounter pressure.

### Peak

- Horde attacks.
- Elite encounters.
- Major events.
- Boss encounters.

### Recovery

- Reduced reinforcement pressure.
- Reward collection.
- Crafting opportunities.
- Transition preparation.

Director transitions should use configurable conditions.

Avoid uninterrupted maximum-intensity combat throughout the entire run.

Recovery should not remove the consequences of poor decisions.

---

## 20. DIRECTIONAL HORDE SYSTEM

Directional Hordes are a principal identity of RotGun.

Hordes should approach through identifiable directions, entry routes, roads, openings, and environmental access points.

Support:

- Main attack direction.
- Secondary attack direction.
- Flanking groups.
- Reinforcement groups.
- Heavy breach groups.
- Ranged support groups.
- Boss entry route.
- Dynamic route changes.

Horde directions should use valid map geometry and navigation.

Avoid spawning large groups directly on top of the player.

Provide warnings through:

- Radio communication.
- Directional HUD indicators.
- Audio.
- Distant visual activity.
- Environmental movement.
- Minimap information where appropriate.

Warnings should give players meaningful preparation opportunities.

---

## 21. HORDE COMPOSITION SYSTEM

A Horde definition should support:

- Horde ID.
- Display name.
- Threat budget.
- Common enemy ratio.
- Hunter ratio.
- Heavy enemy ratio.
- Ranged enemy ratio.
- Support enemy ratio.
- Elite eligibility.
- Reinforcement schedule.
- Direction count.
- Entry route requirements.
- Spawn group size.
- Spawn interval.
- Maximum active population.
- Boss compatibility.
- Environmental requirements.
- Reward profile.

The Horde should function as a coordinated encounter without requiring individual zombies to use complex squad AI.

Use group-level movement goals and local enemy behavior.

---

## 22. COMPLETE HORDE CATALOG

| Horde           | Encounter identity                       |
| --------------- | ---------------------------------------- |
| Standard Horde  | Large common infected population         |
| Rush Horde      | Fast pursuit enemies                     |
| Siege Horde     | Structure-breaking infected              |
| Armored Horde   | Heavy protective enemies                 |
| Toxic Horde     | Poison and acid hazards                  |
| Flanking Horde  | Multiple approach directions             |
| Screamer Horde  | Reinforcement-support enemies            |
| Mutant Horde    | Advanced biological infected             |
| Elite Horde     | Increased Elite presence                 |
| Mixed Horde     | Balanced role composition                |
| Mega Horde      | Large-scale high-pressure encounter      |
| Burning Horde   | Fire hazards and volatile infected       |
| Electric Horde  | Electrical attacks and interference      |
| Frozen Horde    | Cold and movement disruption             |
| Parasite Horde  | Biological propagation                   |
| Bone Legion     | Bone armor and heavy impact              |
| Burrowing Horde | Telegraphed underground arrivals         |
| Commander Horde | Support-heavy infected composition       |
| Apex Horde      | Advanced mutant composition              |
| Endless Horde   | Configurable high-tier mixed composition |

Total intended Horde types: 20.

Horde types should be selected according to zone, biome, difficulty, and encounter context.

---

## 23. HORDE ATTACK PATTERNS

Support reusable attack patterns:

- Single-direction assault.
- Two-direction assault.
- Three-direction assault.
- Alternating attack directions.
- Main assault with delayed flank.
- Heavy breach followed by common infected.
- Ranged pressure followed by melee assault.
- Continuous reinforcement stream.
- Pulsed reinforcement groups.
- Encirclement with visible escape opportunities.
- Moving pursuit.
- Boss-led assault.
- Defensive objective assault.
- Retreating player pursuit.

Do not force every encounter to surround the player from all directions.

Players should have opportunities to reposition, defend, or break through.

---

## 24. HORDE GROUP BEHAVIOR

Support lightweight group behaviors:

- Follow shared entry route.
- Advance toward objective.
- Spread around obstacles.
- Compress through chokepoints.
- Follow breach openings.
- Prioritize accessible targets.
- Follow support infected.
- Maintain approximate group cohesion.
- Reassign destination after objective destruction.

Avoid expensive real-time formation planning for every infected.

Ordinary zombies should not maintain perfect military formations.

---

## 25. EXTRACTION ENCOUNTER SYSTEM

Every standard expedition zone should end with an Extraction Encounter.

Extraction is the primary climax of each zone.

The encounter combines:

- Player preparation.
- Directional Horde attack.
- Boss arrival.
- Contextual objective.
- Final extraction.

### Phase 1 — Extraction Requested

The player activates the extraction objective.

The system validates encounter eligibility and selects an appropriate encounter configuration.

### Phase 2 — Preparation

Provide a short preparation window.

Initial tuning target: approximately 10–20 seconds.

Allow the player to:

- Reload.
- Position turrets.
- Command allies.
- Activate available support.
- Select defensive positions.
- Inspect incoming Horde directions.

### Phase 3 — Horde Assault

Directional infected groups begin attacking.

### Phase 4 — Alpha Arrival

A zone boss enters while the Horde encounter remains active.

Do not always require the Horde to be completely defeated before the boss appears.

### Phase 5 — Final Push

The player defeats the boss and satisfies the configured extraction objective.

### Phase 6 — Extraction Complete

- Stop or resolve remaining encounter reinforcements.
- Award boss rewards.
- Present appropriate recovery opportunities.
- Preserve the current run build.
- Transition to the next zone.

Do not require unnecessary cleanup of every remaining ordinary zombie after the extraction objective has been completed.

---

## 26. COMPLETE EXTRACTION VARIANT CATALOG

| Variant              | Primary objective                                   |
| -------------------- | --------------------------------------------------- |
| Standard Evacuation  | Defeat boss and reach extraction                    |
| Military Defense     | Defend military position                            |
| Moving Convoy        | Escort moving extraction vehicle                    |
| Emergency Rescue     | Rescue NPC and defeat boss                          |
| Air Evacuation       | Secure landing area                                 |
| Breakthrough         | Defeat boss and break through infected lines        |
| Power Failure        | Restore extraction machinery                        |
| Last Stand           | Survive a high-pressure defensive encounter         |
| Bridge Crossing      | Secure and cross a contested route                  |
| Armored Evacuation   | Protect an armored extraction vehicle               |
| Emergency Relocation | Move between compromised extraction positions       |
| Quarantine Breach    | Open containment route and defeat infected guardian |

Total intended extraction variants: 12.

All variants must include an appropriate boss encounter.

Avoid requiring completely separate mission frameworks.

Use shared objectives, encounter phases, NPC behaviors, and event components.

---

## 27. STANDARD RUN PACING

A standard expedition should target approximately 20–30 minutes.

Initial pacing model:

- Zone 1: 4–6 minutes.
- Zone 2: 5–7 minutes.
- Zone 3: 5–7 minutes.
- Zone 4: 6–8 minutes.

Within each zone, allocate time between:

- Exploration.
- Combat.
- Loot collection.
- Optional events.
- Crafting and preparation.
- Extraction Horde.
- Boss encounter.
- Transition.

Initial extraction duration target: approximately 60–120 seconds, with additional time for selected final encounters.

These are tuning targets rather than mandatory timers.

Do not turn every optional event into a lengthy separate mission.

Avoid requiring players to complete all available events before extraction.

The player should be able to choose between additional exploration and earlier extraction, subject to the established zone progression requirements.

---

## 28. BOSS DESIGN PHILOSOPHY

Bosses must create distinct combat problems.

Each boss should have:

- Recognizable identity.
- Unique visual silhouette.
- Readable attack telegraphs.
- Distinct combat behavior.
- Meaningful weak points where appropriate.
- Counterplay.
- Compatible Horde compositions.
- Environmental interactions where appropriate.
- Reward identity.
- Configurable phase structure.

Boss difficulty should come from mechanics, positioning, timing, and encounter composition.

Avoid relying exclusively on extremely large health pools.

Not every boss requires multiple complex phases.

Early bosses may use simpler patterns.

Final and Apex bosses may use more advanced mechanics.

---

## 29. SHARED BOSS ARCHITECTURE

Boss definitions should support:

- Boss ID.
- Name.
- Boss family.
- Encounter tier.
- Base statistics.
- Armor components.
- Weak-point components.
- Ability pool.
- Phase definitions.
- Phase transition conditions.
- Summon profiles.
- Environmental interaction profiles.
- Horde compatibility.
- Arena requirements.
- Entry sequence.
- Death sequence.
- Reward pool.
- Mutation reward pool.
- Elite modifier compatibility.
- Endless scaling profile.

Boss abilities must reuse shared enemy ability components where practical.

Do not create an entirely independent combat engine for every boss.

---

## 30. BOSS ABILITY LIBRARY

Support reusable boss abilities:

### Physical abilities

- Heavy Slam.
- Ground Shockwave.
- Charge.
- Multi-Charge.
- Leap.
- Sweeping Attack.
- Grab.
- Stomp.
- Object Throw.
- Structure Break.
- Repeated Strike.
- Directional Impact.

### Ranged abilities

- Projectile Fan.
- Projectile Burst.
- Targeted Projectile.
- Arcing Projectile.
- Biological Beam.
- Electrical Beam.
- Area Bombardment.
- Delayed Projectile Rain.

### Biological abilities

- Spawn Infected.
- Create Nest.
- Parasite Release.
- Organ Regeneration.
- Armor Growth.
- Biological Transformation.
- Consume Infected.
- Toxic Cloud.
- Infection Spread.
- Blood Recovery.

### Environmental abilities

- Ignite Area.
- Electrify Surface.
- Corrode Structure.
- Freeze Area.
- Destroy Cover.
- Create Temporary Obstacle.
- Collapse Weak Structure.
- Create Hazard Trail.

### Defensive and utility abilities

- Frontal Guard.
- Temporary Barrier.
- Weak-Point Protection.
- Roar.
- Call Horde.
- Support Aura.
- Mechanical Disruption.
- Burrow.
- Reposition.
- Phase Transition.

All abilities must define telegraph, active duration, recovery, cooldown, target selection, damage profile, and interruption behavior.

---

## 31. COMPLETE BOSS CATALOG

The intended catalog contains 40 bosses.

Preserve and integrate all existing RotGun bosses.

Boss names and visual designs may be adapted to existing project assets.

### 31.1 Physical and Siege Bosses — 8

| Boss                 | Signature mechanic                             |
| -------------------- | ---------------------------------------------- |
| The Behemoth         | Destroys structures and opens Horde routes     |
| The Warden           | Directional armor and destructible shield      |
| The Butcher          | Repeated sweeping melee and bleeding           |
| The Colossus         | Large body with multiple weak points           |
| Bone Titan           | Regenerating biological armor                  |
| The Crusher King     | Prioritizes structures and defensive positions |
| The Juggernaut Alpha | Heavy charges and impact resistance            |
| The Executioner      | Powerful telegraphed close-range attacks       |

### 31.2 Elemental Bosses — 8

| Boss              | Signature mechanic                         |
| ----------------- | ------------------------------------------ |
| Fuel King         | Ignition and fuel-related reactions        |
| Storm Tyrant      | Electrical fields and temporary disruption |
| Plague Lord       | Toxic area control                         |
| Frost Monarch     | Cold zones and temporary freezing          |
| Corrosion Emperor | Acid hazards and armor corrosion           |
| Inferno Beast     | Persistent fire zones                      |
| Thunder Colossus  | Large electrical shockwaves                |
| Volatile Alpha    | Controlled explosive chain reactions       |

### 31.3 Biological and Hive Bosses — 8

| Boss            | Signature mechanic                         |
| --------------- | ------------------------------------------ |
| Hive Mother     | Creates infected nests                     |
| Parasite Queen  | Releases biological parasites              |
| The Devourer    | Consumes infected for limited recovery     |
| Flesh Architect | Creates biological obstacles and organisms |
| Blood Matriarch | Bleeding and recovery interactions         |
| Spore Titan     | Expanding spore hazards                    |
| Symbiote Prime  | Multiple connected biological components   |
| The Brood King  | Coordinates limited infected offspring     |

### 31.4 Hunter and Mobility Bosses — 6

| Boss          | Signature mechanic                        |
| ------------- | ----------------------------------------- |
| Apex Predator | Rapid pursuit and leap attacks            |
| The Burrower  | Telegraphed underground repositioning     |
| The Ripper    | Aggressive repeated attack patterns       |
| Night Stalker | Ambush and temporary concealment          |
| Phantom Alpha | Short telegraphed repositioning           |
| The Pursuer   | Sustained pursuit and charge combinations |

### 31.5 Commander and Battlefield Bosses — 6

| Boss               | Signature mechanic                             |
| ------------------ | ---------------------------------------------- |
| The Screamer King  | Calls and strengthens Horde groups             |
| The Hive Commander | Coordinates infected support units             |
| The Warbringer     | Heavy battlefield pressure and shockwaves      |
| The Siege Master   | Directs infected toward defensive objectives   |
| The Guardian Alpha | Protects nearby infected                       |
| The Signal Eater   | Temporarily interferes with extraction systems |

### 31.6 Apex and Final Bosses — 4

| Boss          | Signature mechanic                                            |
| ------------- | ------------------------------------------------------------- |
| Chimera Alpha | Changes biological ability sets between phases                |
| Patient Zero  | Multiple advanced mutation phases                             |
| The Origin    | Controls interconnected infected organisms                    |
| Apex Omega    | Advanced modular boss with compatible mutation configurations |

Total intended bosses: 40.

These bosses should form an expandable catalog rather than a fixed final roster.

---

## 32. DETAILED SIGNATURE BOSS ENCOUNTERS

### The Behemoth

Phase 1:

- Heavy melee.
- Ground slam.
- Telegraphed charge.

Phase 2:

- Increased structure destruction.
- Additional charge patterns.
- Opens new Horde entry routes.

Counterplay:

- Reposition.
- Exploit recovery periods.
- Use environmental hazards.
- Target exposed weak points.

### The Warden

Phase 1:

- Frontal protection.
- Shield bash.
- Slow advance.

Phase 2:

- Armor components become vulnerable.
- Increased aggression after armor destruction.

Counterplay:

- Flanking.
- Armor penetration.
- Acid.
- Impact damage.
- Attacking exposed components.

### Hive Mother

Phase 1:

- Creates limited infected offspring.
- Establishes biological nests.

Phase 2:

- Additional nest interactions.
- Defensive biological attacks.

Counterplay:

- Destroy nests.
- Use area damage.
- Interrupt selected summoning actions.
- Attack exposed biological components.

### Storm Tyrant

Phase 1:

- Electrical projectiles.
- Local electrical zones.

Phase 2:

- Larger electrical discharges.
- Temporary mechanical disruption.
- Environmental conduction interactions.

Counterplay:

- Reposition.
- Avoid conductive hazards.
- Destroy exposed electrical organs.
- Use recovery windows.

Mechanical disruption must remain temporary.

### Fuel King

Phase 1:

- Fire attacks.
- Fuel-related hazards.

Phase 2:

- Increased ignition patterns.
- Destructible fuel-related components.

Counterplay:

- Target exposed components.
- Exploit environmental reactions.
- Maintain safe positioning.

### Apex Predator

Phase 1:

- Leap attacks.
- Fast pursuit.
- Repeated melee.

Phase 2:

- Additional movement patterns.
- More aggressive pursuit.

Counterplay:

- Dash timing.
- Stagger.
- Slowing effects.
- Attacks during recovery.

### The Screamer King

Phase 1:

- Calls limited reinforcement groups.
- Strengthens nearby infected.

Phase 2:

- Increased directional Horde pressure.
- Exposed vocal mutation component.

Counterplay:

- Destroy or damage the vocal organ.
- Eliminate support infected.
- Manage crowd pressure.

### Patient Zero

Phase 1 — Physical Mutation:

- Heavy melee.
- Charge.
- Shockwave.

Phase 2 — Biological Mutation:

- Parasite release.
- Biological hazards.
- Limited infected summons.

Phase 3 — Apex Mutation:

- Selected compatible abilities from earlier phases.
- Advanced weak-point exposure.
- Final Horde pressure.

The encounter must remain readable.

Do not activate every available boss ability simultaneously.

---

## 33. BOSS PHASE SYSTEM

Support configurable phase transitions based on:

- Health threshold.
- Armor destruction.
- Organ destruction.
- Elapsed encounter time.
- Objective state.
- Summon destruction.
- Environmental state.
- Explicit ability completion.

Phase transitions may change:

- Ability pool.
- Attack frequency.
- Movement behavior.
- Armor state.
- Weak-point exposure.
- Visual appearance.
- Horde composition.
- Environmental hazards.

Avoid excessive forced invulnerability phases.

If a phase transition requires temporary invulnerability, communicate it clearly and keep the duration short.

Powerful player builds should be allowed to defeat bosses efficiently.

---

## 34. BOSS ATTACK SCHEDULER

Boss abilities should use configurable scheduling.

Support:

- Ability priority.
- Weighted selection.
- Cooldowns.
- Range requirements.
- Line-of-sight requirements.
- Phase requirements.
- Recovery windows.
- Shared cooldown groups.
- Ability exclusions.
- Maximum simultaneous hazards.

Avoid:

- Repeating the same attack indefinitely.
- Combining unavoidable attack patterns.
- Permanent crowd control.
- Continuous invulnerability.
- Excessive simultaneous screen effects.

Boss behavior should be varied but understandable.

---

## 35. BOSS AND HORDE COORDINATION

Boss encounters may use supporting infected.

Examples:

- The Warden with Armored Horde.
- Hive Mother with Parasite Horde.
- Storm Tyrant with Electric Horde.
- Fuel King with Burning Horde.
- The Behemoth with Siege Horde.
- Apex Predator with Rush Horde.
- The Screamer King with Commander Horde.
- Plague Lord with Toxic Horde.

Use compatibility tables rather than unrestricted random selection.

Boss abilities and Horde composition should complement each other.

Avoid combinations that create unavoidable damage or permanent disruption.

Boss-generated reinforcements must consume appropriate encounter budgets.

---

## 36. BOSS REWARD SYSTEM

Boss rewards should provide meaningful build progression.

Potential rewards:

- High-rarity passive items.
- Equipment.
- Enhanced equipment.
- Mutation parts.
- High-tier mutation parts.
- Evolution opportunities.
- Scrap.
- Skill progression.
- Military support.
- Special reward choices.
- Corrupted reward opportunities.

Boss families should influence reward pools.

Examples:

- Electrical bosses provide electrical and Nerve-related rewards.
- Biological bosses provide mutation rewards.
- Heavy bosses provide armor and impact-related rewards.
- Commander bosses provide summon and military support rewards.

Avoid guaranteeing a complete predetermined build from every boss.

Preserve randomness and player choice.

---

## 37. DYNAMIC EVENT ARCHITECTURE

Dynamic events are a major replayability system.

Event definitions should support:

- Event ID.
- Name.
- Description.
- Event family.
- Spawn requirements.
- Biome eligibility.
- Zone eligibility.
- Difficulty eligibility.
- Activation conditions.
- Objective definitions.
- Participating factions.
- Friendly NPC definitions.
- Enemy composition.
- Encounter phases.
- Time limit where appropriate.
- Failure conditions.
- Partial success conditions.
- Reward profile.
- Risk profile.
- Event exclusivity rules.
- Radio messages.
- Visual indicators.

Events should use shared objective components.

Do not create an independent mission engine for every event.

---

## 38. SHARED EVENT OBJECTIVES

Support reusable objective types:

- Defend Area.
- Defend Entity.
- Survive Duration.
- Eliminate Target.
- Eliminate Group.
- Destroy Structure.
- Activate Object.
- Restore Power.
- Collect Reward.
- Rescue NPC.
- Escort NPC.
- Escort Vehicle.
- Reach Position.
- Secure Landing Zone.
- Deliver Supplies.
- Hold Multiple Positions.
- Escape Hazard.
- Investigate Location.
- Activate Support.
- Complete Transaction.

Events may combine multiple objective components.

Keep individual events short enough to support the standard expedition duration.

---

## 39. COMPLETE DYNAMIC EVENT CATALOG

### 39.1 Military Events — 10

| Event                   | Gameplay                                       |
| ----------------------- | ---------------------------------------------- |
| Base Defense            | Defend military outpost with friendly soldiers |
| Military Patrol         | Assist or recruit friendly patrol              |
| Convoy Escort           | Protect moving military supplies               |
| Supply Drop             | Secure an airdropped supply crate              |
| Air Support             | Receive temporary aircraft support             |
| Artillery Support       | Coordinate temporary area bombardment          |
| Abandoned Tank          | Activate temporary armored support             |
| Distress Helicopter     | Rescue stranded aircrew                        |
| Emergency Reinforcement | Assist arriving friendly soldiers              |
| Forward Operating Base  | Secure temporary military support station      |

### 39.2 Survivor and Rescue Events — 8

| Event               | Gameplay                              |
| ------------------- | ------------------------------------- |
| Survivor Rescue     | Rescue trapped survivors              |
| Emergency Broadcast | Investigate distress signal           |
| Field Hospital      | Protect medical personnel             |
| Last Stand          | Assist survivors defending a position |
| Missing Engineer    | Rescue NPC offering crafting support  |
| Stranded Medic      | Rescue NPC offering recovery support  |
| Lost Recon Team     | Recover reconnaissance personnel      |
| Survivor Convoy     | Escort a small survivor group         |

### 39.3 Biological and Enemy Events — 8

| Event               | Gameplay                               |
| ------------------- | -------------------------------------- |
| Mutation Nest       | Destroy infected nest                  |
| Roaming Alpha       | Hunt optional Alpha infected           |
| Rival Alpha         | Encounter competing infected groups    |
| Zombie Migration    | Avoid or engage a moving Horde         |
| Parasite Outbreak   | Contain biological propagation         |
| Hive Expansion      | Destroy expanding hive organisms       |
| Experimental Escape | Hunt escaped experimental mutant       |
| Apex Signal         | Investigate advanced mutation activity |

### 39.4 Exploration and Resource Events — 8

| Event                   | Gameplay                                    |
| ----------------------- | ------------------------------------------- |
| Experimental Laboratory | Access mutation and evolution opportunities |
| Black Market            | Trade for rare or corrupted items           |
| Emergency Workshop      | Access temporary crafting services          |
| Hidden Military Cache   | Discover military equipment                 |
| Infested Cache          | Risk combat for valuable loot               |
| Abandoned Armory        | Explore weapon storage                      |
| Research Container      | Recover biological research supplies        |
| Emergency Fuel Depot    | Secure resources and environmental support  |

### 39.5 Environmental and Crisis Events — 6

| Event               | Gameplay                                 |
| ------------------- | ---------------------------------------- |
| Power Restoration   | Restore local machinery or defenses      |
| Containment Failure | Respond to released infected             |
| Industrial Accident | Navigate temporary environmental hazards |
| Structural Collapse | Adapt to changed routes                  |
| Emergency Blackout  | Restore visibility or power              |
| Quarantine Lockdown | Open temporary containment barriers      |

Total intended dynamic events: 40.

Additional events should be registerable through the same architecture.

---

## 40. EVENT SELECTION AND PACING

Dynamic events should be selected using:

- Current biome.
- Current zone.
- Elapsed time.
- Existing events.
- Available map locations.
- Encounter budget.
- Difficulty.
- Event cooldown.
- Recent event history.
- Run seed.

Avoid repeating the same major event too frequently.

Use event exclusivity rules to prevent conflicting objectives.

Initial standard-run target:

- Approximately one meaningful optional event opportunity per zone.
- Additional small events where pacing permits.
- Major event duration generally around 30–90 seconds.
- Larger events only where appropriate.

Not every event needs to occur in every run.

Do not make all optional events mandatory for build viability.

---

## 41. EVENT SUCCESS, FAILURE, AND PARTIAL REWARDS

Events should support multiple outcomes.

### Success

Full configured reward.

### Partial Success

Reduced reward based on completed objectives or surviving friendly entities.

### Failure

Lost opportunity, reduced reward, or an appropriate local consequence.

### Ignored

The player chooses not to participate.

Optional event failure should not automatically end the expedition.

Avoid excessive punishment for exploring alternative routes.

Examples:

- A rescued soldier survives and joins the player.
- A damaged convoy reaches its destination with reduced supplies.
- A destroyed military base prevents access to its support reward.
- An ignored supply drop remains unavailable after its opportunity expires.

---

## 42. FRIENDLY NPC INTEGRATION

Use the shared friendly entity architecture from MASTER PROMPT 05.

Dynamic events may introduce:

- Riflemen.
- Heavy gunners.
- Marksmen.
- Medics.
- Combat engineers.
- Shield troopers.
- Demolition specialists.
- Recon specialists.
- Officers.
- Temporary civilian survivors.

Friendly NPCs should have configurable:

- Health.
- Movement.
- Targeting.
- Combat role.
- Objective behavior.
- Command eligibility.
- Rescue eligibility.
- Reward contribution.
- Zone transition eligibility.

Selected rescued allies may accompany the player across subsequent zones.

Temporary event NPCs should not automatically become permanent companions.

Maintain friendly entity capacity limits.

---

## 43. MILITARY SUPPORT INTEGRATION

Integrate military support from MASTER PROMPT 05.

Support opportunities may include:

- Airstrike.
- Gunship support.
- Artillery barrage.
- Supply drop.
- Infantry reinforcement.
- Turret drop.
- Recon scan.
- Emergency medical support.
- Smoke screen.
- Emergency evacuation support.
- Combined arms support.

Military support should feel impactful and visually recognizable.

Use:

- Radio communication.
- Aircraft flyover effects.
- Directional audio.
- Temporary combat entities.
- Area effects.
- Existing projectile and damage systems.

Do not implement a separate realistic aircraft simulation.

Military support must respect friendly-fire configuration, encounter budgets, effect limits, and readability requirements.

---

## 44. BIOME SPAWN POOLS

Enemy availability should vary between zones.

### Forest and Rural Areas

- Common infected.
- Hunters.
- Dormant infected.
- Burrowers.
- Biological mutants.

### Abandoned Towns

- Civilian infected.
- Police infected.
- Runners.
- Screamers.
- Mixed special infected.

### Industrial Areas

- Worker infected.
- Heavy infected.
- Electricians.
- Fire carriers.
- Corrosion mutants.

### Medical and Research Areas

- Toxic infected.
- Parasite hosts.
- Regenerators.
- Experimental infected.
- Biological bosses.

### Military Areas

- Armored soldiers.
- Riot infected.
- Siege infected.
- Commander infected.
- Heavy bosses.

### Flooded Areas

- Conductive hazards.
- Crawlers.
- Toxic infected.
- Electrical infected.

### Advanced Containment Areas

- Experimental mutants.
- Apex infected.
- Advanced Elite combinations.
- High-tier bosses.

Map these pools to existing RotGun zones.

Do not require all proposed biomes to be implemented as entirely new maps.

---

## 45. ENEMY SPAWN POINT ARCHITECTURE

Maps should support configurable spawn anchors.

Spawn anchor properties:

- Position.
- Direction.
- Entry route.
- Enemy size compatibility.
- Horde compatibility.
- Boss compatibility.
- Navigation validity.
- Visibility rules.
- Minimum player distance.
- Maximum active spawn count.
- Environmental requirements.

Support spawn anchors at:

- Roads.
- Forest edges.
- Building entrances.
- Broken walls.
- Tunnels.
- Map boundaries.
- Event locations.
- Containment chambers.

Avoid visible enemy teleportation unless explicitly part of a telegraphed mutation ability.

---

## 46. SPAWN SAFETY RULES

Prevent:

- Spawning enemies directly on the player.
- Spawning inside invalid geometry.
- Spawning bosses in inaccessible locations.
- Blocking every escape route without warning.
- Unlimited reinforcement creation.
- Repeated spawning from completed events.
- Invalid enemy size and route combinations.
- Unreadable simultaneous attack patterns.
- Excessive enemy density in narrow spaces.

Use fallback spawn locations when valid routes become unavailable.

---

## 47. ENDLESS ENEMY EVOLUTION

After standard expedition completion, the player may continue into Endless.

Preserve the current build and relevant run state.

Endless should increase difficulty across multiple dimensions:

- Enemy population.
- Threat budget.
- Elite frequency.
- Elite modifier count.
- Enemy family diversity.
- Horde composition.
- Boss complexity.
- Environmental pressure.
- Event risk.
- Advanced mutation availability.

Do not rely exclusively on health and damage scaling.

---

## 48. ENDLESS TIER STRUCTURE

Suggested progression:

### Endless Tier I — Escalation

- Increased Elite frequency.
- Stronger mixed Hordes.

### Endless Tier II — Mutation

- Two compatible Elite modifiers.
- Additional advanced infected.

### Endless Tier III — Siege

- More directional attacks.
- Increased heavy infected pressure.

### Endless Tier IV — Alpha Evolution

- Boss-compatible modifiers.
- Advanced boss ability combinations.

### Endless Tier V — Double Alpha

- Selected encounters with two compatible bosses.
- Shared encounter budgets.

### Endless Tier VI — Catastrophe

- Mega Hordes.
- Advanced environmental hazards.
- High-risk dynamic events.

### Endless Tier VII — Apex

- Apex infected.
- Advanced Elite combinations.
- Rare boss configurations.

### Endless Tier VIII and Beyond — Infinite Escalation

- Configurable difficulty progression.
- Controlled numerical scaling.
- Expanded encounter combinations.
- Continued reward and equipment progression.

Endless tiers should be data-driven.

Do not hard-code a final maximum tier.

---

## 49. MULTI-BOSS ENCOUNTERS

Advanced Endless may support multiple bosses.

Examples:

- The Warden and Hive Mother.
- Storm Tyrant and The Behemoth.
- Plague Lord and Apex Predator.
- Fuel King and The Screamer King.
- Bone Titan and Parasite Queen.

Multi-boss encounters must use:

- Shared encounter budget.
- Compatible ability scheduling.
- Maximum simultaneous hazard limits.
- Appropriate arena size.
- Readable target indicators.
- Configurable reinforcement limits.

Do not simply combine every boss attack pattern at full frequency.

---

## 50. APEX BOSS CONFIGURATIONS

Selected bosses may receive advanced compatible mutations.

Examples:

- Electrified Behemoth.
- Corrosive Warden.
- Burning Hive Mother.
- Armored Apex Predator.
- Regenerating Bone Titan.
- Volatile Chimera Alpha.
- Shielded Storm Tyrant.
- Apex Patient Zero.

Apex configurations may change:

- Selected abilities.
- Weak-point behavior.
- Armor.
- Hazard profiles.
- Horde composition.
- Reward quality.

Do not require separate boss implementations for every configuration.

---

## 51. ENEMY RESISTANCE AND COUNTERPLAY

Enemy resistances should create meaningful differences without invalidating builds.

Examples:

- Armored enemies resist selected conventional attacks.
- Fire-related infected resist some burning effects.
- Electrical infected resist selected shock effects.
- Heavy enemies resist knockback.
- Biological enemies may resist selected toxic effects.

Every resistance profile must retain practical counterplay.

Avoid widespread complete damage immunities.

Avoid permanent mechanical disruption against summon classes.

Crowd-control resistance should use configurable limits and recovery windows.

Bosses should resist permanent stun-locking without making all crowd-control investment useless.

---

## 52. ENEMY REWARD AND ECONOMY INTEGRATION

Enemy rewards must follow MASTER PROMPT 03.

Common infected:

- EXP.
- Scrap.

Special infected:

- Mutation opportunities.
- Increased progression rewards.

Elite infected:

- Passive items.
- Mutation rewards.
- Higher-value loot opportunities.

Bosses:

- Major reward choices.
- Evolution opportunities.
- High-tier rewards.

Summoned infected and reinforcements must have configurable reward eligibility.

Prevent infinite farming through:

- Enemy summoning.
- Reanimation.
- Repeated splitting.
- Regenerating enemy components.
- Repeated event activation.
- Unending boss reinforcements.

Rewards must be granted once per valid reward event.

---

## 53. COMBAT READABILITY

Enemies must remain readable during large battles.

Use distinct:

- Silhouettes.
- Movement patterns.
- Audio cues.
- Attack telegraphs.
- Elite visual indicators.
- Weak-point indicators.
- Boss health displays.
- Horde direction indicators.
- Hazard boundaries.

Do not rely exclusively on color to distinguish threats.

Special infected should be recognizable among ordinary infected.

Friendly entities must be visually distinguishable from hostile entities.

Player-generated effects must not completely obscure enemy attack warnings.

---

## 54. ENEMY AUDIO AND RADIO SYSTEM

Support reusable audio events:

- Ambient infected sounds.
- Hunter warning sounds.
- Heavy enemy footsteps.
- Screamer calls.
- Elite activation.
- Boss arrival.
- Boss phase transition.
- Horde approach.
- Structure destruction.
- Military distress signals.
- Reinforcement arrival.
- Air support.
- Extraction readiness.

Example fictional radio messages:

- Incoming infected from the north.
- Heavy infected approaching the barricade.
- Alpha mutation detected.
- Friendly patrol requesting assistance.
- Supply aircraft approaching.
- Landing zone compromised.
- Extraction route secured.
- Reinforcements are on the way.

Radio messages should be contextual and rate-limited.

Avoid excessive repetitive announcements.

---

## 55. PERFORMANCE ARCHITECTURE

The enemy ecosystem must remain suitable for an indie-scale game.

Use appropriate techniques supported by the existing engine:

- Object pooling.
- Shared enemy update systems.
- Spatial partitioning.
- Local collision queries.
- Navigation caching.
- Group-level movement goals.
- Simplified distant AI.
- Configurable AI update frequency.
- Staggered decision updates.
- Shared ability processing.
- Batched status processing where appropriate.
- Configurable projectile budgets.
- Configurable particle budgets.
- Controlled death-effect budgets.
- Enemy population limits.
- Friendly entity limits.

Profile the actual project before selecting final hard limits.

Do not assume a specific engine or rewrite the existing architecture unnecessarily.

---

## 56. SIMULATION LEVEL OF DETAIL

Support enemy simulation levels where appropriate.

### Full Simulation

Nearby combat-active enemies.

- Full movement.
- Full attacks.
- Collision.
- Status effects.
- Relevant AI decisions.

### Reduced Simulation

Distant but relevant enemies.

- Reduced decision frequency.
- Simplified movement.
- Reduced visual effects.

### Dormant Simulation

Inactive or sufficiently distant enemies.

- Minimal state processing.
- Wake-up conditions.

Simulation changes must not cause visible teleportation, invalid combat behavior, or reward duplication.

---

## 57. CONTENT EXPANSION FRAMEWORK

The enemy ecosystem must support future content packs.

New content should be addable through registration of:

- Enemy definitions.
- Enemy visual variants.
- Ability definitions.
- Elite modifiers.
- Boss definitions.
- Boss phases.
- Horde compositions.
- Event definitions.
- Extraction variants.
- Biome spawn pools.
- Mutation reward pools.
- Audio definitions.
- Localization entries.

A new enemy using existing behaviors should not require changes to the central AI system.

A new boss using existing abilities should not require changes to the combat engine.

A new event using existing objectives should not require changes to the mission framework.

Support stable content IDs and schema validation.

Avoid hard-coded assumptions about the maximum number of enemies, bosses, events, or modifiers.

---

## 58. CONTENT VALIDATION

Implement validation for:

- Duplicate content IDs.
- Missing ability references.
- Missing visual references.
- Invalid spawn weights.
- Invalid reward pools.
- Invalid mutation references.
- Invalid phase transitions.
- Invalid Elite combinations.
- Invalid biome eligibility.
- Impossible event objectives.
- Invalid navigation requirements.
- Unsupported target types.
- Recursive summoning.
- Recursive death effects.

Validation should identify configuration errors before they cause runtime failures.

---

## 59. DEBUGGING AND TESTING TOOLS

Provide development tools appropriate to the existing engine.

Recommended tools:

- Spawn enemy by ID.
- Spawn Elite with selected modifiers.
- Spawn boss.
- Force boss phase.
- Start selected Horde.
- Set Horde direction.
- Start dynamic event.
- Start extraction variant.
- Set Director state.
- Set Endless tier.
- Display threat budget.
- Display active enemy count.
- Display navigation targets.
- Display spawn anchors.
- Inspect enemy ability cooldowns.
- Inspect reward attribution.
- Inspect weak-point health.
- Record encounter performance.

Development tools must not interfere with normal gameplay progression.

---

## 60. ENEMY AND BOSS CODEX

Maintain an enemy Codex.

Display discovered:

- Enemy name.
- Enemy family.
- Combat role.
- Known abilities.
- Relevant weaknesses.
- Mutation rewards.
- Encounter locations.
- Elite modifiers.
- Boss discoveries.
- Defeat records.

The Codex should help players understand targeted mutation hunting and enemy counterplay.

Do not require external guides for basic enemy mechanics.

Persistent discovery information should follow the established Full Roguelite meta-progression rules.

---

## 61. ENCOUNTER TELEMETRY

Where appropriate, collect local development and playtest statistics:

- Enemy type encountered.
- Damage received by enemy type.
- Enemy kill counts.
- Boss encounter duration.
- Boss damage sources.
- Horde duration.
- Event success rate.
- Event failure rate.
- Extraction completion rate.
- Death cause.
- Active enemy population.
- Friendly entity population.
- Frame-time impact.
- Zone completion duration.
- Total expedition duration.

Use this information to identify balance and performance problems.

Do not require external analytics services for core gameplay functionality.

---

## 62. BALANCE PRINCIPLES

Maintain the following principles:

1. Ordinary infected should remain satisfying to eliminate.
2. Special infected should create recognizable tactical problems.
3. Bosses should reward learning and execution.
4. Powerful builds should remain powerful.
5. Defensive builds should not be universally countered by breach enemies.
6. Summon builds should not be permanently disabled by Disruptors.
7. Precision builds should have valuable priority targets.
8. Area-damage builds should excel against appropriate Hordes.
9. Mobility builds should have opportunities to reposition.
10. Healing builds should face meaningful pressure without being arbitrarily disabled.
11. Enemy modifiers should create variety without unavoidable combinations.
12. Endless should increase encounter complexity as well as statistics.
13. Optional events should reward participation without becoming mandatory.
14. Standard expeditions should remain approximately 20–30 minutes.
15. Difficulty should not erase the value of successful build development.

---

## 63. IMPLEMENTATION INTEGRATION ORDER

Before implementation:

1. Audit existing enemy AI.
2. Audit existing boss architecture.
3. Audit existing navigation.
4. Audit existing destruction.
5. Audit existing spawn systems.
6. Audit existing reward systems.
7. Audit existing event and mission systems.
8. Audit existing friendly entities.
9. Identify reusable components.
10. Identify conflicts with MASTER PROMPTS 01–05.

Then integrate the shared architecture in a dependency-aware order:

- Enemy definitions and behavior library.
- Shared enemy targeting.
- Enemy abilities.
- Weak points and mutation harvesting.
- Threat budgets.
- Elite modifiers.
- Horde composition and directional spawning.
- AI Director.
- Boss architecture and phases.
- Extraction encounters.
- Dynamic events.
- Military support integration.
- Endless encounter scaling.
- Content registration and validation.
- Full intended content catalog.
- Testing and balancing.

This order describes technical dependencies, not permission to permanently remove content from the specification.

---

## 64. ACCEPTANCE CRITERIA

The enemy ecosystem is successful when:

1. Enemy types create meaningfully different combat problems.
2. Ordinary infected support satisfying large-scale combat.
3. Special infected remain recognizable within Hordes.
4. Enemies interact with destructible environments.
5. Weak points create optional tactical opportunities.
6. Mutation harvesting supports targeted build development.
7. Elite modifiers create controlled encounter variety.
8. Directional Hordes provide meaningful preparation opportunities.
9. Horde compositions support multiple player strategies.
10. The AI Director creates peaks and recovery periods.
11. Every standard zone concludes with a boss and Horde extraction encounter.
12. Extraction variants create distinct experiences.
13. Dynamic events integrate naturally with exploration.
14. Military support and friendly NPCs contribute to battlefield variety.
15. Bosses possess recognizable mechanics.
16. Boss phases remain readable.
17. Boss and Horde combinations remain fair.
18. Optional events support multiple outcomes.
19. Endless introduces advanced encounter combinations.
20. Enemy reinforcements cannot create infinite reward loops.
21. Large battles remain performant.
22. Standard expeditions maintain the intended duration.
23. Existing functional RotGun content remains supported.
24. New enemies can be registered without rewriting central AI.
25. New bosses can reuse existing ability modules.
26. New events can reuse existing objective components.
27. Future content packs can expand the catalog without fundamental architectural changes.

---

## 65. COMPLETE INTENDED CONTENT SUMMARY

The current intended catalog includes:

- 80 enemy archetypes and variants.
- 32 Elite modifiers.
- 40 bosses.
- 20 Horde types.
- 40 dynamic events.
- 12 extraction variants.
- Shared enemy behavior library.
- Shared enemy ability library.
- Shared boss ability library.
- Boss phase architecture.
- Directional Horde architecture.
- AI Director.
- Threat budget system.
- Environmental AI.
- Enemy weak points.
- Mutation harvesting.
- Friendly entity targeting.
- Military support integration.
- Biome spawn pools.
- Endless enemy evolution.
- Multi-boss encounters.
- Apex boss configurations.
- Content expansion framework.
- Content validation.
- Debugging tools.
- Enemy Codex.
- Encounter telemetry.

These counts are intended content targets, not architectural limits.

Preserve additional compatible existing RotGun content.

Do not silently discard catalog entries because an asset or animation is currently unavailable.

Use explicit implementation status tracking and clearly identify missing assets, incomplete behaviors, and integration blockers.

---

## 66. FINAL IMPLEMENTATION DIRECTIVE

Develop RotGun's enemy ecosystem as a reusable, expandable gameplay platform.

The game should be capable of supporting future enemy families, bosses, Horde compositions, dynamic events, extraction variants, and biological mutations without requiring repeated architectural rewrites.

Prioritize:

- Gameplay depth.
- Combat readability.
- Meaningful counterplay.
- Build diversity.
- Replayability.
- Performance.
- Data-driven content expansion.
- Compatibility with existing RotGun systems.

Do not replace working systems unnecessarily.

Do not claim that content is complete unless its behavior, integration, reward logic, and relevant gameplay conditions have been implemented and tested.

Maintain the complete intended design catalog.

END OF MASTER PROMPT 06.
