# Bản mobile: trạng thái làm việc (cập nhật 2027-01-02)

Yêu cầu của chủ dự án: làm lại toàn bộ art rồi gameplay theo `docs/Hordefall Protocol hướng thiết kế bản mobile.md`; về content "cho bạn mọi quyền"; chạy thử phải ẩn cửa sổ; KHÔNG làm battle pass, thẻ tháng, mùa; "ui ux element … chưa hợp theme" (đã làm lại, xem mục Giao diện). Ổ C gần đầy: đồ nặng để ổ F hoặc G.

## Quyết định

- Dự án Godot 4.7.2 ở `mobile/` (dọc 1080×1920, GL Compatibility). `game/` là bản PC, không sửa. `mobile/.godot` là junction sang `F:\HordefallAssets\godot_cache\mobile`.
- Art: ảnh concept (Meshy text-to-image) → Meshy image-to-3D → rig `unity_humanoid` → clip từ `F:\RigLibrary\01-Meshy` chuyển bằng Blender. Ảnh concept dùng làm ảnh 2D của UI.
- Súng là con của Skeleton3D (`rig.equip`), `Hold` đặt `n.transform` trong hệ khung xương. Đừng quay lại `top_level`.
- GDScript: `trait` và tên lớp gốc (`Skin`) không dùng làm tên được. Thêm file có `class_name` thì chạy `--headless --import` một lần.
- Tám vùng đã xây (`D.BUILT_STAGES = 80`).

## Giao diện (làm lại: "đồ nghề khu cách ly")

- `mobile/src/plate.gd` (`class_name Plate extends StyleBox`, tự vẽ bằng `_draw`): tấm cắt vát lệch góc, nhân chất liệu thép xước (`art/ui/ui_steel.jpg`) hoặc sơn tróc (`ui_paint.jpg`, tự chọn theo độ bão hòa màu), viền mòn chín mảnh (`ui_wear.png`), đinh tán (`ui_rivet.png`), sọc cảnh báo (`hazard` ở gờ nút, `stripes` cả tấm, `tape` dải trên), vạch đồng hồ (`ticks` cho thanh máu). Vùng giữa nút sơn được phủ sạch để chữ dễ đọc.
- `Kit.box()` trả về `Plate` nên mọi màn tự đổi. Thêm `Kit.tape()`, `Kit.theme()` (thanh cuộn). Bảng màu ấm (thép ô liu, vàng cảnh báo), chữ tiêu đề và nút dùng `fonts/BigShouldersStencil-ExtraBold.ttf` (OFL, đủ dấu tiếng Việt).
- Chất liệu sinh bằng `python tools/mobile/ui_tex.py` (không tốn credit).

## Công cụ

