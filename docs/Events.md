# 80 sự kiện trong chuyến đi

Số liệu nằm trong `PLAN`, `POOL` của [game/encounters.gd](../game/encounters.gd). Sửa ở đó rồi cập nhật bảng.

## Lượt thường (bốn khu)

- Mỗi khu nhiều nhất một sự kiện phụ, nằm chờ cách điểm xuất phát 19–43 m, trên mặt đường (khu 4, 16, 21 không có đường gần đó thì trên bãi trống), quanh nó trống 2 m và không trùng điểm truyện. Đi vào 21 m là bắt đầu. Bỏ qua không mất gì, trừ ổ zombie (xem "Quay lại").
- Có 59 trên 80 sự kiện được rút, trước đây là 35. Tám sự kiện mua bán đã bỏ. Mười ba cái trùng ý chỉ còn trong Endless.
- Sự kiện hợp loại khu nặng gấp mười lần sự kiện không hợp, hợp hệ của khu thêm 1,7 lần. Loại lớn hoặc hiếm chỉ có từ khu 3 và nặng bằng một nửa.
- Hồ sơ nhớ 8 sự kiện gần nhất (`account.calls`), tức hai lượt. Lượt mới đọc danh sách này một lần ở khu đầu và giữ trong `op.s.stale`, nên seed vẫn cho cùng kết quả suốt lượt. Seed tự nhập thì không đọc.
- Sự kiện luôn kết thúc khi gọi trực thăng, trước phần giữa của vùng. Sự kiện giống một kiểu giữa vùng thì kiểu đó không được rút trong khu này (`LIKE` trong [events.gd](../game/events.gd)).

## Quay lại ở khu sau

| Khu này | Khu sau | Thấy gì |
|---|---|---|
| Cứu lính (1, 2) hoặc băng bó người bị thương (68) | Hold the Line (0) | Chính người đó đứng gác một mình sau bao cát, đúng quân phục hoặc quần áo cũ |
| Sửa drone (12) | Drone Strike (24) | Chiếc drone đuôi đỏ, một cánh thay mới, bay vòng trên điện đài. Xong việc nó đi cùng |
| Ổ zombie bị bỏ lại (30) | Biological Catastrophe (78) | Một ổ to gần gấp đôi và hai ổ con |
| Cứu thợ máy (72), cứu nhà khoa học (71) | Turret Crew (11), Research Discovery (50) | Người đó đứng cạnh thứ mình dựng, thưởng món hợp với súng |

Mỗi lúc chỉ giữ một mạch (`op.s.thread`, lưu cùng lượt chơi). Khi quay lại có đúng một câu radio. Luật "không viện binh" và khu dưới đất chặn được mạch thì nó đợi khu kế tiếp.

## Phần thưởng

- Một món gắn súng đúng thứ sự kiện nói tới (`GIVES`): cầu dao cho Cuộn Dây, bồn hoá chất cho Bình Axit, kẻ gào cho Đầu Gào. Ưu tiên ô súng còn trống.
- Chỉ trả khi khu còn hạn mức `BUDGET` của [bag.gd](../game/bag.gd), tính cả món đang chờ rớt. Hết hạn mức thì trả phế liệu như cũ. Lượt đầu tiên của hồ sơ đã có Cuộn Dây và Gân nên khu 1 không thêm món.
- Sự kiện đầu tiên của khu vẫn cho một thẻ.

## Đã nâng

| # | Khoảnh khắc | Phản ứng với súng |
|---|---|---|
| 5 | Hai người bị thương lần lượt đứng dậy và bắn | Điện làm nhanh gấp đôi |
| 9 | Cờ kéo lên cột khi sạch bóng | Lửa làm thùng đạn nổ lách tách, bắn trúng zombie |
| 11 | | Điện vào ụ súng thì giật lan sang con đứng gần |
| 22 | Trực thăng đáp, hai lính nhảy xuống | |
| 23 | Thùng hàng rơi đè lên bầy bên dưới | |
| 37 | Bọc thịt phập phồng, mỗi con chui ra làm nó giật | Lửa đốt, axit làm vỡ, băng làm giòn và ngừng nở. Vỡ bọc là hết |
| 46 | Vệt thóc dẫn từ thùng này sang thùng khác tới xe kéo gãy bánh | |
| 50 | Mất điện giữa chừng | Điện bật lại ngay, nếu không thì chờ ba giây |
| 55, 64 | Mỗi cầu dao thắp lại một ngọn đèn | Bắn điện từ xa là gạt được |
| 58 | Kính vỡ khi từng con thoát ra | Băng khoá lồng, con ra sau bị cứng. Điện giật quanh lồng |
| 68 | Người nằm cáng vẫn rút súng bắn | |
| 75 | Có thứ gì đó đứng trong khối băng. Để yên thì nó ngủ mãi | Đạn làm nứt, lửa làm tan và làm nó yếu đi 22%, băng đóng lại |

