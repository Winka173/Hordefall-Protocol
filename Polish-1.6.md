# RotGun 1.6.0 • Sân bay và căn cứ

[Xem video](build/RotGun-1.6.0.mp4) · [Ảnh trong game](qa/showcase17.png) · [Bốn lần bắn vào nhà chứa máy bay](qa/hang17.png)

## Thử trong hai phút

1. Vào **Chế độ và trang bị → Trường bắn**. Bên phải có nút **Sân bay** và **Căn cứ 07**. Đổi bản đồ sẽ dựng lại hiện trường và trang bị Rocket Tube.
2. Tìm xe có chữ **Lái xe**. Đến gần và nhấn **E** trên bàn phím, **A** trên tay cầm hoặc chạm nút trên màn hình. Dùng WASD hoặc cần trái để lái. Hướng ngược với đầu xe sẽ cho xe lùi. Thả cần để phanh. Nhấn lại nút tương tác để xuống xe.
3. Dùng **Gọi bầy**, hướng về địch rồi nhấn **V**, D-pad lên hoặc nút **Không kích**. Ba vòng cam đánh dấu vị trí thả bom. Rời vùng nguy hiểm trước khi máy bay tới. Trong trường bắn có thể gọi lại sau khi máy bay rời đi và hết thời gian chờ.
4. Bắn lệch về một góc xe. Chờ khói tan, đi vòng sang phía bên kia và bắn vào góc đối diện. Thử bắn qua lỗ vừa mở. Phát tiếp theo chỉ phá thêm khi đạn chạm phần còn nguyên. Thử lại với nhà chứa máy bay.
5. Chọn **Đặt lại** để khôi phục xe, công trình và địa hình. Trường bắn miễn sát thương cho nhân vật.

## Trong chiến dịch

- Tại Black Pine có xe để lái sau khi rời xác trực thăng. Chọn nhánh **Fort 07** ở chặng 3 để tới khu quân sự. **Dawn Airfield** là điểm cứu hộ ở chặng 8. Hai khu này mở rộng bán kính chơi từ 16,9 lên 23,6 đơn vị. Vẫn có tám chặng trong một lượt.
- Fort 07 thay khu Lockdown, có doanh trại dài, trại giam, kho quân dụng và tháp canh. Dawn Airfield thay Dawn Field, có đường băng, bãi đỗ, máy bay hai động cơ, nhà chứa mái vòm và tháp điều khiển. Các điểm tương tác chính vẫn theo thứ tự cũ.
- Mỗi khu trong hai khu trên cho một lần không kích. Khi đi bộ, vị trí ngắm nằm trước người chơi khoảng 7,4 đơn vị. Khi lái, hướng ngắm theo đầu xe. Bom có thể gây sát thương cho nhân vật ở gần tâm nổ, phá công trình và kích nổ nhiên liệu.
- Chỉ xe có nhãn mới lái được. Tăng tốc để húc địch. Bầy địch có thể làm hỏng xe khi xe dừng. Khi một mảng thân xe bị phá, nhân vật tự xuống và xe mất khả năng di chuyển. Xuống xe để dùng súng, nhặt đồ hoặc tương tác với nhiệm vụ. Máy bay đậu có thể bị phá. Máy bay yểm trợ bay tự động.
- Điểm lưu Story giữ vị trí, hướng và tình trạng xe, trạng thái ngồi trong xe, lượt không kích và các quả bom chưa rơi. Khi tiếp tục, xe khởi động từ trạng thái đứng yên.

## Phá từng phần

Xe thường có sáu vùng, gồm hai bên đầu, thân và đuôi. Xe chở tù dài có mười vùng. Phá đủ một nửa số vùng thì toàn xe nổ. Nhà có bảy mảng chịu lực. Mỗi góc tính một mảng dù có cả tường trước, tường bên và mái. Mảng thứ tư bị phá sẽ kéo sập phần còn lại. Mảnh vỡ và hố nổ nằm lại trong khu. Ngưỡng này tính theo số mảng đã vỡ, không tính theo số lần bóp cò.

## Kiểm tra

Đã kiểm tra sáu hướng bắn Rocket Tube vào xe, bốn góc nhà chứa, cánh máy bay, lên xuống xe, va chạm ở biên, tự thoát khi xe hỏng, lưu giữa đợt thả bom và chuyển dữ liệu xe cũ. Bài kiểm tra bố trí bao gồm 12 khu, 50 mặt tiền và 117 điểm tương tác. Kiểm tra đường đi trước và sau phá hủy không phát hiện sai lệch trên 53.082 ô đã xét.

Video quay trong Godot theo kịch bản. Camera di chuyển riêng, một số đoạn giảm tốc hoặc tua nhanh để xem vụ nổ và hậu quả. Các lượt thử đặt nhân vật tại góc bắn và cấp lại đạn. Kết quả chưa xác nhận cân bằng độ khó, hiệu năng chơi dài trên điện thoại thật hoặc khả năng phát hành lên cửa hàng.

### Đối chiếu với danh sách 300 đề xuất

Mục 141 đã có bài thử đạn chạm thân xe và đi qua mảng vỡ. Mục 023 đã thử nổ dây chuyền giữa các thùng. Bản này chưa kiểm tra riêng độ trễ từng thùng ở mọi cấu hình. Mục 156 về chọn thời điểm đón trực thăng và mục 275 về đoàn xe di tản vẫn là đề xuất.

### Mốc xem video

| Thời gian | Nội dung |
| --- | --- |
| 00:00 | Sân bay, nhà chứa và tháp điều khiển |
| 00:06 | Căn cứ quân sự ban đêm |
| 00:09 | Lên xe, húc bầy địch, xuống xe |
| 00:15 | Máy bay yểm trợ thả ba quả bom |
| 00:21 | Bắn ba vị trí trên cùng một xe |
| 00:32 | Bắn bốn góc nhà chứa máy bay |

Công cụ so sánh độ sáng đã quét 2.915 khung hình. Có 14 cặp khung liên tiếp trùng nhau ở đoạn ngắm trước khi gọi máy bay. Đã xem trực tiếp các khung tiêu biểu. Video được ghi theo bước thời gian cố định, không dùng để suy ra tốc độ khung hình khi chơi.

### Bản chạy

- Windows đã mở bản 1.6.0 và thoát sau 40 khung hình.
- Giả lập Android API 36 đã cài APK mã bản dựng 9. Đã dùng thao tác chạm để [đến gần xe](qa/flight17-approach.png), [lên xe và lái](qa/flight17-drive.png), xuống xe, [chuyển sang sân bay](qa/flight17-apron.png), [gọi hỗ trợ](qa/flight17-boom.png) và [vào căn cứ](qa/flight17-fort.png). Ảnh chụp không kích trên Android ghi lại vòng cảnh báo trước khi bom chạm đất.
- APK dùng chữ ký thử nghiệm. AAB arm64 chưa ký. Godot xuất được dự án Xcode nhưng cảnh báo về thuộc tính màn hình khởi động và yêu cầu macOS để tạo IPA. Chưa ký iOS, chưa thử trên điện thoại thật và chưa tích hợp Steamworks.
