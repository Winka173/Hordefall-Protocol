# 80 sự kiện trong chuyến đi

Bảng sinh từ `PLAN` trong [game/encounters.gd](../game/encounters.gd). Sửa số liệu ở đó rồi cập nhật bảng.

- "Đồng đội" là số lính có mặt tại chỗ hoặc cần cứu.
- "Thắng mở ra" và "Thua mở ra" là số thứ tự của sự kiện có thể nối tiếp. Chuỗi nối tiếp chạy cả ở khu thường lẫn Endless.
- Thắng luôn được 9 phế liệu và 35 XP, cộng phần thưởng riêng. Làm được một nửa được 3 phế liệu. Đã nhận việc mà thua thì mức nguy hiểm tăng 1, từ độ khó 6 tăng 2.
- Từ khu thứ hai, hoặc từ độ khó 2, có thể có hai sự kiện cùng lúc nếu chúng không tranh chỗ nhau.
- Cửa hàng và bàn nâng cấp nằm trong [game/deals.gd](../game/deals.gd).

Kiểm thử: `qa/contracts.gd` (thắng cả 80), `qa/consequences.gd` (thua, bỏ qua, làm dở), `qa/calls.gd` (chồng nhau, nối tiếp, mua bán), `qa/encounter_save.gd` (lưu rồi tải lại giữa chừng cả 80, từng cặp, từng cửa hàng).