## Bảng

- "Khu thường" là khu được rút và loại đất hợp nhất.
- "Thắng mở ra" và "Thua mở ra" là chuỗi của Endless và lượt cũ không balô.
- Bản cũ không balô: thắng được 9 phế liệu. Làm được một nửa được 3 phế liệu. Đã nhận việc mà thua thì mức nguy hiểm tăng 1, từ độ khó 6 tăng 2.

Kiểm thử: `qa/event_life.gd` (thống kê rút, vòng đời các sự kiện mới mở, phản ứng, quay lại, chỗ đặt ở cả 33 khu với `QA_PART=p`), `qa/event_sheet.gd` (ảnh, `QA_PLACES` để xem chỗ đặt), `qa/contracts.gd` (thắng cả 80), `qa/consequences.gd` (thua, bỏ qua, làm dở), `qa/calls.gd` và `qa/encounter_save.gd` (lưu giữa chừng).

| # | Sự kiện | Mục tiêu | Lượng | Khu thường | Tình trạng | Cảnh dựng | Đồng đội | Thắng mở ra | Thua mở ra |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Hold the Line | Giữ vị trí | 16 | 1–4 · quân sự | mới mở | post | 3 | — | — |
| 1 | Distress Signal | Giải cứu | 1 | 1–4 · đâu cũng có | giữ | flare | 2 | 15 | — |
| 2 | Lost Patrol | Giải cứu | 1 | 2–4 · quân sự, hoang dã, sa mạc, phố đồi | giữ | flare | 2 | 76 | — |
| 3 | Reinforcement Arrival | Diệt đủ số | 6 | — | chỉ Endless, trùng 22 | post | 2 | — | — |
| 4 | Last Soldier | Giải cứu | 1 | 2–4 · phố, quân sự | giữ | stand | 1 | — | — |
| 5 | Combat Medic | Giữ vị trí | 16 | 1–4 · phố, y tế, quân sự | đã nâng | medtent | 4 | — | — |
| 6 | Field Engineer | Giữ vị trí | 15 | 1–4 · phố, công nghiệp, cách ly | giữ | generator | 2 | 55 | — |
| 7 | Sniper Nest | Diệt đủ số | 3 | 2–4 · quân sự, hoang dã, phố đồi | giữ | tower | 1 | — | — |
| 8 | Friendly Convoy | Đi theo | 1 | 2–4 · phố, công nghiệp, quân sự, sa mạc | giữ | — | — | — | 46 |
| 9 | Overrun Outpost | Diệt đủ số | 7 | 2–4 · quân sự, hoang dã | đã nâng | ruin | — | 3 | — |
| 10 | Emergency Barricade | Giữ vị trí | 18 | 1–3 · phố, hoang dã, phố đồi | giữ | planks | 2 | — | — |
| 11 | Turret Crew | Giữ vị trí | 16 | 2–4 · công nghiệp, quân sự, sa mạc | đã nâng | ammo | 1 | — | — |
| 12 | Drone Recovery | Sửa | 3 | 1–4 · công nghiệp, quân sự, cách ly | giữ | drone | — | 24 | — |
| 13 | Special Forces | Diệt đủ số | 8 | — | chỉ Endless, trùng 14 | beacon | — | — | — |
| 14 | Armored Reinforcement | Diệt đủ số | 9 | 3–4 · phố, quân sự, sa mạc | giữ | beacon | — | — | — |
| 15 | Falling Back | Đi theo | 1 | 2–4 · phố, quân sự, hoang dã, sa mạc | mới mở | — | 3 | 0 | — |
| 16 | Supply Drop | Lấy | 1 | 1–2 · đâu cũng có | giữ | crate | — | — | — |
| 17 | Gunship Support | Gọi | 1.2 | 3–4 · đâu cũng có | giữ | beacon | — | — | — |
| 18 | Airstrike Request | Gọi | 1.2 | 3–4 · phố, công nghiệp, quân sự | giữ | beacon | — | — | — |
| 19 | Emergency Evac | Giữ vị trí | 12 | 2–4 · phố, y tế, vùng nước, bờ biển | giữ | lz | — | — | — |
| 20 | Air Recon | Gọi | 1.2 | — | chỉ Endless, trùng 24 | beacon | — | 29 | — |
| 21 | Downed Aircraft | Gom đồ | 3 | 1–4 · hoang dã, sa mạc, bờ biển, phố đồi | giữ | plane | — | — | — |
| 22 | Hot Landing Zone | Diệt đủ số | 8 | 2–4 · quân sự, hoang dã, sa mạc, bờ biển | đã nâng | lz | — | — | — |
| 23 | Emergency Airdrop | Lấy | 1 | 3–4 · đâu cũng có | đã nâng | crate | — | — | — |
| 24 | Drone Strike | Gọi | 1.2 | 3–4 · công nghiệp, quân sự, cách ly | mới mở | beacon | — | — | — |
| 25 | Air Superiority | Gọi | 2.0 | 3–4 · quân sự | mới mở | beacon | — | — | — |
| 26 | Alpha Hunt | Hạ trùm | 1 | — | chỉ Endless, trùng Alpha của khu | — | — | — | — |
| 27 | Apex Breach | Hạ trùm | 1 | — | chỉ Endless, trùng Alpha của khu | post | 3 | — | — |
| 28 | Elite Pack | Diệt đủ số | 4 | 3–4 · đâu cũng có | mới mở | — | — | — | — |
| 29 | Horde Migration | Đuổi | 6 | 1–4 · vùng nước, hoang dã, sa mạc, phố đồi | giữ | — | — | — | — |
| 30 | Nest Awakening | Phá | 1 | 2–4 · công nghiệp, y tế, vùng nước, cách ly | giữ | — | — | 58 | — |
| 31 | Mutant Escape | Đuổi | 1 | 2–4 · y tế, cách ly | giữ | cell | — | — | — |
| 32 | Boss Invasion | Hạ trùm | 1 | — | chỉ Endless, trùng Alpha của khu | — | — | — | — |
| 33 | Double Alpha | Hạ trùm | 2 | — | chỉ Endless, trùng Alpha của khu | — | — | — | — |
| 34 | Predator Hunt | Đuổi | 1 | — | chỉ Endless, trùng kẻ săn đuổi | — | — | — | — |
| 35 | Armored Swarm | Diệt đủ số | 6 | 3–4 · quân sự | giữ | — | — | — | — |
| 36 | Screamer Alert | Diệt đủ số | 1 | 2–4 · đâu cũng có | giữ | — | — | — | — |
| 37 | Biological Outbreak | Diệt đủ số | 8 | 1–4 · y tế, vùng nước, cách ly | đã nâng | sacs | — | 71 | — |
| 38 | Parasite Infestation | Diệt đủ số | 3 | — | chỉ Endless, trùng 37 | — | — | — | — |
| 39 | Infected Siege | Giữ vị trí | 18 | 2–4 · phố, phố đồi | giữ | door | — | — | — |
| 40 | Catastrophic Horde | Diệt đủ số | 16 | — | chỉ Endless, trùng đợt vây | — | — | — | — |
| 41 | Multi-Boss Assault | Hạ trùm | 2 | — | chỉ Endless, trùng Alpha của khu | — | — | — | — |
| 42 | Hidden Cache | Lấy | 1 | 1–4 · phố, hoang dã, sa mạc, phố đồi | giữ | buried | — | — | — |
| 43 | Abandoned Armory | Giao dịch | 1 | — | bỏ, mua bán | rack | — | 0 | — |
| 44 | Experimental Drop | Giao dịch | 1 | — | bỏ, mua bán | testcrate | — | — | — |
| 45 | Black Market Trader | Giao dịch | 1 | — | bỏ, mua bán | stall | — | — | — |
| 46 | Lost Supplies | Gom đồ | 4 | 1–4 · phố, sa mạc, bờ biển, phố đồi | đã nâng | dray | — | — | — |
| 47 | Emergency Workshop | Giao dịch | 1 | — | bỏ, mua bán | bench | — | — | — |
| 48 | Advanced Evolution Station | Giao dịch | 1 | — | bỏ, mua bán | tank | — | — | — |
| 49 | Mutation Cache | Giao dịch | 1 | — | bỏ, mua bán | pods | — | — | — |
| 50 | Research Discovery | Sửa | 6 | 2–4 · công nghiệp, y tế, cách ly | đã nâng | desk | — | — | — |
| 51 | Classified Archive | Gom đồ | 3 | — | chỉ Endless, trùng 55 | — | — | — | — |
| 52 | Corrupted Cache | Giao dịch | 1 | — | bỏ, mua bán | chest | — | — | — |
| 53 | Prototype Recovery | Lấy | 1 | 3–4 · quân sự, cách ly | mới mở | case | — | 68 | — |
| 54 | Power Failure | Sửa | 5 | 1–4 · phố, công nghiệp, y tế, cách ly | giữ | fusebox | — | — | — |
| 55 | Restore the Grid | Gom đồ | 3 | 1–4 · phố, công nghiệp, phố đồi | đã nâng | — | — | 47 | — |
| 56 | Fuel Leak | Sửa | 4 | 1–4 · phố, công nghiệp, sa mạc | giữ | fuel | — | — | — |
| 57 | Chemical Spill | Sửa | 4 | 2–4 · công nghiệp, y tế, cách ly | giữ | chem | — | — | — |
| 58 | Containment Failure | Diệt đủ số | 4 | 2–4 · công nghiệp, y tế, cách ly | đã nâng | cells | — | 49 | — |
| 59 | Structural Collapse | Cầm cự | 16 | 2–4 · phố, công nghiệp, phố đồi | giữ | — | — | — | — |
| 60 | Electrical Overload | Sửa | 5 | 2–4 · công nghiệp, quân sự, cách ly | giữ | junction | — | — | — |
| 61 | Industrial Accident | Sửa | 5 | 1–4 · công nghiệp | giữ | press | — | — | — |
| 62 | Floodgate Failure | Sửa | 5 | 2–4 · vùng nước, bờ biển | giữ | gate | — | — | — |
| 63 | Fire Outbreak | Gom đồ | 2 | 1–4 · phố, công nghiệp, hoang dã | giữ | — | — | — | — |
| 64 | Emergency Shutdown | Gom đồ | 2 | 3–4 · công nghiệp, cách ly | đã nâng | — | — | — | — |
| 65 | Reactor Instability | Sửa | 6 | 3–4 · công nghiệp, cách ly | giữ | reactor | — | — | — |
| 66 | Trapped Survivors | Giải cứu | 1 | 1–4 · phố, bờ biển, phố đồi | giữ | boards | — | 67 | — |
| 67 | Survivor Convoy | Đi theo | 1 | 2–4 · phố, vùng nước, phố đồi | giữ | — | — | 71 | — |
| 68 | Injured Survivor | Sửa | 4 | 1–4 · phố, y tế, hoang dã, sa mạc, bờ biển, phố đồi | đã nâng | stretcher | — | — | — |
| 69 | Survivor Shelter | Giữ vị trí | 18 | — | chỉ Endless, trùng 39 | shelter | — | — | — |
| 70 | Wandering Merchant | Giao dịch | 1 | — | bỏ, mua bán | cart | — | — | — |
| 71 | Scientist Rescue | Giải cứu | 1 | 1–4 · y tế, cách ly | mới mở | samples | — | 50 | — |
| 72 | Mechanic Rescue | Giải cứu | 1 | 1–4 · phố, công nghiệp, sa mạc | mới mở | parts | — | 47 | — |
| 73 | Radio Operator | Giải cứu | 1 | 3–4 · công nghiệp, quân sự, hoang dã | mới mở | mast | 1 | 13 | — |
| 74 | Operation Thunder | Diệt đủ số | 14 | khu 4 · quân sự | mới mở | post | 3 | — | — |
| 75 | Apex Experiment (khối băng) | Hạ trùm | 1 | 3–4 · công nghiệp, y tế, quân sự, cách ly | đã nâng | cryo | — | — | — |
| 76 | Lost Battalion | Diệt đủ số | 12 | 3–4 · quân sự, hoang dã | mới mở | post | 7 | — | — |
| 77 | Classified Prototype | Gom đồ | 3 | 3–4 · quân sự, cách ly | giữ | vault | — | — | — |
| 78 | Biological Catastrophe | Phá | 3 | khu 4 · y tế, vùng nước, cách ly | giữ | — | — | — | — |
| 79 | The Last Offensive | Diệt đủ số | 16 | khu 4 · quân sự | mới mở | post | 4 | — | — |