- Chạy thử ẨN: `sh /f/HordefallAssets/qa/hg.sh <giây> <tên log> "<tham số engine> -- --qa=<tên> --save=<tên>" [ENV=1]`. QA: `play` (`--stage --lv --tier --els=a,b --speed --mode=elite|night|daily|weekly|endless|range --rules --wild`), `ui`, `ui2`, `ads`, `boot`, `holds`, `menu_hold`, `cast`, `newcast`, `props`. Chạy nhiều ải: `sh /f/HordefallAssets/qa/runset.sh 13 18 20`; tất cả: `sh /f/HordefallAssets/qa/checks.sh`. `HF_HURT=1` in từng đòn trúng tướng. Ảnh menu: thêm `--resolution 900x1600`.
- Meshy: `sh /f/HordefallAssets/tools/c3d.sh <meshy_img|batch3d|cloud3d> ...`, chiến dịch `hordefall_mobile`, đã tiêu 3.811 trên trần tự đặt 3.900 (mỗi nhân vật khoảng 44: ảnh 4, dựng 35, xương 5).
- Đóng gói model: `tools/mobile/pack.py` + `assets.json`; clip: `retarget.py`. Blender 4.5.9 và Godot ở `C:\Users\Winka\.cache\runavelle-tools\`.
- Ảnh thử: `F:\HordefallAssets\qa`. Ảnh cửa hàng: `F:\HordefallAssets\store\<ngôn ngữ>\phoneScreenshots` (junction, không vào git).

## Mã nguồn `mobile/src`

`data.gd` (D), `g.gd` (G: bản lưu, ngày, tuần, nhiệm vụ, trại), `battle.gd` (`setup([n, opt])`, opt = mode, rules, boss, wild), `quests.gd`, `stages.gd`, `heroes.gd`, `armory.gd`, `result.gd`, `shell.gd`, `hud.gd`, `rig.gd`, `hold.gd`, `arena.gd` (THEME mỗi vùng), `fx.gd`, `kit.gd`, `plate.gd`, `main.gd`. Của agent phát hành: `cloud.gd`, `market.gd`, `shop.gd`, `account.gd`.

## Nội dung đã có

- (Trước đợt 2027-01-02) 8 tướng + 6 ngoại hình, 10 súng, 5 vùng × 10 ải, 19 loại zombie, 5 Alpha (Khổng Thú, Đồ Tể, Cai Ngục, Quân Vương Băng, Chúa Dịch Bệnh), luật riêng mỗi vùng, nhiệm vụ "Săn mục tiêu".
- Trùm riêng (2027-01-02, commit `f0a6239`): `zero` Bệnh Nhân Số 0 cho trùm tuần (đổi hệ mỗi phần ba máu, đòn lửa mới `blaze`, `D.SIG_OF`), `deathless` Kẻ Không Chết cho Vô tận (đứng dậy một lần với 40% máu, mỗi lần quay lại học thêm một đòn). Bot: trùm tuần thắng 2/2 sau chỉnh (máu 3.000), Vô tận trụ hơn 390 giây, 0 lỗi. Chưa xem ảnh trong trận của đòn mới.
## Đợt nội dung 2027-01-02 (duyệt: "duyệt hết, nâng trần credit lên 5.500, bỏ súng pháo sáng"; commit `f0a6239`, đã push)

- Tướng (4): `chemist` Nhà Hóa Học (`flask`; chiêu: mọi con dính hệ nổ phản ứng), `pilot` Phi Công (`flare`; trực thăng `strafes`), `courier` Người Đưa Tin (`slide`; chậm cả bầy, bắn và nạp gấp đôi), `firefighter` Lính Cứu Hỏa (`foam`; vòi rồng). Mở ở ải 15, 25, 45, 50. Kỹ năng kéo dài nằm trong `battle.gd::_skills`.
- Súng (4): `nailgun` (đinh `z.nails`, nổ khi đổi súng), `acid` (dòng + vũng, hệ axit), `sawgun` (`Shot.saw`, nảy mép đường), `railgun` (`kind: rail`, `GunRt.charge`). Tư thế riêng trong `hold.gd`: `nail`, `spray`, `saw`, `lance`. Mở ở ải 12, 45, 50, 75.
- Địch (8): `leaker` (vệt xăng `fuel`, `_ignite`), `welder` (nón lửa), `glow` (tăng tốc bầy), `conductor` (dây điện giữa hai con), `hatchling` (bầy 6), `brood` (đẻ kén `_lay_pod`), `mender` (hồi máu), `marksman` (ngắm rồi bắn, trạng thái 10). Logic riêng: `_zed_own`, `_things`.
- Trùm: `gasking` (đòn `fuel`), `storm` (đòn `grid` + `pull_t`), `omega` (đổi hệ như `zero`, đẻ kén), `twin_fire` + `twin_ice` (tinh anh lớn vùng 6 đến 8; `twin_wait` 7 giây).
- Vùng 6 `fill` (thùng nổ dây chuyền trong `_barrel_boom`; nhiệm vụ `pump`), 7 `reactor` (dải điện mỗi 9 giây; nhiệm vụ `cores`, hạn 170 giây), 8 `hive` (`squeeze`: tường khép, mỗi phản ứng đẩy lùi 0,45 m; nhiệm vụ `nests`). `D.BUILT_STAGES = 80`. Kén và ổ là phần tử của `barrels` có cờ `prey`.
- Meshy: chiến dịch đã tiêu 5.465 trên trần 5.500 (còn 35: KHÔNG tạo thêm model khi chưa hỏi). Bốn model phải gắn xương bằng `cloud3d rig --model <file>` vì tài khoản gốc hết credit.
- `art2d.py` ghi đè 20 chân dung cũ: sau khi chạy phải `git checkout` lại các file bị sửa trong `mobile/art/ui`.
- Bản vá dùng `scratchpad/gp.py` (giữ kiểu xuống dòng từng file; `hold.gd`, `arena.gd` là CRLF, `battle.gd`, `data.gd` là LF).
- AAB: tài nguyên game nằm trong gói cài kèm (`assetPackInstallTime`, 134,5 MB ở bản mã 3), phần gốc chỉ khoảng 60 MB, nên mốc 200 MB không phải là vấn đề như đã lo.
- Sửa cân bằng chung (ảnh hưởng mọi vùng): `react()` giới hạn `src` ở 1,5 lần một phát của súng mạnh nhất (trước đó vũng của phản ứng tự nuôi phản ứng kế, ra đòn hơn 1 triệu ở cấp cao); trùm chỉ chịu một vũng mỗi nhịp (`Zed.pool_t`). Gỡ lỗi: `HF_BOSS=1` in từng đòn trúng trùm.
- Kết quả `sh /f/HordefallAssets/qa/checks.sh` (đã mở rộng: menu, `weekly`, `endless`, ải 1 đến 80) sau mọi sửa: 0 lỗi script; `boot`, `ads`, `ui`, `ui2` (vi, en), `uikit`, `menu_hold` qua; bot thắng 76/80 (thua 10, 31, 35, 80). Ải Tinh anh lớn dao động (15, 45, 65 có lượt thua, chạy lại thì 15 và 65 thắng). Omega (ải 80) thắng 1/3. Trùm tuần `zero` hạ xuống máu 2.400, sát thương 14,5: bot thắng 1/3. Lõi Bão 11.000 máu, Omega 4.600.
- Thời gian hạ Alpha phụ thuộc mạnh cặp hệ của bot: ải 60 với băng+điện 63 giây, với lửa+axit 226 giây; ải 70 với băng+điện thua ở 360 giây (trước khi tăng máu), với lửa+axit 41 giây.
- Đã xem ảnh: concept, model trong game (một phần), mặt đất ba vùng, tư thế cầm bốn súng mới (`holds_new.jpg`). CHƯA xem ảnh: nhà và cảnh hai bên đường ba vùng mới (hướng quay), hiệu ứng kỹ năng bốn tướng, tường thịt, dải điện, vệt xăng cháy, màn tướng và kho súng với 12 tướng và 14 súng.
- Commit và push: chủ dự án cho làm luôn, không cần hỏi (2027-01-02). KHÔNG tải lên Play khi chưa được bảo.

## Đợt hoàn thiện (2027-01-02, tiếp)

Chủ dự án: "làm hết theo thứ tự đó, bỏ quạ chúa với ong chúa", trực thăng dựng bằng mã như agent trước. Cân bằng để sau khi game hoàn chỉnh.

- **Cách agent trước dựng trực thăng** (`old/heli_model.gd`): một bảng mặt cắt `FRAMES`; `pt(z, k, side)` cho điểm trên vỏ, `out()` cho pháp tuyến; đường ghép tấm, đinh tán, sơn tróc, kính đều vẽ bám lên đó; xác cháy `wreck()` dùng lại đúng bảng này nên nhìn ra cùng một máy. Bộ hình khối ở `old/geometry.gd` (`box, solid, rod, loft`), `old/landmark_parts.gd`, `old/garage.gd` (`face`, `material`).
- **Trực Thăng Nhiễm** (`gunship`): `src/heli.gd` (thân cũ + phần thịt tự dựng bằng lớp `Goo`, `Heli.crash()` cho xác và mảnh văng), `shaders/flesh.gdshader`, `shaders/glaze.gdshader` (lớp phủ chớp trúng đạn, băng, hệ cho vật liệu không có biến riêng). Logic ở `battle.gd`: `_flyer`, `_flyer_turn`, `_flyer_falls`; `Zed.alt` là độ cao, trên `REACH_UP` thì dao kiếm và vũng trên đất không với tới; cờ `falling` giữ ải chờ nó rơi. Trùm tuần xoay ba con: `["zero", "spire", "gunship"][wk % 3]`.
- **Chó** không có xương: `shaders/dog.gdshaderinc` bẻ chân, đuôi, cổ quanh khớp; biến `gait` (pha, mức chạy, cắn, đồng hồ). **Khiên** dựng bằng mã: `src/shield.gd`.
- **Dạng đạn** đủ 5 cho súng phun (`_stream_form`), ray (`_rail_form`, `_rail_line`), điện (trong nhánh `beam`).
- **Nạp bản đồ cũ**: lần đầu mỗi phiên tốn khoảng 5 giây biên dịch mã `old/`; giờ `main.gd::read_ahead()` nạp nền sau màn chính, và `src/wait.gd` là màn chờ. `old/audio.gd` là bản câm (bản đầy đủ ở `game/`), `feel.warm`, `flesh.ready_up`, `threat.spawn` bỏ phần không dùng khi chạy làm nền cho bản mobile. ĐỪNG `preload` thứ gì của `old/` từ mã dùng ở menu: nó kéo cả đống mã cũ vào lúc mở game (`heli.gd`, `shield.gd` dùng `load` khi cần).
- `mobile/old` từ 109 MB còn 22 MB (bỏ nhạc, âm thanh, thân nhân vật, ảnh không dùng; `tools/mobile/port_old.py` có danh sách `LEAN`).
- **Ụ súng** của Kỹ Sư dựng bằng mã (`src/turret.gd`, phần tên `head` xoay), đặt cạnh tướng; trước đó là khẩu súng trần nằm trong người tướng.
- **Chất liệu**: 3D dùng nén VRAM (`compress/mode=2`, ETC2), giao diện WebP mất dữ liệu 0,85; trên điện thoại 191 còn 85 MB. Ảnh mới thêm phải chọn đúng kiểu này trong `.import`. `Kit.drop()` bỏ ảnh menu khi vào trận.
- **Android (máy ảo 4 GB, `-gpu host`)**: mở đầu 4 giây, sảnh 9 giây, dựng bản đồ 6,5 giây, khung hình đầu 16 đến 18 giây (dịch shader; máy ảo không giữ được bộ đệm shader), trong trận 37 hình/giây. 2 GB RAM thì cạn bộ nhớ và gần như đứng. `-gpu swiftshader_indirect` không chạy được game. Nhật ký `TITLE`, `CAMP`, `READ AHEAD`, `OPEN`, `FIRST PICTURES` in mốc thời gian (`adb logcat | grep godot`). Chưa đo trên điện thoại thật.
- `read_ahead()` chỉ chạy khi sảnh đã hiện và sau khi nạp hết mã trong `src/`, vì lúc nó biên dịch mọi lệnh `load` mã khác phải chờ.
- Bản cài: `python -X utf8 tools/play/build.py phone` ra `F:\HordefallAssets\release\out\Hordefall-phone.apk` (chỉ ARM 64-bit); `test` có thêm x86_64 cho máy ảo; `aab` cho Play.
- Kiểm tra sau đợt này: menu, quảng cáo, chế độ đêm, trùm tuần, vô tận không lỗi; 23/24 ải mẫu thắng (thua 55). Trực thăng: súng khoảng 121 giây, hai dao kiếm 244 giây (để dành lúc cân bằng).
- QA mới: `heli` (ảnh trực thăng và xác), `kit` (khiên, chó), `loadtime --regions=0,1 --split` (từng khâu nạp bản đồ). Ngoài repo: `F:\HordefallAssets\qa\forms.sh "<súng>" "<dạng>"`, `review.sh heroes|lands|spire`. Bộ tự chơi giờ biết đổi vũ khí khi cầm dao kiếm (trước đó không bao giờ đổi, nên số đo dao kiếm cũ bị thấp).

## Cân bằng và kết quả chạy thử (bot, cấp tướng = số ải, chạy ẩn)

- Máu Alpha nhân `0.75 × (1 + 0.36 × vùng)`; Khổng Thú 4.800 máu, sát thương 16.5; Cai Ngục 6.800; Quân Vương Băng 5.000, gai băng nhẹ và ngắn hơn; kẻ mang đồ máu ×10, tốc 2.9; đặt bom ngoài vùng 1 có 35 giây.
- 50 ải: 0 lỗi script. Bot thắng 44/50 ở lượt đầu (lúc máy đang chạy việc khác); chạy lại riêng thì 13, 34, 43 thắng 2/2, 38 và 40 thắng 2/3, ải 10 thắng 2/3 sau khi giảm Khổng Thú. Alpha: 20 khoảng 100 giây, 30 khoảng 46 giây, 40 khoảng 130 giây, 50 khoảng 90 giây.
- Ác mộng (ải 4, cấp 30) chạy một lượt không lỗi. `ui`, `ui2` (vi, en), `ads`, `boot`, `menu_hold`, `uikit` không lỗi.

## Phát hành (xem `doc/RELEASE_STATE.md`)

- Bản 1.0.0 mã 2 đã gửi duyệt ở kênh thử kín. Bản tiếp theo phải là mã 3 (`mobile/export_presets.cfg`), build bằng `python -X utf8 tools/play/build.py aab`. KHÔNG tải lên hay gửi duyệt khi chủ app chưa bảo. Ảnh cửa hàng trên Play còn là giao diện cũ.

## Đưa map cũ vào mobile (bắt đầu 2027-01-02)

Chủ dự án quyết: "đưa map cũ vào luôn, đưa cả art nhà cũ vào luôn, làm luôn quay video tôi coi thử"; "thay hẳn 80 ải đường thẳng, các map cũ có thể cắt 1 khu ra làm ải". Giữ màn hình dọc (tôi tự chọn, chưa được trả lời).

- Cách làm: bản cũ (`game/`, giữ nguyên làm kho) được chép sang `mobile/old/` bằng `python -X utf8 tools/mobile/port_old.py` (đổi mọi `res://` thành `res://old/`; từ nay `mobile/old` là bản sống). 8 shader global của bản cũ đã thêm vào `mobile/project.godot`.
- Bản cũ làm "máy chủ thế giới": tạo `res://old/main.tscn` với `preview=true` (không đọc save, `_process` dừng sớm), `start(false,"expedition")`, đặt `op.s.map`, `begin(120)`. Dùng lại `game.resolve`, `game.shot_limit`, `game.flow`/`nav_cell`/`follow_flow`, `arena.wreckage.shot/pressure/update`, `arena.walls` (hộp xoay `[tâm, yaw, nửa cỡ]`). Thử bằng `mobile/qa/oldworld.gd` (`--qa=oldworld --map=7`).
- Chỉ số khu cũ cho 8 vùng mobile: suburb 0, mall 3, lockdown 5, silence 16, marsh 14, fill 7, reactor 22, hive 28. Mỗi ải = một quận (`DISTRICTS`) của khu.
- ĐÃ CHẠY (2027-01-02): `mobile/src/arena_open.gd` (`ArenaOpen extends Arena`) đặt trận đấu lên một đoạn đường gần thẳng của khu cũ. Nút `Battle` được xoay và dời vào đoạn đường đó (`transform = ao.frame3`), nên toàn bộ nhiệm vụ, trùm, luật vùng giữ nguyên toạ độ "x ngang đường, -z dọc đường"; bản cũ đứng yên ở toạ độ thế giới (`top_level`). `ArenaOpen` đổi điểm qua lại (`w()`, `l()`) và trả lời: `resolve` (tường bản cũ + biên ±30 m quanh đường), `blocked`/`shot_hit` (đạn dừng ở tường, tường nhận sát thương), `blast` (nổ → `wreckage.pressure`), `steer` (địch theo `flow`), `spot` (điểm thả địch phải tới được), `ground` (cao độ), `tick` (đồng bộ người chơi cũ, `follow_flow`, `update_effects`, ẩn mái). `Arena` gốc có sẵn các hàm này ở dạng rỗng. Bật bằng `opt.open` (QA: `--open`); CHƯA bật mặc định cho 80 ải.
- `old/main.gd` có thêm `hosted_map` (đặt khu trước `begin`). Trời: ép quang đãng 13 giờ qua `op.weather`.
- Đã thử (bot, ẩn): ải 51 trên Interstate North (Last Fill) thắng 111 giây; ải 3 trên Maple Avenue (Dead Suburb) thắng 85 giây; đi vào nhà, nổ tường, mái ẩn: 0 lỗi script. Dựng thế giới mất khoảng 8 giây trên PC (chủ yếu nạp 321 script lần đầu), chưa đo trên điện thoại.
- QA mới: `qa/oldworld.gd`; `qa/play.gd` có `--open`, `--tour=T` (đi tới nhà gần nhất, nổ 4 phát, vào nhà), `--until=T`. Quay phim: thêm `--write-movie F:/HordefallAssets/video/x.avi --fixed-fps 30 --resolution 720x1280` vào phần tham số engine của `hg.sh`.
- Còn lại: bật mặc định và quét 80 ải (tìm ải kẹt vì đường cong, vật nhiệm vụ rơi vào nhà, điểm không tới được); camera/luật gắn với hành lang (tường thịt, cưa nảy lề, cổng chắn) cần xem lại; giảm thời gian dựng; cắt file cũ không dùng (`mobile/old` 109 MB); đo trên điện thoại; âm thanh phá hủy của bản cũ đang tắt.

