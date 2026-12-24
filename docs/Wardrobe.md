# Đồ mặc trên người

Mỗi món nhặt được, nâng cấp hoặc gắn thêm đều đổi hình cơ thể trong vòng 0,1 giây. Hình chỉ để nhìn, không đổi chỉ số, tốc độ hay vùng trúng đòn. Dữ liệu nằm ở `game/wardrobe.gd`, hình vẽ ở `attire.gd`, `heads.gd`, `trappings.gd`, động tác ở `poses.gd`, phòng thử đồ ở `fitting.gd`.

Cột "Trước" là tình trạng trước đợt này.

## Trang bị và lớp

| Món | Khai báo | Trước | Hình hiện tại |
|---|---|---|---|
| Vũ khí cấp 1–4 | `skills.gd` gear 0 | chỉ đổi màu súng | súng cải tiến, găng cấp 2 đai cổ tay, cấp 3 bọc thép, cấp 4 vòng phát sáng |
| Áo giáp cấp 1–4 | gear 1 | có, lớp mỏng | cấp 2 đệm, cấp 3 tấm thép và vai, cấp 4 khung cam bọc cả đùi |
| Giày cấp 1–4 | gear 2 | có, khó thấy | cấp 2 nẹp ống chân, cấp 3 ủng thép, cấp 4 đẩy phát sáng |
| Trạm cấp 1–4 | gear 3 | có, ở lưng | tai nghe, rồi một, ba ăng ten, rồi thêm hộp cứu thương |
| Triệu hồi cấp 1–4 | gear 4 | có, ở lưng | cấp 2 hộp máy, cấp 3 cánh quạt gập, cấp 4 hai cột điện nối tia |
| Apex 1–2 | `ascend.gd` | không | dáng riêng cho từng món, đèn, máy bay nhỏ bay quanh người |
| 16 lớp | `catalog.gd` CLASSES | khác màu là chính | dáng riêng: mũ, ba lô, vai, áo, ủng, bề ngang |
| 4 đồng phục | `mastery.gd` LOOKS | có | sọc, vải bạc màu, viền kim loại, dải chỉ huy |
| Huân chương | hồ sơ lớp | không | gắn ở ngực |
| 11 phi công | `main.gd` CHARACTERS | không | trang phục nghề |
| 10 đồ truyện | `main.gd` KIT | có | vẽ lại, đúng bộ phận cơ thể |

## Nội tại (`passives.gd`)

Trước đợt này không món nào hiện trên người. Có từ 2 và 3 món thì hình to hoặc nhiều hơn.

| Vị trí | Món |
|---|---|
| Đầu | Optics, Carbon Filter |
| Dây đạn chéo ngực, mỗi loại một màu đầu đạn | Jacketed Rounds, Barbed Rounds, Phosphor Tips, Tracer Rounds |
| Thân, lưng và thắt lưng | Fast Mag, Med Gel, Kevlar, Trauma Plate, Shrapnel Pouch, Dog Tags, Loaded Dice, Razor Vest, Capacitor, Coolant Flask, Venom Vial, Scrap Magnet, Field Welder, Signal Booster, Drum Mag, Blood Pack, Ghillie Wrap, Spore Pod |
| Tay phải, tay trái | Trigger Spring, Recovery Chip |
| Đùi và ống chân | Light Frame, Bayonet, Spring Soles, Ground Coil |

## Phần còn lại

| Nhóm | Khai báo | Trước | Hình hiện tại |
|---|---|---|---|
| 8 món nguyền | `pacts.gd` | không | tay 1, ống chân 1, đầu 1, thân 5, sắc tím hoặc đỏ |
| 20 bộ phận cơ thể | `main.gd` PARTS | que màu trên súng | mọc đúng chỗ trên người, lớn theo hạng, to hơn ở lớp Mutant |
| 10 công cụ | `main.gd` TOOL_NAMES | không | treo thắt lưng, số lượng theo số còn lại, cầm trên tay khi dùng |
| 10 di vật | `relics.gd` | không | đeo ở ngực hoặc hông |
| 12 loại hỗ trợ | `catalog.gd` SUPPORT | không | pháo hiệu màu theo loại, số lượng theo lượt gọi |
| Giáp dự phòng | `main.gd` armor | không | 1–4 tấm ở bụng |
| Huyết thanh | `supply.gd` infection | không | ống tiêm trên áo |
| Máu, bụi, ướt, cháy sém | `wardrobe.gd` | không | bám dần lên vải, mưa rửa bớt, sạch khi sang khu, giữ khi tải lại |
| Máu dưới 50% và 25% | `wardrobe.gd` | không | rách, băng bó, đi khập khiễng. Vết thương hở ẩn khi tắt máu |
| 18 kiểu lính | `squad.gd` SOLDIERS | một tấm vải màu | dáng riêng, có mặt nạ hàn, kính nhìn đêm, mặt nạ phòng độc |
| Dân thường, thương nhân, y sĩ | `encounter_props.gd`, `evac.gd`, `story.gd` | áo khoác một màu | 8 kiểu dân thường và các nghề |

## Động tác

Thở, đổi chân và nhìn quanh khi đứng yên. Lăn. Nhảy qua xác, hố và lửa khi né. Ném. Quai búa. Quét cưa. Xịt bình chữa cháy. Tiêm khi hồi từ 10 máu. Khom mở thùng. Quỳ rồi gượng dậy khi được cứu mạng. Sáu kiểu chết, chọn theo nguyên nhân và hướng trúng đòn. Đồng đội ngã xuống nằm lại, tối đa 10 xác.

## Thử đồ

Vào Xưởng, chọn Thử đồ. Mô hình tự xoay (đứng yên khi bật giảm chuyển động), có nút xoay hai chiều. Mặc thử cấp trang bị, nội tại, bộ phận và đồng phục mà không tốn phế liệu.

## Ảnh và kiểm tra

Ảnh: `qa/clothes-*.png`, `qa/p19-fitting-vi.png`. Dựng lại bằng `qa/wardrobe_shot.gd` và `qa/poses_shot.gd`. Bài kiểm tra: `qa/wardrobe.gd`.
