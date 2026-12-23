# Hordefall Protocol • Đối chiếu danh mục

Tạo lại bằng `node qa/catalog-report.cjs`. Mã bắt đầu từ 0 theo thứ tự dữ liệu trong game. Cột mục tiêu lấy nguyên văn ngắn từ tài liệu thiết kế của dự án. Cột triển khai cho biết hành vi hoặc hình mẫu dùng chung. Việc có tên trong bảng chưa chứng minh độ hoàn thiện của hình ảnh, phần thưởng hay cân bằng. Xem [phạm vi chạy thử](Hordefall-Protocol-1.12.md).

Bảng ghi các nội dung có thể đối chiếu tự động. Vật liệu và đạo cụ trong bảng áp dụng cho các điểm khám phá ở hai bên đường. Nhà và xe giữ cơ chế phá hủy từng mảng.

## Lớp nhân vật

| Tên | Chiêu cuối | Thử thách từ cấp 10 | Hiệu ứng của 12 nút theo nhánh |
| --- | --- | --- | --- |
| ASSAULT | War Machine | KILLS ×350 | power, reload, duration, freeze, reload_power, speed / ammo, crit, critical, execute, elite, rate |
| ENGINEER | Siege Fortress | TURRET KILLS ×24 | ally, health, cooldown, extra, repair, guard / crit, splash, rate, blast, elite, evolve |
| DRONE OPERATOR | Drone Armada | DRONE KILLS ×24 | ally, duration, cooldown, ally, extra, health / speed, health, power, shock, elite, evolve |
| COMMANDER | Combined Assault | SUPPORT CALLS ×3 | ally, health, cooldown, ally, extra, heal / rate, cooldown, power, splash, supply, evolve |
| JUGGERNAUT | Unbreakable | ARMOR LEVEL ×4 | guard, guard, health, reflect, speed, reflect / shield, close, push, reflect, revive, power |
| MUTANT | Apex Mutation | FUSIONS ×3 | power, heal, poison, cooldown, spread, guard / splash, health, heal, craft, elite, critical |
| SNIPER | Death Sentence | CRITICAL HITS ×45 | crit, crit, critical, pierce, power, mark / range, pierce, rate, speed, elite, execute |
| DEMOLITIONIST | Cataclysm Barrage | ALPHA PARTS BROKEN ×4 | power, radius, blast, power, splash, duration / extra, breach, splash, burn, push, elite |
| MEDIC | Emergency Life Support | RESCUES ×2 | heal, heal, shield, regen, radius, repair / guard, rate, shield, health, revive, cooldown |
| BERSERKER | Blood Frenzy | ELITES ×14 | rate, close, heal, guard, bleed, heal / execute, push, speed, rate, revive, power |
| NECROMANCER | Undead Legion | MINION KILLS ×20 | supply, cooldown, health, ally, extra, ally / ally, elite, health, poison, splash, evolve |
| ALCHEMIST | Chemical Catastrophe | STATUS KILLS ×15 | power, duration, poison, acid, spread, guard / splash, burn, shock, freeze, cooldown, evolve |
| PHANTOM | Phantom Protocol | DODGE ROLLS ×32 | speed, cooldown, crit, speed, dash, decoy / speed, power, crit, pierce, burn, revive |
| TECHNOMANCER | Thunder Dominion | ALPHAS ×3 | duration, power, cooldown, freeze, pierce, shock / splash, shield, reflect, rate, radius, evolve |
| SCAVENGER | Emergency Arsenal | CACHES ×4 | supply, supply, scan, supply, scan, crit / elite, craft, heal, power, craft, shield |
| GAMBLER | Jackpot Protocol | EVENTS ×7 | crit, reroll, guard, crit, supply, supply / revive, poison, power, rate, splash, elite |

## Hiệu ứng kết hợp

| Tên | Điều kiện | Tác dụng |
| --- | --- | --- |
| THUNDER ARMADA | Electric + machine | Machines arc every fourth shot |
| INFERNO PROTOCOL | Fire + impact | Critical hits ignite a small area |
| COLD STORAGE | Toxin + cold | Poisoned targets freeze on critical hits |
| BLOOD DEMON | Blood + medical | Bleeding kills restore 3 HP |
| IRON FORTRESS | Armor + impact | Being struck knocks enemies back |
| DEATHMARK | Precision + speed | Critical hits break 20 extra armor |
| HIVE MASTER | Organic + toxin | Toxic kills repair minions |
| FROZEN FORTRESS | Cold + machine | Machines slow on every fourth shot |

## Biến thể tinh nhuệ

