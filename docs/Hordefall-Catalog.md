# Hordefall Protocol • Đối chiếu danh mục

Tạo lại bằng `node qa/catalog-report.cjs`. Mã bắt đầu từ 0 theo thứ tự dữ liệu trong game. Cột mục tiêu lấy nguyên văn ngắn từ tài liệu thiết kế của dự án. Cột triển khai cho biết hành vi hoặc hình mẫu dùng chung. Việc có tên trong bảng chưa chứng minh độ hoàn thiện của hình ảnh, phần thưởng hay cân bằng. Xem [phạm vi chạy thử](Hordefall-Protocol-1.9.md).

Bảng ghi các nội dung có thể đối chiếu tự động. Các loại vật liệu, đạo cụ và địa điểm còn chờ đối chiếu thủ công được liệt kê trong báo cáo.

## Kẻ địch

| Mã | Tên | Mục tiêu | Thân và biến thể gốc |
| --- | --- | --- | --- |
| 0 | Walker | Standard pursuing infected | 1 / WALKER |
| 1 | Shambler | Slow infected with greater durability | 2 / WALKER |
| 2 | Crawler | Low-profile crawling infected | 1 / DRAGGER |
| 3 | Infected Civilian | Common infected with varied appearances | 4 / WALKER |
| 4 | Infected Worker | Increased impact resistance | 2 / ROAD CREW |
| 5 | Infected Soldier | Light military protection | 2 / RIOT |
| 6 | Infected Police | Protective equipment | 4 / SHEDDER |
| 7 | Infected Prisoner | Aggressive close-range infected | 3 / WALKER |
| 8 | Dormant Infected | Initially inactive until disturbed | 1 / DORMANT |
| 9 | Starved Infected | Fragile but aggressive infected | 3 / HOPPER |
| 10 | Runner | Fast pursuit | 3 / WALKER |
| 11 | Sprinter | Temporary movement acceleration | 3 / WALKER |
| 12 | Leaper | Telegraphed jumping attack | 3 / LEAPER |
| 13 | Stalker | Flanking and indirect approach | 3 / BLACKOUT |
| 14 | Pouncer | Rapid lunging attack | 3 / VAULTER |
| 15 | Burrower | Repositions underground | 3 / BURROWER |
| 16 | Wall Crawler | Traverses compatible obstacles | 4 / WEAVER |
| 17 | Night Hunter | More aggressive under specific environmental conditions | 3 / TETHER |
| 18 | Ripper | Repeated close-range attacks | 3 / SICKLE |
| 19 | Apex Hunter | Advanced pursuit and attack combinations | 3 / VAULTER |
| 20 | Brute | High health and heavy melee | 6 / WALKER |
| 21 | Riot Zombie | Frontal shield protection | 6 / RIOT |
| 22 | Juggernaut | Heavy armor and impact resistance | 6 / SHEDDER |
| 23 | Crusher | Destroys barricades and weak structures | 6 / FOURFOLD |
| 24 | Charger | Telegraphed charge attack | 6 / LEAPER |
| 25 | Armored Soldier | Destructible protective armor | 6 / ROAD CREW |
| 26 | Bone Guard | Biological armor | 6 / BONE GUARD |
| 27 | Hammer Mutant | Powerful ground impacts | 6 / FOURFOLD |
| 28 | Siege Infected | Prioritizes defensive structures when appropriate | 6 / WELDER |
| 29 | Titan Spawn | Large advanced heavy infected | 6 / BONE GUARD |
| 30 | Spitter | Acid projectile attacks | 5 / WALKER |
| 31 | Webber | Slowing biological projectiles | 4 / TONGUE |
| 32 | Needle Infected | Biological projectile bursts | 4 / HEMLOCK |
| 33 | Acid Lobber | Arcing corrosive projectiles | 5 / ACID TOAD |
| 34 | Electrician | Electrical attacks | 5 / ELECTRICIAN |
| 35 | Disruptor | Temporary mechanical interference | 4 / BLACKOUT |
| 36 | Screech Hunter | Directional staggering sound attack | 4 / SIREN |
| 37 | Frost Spitter | Cold and slowing projectiles | 5 / WALKER |
| 38 | Flame Spitter | Biological incendiary attacks | 5 / WELDER |
| 39 | Bone Shooter | Piercing bone projectiles | 4 / HEMLOCK |
| 40 | Bloater | Explodes on death or proximity | 2 / BLOATER |
| 41 | Plague Carrier | Creates toxic areas | 1 / BROOD |
| 42 | Fire Carrier | Spreads burning hazards | 1 / WELDER |
| 43 | Acid Carrier | Leaves corrosive material | 5 / BLOATER |
| 44 | Volatile Infected | Unstable explosive mutation | 1 / BOMBER |
| 45 | Spore Carrier | Releases biological spores | 4 / BLOATER |
| 46 | Shock Carrier | Periodic electrical discharge | 1 / ELECTRICIAN |
| 47 | Frost Carrier | Creates slowing areas | 2 / TETHER |
| 48 | Parasite Host | Releases limited parasites | 4 / BROOD |
| 49 | Gasbag | Expanding temporary hazardous cloud | 6 / BLOATER |
| 50 | Screamer | Attracts nearby infected | 4 / SIREN |
| 51 | Commander Infected | Strengthens nearby infected | 4 / PACK LEADER |
| 52 | Shield Carrier | Protects nearby infected | 2 / RIOT |
| 53 | Regenerator | Restores infected health | 2 / MEDIC |
| 54 | Brood Mother | Produces limited additional infected | 6 / BROOD |
| 55 | Beacon Infected | Attracts Horde groups | 4 / BLACKOUT |
| 56 | War Howler | Temporarily accelerates nearby infected | 4 / PACK LEADER |
| 57 | Bone Weaver | Provides biological armor | 2 / BONE GUARD |
| 58 | Parasite Shepherd | Coordinates biological minions | 4 / MEDIC |
| 59 | Hive Node | Stationary infected support organism | 6 / BROOD |
| 60 | Chimera | Combines multiple biological behaviors | 4 / WEAVER |
| 61 | Mimic | Appears inactive before attacking | 2 / DORMANT |
| 62 | Berserk Mutant | Becomes aggressive after losing health | 3 / SHEDDER |
| 63 | Flesh Shifter | Changes attack profile | 3 / TETHER |
| 64 | Bone Golem | Heavy biological protection | 6 / BONE GUARD |
| 65 | Leech Mutant | Recovers health through successful attacks | 4 / TONGUE |
| 66 | Gravity Mutant | Creates localized pulling effects | 4 / TONGUE |
| 67 | Phase Mutant | Performs telegraphed short repositioning | 3 / BURROWER |
| 68 | Splitter | Produces limited smaller infected on death | 2 / BROOD |
| 69 | Devourer Spawn | Absorbs eligible nearby infected | 6 / SICKLE |
| 70 | Tesla Mutant | Advanced electrical attacks | 5 / ELECTRICIAN |
| 71 | Cryogenic Mutant | Advanced cold effects | 4 / TETHER |
| 72 | Inferno Mutant | Advanced fire attacks | 5 / WELDER |
| 73 | Corrosion Mutant | Advanced acid effects | 5 / ACID TOAD |
| 74 | Blood Mutant | Bleeding and recovery interactions | 3 / HEMLOCK |
| 75 | Symbiote | Multiple biological support effects | 4 / MEDIC |
| 76 | Bio-Mechanical Infected | Integrated mechanical components | 6 / ROAD CREW |
| 77 | Apex Guardian | Protects advanced infected | 6 / RIOT |
| 78 | Apex Reaper | High-threat pursuit and execution attacks | 3 / SICKLE |
| 79 | Proto-Alpha | Advanced elite with boss-like abilities | 6 / FOURFOLD |

