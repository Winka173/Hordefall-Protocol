# Hordefall Protocol (mobile): trạng thái phát hành (cập nhật 2027-01-01)

Theo `C:\Users\Winka\Projects\Handy-Suite\docs\RELEASE_PLAYBOOK_FOR_AGENTS.md`, mẫu là Pirate Fury (`..\ship`).

## Cố định
- Gói `com.apps.winka.hordefall`, 1.0.0 (mã 1), Trò chơi, Miễn phí. Chưa tạo app trên Play Console.
- Bí mật trong `~/.secrets/`: `hordefall-upload.jks` + `.properties` (bí danh `upload`), `hordefall-supabase-db.txt`, dùng chung `supabase-piratefury-token.txt`, `play-publisher.json`. Chưa có `hordefall-google-oauth.env`.
- Supabase: dự án "Hordefall Protocol" ref `eebyhdrgdijvtumbpjui` (ap-southeast-1, Free; tài khoản đã đủ 2 dự án). Migration + edge function `delete-account` đã triển khai; email tắt; site_url và redirect đã đặt; Google CHƯA bật.
- Giữ dự án: `.github/workflows/supabase-keepalive.yml` (chỉ chạy sau khi push).

## Lệnh
- Build: `python -X utf8 tools/play/build.py aab|test` (ra `F:\HordefallAssets\release\out\`; `mobile/android` là junction sang F:). Ký hiệu gỡ lỗi: `...\out\native-debug-symbols.zip`.
- Test: `godot --headless --path mobile -s res://qa/rel_market_test.gd -- --save=rel_market` (46/0); `python -X utf8 backend/cloud_test.py <godot console>` (18/0, backend thật).
- Play: `tools/play/play.py check|listing --images|upload`; `tools/play/make_products.py --dry|--create`; `tools/play/data_safety.py --send`.
- Đã sửa `addons/admob/internal/services/project_settings_service.gd`: không cho plugin tự ghi lại `project.godot`.

## Đã thử
- Emulator HandyTest_Phone3 (ẩn, chỉ đọc), APK thử: vào sảnh, trang Cửa hàng, quảng cáo thưởng thử xem hết và nhận +2 kim cương, link quay về app nhận đúng, 0 FATAL. AAB ký khóa upload (127 MB).
- CHƯA: đăng nhập Google trọn vòng, giá từ Play, quảng cáo xen kẽ trên máy, hộp đồng ý UMP, mua thật, quảng cáo thật, điện thoại thật.

## Còn lại
- [ ] Game hoàn thiện (agent chính), biểu tượng app, ảnh cửa hàng (`store/metadata/android/*/images`), rà mô tả cửa hàng và build lại.
- [ ] Nối `Market.offer_revive/offer_double/after_result` vào màn kết quả và trận; nối `Cloud.adopted/conflict`.
- [ ] Chủ app duyệt bảng gói rồi mới tạo sản phẩm (dry đã chạy được; giá VN 78k/52k/130k/26k/130k/260k/520k).
- [ ] Google Cloud OAuth (chờ duyệt) rồi nạp client vào Supabase auth.
- [ ] Web: đưa `store/legal/*` vào winka-studio `/games/hordefall-protocol/` (hỏi trước khi merge).
- [ ] Play Console: tạo app, nội dung ứng dụng, an toàn dữ liệu (`store/play/data_safety.csv`), alpha 2 nhóm thử, tải AAB (`store/play/notes_1.json`).
- [ ] ID AdMob thật + app-ads.txt trước bản công khai. 12 người thử trong 14 ngày.