| Mã | Tên | Mục tiêu | Ký hiệu chiến đấu |
| --- | --- | --- | --- |
| 0 | Burning | Creates burning effects | EMBER |
| 1 | Electrified | Periodic electrical discharge | ARC |
| 2 | Toxic | Creates toxic hazards | TOXIC |
| 3 | Frozen | Applies cold and slowing effects | FROST |
| 4 | Corrosive | Applies armor corrosion | ACID |
| 5 | Volatile | Creates controlled elemental reactions | VOLATILE |
| 6 | Bloodbound | Applies bleeding interactions | BLOOD |
| 7 | Sporebound | Releases biological spores | SPORE |
| 8 | Armored | Additional armor | ARMOR |
| 9 | Shielded | Temporary protective barrier | SHIELD |
| 10 | Regenerating | Controlled health regeneration | REGEN |
| 11 | Reflective | Limited damage reflection | MIRROR |
| 12 | Fortified | Increased stagger and impact resistance | FORT |
| 13 | Adaptive | Temporary resistance to repeated damage types | ADAPT |
| 14 | Bonebound | Additional biological armor | BONE |
| 15 | Resilient | Improved resistance to selected status effects | RESIST |
| 16 | Frenzied | Faster attack behavior | FRENZY |
| 17 | Berserk | Increased aggression at low health | RAGE |
| 18 | Vampiric | Recovers health through successful attacks | DRAIN |
| 19 | Explosive | Controlled death explosion | BLAST |
| 20 | Crushing | Increased impact and stagger | CRUSH |
| 21 | Relentless | Reduced attack recovery | HASTE |
| 22 | Predatory | Increased pursuit pressure | HUNTER |
| 23 | Rupturing | Creates secondary attack effects | RUPTURE |
| 24 | Splitting | Produces limited smaller infected | SPLIT |
| 25 | Gravity | Creates localized pulling effects | PULL |
| 26 | Commander | Strengthens nearby infected | LEADER |
| 27 | Summoner | Creates limited reinforcements | BROOD |
| 28 | Disruptive | Temporary mechanical interference | JAM |
| 29 | Phantom | Telegraphed repositioning | PHASE |
| 30 | Parasitic | Applies biological infection effects | LEECH |
| 31 | Apex | Enhances selected core abilities | APEX |

## Kẻ địch

