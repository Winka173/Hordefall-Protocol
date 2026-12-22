# Hordefall Protocol

Game sinh tồn bắn súng góc nhìn chéo cho Windows, Android và iOS. Mở `game/project.godot` trong Godot 4.7.2. Các tài liệu và mốc thử cũ giữ tên RotGun để tiện đối chiếu.

## Mốc 1.7.0 • Flight 07

**[Chơi thử Viễn chinh](docs/RotGun-Phase-1.md)** · [Ảnh trong trận](qa/e18-real.png) · [Đến Last Fill](qa/e18-arrival.png) · [Windows](build/HordefallProtocol.exe) · [Android](build/HordefallProtocol.apk)

Chọn **Viễn chinh** ở menu chính. Sau cú rơi, tìm đồ trong nhà hoặc chiến đấu ngay trên đường. Trạm rút quân mở sau 30 giây ở vị trí xuất phát. Bấm **E**, nút **A** trên tay cầm hoặc **Gọi rút quân** trên điện thoại. Sau 3 phút, trận đánh sẽ tự bắt đầu ở vị trí hiện tại. Hạ Alpha rồi quay về trạm để đến Last Fill.

Đây là bản thử một khu và một lần chuyển khu. Viễn chinh có điểm lưu riêng cho từng hồ sơ. **Tiếp tục** vẫn mở lượt Story hoặc Arcade trước đó.

## Mốc đánh giá 1.6.0

**[Video 1.6.0](build/RotGun-1.6.0.mp4)** · [Lái xe, gọi không kích và phá từng phần](Polish-1.6.md)

Vào **Chế độ và trang bị → Trường bắn** rồi chọn **Sân bay** hoặc **Căn cứ 07**. Đến gần xe được đánh dấu và bấm **E** để lên hoặc xuống. Bấm **V** để gọi yểm trợ. Điện thoại có nút riêng cho từng thao tác.

## Mốc đánh giá 1.5.0

**[Video 1.5.0](build/RotGun-1.5.0.mp4)** · [Cách né từng đòn và vị trí hòm súng](Polish-1.5.md) · [Ảnh trường bắn](qa/f16-pack.png)

Chọn **Chế độ và trang bị → Trường bắn → Đột biến** để gặp cả tám loại địch mới. Dùng **Đổi súng** và đến trang 4 để thử tám khẩu mới. Story có thêm bốn kiểu công trình và năm mẫu xe có thể phá từng phần.

## Mốc đánh giá 1.4.1

**[Xem bản 60 FPS](build/RotGun-1.4.1.mp4)** · [Ảnh các cảnh chính](qa/review15.png) · [Thay đổi và số đo 1.4.1](Polish-1.4.1.md)

Bản 1.4.1 chỉnh chuyển động, ngắm bắn và đường đi sau phá hủy. Để xem lúc nạp súng và lướt, tua đến 00:35. Từ 00:43 có trận giữ tín hiệu ban đêm.

## Mốc đánh giá 1.4.0

**[Tài liệu gameplay để gửi review](RotGun-Gameplay-1.4.md)** · [Video 1.4](build/RotGun-1.4.0.mp4) · [Thay đổi và kiểm tra](Polish-1.4.md)

Bản 1.4.0 thêm hố nổ, lửa trên mảng nhà và xe vỡ, khói cao và đậm, chớp nòng và vệt đạn theo vũ khí. Phi công bò ra khỏi khoang rồi đứng dậy trước khi nhận điều khiển. [Xem cảnh trên giả lập Android](qa/android14-3.png).

Bản chơi thử bằng Godot 4.7.2. Toàn bộ cảnh 3D được dựng trong dự án theo [sáu ảnh tham chiếu](references/). Các quy tắc về mỹ thuật, vị trí nhà và phá hủy nằm trong [AGENTS.md](AGENTS.md).

[Tiến độ 300 mục](Polish-1.2.md) · [Xem video](build/Flight07-AC.mp4) · [Ảnh tổng hợp](qa/overview12.png)

## Tư liệu hiệu ứng nổ 1.3.1

**[Xem bản phối A + C trong game](build/Fire-AC.mp4)** · [Ảnh các giai đoạn](qa/flames-AC.png)

Bản chơi dùng khối lửa và khói cuộn A khi phát nổ. Sau khoảng 0,3 giây, các ngọn lửa C tạt theo gió bắt đầu xuất hiện trong khối lửa. Xác trực thăng, vệt xăng và súng phun lửa dùng C. Mức thấp giảm số hạt và nguồn sáng phụ. Dữ liệu nhiễu dùng chung được tạo sẵn bằng `qa/bake_fire.gd`.

