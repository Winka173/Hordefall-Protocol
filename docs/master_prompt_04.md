# ROTGUN — FLIGHT 07

## MASTER PROMPT 08

### META PROGRESSION, REPLAYABILITY & CONTINUOUS ENDLESS WARFARE

## 1. ROLE AND PROJECT CONTEXT

Act as a senior game systems designer, gameplay programmer, progression designer, AI systems architect, and technical game designer.

Extend ROTGUN — FLIGHT 07 with long-term account progression, content discovery, class mastery, replayability, and continuous Endless Warfare.

This prompt extends Master Prompts 01–07.

Inspect the existing project before implementation.

Reuse existing gameplay systems, content definitions, enemy behaviors, equipment systems, class systems, world events, military support, and combat effects.

The game must remain a single-player tactical expedition action RPG roguelite.

---

## 2. MANDATORY SINGLE-MODE DESIGN

ROTGUN must have one primary playable game mode.

Do not create separate gameplay modes for:

- Endless.
- Boss Rush.
- Horde Defense.
- Quick Operation.
- Rescue Operation.
- Elite Hunt.
- Daily Challenge.
- Weekly Challenge.
- Mutation Challenge.
- Other standalone challenge modes.

The primary gameplay experience is Expedition.

Endless Warfare is an optional continuation of the same Expedition run.

It is not a separate mode selected from the main menu.

Training and developer testing utilities may exist, but they must not be presented as alternative progression-bearing game modes.

Difficulty selection, operation modifiers, starting loadouts, and class selection are configurations of the same Expedition experience.

---

## 3. CORE GAMEPLAY LIFECYCLE

The intended run lifecycle is:

1. Prepare at Headquarters.
2. Select class and starting loadout.
3. Begin Expedition.
4. Explore semi-open zones.
5. Fight zombies.
6. Discover buildings and points of interest.
7. Collect equipment, passive items, Scrap, and mutation parts.
8. Develop the skill tree.
9. Enhance and evolve equipment.
10. Participate in dynamic events.
11. Obtain friendly assistance and military support.
12. Initiate or encounter forced zone extraction.
13. Survive directional horde assaults.
14. Defeat zone bosses.
15. Advance through the Expedition.
16. Defeat the final boss.
17. Choose Extract or Stay & Fight.
18. Complete the run or enter continuous Endless Warfare.
19. Receive meta progression rewards when the run ends.
20. Begin another Expedition.

The standard Expedition should target approximately 20–30 minutes.

Endless Warfare has no fixed completion time.

---

## 4. FULL ROGUELITE PROGRESSION RULES

All temporary combat progression resets when a run ends.

### Reset After Every Run

- Player level.
- Experience.
- Skill points.
- Selected skill tree nodes.
- Acquired weapons.
- Acquired equipment.
- Equipment enhancement levels.
- Equipment modifications.
- Equipment evolution.
- Passive item stacks.
- Mutation parts.
- Fusion mutations.
- Scrap.
- Temporary consumables.
- Summons.
- Recruited allies.
- Temporary military support.
- Temporary buffs.
- Temporary Resonance.
- Corrupted items.
- Run-specific resources.
- Run-specific world state.

### Persistent Account Progression

- Unlocked classes.
- Unlocked starting loadouts.
- Unlocked weapons.
- Weapon blueprints.
- Equipment blueprints.
- Evolution recipes.
- Mutation recipes.
- Research progress.
- Class mastery.
- Achievements.
- Completion marks.
- Discovered Codex entries.
- Cosmetics.
- Titles.
- Personal records.
- Run history.
- Discovered secrets.
- Unlocked difficulty levels.
- Unlocked operation modifiers.

Meta progression must primarily expand available gameplay options.

Do not implement unlimited permanent damage, health, armor, critical chance, or other direct combat power progression.

A new player should be capable of completing the standard Expedition using available starting content.

---

## 5. OPERATION HEADQUARTERS

Create or extend a military-themed Headquarters interface.

Headquarters serves as the account progression and Expedition preparation hub.

Do not build a complex explorable base or base-building simulation.

Potential functional sections:

### Command Center

- Start Expedition.
- Select difficulty.
- Configure operation modifiers.
- View Expedition records.

### Barracks

- Class selection.
- Class unlocks.
- Class mastery.
- Alternative class abilities.
- Class cosmetics.

### Armory

- Weapon blueprints.
- Equipment blueprints.
- Starting weapon options.
- Starting equipment options.
- Equipment discovery.

### Bio Laboratory

- Mutation discoveries.
- Fusion recipes.
- Evolution recipes.
- Biological research.

### Research Center

- Account research progression.
- Content unlocks.
- Research focus.

### Intelligence Room

- Zombie Codex.
- Boss Codex.
- Elite modifiers.
- Battlefield events.
- Horde information.
- Environmental discoveries.

### Trophy Hall

- Achievements.
- Completion marks.
- Personal records.
- Run history.
- Titles.

### Training Facilities

- Test weapons.
- Test equipment.
- Test skills.
- Test builds.
- Inspect combat interactions.

### Black Archive

- Secret discoveries.
- Hidden research.
- Classified enemy information.
- Experimental content.

### Hangar

- Expedition preparation.
- Starting support options.
- Military support information.

These sections may be tabs, panels, or grouped interfaces.

They are not independent base simulation systems.

---

## 6. META CURRENCY SYSTEM

Use a small number of persistent currencies.

### 6.1 Operation Credits

Primary account currency.

Potential reward sources:

- Expedition progress.
- Zone completion.
- Boss kills.
- Event completion.
- Successful extraction.
- Difficulty.
- Endless milestones.
- Achievements.

Potential uses:

- Class unlocks.
- Starting loadout options.
- Weapon blueprints.
- Equipment blueprints.
- Cosmetic unlocks.
- Other approved horizontal progression.

### 6.2 Research Samples

Specialized research resource.

