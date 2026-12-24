# Hordefall Protocol • Bản thử Nano Banana

![Cùng vị trí cạnh xác trực thăng, bên trái dùng vật liệu cũ và bên phải dùng vật liệu mới](../qa/hordefall-nano-comparison.png)

## Xem trong game

1. Ở [menu chính](../qa/hordefall-nano-lobby.png), chờ khoảng sáu giây để thấy tranh minh họa chuyển sang cảnh 3D hoặc bấm Viễn chinh ngay.
2. Đổi lớp nhân vật, xem súng khởi đầu và mở [Thành thạo](../qa/hordefall-nano-pilot.png) để xem trang phục ở từng cấp.
3. Xuất phát ở Black Pine. Sau [cú rơi](../qa/hordefall-nano-crash.png), nhặt bộ phận cạnh hai thùng đỏ. So sánh biểu tượng trên mặt đất, [thông báo nhặt đồ và các ô trên súng](../qa/hordefall-nano-grafts.png).
4. Mở Sổ tay trong Sở chỉ huy để xem [zombie](../qa/hordefall-nano-zombie.png) và [boss](../qa/hordefall-nano-alpha.png) đã gặp. Trong trường bắn, mở [kho súng](../qa/hordefall-nano-armory.png) để đổi vũ khí.

## Phạm vi mỹ thuật

Antigravity CLI đã tạo 23 ảnh trong [game/art](../game/art/). Công cụ tích hợp không cho chọn phiên bản và không trả mã model trong các lượt thành công. Một lượt lỗi 503 có ghi `gemini-nano-banana-3`. Chưa thể xác minh phiên bản của từng ảnh. [Prompt và ảnh tham khảo](Nano-prompts.md) được lưu riêng với mã game.

| Nhóm | Số lượng | Cách sử dụng |
| --- | ---: | --- |
| Vật liệu | 7 ảnh, 28 ô | Da, vải, vết nhiễm, súng, phương tiện, mái và tường, cây cối, mặt đất |
| Chân dung | 16 lớp, 80 zombie, 40 boss | Viễn chinh, Thành thạo và Sổ tay |
| Địa điểm | 30 | Lựa chọn khu kế tiếp |
| Trang bị | 32 súng chính, 20 bộ phận, 10 dụng cụ | Kho súng, chọn đồ, chiến đấu và kết quả |
| Tranh mở đầu | 1 | Menu chính và màn hình tải trận trên di động |

Game vẫn dùng model 3D có khớp chuyển động. Shader lấy mẫu vật liệu theo bề mặt mesh và giữ màu của từng vật thể. Mảnh tách khỏi công trình hoặc xe dùng chung ảnh với vật thể gốc. Mũ, kính và mặt nạ được dựng bằng hình học trong Godot. Chân dung là ảnh minh họa, không phải bản quét 3D của nhân vật. Biểu tượng súng lục và các ô đổi súng nhỏ dùng ảnh dựng từ model. Lô `kit0` cho súng lục và trang bị gặp lỗi hạn mức 429.

## Kiểm chứng

- Godot 4.7.2 trên Windows, hồ sơ QA riêng. Bộ mở rộng đã qua 42 lượt kiểm tra trước khi bổ sung các trang hình cuối. Sau khi ghép ảnh đã chạy lại các bài kiểm tra liên quan, gồm khởi động, sổ tay, đòn cuối, điều khiển và cảm ứng.
- `qa/paint.gd` kiểm tra 228 ô, giới hạn ba trang ảnh trong bộ nhớ đệm và liên kết vật liệu trên nhân vật, súng, địa hình, trực thăng, xe, nhà và mảnh vỡ. Bài kiểm tra đã được thêm vào `qa/check.ps1`.
- `layout`, `sections`, `destruction` đều đạt. Đã kiểm tra 12 khu Story, 4 trạm Arcade, trường bắn và 117 điểm tương tác. Bài thử phá hủy còn 199 mảnh sau 36 giây. Bài thử tải 16 lớp trong 960 bước mô phỏng đạt đỉnh 26 địch và 8 đồng đội. Thời gian CPU p95 là 6,66 ms trên máy phát triển, chưa đo trên điện thoại thật.
- EXE phát hành đã khởi động và thoát bình thường. APK debug đã cài lên Android Emulator 1920×864, thử đổi lớp, triển khai, cảnh rơi, [bắn bằng cảm ứng](../qa/hordefall-nano-shot.png) và trang kết quả. Không thấy lỗi Godot trong nhật ký phiên này. Chưa kiểm tra iOS hay thiết bị thật.
- Đối chiếu mục 031, 032 và 040 trong [RotGun-300](../RotGun-300.md) qua cảnh sáng, [trạm xăng ban đêm](../qa/hordefall-nano-night.png) và cận cảnh nhân vật. Cần tiếp tục kiểm tra nhận diện khi bị đám đông che và độ tương phản trên màn hình điện thoại thật.

## So sánh vật liệu

Chạy `qa/paint_reel.gd` với cùng tốc độ cố định 30 hình/giây cho cả hai bản. Thêm `-- --stock-art` ở cuối lệnh để tắt vật liệu mới. Cả hai dùng cùng cảnh, camera, model và chuỗi thao tác. Clip cục bộ `build/Hordefall-Nano-Compare.mp4` so sánh cảnh trực thăng, bắn zombie, phá nhà và giao tranh ban đêm. Clip tập trung vào vật liệu 3D, không so sánh giao diện.
