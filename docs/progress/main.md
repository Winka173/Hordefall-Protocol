# Tiến độ phiên chính (24-12-2026, 13:35)

Mỗi mảng việc có một tệp riêng trong thư mục này. Chưa commit gì.

## Xong và đã chạy thử
- Hai lỗi làm lượt chơi không bao giờ kết thúc: `qa/two_alphas.gd` (lối thoát không mở) và `qa/advance.gd` (zombie loại 8 và 61 đứng im, chiếm hết chỗ của đợt tấn công).
- Bị động lớp và tuyệt kỹ chuyên môn: `game/identity.gd`, `qa/identity.gd`.
- Mốc địa danh cho 30 khu.

## Chưa làm
1. Chờ các mảng việc còn lại, rồi rà biên dịch toàn bộ script và chạy hết `qa/check.ps1`. Bộ kiểm thử đầy đủ chưa chạy lại từ khi các mảng này bắt đầu.
2. Cân bằng lại sau khi ghép. Số đo cũ của Alchemist (1/5–6 lượt thắng) bị lỗi đứng im làm sai, phải đo lại. Lớp còn yếu: Necromancer, Demolitionist, Scavenger. Juggernaut quá an toàn.
3. Đo thời lượng lượt chơi so với mốc 20–30 phút.
4. Cập nhật `docs/Prompt-status.md`, đánh dấu `docs/Visual-backlog.md`.
5. Chưa thử: iOS, điện thoại thật, pin và nhiệt, người chơi thật, người mù màu.

## 24/12, after 14:30
- Assault stall: the alpha could end up off the walkable ground. `recover` in main.gd returns any foe after 5 s; `settle` in expedition.gd closes the count when nobody of the assault is left. Both in qa/advance.gd. qa/balance.gd prints STUCK and FOE lines when a run never ends.
- Damage: a plate stops 34 minus 2 per danger level (at least 14), the rest goes through but never kills. Danger adds (4.2 + 5 per sector) % damage and (4.5 + 1.5 per sector) % health per level. Juggernaut counter every 2.5 s.
- Balance before the new maps, human bot, 16 classes each: danger 5 15/16 wins, danger 10 11/16 (one of the five was the stall above). Demolitionist loses most (3 of 4). Juggernaut, Technomancer, Berserker and Gambler take very little damage.
- Full run at 14:45: 77 tests, 76 pass; field_catalog failed (a bicycle inside a field site), fixed and passing.
- Next: final balance and full run after the new ground plans land.
- Daylight: midday and morning rows in weather.gd are about three times brighter to match references 01-03; the first region never opens in fog, rain or storm; torch and muzzle glow are weaker by day.
- Maps: the strip plans were rejected by the user and are not merged. New shape sketch in qa/map-concept.png waits for the user's word. Code that assumes a strip is listed in docs/progress/world.md.
- Camera: expeditions show 18.8 units of height (story 13.9, range 14.3) through `framing()` in main.gd. Horde entrances for that view belong to the layout 6 work.
- UI kit: game/skin.gd makes steel, paint and paper textures in code; hud_shapes.gd `skin` draws them; hud.gd has `plate, badge, glyph, tape, sheet, stamp, rivet`. Fight HUD rebuilt on it: sector gear, badges for skill, order, reward and support, armor shown as small plates, at most three loot names (one in a crowd).
- After the HUD change these pass: mobile, phone, operation, preferences, last_hits, paint (windowed), advance, waiting, pressure, departure, identity.
- Menus are on the same kit (docs/progress/menus.md): 12 windowed tests run again by the main session, all pass.
- Open: Dry Dock as the first wide region (docs/progress/world.md); old Arcade screens keep the old layout.
- User, 24/12: simpler UI, no level system. Levels and XP are removed: `train` in skills.gd pays one skill point for the first event of a region, the horde and each alpha, up to 12, then 15 scrap; a run starts with one point. Class rewards open with zones cleared (`zones` in mastery.gd: 4, 12, 24; gun 20; order 8), all lower than the old thresholds, so nobody loses an unlock. Test: qa/training.gd.
- Fight HUD cut down: one line with goal and time, health, gun, three round controls, thrown part. Skill, reward and order controls only show when they can be used. Combo, level, map name, gun name, captions, part rack and elite names are gone.

