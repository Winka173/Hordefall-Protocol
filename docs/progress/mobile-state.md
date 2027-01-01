# Bản mobile: trạng thái làm việc (cập nhật 2027-01-01, tối)

Yêu cầu của chủ dự án (01/01/2027): làm lại toàn bộ art rồi làm gameplay theo `docs/Hordefall Protocol hướng thiết kế bản mobile.md`. Được dùng mọi công cụ, Meshy, Tripo, kho `F:\RigLibrary`. Ổ C gần đầy: đồ nặng để ổ F hoặc G. Góp ý đã nhận: mỗi súng phải có cách cầm riêng (đã làm, `mobile/src/hold.gd`).

## Quyết định

- Dự án Godot 4.7.2 mới ở `mobile/` (dọc 1080×1920, GL Compatibility). `game/` là bản PC, không sửa. `mobile/.godot` là junction sang `F:\HordefallAssets\godot_cache\mobile`.
- Art: ảnh concept (Meshy text-to-image, nano-banana-3) → Meshy image-to-3D có texture → rig Meshy `unity_humanoid` → clip lấy từ `F:\RigLibrary\01-Meshy`, chuyển bằng Blender. Ảnh concept dùng làm ảnh 2D của UI.
- Tay cầm súng: `Hold` (SkeletonModifier3D) giải hai tay theo điểm cầm của từng súng; chân giữ clip.
- Màn hình Control phải nằm trong CanvasLayer (`main.ui`); trong cây, `set_anchors_preset` không đổi kích thước, dùng `set_anchors_and_offsets_preset`.

## Nơi để đồ

- `F:\HordefallAssets\`: `concepts/` ảnh, `cache/cloud3d/` model Meshy, `logs/cloud3d_cost.jsonl`, `jobs/`, `qa/` ảnh chụp thử, `dl_itch/` bộ CC0 Quaternius (chưa dùng).
- Meshy: `F:\HordefallAssets\tools\c3d.sh <cloud3d|meshy_img|batch3d> ...`, chiến dịch `hordefall_mobile`, trần 2000 credit, đã dùng khoảng 1700.
- Blender 4.5.9: `C:\Users\Winka\.cache\runavelle-tools\blender\blender-4.5.9-windows-x64\blender.exe`; Godot: `C:\Users\Winka\.cache\runavelle-tools\godot\Godot_v4.7.2-stable_win64_console.exe`.
- Công cụ: `tools/mobile/pack.py` + `assets.json` (đóng gói model), `retarget.py` + `clips_hero.json`, `clips_zed.json` (clip), `art2d.py` (ảnh 2D).
- Chạy thử có ảnh: `timeout 60 <godot> --path mobile --resolution 720x1280 -- --qa=<play|ui|holds|cast|props> --save=qa [--stage=N --guns=a,b --hero=id --speed=5 --lv=N]`. Luôn dùng `timeout`; lỗi script làm game treo chứ không thoát.

## Mã nguồn `mobile/src`

`data.gd` bảng số liệu (D), `g.gd` bản lưu (G), `tr.gd` hai ngôn ngữ (T), `sfx.gd`, `kit.gd` bộ giao diện, `glyph.gd` biểu tượng vẽ, `rig.gd` nhân vật + clip dùng chung, `hold.gd` cách cầm súng, `arena.gd` cảnh ải (mới có vùng 1), `fx.gd` hiệu ứng, `battle.gd` trận đánh, `hud.gd`, `shell.gd` sảnh + trang chủ + cài đặt, `heroes.gd`, `armory.gd`, `stages.gd`, `result.gd`, `showcase.gd` tướng 3D trong UI, `main.gd`.

## Hai agent Sonnet (đã xong 01/01/2027)

- Phát hành: viết `mobile/src/{cloud,market,shop,account}.gd`, `mobile/addons/`, `mobile/export_presets.cfg`, `backend/`, `tools/play/`, `store/`, `doc/RELEASE_STATE.md`. Supabase ref `eebyhdrgdijvtumbpjui`. AAB thử ở `F:\HordefallAssets\release\out\` (cũ, phải build lại). Chưa tạo gì trên Play Console, Google Cloud, winka-studio. Chờ chủ app duyệt: bảng 7 gói tiền, tạo app Play `com.apps.winka.hordefall`, OAuth Google, trang web, commit và push.
- So sánh content: `docs/So-sanh-luong-content-mobile.md` (9 game). Đề xuất lớn cần chủ dự án quyết: chọn thẻ trong trận, chế độ Vô tận và trùm tuần lúc ra mắt, thêm loại zombie và trùm.

## Tiến độ

- [x] 16 nhân vật (8 tướng, 6 zombie + Alpha Khổng Thú, người sống sót), 10 súng, 14 vật thể vùng 1, texture đất, biểu tượng, ảnh nền, icon app (`mobile/icon.png`, `store/art/icon_512.png`)
- [x] Trận đánh: kéo để đi, tự ngắm tự bắn, đổi súng hồi 3 giây, dấu hệ, 6 phản ứng, 5 dạng, chiêu cuối chung nút, 8 kiểu đổi súng của tướng, tinh anh có điểm yếu, ngắt đòn, súng nhặt tạm, vật nổ, 10 kiểu nhiệm vụ, trụ 20 giây chờ trực thăng
- [x] UI: sảnh, tướng, súng, ải, tóm tắt trước ải, kết quả, cài đặt (tiếng Việt và Anh)
- [x] Nối Market và Cloud: nhân đôi phế liệu và `after_result()` ở `result.gd`, hồi sinh ở `battle.gd` (`_fall`, `_ask_revive`), tín hiệu `adopted`/`conflict` ở `main.gd`. Kiểm bằng `--qa=ads` (cửa hàng giả): 11/11 qua
- [x] Cân bằng vùng 1 bằng bot (`sh F:\HordefallAssets\qa\run10.sh`, cấp = số ải, tốc độ 5): ải 1 đến 9 thắng, dài 90 đến 140 giây. Trận Alpha: máu ×0,75, 2 lính nền, medkit mỗi 1/3 máu, ngắm ưu tiên trùm. Bot thua Alpha ở cấp 10 (2 trên 3 lượt), thắng ở cấp 13 trong 122 giây; bot né kém nên cần người thật thử. `HF_HURT=1` in từng đòn trúng tướng
- [ ] Chưa làm: vùng 2 đến 8, hai lối rẽ, đột biến tạm, hướng dẫn 3 ải đầu, thử thách ngày, ải tinh anh, nhánh chiêu cuối, Súng Sống, trại trú ẩn, chỗ tiêu kim cương, ảnh cửa hàng (feature, ảnh chụp)
- [ ] Chưa thử trên điện thoại thật, chưa người thật chơi thử cân bằng; chưa commit gì