| Mã | Tên | Mục tiêu | Thân, biến thể gốc, nhóm bộ phận và xung bị vô hiệu khi vỡ lõi |
| --- | --- | --- | --- |
| 0 | Walker | Standard pursuing infected | 1 / WALKER · SPARE ARM, TENDON |
| 1 | Shambler | Slow infected with greater durability | 2 / WALKER · SPARE ARM, TENDON |
| 2 | Crawler | Low-profile crawling infected | 1 / DRAGGER · SPARE ARM, TENDON |
| 3 | Infected Civilian | Common infected with varied appearances | 4 / WALKER · SPARE ARM, TENDON |
| 4 | Infected Worker | Increased impact resistance | 2 / ROAD CREW · SPARE ARM, TENDON |
| 5 | Infected Soldier | Light military protection | 2 / RIOT · SPARE ARM, TENDON |
| 6 | Infected Police | Protective equipment | 4 / SHEDDER · SPARE ARM, TENDON |
| 7 | Infected Prisoner | Aggressive close-range infected | 3 / WALKER · SPARE ARM, TENDON |
| 8 | Dormant Infected | Initially inactive until disturbed | 1 / DORMANT · SPARE ARM, TENDON |
| 9 | Starved Infected | Fragile but aggressive infected | 3 / HOPPER · ADRENAL GLAND |
| 10 | Runner | Fast pursuit | 3 / WALKER · HUNTER EYE, TENDON, FANG |
| 11 | Sprinter | Temporary movement acceleration | 3 / WALKER · HUNTER EYE, TENDON, FANG |
| 12 | Leaper | Telegraphed jumping attack | 3 / LEAPER · HUNTER EYE, TENDON, FANG |
| 13 | Stalker | Flanking and indirect approach | 3 / BLACKOUT · HUNTER EYE, TENDON, FANG |
| 14 | Pouncer | Rapid lunging attack | 3 / VAULTER · HUNTER EYE, TENDON, FANG |
| 15 | Burrower | Repositions underground | 3 / BURROWER · HUNTER EYE, TENDON, FANG |
| 16 | Wall Crawler | Traverses compatible obstacles | 4 / WEAVER · HUNTER EYE, TENDON, FANG |
| 17 | Night Hunter | More aggressive under specific environmental conditions | 3 / TETHER · HUNTER EYE, TENDON, FANG |
| 18 | Ripper | Repeated close-range attacks | 3 / SICKLE · HUNTER EYE, TENDON, FANG |
| 19 | Apex Hunter | Advanced pursuit and attack combinations | 3 / VAULTER · CHITIN PLATE, FLAME GLAND, FROST ORGAN, REGEN TISSUE, ADRENAL GLAND, ALPHA BRAIN |
| 20 | Brute | High health and heavy melee | 6 / WALKER · MARROW, SPINE, CHITIN PLATE |
| 21 | Riot Zombie | Frontal shield protection | 6 / RIOT · MARROW, SPINE, CHITIN PLATE |
| 22 | Juggernaut | Heavy armor and impact resistance | 6 / SHEDDER · MARROW, SPINE, CHITIN PLATE |
| 23 | Crusher | Destroys barricades and weak structures | 6 / FOURFOLD · MARROW, SPINE, CHITIN PLATE · PHÁ TƯỜNG |
| 24 | Charger | Telegraphed charge attack | 6 / LEAPER · ADRENAL GLAND |
| 25 | Armored Soldier | Destructible protective armor | 6 / ROAD CREW · MARROW, SPINE, CHITIN PLATE |
| 26 | Bone Guard | Biological armor | 6 / BONE GUARD · MARROW, SPINE, CHITIN PLATE |
| 27 | Hammer Mutant | Powerful ground impacts | 6 / FOURFOLD · MARROW, SPINE, CHITIN PLATE |
| 28 | Siege Infected | Prioritizes defensive structures when appropriate | 6 / WELDER · MARROW, SPINE, CHITIN PLATE · PHÁ TƯỜNG |
| 29 | Titan Spawn | Large advanced heavy infected | 6 / BONE GUARD · CHITIN PLATE, FLAME GLAND, FROST ORGAN, REGEN TISSUE, ADRENAL GLAND, ALPHA BRAIN |
| 30 | Spitter | Acid projectile attacks | 5 / WALKER · BILE SAC, PARASITE CORE |
| 31 | Webber | Slowing biological projectiles | 4 / TONGUE · BILE SAC, PARASITE CORE · KÉO |
| 32 | Needle Infected | Biological projectile bursts | 4 / HEMLOCK · HUNTER EYE, TENDON, FANG |
| 33 | Acid Lobber | Arcing corrosive projectiles | 5 / ACID TOAD · BILE SAC, PARASITE CORE |
| 34 | Electrician | Electrical attacks | 5 / ELECTRICIAN · NERVE · ĐIỆN |
| 35 | Disruptor | Temporary mechanical interference | 4 / BLACKOUT · NERVE |
| 36 | Screech Hunter | Directional staggering sound attack | 4 / SIREN · SCREAMER, LUNG |
| 37 | Frost Spitter | Cold and slowing projectiles | 5 / WALKER · FROST ORGAN · BĂNG |
| 38 | Flame Spitter | Biological incendiary attacks | 5 / WELDER · FLAME GLAND, VOLATILE ORGAN · LỬA |
| 39 | Bone Shooter | Piercing bone projectiles | 4 / HEMLOCK · MARROW, SPINE, CHITIN PLATE · CHẤN ĐỘNG |
| 40 | Bloater | Explodes on death or proximity | 2 / BLOATER · BILE SAC, PARASITE CORE |
| 41 | Plague Carrier | Creates toxic areas | 1 / BROOD · BILE SAC, PARASITE CORE |
| 42 | Fire Carrier | Spreads burning hazards | 1 / WELDER · FLAME GLAND, VOLATILE ORGAN · LỬA |
| 43 | Acid Carrier | Leaves corrosive material | 5 / BLOATER · BILE SAC, PARASITE CORE · AXIT |
| 44 | Volatile Infected | Unstable explosive mutation | 1 / BOMBER · FLAME GLAND, VOLATILE ORGAN |
| 45 | Spore Carrier | Releases biological spores | 4 / BLOATER · BILE SAC, PARASITE CORE · AXIT |
| 46 | Shock Carrier | Periodic electrical discharge | 1 / ELECTRICIAN · NERVE · ĐIỆN |
| 47 | Frost Carrier | Creates slowing areas | 2 / TETHER · FROST ORGAN · BĂNG |
| 48 | Parasite Host | Releases limited parasites | 4 / BROOD · PARASITE CORE, ALPHA BRAIN |
| 49 | Gasbag | Expanding temporary hazardous cloud | 6 / BLOATER · BILE SAC, PARASITE CORE |
| 50 | Screamer | Attracts nearby infected | 4 / SIREN · SCREAMER, LUNG · HỖ TRỢ BẦY |
| 51 | Commander Infected | Strengthens nearby infected | 4 / PACK LEADER · SCREAMER, LUNG · HỖ TRỢ BẦY |
| 52 | Shield Carrier | Protects nearby infected | 2 / RIOT · MARROW, SPINE, CHITIN PLATE · HỖ TRỢ BẦY |
| 53 | Regenerator | Restores infected health | 2 / MEDIC · SECOND HEART, REGEN TISSUE · HỖ TRỢ BẦY |
| 54 | Brood Mother | Produces limited additional infected | 6 / BROOD · PARASITE CORE, ALPHA BRAIN · HỖ TRỢ BẦY |
| 55 | Beacon Infected | Attracts Horde groups | 4 / BLACKOUT · SCREAMER, LUNG · HỖ TRỢ BẦY |
| 56 | War Howler | Temporarily accelerates nearby infected | 4 / PACK LEADER · SCREAMER, LUNG · HỖ TRỢ BẦY |
| 57 | Bone Weaver | Provides biological armor | 2 / BONE GUARD · MARROW, SPINE, CHITIN PLATE · HỖ TRỢ BẦY |
| 58 | Parasite Shepherd | Coordinates biological minions | 4 / MEDIC · PARASITE CORE, ALPHA BRAIN · HỖ TRỢ BẦY |
| 59 | Hive Node | Stationary infected support organism | 6 / BROOD · PARASITE CORE, ALPHA BRAIN · HỖ TRỢ BẦY |
| 60 | Chimera | Combines multiple biological behaviors | 4 / WEAVER · CHITIN PLATE, FLAME GLAND, FROST ORGAN, REGEN TISSUE, ADRENAL GLAND, ALPHA BRAIN |
| 61 | Mimic | Appears inactive before attacking | 2 / DORMANT · HUNTER EYE, TENDON, FANG |
| 62 | Berserk Mutant | Becomes aggressive after losing health | 3 / SHEDDER · ADRENAL GLAND |
| 63 | Flesh Shifter | Changes attack profile | 3 / TETHER · CHITIN PLATE, FLAME GLAND, FROST ORGAN, REGEN TISSUE, ADRENAL GLAND, ALPHA BRAIN |
| 64 | Bone Golem | Heavy biological protection | 6 / BONE GUARD · MARROW, SPINE, CHITIN PLATE |
| 65 | Leech Mutant | Recovers health through successful attacks | 4 / TONGUE · SECOND HEART, REGEN TISSUE |
| 66 | Gravity Mutant | Creates localized pulling effects | 4 / TONGUE · NERVE · KÉO |
| 67 | Phase Mutant | Performs telegraphed short repositioning | 3 / BURROWER · HUNTER EYE, TENDON, FANG |
| 68 | Splitter | Produces limited smaller infected on death | 2 / BROOD · PARASITE CORE, ALPHA BRAIN |
| 69 | Devourer Spawn | Absorbs eligible nearby infected | 6 / SICKLE · PARASITE CORE, ALPHA BRAIN |
| 70 | Tesla Mutant | Advanced electrical attacks | 5 / ELECTRICIAN · NERVE · ĐIỆN |
| 71 | Cryogenic Mutant | Advanced cold effects | 4 / TETHER · FROST ORGAN · BĂNG |
| 72 | Inferno Mutant | Advanced fire attacks | 5 / WELDER · FLAME GLAND, VOLATILE ORGAN · LỬA |
| 73 | Corrosion Mutant | Advanced acid effects | 5 / ACID TOAD · BILE SAC, PARASITE CORE · AXIT |
| 74 | Blood Mutant | Bleeding and recovery interactions | 3 / HEMLOCK · SECOND HEART, REGEN TISSUE · CHẤN ĐỘNG |
| 75 | Symbiote | Multiple biological support effects | 4 / MEDIC · PARASITE CORE, ALPHA BRAIN · HỖ TRỢ BẦY |
| 76 | Bio-Mechanical Infected | Integrated mechanical components | 6 / ROAD CREW · NERVE · ĐIỆN |
| 77 | Apex Guardian | Protects advanced infected | 6 / RIOT · CHITIN PLATE, FLAME GLAND, FROST ORGAN, REGEN TISSUE, ADRENAL GLAND, ALPHA BRAIN |
| 78 | Apex Reaper | High-threat pursuit and execution attacks | 3 / SICKLE · CHITIN PLATE, FLAME GLAND, FROST ORGAN, REGEN TISSUE, ADRENAL GLAND, ALPHA BRAIN |
| 79 | Proto-Alpha | Advanced elite with boss-like abilities | 6 / FOURFOLD · CHITIN PLATE, FLAME GLAND, FROST ORGAN, REGEN TISSUE, ADRENAL GLAND, ALPHA BRAIN · CHẤN ĐỘNG |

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
| 3 | Reinforcement Arrival | Friendly troops enter the battlefield and establish a temporary position. | Tiếp viện |
| 4 | Last Soldier | Rescue a surviving soldier. | Giải cứu |
| 5 | Combat Medic | Protect a medical team and receive recovery support. | Tiếp viện |
| 6 | Field Engineer | Protect an engineer while a device is repaired. | Tiếp viện |
| 7 | Sniper Nest | Assist a friendly sniper position. | Phòng thủ |
| 8 | Friendly Convoy | Protect a moving military convoy over a short route. | Hộ tống |
| 9 | Overrun Outpost | Eliminate zombies occupying a former friendly position. | Phòng thủ |
| 10 | Emergency Barricade | Protect soldiers while temporary defenses are deployed. | Phòng thủ |
| 11 | Turret Crew | Assist soldiers operating a defensive turret. | Phòng thủ |
| 12 | Drone Recovery | Recover a damaged friendly drone. | Thu hồi |
| 13 | Special Forces | Temporary elite military intervention. | Tiếp viện |
| 14 | Armored Reinforcement | An armored vehicle arrives and provides combat support. | Tiếp viện |
| 15 | Falling Back | Assist retreating soldiers. | Sống sót |
| 16 | Supply Drop | Aircraft delivers visible loot crates. | Tiếp tế |
| 17 | Gunship Support | A helicopter arrives, attacks enemies temporarily, and leaves. | Kích hoạt |
| 18 | Airstrike Request | A temporary marked support attack damages enemies in a clearly indicated area. | Kích hoạt |
| 19 | Emergency Evac | A helicopter extracts rescued NPCs. | Kích hoạt |
| 20 | Air Recon | Temporary reconnaissance reveals enemies or POIs. | Kích hoạt |
| 21 | Downed Aircraft | Recover supplies from an aircraft wreck. | Giải cứu |
| 22 | Hot Landing Zone | Clear enemies around a temporary helicopter landing area. | Phòng thủ |
| 23 | Emergency Airdrop | Emergency supplies arrive during intense combat. | Tiếp tế |
| 24 | Drone Strike | Temporary military drone attack. | Kích hoạt |
| 25 | Air Superiority | A rare, powerful, time-limited air support event. | Kích hoạt |
| 26 | Alpha Hunt | Defeat an Alpha enemy. | Săn địch |
| 27 | Apex Breach | An Apex enemy enters and attacks a defensive position. | Săn địch |
| 28 | Elite Pack | A group of elite infected appears. | Săn địch |
| 29 | Horde Migration | A horde moves through a battlefield sector. | Đánh chặn |
| 30 | Nest Awakening | A dormant zombie nest becomes active. | Phá hủy |
| 31 | Mutant Escape | A special infected escapes containment. | Đánh chặn |
| 32 | Boss Invasion | An additional boss enters the battlefield. | Săn địch |
| 33 | Double Alpha | Two Alpha enemies appear. | Săn địch |
| 34 | Predator Hunt | A specialized infected actively pursues the player. | Săn địch |
| 35 | Armored Swarm | A group of armored infected attacks. | Săn địch |
| 36 | Screamer Alert | A Screamer attracts additional infected. | Săn địch |
| 37 | Biological Outbreak | Biological infected appear around a contaminated location. | Sống sót |
| 38 | Parasite Infestation | Parasite-related enemies invade a sector. | Đánh chặn |
| 39 | Infected Siege | Zombies attack a building or defensive position. | Phòng thủ |
| 40 | Catastrophic Horde | A major multi-directional invasion. | Sống sót |
| 41 | Multi-Boss Assault | Multiple compatible bosses enter the battlefield. | Săn địch |
| 42 | Hidden Cache | A discoverable reward cache becomes available. | Tiếp tế |
| 43 | Abandoned Armory | A military weapon cache becomes accessible. | Tiếp tế |
| 44 | Experimental Drop | Experimental equipment arrives. | Tiếp tế |
| 45 | Black Market Trader | A temporary trader appears. | Tiếp tế |
| 46 | Lost Supplies | Recover scattered supplies. | Thu hồi |
| 47 | Emergency Workshop | A temporary crafting station becomes available. | Tiếp tế |
| 48 | Advanced Evolution Station | A rare evolution opportunity appears. | Tiếp tế |
| 49 | Mutation Cache | Collect mutation resources. | Tiếp tế |
| 50 | Research Discovery | Discover research or blueprint rewards. | Thu hồi |
| 51 | Classified Archive | Recover valuable intelligence. | Thu hồi |
| 52 | Corrupted Cache | Choose a powerful reward with a trade-off. | Tiếp tế |
| 53 | Prototype Recovery | Recover prototype equipment. | Thu hồi |
| 54 | Power Failure | Local devices lose power. | Sửa chữa |
| 55 | Restore the Grid | Restore a local power group. | Sửa chữa |
| 56 | Fuel Leak | A temporary fuel hazard appears. | Sửa chữa |
| 57 | Chemical Spill | A chemical hazard contaminates an area. | Kích hoạt |
| 58 | Containment Failure | Contained infected become active. | Sống sót |
| 59 | Structural Collapse | Selected destructible geometry collapses. | Sống sót |
| 60 | Electrical Overload | Electrical hazards activate temporarily. | Sửa chữa |
| 61 | Industrial Accident | Industrial machinery creates a combat hazard. | Sửa chữa |
| 62 | Floodgate Failure | A local water hazard appears. | Sửa chữa |
| 63 | Fire Outbreak | A localized fire spreads through eligible objects. | Kích hoạt |
| 64 | Emergency Shutdown | Disable a dangerous device. | Kích hoạt |
| 65 | Reactor Instability | A temporary energy hazard threatens a sector. | Sửa chữa |
| 66 | Trapped Survivors | Rescue survivors inside a building. | Giải cứu |
| 67 | Survivor Convoy | Protect a small group moving toward safety. | Hộ tống |
| 68 | Injured Survivor | Assist an injured NPC. | Giải cứu |
| 69 | Survivor Shelter | Defend a temporary shelter. | Phòng thủ |
| 70 | Wandering Merchant | A temporary trading opportunity appears. | Tiếp tế |
| 71 | Scientist Rescue | Rescue a scientist and receive research-related rewards. | Giải cứu |
| 72 | Mechanic Rescue | Rescue a mechanic and receive crafting-related rewards. | Giải cứu |
| 73 | Radio Operator | Rescue a communication specialist and unlock temporary support. | Giải cứu |
| 74 | Operation Thunder | Large temporary military intervention. | Tiếp viện |
| 75 | Apex Experiment | Dangerous experimental infected encounter. | Săn địch |
| 76 | Lost Battalion | Assist a large isolated friendly force. | Tiếp viện |
| 77 | Classified Prototype | Extremely rare prototype reward opportunity. | Thu hồi |
| 78 | Biological Catastrophe | Multiple biological threats activate. | Sống sót |
| 79 | The Last Offensive | Major temporary battle involving friendly forces, hordes, bosses, and support assets. | Sống sót |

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

