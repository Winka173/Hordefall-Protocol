# Bản mobile: trạng thái làm việc (cập nhật 2027-01-01, đêm)

Yêu cầu của chủ dự án (01/01/2027): làm lại toàn bộ art rồi làm gameplay theo `docs/Hordefall Protocol hướng thiết kế bản mobile.md`; "tiếp tục tới khi xong mọi task"; về content "cho bạn mọi quyền, muốn thêm gì thì thêm"; chạy thử phải ẩn cửa sổ. Ổ C gần đầy: đồ nặng để ổ F hoặc G.

## Quyết định

- Dự án Godot 4.7.2 ở `mobile/` (dọc 1080×1920, GL Compatibility). `game/` là bản PC, không sửa. `mobile/.godot` là junction sang `F:\HordefallAssets\godot_cache\mobile`.
- Art: ảnh concept (Meshy text-to-image) → Meshy image-to-3D → rig `unity_humanoid` → clip từ `F:\RigLibrary\01-Meshy` chuyển bằng Blender. Ảnh concept dùng làm ảnh 2D của UI.
- Súng là con của Skeleton3D (`rig.equip`), `Hold` đặt `n.transform` trong hệ khung xương. Đừng quay lại `top_level`: ở menu súng sẽ rời tay khi tướng xoay.
- Từ khóa `trait` bị GDScript giữ chỗ: đặc tính tinh anh tên là `perk`.
- Thêm file có `class_name` thì chạy `--headless --import` một lần để Godot đăng ký lớp.
- Chỉ xây vùng 1 (`D.BUILT_STAGES = 10`). Thiết kế tự ghi: cho người thật thử vùng 1 trước khi làm vùng 2, 3.

## Công cụ

- Chạy thử ẨN: `sh /f/HordefallAssets/qa/hg.sh <giây> <tên log> "<tham số engine> -- --qa=<tên> --save=<tên>" [ENV=1]`. QA: `play` (`--stage --lv --speed --mode=elite|night|daily|weekly|endless --rules=a,b --wild`), `ui`, `ui2`, `ads`, `boot`, `holds`, `menu_hold`, `cast`, `props`. 10 ải: `sh /f/HordefallAssets/qa/run10.sh`. `HF_HURT=1` in từng đòn trúng tướng.
- Meshy: `sh /f/HordefallAssets/tools/c3d.sh <meshy_img|batch3d|cloud3d> ...`, chiến dịch `hordefall_mobile`, trần 2000, khoảng 1.870 sau lô C (`jobs/batch_c*.json`: zed_spitter, zed_riot, zed_screamer, alpha_butcher).
- Đóng gói model: `tools/mobile/pack.py` + `assets.json`; clip: `retarget.py`; ảnh 2D: `art2d.py`. Blender 4.5.9 và Godot ở `C:\Users\Winka\.cache\runavelle-tools\`.
- Ảnh thử: `F:\HordefallAssets\qa`. Ảnh cửa hàng: `store/metadata/android/{vi,en-US}/images/` (đã có icon, featureGraphic; chưa có phoneScreenshots).

## Mã nguồn `mobile/src`

`data.gd` (D: bảng số, RULES, CARDS, TRAITS, MUTS, ULT_BRANCH, LIVING), `g.gd` (G: bản lưu, ngày, tuần, nhiệm vụ), `battle.gd` (trận; `setup([n, opt])`, opt = mode, rules, boss, wild), `quests.gd`, `stages.gd` (3 mức khó + 3 chế độ), `heroes.gd`, `armory.gd`, `result.gd`, `shell.gd`, `hud.gd`, `rig.gd`, `hold.gd`, `arena.gd`, `fx.gd`, `kit.gd`, `main.gd`. Của agent phát hành: `cloud.gd`, `market.gd`, `shop.gd`, `account.gd`.

## Đã xong

- Art vùng 1: 8 tướng, 6 zombie, Khổng Thú, người sống sót, 10 súng, 14 vật thể, icon app.
- Trận: kéo để đi, tự bắn, đổi súng, 6 phản ứng, 5 dạng, chiêu cuối, 10 kiểu nhiệm vụ, trụ 20 giây.
- Thêm 01/01 tối: chọn thẻ trong trận (2 lần mỗi ải, 14 thẻ), hai lối rẽ ở ải 2 và 3, kẻ mang đồ và 3 đột biến súng, 5 đặc tính tinh anh, 9 luật biến thể, mức Tinh anh và Ác mộng, thử thách ngày, trùm tuần, Vô tận, điểm danh 7 ngày + nhiệm vụ ngày/tuần + rương sao, nhánh chiêu cuối (đột phá cấp 40), Súng Sống (bậc Vàng), mua súng sớm bằng kim cương, hồi sinh và nhân đôi bằng quảng cáo.
- Đã commit và push tới `bd65bed`. Mọi thứ sau đó CHƯA commit.

## Đang làm

- Lô C Meshy đã vào game: Kẻ Phun Axit, Kẻ Cầm Khiên, Kẻ Gào (ra từ ải 5 đến 7, số lượng nhỏ, không ra ở ải Alpha; khiên không ra ở ải chạy trốn) và trùm Đồ Tể (trùm tuần, Vô tận). Tổng Meshy khoảng 1.888 trên trần 2.000.
- Bot (cấp = số ải, tốc độ 5): ải 1 đến 9 thắng, ải Alpha thắng 3/3 lượt trong khoảng 150 giây. Đồ Tể trùm tuần ở cấp 12: thắng sau 260 giây.
- Camera trận trùm đóng khung cả tướng lẫn trùm. Lỗi súng rời tay ở menu đã sửa (`qa/menu_hold.gd`).
- Ảnh cửa hàng đủ: icon, featureGraphic, 8 ảnh chụp mỗi ngôn ngữ. AAB mới: `F:\HordefallAssets\release\out\Hordefall.aab` (21:53 ngày 01/01, 134 MB).
- Agent Sonnet giai đoạn 3 đang chạy: tải AAB lên kênh thử kín dạng nháp, tạo 7 gói, đẩy trang cửa hàng, nhóm thử, khai báo "Tư cách người bán". KHÔNG gửi duyệt: hỏi chủ app trước. Sửa game sau mốc này thì phải build lại và tăng mã phiên bản.
- Chờ chủ app trả lời: gửi duyệt kênh thử kín; commit và push phần làm sau `bd65bed`.

## Phát hành (xem `doc/RELEASE_STATE.md`)

- Xong: web winka.top, OAuth Google + Supabase, app Play `com.apps.winka.hordefall` với 10 khai báo.
- Còn: tải AAB lên kênh thử kín, tạo 7 gói (`make_products.py --create`, cần AAB trước), trang cửa hàng (`play.py listing --images`), 2 nhóm thử. Hỏi chủ app trước khi "gửi duyệt". Chủ app tự làm khai báo "Tư cách người bán".

## Chưa làm, chưa kiểm

- Vùng 2 đến 8, trại trú ẩn, mùa. Ải Alpha: bot thua ở cấp 10, thắng ở cấp 13; cần người thật thử.
- Chưa thử điện thoại thật, FPS Android, quảng cáo thật, mua thật, đăng nhập Google trọn vòng.
