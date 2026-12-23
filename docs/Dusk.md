# Hordefall Protocol · Ánh sáng, tổ đội và trang bị

Bản thử Dusk giữ mã phiên bản 1.12.3. Chạy Windows bằng `build/HordefallProtocol-Dusk.exe` hoặc cài `build/HordefallProtocol-Dusk.apk` trên máy Android thử nghiệm. APK dùng chữ ký debug và cùng mã ứng dụng với bản trước. Các tệp build nằm ở máy phát triển.

![Drone giữ vị trí trong trận trên giả lập Android](../qa/hordefall-dusk-android.png)

## Cách chơi thử

- Chọn Viễn chinh, chuyển sang Drone Operator và mở hồ sơ lớp bằng nút Mastery. Bốn mẫu đồng phục dùng model đang chơi, cầm súng phần thưởng cấp 25 của lớp để so sánh. Chọn bộ đã mở để mặc khi triển khai. Súng khởi đầu vẫn do mục vũ khí quyết định.
- Sau khi trực thăng rơi, di chuyển và thử ra lệnh bằng phím **T**, D-pad xuống hoặc nút tên lệnh bên trái. Khi dùng Focus, hướng nòng súng về mục tiêu trước khi ra lệnh.
- Trong xưởng, nâng cấp từng ô và thử đổi mod. Quan sát bả vai, chân, ba lô và thân súng. Tái chế mod sẽ tháo phụ kiện nâng cấp súng. Trong Story, nhặt bộ dụng cụ khác để thay món đang mặc.
- Tại trạm xăng ban đêm, xoay đèn pin về phía bầy địch. Tường ở giữa luồng sáng làm chùm đèn ngắn lại. Phá một mảng tường để chiếu sáng qua chỗ thủng. Hệ thống ước lượng độ dài theo tia chính, nên mép sáng vẫn có thể lọt qua góc tường.

| Trạm xăng trước khi chỉnh | Trạm xăng trong Dusk |
| --- | --- |
| ![Ánh sáng trước khi chỉnh](../qa/hordefall-dusk-before-night.png) | ![Đêm xanh chàm và đèn pin](../qa/hordefall-dusk-night.png) |

[Black Pine sau va chạm](../qa/hordefall-dusk-crash.png) có bóng nắng dài, mặt đường tối và sương thấp di chuyển. Lúc ngớt tiếng súng, địch ngoài hướng ngắm có thể phát tiếng thở khò khè theo vị trí. Khi còn 40 HP trở xuống, nhịp tim tăng dần theo lượng máu đã mất. Tắt hiệu ứng âm thanh sẽ tắt cả hai tín hiệu.

## Đội hình

Mỗi đồng đội tự chọn mục tiêu, điểm di chuyển và nhịp đánh giá lại. Quân xung kích bọc sườn, cận chiến áp sát, lính khiên đứng chắn, quân y giữ khoảng cách và xạ thủ ưu tiên địch tinh nhuệ. Đồng đội bị thương nặng sẽ lùi khi đang di chuyển tự do. Chó và người sống sót được cứu cũng tự di chuyển.

| Lệnh | Hành vi |
| --- | --- |
| Follow | Tự tuần tra, giao chiến theo vai trò và chạy về nếu bị bỏ xa |
| Hold | Giữ điểm cách người chơi khoảng ba đơn vị theo hướng ngắm, có thể tạm né nguy hiểm |
| Focus | Ưu tiên một mục tiêu nhìn thấy theo hướng ngắm, lưu mục tiêu khi tiếp tục cùng khu |
| Recall | Quay về gần người chơi và đánh các mối đe dọa sát đội hình |

[Hai drone khi gọi về trên Android](../qa/hordefall-dusk-recall.png). Các trụ cố định chỉ đổi mục tiêu. Quân tiếp viện được giao chốt vẫn bảo vệ chốt. Bài thử gọi về đặt vật cản giữa đồng đội và người chơi, đo độ lệch ngang 3,45 và bước xa nhất 0,264 đơn vị ở 30 Hz.

## Trang phục và vũ khí

![Bốn mẫu đồng phục của Drone Operator](../qa/hordefall-dusk-uniforms.png)

16 lớp có màu hiệu riêng trên bốn kiểu quân phục ở cấp 1, 5, 20 và 30. Các lớp dùng chung cấu trúc trang phục. Mũ, giáp, tay áo, giày, radio, bộ nguồn và túi cứu thương bám theo khớp nhân vật. Năm ô nâng cấp trong xưởng thay đổi model ở các cấp 2–4. Mười món đồ Story có hình riêng.