Potential reward sources:

- Mutation discoveries.
- Alpha encounters.
- Apex encounters.
- Boss discoveries.
- Biological research events.
- Secret laboratories.
- Specialized challenges.
- Advanced Endless milestones.

Potential uses:

- Mutation unlocks.
- Fusion recipes.
- Evolution recipes.
- Biological equipment.
- Experimental technology.
- Advanced research.

### 6.3 Scrap

Scrap remains an in-run currency.

It resets after every run.

Do not convert the game into a persistent equipment economy.

Avoid introducing additional currencies unless a clear gameplay need exists.

---

## 7. META REWARD CALCULATION

Reward players for meaningful progress rather than only successful runs.

Potential reward components:

- Zones completed.
- Bosses defeated.
- Elites defeated.
- Events completed.
- Friendly units rescued.
- Discoveries made.
- Difficulty completed.
- Operation modifiers.
- Expedition victory.
- Endless milestones.
- First-time achievements.

Failed runs should still provide reasonable account progression.

Successful extraction should provide an appropriate additional reward.

Prevent repetitive farming of extremely low-risk early encounters from becoming the dominant progression strategy.

Use diminishing rewards, milestone-based rewards, encounter eligibility, and other appropriate safeguards.

Do not require excessive grinding to unlock basic gameplay variety.

---

## 8. CONTENT UNLOCK FRAMEWORK

Support multiple unlock methods:

1. Currency purchase.
2. Achievement completion.
3. Class-specific challenge.
4. First-time discovery.
5. Class mastery milestone.
6. Difficulty completion.
7. Endless milestone.
8. Battlefield event completion.
9. Secret discovery.
10. Collection completion.
11. Boss defeat.
12. Mutation discovery.
13. Evolution discovery.
14. Special research requirement.

Content may have multiple valid unlock paths where appropriate.

Unlocking content should generally add it to relevant gameplay pools or make it available as a balanced starting option.

Unlocking a powerful weapon does not grant its fully upgraded version at the beginning of every run.

Use stable content IDs and configurable unlock conditions.

---

## 9. CLASS MASTERY

Every class defined in previous Master Prompts should support individual mastery progression.

Do not reduce or replace the approved class catalog.

Class mastery should reward experience with that class.

Potential mastery reward categories:

- Alternative starting weapons.
- Alternative starting equipment.
- Alternative active abilities.
- Alternative passive configurations.
- Specialization options.
- Class-specific blueprints.
- Class-specific mutation recipes.
- Class challenges.
- Cosmetic skins.
- Titles.
- Class-specific support options.

An initial mastery structure may use levels 1–30, with future expansion supported.

Example Engineer mastery:

| Milestone | Reward                       |
| --------- | ---------------------------- |
| Level 1   | Base Engineer                |
| Level 3   | Alternative starting weapon  |
| Level 5   | Engineer cosmetic            |
| Level 8   | Alternative active skill     |
| Level 10  | Class challenges             |
| Level 15  | Specialization option        |
| Level 20  | Elite class cosmetic         |
| Level 25  | Alternative starting loadout |
| Level 30  | Master Engineer title        |

Example turret alternatives:

- Machine Gun Turret.
- Shotgun Turret.
- Tesla Turret.
- Mortar Turret.
- Support Turret.

These alternatives should offer distinct playstyles rather than strictly superior versions.

Do not award permanent percentage-based combat bonuses for every mastery level.

---

## 10. STARTING LOADOUT SYSTEM

Allow players to configure a limited starting loadout before beginning an Expedition.

Potential configuration categories:

- Class.
- Starting weapon.
- Starting equipment.
- Active skill variant.
- Starting utility item.
- Starting supply.
- Military support preference.
- Research focus.
- Difficulty.
- Operation modifiers.

Respect class identity and equipment compatibility.

Starting loadout options should be balanced alternatives.

Do not allow players to import completed builds, high-level equipment, or accumulated passive items from previous runs.

Starting equipment is newly granted at the beginning of each run.

The player must develop their build again through actual gameplay.

---

## 11. RESEARCH TREE

Create a persistent research framework distinct from the temporary in-run skill tree.

Initial research branches:

### Ballistics

- Weapon blueprints.
- Ammunition behavior.
- Weapon categories.
- Weapon evolution recipes.

### Engineering

- Turrets.
- Drones.
- Mechanical equipment.
- Experimental devices.
- Mechanical evolution.

### Biotechnology

- Mutation parts.
- Fusion recipes.
- Biological weapons.
- Biological equipment.
- Parasite systems.

### Defense

- Armor.
- Shield technology.
- Defensive equipment.
- Defensive evolution.
- Fortification-related content.

### Military Operations

- Friendly unit variants.
- Military support options.
- Reinforcement-related content.
- Tactical equipment.
- Military-oriented starting options.

### Expedition Intelligence

- Event discoveries.
- Route intelligence.
- Enemy information.
- Secret encounters.
- Additional Expedition configurations.

Research unlocks should expand gameplay possibilities.

Do not use real-time research timers.

Do not require waiting hours or days to access purchased research.

Research should complete immediately when its requirements are satisfied.

---

## 12. BLUEPRINT AND DISCOVERY SYSTEM

Allow players to discover previously unknown content during Expeditions.

Potential discoveries:

- Weapon blueprints.
- Equipment blueprints.
- Mutation recipes.
- Fusion recipes.
- Evolution recipes.
- Summon blueprints.
- Experimental technology.
- Enemy research data.
- Classified military intelligence.
- Secret location information.

Examples:

- Tesla Rifle Blueprint.
- Living Armor Blueprint.
- Heavy Combat Drone Blueprint.
- Parasite Launcher Blueprint.
- Neural Core Recipe.
- Storm Armor Recipe.
- Apex Mutation Research.
- Secret Laboratory Intelligence.

Blueprints should be distinguishable from temporary equipment loot.