## Boss

| Mã | Tên | Mục tiêu | Mẫu gốc và vòng đòn theo pha |
| --- | --- | --- | --- |
| 0 | The Behemoth | Destroys structures and opens Horde routes | THE GATOR · charge → slam → breach |
| 1 | The Warden | Directional armor and destructible shield | THE WARDEN · bash → guard → charge |
| 2 | The Butcher | Repeated sweeping melee and bleeding | THE BUTCHER · sweep → charge → bleed |
| 3 | The Colossus | Large body with multiple weak points | BELL RINGER · slam → wave → crush |
| 4 | Bone Titan | Regenerating biological armor | BELL RINGER · shell → slam → charge |
| 5 | The Crusher King | Prioritizes structures and defensive positions | THE GATOR · siege → crush → breach |
| 6 | The Juggernaut Alpha | Heavy charges and impact resistance | THE BUTCHER · charge → wave → rush |
| 7 | The Executioner | Powerful telegraphed close-range attacks | THE BUTCHER · execute → rush → crush |
| 8 | Fuel King | Ignition and fuel-related reactions | FUEL KING · fuel → ignite → inferno |
| 9 | Storm Tyrant | Electrical fields and temporary disruption | THE CRANE · bolt → shock → emp |
| 10 | Plague Lord | Toxic area control | PATIENT ZERO · acid → spore → plague |
| 11 | Frost Monarch | Cold zones and temporary freezing | PATIENT ZERO · frost → hail → freeze |
| 12 | Corrosion Emperor | Acid hazards and armor corrosion | HIVE MOTHER · corrode → acid → corrode |
| 13 | Inferno Beast | Persistent fire zones | FUEL KING · inferno → ignite → fuel |
| 14 | Thunder Colossus | Large electrical shockwaves | THE CRANE · shock → wave → emp |
| 15 | Volatile Alpha | Controlled explosive chain reactions | FUEL KING · chain → crush → chain |
| 16 | Hive Mother | Creates infected nests | HIVE MOTHER · nest → acid → brood |
| 17 | Parasite Queen | Releases biological parasites | HIVE MOTHER · parasite → leap → nest |
| 18 | The Devourer | Consumes infected for limited recovery | PATIENT ZERO · feed → sweep → charge |
| 19 | Flesh Architect | Creates biological obstacles and organisms | HIVE MOTHER · wall → brood → nest |
| 20 | Blood Matriarch | Bleeding and recovery interactions | PATIENT ZERO · bleed → drain → sweep |
| 21 | Spore Titan | Expanding spore hazards | HIVE MOTHER · spore → plague → acid |
| 22 | Symbiote Prime | Multiple connected biological components | BELL RINGER · link → drain → shell |
| 23 | The Brood King | Coordinates limited infected offspring | HIVE MOTHER · brood → rally → parasite |
| 24 | Apex Predator | Rapid pursuit and leap attacks | THE TWINS · leap → sweep → rush |
| 25 | The Burrower | Telegraphed underground repositioning | PATIENT ZERO · burrow → breach → ambush |
| 26 | The Ripper | Aggressive repeated attack patterns | THE BUTCHER · rush → bleed → leap |
| 27 | Night Stalker | Ambush and temporary concealment | THE TWINS · cloak → ambush → sweep |
| 28 | Phantom Alpha | Short telegraphed repositioning | THE TWINS · blink → shock → ambush |
| 29 | The Pursuer | Sustained pursuit and charge combinations | THE BUTCHER · charge → rush → leap |
| 30 | The Screamer King | Calls and strengthens Horde groups | THE CRANE · call → rally → surge |
| 31 | The Hive Commander | Coordinates infected support units | HIVE MOTHER · reinforce → link → rally |
| 32 | The Warbringer | Heavy battlefield pressure and shockwaves | THE CRANE · wave → crush → chain |
| 33 | The Siege Master | Directs infected toward defensive objectives | THE GATOR · siege → reinforce → breach |
| 34 | The Guardian Alpha | Protects nearby infected | THE WARDEN · guard → link → shell |
| 35 | The Signal Eater | Temporarily interferes with extraction systems | THE CRANE · jam → bolt → emp |
| 36 | Chimera Alpha | Changes biological ability sets between phases | THE MASS · sweep → leap / acid → spore → nest / blink → bleed → rush |
| 37 | Patient Zero | Multiple advanced mutation phases | THE MASS · charge → wave / parasite → acid → brood / rush → parasite → wave |
| 38 | The Origin | Controls interconnected infected organisms | HIVE MOTHER · link → nest / drain → brood → wall / reinforce → link → spore |
| 39 | Apex Omega | Advanced modular boss with compatible mutation configurations | THE MASS · charge → crush / bolt → leap → wave / emp → breach → parasite |