## Ưu tiên trước khi xuất phát

| Chủ đề | Vũ khí | Nội tại | Bộ phận |
| --- | --- | --- | --- |
| BALANCED | — | — | — |
| ELECTRIC | ARC RIFLE, FORK COIL | CAPACITOR, RECOVERY CHIP | NERVE |
| FIRE | FLAMETHROWER, CINDER SIX | JACKETED ROUNDS, LIGHT FRAME | FLAME GLAND |
| FROST | CRYO GUN, FROST BUCK | FAST MAG, RECOVERY CHIP | FROST ORGAN |
| BIOLOGICAL | BROOD GUN, LEECH CARBINE | MED GEL, RECOVERY CHIP | BILE SAC, FANG, PARASITE CORE, ALPHA BRAIN |
| MECHANICAL | NAIL GUN, SAW LAUNCHER, RAIL LANCE | CAPACITOR, FAST MAG | SPARE ARM, SCREAMER, SPINE |
| MILITARY | BURST CARBINE, BELT FED LMG, GRENADE LAUNCHER | JACKETED ROUNDS, KEVLAR | MARROW, TENDON, ADRENAL GLAND |
| DEFENSIVE | AUTO SHOTGUN, SHOTGUN, SONIC CANNON | KEVLAR, MED GEL | SECOND HEART, CHITIN PLATE, REGEN TISSUE |
| PRECISION | REVOLVER, LONGSHOT, AIR RIFLE | OPTICS, LIGHT FRAME | HUNTER EYE, ADRENAL GLAND |
| EXPLOSIVE | GRENADE LAUNCHER, ROCKET TUBE, CLUSTER MORTAR | JACKETED ROUNDS, FAST MAG | LUNG, VOLATILE ORGAN |

