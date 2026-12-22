# RotGun 1.4.1 · Chuyển động và phản hồi khi chơi

[Video 60 FPS](build/RotGun-1.4.1.mp4) · [Video 1.4.0](build/RotGun-1.4.0.mp4) · [Luật chơi của bản dùng để đánh giá](RotGun-Gameplay-1.4.md)

Bản này giữ nguyên thứ tự nhiệm vụ, điều kiện thắng, giá cửa hàng và sát thương thực tế của súng. Hai thay đổi cần lưu ý khi so với tài liệu 1.4.0 là vòng tín hiệu cố định đã hiện trở lại và kho súng đã ghi đúng 131 sát thương cho Grenade Launcher.

## Xem gì trong 51 giây?

| Mốc | Cảnh | Chi tiết cần quan sát |
| --- | --- | --- |
| 00:00–00:10 | Trực thăng chạm đường | Thân máy bay xoay vào tư thế va chạm, vụ nổ có khoảng lên sáng ngắn. Tắt rung để giảm thêm chớp sáng. |
| 00:10–00:15 | Phi công đứng dậy | Tay chuyển từ chống đất sang cầm súng. Camera bám theo người, lùi ra và chuyển sang góc chơi. |
| 00:15–00:20 | Trường bắn | Quan sát đường đạn, phản ứng ở vai và đầu zombie, vỏ đạn nảy hai lần. |
| 00:20–00:35 | Nhà và mặt đường | Quan sát lỗ thủng sau khi khói tan, lửa còn bám và bước chân đi xuống hố. |
| 00:35–00:43 | Đổi hướng, nạp đạn, lướt và rút Pistol | Hướng chân theo chuyển động thực tế. Vai và súng hạ xuống rồi nâng trở lại. |
| 00:43–00:51 | Relay 07 | Theo dõi mũi tên và đồng hồ lúc ở ngoài vòng. Khi vào trong, quan sát thanh tiến độ, điểm cháy và các số sát thương. |

Video dùng kịch bản điều khiển trong Godot. Trường bắn ẩn giao diện và dùng góc cận. Cảnh Relay 07 bắt đầu ngay ở nhiệm vụ giữ tín hiệu để dễ kiểm tra.

## Những chi tiết có thể thử trực tiếp

- **Ngắm và bắn.** Giữ chuột đứng yên khi vừa đi vừa bắn. Game tính hướng ngắm theo vị trí camera trước khi thêm độ rung. Hai đường mảnh cho biết góc tản của shotgun. Tia ngắm tắt trong lúc nạp.
- **Chuyển động.** Cẳng chân và đùi của phi công gập theo độ cao đặt chân. Nhịp bước giảm khi va tường. Đồng minh quay về phía mục tiêu, chó dừng chạy khi đã tới nơi. Zombie ở trường bắn phản ứng khi trúng đạn.
- **Đọc nguy hiểm.** [Viền đứt nét và dấu chấm than](qa/heat15.png) báo bán kính xăng cháy gây sát thương. Lửa trang trí ở xác xe và nhà vỡ không có viền này. Firefighter miễn sát thương từ xăng cháy nên không thấy cảnh báo.
- **Giữ tín hiệu.** So sánh [ngoài vòng](qa/outside15-1.png) và [trong vòng](qa/inside15-1.png). Có thể rời vòng rồi quay lại dù Alpha còn sống. Tại [Relay 07](qa/inside15-10.png), vòng vẫn hiện trong bóng tối. Ảnh thử nạp từng khu trực tiếp nên số thứ tự chặng có thể khác khi chơi theo tuyến.

## Kết quả đo

Bài thử đường đi chạy trên 12 khu Story và trường bắn, trước và sau khi phá vật cản. Mỗi khu có 16 lần đổi đích. Game chỉ xét các ô gần vật cản khi dựng lưới và dùng lại danh sách ô liền kề khi đích di chuyển. Cả 46.554 lượt kiểm tra trạng thái đi được của ô đều khớp với phép giải va chạm.