## Bầy

| Mã | Tên | Mục tiêu | Mã địch trong nhóm ưu tiên |
| --- | --- | --- | --- |
| 0 | Standard Horde | Large common infected population | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 |
| 1 | Rush Horde | Fast pursuit enemies | 10, 11, 12, 13, 14, 17 |
| 2 | Siege Horde | Structure-breaking infected | 23, 27, 28, 24 |
| 3 | Armored Horde | Heavy protective enemies | 21, 22, 25, 5, 6 |
| 4 | Toxic Horde | Poison and acid hazards | 30, 33, 40, 41, 43, 49 |
| 5 | Flanking Horde | Multiple approach directions | 10, 13, 15, 16, 17 |
| 6 | Screamer Horde | Reinforcement-support enemies | 36, 50, 55 |
| 7 | Mutant Horde | Advanced biological infected | 60, 61, 62, 63, 64, 65, 66, 67, 68, 69 |
| 8 | Elite Horde | Increased Elite presence | 19, 20, 35, 56 |
| 9 | Mixed Horde | Balanced role composition | 1, 11, 30, 18, 39 |
| 10 | Mega Horde | Large-scale high-pressure encounter | 1, 9, 10, 2 |
| 11 | Burning Horde | Fire hazards and volatile infected | 38, 42, 44, 72 |
| 12 | Electric Horde | Electrical attacks and interference | 34, 46, 70, 76 |
| 13 | Frozen Horde | Cold and movement disruption | 37, 47, 71 |
| 14 | Parasite Horde | Biological propagation | 45, 48, 54, 58, 59, 75 |
| 15 | Bone Legion | Bone armor and heavy impact | 26, 39, 57, 64 |
| 16 | Burrowing Horde | Telegraphed underground arrivals | 15, 16, 67 |
| 17 | Commander Horde | Support-heavy infected composition | 51, 52, 53, 56, 57 |
| 18 | Apex Horde | Advanced mutant composition | 19, 29, 73, 74, 77, 78, 79 |
| 19 | Endless Horde | Configurable high-tier mixed composition | 24, 31, 32, 35, 40, 54, 60, 70, 79 |