## Công trình

| Mã | Tên | Mục tiêu | Biển hiệu, số cấu hình, nội thất và thao tác |
| --- | --- | --- | --- |
| 0 | Residential House | Basic loot. | HOME / 6 · cot + stove · SEARCH PANTRY |
| 1 | Apartment | Accessible ground-floor rooms. | FLATS / 2 · luggage + cot · OPEN LUGGAGE |
| 2 | Garage | Tools and mechanical items. | GARAGE / 9 · tyres + engine · STRIP ENGINE |
| 3 | Convenience Store | Supplies. | MART / 5 · shelf + till · RAID STORE |
| 4 | Supermarket | Multiple visible loot positions. | MARKET / 3 · till + shelf · OPEN RATIONS |
| 5 | Restaurant | Recovery supplies. | DINER / 6 · stove + shelf · TAKE HOT MEAL |
| 6 | Office | Intelligence and miscellaneous loot. | OFFICE / 7 · desk + files · READ DISPATCH |
| 7 | School | Supplies and rescue opportunities. | SCHOOL / 2 · books + desk · OPEN LOCKER |
| 8 | Hotel | Ground-floor exploration. | HOTEL / 3 · luggage + till · SEARCH BAGS |
| 9 | Police Station | Weapons and armor. | POLICE / 6 · files + rifles · POLICE ARMORY |
| 10 | Pharmacy | Healing items. | RX / 5 · drugs + till · TAKE MEDICINE |
| 11 | Clinic | Recovery resources. | MEDIC / 6 · bed + drugs · USE TRAUMA KIT |
| 12 | Hospital | Biological loot. | SURGERY / 2 · bed + monitor · TAKE PLASMA |
| 13 | Quarantine Ward | Mutations and infected. | ISOLATE / 8 · isolation + bed · OPEN QUARANTINE |
| 14 | Morgue | Biological encounters. | MORGUE / 5 · drawers + isolation · SAMPLE TISSUE |
| 15 | Workshop | Crafting and enhancement. | REPAIRS / 11 · vice + tyres · TUNE WEAPON |
| 16 | Warehouse | Equipment and supplies. | STORES / 8 · freight + shelf · OPEN FREIGHT |
| 17 | Factory | Mechanical loot. | WORKS / 3 · press + engine · USE HYDRAULICS |
| 18 | Power Station | Electrical interactions. | GRID / 9 · breaker + coil · INSTALL FUSE |
| 19 | Fuel Depot | Fuel and explosive objects. | FUEL / 9 · fuel + tyres · SIPHON FUEL |
| 20 | Chemical Plant | Poison and Acid hazards. | CHEM / 6 · tank + vials · TAKE REAGENT |
| 21 | Recycling Center | Scrap. | SCRAP / 4 · press + tyres · RECYCLE STEEL |
| 22 | Water Station | Water interactions. | WATER / 10 · pump + tank · OPEN SPRINKLERS |
| 23 | Generator Room | Local power control. | GENSET / 14 · engine + breaker · INSTALL FUSE |
| 24 | Barracks | Friendly infantry. | BUNKS / 7 · cot + rifles · RALLY INFANTRY |
| 25 | Armory | Weapons and equipment. | ARMORY / 6 · rifles + ammo · OPEN ARMORY |
| 26 | Command Center | Military support. | HQ / 7 · map + radio · AUTHORIZE SUPPORT |
| 27 | Radio Station | Communication. | RADIO / 10 · radio + breaker · BROADCAST |
| 28 | Guard Tower | Simplified defensive position. | GUARD / 10 · optic + ammo · USE SPOTTER SCOPE |
| 29 | Bunker | Reinforced cover. | VAULT / 8 · ammo + cot · TAKE BODY ARMOR |
| 30 | Field Hospital | Medical support. | MASH / 8 · bed + ammo · CALL FIELD MEDIC |
| 31 | Vehicle Hangar | Ground support. | MOTOR / 6 · engine + freight · GROUND PATROL |
| 32 | Aircraft Hangar | Air support. | FLIGHT / 1 · rotor + radio · REQUEST AIR COVER |
| 33 | Supply Depot | Military loot. | SUPPLY / 8 · freight + ammo · TAKE MUNITIONS |
| 34 | Bio Laboratory | Mutation-related opportunities. | BIO LAB / 5 · vials + isolation · EXTRACT PARASITE |
| 35 | Research Facility | Blueprints. | SCIENCE / 5 · desk + vials · RECOVER RESEARCH |
| 36 | Testing Chamber | Experimental loot. | TEST BAY / 4 · coil + monitor · OPEN TEST CELL |
| 37 | Containment Room | Special infected. | SEAL / 6 · isolation + tank · BREAK CONTAINMENT |
| 38 | Reactor Chamber | Energy technology. | CORE / 2 · coil + pump · CHARGE CAPACITOR |
| 39 | Prototype Workshop | Advanced evolution. | R & D / 2 · vice + rotor · BUILD PROTOTYPE |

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