| Thao tác | Trước tối ưu | Sau tối ưu |
| --- | ---: | ---: |
| Dựng lưới và tìm đường lần đầu | 29,04 ms | 6,70 ms |
| Dựng lại và tìm đường sau phá huỷ | 26,23 ms | 6,48 ms |
| Đổi đích sau phá huỷ | 3,77 ms | 1,30 ms |

Đây là thời gian trung bình của riêng hàm tìm đường trên máy thử. Các tệp [trước](qa/nav-before.log) và [sau](qa/nav-after.log) ghi số đo gốc.

Ở 30, 60 và 120 FPS mô phỏng, Rifle bắn hết 38 viên sau 3,67 giây. Camera giữ nguyên vị trí khi tắt rung. Bài thử đi hai giây rồi dừng ghi nhận 9 lần đặt chân ở cả ba tốc độ.

### Nhịp khung hình khi chơi

Trên Windows với RTX 5060 Laptop, OpenGL và độ phân giải 1280 × 720, bài thử giới hạn ở 60 FPS, bỏ 90 khung đầu rồi ghi 360 khoảng thời gian giữa các lần cập nhật. Kịch bản điều khiển nhân vật di chuyển trong trường bắn, bắn 61 phát, gọi thêm địch và tạo ba vụ nổ.

| Mức đồ hoạ | Trung vị | p95 | p99 | Chậm nhất | Số khoảng trên 25 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Thường](qa/pacing15-normal.log) | 16,67 ms | 16,70 ms | 16,97 ms | 41,37 ms | 1 |
| [Thấp](qa/pacing15-low.log) | 16,67 ms | 16,68 ms | 17,19 ms | 40,36 ms | 1 |

Ở mức thường, 99% số khoảng đo được ngắn hơn hoặc bằng 16,97 ms. Cả hai lần chạy đều còn một khung chậm hơn 40 ms. Phép đo ngắn này chưa kiểm tra độ trễ từ chạm đến hiển thị, nhiệt độ máy hoặc độ ổn định trong trận dài trên điện thoại.

### Rà soát video

Đã quét tự động toàn bộ 1.066 khung hình của bản cũ và 3.061 khung hình của bản mới. [Ảnh tổng hợp](qa/review15.png) cho thấy các mốc va chạm, bò ra, đứng dậy, trả quyền điều khiển, trúng đạn, phá nhà và giữ tín hiệu. Khâu xem bằng mắt tập trung vào các mốc này và những đoạn có thay đổi lớn. Tám khung hình lặp liên tiếp trong phép đo mới đều thuộc đoạn màn hình tối lúc chuyển cảnh.

Để so sánh cùng nhịp 30 Hz, lấy mỗi khung thứ hai của bản mới. Mỗi khung được thu nhỏ còn 160 × 90 điểm ảnh, chuyển sang thang xám và đo chênh lệch tuyệt đối trung bình với khung liền trước. Bảng ghi giá trị cao nhất trong từng đoạn trên thang 0–255.

| Đoạn | 1.4.0 | 1.4.1 |
| --- | ---: | ---: |
| Trực thăng va chạm | 102,36 | 24,73 |
| Camera rời cảnh cận | 11,46 | 12,48 |
| Giao diện xuất hiện | 20,42 | 4,31 |

Hai đỉnh do chớp sáng và giao diện giảm rõ. Cảnh camera lùi ra có độ thay đổi hình ảnh cao hơn một chút. Chỉ số này cũng chịu ảnh hưởng của chuyển động trong cảnh, lửa và ánh sáng. Không thể dùng riêng nó để kết luận độ mượt hay độ trễ đầu vào.

### Phạm vi kiểm thử