## Sự kiện

| Mã | Tên | Mục tiêu | Nhóm xử lý |
| --- | --- | --- | --- |
| 0 | Hold the Line | Help soldiers defend a position against an incoming horde. | Phòng thủ |
| 1 | Distress Signal | Rescue soldiers surrounded by zombies. | Giải cứu |
| 2 | Lost Patrol | Locate and assist an isolated patrol. | Giải cứu |
| 3 | Reinforcement Arrival | Friendly troops enter the battlefield and establish a temporary position. | Tiếp tế |
| 4 | Last Soldier | Rescue a surviving soldier. | Giải cứu |
| 5 | Combat Medic | Protect a medical team and receive recovery support. | Phòng thủ |
| 6 | Field Engineer | Protect an engineer while a device is repaired. | Phòng thủ |
| 7 | Sniper Nest | Assist a friendly sniper position. | Phòng thủ |
| 8 | Friendly Convoy | Protect a moving military convoy over a short route. | Hộ tống |
| 9 | Overrun Outpost | Eliminate zombies occupying a former friendly position. | Phòng thủ |
| 10 | Emergency Barricade | Protect soldiers while temporary defenses are deployed. | Phòng thủ |
| 11 | Turret Crew | Assist soldiers operating a defensive turret. | Phòng thủ |
| 12 | Drone Recovery | Recover a damaged friendly drone. | Giải cứu |
| 13 | Special Forces | Temporary elite military intervention. | Tiếp tế |
| 14 | Armored Reinforcement | An armored vehicle arrives and provides combat support. | Tiếp tế |
| 15 | Falling Back | Assist retreating soldiers. | Phòng thủ |
| 16 | Supply Drop | Aircraft delivers visible loot crates. | Tiếp tế |
| 17 | Gunship Support | A helicopter arrives, attacks enemies temporarily, and leaves. | Tiếp tế |
| 18 | Airstrike Request | A temporary marked support attack damages enemies in a clearly indicated area. | Tiếp tế |
| 19 | Emergency Evac | A helicopter extracts rescued NPCs. | Tiếp tế |
| 20 | Air Recon | Temporary reconnaissance reveals enemies or POIs. | Tiếp tế |
| 21 | Downed Aircraft | Recover supplies from an aircraft wreck. | Giải cứu |
| 22 | Hot Landing Zone | Clear enemies around a temporary helicopter landing area. | Phòng thủ |
| 23 | Emergency Airdrop | Emergency supplies arrive during intense combat. | Tiếp tế |
| 24 | Drone Strike | Temporary military drone attack. | Tiếp tế |
| 25 | Air Superiority | A rare, powerful, time-limited air support event. | Tiếp tế |
| 26 | Alpha Hunt | Defeat an Alpha enemy. | Săn địch |
| 27 | Apex Breach | An Apex enemy enters and attacks a defensive position. | Săn địch |
| 28 | Elite Pack | A group of elite infected appears. | Săn địch |
| 29 | Horde Migration | A horde moves through a battlefield sector. | Săn địch |
| 30 | Nest Awakening | A dormant zombie nest becomes active. | Săn địch |
| 31 | Mutant Escape | A special infected escapes containment. | Săn địch |
| 32 | Boss Invasion | An additional boss enters the battlefield. | Săn địch |
| 33 | Double Alpha | Two Alpha enemies appear. | Săn địch |
| 34 | Predator Hunt | A specialized infected actively pursues the player. | Săn địch |
| 35 | Armored Swarm | A group of armored infected attacks. | Săn địch |
| 36 | Screamer Alert | A Screamer attracts additional infected. | Săn địch |
| 37 | Biological Outbreak | Biological infected appear around a contaminated location. | Săn địch |
| 38 | Parasite Infestation | Parasite-related enemies invade a sector. | Săn địch |
| 39 | Infected Siege | Zombies attack a building or defensive position. | Phòng thủ |
| 40 | Catastrophic Horde | A major multi-directional invasion. | Săn địch |
| 41 | Multi-Boss Assault | Multiple compatible bosses enter the battlefield. | Săn địch |
| 42 | Hidden Cache | A discoverable reward cache becomes available. | Tiếp tế |
| 43 | Abandoned Armory | A military weapon cache becomes accessible. | Tiếp tế |
| 44 | Experimental Drop | Experimental equipment arrives. | Tiếp tế |
| 45 | Black Market Trader | A temporary trader appears. | Tiếp tế |
| 46 | Lost Supplies | Recover scattered supplies. | Tiếp tế |
| 47 | Emergency Workshop | A temporary crafting station becomes available. | Tiếp tế |
| 48 | Advanced Evolution Station | A rare evolution opportunity appears. | Tiếp tế |
| 49 | Mutation Cache | Collect mutation resources. | Tiếp tế |
| 50 | Research Discovery | Discover research or blueprint rewards. | Tiếp tế |
| 51 | Classified Archive | Recover valuable intelligence. | Tiếp tế |
| 52 | Corrupted Cache | Choose a powerful reward with a trade-off. | Tiếp tế |
| 53 | Prototype Recovery | Recover prototype equipment. | Tiếp tế |
| 54 | Power Failure | Local devices lose power. | Sửa chữa |
| 55 | Restore the Grid | Restore a local power group. | Sửa chữa |
| 56 | Fuel Leak | A temporary fuel hazard appears. | Cô lập |
| 57 | Chemical Spill | A chemical hazard contaminates an area. | Cô lập |
| 58 | Containment Failure | Contained infected become active. | Cô lập |
| 59 | Structural Collapse | Selected destructible geometry collapses. | Cô lập |
| 60 | Electrical Overload | Electrical hazards activate temporarily. | Sửa chữa |
| 61 | Industrial Accident | Industrial machinery creates a combat hazard. | Cô lập |
| 62 | Floodgate Failure | A local water hazard appears. | Cô lập |
| 63 | Fire Outbreak | A localized fire spreads through eligible objects. | Cô lập |
| 64 | Emergency Shutdown | Disable a dangerous device. | Sửa chữa |
| 65 | Reactor Instability | A temporary energy hazard threatens a sector. | Sửa chữa |
| 66 | Trapped Survivors | Rescue survivors inside a building. | Giải cứu |
| 67 | Survivor Convoy | Protect a small group moving toward safety. | Hộ tống |
| 68 | Injured Survivor | Assist an injured NPC. | Giải cứu |
| 69 | Survivor Shelter | Defend a temporary shelter. | Phòng thủ |
| 70 | Wandering Merchant | A temporary trading opportunity appears. | Tiếp tế |
| 71 | Scientist Rescue | Rescue a scientist and receive research-related rewards. | Giải cứu |
| 72 | Mechanic Rescue | Rescue a mechanic and receive crafting-related rewards. | Giải cứu |
| 73 | Radio Operator | Rescue a communication specialist and unlock temporary support. | Giải cứu |
| 74 | Operation Thunder | Large temporary military intervention. | Săn địch |
| 75 | Apex Experiment | Dangerous experimental infected encounter. | Săn địch |
| 76 | Lost Battalion | Assist a large isolated friendly force. | Phòng thủ |
| 77 | Classified Prototype | Extremely rare prototype reward opportunity. | Tiếp tế |
| 78 | Biological Catastrophe | Multiple biological threats activate. | Săn địch |
| 79 | The Last Offensive | Major temporary battle involving friendly forces, hordes, bosses, and support assets. | Phòng thủ |

