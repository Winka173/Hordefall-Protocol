# Hordefall Protocol 1.12.1 trên Android

## Điều khiển trong trận

Trong sân tập với lớp Drone Operator, vuốt từ điểm (356, 802) đến (560, 696) trên màn hình 2400 × 1080 từng làm nhân vật đứng yên và gọi Drone Armada. Cạnh dưới của cần di chuyển đè lên nút kỹ năng. Khi đổi tay và tăng cỡ cần lên 120%, cần phải cũng đè lên ô súng.

Hai cần nay có vùng riêng. Vòng có mũi tên dùng để di chuyển, vòng có tâm ngắm dùng để bắn. Nếu ngón tay bắt đầu trên một nút cạnh cần đang rảnh, game chờ phân biệt chạm với kéo. Kéo qua 23 đơn vị giao diện sẽ điều khiển cần bên đó. Chạm rồi nhấc tay tại chỗ sẽ kích hoạt nút. Khi giữ cả hai cần, vẫn có thể dùng ngón thứ ba để kích hoạt kỹ năng hoặc chạm vùng trống để tạm dừng nếu đã bật tùy chọn này. Nút ném bộ phận vẫn cho phép kéo để chọn hướng.

![Thử cần điều khiển trên Android](../qa/hordefall-1121-android.png)

## Tải màn và lưu lượt chơi

Khi Godot nạp cảnh, màn hình hiện biểu tượng và tên game. Vẫn có một khoảng tối ngắn trước khi Godot vẽ khung đầu tiên. Khi vào sân tập, xuất phát hoặc tải lại, game hiển thị trạng thái và bỏ qua lần chạm lặp trong lúc chuyển cảnh.

![Khởi động và Viễn chinh](../qa/hordefall-1121-run.png)

## Thử chế độ thuận tay trái

Trong trường bắn, bật cần cố định, thuận tay trái và cỡ 120%. Vuốt cần trái để phóng rocket vào xe. Đạn giảm từ 2 xuống 1, xe vỡ tại điểm trúng và bảng tạm dừng hướng dẫn dùng cần phải để di chuyển. Đã kiểm tra hướng dẫn bằng tiếng Việt và tiếng Anh. Dòng thống kê phòng, số địch hạ và điểm trên bảng tạm dừng vẫn dùng tiếng Anh.

![Cài đặt, bắn rocket và hướng dẫn sau khi đổi tay](../qa/hordefall-1121-left.png)

## Kết quả trên giả lập

Android API 36, x86_64, 2400 × 1080, tăng tốc đồ họa qua OpenGL của máy chủ. Chạy `qa/android-smoke.ps1 -Touch -Avd HordefallApi36` với hồ sơ riêng, ổ đĩa giả lập ở chế độ chỉ đọc và APK thử mã 16. Từ khi mở ứng dụng đến lúc thấy menu mất khoảng 20 giây trong lần đo này.

- Hai hàng trên cùng của ảnh điều khiển so sánh bản cũ bên trái với bản mới bên phải. Sau cùng một thao tác vuốt, nhân vật đã di chuyển và kỹ năng vẫn sẵn sàng. Hàng cuối cho thấy kết quả khi chạm gọi drone rồi vuốt bắn, tiếp theo là chế độ thuận tay trái với cần cố định ở 120%. Băng đạn giảm từ 27 xuống 24 và nhân vật vẫn cầm Burst Carbine.
- Rời sân tập, vào Black Pine, mở bản đồ, bắn, tạm dừng, buộc dừng ứng dụng rồi mở lại. Ảnh cuối cho thấy nhân vật ở cạnh trực thăng với 11/27 viên, góc nhà Dispatch bị phá và lửa còn cháy. Nhật ký có cảnh báo biên dịch lại shader. Không thấy lỗi kịch bản hoặc ứng dụng bị văng.

### Hiệu năng

Chọn **Thử trang bị → Thử giao tranh → Bật theo dõi** để đo trong sân tập. Bảng ghi trung vị các mẫu, mỗi mẫu dài khoảng một giây. Thời gian mô phỏng chỉ tính hàm `tick`. Số lệnh vẽ lấy từ khung hình lúc đọc bộ đếm.

| Chi tiết | Tỉ lệ dựng hình 3D | Mẫu | FPS | Mô phỏng mỗi khung | Lệnh vẽ |
| --- | --- | --- | --- | --- | --- |
| Cao | 100% | 20 | 9,9 | 1,75 ms | 531 |
| Thấp | 70% | 11 | 10,7 | 1,0 ms | 529 |

Ở mức thấp trên màn hình này, khung 3D có kích thước 1680 × 756. Chữ và nút vẫn hiển thị ở độ phân giải màn hình. Hai đoạn đo thuộc các thời điểm khác nhau trong trận, có cả thao tác chụp ảnh. Chưa đủ dữ liệu để kết luận mức tăng FPS do thay đổi độ phân giải. Cả hai đều dưới mục tiêu 30 FPS trên giả lập. Cần đo thời gian dựng hình và nhiệt độ trên điện thoại thật.

## Phạm vi kiểm tra

Đã chạy 11 bài Godot với hồ sơ tách biệt gồm `mobile`, `startup`, `preferences`, `encounters`, `drill`, `layout`, `destruction`, `sections`, `pressure`, `operation` và `persistence`. Bài cảm ứng chạy ở 1280 × 720 và 1920 × 1080. Sau khi sửa hướng dẫn thuận tay trái, đã chạy lại bốn bài đầu.

- Mục 213 và 217 trong [danh sách 300 mục](../RotGun-300.md) đã có bài thử cần cố định, cần nổi, kéo vượt bán kính, đổi súng và ném đồ bằng ngón thứ ba trong lúc vẫn giữ hai cần. Godot nhận các sự kiện mô phỏng đồng thời. ADB thực hiện các lượt chạm và vuốt lần lượt. Chưa có kết quả thử ba ngón trên màn hình cảm ứng thật.
- Mục 212 còn một phần. Chế độ thuận tay trái đổi bên hai cần và đổi hướng dẫn. Các nút hành động và bảng đạn vẫn ở vị trí cũ.
- Bản Windows 1.12.1.0 khởi chạy và thoát với mã 0. APK dùng khóa thử, hỗ trợ ARM64 và x86_64. AAB ARM64 chưa ký. Khi xuất dự án Xcode, Godot cảnh báo về thuộc tính `boot_splash/fullsize`. Cần kiểm tra màn hình mở đầu và tạo IPA trên macOS. Chưa kiểm thử iOS hay phát hành lên cửa hàng.