## Phản hồi sau video đầu (2027-01-02): âm thanh, máu, nhắm theo cần

Chủ dự án: "âm thanh chưa tốt, chỉ có âm bắn súng là tạm ổn… đi lấy âm nguồn free"; "bắn zombie cần máu me nhiều hơn nữa, cả dưới đường, khi bắn dính, cường độ mạnh"; "nên cho cơ chế tự nhắm bắn hướng cần luôn, hướng tự động bắn cũ giữ nguyên".

- Âm thanh: 96 file CC0 (OpenGameArt, 30 gói) do agent Sonnet gom, nằm ở `mobile/sfx/f/` cùng `CREDITS.txt` và `manifest.json` (nguồn từng file). Bản gốc và gói tải ở `F:\HordefallAssets\audio_src`. `Sfx` tìm trong `sfx/f/` trước, thiếu thì dùng file cũ (`Sfx.OLD`); tiếng súng giữ file cũ. CHƯA AI NGHE: agent và tôi chỉ đo độ dài, độ lớn. Thế thân cần nghe trước: acid_sizzle, boom*, hero_hurt, dash, wind_loop. Giấy phép cần lưu ý: hai gói của qubodup (gore_burst, wood_break, collapse) và ice_freeze2 ghi CC0 trên OpenGameArt nhưng làm lại từ thư viện khác, chưa kiểm ở nguồn gốc. Bỏ một tiếng: xoá file trong `sfx/f/`.
- Điểm phát mới trong `battle.gd`: flesh_hit (trúng), gore_splat/gore_burst (chết), zed_idle (rên định kỳ), zed_attack, spit, scream, brute_roar, step (bước chân), dash, power_ready, heal, boom_big, wind_loop (`Sfx.ambience`); `arena_open.gd`: wood_break, debris khi nhà vỡ.
- Máu (`fx.gd`): multimesh `_stains` 640 vết nằm lại (kiểu `SPLAT` trong `shaders/fx.gdshader`), vũng loang dưới xác, vệt theo hướng đạn, giọt rơi để lại vết (`P.mark`), mảnh thịt, địch dưới 60% máu kéo vệt; trúng là văng (không còn 50%), đòn nặng văng nhiều hơn; có trần giọt mỗi giây (`_blood_left`). Theo tuỳ chọn `G.s.blood`. Khung hình PC ở ải đông giảm từ khoảng 175 xuống 113 đến 138: cần đo trên điện thoại.
- Nhắm theo cần (`_pick_target`): khi cần đẩy quá 35%, địch trong khoảng 39 độ quanh hướng cần (`AIM_COS`) được bắn trước; không có ai ở đó hoặc cần đứng yên thì luật cũ. Bot không dùng (giữ số liệu cân bằng).
- Sửa kèm: `d3()` cho vectơ hướng (vì `v3()` cộng cao độ ở map cũ); dấu hiệu HUD của địch sau lưng camera không còn gây lỗi vẽ đa giác.
- Vật rơi trong trận (`_pickup`): phế liệu (bánh răng, tiền nâng cấp, tự hút trong 3,2 m), bản vẽ (xanh dương), túi cứu thương (hồi 25% máu), lõi đột biến (xanh lá, gắn đột biến ngẫu nhiên cho súng đang cầm), rương súng (vàng, súng tạm 10 giây).