## Khu vực

| Mã | Tên | Mục tiêu | Bố cục, số lô phụ và cảnh rút mặc định |
| --- | --- | --- | --- |
| 0 | Dead Suburb | Residential houses, garages, gardens, fences, narrow streets, civilian supplies, basic equipment. | TOLLWAY / 8 / ROAD EXIT |
| 1 | Ground Zero | Downtown streets, abandoned shops, intersections, vehicles, dense zombie populations, multiple attack directions. | TOLLWAY / 8 / EMERGENCY EVAC |
| 2 | Mercy Clinic | Hospital rooms, pharmacies, quarantine areas, biological enemies, healing items, mutations. | MERCY CLINIC / 8 / EMERGENCY EVAC |
| 3 | Dead Mall | Shopping areas, wide corridors, abandoned stores, supply caches, large interior combat spaces. | LAST FILL / 8 / ROAD EXIT |
| 4 | Silent Campus | School buildings, sports fields, classrooms, laboratories, survivor rescue opportunities. | MERCY CLINIC / 8 / MILITARY TRUCK |
| 5 | Lockdown | Prison cells, security gates, guard towers, prison yards, armored infected, defensive positions. | FORT 07 / 8 / APC |
| 6 | Iron Yard | Industrial machinery, workshops, metal objects, magnets, mechanical loot, electrical interactions. | IRON YARD / 8 / RAIL EVAC |
| 7 | Last Fill | Gas stations, fuel storage, fuel trucks, explosive objects, fire hazards. | LAST FILL / 8 / MILITARY TRUCK |
| 8 | Dry Dock | Shipping containers, cranes, warehouses, waterfront routes, narrow combat corridors. | DRY DOCK / 8 / PATROL BOAT |
| 9 | Line Nine | Railway tracks, trains, platforms, cargo storage, long combat lanes. | LINE NINE / 8 / RAIL EVAC |
| 10 | Tollway | Highways, toll booths, abandoned traffic, military roadblocks, vehicle destruction. | TOLLWAY / 8 / ROAD EXIT |
| 11 | Spillway | Water infrastructure, generators, floodgates, electrical hazards, water interactions. | SPILLWAY / 8 / BRIDGE |
| 12 | Black Pine | Forest, crashed helicopter, abandoned camps, introductory survival encounters. | BLACK PINE / 8 / HELICOPTER |
| 13 | Silos | Farmland, grain storage, barns, fields, supply convoys. | THE SILOS / 8 / MILITARY TRUCK |
| 14 | Toxic Marsh | Swamp terrain, contaminated water, wooden structures, biological enemies. | SPILLWAY / 8 / PATROL BOAT |
| 15 | Stone Pit | Quarry, mining machinery, rock formations, open combat, armored enemies. | IRON YARD / 8 / MILITARY TRUCK |
| 16 | White Silence | Snow-covered terrain, frozen surfaces, abandoned facilities, Frost-related enemies. | RELAY 07 / 8 / CONVOY |
| 17 | Ashland | Burned forest, damaged buildings, fire hazards, Fire-related enemies. | THE SILOS / 8 / EMERGENCY EVAC |
| 18 | Relay 07 | Radar stations, communication towers, generators, military intelligence. | RELAY 07 / 8 / CONVOY |
| 19 | Fort Bastion | Military base, defensive walls, barracks, armories, friendly forces. | FORT 07 / 8 / APC |
| 20 | Blacksite | Secret research facilities, experimental equipment, dangerous mutations. | FORT 07 / 8 / BUNKER |
| 21 | Biohazard Lab | Biological laboratories, containment rooms, parasites, biological loot. | MERCY CLINIC / 8 / BUNKER |
| 22 | Reactor Zero | Energy infrastructure, reactors, electrical hazards, experimental technology. | SPILLWAY / 8 / BUNKER |
| 23 | Drone Factory | Mechanical production facilities, drone components, automated defenses. | IRON YARD / 8 / RAIL EVAC |
| 24 | Weapons Depot | Military warehouses, weapons, ammunition storage, explosive objects. | FORT 07 / 8 / CONVOY |
| 25 | Underground Bunker | Enclosed single-level bunker layout, corridors, secure rooms, rare equipment. | LINE NINE / 8 / BUNKER |
| 26 | Quarantine Zone | Failed containment areas, barricades, corrupted loot, mutated infected. | TOLLWAY / 8 / EMERGENCY EVAC |
| 27 | Missile Complex | Large military infrastructure, advanced equipment, high-threat encounters. | FORT 07 / 8 / APC |
| 28 | Hive Territory | Organic structures, zombie nests, parasite colonies, Apex enemies. | DRY DOCK / 8 / APC |
| 29 | Dawn Field | Military evacuation airfield, final boss, large-scale warfare, continuous Endless progression. | DAWN AIRFIELD / 12 / HELICOPTER |