Define clear persistence rules.

First-time discoveries should generally be recorded even if the player later dies, while actual temporary equipment remains subject to full roguelite reset.

Special high-risk rewards may require successful extraction if explicitly communicated.

Avoid making every discovery dependent on surviving the entire Expedition.

---

## 13. LOOT POOL MANAGEMENT

As the content catalog expands, prevent excessive loot pool dilution.

Support:

### Research Focus

Players may select a thematic preference before the Expedition.

Examples:

- Electric.
- Fire.
- Frost.
- Biological.
- Mechanical.
- Military.
- Defensive.
- Critical.
- Explosive.

Research focus should adjust eligible loot weights without guaranteeing a specific build.

### Blueprint Pool Configuration

Allow limited control over eligible unlocked content where appropriate.

Preserve sufficient randomness and meaningful choices.

Do not allow players to eliminate all undesirable outcomes and guarantee a completed build.

### Targeted Loot

Different enemies, bosses, buildings, events, and locations may favor specific reward categories.

Examples:

- Mechanical facilities favor engineering equipment.
- Biological enemies favor mutation parts.
- Military events favor military equipment.
- Medical locations favor recovery-related items.
- Electrical enemies favor electrical components.

### In-Run Loot Control

Support existing or approved systems such as:

- Reroll.
- Recycling.
- Trading.
- Category selection.
- Targeted enemy hunting.
- Crafting conversion.
- Duplicate handling.

Avoid adding excessive inventory management to a 20–30 minute Expedition.

---

## 14. DANGER LEVEL SYSTEM

Implement configurable Expedition difficulty progression.

Initial difficulty structure:

| Danger Level | Intended Escalation             |
| ------------ | ------------------------------- |
| Danger 0     | Standard Expedition             |
| Danger 1     | Increased zombie pressure       |
| Danger 2     | Increased Special Infected      |
| Danger 3     | Increased elite encounters      |
| Danger 4     | More complex directional hordes |
| Danger 5     | Advanced boss variants          |
| Danger 6     | Increased event risk            |
| Danger 7     | Advanced elite combinations     |
| Danger 8     | Increased extraction pressure   |
| Danger 9     | Increased Apex threats          |
| Danger 10    | Nightmare Expedition            |

Higher levels may be added later.

Danger Levels should influence encounter composition, behavior, enemy combinations, tactical pressure, and event risk.

Do not rely exclusively on increased enemy health and damage.

Difficulty modifiers must remain compatible with the standard Expedition duration target.

Danger Level is selected before the run and is not a separate game mode.

---

## 15. OPERATION MODIFIERS

Allow players to configure optional difficulty modifiers within the same Expedition mode.

Initial modifier catalog:

1. Fast Infection — increased zombie mobility.
2. Armored Outbreak — increased armored infected.
3. Elite Infestation — increased elite frequency.
4. Double Alpha — additional Alpha encounters.
5. Endless Pursuit — increased horde pressure.
6. Blackout — reduced visibility where compatible.
7. Limited Supplies — reduced supply availability.
8. Unstable Mutations — additional mutation risk.
9. Toxic World — increased toxic hazards.
10. Burning World — increased fire hazards.
11. No Reinforcement — restricted friendly support.
12. Glass Cannon — increased damage and reduced defense.
13. One Weapon — restricted primary weapon options.
14. Biological War — increased biological encounter emphasis.
15. Machine War — increased mechanical interactions.
16. Random Arsenal — randomized starting weapon.
17. Chaos Protocol — unusual encounter combinations.
18. Last Stand — increased extraction pressure.
19. Boss Invasion — increased Alpha and boss threats.
20. Nightmare Protocol — advanced challenge combination.

Each modifier should support:

- Unlock conditions.
- Challenge rating.
- Reward multiplier.
- Compatibility rules.
- Exclusion rules.
- Runtime effect definitions.
- Clear player-facing description.

Do not implement daily or weekly rotating modifiers.

Players should access unlocked modifiers whenever they choose.

---

## 16. FINAL BOSS AND EXPEDITION VICTORY

Defeating the final boss completes the standard Expedition objective.

Immediately record the Expedition victory.

Record relevant achievements, completion marks, difficulty completion, and victory-related unlock conditions.

After victory, present two choices:

### EXTRACT

The player ends the current run successfully.

- Calculate final rewards.
- Save persistent progression.
- Record run statistics.
- Reset temporary progression.
- Return to Headquarters.

### STAY & FIGHT

The player remains in the final battlefield.

- Preserve current health and equipment state.
- Preserve item stacks.
- Preserve skill tree progression.
- Preserve mutations.
- Preserve evolution.
- Preserve active summons.
- Preserve surviving friendly units.
- Preserve available resources.
- Preserve relevant environmental destruction and battlefield state.
- Transition into Endless Warfare.

Do not load a separate Endless map.

Do not restart the player's build.

Do not return to Headquarters.

Do not invalidate the completed Expedition victory.

Endless Warfare is the continuation of the same run on the same final battlefield.

---

## 17. ENDLESS WARFARE DESIGN VISION

Endless Warfare must feel like an escalating military conflict against an overwhelming zombie invasion.

The battlefield should remain alive through continuous hostile activity, friendly interventions, boss encounters, and dynamic events.

The player should experience:

- Zombie hordes approaching from multiple directions.
- Increasing numbers of Special Infected.
- Elite formations.
- Alpha invasions.
- Multiple simultaneous bosses.
- Friendly military reinforcements.
- Temporary defensive lines.
- Air support.
- Artillery support.
- Supply drops.
- Emergency rescue opportunities.
- Friendly units under attack.
- Battlefield destruction.
- Changing tactical priorities.
- Continued equipment development.
- Increasingly powerful build interactions.

The intended experience is not a static arena with identical waves repeated forever.

It is a continuous, evolving battlefield.

Avoid mandatory wave breaks.