## Đợt "cảm giác chơi" (2027-01-02, đang làm)

Chủ dự án, lần lượt: "bỏ cái đó, nhìn không hợp" (ngã rẽ lối êm/lối dữ); "bỏ các text như nhiều con đang dính hệ… màn đầu nên giới thiệu cơ chế và các màn sau bỏ hẳn"; "bỏ các event gây phiền toái như khởi động máy phát và các nhiệm vụ tập trung bắn zombie"; "các con số sát thương phải hiệu ứng đã mắt hơn, có màu tùy hệ"; "màu của đạn đã đúng luôn chưa"; "địch có nhiều kiểu chết, research cần thêm animation gì… hoặc làm bất kì gì tăng cảm giác chơi và chất lượng, làm hết… bạn tự do sáng tạo".

Đã làm và chạy thử (bot, ẩn, 0 lỗi script; ải 3, 4, 6, 8 thắng):
- Ngã rẽ: gỡ khỏi `_mission` (mã `fork`/`wild` còn nhưng không tới được), gỡ mô tả ở `stages.gd`, `qa/ui2.gd` kiểm "không có ngã rẽ".
- Dòng nhắc (`hud._hints`): chỉ ải 1 khi `G.s.cleared < 1`; thêm dòng nhắm theo cần; "ĐANG NẠP…" rút gọn.
- Nhiệm vụ (tôi hiểu: bỏ loại đứng trong vòng, đi kèm, chạy; mọi ải là bắn): `D.MISSIONS` = kill, hunt, nests, survive (Trụ vững 95 giây, không vòng), elite, sweep (Càn quét), hunt (vùng lẻ: nests), siege (Vây hãm 120 giây), swarm, alpha; vùng fill: survive → pump. Mã escort, generator, hold, rescue, flee, bomb, cores còn trong `battle.gd`; khôi phục = ghi tên vào `D.MISSIONS`. `stages.gd` `WHAT` có mô tả cho nests, pump, cores, survive, sweep, siege.
- Số sát thương: `fx.number` → `hud.world_number`; màu `Battle.NUM_COL` (lửa cam, điện xanh đậm, băng trắng xanh, axit xanh lá), 3 cỡ theo phần máu mất, bật trắng rồi lấy màu, bay cung, cỡ lớn có "!".
- Màu đạn: vốn đã theo hệ (`el_col(g.el)`); băng `a9ecff` gần trắng, sát màu điện `58c6ff` (chưa đổi bảng màu chung).
- Kiểu chết (`_kill`, `Zed.end`): băng đứng sững rồi vỡ vụn; axit chìm và tan; lửa cháy đen còn bốc lửa; điện `die_shock`; lực lớn hoặc quá tay thì nổ tung (chỉ khi bật máu); còn lại theo hướng trúng đạn. Clip mới trong `tools/mobile/clips_zed.json` (33 clip, dựng lại `art/anim/zed.glb` trên `zed_walker.glb`, `big.glb` trên `zed_brute.glb` bằng `retarget.py`; bản cũ ở `F:\HordefallAssets\cache\*_anim_before.glb`): die_blown, die_slow, die_behind, die_choke, die_gut, die_dying, die_knock2, hit2, hit3, jolt.
- Xác nằm lại 3 giây (`Zed.hold`, cấu hình thấp 1,2), quá 14 xác thì xác cũ tan sớm. Trúng đòn mất trên 18% máu thì khựng 0,2 giây (`flinch_at`). Khựng hình khi nổ tung hoặc hạ trùm (`_hitstop`). Vỏ đạn văng ra khi bắn.
- Hiệu năng PC ở ải đông trên map cũ: 55 đến 110 khung hình (trước đợt này 140 đến 180). Lần đầu mỗi loại địch xuất hiện bị khựng vì chuẩn bị 33 clip. CHƯA đo trên điện thoại: rủi ro lớn nhất hiện nay.
- Còn lại: quét 63 ải còn lại trên map cũ với bảng nhiệm vụ mới, bật map cũ mặc định; dọn mã nhiệm vụ không dùng nếu chủ dự án chốt.