| # | Sự kiện | Mục tiêu | Lượng | Cảnh dựng | Đồng đội | Thắng mở ra | Thua mở ra |
|---|---|---|---|---|---|---|---|
| 0 | Hold the Line | Giữ vị trí | 16 | post | 3 | — | — |
| 1 | Distress Signal | Giải cứu | 1 | flare | 2 | 15 | — |
| 2 | Lost Patrol | Giải cứu | 1 | flare | 2 | 76 | — |
| 3 | Reinforcement Arrival | Diệt đủ số | 6 | post | 2 | — | — |
| 4 | Last Soldier | Giải cứu | 1 | stand | 1 | — | — |
| 5 | Combat Medic | Giữ vị trí | 16 | medtent | 2 | — | — |
| 6 | Field Engineer | Giữ vị trí | 15 | generator | 2 | 55 | — |
| 7 | Sniper Nest | Diệt đủ số | 3 | tower | 1 | — | — |
| 8 | Friendly Convoy | Đi theo | 1 | — | — | — | 46 |
| 9 | Overrun Outpost | Diệt đủ số | 7 | ruin | — | 3 | — |
| 10 | Emergency Barricade | Giữ vị trí | 18 | planks | 2 | — | — |
| 11 | Turret Crew | Giữ vị trí | 16 | ammo | 1 | — | — |
| 12 | Drone Recovery | Sửa | 3 | drone | — | 24 | — |
| 13 | Special Forces | Diệt đủ số | 8 | beacon | — | — | — |
| 14 | Armored Reinforcement | Diệt đủ số | 9 | beacon | — | — | — |
| 15 | Falling Back | Đi theo | 1 | — | 3 | 0 | — |
| 16 | Supply Drop | Lấy | 1 | crate | — | — | — |
| 17 | Gunship Support | Gọi | 1.2 | beacon | — | — | — |
| 18 | Airstrike Request | Gọi | 1.2 | beacon | — | — | — |
| 19 | Emergency Evac | Giữ vị trí | 12 | lz | — | — | — |
| 20 | Air Recon | Gọi | 1.2 | beacon | — | 29 | — |
| 21 | Downed Aircraft | Gom đồ | 3 | plane | — | — | — |
| 22 | Hot Landing Zone | Diệt đủ số | 8 | lz | — | — | — |
| 23 | Emergency Airdrop | Lấy | 1 | crate | — | — | — |
| 24 | Drone Strike | Gọi | 1.2 | beacon | — | — | — |
| 25 | Air Superiority | Gọi | 2.0 | beacon | — | — | — |
| 26 | Alpha Hunt | Hạ trùm | 1 | — | — | — | — |
| 27 | Apex Breach | Hạ trùm | 1 | post | 3 | — | — |
| 28 | Elite Pack | Diệt đủ số | 4 | — | — | — | — |
| 29 | Horde Migration | Đuổi | 6 | — | — | — | — |
| 30 | Nest Awakening | Phá | 1 | — | — | 58 | — |
| 31 | Mutant Escape | Đuổi | 1 | cell | — | — | — |
| 32 | Boss Invasion | Hạ trùm | 1 | — | — | — | — |
| 33 | Double Alpha | Hạ trùm | 2 | — | — | — | — |
| 34 | Predator Hunt | Đuổi | 1 | — | — | — | — |
| 35 | Armored Swarm | Diệt đủ số | 6 | — | — | — | — |
| 36 | Screamer Alert | Diệt đủ số | 1 | — | — | — | — |
| 37 | Biological Outbreak | Diệt đủ số | 8 | sacs | — | 71 | — |
| 38 | Parasite Infestation | Diệt đủ số | 3 | — | — | — | — |
| 39 | Infected Siege | Giữ vị trí | 18 | door | — | — | — |
| 40 | Catastrophic Horde | Diệt đủ số | 16 | — | — | — | — |
| 41 | Multi-Boss Assault | Hạ trùm | 2 | — | — | — | — |
| 42 | Hidden Cache | Lấy | 1 | buried | — | — | — |
| 43 | Abandoned Armory | Giao dịch | 1 | rack | — | 0 | — |
| 44 | Experimental Drop | Giao dịch | 1 | testcrate | — | — | — |
| 45 | Black Market Trader | Giao dịch | 1 | stall | — | — | — |
| 46 | Lost Supplies | Gom đồ | 4 | — | — | — | — |
| 47 | Emergency Workshop | Giao dịch | 1 | bench | — | — | — |
| 48 | Advanced Evolution Station | Giao dịch | 1 | tank | — | — | — |
| 49 | Mutation Cache | Giao dịch | 1 | pods | — | — | — |
| 50 | Research Discovery | Sửa | 6 | desk | — | — | — |
| 51 | Classified Archive | Gom đồ | 3 | — | — | — | — |
| 52 | Corrupted Cache | Giao dịch | 1 | chest | — | — | — |
| 53 | Prototype Recovery | Lấy | 1 | case | — | 68 | — |
| 54 | Power Failure | Sửa | 5 | fusebox | — | — | — |
| 55 | Restore the Grid | Gom đồ | 3 | — | — | 47 | — |
| 56 | Fuel Leak | Sửa | 4 | fuel | — | — | — |
| 57 | Chemical Spill | Sửa | 4 | chem | — | — | — |
| 58 | Containment Failure | Diệt đủ số | 4 | cells | — | 49 | — |
| 59 | Structural Collapse | Cầm cự | 16 | — | — | — | — |
| 60 | Electrical Overload | Sửa | 5 | junction | — | — | — |
| 61 | Industrial Accident | Sửa | 5 | press | — | — | — |
| 62 | Floodgate Failure | Sửa | 5 | gate | — | — | — |
| 63 | Fire Outbreak | Gom đồ | 2 | — | — | — | — |
| 64 | Emergency Shutdown | Gom đồ | 2 | — | — | — | — |
| 65 | Reactor Instability | Sửa | 6 | reactor | — | — | — |
| 66 | Trapped Survivors | Giải cứu | 1 | boards | — | 67 | — |
| 67 | Survivor Convoy | Đi theo | 1 | — | — | 71 | — |
| 68 | Injured Survivor | Sửa | 4 | stretcher | — | — | — |
| 69 | Survivor Shelter | Giữ vị trí | 18 | shelter | — | — | — |
| 70 | Wandering Merchant | Giao dịch | 1 | cart | — | — | — |
| 71 | Scientist Rescue | Giải cứu | 1 | samples | — | 50 | — |
| 72 | Mechanic Rescue | Giải cứu | 1 | parts | — | 47 | — |
| 73 | Radio Operator | Giải cứu | 1 | mast | 1 | 13 | — |
| 74 | Operation Thunder | Diệt đủ số | 14 | post | 3 | — | — |
| 75 | Apex Experiment | Hạ trùm | 1 | cells | — | — | — |
| 76 | Lost Battalion | Diệt đủ số | 12 | post | 7 | — | — |
| 77 | Classified Prototype | Gom đồ | 3 | vault | — | — | — |
| 78 | Biological Catastrophe | Phá | 3 | — | — | — | — |
| 79 | The Last Offensive | Diệt đủ số | 16 | post | 4 | — | — |