Avoid repeatedly interrupting combat with countdown screens.

Events and escalation should occur naturally within the ongoing simulation.

---

## 18. CONTINUOUS DIRECTIONAL HORDE SYSTEM

Extend the directional horde framework from the standard Expedition.

Support simultaneous and overlapping attack patterns.

Initial horde pattern catalog:

1. Frontal Assault.
2. Pincer Attack.
3. Encirclement.
4. Breacher Horde.
5. Runner Swarm.
6. Siege Horde.
7. Alpha Escort.
8. Rolling Horde.
9. Multi-Front Assault.
10. Reinforced Breach.
11. Elite Spearhead.
12. Biological Swarm.
13. Armored Column.
14. Predator Flank.
15. Boss-Led Invasion.
16. Staggered Assault.
17. Pursuit Horde.
18. Special Infected Formation.
19. Mass Invasion.
20. Catastrophic Overrun.

Hordes should approach from valid map entrances, edges, roads, breached areas, and other appropriate spawn locations.

Avoid visibly spawning enemies directly beside the player without an established gameplay explanation.

Provide appropriate directional warnings for major incoming threats.

The player should remain free to reposition throughout the battlefield.

Do not force the player to remain inside a small defense circle.

Horde pressure should challenge positioning, mobility, crowd control, defensive builds, and summon placement.

---

## 19. ENDLESS ESCALATION DIRECTOR

Implement an Endless escalation director using shared encounter and AI Director systems.

Track relevant runtime information:

- Endless elapsed time.
- Endless tier.
- Current enemy population.
- Current boss population.
- Current elite population.
- Recent spawn intensity.
- Player health.
- Player shield.
- Player offensive capability.
- Recent kill rate.
- Summon population.
- Friendly unit population.
- Recent military support.
- Active battlefield events.
- Available spawn locations.
- Environmental state.
- Runtime performance budgets.

Use this information to manage pacing and escalation.

Do not secretly neutralize successful builds by matching every increase in player damage with an immediate equivalent increase in enemy health.

Elapsed time and Endless progression should remain the primary escalation drivers.

Player state and recent combat intensity may influence short-term encounter pacing within bounded limits.

### Escalation Dimensions

Increase difficulty through combinations of:

- Enemy health.
- Enemy damage.
- Enemy movement.
- Enemy attack behavior.
- Enemy resistance.
- Enemy density.
- Spawn frequency.
- Elite frequency.
- Special Infected frequency.
- Elite modifier complexity.
- Number of active attack directions.
- Boss frequency.
- Boss combinations.
- Environmental pressure.
- Event risk.

Do not increase every parameter without limits.

Movement speed, attack speed, crowd control, and visual density must remain within playable boundaries.

Use tier-based composition changes and controlled numerical scaling.

---

## 20. ENDLESS TIER PROGRESSION

Endless tiers represent escalating battlefield intensity.

Tiers do not need to correspond to discrete waves.

Advance tiers using configurable elapsed time, encounter milestones, boss milestones, or a combination of these.

Example progression:

### Early Endless

- Increased directional horde activity.
- Regular elite encounters.
- Additional loot opportunities.
- Occasional friendly support.
- Initial advanced equipment upgrades.

### Mid Endless

- Multiple simultaneous attack directions.
- Mixed Special Infected formations.
- More frequent Alpha encounters.
- Increased environmental pressure.
- Advanced evolution opportunities.
- More complex battlefield events.

### Late Endless

- Simultaneous boss encounters.
- Advanced elite modifiers.
- Apex Infected.
- High-intensity military interventions.
- Catastrophe events.
- Advanced mutation fusion.
- Large-scale battlefield conflict.

### Extreme Endless

- Overlapping boss-led invasions.
- Persistent multi-front assaults.
- Advanced enemy combinations.
- Limited recovery opportunities.
- Extreme build interactions.
- Increasingly demanding tactical decisions.

These stages are illustrative.

Use configurable progression rather than hardcoded time requirements.

---

## 21. CONTINUOUS BOSS INVASION

Bosses must continue appearing after the final Expedition boss has been defeated.

Reuse the complete boss catalog and boss families established in previous Master Prompts.

Support:

- Standard boss encounters.
- Alpha invasions.
- Elite boss variants.
- Apex bosses.
- Bosses accompanied by hordes.
- Bosses accompanied by elite escorts.
- Simultaneous boss encounters.
- Boss combinations from different families.
- Advanced boss modifiers.
- Repeated boss appearances with escalating variations.

Potential Endless boss modifiers:

- Armored.
- Frenzied.
- Regenerating.
- Electrified.
- Burning.
- Toxic.
- Corrupted.
- Summoner.
- Commander.
- Breacher.
- Siege.
- Adaptive.
- Apex.

Boss encounters should occur during ongoing battlefield activity.

Do not automatically remove all regular zombies whenever a boss appears.

Maintain reasonable encounter readability and concurrency budgets.

Bosses should remain significant threats rather than becoming indistinguishable high-health regular enemies.

Avoid impossible combinations of overlapping unavoidable attacks.

Boss defeats should provide meaningful rewards and opportunities for advanced build development.

---

## 22. FRIENDLY MILITARY FORCES

Endless Warfare should feature friendly military forces arriving, fighting, defending, retreating, and receiving reinforcements.

Use the shared friendly NPC and summon framework where appropriate.

Potential friendly unit categories:

- Rifleman.
- Assault Soldier.
- Heavy Gunner.
- Sniper.
- Combat Medic.
- Engineer.
- Demolition Soldier.
- Shield Unit.
- Recon Soldier.
- Special Forces.
- Turret Crew.
- Drone Operator.
- Combat Drone.
- Automated Turret.
- Heavy Mechanical Support Unit.
- Compatible military vehicles.

Friendly units may:

- Arrive from valid battlefield entrances.
- Move toward designated defensive positions.
- Establish temporary defensive lines.
- Engage nearby enemies.
- Protect vulnerable friendly units.
- Support the player.
- Retreat when overwhelmed.
- Receive compatible healing and buffs.
- Be reinforced through events.
- Be lost during combat.

Keep friendly AI manageable.

Use lightweight squad coordination, shared navigation, target selection, and predefined tactical behaviors.

Do not create a full military strategy game.

Do not require the player to micromanage every soldier.

The player remains the primary combatant.

Friendly forces should contribute to the battlefield without replacing the player's build.

---

## 23. MILITARY INTERVENTION SYSTEM

Support recurring military interventions during Endless Warfare.

Potential intervention categories:

### Airstrike

A temporary targeted attack against a designated enemy area.

### Gunship Support

A helicopter or compatible aircraft provides temporary offensive support.

### Artillery Barrage

Off-map military support attacks designated hostile areas.

### Supply Drop

Aircraft or other support delivers temporary resources.

### Infantry Reinforcement

Friendly soldiers enter the battlefield.

### Emergency Medic Team

Temporary recovery support arrives.

### Turret Deployment

Friendly defensive equipment is deployed.

### Reconnaissance

Reveals major incoming threats or valuable battlefield opportunities.

### Emergency Evacuation Support

Temporary support assists the player in preparing for a voluntary extraction.

### Heavy Support

Rare advanced military intervention appropriate to high Endless tiers.

Support may originate from:

- Dynamic events.
- Rescued friendly units.
- Player class abilities.
- Military support items.
- Radio communication.
- Completed battlefield objectives.
- Previous Expedition decisions.
- Randomized support opportunities.

Do not implement expensive aircraft flight simulation.

Aircraft support may use simplified movement paths, visual effects, audio, attack zones, and temporary support entities.

Military support must remain finite, conditional, and appropriately scaled.

Avoid permanent automated support that trivializes Endless Warfare.

---

## 24. CONTINUOUS BATTLEFIELD EVENT FRAMEWORK

Dynamic events must continue after entering Endless Warfare.

Events should occur within the same battlefield without requiring separate maps.

Support reusable event templates:

- Defend.
- Rescue.
- Escort.
- Eliminate.
- Recover.
- Repair.
- Activate.
- Survive.
- Claim.
- Reinforce.
- Intercept.
- Destroy.

Potential Endless event catalog:

1. Friendly Outpost Defense.
2. Distress Signal.
3. Soldier Rescue.
4. Supply Drop.
5. Emergency Air Support.
6. Gunship Intervention.
7. Artillery Support.
8. Reinforcement Arrival.
9. Overrun Defensive Line.
10. Emergency Medical Station.
11. Damaged Radio Relay.
12. Temporary Workshop.
13. Elite Invasion.
14. Alpha Hunt.
15. Apex Breach.
16. Boss-Led Horde.
17. Biological Outbreak.
18. Mutation Cache.
19. Experimental Equipment Drop.
20. Emergency Turret Deployment.
21. Friendly Convoy Arrival.
22. Lost Military Equipment.
23. Drone Reinforcement.
24. Power Failure.
25. Defensive Position Collapse.
26. Emergency Recovery Opportunity.
27. Corrupted Supply Cache.
28. High-Risk Military Contract.
29. Catastrophic Horde Migration.
30. Multi-Boss Invasion.

These are event content categories and compatibility requirements.

Detailed event mechanics, map-specific placement, building interaction, event geometry, encounter composition, and environmental requirements will be specified in the next dedicated world and event Master Prompt.

Do not finalize the entire map and building architecture in this prompt.

---

## 25. EVENT OVERLAP AND BATTLEFIELD STORYTELLING

Allow compatible events to overlap naturally.

Example sequence:

A zombie horde approaches from the northern battlefield entrance.

Friendly soldiers arrive from the western side.

An Alpha appears among the northern horde.

A friendly defensive position begins to collapse.

A supply aircraft delivers resources to another battlefield location.

A helicopter provides temporary support against a second horde.

The player chooses whether to rescue the endangered soldiers, collect supplies, eliminate the Alpha, or reposition.

Another boss approaches from the eastern side.

The player evolves equipment during an available opportunity and continues fighting.

This should emerge from shared event scheduling and battlefield systems rather than one scripted sequence.

Support:

- Event priorities.
- Event compatibility.
- Event conflicts.
- Event concurrency limits.
- Event cooldowns.
- Event interruption.
- Event success.
- Event failure.
- Partial success.
- Event consequences.
- Event chains.

Avoid overwhelming the player with too many mandatory objectives.

Most Endless events should represent optional tactical opportunities or emerging threats.

---

## 26. FRIENDLY AND HOSTILE BATTLEFIELD BALANCE

Friendly forces and hostile forces should coexist within the same simulation.

Support:

- Zombies attacking friendly units.
- Friendly units attacking zombies.
- Bosses threatening defensive positions.
- Friendly units responding to nearby threats.
- Player support abilities affecting eligible allies.
- Enemy attacks damaging compatible defensive structures.
- Military support targeting valid hostile areas.
- Environmental reactions affecting eligible targets.

Define clear friendly-fire rules.

Prevent accidental friendly damage from making summon and military builds frustrating unless a specific risk mechanic explicitly introduces that behavior.

Prevent friendly units from endlessly generating player rewards without meaningful participation.

Allow legitimate summon-oriented and Commander builds to receive appropriate rewards from owned or eligible friendly kills.

Use clear ownership and reward attribution rules.

---

## 27. ENDLESS BUILD PROGRESSION

The player's build must continue developing after the standard Expedition is completed.

Do not make minute 25 the absolute equipment or skill progression ceiling.

Support:

### Over-Enhancement

Additional equipment enhancement tiers beyond the standard Expedition range.

### Advanced Evolution

New evolution stages for compatible equipment.

### Apex Evolution

