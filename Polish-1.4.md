# RotGun 1.4.0 • Sau va chạm

[Xem video 35 giây](build/RotGun-1.4.0.mp4) · [So sánh từng giai đoạn](qa/overview14.png) · [Quy tắc dự án](AGENTS.md)

## Các cảnh cần xem

| Thời điểm | Trong game |
| --- | --- |
| 00:08 | Trực thăng đâm xuống đường. Lửa cuộn, khói đen, vành bụi và mảnh vỡ xuất hiện theo đợt. |
| 00:10–00:15 | Cửa bung, phi công bò khỏi khoang, kéo gối, chống tay, đứng lên rồi cầm súng. Camera lùi về góc chơi. |
| 00:16–00:20 | Rifle, shotgun, điện và băng có chớp nòng và vệt đạn riêng. |
| 00:20–00:27 | Bắn vào mặt tiền nhà. Lửa tạt theo gió tiếp tục cháy ở mảng tường bị phá sau khi khói nổ bay lên. |
| 00:27–00:35 | Lựu đạn tạo hố trên đường. Mảnh đất văng ra và nằm lại. Nhân vật đi xuống lòng hố rồi lên bờ bên kia. |

Video được dựng từ cảnh chạy bằng Godot ở 30 FPS. Đoạn trường bắn điều khiển bằng kịch bản, có ẩn HUD và đổi góc máy để nhìn rõ hiệu ứng. Các cảnh sử dụng vật liệu và bộ mô phỏng của game.

## Đối chiếu với [300 đề xuất](RotGun-300.md)

| Phạm vi | Đã làm và kiểm tra | Giới hạn hiện tại |
| --- | --- | --- |
| 001–010 | Chớp lóe bám đầu nòng thật, vỏ đạn văng, đèn theo màu súng, giữ góc ngắm ổn định khi chuyển cảnh. Xả 38 viên rifle hết 3,67 giây ở cả ba bước mô phỏng 30, 60 và 120 FPS. | Kết quả mô phỏng không đo tốc độ khung hình trên điện thoại. |
| 011–020 | Vệt máu theo hướng đạn, đạn ghém gộp sát thương, tia lửa trên giáp, giữ tùy chọn tắt máu. | Vẫn còn dùng quy tắc xác suất cho chí mạng. |
| 021–040, 141–150 | Lưới nền biến dạng, vành hố nhô lên, đất đá nảy, khói bốc cao và sẫm hơn, lửa ở mảng vỡ. Lưu và tải lại độ cao, thời gian cháy và mảnh vỡ trong Story. Có thể dập bằng bình chữa cháy. | Nhà còn nguyên, bậc thềm và vỉa hè là kết cấu riêng. Hố chỉ thay đổi mặt đất. Nhân vật đi qua được, không biến hố thành vật cản của AI. Lửa trên mảnh vỡ là hiệu ứng hình ảnh để giữ lối qua nhà. Xăng cháy vẫn gây sát thương. |
| 051–070 | Thử kích hoạt 25 vũ khí. Kiểm tra riêng đạn ghém, xung điện, lửa, băng, va chạm xe và tường, vệt rocket và hố lựu đạn. | Một số súng dùng chung kiểu vệt. Các phát trúng tức thời vẫn tính sát thương ngay. |
| Mở đầu Story | Khớp vai, khuỷu tay, bàn tay, hông, đầu gối và cổ phối hợp. Thử bỏ qua lúc 0, 8,03, 10,46, 11,66, 12,58 và 13,9 giây. | Cảnh được dàn dựng cho điểm rơi mở đầu. |

## Những điểm phát hiện thêm khi chơi thử

- Đã đổi góc cận cảnh để mái nhà không che tay và chân phi công. Đặt lại tư thế nhân vật khi bỏ qua cảnh.
- Đã sửa dấu dữ liệu độ cao để phân biệt đáy hố và vành hố. Bài thử lựu đạn đo được đáy thấp hơn mặt đường 0,37 đơn vị và vành nhô 0,11 đơn vị. Chuyển chỗ đứng, vị trí chiếu laser và mảnh vỡ theo độ cao nền.
- Đã xử lý độ rung còn sót từ cảnh trước ở khung hình đầu vào trường bắn. Nạp trước shader chớp nòng ở menu.
- Cần tiếp tục đo nhiệt độ, độ trễ và tốc độ khung hình trên thiết bị thật, kiểm tra vài chục phút nổ liên tục, ánh sáng khi nhiều nhà cháy cùng lúc, nền sát bậc thềm và chi tiết tiếp xúc bàn tay. Các mục ngoài sáu ghi chú vẫn theo [bảng rà soát trước](Polish-1.2.md).

## Kiểm tra lại

Dùng Godot 4.7.2 từ thư mục dự án. Các bài ghi tệp dùng thư mục riêng. Lệnh dưới đây chạy trong một cửa sổ PowerShell riêng cho QA.

```powershell
$env:APPDATA = (New-Item -ItemType Directory -Force -Path "$PWD/qa/profile-test").FullName
godot --headless --path game --import
foreach ($case in "recovery","flight","shock","destruction","sections","layout","polish","story","campaign") {
    godot --path game --script "../qa/$case.gd"
    if ($LASTEXITCODE -ne 0) { throw $case }
}
godot --path game --fixed-fps 30 --script ../qa/aftershock.gd -- test
godot --path game --fixed-fps 30 --write-movie ../qa/aftershock.avi --script ../qa/aftershock.gd
```

Các kịch bản kiểm tra 41 mặt tiền và 108 điểm đến, 12 khu Story trên hai tuyến, 8 phòng Arcade, 10 trùm, 10 dụng cụ, 20 biến thể zombie, lưu và tải, phá từng phần, nổ dây chuyền và cấu hình thấp. Đây là kiểm tra tự động. Phần cân bằng và nghiệm thu cửa hàng vẫn cần được đánh giá riêng.
