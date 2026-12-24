# Kế hoạch tới bản phát hành

Lập ngày 25/12/2026. Dựa trên [Prompt-status.md](Prompt-status.md), các danh sách "chưa chạy" trong [progress/](progress/) và cấu hình trong [export_presets.cfg](../game/export_presets.cfg). Bản xuất gần nhất là 1.12.3 (23–24/12), chưa có phần nào làm sau đó.

Một mục chỉ được đánh dấu khi đã chạy và ghi kết quả.

## 1. An toàn

- [ ] Lưu toàn bộ thay đổi vào git trên nhánh riêng (khoảng 1.000 tệp chưa commit)
- [ ] Ổ C còn đủ chỗ để xuất bản (25/12: còn 1,2 GB; `build/` chiếm 4,7 GB)

## 2. Chạy đúng

- [ ] Chạy hết khoảng 90 bài trong [check.ps1](../qa/check.ps1), sửa tới khi đều qua
- [ ] 21 vùng rộng: thêm ít nhất hai seed, xem ở góc máy chơi ban ngày, ban đêm và trong nhà
- [ ] Đi trọn bốn khu bằng bot, ít nhất một lượt mỗi lớp
- [ ] Mở được bản lưu của 1.12.3 mà không mất tiến độ
- [ ] Tìm nguồn lỗi "Lambda capture at index 0 was freed"
- [ ] Endless chạy 2 giờ không lỗi, bộ nhớ không tăng dần

## 3. Chạy mượt

- [ ] Phát súng, vụ nổ và quái đầu tiên không khựng (từng đo một lần 4.974 ms)
- [ ] Giữ 60 FPS với 25 zombie trên Windows; đo cả mức đồ họa thấp
- [ ] Giảm thời gian vào khu đầu tiên (khoảng 13 giây)
- [ ] Đo trên điện thoại Android thật: FPS, nhiệt, bộ nhớ, cỡ chữ, nút bấm

## 4. Chơi hay

- [ ] Các kiểu kết hợp súng chênh nhau dưới 40% (24/12: 46–122%)
- [ ] Máu và sát thương của 20 quái và 2 Alpha mới
- [ ] Độ khó ba mức sau khi zombie ít què hơn và cú cắn né được
- [ ] Một lượt dài 20–30 phút (bot: 15–18 phút)
- [ ] Lượt đầu tiên của người mới: hiểu cách bắn, né, nhặt, ghép mà không cần đọc
- [ ] Nghe và chỉnh 67 âm thanh mới

## 5. Đủ nội dung

- [ ] 12 khu còn là đường thẳng: 11, 17, 18, 20, 21, 23–28, 32. Chưa xong thì không đưa vào thẻ chọn khu
- [ ] Bản rộng của Fort Bastion và Reactor Zero
- [ ] 20 luật chơi biến thể gắn vào thẻ chọn khu
- [ ] Kỷ lục trên trang lịch sử
- [ ] Chân dung cho 20 quái và 2 Alpha mới
- [ ] Hoạt ảnh tấn công riêng cho các loại zombie thường (nay dùng chung một cú vồ)
- [ ] Rà chữ tiếng Việt và tiếng Anh trên mọi màn hình

## 6. Đóng gói

- [ ] Chốt tên game (trong dự án còn cả RotGun lẫn Hordefall Protocol) trước khi đăng ký mã gói vĩnh viễn trên cửa hàng
- [ ] Đổi phiên bản, xuất Windows và Android, chạy thử từng tệp đã xuất
- [ ] Ký Windows; khóa ký Android của chủ dự án
- [ ] iOS: cần máy Mac, tài khoản Apple và mã Team ID (nay là `YOURTEAMID`)
- [ ] Trang ghi công và giấy phép: Godot, phông chữ, âm thanh, ảnh tạo bằng AI
- [ ] Chính sách quyền riêng tư, khai báo độ tuổi (có máu và cắt chi), khai báo nội dung AI theo yêu cầu của từng cửa hàng
- [ ] Ảnh, video, mô tả và biểu tượng cho cửa hàng

## 7. Thử với người thật

- [ ] Chủ dự án chơi ba lượt trên máy tính và một lượt trên điện thoại
- [ ] 5–10 người ngoài chơi lần đầu, ghi chỗ họ kẹt hoặc bỏ
- [ ] Sửa theo kết quả, chạy lại mục 2 và 3 rồi mới phát hành