Rare advanced transformations intended for extended Endless progression.

### Advanced Mutation Fusion

Additional fusion components and specialized biological recipes.

### Advanced Skill Nodes

Additional temporary progression opportunities.

### Advanced Resonance

Higher milestones or additional behaviors for compatible Resonance families.

### Continued Item Stacking

Passive items continue accumulating according to their stacking rules.

### Summon Evolution

Compatible summons may gain advanced forms.

### Advanced Corrupted Items

Higher-risk, higher-reward opportunities.

Example weapon progression:

- Assault Rifle.
- Storm Rifle.
- Thunderstorm Rifle.
- Apex Stormbringer.

Example armor progression:

- Combat Vest.
- Storm Armor.
- Thunderstorm Armor.
- Apex Storm Fortress.

Example summon progression:

- Combat Drone.
- Tesla Drone.
- Tesla Swarm.
- Storm Carrier.

Do not require every equipment category to have unlimited handcrafted evolution forms.

After authored evolution stages are exhausted, use controlled numerical enhancement, advanced modifiers, and existing behavior expansion rules.

---

## 28. ENDLESS ECONOMY AND REWARD FLOW

Continue providing meaningful in-run rewards during Endless Warfare.

Potential reward sources:

- Regular zombie kills.
- Elite kills.
- Alpha kills.
- Boss kills.
- Apex kills.
- Supply drops.
- Friendly military events.
- Mutation discoveries.
- Temporary workshops.
- Battlefield contracts.
- High-risk caches.
- Endless milestones.

Maintain access to:

- Experience.
- Skill points where appropriate.
- Scrap.
- Passive items.
- Equipment.
- Mutation parts.
- Fusion components.
- Enhancement opportunities.
- Evolution opportunities.
- Temporary recovery.
- Military support.

Do not require players to leave the final battlefield to continue crafting or upgrading.

Use compatible temporary workshops, supply deliveries, field equipment, and existing crafting interfaces.

Provide short, bounded opportunities for build management without repeatedly stopping the continuous battlefield experience.

Avoid overwhelming the battlefield with thousands of persistent loot objects.

Use appropriate loot aggregation, pickup rules, expiration rules, and resource collection systems.

---

## 29. ENDLESS EXTRACTION AND RUN TERMINATION

The player should be able to continue Endless Warfare until death or a voluntary decision to end the run.

Support voluntary extraction opportunities during Endless Warfare.

Recommended behavior:

- The player requests extraction.
- A clearly communicated extraction opportunity is prepared.
- The player survives the required final extraction conditions.
- Successful extraction ends the run.

Do not force the player to survive an excessively long additional encounter simply to stop playing.

Exact extraction geometry and event implementation will be finalized in the dedicated world and event Master Prompt.

If the player dies during Endless Warfare:

- End the current run.
- Record the Endless result.
- Preserve the previously recorded Expedition victory.
- Calculate earned meta rewards.
- Save relevant discoveries and achievements.
- Reset all temporary combat progression.
- Return to Headquarters.

Death during Endless must not retroactively convert a completed Expedition into a failed Expedition.

Do not allow repeated reward claims from the same victory or milestone.

---

## 30. ENDLESS PERFORMANCE AND ENTITY MANAGEMENT

Endless Warfare must remain stable over extended play sessions.

Implement appropriate runtime safeguards:

- Active enemy population budgets.
- Boss concurrency budgets.
- Elite concurrency budgets.
- Friendly unit population budgets.
- Summon population budgets.
- Projectile budgets.
- Event concurrency budgets.
- Spatial partitioning.
- Object pooling.
- Shared navigation where appropriate.
- Simplified distant entity updates.
- AI update scheduling.
- Spawn queue management.
- Corpse cleanup.
- Loot aggregation.
- Expired effect cleanup.
- Environmental effect limits.
- Destruction state management.
- Memory usage monitoring.
- Audio concurrency control.
- Visual effect prioritization.

When active population limits are reached, increase challenge through enemy composition, strength, behavior, reinforcement frequency, and coordinated pressure rather than unlimited simultaneous entities.

Do not allow extended Endless sessions to cause uncontrolled memory growth.

Preserve meaningful battlefield state.

Avoid unnecessary persistent simulation of inactive or irrelevant objects.

Reuse performance safeguards established in Master Prompt 07.

---

## 31. ACHIEVEMENT AND CHALLENGE SYSTEM

Achievements and challenges should encourage exploration of existing gameplay systems.

Do not create separate challenge modes.

All gameplay achievements should be achievable within the primary Expedition experience and its Endless continuation.

Initial challenge catalog:

1. First Flight — complete the first Expedition.
2. Last Survivor — complete an Expedition without recruited allies.
3. War Machine — complete a mechanical-focused build.
4. Thunder God — achieve advanced Electric Resonance.
5. Living Fortress — win with evolved armor.
6. Hive Commander — develop a biological summon build.
7. No Retreat — survive a high-risk extraction.
8. Rescue Hero — rescue multiple friendly units.
9. Mutation Hunter — discover multiple mutation types.
10. Alpha Slayer — defeat different boss families.
11. Perfect Extraction — complete extraction without health loss.
12. One Gun Army — complete an Expedition with one primary weapon.
13. Glass Legend — complete a Glass Cannon Expedition.
14. Chain Reaction — achieve a significant proc milestone.
15. Iron Wall — achieve a defensive milestone.
16. Field Surgeon — achieve a friendly recovery milestone.
17. Air Superiority — use military air support effectively.
18. Endless Veteran — reach an Endless milestone.
19. Nightmare Survivor — complete Danger 10.
20. Master of All — complete an Expedition with every class.

Additional Endless-oriented achievements:

21. Last Line of Defense.
22. Unbroken.
23. Endless Commander.
24. Apex Slayer.
25. Battlefield Legend.
26. Against All Odds.
27. Walking Arsenal.
28. Biological Catastrophe.
29. Mechanical Apocalypse.
30. The Final Stand.