## Phản hồi sau video v4 (2027-01-02, đã làm, chưa ai nghe/chơi thử)

- [x] Tiếng súng: 41 file CC0 trong `mobile/sfx/f/` (gun_*, flame, bullet_wall, wall_break), đã cân mức bằng `F:\HordefallAssets\audio_src\norm_guns.py` (súng nổ −17 dB, súng phun −19 đến −21), ghi công nối vào `CREDITS.txt`. Chưa ai nghe: cần nghe trước gun_launcher, gun_bow, gun_saw, gun_rail, flame, gun_cryo, gun_acid, gun_nail.
- [x] Hiệu ứng bắn riêng từng súng (`battle._fire`, `_gun_flash`, `SHOT_LOOK`, `fx.gd`).
- [x] Nhà chỉ mất máu khi bị bắn: đẩy cần về phía tường vỡ được, không có địch trong nón cần và không con nào trong 2,6 m thì tướng bắn tường (`_pick_target` + `ArenaOpen.breakable`, `_wall_hit`). Nổ phản ứng nhỏ không phá nhà.
- [x] HUD trên xếp lại: chân dung + thanh máu ngắn, mục tiêu là thẻ gọn, tạm dừng bên phải.
- [x] Bazooka (`data.gd` kind "rocket", mở ở ải 35): model và ảnh riêng từ Meshy (39 credit), tư thế vác vai; tiếng tạm dùng gun_launcher hạ tông.
- Trần credit chiến dịch `hordefall_mobile`: 5.550 (chủ dự án cho nâng 2027-01-02), đã tiêu 5.504.
- Map cũ: 40 ải đầu 36 thắng, 0 lỗi; đã sửa hunt, nests, đường cong; còn ải 41 đến 80; ải 25, 35 (tinh anh) bot chết. Map cũ chưa là mặc định (chỉ qua `--open`).

## Đợt nội dung 2027-01-02 (chủ dự án đã duyệt, ĐANG LÀM)

Duyệt: súng Laser, Cối, Hố Đen, Đạn Chùm, Đạn Nảy, Sóng Âm, Súng Lục Đôi + thêm súng kiểu rocket (Dàn Rocket, Tên Lửa Hủy Diệt); "các súng mạnh như vầy thời gian hồi đạn phải lâu hơn nhiều". Tướng: Điều Khiển Drone, Đội Trưởng, Huấn Luyện Thú, Thợ Máy, Lính Khiên ("1 tay cầm khiên đỡ đạn giảm dame"), Kiếm Sĩ ("1 vũ khí sẽ fixed ở kiếm đi chém zombie"). Trùm: Quạ Chúa, Trực Thăng Nhiễm, Tháp Tổ, Ong Chúa. Trần credit 6.800 (đồng ý 2027-01-02).