| Trang bị nhìn từ trước | Trang bị nhìn từ sau |
| --- | --- |
| ![Giáp và súng](../qa/hordefall-dusk-armor.png) | ![Radio và bộ nguồn](../qa/hordefall-dusk-back.png) |

[33 hình súng dùng trên HUD](../game/armory.png) được kết xuất từ mesh trong game, theo thứ tự danh mục trong `game/weapons.gd`. Sau khi sửa hình học, chạy `godot --path game --script ../qa/armory_sheet.gd` có kết xuất hình ảnh rồi nhập lại tài nguyên. Dùng `godot --headless --path game --script ../qa/dusk_sounds.gd` để tạo lại ba âm thanh mới.

## Độ khó Viễn chinh

Đội đứng một chỗ quá lâu sẽ bị ép từ hướng thứ hai. Quái tầm xa có thể bắn đón đường chạy. Vòng cảnh báo khóa vị trí trước khi đạn rơi nên đổi hướng vẫn né được. Boss nghỉ ngắn hơn giữa các đòn. Zombie đánh đồng đội tiếp tục đếm hồi chiêu sau cú đánh đầu tiên. Hồi máu từ hạ địch và hồi thụ động bị hạn chế khi vừa trúng đòn.

| Seed | Đứng tại trạm | Di chuyển vòng quanh trạm khi giao chiến | Tổng sát thương nhận ở lượt di chuyển |
| --- | --- | --- | --- |
| 4415 | Gục sau 91,5 giây | Thắng sau 480,8 giây | 32 |
| 5247 | Gục sau 98,9 giây | Thắng sau 472,0 giây | 51 |
| 7319 | Gục sau 90,9 giây | Thắng sau 468,0 giây | 18 |

Trước khi chỉnh, đội đứng yên ở seed 5247 thắng sau 451 giây và kết thúc với 120 HP. Đây là sáu lượt mô phỏng sau chỉnh với Drone Operator ở độ khó mặc định. Kịch bản tự ngắm địch gần nhất, dùng kỹ năng, mua hồi máu khi cần và nâng cấp giữa các khu. Kết quả chưa đại diện cho người chơi thật hay toàn bộ 16 lớp. Chạy vòng kết hợp tự ngắm vẫn mạnh.

## Kiểm tra

- Dùng Godot 4.7.2 với APPDATA riêng cho QA. Bộ kiểm tra mở rộng hiện có thể chạy bằng `./qa/check.ps1 -Godot <đường-dẫn-Godot-console> -Extended`. Trong đợt này 39 lượt kiểm tra cũ đã qua, gồm bố trí, phá hủy từng mảng, lưu và tải, 16 lớp, điều khiển điện thoại và Endless. Ba bài mới `outfits`, `companions`, `dusk` đã chạy riêng và được đưa vào bộ kiểm tra.
- `qa/survive.gd` nhận biến môi trường `QA_BATTLE_SEED` và `QA_DODGE=1`. Bỏ biến thứ hai để thử đứng yên. Chạy trực tiếp với `godot --headless --path game --script ../qa/survive.gd` trong hồ sơ QA.
- Đối chiếu [RotGun-300](../RotGun-300.md) ở các mục 001, 007, 151 và 258. Đã thử chuyển động và hồi súng ở 30/60/120 FPS, thoát trực thăng, tắt máu, lửa sau nổ, đèn qua chỗ thủng và nhiều vai trò địch. Chưa đánh dấu hoàn tất toàn bộ các mục đó.
- Hố lựu đạn riêng sâu 0,372 đơn vị, vành cao 0,121. Bài thử cũ trúng vùng nhiên liệu của xe mới. Bài thử riêng tại vị trí cũ xác nhận có ít nhất hai vụ nổ và hố sâu hơn 0,44.
- Thử tải 960 nhịp, đỉnh 26 địch và 8 đồng đội. CPU p95 khoảng 6,94 ms trên máy phát triển. Kết quả này không đo FPS điện thoại.
- Đã khởi động EXE và thử APK trên giả lập 1920×864 với hồ sơ tạm, tắt âm thanh giả lập. Đã kiểm tra tín hiệu âm thanh bằng mã. Cần nghe trên loa thật, thử máy Android vật lý và kiểm tra iOS trên macOS.