## Vật liệu tại các điểm khám phá

| Mã | Vật liệu | Độ bền | Giáp | Hệ số nổ | Bắt lửa | Dẫn điện |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | Glass | 20 | 0 | 1.6 | 0 | 0 |
| 1 | Wood | 52 | 1 | 1.3 | 1 | 0 |
| 2 | Drywall | 35 | 0 | 1.4 | 1 | 0 |
| 3 | Brick | 118 | 3 | 1 | 0 | 0 |
| 4 | Concrete | 158 | 4 | 0.84 | 0 | 0 |
| 5 | Reinforced Concrete | 240 | 6 | 0.61 | 0 | 0 |
| 6 | Steel | 110 | 3 | 0.92 | 0 | 1 |
| 7 | Armored Steel | 192 | 6 | 0.71 | 0 | 1 |
| 8 | Sandbag | 92 | 2 | 0.7 | 1 | 0 |
| 9 | Chain Fence | 64 | 1 | 1.4 | 0 | 1 |
| 10 | Organic Tissue | 74 | 0 | 1.2 | 1 | 0 |
| 11 | Experimental Alloy | 135 | 5 | 0.74 | 0 | 1 |

## Đạo cụ

| Mã | Đạo cụ | Vật liệu | Có tại các điểm |
| --- | --- | --- | --- |
| 0 | Fuel Barrel | Steel | Supply Depot, Crashed Helicopter |
| 1 | Gas Cylinder | Steel | Workshop, Trading Post |
| 2 | Fuel Truck | Armored Steel | Abandoned Convoy |
| 3 | Ammunition Crate | Wood | Weapon Cache, Supply Depot, Crashed Helicopter |
| 4 | Military Mine | Steel | Weapon Cache, Secret Bunker |
| 5 | Volatile Container | Glass | Experimental Cache, Crashed Helicopter |
| 6 | Generator | Steel | Armor Cache, Workshop, Advanced Workshop, Bio Laboratory, Research Archive, Radio Tower, Experimental Cache, Emergency Hospital, Power Station, Secret Bunker, Observation Tower, Extraction Point |
| 7 | Transformer | Steel | Radio Tower, Power Station |
| 8 | Power Cable | Chain Fence | Research Archive, Power Station |
| 9 | Electric Fence | Chain Fence | Radio Tower, Power Station |
| 10 | Battery Rack | Steel | Research Archive, Experimental Cache, Power Station |
| 11 | Power Terminal | Experimental Alloy | Research Archive |
| 12 | Water Tank | Steel | Medical Cache, Emergency Hospital |
| 13 | Fire Hydrant | Steel | Survivor Shelter, Extraction Point |
| 14 | Water Pipe | Steel | Emergency Hospital, Extraction Point |
| 15 | Drainage Channel | Concrete | Survivor Shelter, Extraction Point |
| 16 | Floodgate | Reinforced Concrete | Power Station, Extraction Point |
| 17 | Sprinkler | Steel | Medical Cache, Emergency Hospital |
| 18 | Acid Tank | Glass | Bio Laboratory |
| 19 | Toxic Barrel | Steel | Corrupted Chest |
| 20 | Chemical Pipe | Steel | Bio Laboratory |
| 21 | Cryogenic Tank | Experimental Alloy | Research Archive, Experimental Cache |
| 22 | Bio Container | Glass | Bio Laboratory, Corrupted Chest |
| 23 | Mutation Chamber | Glass | Bio Laboratory, Experimental Cache |
| 24 | Sandbag | Sandbag | Armor Cache, Military Outpost |
| 25 | Barricade | Wood | Weapon Cache, Survivor Shelter, Observation Tower |
| 26 | Concrete Barrier | Concrete | Armor Cache, Secret Bunker |
| 27 | Metal Fence | Chain Fence | Armor Cache, Observation Tower |
| 28 | Reinforced Gate | Armored Steel | Armor Cache, Secret Bunker |
| 29 | Watchtower | Wood | Radio Tower, Military Outpost, Observation Tower |
| 30 | Workbench | Wood | Workshop, Trading Post |
| 31 | Repair Station | Steel | Advanced Workshop |
| 32 | Medical Station | Drywall | Medical Cache, Emergency Hospital |
| 33 | Supply Crate | Wood | Supply Depot, Abandoned Convoy |
| 34 | Weapon Locker | Armored Steel | Weapon Cache |
| 35 | Radio Terminal | Steel | Radio Tower, Extraction Point |
| 36 | Conveyor | Steel | Workshop |
| 37 | Industrial Magnet | Armored Steel | Advanced Workshop |
| 38 | Hydraulic Press | Armored Steel | Advanced Workshop |
| 39 | Crane | Steel | Advanced Workshop |
| 40 | Industrial Fan | Steel | Advanced Workshop |
| 41 | Furnace | Brick | Advanced Workshop |
| 42 | Civilian Car | Steel | Survivor Shelter, Trading Post |
| 43 | Police Car | Steel | Abandoned Convoy, Trading Post |
| 44 | Ambulance | Steel | Medical Cache, Emergency Hospital |
| 45 | Military Truck | Armored Steel | Supply Depot, Abandoned Convoy |
| 46 | APC | Armored Steel | Military Outpost, Observation Tower |
| 47 | Tank | Armored Steel | Military Outpost, Secret Bunker |
| 48 | Fuel Tanker | Armored Steel | Abandoned Convoy |
| 49 | Cargo Train | Armored Steel | Supply Depot, Abandoned Convoy |
| 50 | Forklift | Steel | Workshop, Abandoned Convoy |
| 51 | Helicopter Wreck | Armored Steel | Crashed Helicopter |
| 52 | Zombie Nest | Organic Tissue | Zombie Nest |
| 53 | Egg Cluster | Organic Tissue | Zombie Nest, Apex Cocoon |
| 54 | Spore Pod | Organic Tissue | Zombie Nest, Corrupted Chest |
| 55 | Organic Wall | Organic Tissue | Zombie Nest, Apex Cocoon |
| 56 | Parasite Colony | Organic Tissue | Alpha Nest, Apex Cocoon |
| 57 | Mutation Cocoon | Organic Tissue | Apex Cocoon |
| 58 | Hive Node | Organic Tissue | Alpha Nest |
| 59 | Biomass Pool | Organic Tissue | Alpha Nest |