- [x] 9 súng trong `data.gd` GUNS (pistols, ricochet, sonic, mortar, cluster, laser, rocketpod, blackhole, hellfire), code trong `battle.gd` (`_fire` kind laser/pulse/orb, rocket có cluster/salvo, arc có `arc_h`, `_second_target`, `Shot.rico`), `hold.gd`, `sfx.gd` (tiếng mượn). Thử ẩn 5 lượt: 0 lỗi. Nạp: bazooka 6, launcher 3.8, railgun 3.4, mortar 5, cluster 5.5, rocketpod 7, blackhole 9, hellfire 11.
- [ ] Model súng: ảnh concept đủ 10 (`F:\HordefallAssets\concepts\gun_*.png`, cả gun_sword). Meshy: sword, hellfire xong. Tripo (`tripo_gen --std`, 30 credit, file ở `cache\tripo_gen\<tên>\<tên>.glb`): mortar xong, 6 cái còn lại + pistols đang dựng. Đóng gói: `assets.json` cần `"tris": 6000`, đường dẫn tuyệt đối, Tripo cần `"yaw": 90`. Sau đó `art2d` cho ảnh UI (hàm fit/trim, 512x256), chỉnh `hold.gd` GUN grip, xem `qa/holds.gd --only=`.
- [ ] CREDIT THỰC TẾ: 7 tài khoản Meshy báo 100 credit đều bị API từ chối (402), không dùng được. Dùng được: meshy2 còn 17, Tripo khoảng 670 trước 7 súng (tripo3/5/6/7). Chưa đủ cho 12 nhân vật + xương: cần chủ dự án quyết (nạp thêm hoặc cắt). Ảnh concept tướng/trùm CHƯA có (job soạn sẵn: `jobs/batch_n_a.json`, `batch_n_b.json`); `agy` bị chặn, không dùng.
- [ ] Code 6 tướng (quân đi theo: drone, lính, chó, robot; khiên; kiếm là ô súng cố định kind "melee") và 4 trùm (bay: chỉ trúng khi sà xuống hoặc súng tầm xa; Tháp Tổ đứng yên nhiều điểm yếu). Chưa bắt đầu.
- CẬP NHẬT: chủ dự án: "trùm bỏ chưa làm, làm tướng trước". Ảnh concept: Tripo `text-to-image` model `banana`, 5 credit (`F:\HordefallAssets\tools\tripo_img.py`, job `jobs/batch_n_t.json`); đã có 6 tướng (hero_droner, captain, handler, mechanic, shield, blade) + ally_robot, ally_dog, ally_drone. Lính của Đội Trưởng dùng `npc_survivor` có sẵn. Dựng tướng bằng `tripo_gen --std` (30), xương: Tripo rig 25 (biped spec unity) hoặc Meshy `cloud3d rig --model` 5 (meshy2 còn 17). Ngân sách sát: 8 model + 8 bộ xương vừa đủ.
- THỨ TỰ (chủ dự án 2027-01-02: "ưu tiên các task kia trước task này để sau"; tôi hiểu là làm xong tướng + vũ khí trước, ba yêu cầu mới dưới đây làm sau).
- QUY TRÌNH TƯỚNG TRIPO (đã chạy được): `tripo_img` (5) → `tripo_gen --std` (30, lưới 1,4 triệu mặt) → giảm lưới bằng `pack.py` với `F:\HordefallAssets\jobs\lowpoly.json` (kind prop, tris 14000, yaw -90, ra `cache\lowpoly`) → xương: Meshy `cloud3d rig --model cache/lowpoly/x.glb --name x_rig --height H --template unity_humanoid --confirm-upload --max-credits 5` (meshy2 còn 2 credit, hết) HOẶC Tripo `tripo_rig --glb ... --rig-type biped --spec unity` (25) rồi chuyển khung bằng `tools/mobile/tripo2meshy.py -- <tripo_rig.glb> <cache/cloud3d/757f85c96730/hero_captain_rig_meshy_rig.glb> <cache/conv/x_rig.glb> <cao>` → `assets.json` kind char → `pack.py` → import. Tải lại model khi tải hỏng: `tripo_refetch --name --account`. Chạy Blender từng cái một (chạy song song với game thì chết im lặng).
- TIẾN ĐỘ TƯỚNG: code 6 tướng xong (`battle.gd`: class Pal, `_pal`, `_pals`, `_swap_skill` drones/volley/sic/slam/bash/slash, `_ultimate`, khiên ở `hurt_hero` + `_shield_model`, kiếm `D.SWORD` kind melee; `data.gd` HEROES + bảng nhánh; `g.gd` hero_model mượn hero_striker khi thiếu model). Thử ẩn 6 tướng: 0 lỗi. Model trong game: droner, captain, mechanic (xương Meshy), shield (Tripo + chuyển khung), ally_dog (tĩnh, phi bằng lắc). Đang chờ xương Tripo: handler, blade, ally_robot; và dựng ally_drone. Ảnh chân dung 6 tướng đã có (`art/ui/hero_*.png`, `face_hero_*.png`). CHƯA: xem khiên cận cảnh, chỉnh chỗ cầm 9 súng mới + kiếm, ảnh UI, video, commit.
- XONG 2027-01-02: cả 6 tướng + ally_robot + ally_dog + ally_drone có model trong game; 9 súng + kiếm có model riêng (Tripo, trừ sword/hellfire/bazooka Meshy) và ảnh UI. Thử ẩn 6 tướng với model thật (`h7a..f`): 0 lỗi, fps thấp nhất 74 đến 83 trên PC. Khiên là khối dựng bằng code, gắn vào thân tướng (`Battle.shield_model`). Áo choàng Kiếm Sĩ: trọng số tay đã chuyển về hông (`tripo2meshy.py ... 0.12`), cận cảnh vẫn hở mặt trong màu đen khi khuỵu gối; ở góc máy chơi thì ổn. Chó chưa có xương (lắc + nhún). Credit còn: Meshy 2 (hết), Tripo khoảng 25 dùng được (tripo7) + lẻ; chiến dịch đã tiêu khoảng 6.285 trên trần 6.800. KHÔNG còn credit cho 4 trùm (chủ dự án đã hoãn trùm).
- CHƯA: video mới; tài liệu `docs/Hordefall-Mobile-Toan-Bo-Co-Che.md` mục 6 và 11 chưa cập nhật 6 tướng mới; tiếng riêng cho súng mới (đang mượn); chưa ai chơi thử.
- YÊU CẦU MỚI 2027-01-02 (sau khi chủ dự án đọc tài liệu cơ chế), CHƯA LÀM:
  1. "Đột biến súng thêm vài loại" (hiện 3: Tim đập, Gai xương, Móng vuốt).
  2. "trại cũng nên đa dạng hơn nữa" (hiện 3 phòng, và không mở được vì nhiệm vụ Giải cứu đã gỡ).
  3. "tướng lên cấp không cho sát thương, chỉ máu, nhưng mỗi vài cấp sẽ cho điểm kỹ năng, làm lại cây kỹ năng to hơn, đa dạng hơn, nhiều build hơn".
