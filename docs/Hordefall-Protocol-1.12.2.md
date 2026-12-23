# Hordefall Protocol 1.12.2

## Hiệu năng giao diện trên Android

Trên giả lập Android 16, riêng giao diện của bản 1.12.1 mất khoảng 72 ms để vẽ một khung hình. Khi ẩn giao diện, cùng cảnh đó chỉ mất khoảng 17 ms. Tắt bóng hoặc mặt đất riêng lẻ vẫn mất hơn 70 ms.

Bản 1.12.2 ghép các hình tứ giác nhỏ thành khung nút, vạch đạn, vòng tròn và nét của hai cần. Godot có thể vẽ nhiều hình liền nhau trong cùng một lệnh. Các vòng tròn dùng chung bảng tọa độ. Cách này cũng áp dụng cho các ký hiệu trên bản đồ. Dòng thống kê khi tạm dừng đã có tiếng Việt.

![Cùng góc nhìn ở Black Pine, bản 1.12.1 bên trái và 1.12.2 bên phải](../qa/hordefall-1122-compare.png)

### Cùng một khung hình

Mã lượt 47102, Drone Operator, Black Pine, màn hình 2400 × 1080. Sau 45 bước mô phỏng, bài thử giữ nguyên tư thế và góc máy, tiếp tục vẽ giao diện mỗi khung. Mỗi cấu hình bỏ qua 8 khung đầu rồi đo 32 khung liên tiếp. Bảng ghi hai lần vẽ toàn cảnh ở đầu và cuối bài thử. Cột P50 lấy mẫu thứ 17 theo thứ tự tăng dần, P95 lấy mẫu thứ 31.

| Khung hình | P50 cũ | P50 mới | P95 cũ | P95 mới | Lệnh vẽ cũ → mới |
| --- | ---: | ---: | ---: | ---: | ---: |
| Toàn cảnh lần 1 | 74,28 ms | 16,36 ms | 105,19 ms | 19,51 ms | 445 → 218 |
| Toàn cảnh lần 2 | 73,19 ms | 16,53 ms | 92,09 ms | 18,52 ms | 445 → 218 |
| Chỉ giao diện | 72,30 ms | 16,81 ms | 98,53 ms | 18,33 ms | 282 → 55 |
| Ẩn giao diện | 16,65 ms | 16,61 ms | 18,09 ms | 18,77 ms | 163 → 163 |

Khung 3D của cả hai bản đều có 622.060 hình cơ bản khi ẩn giao diện. Trong 2.592.000 điểm ảnh của toàn cảnh, 30.067 điểm có ít nhất một kênh màu RGB khác nhau. Nét khử răng cưa và các góc vát có khác biệt nhỏ. Bài đo này tách riêng phần dựng hình. Tốc độ khi chơi còn phụ thuộc vào AI, va chạm và hiệu ứng.

### Khi chơi sân tập

Bản APK thử chạy trên giả lập x86_64, Android API 36, GPU máy chủ qua OpenGL ES. Chọn Drone Operator, mở theo dõi giao tranh rồi thử vuốt từ nút kỹ năng để di chuyển, nhặt Spare Arm, gọi Drone Armada và bắn Burst Carbine. Đạn giảm từ 27 xuống 18. Chuyển sang mức thấp, cần cố định 120% và thuận tay trái.

| Mức chi tiết | Mẫu khoảng một giây | FPS trung vị [1.12.1](Hordefall-Protocol-1.12.1.md) | FPS trung vị 1.12.2 | Mẫu thấp nhất 1.12.2 |
| --- | ---: | ---: | ---: | ---: |
| Cao | 21 | 9,9 | 56,0 | 36,6 |
| Thấp | 12 | 10,7 | 60,0 | 30,5 |

Mẫu thấp nhất là trung bình trong khoảng một giây. Vẫn có thể có khung hình riêng lẻ chậm hơn. Hai đoạn chơi khác nhau về vị trí, số địch và hiệu ứng. Dùng bài đo cố định phía trên để so sánh chi phí dựng hình. [Số liệu cảnh cố định](../qa/hordefall-1122-render.csv) · [33 mẫu trong sân tập](../qa/hordefall-1122-training.csv)

![Vuốt di chuyển, nhận bộ phận, gọi drone, bắn và đổi tay trên Android](../qa/hordefall-1122-android.png)

Sau khi rời sân tập, bài thử vào Viễn chinh, mở bản đồ, bắn, tạm dừng và đóng hẳn ứng dụng. Khi mở lại Black Pine, góc nhà Dispatch vẫn bị phá và lửa còn cháy. Nhật ký ghi cảnh báo biên dịch lại shader khi mở ứng dụng. Không thấy lỗi kịch bản hoặc ứng dụng bị văng.

![Bản đồ và cảnh sau khi mở lại game](../qa/hordefall-1122-resume.png)

## Kiểm tra lại

Chạy từ thư mục gốc với Godot 4.7.2 và Android SDK đã cấu hình. Dùng giả lập riêng có màn hình 2400 × 1080. Đợi các lệnh xuất bản Android hoàn tất trước khi chạy ADB.

```powershell
./qa/render-probe.ps1 -Godot godot -Android
./qa/android-smoke.ps1 -Probe -Avd HordefallApi36
./qa/android-smoke.ps1 -Touch -Avd HordefallApi36
```

Lệnh đầu sao chép mã game vào `qa/render-project` và thay cảnh mở đầu trong bản sao. Gói `com.hordefall.renderprobe` chỉ dùng cho bài đo, không ghi hồ sơ của game. Lệnh thứ hai lưu nhật ký và ảnh cuối vào `qa/render-android.log` và `qa/render-android.png`. Lệnh cuối chạy APK của game trong `build/`. Bài đo tổng hợp hiện tính trung vị bằng hai mẫu giữa. Bảng so sánh phía trên giữ cách tính P50 của hai lần chạy gốc. Trên phiên giả lập mới, trung vị khi vẽ toàn cảnh là 16,69 ms và 16,48 ms. So với lần đo 1.12.2 đầu tiên, ảnh cuối trùng cả 2.592.000 điểm ảnh RGB.

Đã chạy 16 bài Godot với hồ sơ riêng. Các bài gồm `mobile`, `startup`, `encounters`, `drill`, `layout`, `destruction`, `sections`, `preferences`, `operation`, `persistence`, `departure`, `builds`, `front`, `alphas`, `rooms` và `pressure`. Đã xem ảnh ban đêm, trước khi bắn, khi nổ và sau khi khôi phục nhà bị phá. Bài áp lực có tối đa 26 địch và 8 đồng đội. Trong 960 bước, CPU mất 6,82 ms ở trung vị, 13,80 ms ở phân vị 95 và 65,00 ms ở bước chậm nhất. Vẫn có bước vượt ngân sách 33,3 ms.

## Gói thử

Windows 1.12.2.0 đã chạy thử và thoát với mã 0. APK 1.12.2 mã 17 dùng khóa thử cho ARM64 và x86_64. AAB ARM64 chưa ký. Dự án Xcode đã xuất trên Windows với cảnh báo thuộc tính `boot_splash/fullsize`. Chưa tạo IPA hay thử trên iPhone. Chưa có kết quả về nhiệt độ, pin và độ ổn định trong phiên chơi dài trên điện thoại Android thật.