[So sánh ngang](build/Fire-ABC.mp4) · [So sánh dọc](build/Fire-Mobile.mp4) · [Chiếu chậm 0,5×](build/Fire-Slow.mp4) · [A](build/Fire-A.mp4) · [B](build/Fire-B.mp4) · [C](build/Fire-C.mp4)

Ba mẫu thử dùng chung ánh sáng, góc máy và thời điểm sự kiện trong từng cảnh. A có quầng lửa cuộn và khói đen. B dùng các mảng màu và đường viền hoạt họa. C có viền lửa mềm, ngọn mảnh tạt theo gió. Các video A, B, C riêng được giữ lại từ vòng thử 1.3.0.

Sóng xung kích mất 0,76 giây để đi hết vùng tác động. Luồng khí đẩy zombie và mảnh vỡ, không cộng sát thương. Sóng tới thùng xăng sẽ kích nổ sau một nhịp ngắn. Bản máy tính chi tiết cao có khúc xạ hình ảnh, còn điện thoại và cấu hình thấp dùng vành sáng và bụi. Lửa bùng thành nhiều đợt, khói nở chậm, có tiếng trầm và tiếng mảnh rơi. Mức Shake Off tắt chuyển động camera khi nổ.

Để quay lại một mẫu từ mã nguồn, chạy lệnh sau với Godot 4.7.2. Số cuối 3 dùng bản phối trong game. Chọn 0, 1 hoặc 2 để thử riêng A, B hoặc C. Trình quay đặt lại cùng trạng thái ban đầu cho mỗi lựa chọn.

```powershell
godot --path game --fixed-fps 30 --write-movie ../qa/fire-preview.avi --script ../qa/flames.gd -- 3
```

## Thay đổi đáng chú ý

- **Hiện trường** giữ lại các tấm mái, ván, mảng xe và bộ phận văng ra. Thử bắn rocket vào góc nhà, chờ khói tan, đi vòng rồi quay lại. Để kiểm tra lưu và tải, vào Story, bắn phá, tạm dừng, về menu rồi chọn Continue. Cần một điểm lưu tạo từ 1.2.0 để có dữ liệu mảnh vỡ.
- **Trạm xăng** có vệt xăng loang, cháy lan, bình chữa cháy và còi xe kéo bầy đến. Các khu khác có đoàn di tản, mất điện, nam châm, tàu, nước tràn và hòm đồ có hai lựa chọn. Tìm hòm nhỏ có khóa vàng gần lề đường.
- **Cửa hàng** cho ghim bộ phận, đổi hàng tăng giá, bảo hiểm súng, nhận hợp đồng, đổi máu lấy sát thương và nâng cấp. Chọn Modes + Loadout → One Life để thử chế độ một mạng, không tạo điểm lưu. Sau chiến thắng, chọn Keep Going để vào vòng khó hơn.
- **Settings → More Settings** đổi Language sang VI, chọn một trong ba hồ sơ ở menu chính, chỉnh cỡ chữ nhỏ, gán phím và dời hai cần. Giao diện chính, nhiệm vụ và hội thoại đã có tiếng Việt. Một số tên vật phẩm, hướng dẫn, nhật ký và thông báo vẫn dùng tiếng Anh.
- **Log** có trang thống kê hạ địch trực tiếp từng súng và kỷ lục các chế độ. Trường bắn hiện tổng sát thương, chí mạng, số phát và thời gian khung hình dài nhất lúc giữ cò, tính bằng ms.

## Chơi thử

Mở [HordefallProtocol.exe](build/HordefallProtocol.exe) trên Windows hoặc cài [HordefallProtocol.apk](build/HordefallProtocol.apk) trên Android. Muốn sửa game, mở [project.godot](game/project.godot) bằng Godot.

- **Story / Flight 07** mở cảnh trực thăng rơi. Sau khi thoát khỏi xác máy bay, đến Dispatch lấy radio, tìm bản đồ và mở gara. Mỗi lượt qua 8 chặng, với 4 lần chọn nhánh. Bản đồ có tổng cộng 12 khu. Dùng Continue để tiếp tục lượt đã lưu. Chọn Story sẽ bắt đầu lượt mới.
- **Modes + Loadout → Firing Range** có sẵn rocket. Bắn góc nhà ở bên phải, thử bắn từng phần chiếc xe đỏ bên trái và thử sát thương lên nhóm zombie. Chọn Reset để dựng lại trường bắn. Chọn Weapons để đổi súng.
- **Settings** có mức rung, máu, hiệu ứng, âm thanh, giới hạn khung hình, vị trí cần điều khiển và hỗ trợ ngắm. Chọn Blood Full để xem các mảnh văng khi hạ zombie bằng vũ khí mạnh.