- BA YÊU CẦU TRÊN ĐÃ LÀM (2027-01-02, chưa ai chơi tay):
  1. Đột biến 9 loại (`D.MUTS`, mã theo chỉ số: 3 maw, 4 sac, 5 tendril, 6 marrow qua `_mag()`, 7 bile, 8 nerve).
  2. Cây kỹ năng: `D.TREE` (22 nút, 55 bậc), `D.BRANCHES`, 1 điểm mỗi 3 cấp (`D.tree_points`), lưu `heroes[id].tree`, `G.tree_of/tree_spent/tree_left`; áp trong `battle._make_hero` (biến `t_*`); màn hình `heroes._tree`. Cấp tướng chỉ cho máu (`D.hero_hp`); 3,5%/cấp sát thương dồn vào `D.gun_power`; `hpower` = `D.skill_power(cấp súng trung bình)`. Nút d1 (`t_skill`) tác dụng lên mọi chiêu đổi súng (sát thương, lượng hồi hoặc thời gian), d2 (`t_pal`) gồm cả tay sai Chiêu Hồn và ụ súng.
  3. Trại: `D.ROOMS` 10 phòng x 3 cấp, giá 1 / 2,5 / 6 lần giá gốc, mở theo `cleared`; lưu `s.camp`; `G.room_lv/room_v/rooms_built`; hiệu lực ở `battle._make_hero`, phần thưởng ải, `armory`, `quests`; màn hình `shell.camp_sheet`. Bỏ `G.camp(i)` và điều kiện người được cứu.