- Đã kiểm tra 12 khu Story, 4 trạm Arcade, trường bắn, 41 mặt tiền và 108 điểm trên bản đồ. Hai tuyến đi qua đủ 10 mẫu Alpha. Bài thử còn gọi 25 súng, 10 dụng cụ và 20 biến thể zombie.
- Đã thử bỏ qua phim ở sáu mốc, tắt máu, tắt rung, đồ hoạ thấp, nổ dây chuyền, phá từng phần nhà và xe. Bài kiểm tra lưu trên đĩa khôi phục đủ 607 mảnh vỡ trong lần chạy cuối.
- Đã kiểm tra 11 khu có nhiệm vụ giữ tín hiệu, bao gồm hai vòng di chuyển, trạng thái ngoài vòng, trong vòng, sau khi tải lại và khi hoàn thành.
- Đối chiếu [RotGun-300](RotGun-300.md) tập trung vào nhóm 001–010 về bắn và ngắm, 021–023 về nổ và sóng xung kích. Các phép thử này chưa xác nhận toàn bộ 300 mục.

## Bản đóng gói

| Nền tảng | Kết quả | Giới hạn |
| --- | --- | --- |
| [Windows x64](build/RotGun.exe) | Đã khởi động chương trình xuất bản và thoát với mã 0 sau 40 khung hình. | Bài đo hiệu năng dùng dự án trong Godot. |
| [Android APK](build/RotGun.apk) | Đã xác minh chữ ký v2 và v3, cài bản 1.4.1 mã 7 trên giả lập Android 16, chạy Story và thử cảm ứng. | APK dùng chữ ký thử. Lần chạy lại có cảnh báo biên dịch lại shader. Công cụ kiểm tra APK cũng cảnh báo thiếu tài nguyên biểu tượng theo chủ đề. |
| [Android App Bundle](build/RotGun-unsigned.aab) | Đã xuất gói ARM64. | Chưa ký phát hành. |
| [iOS](build/ios/RotGun.xcodeproj) | Đã xuất dự án Xcode với phiên bản 1.4.1. | Còn mã nhóm mẫu YOURTEAMID. Chưa biên dịch, ký hoặc chạy trên iPhone. |

Trên giả lập Android, có thể đối chiếu [va chạm](qa/android15-play.png), [trạng thái sau khi bỏ qua phim](qa/touch15-start.png), [di chuyển](qa/touch15-walk.png) và [sau loạt bắn](qa/touch15-shot.png). Băng Rifle giảm từ 38 xuống 26 viên. Chưa đo đồng thời hai ngón trên máy thật.

## Cơ sở kỹ thuật

- Chuyển động chân, vai và đồng minh dùng hệ số phụ thuộc thời gian giữa hai khung hình theo [hướng dẫn nội suy của Godot](https://docs.godotengine.org/en/4.7/tutorials/math/interpolation.html). Hướng bắn vẫn nhận đầu vào ngay.
- [Tài liệu Android về nhịp khung hình](https://developer.android.com/games/sdk/frame-pacing) giải thích vì sao tốc độ trung bình có thể che mất các khung hình chậm. Bài đo trực tiếp tách riêng các mốc p95 và p99. Dự án chưa tích hợp Swappy.
- Theo [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-fixed-colour-alone/), các trạng thái quan trọng có thêm ký hiệu, hình dạng hoặc chữ bên cạnh màu sắc.

## Kiểm tra lại

Các bài thử chạy với thư mục lưu riêng. Từ thư mục dự án, dùng PowerShell với Godot 4.7.2, Node.js và FFmpeg có sẵn trong PATH.

```powershell
$env:APPDATA = (New-Item -ItemType Directory -Force -Path "$PWD/qa/profile-test").FullName
foreach ($test in 'navigation','motion','recovery','flight','destruction','sections','layout','shock','story','campaign','polish','pacing') {
    godot --path game --resolution 1280x720 --script "../qa/$test.gd"
    if ($LASTEXITCODE -ne 0) { throw $test }
}
godot --path game --resolution 1280x720 --script ../qa/pacing.gd -- low
godot --path game --fixed-fps 60 --write-movie ../qa/review.avi --script ../qa/aftershock.gd -- smooth
node qa/analyze.cjs ffmpeg qa/review.avi qa/review.csv
```