Use configurable achievement conditions and reward definitions.

Achievements may unlock:

- Classes.
- Blueprints.
- Cosmetics.
- Titles.
- Mutation recipes.
- Evolution recipes.
- Operation modifiers.
- Secret content.

---

## 32. COMPLETION MARKS

Maintain a completion board for every class.

Potential completion categories:

- First Expedition victory.
- Danger Level milestones.
- Maximum unlocked Danger completion.
- Endless tier milestones.
- Boss family completion.
- Apex boss completion.
- Class-specific challenges.
- Major build milestones.
- Special achievement conditions.

Completion marks provide long-term goals without creating permanent combat power.

Allow future content additions to extend the completion board.

Do not invalidate previously earned completion marks when new content is added.

---

## 33. COLLECTION AND CODEX SYSTEM

Track discovered content across all major gameplay systems.

Codex categories should include:

- Classes.
- Class specializations.
- Weapons.
- Equipment.
- Passive items.
- Corrupted items.
- Mutation parts.
- Fusion mutations.
- Evolution forms.
- Summons.
- Friendly military units.
- Military support.
- Standard zombies.
- Special Infected.
- Elite Infected.
- Elite modifiers.
- Alpha Infected.
- Apex Infected.
- Bosses.
- Boss variants.
- Horde patterns.
- Extraction encounters.
- Battlefield events.
- Environmental materials.
- Status effects.
- Elemental reactions.
- Resonance families.
- Hybrid synergies.
- Buildings.
- Points of interest.
- Secret discoveries.

Codex entries may reveal:

- Basic description.
- Discovered behaviors.
- Known weaknesses.
- Resistance information.
- Related loot.
- Relevant mutations.
- Compatible synergies.
- Discovery conditions.

Undiscovered content may display silhouettes, unknown entries, or limited hints.

Avoid revealing every secret before discovery.

---

## 34. RUN HISTORY AND BUILD ARCHIVE

Record completed and failed runs.

Potential recorded information:

- Run ID.
- Game version.
- Run seed.
- Class.
- Starting loadout.
- Difficulty.
- Operation modifiers.
- Expedition route.
- Expedition completion status.
- Expedition completion time.
- Total run duration.
- Endless duration.
- Highest Endless tier.
- Zombie kills.
- Elite kills.
- Alpha kills.
- Apex kills.
- Boss kills.
- Friendly units rescued.
- Friendly units lost.
- Events completed.
- Equipment acquired.
- Final equipment.
- Enhancement levels.
- Evolution forms.
- Passive item stacks.
- Mutation parts.
- Fusion mutations.
- Skill tree selections.
- Resonance milestones.
- Hybrid synergies.
- Military support usage.
- Damage contribution.
- Healing contribution.
- Damage prevented.
- Cause of death.
- Meta rewards.
- Achievements earned.

Separate player damage, summon damage, status damage, environmental damage, and military support damage where practical.

Support personal records and favorite builds.

Build sharing codes may store a reference configuration.

Build codes must not allow players to import completed builds into normal Expeditions.

Use versioned records and stable content identifiers.

---

## 35. PERSONAL RECORDS

Track relevant records locally.

Examples:

- Fastest Expedition victory.
- Longest Endless survival.
- Highest Endless tier.
- Most zombie kills.
- Most boss kills.
- Highest damage contribution.
- Highest defensive contribution.
- Most friendly units rescued.
- Highest class-specific Endless tier.
- Highest completed Danger Level.

Maintain records per class and appropriate difficulty configuration.

Online leaderboards, multiplayer services, and anti-cheat infrastructure are not required.

Do not introduce a backend dependency for basic progression.

---

## 36. TRAINING AND BUILD TESTING UTILITIES

Provide an optional non-progression testing environment accessible through Headquarters or developer tools.

This is not a separate progression-bearing game mode.

Potential capabilities:

- Test unlocked weapons.
- Test equipment.
- Apply item stacks.
- Select classes.
- Configure skills.
- Test equipment evolution.
- Test mutation fusion.
- Spawn compatible summons.
- Spawn friendly units.
- Spawn zombies.
- Spawn bosses.
- Test elemental reactions.
- Inspect status effects.
- Inspect proc chains.
- Measure damage output.
- Measure defensive effectiveness.
- Test horde pressure.
- Test military support.
- Stress-test Endless scaling.

Testing must not grant:

- Operation Credits.
- Research Samples.
- Achievements.
- Completion marks.
- Normal run records.
- Endless records.
- Persistent unlocks through artificial testing actions.

Reuse existing developer and debug tools where possible.

---

## 37. SECRET CONTENT FRAMEWORK

Support optional discoveries and hidden content.

Potential secret categories:

- Hidden classes.
- Secret bosses.
- Hidden evolution recipes.
- Secret mutation fusion.
- Rare laboratories.
- Unknown radio signals.
- Prototype weapons.
- Experimental equipment.
- Lost military units.
- Classified research archives.
- Apex mutations.
- Rare battlefield events.
- Hidden military support.
- Secret environmental interactions.

Secrets should use existing event, unlock, recipe, encounter, and discovery systems.

Do not create a separate campaign or game mode for secret content.

Avoid excessive reliance on obscure requirements that cannot reasonably be discovered through gameplay.

---

## 38. COSMETIC AND PRESTIGE PROGRESSION

Support cosmetic rewards such as:

- Class skins.
- Weapon skins.
- Armor appearances.
- Turret skins.
- Drone skins.
- Friendly unit appearance variants.
- Dash effects.
- Compatible elimination effects.
- Player titles.
- Profile emblems.
- Victory banners.
- Headquarters decorations.

Prestige may provide recognition for advanced mastery and achievements.

Do not require players to reset their entire account progression.

Cosmetics must not provide hidden combat advantages.