- Kiểm tra sau ba thay đổi: `checks.sh` 0 lỗi script; `ui2` vi/en qua; bot thắng 75/80 (thua 10, 31, 35, 48, 80; mốc trước đó 76/80, thua 10, 31, 35, 80; ải 10 chạy lại thắng 1 thua 1, ải 80 thua cả 2). Ảnh màn cây và trại: `qa/tree.gd` → `F:\HordefallAssets\qa\tree.jpg`. Video tướng và súng mới: `F:\HordefallAssets\video\hordefall_v6.mp4`.
- Tài liệu `docs/Hordefall-Mobile-Toan-Bo-Co-Che.md` đã cập nhật lần hai (18 tướng, cây, trại, 9 đột biến).
- 2027-01-02, lưỡi kiếm: `D.BLADES` (sword, katana cấp 6, knives cấp 12), lưu `s.blade`, `G.blade()/blade_open()`, chọn ở `heroes.gd`; `shell.gun_card` ô 2 hiện lưỡi; katana có `focus`, knives có `light`. Ảnh vẽ bằng Codex CLI (miễn phí: `codex.exe exec -C F:/HordefallAssets/gen/cx --skip-git-repo-check -s workspace-write --ephemeral`, exe trong WindowsApps\OpenAI.Codex_*), model phẳng từ ảnh bằng `tools/mobile/flat_blade.py` (Blender, không tốn credit). Thử ẩn: cầm đúng tay, 3 trận 0 lỗi script (26/27/33 mạng trong 24 giây), màn Tướng và Trại hiện đúng. QA: `--blade=id` (play), `--blade` (tree).
- 2027-01-02, hoạt ảnh chém: `clips_hero.json` thêm slash_r, slash_l, thrust, chop, spin (kho `01-Meshy/Fighting` 0219, 0097, 0240, 0242, 0091), dựng lại `mobile/art/anim/hero.glb` bằng `retarget.py -- <cache/cloud3d/3e0ac39bfc6f/hero_striker_rig_meshy_rig.glb> mobile/art/anim/hero.glb clips_hero.json` (bản cũ: `F:\HordefallAssets\cache\hero_anim_before_slash.glb`). `Hold.swing(anim, dur)`: lấy đoạn ra đòn (`_window`: lúc tay và ngực quay nhanh nhất) đặt lên thân trên (`UPPER`), IK nhả tay, lưỡi (`"blade": true`) bám bàn tay. `Rig.swing(clip, dur)`; `battle` gọi ở nhát chém và Bão Kiếm; `D.BLADES[*].swings`. Kéo dài lưỡi: `Hold.GUN[*].scale/stretch`. QA: `qa/swing.gd` (`--clip --gun --frames`), `holds --swing=clip`.
- 2027-01-02, map cũ mặc định: `Battle.OPEN_MODES` (chiến dịch, tinh anh, ác mộng, ngày, trùm tuần, vô tận); bãi thử giữ đường thẳng; QA `--corridor` ép đường thẳng. Kết quả bộ kiểm tra: `F:\HordefallAssets\qa\checks_last.txt`.
- 2027-01-02, DÙNG HẾT CREDIT (chủ dự án: "không còn khả năng nạp, dùng hết toàn bộ"): Tripo còn 0 ở mọi tài khoản, Meshy còn 2 + 1 (không đủ việc gì), chiến dịch 6.329 / 6.800. Đã mua: ảnh concept Tháp Tổ (5), model chưa màu v3.1 (20, `tripo_try.py`), phủ màu standard (10, tác vụ tạo ra do một yêu cầu dò thử bị nhận, ghi sổ bằng `tripo_take.py`), ảnh rìu và giáo (5 + 5). Giá thật: image-to-model không màu 20, `/models/texture` standard 10, nhận task id của tài khoản khác.
- Trùm Tháp Tổ `spire` (`D.ZEDS`, model `mobile/art/chars/boss_hive.glb`, 16.000 tam giác): `battle._tower`, không xương nên `_spawn` gắn AnimationPlayer rỗng; chết thì chìm vào axit (`_kill`, end 2). Trùm tuần tuần lẻ (`stages.gd`). Thử ẩn: bot súng thắng trong 98 giây (lúc máu 2700; đã nâng 3600), bot kiếm không tới được trùm vì đi đánh ấu trùng. Lưỡi thứ 4 và 5: `axe`, `spear` (model phẳng, `cut_backdrop.py` + `flat_blade.py`); chọn lưỡi bằng bảng `heroes._blades`.
- Codex CLI hết hạn mức tới 20:24 ngày 2027-01-02.
- 2027-01-02 (tối), làm lại cận chiến theo yêu cầu "làm hết luôn, nhớ có đường chém nữa cho rộng" và "class cận chiến thì chỉ cận chiến không cầm súng được, melee không thua kém bắn súng nhiều": `s.blades` (2 ô), `G.blade(slot)/set_blade`; `battle`: `lunge_t/lunge_cd`, `hdef.tough` 0.65, `hdef.leech` 0.012, không rơi súng tạm cho `sword`; `Fx.slash` (lưỡi liềm trong `_ribbons`); `Hold.guard` (thế thủ từ clip `walk_sword` / `idle`), `swing(..., mirror)` với `_mirror_pose` (tên clip có đuôi `~`); clip mới: walk_sword, walk_spear (chưa dùng), combo1, shove, upslash, reap; Lính Khiên `shove`. Đo bot: xem mục 5 tài liệu cơ chế. QA: `--blades=a,b`.
- Quy tắc model (2027-01-02): không dùng Fable; agent phức tạp Opus, đơn giản Sonnet.
- 2027-01-02 (khuya), MỞ KHO CHUNG, thay cho "chỉ cận chiến" ở trên: "giờ class nào cũng cầm cận chiến được, và class cận chiến cũng cầm súng được". 5 lưỡi nằm trong `D.GUNS` (mở ải 2/10/16/38/52), có cấp/bậc/hệ/dạng riêng; đã bỏ `s.blades`, `G.blade*`, `heroes._blades`, cờ `"sword"`. Dạng trên lưỡi: `battle._cut_form`. Cầm lưỡi: giảm 40% đòn, hồi 1,2% mỗi mạng (Kiếm Sĩ 50%, 2%; `tough`/`leech` ở hero), trùm/tinh anh hồi theo giây, địch khựng 0,22 giây. `_pick_target`: lưỡi chọn con gần nhất trong tầm; con áp sát dưới 1 m không bị coi là khuất (cả súng). QA: `--guns=katana,rifle --forms=a,b`; đặt `--hero` TRƯỚC `--lv` (nếu không tướng ở cấp 1).
- Kiểm tra trên `58ae106`: `checks.sh` 0 lỗi script, 80 ải trên map cũ thắng 77 (thua 10, 25, 80; bot cầm súng); ác mộng thắng, trùm tuần thua, vô tận tới đợt 12. Cả 18 tướng cầm lưỡi: 0 lỗi script.
- 2027-01-02, âm thanh riêng cho 10 súng (pistols, ricochet, sonic, mortar, cluster, laser, rocketpod, bazooka, blackhole, hellfire), 5 lưỡi (`blade_*`) và tiếng trúng (`cut_hit`, `cut_heavy`): 42 tệp trong `mobile/sfx/f`, trộn từ bản thu CC0 bằng `F:\HordefallAssets\audio_src\make_arms.py` (nguồn từng tiếng: `manifest_arms.json`; không dùng gói `rumble-fx` vì chưa rõ giấy phép). `Sfx` có bộ chặn đỉnh trên bus Master. Phim nghe: `qa/armsound.gd`, `F:\HordefallAssets\video\am_thanh_vu_khi.mp4`. Chưa ai nghe.
- 2027-01-02, viết lại hoạt ảnh chém (chủ dự án: "animation dùng kiếm có vẻ sai"). Lỗi cũ: bỏ cú xoay hông, lấy sai đoạn clip, mặt dẹt đi trước, chuôi ở cổ tay. Nay: bảng `Hold.CUTS` [clip, vung, trúng, hết, góc xoay lưỡi, chiều quét, độ nâng], đo bằng `qa/strike.gd`; `Hold._cut` đặt cả hông, sống lưng, tay, chân (khi `planted`); `Hold.jab` cho giáo; `battle.cuts_due/_cut_lands` tính sát thương trễ `D.wind`; vệt chém bám theo tướng (`Fx.slash(..., with)`). Clip: `clips_hero.json` có `frames` [đầu, cuối] và `action` (Universal Animation Library: Sword_Attack, Sword_Idle, Jog_Fwd_Loop). Xem dải hình: `qa/swing.gd --gun= [--move]` với `--fixed-fps 30`.
- Dạng đạn cho rocket, lựu/cối, laser, sóng âm, hố đen: `_boom_form`, `_ray_form`, `_pressure`, nhánh `orb`; chữ ở `armory.KIND_FORM`. 30 lượt thử 0 lỗi. Còn thiếu: dòng phun (chỉ Xuyên, Lan), súng điện (Nảy, Nổ), pháo ray (Nổ).

## Chưa làm, chưa kiểm

- Chờ chủ app quyết: build AAB mới (nội dung 80 ải) và ảnh cửa hàng giao diện mới lên kênh thử kín; nâng trần credit nếu cần thêm model.
- Chưa xem ảnh: hướng nhà và cảnh hai bên đường vùng 6 đến 8, hiệu ứng kỹ năng bốn tướng mới, tường thịt, dải điện, vệt xăng cháy, màn chọn tướng và kho súng với 12 tướng, 14 súng; model leaker, welder, glow, conductor, mender, marksman, twin_ice trong game.
- Cân bằng: bot thua ải 10, 31, 35, 80; Omega và trùm tuần khoảng 1/3; ải tinh anh dao động. Cần người thật thử cả 8 vùng.
- Chưa thử điện thoại thật, FPS Android, quảng cáo thật, mua thật, đăng nhập Google trọn vòng, bản Play trong emulator.
- Trước bản công khai: ID AdMob thật + app-ads.txt (hỏi trước), 12 người thử trong 14 ngày.
- Không làm: battle pass, thẻ tháng, mùa, Súng Pháo Sáng.
