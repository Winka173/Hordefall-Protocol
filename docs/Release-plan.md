# Kế hoạch tới bản phát hành

Lập ngày 25/12/2026. Dựa trên [Prompt-status.md](Prompt-status.md), các danh sách "chưa chạy" trong [progress/](progress/) và cấu hình trong [export_presets.cfg](../game/export_presets.cfg). Bản xuất gần nhất là 1.12.3 (23–24/12), chưa có phần nào làm sau đó.

Một mục chỉ được đánh dấu khi đã chạy và ghi kết quả.

## 1. An toàn

- [x] Lưu toàn bộ thay đổi vào git trên nhánh riêng `gun-combos` (25/12, commit 1949f9b và các commit sau)
- [x] Ổ C còn đủ chỗ để xuất bản (25/12: dọn tệp tạm, bản dựng, ảnh và phim cũ; còn 16 GB)

## 2. Chạy đúng

- [ ] Chạy hết khoảng 90 bài trong [check.ps1](../qa/check.ps1), sửa tới khi đều qua. 25/12: hơn 40 bài hoặc phần bài qua trên commit `726f2f0`. Chủ dự án dừng chạy thử ngày 26/12, phần sau đó chưa chạy hết
- [ ] 21 vùng rộng: thêm ít nhất hai seed, xem ở góc máy chơi ban ngày, ban đêm và trong nhà
- [ ] Đi trọn bốn khu bằng bot, ít nhất một lượt mỗi lớp. 26/12: 13 trên 16 lớp, 23 lượt, thắng 22, xem [balance.md](progress/balance.md). Còn Technomancer, Scavenger, Gambler
- [x] Mở được bản lưu của 1.12.3 mà không mất tiến độ (25/12: bản sao một `player.cfg` thật, `qa/old_profile.gd`; bốn lượt mẫu trong `qa/saves` chờ `qa/legacy.gd` chạy lại)
- [x] Tìm nguồn lỗi "Lambda capture at index 0 was freed" (bộ hẹn giờ trong feel.gd)
- [ ] Endless chạy 2 giờ không lỗi, bộ nhớ không tăng dần

## 3. Chạy mượt

- [ ] Phát súng, vụ nổ và quái đầu tiên không khựng. 25/12, CPU bị ghìm ở 22%: phát súng săn đầu tiên từ 12.510 ms (lần chạy sau 1.248 ms) còn 27 ms, 7 trên 34 thao tác còn quá 50 ms, tệ nhất 239 ms (`qa/stall.gd`). Chưa đo lại trên máy có bộ nhớ đệm đồ họa trống
- [ ] Giữ 60 FPS với 25 zombie trên Windows; đo cả mức đồ họa thấp
- [x] Giảm thời gian vào khu đầu tiên (26/12: vùng rộng lần đầu 1,3–2,2 giây, Dawn Field lớn 3,5 giây trên máy phát triển, xem [perf.md](progress/perf.md)). Lúc tải, hình còn đứng 1–3 giây
- [ ] Đo trên điện thoại Android thật: FPS, nhiệt, bộ nhớ, cỡ chữ, nút bấm

## 4. Chơi hay

- [x] Các kiểu kết hợp súng chênh nhau dưới 40%: 23% khi lấy trung bình súng trường, súng săn, súng lục và tiểu liên trên đám zombie chưa dùng để chỉnh (25/12, `qa/combo_power.gd`). Riêng từng khẩu còn lệch 31–86%, một phần do ngẫu nhiên
- [ ] Máu và sát thương của 20 quái và 2 Alpha mới
- [ ] Độ khó ba mức sau khi zombie ít què hơn và cú cắn né được
- [ ] Một lượt dài 20–30 phút (bot: 15–19 phút, đo 26/12)
- [ ] Lượt đầu tiên của người mới: hiểu cách bắn, né, nhặt, ghép mà không cần đọc
- [ ] Nghe và chỉnh 67 âm thanh mới

## 5. Đủ nội dung

- [x] Cả 33 khu đều là bản đồ rộng (25/12: thêm 11, 17, 18, 20, 21, 23–28, 32; đi bộ và bố trí nhà đều qua, đã xem ảnh). Còn sửa: công trình lớn che đường ở 11, 17, 24; ánh sáng và lối thoát của hầm 25
- [x] Bản rộng của Fort Bastion và Reactor Zero (25/12, đi tới được mọi nơi ở ba seed, xem ban ngày)
- [x] Luật chơi biến thể gắn vào thẻ chọn khu: 15 luật (25/12, `qa/twists.gd` qua)
- [x] Kỷ lục trên trang lịch sử và trang thắng (25/12)
- [x] Chân dung cho 20 quái và 2 Alpha mới (25/12, chụp bằng `qa/bestiary_shot.gd`)
- [x] Hoạt ảnh tấn công riêng cho các loại zombie thường : tám kiểu trong `game/footwork.gd` (25/12)
- [ ] Rà chữ tiếng Việt và tiếng Anh trên mọi màn hình

## 6. Đóng gói

- [x] Tên game: **Hordefall Protocol** (chủ dự án chốt 25/12). Mã gói vẫn là `com.rotgun.survival`, phần này thuộc agent cửa hàng; đổi trước khi đăng ký mã gói vĩnh viễn trên cửa hàng
- [ ] Đổi phiên bản, xuất Windows và Android, chạy thử từng tệp đã xuất
- [ ] Ký Windows; khóa ký Android của chủ dự án
- [ ] iOS: cần máy Mac, tài khoản Apple và mã Team ID (nay là `YOURTEAMID`)
- [ ] Trang ghi công và giấy phép: đã có toàn văn giấy phép Godot, thư viện, phông chữ (25/12); còn câu nói về ảnh tạo bằng AI
- [ ] Chính sách quyền riêng tư, khai báo độ tuổi (có máu và cắt chi), khai báo nội dung AI theo yêu cầu của từng cửa hàng
- [ ] Ảnh, video, mô tả và biểu tượng cho cửa hàng

## 7. Thử với người thật

- [ ] Chủ dự án chơi ba lượt trên máy tính và một lượt trên điện thoại
- [ ] 5–10 người ngoài chơi lần đầu, ghi chỗ họ kẹt hoặc bỏ
- [ ] Sửa theo kết quả, chạy lại mục 2 và 3 rồi mới phát hành