## Công trình

| Mã | Tên | Mục tiêu | Biển hiệu và số cấu hình có lô này |
| --- | --- | --- | --- |
| 0 | Residential House | Basic loot. | HOME / 6 |
| 1 | Apartment | Accessible ground-floor rooms. | FLATS / 2 |
| 2 | Garage | Tools and mechanical items. | GARAGE / 9 |
| 3 | Convenience Store | Supplies. | MART / 5 |
| 4 | Supermarket | Multiple visible loot positions. | MARKET / 3 |
| 5 | Restaurant | Recovery supplies. | DINER / 6 |
| 6 | Office | Intelligence and miscellaneous loot. | OFFICE / 7 |
| 7 | School | Supplies and rescue opportunities. | SCHOOL / 2 |
| 8 | Hotel | Ground-floor exploration. | HOTEL / 3 |
| 9 | Police Station | Weapons and armor. | POLICE / 6 |
| 10 | Pharmacy | Healing items. | RX / 5 |
| 11 | Clinic | Recovery resources. | MEDIC / 6 |
| 12 | Hospital | Biological loot. | SURGERY / 2 |
| 13 | Quarantine Ward | Mutations and infected. | ISOLATE / 8 |
| 14 | Morgue | Biological encounters. | MORGUE / 5 |
| 15 | Workshop | Crafting and enhancement. | REPAIRS / 11 |
| 16 | Warehouse | Equipment and supplies. | STORES / 8 |
| 17 | Factory | Mechanical loot. | WORKS / 3 |
| 18 | Power Station | Electrical interactions. | GRID / 9 |
| 19 | Fuel Depot | Fuel and explosive objects. | FUEL / 9 |
| 20 | Chemical Plant | Poison and Acid hazards. | CHEM / 6 |
| 21 | Recycling Center | Scrap. | SCRAP / 4 |
| 22 | Water Station | Water interactions. | WATER / 10 |
| 23 | Generator Room | Local power control. | GENSET / 14 |
| 24 | Barracks | Friendly infantry. | BUNKS / 7 |
| 25 | Armory | Weapons and equipment. | ARMORY / 6 |
| 26 | Command Center | Military support. | HQ / 7 |
| 27 | Radio Station | Communication. | RADIO / 10 |
| 28 | Guard Tower | Simplified defensive position. | GUARD / 10 |
| 29 | Bunker | Reinforced cover. | VAULT / 8 |
| 30 | Field Hospital | Medical support. | MASH / 8 |
| 31 | Vehicle Hangar | Ground support. | MOTOR / 6 |
| 32 | Aircraft Hangar | Air support. | FLIGHT / 1 |
| 33 | Supply Depot | Military loot. | SUPPLY / 8 |
| 34 | Bio Laboratory | Mutation-related opportunities. | BIO LAB / 5 |
| 35 | Research Facility | Blueprints. | SCIENCE / 5 |
| 36 | Testing Chamber | Experimental loot. | TEST BAY / 4 |
| 37 | Containment Room | Special infected. | SEAL / 6 |
| 38 | Reactor Chamber | Energy technology. | CORE / 2 |
| 39 | Prototype Workshop | Advanced evolution. | R & D / 2 |