## Điểm khám phá

| Mã | Địa điểm | Thiết bị chính | Cần điện | Phần thưởng | Số lần thử gọi địch |
| --- | --- | --- | --- | --- | --- |
| 0 | Weapon Cache | Weapon Locker | Không | WEAPON KIT | 0 |
| 1 | Armor Cache | Reinforced Gate | Có | ARMOR | 0 |
| 2 | Medical Cache | Medical Station | Không | MEDICAL KIT | 0 |
| 3 | Supply Depot | Supply Crate | Không | SUPPLIES | 0 |
| 4 | Workshop | Workbench | Có | UPGRADE | 0 |
| 5 | Advanced Workshop | Repair Station | Có | UPGRADE | 1 |
| 6 | Bio Laboratory | Mutation Chamber | Có | MUTATION | 1 |
| 7 | Research Archive | Power Terminal | Có | INTEL | 0 |
| 8 | Radio Tower | Radio Terminal | Có | SUPPORT | 0 |
| 9 | Military Outpost | Watchtower | Không | SUPPORT | 1 |
| 10 | Survivor Shelter | Barricade | Không | MEDICAL KIT | 0 |
| 11 | Zombie Nest | Zombie Nest | Không | MUTATION | 1 |
| 12 | Alpha Nest | Hive Node | Không | MUTATION | 2 |
| 13 | Apex Cocoon | Mutation Cocoon | Không | INTEL | 2 |
| 14 | Corrupted Chest | Bio Container | Không | MUTATION | 1 |
| 15 | Experimental Cache | Battery Rack | Có | WEAPON KIT | 1 |
| 16 | Abandoned Convoy | Supply Crate | Không | SUPPLIES | 1 |
| 17 | Crashed Helicopter | Helicopter Wreck | Không | SUPPORT | 1 |
| 18 | Emergency Hospital | Medical Station | Có | MEDICAL KIT | 0 |
| 19 | Power Station | Transformer | Có | INTEL | 0 |
| 20 | Secret Bunker | Reinforced Gate | Có | ARMOR | 1 |
| 21 | Trading Post | Workbench | Không | SUPPLIES | 0 |
| 22 | Observation Tower | Watchtower | Có | INTEL | 0 |
| 23 | Extraction Point | Radio Terminal | Có | SUPPORT | 1 |

## Trạng thái khu vực

FRIENDLY · CONTESTED · HOSTILE · OVERRUN · NEUTRAL · HAZARDOUS · SECURED