## Stopped on 24/12 at the user's request (out of quota)
- Dry Dock (map 8, layout 6) is NOT merged. Its code is in qa/wip-dock/dry-dock-code.tgz (made from the map helper's own copy; compare file by file with game/, never unpack over it: hud, skills, mastery, deals and encounters changed since). Left to do there: turn the plan 30-38 degrees, flow refresh under 3 ms per frame, final tests, merge.
- Simpler menus: stopped halfway in post.gd, post_desk.gd, post_front.gd, archive.gd, prestige.gd, rulebook.gd, routes.gd. All scripts compile; the menu tests were not run on this state.
- Approved, not started: docs/master_prompt_06.md and docs/Plan-gameplay.md (gun combos as the core). Start only when the user says so; step 1 is the combo prototype in the firing range. Then full suite, balance, docs/Prompt-status.md.

## Bước 1 của gameplay mới: bản thử kết hợp súng (24/12/2026)

Chờ người dùng chơi thử và duyệt cảm giác. Vào: Sở chỉ huy > CHƠI THỬ TRANG BỊ. Bảng kết hợp mở sẵn, nút KẾT HỢP trong trận mở lại bảng.

- **game/combo.gd**: một chỗ xử lý chung. Súng là dữ liệu (kiểu bắn + loại đạn SHELL), 4 hệ, 5 dạng, 6 phản ứng, siêu hệ, ghép hai khẩu, 4 món dưới nòng, lựu đạn hồi 10 giây. **combo_look.gd**: hình ảnh và đồ gắn trên súng. **combo_desk.gd**: bảng chọn và bầy tự kéo tới.
- **8 khẩu** thay vì 6, vì cần súng có sẵn điện để thử siêu hệ: súng lục, săn, máy, bắn xa, điện, cung thu hồi, lưỡi cưa, rốc-két.
- Súng bắn nhanh tích lực rồi mới kích hoạt dạng (0,28 giây một lần), chỉ tiêu khi trúng. Giới hạn 90 viên đạn, 18 vệt trên đất.
- Con bị điện giật không còn phủ băng (reactions_body.gd), để không nhầm hệ.
- **Chỉ chạy trong sân tập** (`mix.live`). Trận thật chưa đổi gì. `mix.open=false` trả sân tập về bộ phận cũ, qa/mobile.gd dùng cách này.
- Kiểm tra: qa/combos_a, b, c (160 kiểu, 56 cặp ghép, 6 phản ứng, dưới nòng, 10 kiểu lựu đạn) và qa/combos_live (bầy kéo tới liên tục, 91–129 khung hình/giây trên máy phát triển, có lúc khựng tới 229 ms, chưa tìm nguyên nhân).
- Chưa làm: cân bằng giữa các kiểu, đo trên điện thoại thật, file .uid cho script mới, bộ phận sống và Súng Sống (bước 2).
- Sao lưu trước khi sửa: scratchpad snap4/tree.tgz (tạm, có thể bị dọn).

## Bước 2–5 của gameplay mới (24/12/2026)

Người dùng cho làm liên tục tới hết các bước, tối đa 5 trợ lý. Chưa commit gì.

- **Bước 2, game/bag.gd + bag_look.gd:** 36 món gắn súng (8 món vàng tính cả báng), 5 ô, 6 ba lô, giáp và giày, khay đồ dư, phế liệu, ghép hai khẩu, Súng Sống và Súng Chuẩn, đồ rớt đất có hình riêng. `bag.on` chỉ đúng trong lượt chơi thật. Lượt lưu cũ được chuyển qua `adopt`.
- **game/combo.gd:** chạy cho cả 33 súng. Món hệ của Alpha mang hai hệ hoặc hai dạng.
- **Bước 3, game/post_bag.gd:** một màn hình giữa hai khu, mở được khi tạm dừng. Menu ngoài trận còn bốn mục và một loại tiền.
- **Bước 4:** vào trận chỉ có súng lục, trạm mở sau 90/75/80/90 giây, đợt lớn 30/44/58/72 con, nghỉ 22 giây trước Alpha.
- **Bước 5:** thẻ chọn 1 trong 3 thay cây kỹ năng. Mỗi khu một sự kiện. Yểm trợ tự gọi khi giữ trạm. Hệ thống cũ bị ẩn, code vẫn còn vì bản lưu cũ và chế độ cũ còn dùng.
- **game/calling.gd:** mỗi lớp một cách kết hợp (bảng ở master_prompt_06 mục 4), hiện một câu ở màn hình chọn lớp.
- **Bản đồ và zombie tham gia:** món gắn súng làm cháy dầu, đóng băng và dẫn điện vũng nước (reactions.gd, field.gd). Zombie cháy, tóe điện, phủ băng, nhỏ axit gần như không sợ hệ của chính nó (`bite` trong combo.gd).
- **Phế liệu:** zombie thường không cho phế liệu trực tiếp nữa, chỉ rớt mỗi 6 con. Giá nâng cấp 18/40, 14/32, 14/32, 14/36. Trước đó một khu cho 280, mua hết mọi thứ quá sớm.
- **Độ trâu:** zombie ×1,4/1,65/1,95/2,3 theo khu, Alpha ×2,2/2,8/3,3/3,8. Trước đó Alpha gục trong khoảng 10 giây.
- **Tiếng súng:** nghe xa 5, 10, 13 hoặc 18 mét theo loại súng (`loudness` trong main.gd).

Lỗi thật đã sửa trong lúc kiểm tra:
- telegraph.gdshaderinc không biên dịch (trùng tên `turn`), nên dấu báo đòn Alpha không hiện. Bài kiểm tra cũ không bắt lỗi shader.
- Bốn điểm lục đồ gọi `build.gain` đã bị gỡ.
- Lượt lưu cũ có đồ rớt đất báo lỗi khi tải.

### Cân bằng, đo bằng người chơi giả (qa/bot.gd: đi tìm súng, nhặt đồ, lục nhà, né đòn)

Độ nguy hiểm 3 (Chuẩn), 4 khu. Bot ngắm gần như không trượt và né tốt hơn người, nên đây là mức trên.

- 16 lớp, mỗi lớp một lượt: thắng 15, thua 1 (lớp 3, seed 5247, nổ ở khu 3). Lớp 0–3 chạy seed 5247, lớp 4–15 chạy seed 1311. Một lượt mỗi lớp chưa đủ để so các lớp với nhau.
- Thời gian mỗi lượt 885–1.071 giây trong game (15–18 phút). Người chơi thật sẽ lâu hơn, chưa đo.
- Seed 5247 mất tổng 724–823 HP mỗi lượt thắng, seed 1311 mất 181–558.
- Phế liệu còn lại cuối lượt 422–577 với giá đầu (súng 18/40), 287–616 với giá thứ hai (súng 30/75), dù đã mua hết mọi thứ. Giá hiện tại: súng 50/110, giáp, giày và ba lô 40/85, hồi máu 12.
- Các lượt trên nhặt súng chính sau 3–19 giây, quá sớm. Nay khu 1 chỉ có súng lục trong 50 giây đầu (`LATE` trong bag.gd), sau đó bộ đàm báo hướng có súng, cách 36–64 mét. Lượt đo sau thay đổi này: xem dưới.

Thời gian hạ 24 zombie của 20 cách kết hợp (qa/combo_power.gd), chậm nhất chia nhanh nhất: súng trường 1,6; tiểu liên đôi 1,46; súng lục 1,75; súng săn 2,22 (băng xuyên chậm nhất).

- Độ nguy hiểm 8, seed 5247 (bản có 50 giây súng lục đầu trận): lớp 6 thắng, lớp 9 và 14 gục ở khu 2 vì Alpha, lớp 2 gục ở khu 2 vì axit (thắng 1 trên 4).
- Sau khi có `LATE`: súng chính đến sau 59–60 giây hoặc 222–227 giây (bot vào trận trước khi kịp đi lấy).
- Bốn lượt ở seed 2024 dừng ở khu 3 vì một sự kiện nối tiếp mở màn hình thương nhân cũ. Đã chặn trong events.gd `follow`: có ba lô thì mỗi khu chỉ một sự kiện, không có thương nhân.
- Chạy lại sau khi sửa, giá mới nhất và có vùng rộng: độ nguy hiểm 3, seed 2024: lớp 3, 8, 13 thắng (909–932 giây), lớp 0 gục ở khu 3 vì axit. Độ nguy hiểm 8, seed 5247: lớp 6 thắng, lớp 2 gục ở khu 2. Súng chính sau 64–65 giây (một lượt 233 giây). Phế liệu còn 241–272 cuối lượt, trước đó 252–616.
- Cộng lại ở mức Chuẩn: thắng 18 trên 20 lượt.

### 25/12/2026: ghép phần việc của các nhóm

Đã chạy, đều qua: nạp toàn bộ script; beasts, horrors, gore, recipes, late, bag, expedition, persistence, builds, menus2; spectacle (chỉ phần ảnh). 21 vùng rộng dựng được, 2 tới 4 giây mỗi vùng khi máy rảnh, vùng đầu tiên trong một lượt 13 giây.

Sửa trong lúc ghép: đòn lăn của quái 104 báo trước 0,85 giây nên luật công bằng luôn chặn, nay 1,1 giây; nhà đè lên lò đốt ở Mercy Clinic; điểm vào ngoài đất ở Last Fill; "boat" không có màu làm lỗi Iron Yard; hươu gai phun axit; tiếng nhện, tiếng cắn và tiếng xé thịt chưa được gọi.

Chưa chạy: events_mix (quá 2 phút), feel, guns, combos_*, reactions, mobile, phone, layout, lots, rooms, destruction, sections, cân bằng BAL trong combo.gd, tốc độ khung hình. Nhật ký còn dòng "Lambda capture at index 0 was freed", chưa tìm nguồn.

### Music (25/12/2026)

Nhạc cũ (ba vòng lặp mono 24 giây) được thay bằng 12 file trong `game/music/`, 44,1 kHz stereo, khoảng 10 MB. `node qa/score.cjs` soạn và tổng hợp lại toàn bộ trong khoảng 2,5 phút; `node qa/score.cjs day` chỉ dựng một bài; `node qa/score.cjs check` giải mã và đo.

- **Chủ đề:** D E F rồi rơi xuống A, hai nốt ngắn và một nốt dài. Có trong mọi bài.
- **Bốn lớp khi chơi:** day, night, tense, assault. Cùng 120 nhịp/phút, 48 ô nhịp, đúng 4.233.600 mẫu, cùng hợp âm. Chạy trong một `AudioStreamSynchronized` nên không lệch nhau.
- **Bài riêng:** alpha (150 nhịp/phút, 70,4 giây), menu (80 giây).
- **Đoạn ngắn:** Alpha tới, hạ Alpha hoặc thắng, gục, đồ hiếm, đợt lớn bắt đầu, đợt lớn qua.
- **game/score.gd** quyết định lúc nào phát gì. Trống của đợt lớn chỉ vào ở đầu ô nhịp. Bài Alpha bắt đầu đúng lúc đoạn báo Alpha dứt (3,2 giây). Tạm dừng thì nhạc nghe như qua tường. Bus riêng tên "Music". File nạp ở luồng phụ.
- **Đã chạy:** `qa/score.gd` (lớp đồng bộ, chỗ nối vòng lặp lệch 0 mẫu, từng trạng thái phát đúng bài).
- **Chưa làm:** chưa ai nghe bằng tai. Chỉ mới đánh giá bằng số đo và ảnh phổ, chưa thử trên điện thoại.

### 25/12/2026: hoạt ảnh nhân vật

- `game/footwork.gd` (mới) giữ bàn chân, lò xo thân người và bảng đòn đánh; phần chạy mỗi khung hình nằm trong `actor.gd` (`shamble`, `strike`, `swing`, `stand`). Chỉ là hình ảnh: sát thương vẫn rơi ở 0,18 giây, tầm với và tốc độ không đổi.
- Zombie thường có tám kiểu đánh theo loại và theo cơ thể: ôm cắn, lao người, giáng hai tay, cào hai nhịp, vung một tay (khi mất tay kia), ngửa người rồi mổ, chộp chân khi bò, húc đầu khi mất cả hai tay. Chó có đòn vồ riêng.
- Bàn chân đứng yên trên đất khi bước. Bị bắn thì thân bật theo phía trúng rồi lắc về; bị đẩy mạnh thì lùi loạng choạng; xác nảy nhẹ và tay nằm xuống đất.
- Nhân vật chính và đồng đội: đi ngang bước chéo chân, đi lùi bước lùi (trước đây hông xoay ngược 180 độ), đứng xoay thì bước chân theo, ngả người khi chạy và dừng, mắt nhìn súng khi thay đạn. `qa/motion.gd` đổi một điều kiện cho khớp.
- Quái biển, thú và quái dị: đòn đánh tắt dần thay vì biến mất trong một khung hình; đòn tại chỗ giáng đúng lúc có sát thương.
- Xem lại: `QA_FILM=walk QA_SCENES="walk;bite QA_SET=6,2 TAG=heavy"` với `qa/film.gd`, danh sách cảnh ghi ở đầu tệp.

### 25/12/2026: cháy nổ, tiếng súng, luật theo khu

- **Nổ:** chớp trắng một khung hình, cầu lửa nở ngay, mảnh cháy bay kèm vệt khói, vòng bụi, máy quay giật ra ngoài. Ánh sáng nổ đổi từ vàng chanh sang cam. Đã xem phim nổ đất, lựu đạn, nhà và xe (`qa/film.gd`, `qa/film_fx.gd`).
- **Súng:** chớp đầu nòng lớn hơn và nhuộm theo hệ đang gắn, sương máu khi trúng, dấu đỏ ở tâm ngắm khi hạ, dấu vàng khi chí mạng. Đã xem đủ 20 kiểu hệ × dạng (`qa/film_mix.gd`).
- **Âm thanh:** khoảng 300 mẫu 44,1 kHz, mỗi tiếng 2 đến 5 bản khác nhau (`qa/studio.cjs`, `qa/more_sounds.cjs`). Bus "Loud" cho súng và nổ, các tiếng khác tự lùi xuống khi có tiếng lớn. Đo bằng `qa/ears.cjs`, **chưa ai nghe bằng tai**.
- **Luật theo khu:** một trong hai thẻ chọn khu có thể mang một luật khó (15 luật, `TWISTS` trong protocols.gd) chỉ áp dụng ở khu đó, đổi lại Alpha rơi thêm một món hiếm. Lượt đầu tiên của người mới không có. Kiểm tra bằng `qa/twists.gd`.
- **Chỉ còn khu rộng trên thẻ:** `Routes.open` bỏ 12 khu đường thẳng cũ. Từ khu thứ hai, thẻ lấy từ cả danh sách đầu và cuối.
- **Cài đặt:** âm lượng hiệu ứng và nhạc chỉnh theo thanh (100, 80, … 0). Trang giới thiệu có toàn văn giấy phép của Godot, thư viện và phông chữ.
- **Kỷ lục:** trang lịch sử tô vàng lượt thắng nhanh nhất, hạ nhiều nhất, nhiều tiền nhất. Trang thắng báo kỷ lục mới.

### 25/12/2026: cây cháy, bố trí nhà, chạy thử không hiện cửa sổ

- **Cây:** bom, lửa và đạn mạnh làm từng cây gãy riêng. Cây bắt lửa, cháy 7,5 đến 11 giây, lan sang cây gần, rồi đổ khi còn cháy hoặc đứng lại thành than. Trạng thái được lưu (`game/timber.gd`, `qa/timber.gd`).
- **Nhà:** ở các vùng rộng, nhà tự lùi khỏi mép đường và cả đường phía sau; lô không đủ chỗ thì nhà sang lô khác. Thùng đồ và vật phẩm rơi vào góc kín được dời ra chỗ tới được, kể cả khi tải lượt cũ (`unseal` trong `story.gd`).
- **Cuộc gọi hỗ trợ và sự kiện** thứ hai chọn chỗ khác với cuộc đang diễn ra.
- **Chạy thử:** `qa/tool/hide.cs` mở game trên một màn hình nền riêng, không hiện cửa sổ và không có tiếng.
- **Tên game:** chốt là Hordefall Protocol. Thư mục lưu cũ tên RotGun vẫn được đọc.

### 25/12/2026: cảnh đêm

- Đã xem 14 vùng ban đêm ngoài đường và trong nhà, cùng một đám 25 zombie, đối chiếu với ảnh tham chiếu 06.
- **Đèn pin** bắt đầu ngay ở nòng súng và sáng hơn, trước đó luồng sáng nằm rời cách nhân vật hơn hai mét.
- **Ánh trăng** bớt xanh: xe, biển và quần áo giữ màu riêng trong bóng tối.
- **Mép nền lát** (gạch, bê tông, ván) được làm trơn bằng 16 ô quanh mép trong `ground.gdshader`, không còn bậc thang. Chỉ các điểm ảnh ở mép mới tốn thêm.
- **Bầy zombie của vùng** tụ quanh một cái xác khi không có cửa nhà hoặc xe đủ chỗ (`haunt.gd`).
- Qua: weather, dusk, color.
