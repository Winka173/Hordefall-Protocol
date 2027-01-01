# Hordefall Protocol (mobile): trạng thái phát hành (cập nhật 2027-01-01)

Theo `C:\Users\Winka\Projects\Handy-Suite\docs\RELEASE_PLAYBOOK_FOR_AGENTS.md`, mẫu là Pirate Fury (`..\ship`).

## Cố định
- Gói `com.apps.winka.hordefall`, 1.0.0 (mã 1), Trò chơi, Miễn phí. Đã tạo app trên Play Console (2027-01-01, id 4973192342654268626, mặc định en-US; tự động bảo vệ đang bật mặc định).
- Bí mật trong `~/.secrets/`: `hordefall-upload.jks` + `.properties` (bí danh `upload`), `hordefall-supabase-db.txt`, dùng chung `supabase-piratefury-token.txt`, `play-publisher.json`. `hordefall-google-oauth.env` đã có.
- Supabase: dự án "Hordefall Protocol" ref `eebyhdrgdijvtumbpjui` (ap-southeast-1, Free; tài khoản đã đủ 2 dự án). Migration + edge function `delete-account` đã triển khai; email tắt; site_url và redirect đã đặt; Google ĐÃ bật.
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
- [x] 2027-01-01 Google Cloud `hordefall-winka` (External, In production, branding+domain), client web, nạp vào Supabase, authorize mở màn chọn tài khoản. Chưa đăng nhập trọn vòng.
- [x] 2027-01-01 Web live: https://winka.top/{en,vi}/games/hordefall-protocol/ (+privacy, terms, data-deletion), đã merge main winka-studio (7fb3be6). Sửa store/legal thì phải chép lại vào `src/content/legal-only.json`.
- Trình duyệt: `$B` chạy từ `..\Handy-Suite` (đã đăng nhập tài khoản studio), luôn dùng `--tab-id` của tab mình mở.
- [x] 2027-01-01 Tạo app; 10 khai báo đã lưu (riêng tư, quảng cáo có, đăng nhập "Không" hạn chế, phân loại IARC: PEGI 12/Teen/USK16, đối tượng 18+, AD_ID, an toàn dữ liệu qua API, chính phủ/tài chính/sức khoẻ: không).
- [x] 2027-01-01 (tối) Trên Play, đã đọc lại: AAB 1.0.0 (1) + ký hiệu gỡ lỗi ở alpha, trạng thái DRAFT; 178 quốc gia; 2 nhóm thử; 7 sản phẩm ACTIVE đúng giá; trang thông tin vi + en-US kèm ảnh; email/website; danh mục Hành động; tư cách người bán "Có" + URL điều khoản. Danh sách thiết lập đã xong, xem trước bản phát hành không lỗi (1 cảnh báo: không có tệp gỡ rối R8).
- [ ] GỬI XEM XÉT (chờ chủ app đồng ý): Console > alpha > Chỉnh sửa bản phát hành > Tiếp theo > Lưu; rồi Tổng quan về việc xuất bản > gửi thay đổi đi xem xét. (Nút "Lưu" đó chưa bấm.)
- [ ] Chưa thử bản trên Play trong emulator (C: đầy). APK universal do Play tạo: `F:\HordefallAssets\release\out\playapk\universal.apk`.
- [ ] ID AdMob thật + app-ads.txt trước bản công khai. 12 người thử trong 14 ngày.
- [x] 2027-01-01 ĐÃ GỬI XEM XÉT (thay dòng "GỬI XEM XÉT" ở trên): 17 thay đổi, gồm bản 1.0.0 (mã 2, tên bản vẫn ghi "1.0.0 (1)") ở alpha, trang thông tin, nội dung ứng dụng, Google Play Games trên PC (mục Cài đặt nâng cao). Cảnh báo duy nhất: không có tệp gỡ rối R8.
- [ ] Đọc lại sau khi gửi: alpha "Đang xem xét", Tổng quan "Các thay đổi đang được xem xét", đang chạy kiểm tra nhanh (còn tối đa 14 phút, qua thì mới gửi tới Google) - mở lại Tổng quan để xác nhận không bị chặn; API: alpha completed, codes 2.