## Tháp

| Mã | Tên | Mục tiêu | Vai trò trong đội |
| --- | --- | --- | --- |
| 0 | Machine Gun Turret | General ballistic combat | auto |
| 1 | Heavy Turret | Sustained high-impact combat | heavy |
| 2 | Tesla Turret | Electrical area damage | shock |
| 3 | Rocket Turret | Explosive crowd control | rocket |
| 4 | Flame Turret | Area denial | fire |
| 5 | Cryo Turret | Slowing enemies | frost |
| 6 | Plague Turret | Toxic attacks | toxin |
| 7 | Rail Turret | Precision penetration | rail |
| 8 | Bastion Turret | Durable defensive position | guard |
| 9 | Repair Turret | Mechanical repair support | repair |
| 10 | Medical Turret | Limited recovery support | medic |
| 11 | Shockwave Turret | Stagger and repulsion | push |

## Drone

| Mã | Tên | Mục tiêu | Vai trò trong đội |
| --- | --- | --- | --- |
| 0 | Combat Drone | General combat | auto |
| 1 | Assault Drone | Rapid attacks | rapid |
| 2 | Heavy Drone | Strong sustained damage | heavy |
| 3 | Tesla Drone | Electrical attacks | shock |
| 4 | Plague Drone | Toxic attacks | toxin |
| 5 | Flame Drone | Burning attacks | fire |
| 6 | Cryo Drone | Slowing attacks | frost |
| 7 | Rocket Drone | Explosive support | rocket |
| 8 | Shield Drone | Defensive support | guard |
| 9 | Repair Drone | Mechanical recovery | repair |
| 10 | Medical Drone | Limited player recovery | medic |
| 11 | Scout Drone | Detection | scout |
| 12 | Swarm Drone | Multiple controlled combat units | rapid |
| 13 | Carrier Drone | Advanced support configuration | carrier |

## Đồng đội

| Mã | Tên | Mục tiêu | Vai trò trong đội |
| --- | --- | --- | --- |
| 0 | Rifleman | General combat | auto |
| 1 | Heavy Gunner | Sustained suppression | heavy |
| 2 | Marksman | Priority target elimination | rail |
| 3 | Shotgun Trooper | Close-range defense | close |
| 4 | Medic | Recovery support | medic |
| 5 | Combat Engineer | Mechanical support | repair |
| 6 | Demolition Specialist | Explosive attacks | rocket |
| 7 | Shield Trooper | Defensive positioning | guard |
| 8 | Recon Specialist | Detection and marking | scout |
| 9 | Officer | Friendly coordination | officer |

## Sinh vật

| Mã | Tên | Mục tiêu | Vai trò trong đội |
| --- | --- | --- | --- |
| 0 | Reanimated Walker | Basic melee | claw |
| 1 | Reanimated Runner | Fast melee | pounce |
| 2 | Bone Guardian | Defensive minion | guard |
| 3 | Toxic Infected | Poison attacks | toxin |
| 4 | Shock Infected | Electrical attacks | shock |
| 5 | Heavy Infected | Impact and durability | heavy |
| 6 | Parasite Swarm | Controlled biological attacks | pounce |
| 7 | Bound Alpha | Powerful limited elite minion | alpha |

## Rút quân

| Mã | Tên | Mục tiêu | Tên trên bản đồ |
| --- | --- | --- | --- |
| 0 | Standard Evacuation | Defeat boss and reach extraction | RELAY |
| 1 | Military Defense | Defend military position | GARRISON |
| 2 | Moving Convoy | Escort moving extraction vehicle | ESCORT |
| 3 | Emergency Rescue | Rescue NPC and defeat boss | RESCUE |
| 4 | Air Evacuation | Secure landing area | LANDING |
| 5 | Breakthrough | Defeat boss and break through infected lines | BREACH |
| 6 | Power Failure | Restore extraction machinery | POWER |
| 7 | Last Stand | Survive a high-pressure defensive encounter | HOLD |
| 8 | Bridge Crossing | Secure and cross a contested route | CROSSING |
| 9 | Armored Evacuation | Protect an armored extraction vehicle | ARMOR |
| 10 | Emergency Relocation | Move between compromised extraction positions | FALLBACK |
| 11 | Quarantine Breach | Open containment route and defeat infected guardian | UNSEAL |

