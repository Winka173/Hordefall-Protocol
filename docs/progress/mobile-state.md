# Bản mobile: trạng thái làm việc (cập nhật 2027-01-01, khuya)

Yêu cầu của chủ dự án: làm lại toàn bộ art rồi gameplay theo `docs/Hordefall Protocol hướng thiết kế bản mobile.md`; về content "cho bạn mọi quyền"; chạy thử phải ẩn cửa sổ; KHÔNG làm battle pass, thẻ tháng, mùa; "ui ux element … chưa hợp theme" (đã làm lại, xem mục Giao diện). Ổ C gần đầy: đồ nặng để ổ F hoặc G.

## Quyết định

- Dự án Godot 4.7.2 ở `mobile/` (dọc 1080×1920, GL Compatibility). `game/` là bản PC, không sửa. `mobile/.godot` là junction sang `F:\HordefallAssets\godot_cache\mobile`.
- Art: ảnh concept (Meshy text-to-image) → Meshy image-to-3D → rig `unity_humanoid` → clip từ `F:\RigLibrary\01-Meshy` chuyển bằng Blender. Ảnh concept dùng làm ảnh 2D của UI.
- Súng là con của Skeleton3D (`rig.equip`), `Hold` đặt `n.transform` trong hệ khung xương. Đừng quay lại `top_level`.
- GDScript: `trait` và tên lớp gốc (`Skin`) không dùng làm tên được. Thêm file có `class_name` thì chạy `--headless --import` một lần.
- Năm vùng đã xây (`D.BUILT_STAGES = 50`). Vùng 6 đến 8 chưa có.

## Giao diện (làm lại: "đồ nghề khu cách ly")

- `mobile/src/plate.gd` (`class_name Plate extends StyleBox`, tự vẽ bằng `_draw`): tấm cắt vát lệch góc, nhân chất liệu thép xước (`art/ui/ui_steel.jpg`) hoặc sơn tróc (`ui_paint.jpg`, tự chọn theo độ bão hòa màu), viền mòn chín mảnh (`ui_wear.png`), đinh tán (`ui_rivet.png`), sọc cảnh báo (`hazard` ở gờ nút, `stripes` cả tấm, `tape` dải trên), vạch đồng hồ (`ticks` cho thanh máu). Vùng giữa nút sơn được phủ sạch để chữ dễ đọc.
- `Kit.box()` trả về `Plate` nên mọi màn tự đổi. Thêm `Kit.tape()`, `Kit.theme()` (thanh cuộn). Bảng màu ấm (thép ô liu, vàng cảnh báo), chữ tiêu đề và nút dùng `fonts/BigShouldersStencil-ExtraBold.ttf` (OFL, đủ dấu tiếng Việt).
- Chất liệu sinh bằng `python tools/mobile/ui_tex.py` (không tốn credit).

## Công cụ

- Chạy thử ẨN: `sh /f/HordefallAssets/qa/hg.sh <giây> <tên log> "<tham số engine> -- --qa=<tên> --save=<tên>" [ENV=1]`. QA: `play` (`--stage --lv --tier --els=a,b --speed --mode=elite|night|daily|weekly|endless|range --rules --wild`), `ui`, `ui2`, `ads`, `boot`, `holds`, `menu_hold`, `cast`, `newcast`, `props`. Chạy nhiều ải: `sh /f/HordefallAssets/qa/runset.sh 13 18 20`; tất cả: `sh /f/HordefallAssets/qa/checks.sh`. `HF_HURT=1` in từng đòn trúng tướng. Ảnh menu: thêm `--resolution 900x1600`.
- Meshy: `sh /f/HordefallAssets/tools/c3d.sh <meshy_img|batch3d|cloud3d> ...`, chiến dịch `hordefall_mobile`, đã tiêu khoảng 3.720 trên trần tự đặt 3.900.
- Đóng gói model: `tools/mobile/pack.py` + `assets.json`; clip: `retarget.py`. Blender 4.5.9 và Godot ở `C:\Users\Winka\.cache\runavelle-tools\`.
- Ảnh thử: `F:\HordefallAssets\qa`. Ảnh cửa hàng: `F:\HordefallAssets\store\<ngôn ngữ>\phoneScreenshots` (junction, không vào git).

## Mã nguồn `mobile/src`

`data.gd` (D), `g.gd` (G: bản lưu, ngày, tuần, nhiệm vụ, trại), `battle.gd` (`setup([n, opt])`, opt = mode, rules, boss, wild), `quests.gd`, `stages.gd`, `heroes.gd`, `armory.gd`, `result.gd`, `shell.gd`, `hud.gd`, `rig.gd`, `hold.gd`, `arena.gd` (THEME mỗi vùng), `fx.gd`, `kit.gd`, `plate.gd`, `main.gd`. Của agent phát hành: `cloud.gd`, `market.gd`, `shop.gd`, `account.gd`.

## Nội dung đã có

- 8 tướng + 6 ngoại hình, 10 súng, 5 vùng × 10 ải, 19 loại zombie, 5 Alpha (Khổng Thú, Đồ Tể, Cai Ngục, Quân Vương Băng, Chúa Dịch Bệnh), luật riêng mỗi vùng, nhiệm vụ "Săn mục tiêu".
- Thẻ trong trận, lối rẽ, đột biến súng, đặc tính tinh anh, luật biến thể, Tinh anh, Ác mộng, thử thách ngày, trùm tuần, Vô tận, bãi thử, điểm danh + nhiệm vụ + rương sao, trại trú ẩn, sổ tay, nhánh chiêu cuối, Súng Sống, hồi sinh và nhân đôi bằng quảng cáo.

## Cân bằng và kết quả chạy thử (bot, cấp tướng = số ải, chạy ẩn)

- Máu Alpha nhân `0.75 × (1 + 0.36 × vùng)`; Khổng Thú 4.800 máu, sát thương 16.5; Cai Ngục 6.800; Quân Vương Băng 5.000, gai băng nhẹ và ngắn hơn; kẻ mang đồ máu ×10, tốc 2.9; đặt bom ngoài vùng 1 có 35 giây.
- 50 ải: 0 lỗi script. Bot thắng 44/50 ở lượt đầu (lúc máy đang chạy việc khác); chạy lại riêng thì 13, 34, 43 thắng 2/2, 38 và 40 thắng 2/3, ải 10 thắng 2/3 sau khi giảm Khổng Thú. Alpha: 20 khoảng 100 giây, 30 khoảng 46 giây, 40 khoảng 130 giây, 50 khoảng 90 giây.
- Ác mộng (ải 4, cấp 30) chạy một lượt không lỗi. `ui`, `ui2` (vi, en), `ads`, `boot`, `menu_hold`, `uikit` không lỗi.

## Phát hành (xem `doc/RELEASE_STATE.md`)

- Bản 1.0.0 mã 2 đã gửi duyệt ở kênh thử kín. Bản tiếp theo phải là mã 3 (`mobile/export_presets.cfg`), build bằng `python -X utf8 tools/play/build.py aab`. KHÔNG tải lên hay gửi duyệt khi chủ app chưa bảo. Ảnh cửa hàng trên Play còn là giao diện cũ.

## Chưa làm, chưa kiểm

- Vùng 6 đến 8. Chưa thử điện thoại thật, FPS Android, quảng cáo thật, mua thật, đăng nhập Google trọn vòng.
- Bot chưa phải người: độ khó vùng 2 đến 5 cần người thật thử.