Preserve gameplay readability when applying cosmetic effects.

---

## 39. SAVE SYSTEM AND PERSISTENCE

Implement or extend persistent account saving.

Support:

- Save version.
- Content version.
- Unlocked content IDs.
- Meta currencies.
- Research progression.
- Class mastery.
- Achievements.
- Completion marks.
- Codex discoveries.
- Personal records.
- Run history.
- Cosmetic ownership.
- User preferences.

Save important progression at appropriate checkpoints.

The final Expedition victory should be recorded before the player chooses whether to enter Endless Warfare.

Prevent duplicate rewards through repeated saving, loading, or run termination.

Use atomic or otherwise reliable save operations appropriate to the existing project.

Support save migration when content definitions change.

Handle missing or deprecated content references gracefully.

If suspend-and-resume functionality is supported, preserve the same run identity and prevent repeated reward claims.

Do not require an online account or server connection for basic progression.

---

## 40. SYSTEMS EXPLICITLY EXCLUDED

Do not implement:

- Daily Challenges.
- Weekly Challenges.
- Daily login rewards.
- Login streaks.
- Time-limited progression requirements.
- Separate Endless mode.
- Separate Boss Rush mode.
- Separate Horde Defense mode.
- Separate Rescue mode.
- Separate challenge modes.
- Mandatory online services.
- Multiplayer requirements.
- Permanent unlimited combat stat progression.
- Base building.
- Real-time research timers.
- Persistent equipment inventories from previous runs.
- Auction houses.
- Battle passes.
- Excessive meta currencies.
- Complex survival simulation.

The game should encourage replay through gameplay variety, discovery, build experimentation, mastery, and personal achievements.

Do not rely on artificial retention pressure.

---

## 41. DATA-DRIVEN DEFINITIONS

Create or extend reusable definitions for:

- MetaCurrencyDefinition.
- UnlockDefinition.
- ClassMasteryDefinition.
- StartingLoadoutDefinition.
- ResearchNodeDefinition.
- BlueprintDefinition.
- DiscoveryDefinition.
- LootFocusDefinition.
- DangerLevelDefinition.
- OperationModifierDefinition.
- EndlessTierDefinition.
- EndlessScalingProfile.
- HordePatternDefinition.
- BossInvasionDefinition.
- FriendlyReinforcementDefinition.
- MilitaryInterventionDefinition.
- BattlefieldEventDefinition.
- EventSchedulingProfile.
- AchievementDefinition.
- CompletionMarkDefinition.
- CodexEntryDefinition.
- CosmeticDefinition.
- PersonalRecordDefinition.
- RunHistoryRecord.

Follow existing project naming and architecture conventions.

Avoid introducing redundant definitions when an existing system can be extended.

Support future content expansion without requiring unrelated code changes.

---

## 42. GAMEPLAY AND REPLAYABILITY REQUIREMENTS

The completed systems must create three interconnected gameplay loops.

### Micro Loop

Combat → Kill → Loot → Proc → Immediate Reward.

### Run Loop

Explore → Fight → Develop Build → Craft → Evolve → Survive Extraction → Defeat Boss.

### Meta Loop

Discover → Unlock → Experiment → Master → Replay.

Endless Warfare extends the Run Loop:

Victory → Stay & Fight → Escalating Invasion → Battlefield Events → Advanced Build Progression → Further Escalation → Extract or Die.

Every loop should reinforce the others.

The player should want to begin another run because they have discovered new possibilities, not because the game requires repetitive grinding.

---

## 43. IMPLEMENTATION REQUIREMENTS

Inspect existing project systems before making changes.

Implement the approved design using reusable, data-driven architecture.

Preserve the complete approved content catalog.

Reuse:

- Existing enemy AI.
- Existing bosses.
- Existing directional horde systems.
- Existing military support.
- Existing class systems.
- Existing summon systems.
- Existing crafting systems.
- Existing combat effects.
- Existing mutation systems.
- Existing event frameworks.
- Existing save systems.

Do not create a separate combat engine for Endless Warfare.

Do not duplicate the Expedition game mode.

Implement Endless as a state transition within the existing run lifecycle.

The exact map layouts, building designs, environmental objects, point-of-interest placement, and detailed event implementations will be addressed in the next dedicated Master Prompt.

Prepare appropriate interfaces and data compatibility without prematurely locking those decisions.

---

## 44. ACCEPTANCE CRITERIA

The implementation is successful when:

- The game has one primary playable mode.
- Standard Expeditions target approximately 20–30 minutes.
- Every run follows full roguelite reset rules.
- Persistent progression expands gameplay options.
- Classes support individual mastery.
- Blueprints and discoveries persist correctly.
- Difficulty and operation modifiers work within the same mode.
- Final boss defeat records an Expedition victory.
- Players can extract after victory.
- Players can remain on the same battlefield after victory.
- Endless preserves the existing build.
- Zombie hordes continue attacking from multiple directions.
- Enemy strength and encounter complexity escalate.
- Bosses continue appearing.
- Multiple bosses can coexist within appropriate limits.
- Friendly military forces participate in the battlefield.
- Military support continues arriving through eligible events.
- Dynamic events continue occurring.
- Players can continue enhancing and evolving their builds.
- Endless death does not invalidate the Expedition victory.
- Voluntary Endless extraction is supported.
- Extended sessions remain stable.
- Achievements, Codex, and run records persist correctly.
- Daily and weekly content is absent.
- No separate Endless mode is created.
- No unnecessary backend dependency is introduced.

Provide an implementation report containing:

- Completed systems.
- Existing systems reused.
- Data definitions added.
- Functional content.
- Content awaiting dependencies.
- Save compatibility changes.
- Runtime tests.
- Endless stress tests.
- Known limitations.
- Performance concerns.
- Remaining balancing decisions.

Do not claim that untested or incomplete systems are fully implemented.

END OF MASTER PROMPT 08.