| Thao tác | Máy tính | Điện thoại |
| --- | --- | --- |
| Di chuyển | WASD | Kéo bên trái |
| Bắn | Ngắm bằng chuột, giữ chuột trái | Kéo bên phải về hướng muốn bắn |
| Nhặt đồ hoặc tương tác | E | Chạm nút hành động khi đến gần |
| Đổi súng, nạp đạn | Q hoặc 1 / 2, R | Chạm vũ khí hoặc bảng đạn |
| Lướt, dùng dụng cụ | Shift, G | Dash, nút tên dụng cụ |
| Chọn phần gắn súng, ném | F, Space hoặc chuột phải | Chọn ô rồi giữ Throw, kéo để ngắm và thả để ném |
| Nhật ký, tạm dừng | Tab, Esc | Log, nút tạm dừng |
| Bỏ qua phim | Enter, Esc hoặc Space | Skip |

## Hình ảnh từ các bản chơi thử

[Video 54 giây có âm thanh](build/Flight07-AC.mp4) quay bằng Godot ở 1280 × 720. Khoảng giây 8 là cú rơi. Từ giây 19, đoạn quay chuyển sang sân tập có điều khiển bằng kịch bản để thử phá nhà, bắn zombie và phá xe. Từ giây 32 là trạm xăng, đoàn di tản, bãi sắt và đập nước.

| Va chạm | Sau khi nhân vật thoát ra |
| --- | --- |
| ![Cú rơi](qa/flight248.png) | ![Xác máy bay](qa/flight450.png) |
| ![Tường và mái văng](qa/breach.png) | ![Khoảng hở sau vụ nổ](qa/opening.png) |
| ![Đầu xe tách khỏi thân](qa/metal.png) | ![Khung xe còn lại](qa/front.png) |

[Ảnh trên giả lập Android](qa/android-breach.png) · [Toàn cảnh đường](qa/map0.png) · [Trạm xăng](qa/map1.png) · [Khu ban đêm](qa/night.png)

| Đoàn di tản | Đập xả lũ |
| --- | --- |
| ![Đoàn xe](qa/district5.png) | ![Nước tràn](qa/district9.png) |
| ![Trạm xăng](qa/fire.png) | ![Cửa hàng](qa/shop-vi.png) |

## Kiểm tra bản 1.3.1

- Đã khởi động bản Windows và chạy APK 1.3.1 trên giả lập Android. Xem [lúc va chạm](qa/android131-2.png) và [lúc lửa còn cháy trên xác máy bay](qa/android131-4.png).

- Kịch bản `qa/shock.gd` kiểm tra lúc nổ, lúc hai lớp lửa chồng lên nhau, lúc chỉ còn lửa dưới đất và khi dập tắt trên cả hai mức đồ họa. Đã chạy lại các bài thử bay, phá hủy, lưu và tải, chiến dịch và Arcade.

Các kịch bản trong `qa/` bật chế độ thử trước khi đưa game vào cây cảnh để tránh ghi hồ sơ người chơi. Ví dụ khi chạy từ thư mục gốc với Godot có trong PATH.

```powershell
godot --path game --resolution 1080x608 --script ../qa/shock.gd
godot --path game --headless --script ../qa/layout.gd
godot --path game --headless --script ../qa/sections.gd
godot --path game --headless --script ../qa/story.gd
godot --path game --headless --script ../qa/campaign.gd
godot --path game --resolution 1080x608 --script ../qa/destruction.gd
```