## Bộ binh tiếp viện

| Mã | Tên | Vai trò | Vũ khí hiển thị |
| --- | --- | --- | --- |
| 0 | RIFLEMAN | auto | RIFLE |
| 1 | ASSAULT SOLDIER | rapid | TWIN SMG |
| 2 | HEAVY GUNNER | heavy | BELT FED LMG |
| 3 | SHOTGUN TROOPER | close | SHOTGUN |
| 4 | SNIPER | rail | LONGSHOT |
| 5 | GRENADIER | grenadier | GRENADE LAUNCHER |
| 6 | DEMOLITION SOLDIER | rocket | ROCKET TUBE |
| 7 | FLAMETHROWER | fire | FLAMETHROWER |
| 8 | SHIELD TROOPER | guard | REVOLVER |
| 9 | COMBAT MEDIC | medic | BURST CARBINE |
| 10 | COMBAT ENGINEER | repair | NAIL GUN |
| 11 | RADIO OPERATOR | radio | RIFLE |
| 12 | DRONE OPERATOR | pilot | ARC RIFLE |
| 13 | TURRET SPECIALIST | turret | NAIL GUN |
| 14 | RECON SOLDIER | scout | AIR RIFLE |
| 15 | SQUAD LEADER | officer | BURST CARBINE |
| 16 | SPECIAL FORCES | special | RAIL LANCE |
| 17 | HEAVY EXOSUIT | exo | BELT FED LMG |

## Phương tiện yểm trợ trong Endless

Đi theo thứ tự điều động. Trực thăng đổ quân có thể thay xe khi đường bị chặn.

| Mã | Loại | Phương tiện | Thời lượng dự kiến (giây) |
| --- | --- | --- | --- |
| 0 | Mặt đất | TRANSPORT TRUCK | 32 |
| 9 | Trên không | RECON DRONE | 21 |
| 1 | Mặt đất | APC | 38 |
| 8 | Trên không | MEDICAL HELICOPTER | 23 |
| 5 | Mặt đất | COMBAT UGV | 32 |
| 6 | Trên không | TRANSPORT HELICOPTER | 12 |
| 4 | Mặt đất | ARTILLERY VEHICLE | 34 |
| 14 | Trên không | GUNSHIP AIRCRAFT | 24 |
| 3 | Mặt đất | MEDICAL VEHICLE | 31 |
| 11 | Trên không | HEAVY UAV | 22 |
| 2 | Mặt đất | TANK | 32 |
| 7 | Trên không | ATTACK HELICOPTER | 19 |
| 12 | Trên không | CARGO AIRCRAFT | 9 |
| 10 | Trên không | COMBAT DRONE | 23 |
| 13 | Trên không | STRIKE AIRCRAFT | 3.1 |

## Nghiên cứu

Mỗi bậc yêu cầu mở bậc trước cùng nhánh. Mỗi phát hiện chỉ tính một lần trên tài khoản.

| Mã | Nhánh | Lựa chọn | Phát hiện cần có | Mẫu |
| --- | --- | --- | --- | --- |
| 0 | INTELLIGENCE | ROUTE REROLL | — | 3 |
| 1 | BALLISTICS | LONGSHOT | — | 3 |
| 2 | ORDNANCE | GRENADE LAUNCHER | — | 3 |
| 3 | ENGINEERING | ARC RIFLE | — | 3 |
| 4 | BIOTECH | BROOD GUN | — | 3 |
| 5 | FIELD MEDICINE | LEECH CARBINE | — | 3 |
| 6 | INTELLIGENCE | DECOY | 1 BUILDINGS | 3 |
| 7 | BALLISTICS | LEVER ACTION | 1 ELITES | 3 |
| 8 | ORDNANCE | CLAYMORE | 1 EVENTS | 3 |
| 9 | ENGINEERING | TURRET | 2 ITEMS | 3 |
| 10 | BIOTECH | HARPOON | 1 MUTATIONS | 3 |
| 11 | FIELD MEDICINE | EXTINGUISHER | 2 MAPS | 3 |
| 12 | INTELLIGENCE | FLARE | 1 FIELD EVACS | 5 |
| 13 | BALLISTICS | RAIL LANCE | 2 ALPHAS | 5 |
| 14 | ORDNANCE | CLUSTER MORTAR | 3 EVENTS | 5 |
| 15 | ENGINEERING | FORK COIL | 1 EVOLUTIONS | 5 |
| 16 | BIOTECH | SHARD FAN | 4 MUTATIONS | 5 |
| 17 | FIELD MEDICINE | CRYO GUN | 6 ITEMS | 5 |