- **Sóng xung kích** đã thử cả hai cấu hình, thứ tự trúng theo khoảng cách, mảnh cũ bật lên, giới hạn số hiệu ứng, tắt rung, kết thúc và đặt lại. Ở bản 1.3.0 đã thử bản Windows và [bắn rocket trên giả lập Android](qa/android13-blast.png). Sân tập ghi nhận một khung hình 134,2 ms trên giả lập khi giữ cò. Chưa đo trên điện thoại thật.
- **Bố trí.** Đã kiểm tra hướng cửa, khoảng lùi, hình chiếu mái và lối vào của 41 công trình. Kiểm tra đường tới 108 điểm trong 12 khu Story bằng lưới điều hướng.
- **Phá hủy.** Mỗi nhà có 14 đoạn va chạm liên kết thành 7 mảng kết cấu. Mép vỡ biến đổi theo từng mảng và được lưu. Đã thử phá lần lượt cả 7 mảng, bắn vào đầu, thân, đuôi xe, nổ dây chuyền, nhặt đồ sau khi phá, tải lại và tắt máu. Mảnh vỡ nằm nguyên trong khu. Khi có hơn 74 mảnh đang bay ở cấu hình thấp hoặc 188 ở cấu hình cao, các mảnh bay lâu nhất hạ xuống sớm. Game gộp mảnh tĩnh cùng kiểu để giảm số lần vẽ. Điểm lưu Story giữ vị trí và góc xoay, ước tính điểm rơi nếu lưu giữa vụ nổ. Chuyển khu, tạo lượt mới hoặc đặt lại trường bắn sẽ dọn hiện trường. Phá hủy áp dụng cho các đối tượng được cấu hình trong vùng chơi. Nhà ở đường chân trời là cảnh nền.
- **Chiến dịch.** Bot hoàn thành 8 phòng Arcade. Kịch bản Story kiểm tra hai tuyến đi qua cả 12 khu, chuyển chặng, tải lại, 10 loại boss, kết thúc và bỏ qua phim. Kịch bản di chuyển thẳng tới điểm tương tác và cấp sát thương để kiểm tra tiến trình. Cần thêm người chơi thật để đánh giá độ khó. Đã kích hoạt 25 khẩu súng, 10 dụng cụ và 20 biến thể zombie trong thử nghiệm.
- **Thiết bị.** Đã mở bản Windows, cài APK 1.2.0 và thử cảm ứng trên giả lập Android. Cần thử thêm trên điện thoại thật, gồm máy yếu, đánh giá nhiệt, thời lượng pin, hiệu năng khi có nhiều vụ nổ và lưu khi ứng dụng chạy nền.

- **Lưu và tải** đã thử hơn 600 mảnh trên cấu hình thấp với hồ sơ QA độc lập, gồm cả trường hợp vượt số mảnh mô phỏng và khởi tạo lại màn. Đã mở [điểm lưu cũ trên Android](qa/android-resume.png) sau khi nâng từ 1.1.0.
- **Hiệu năng bản 1.2.0** còn khựng trên giả lập Android khi giữ cò rocket. [Lần đo đầu](qa/android-performance.png) và [lần thử lại](qa/android-repeat.png) ghi nhận khung hình dài nhất 146,8 và 121,7 ms. [Khi giảm chi tiết](qa/android-low.png), số đo vẫn lên tới 146,9 ms. Đây là số lớn nhất khi giữ cò trên giả lập, chưa thể suy ra tốc độ của thiết bị thật.

Để chạy riêng bài thử ghi đĩa trên Windows, dùng PowerShell ở thư mục gốc. Tệp thử nằm trong qa/profile-test.

```powershell
$originalAppData = $env:APPDATA
try {
    $env:APPDATA = (New-Item -ItemType Directory -Force -Path "$PWD/qa/profile-test").FullName
    godot --path game --resolution 1024x576 --script ../qa/polish.gd
} finally {
    $env:APPDATA = $originalAppData
}
```

## Phát hành

[Danh sách 300 đề xuất](RotGun-300.md) vẫn còn hạng mục chưa hoàn thành. Bản này chưa qua quy trình nghiệm thu để phát hành lên cửa hàng. Mỹ thuật được dựng lại từ ảnh nên còn khác biệt về chi tiết và màu sắc. Chưa kiểm tra hết công thức, cân bằng từng vũ khí, thời gian chơi dài, bản địa hóa và yêu cầu phát hành.

- Android có APK thử nghiệm và [AAB arm64 chưa ký](build/HordefallProtocol-unsigned.aab). Cần khóa ký phát hành của chủ game.
- iOS có [dự án Xcode](build/ios/HordefallProtocol.xcodeproj/). Thay YOURTEAMID trong cấu hình xuất bằng Apple Team ID thực, kiểm tra ký ứng dụng và chạy trên macOS cùng thiết bị iOS.
- Windows có bản chạy độc lập. Chưa tích hợp Steamworks hoặc đưa lên Steam.

