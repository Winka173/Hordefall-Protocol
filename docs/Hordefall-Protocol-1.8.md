# Hordefall Protocol 1.8.0 • Báo cáo chơi thử

Bản 1.8.0 có thể chơi từ vụ rơi trực thăng ở Black Pine đến lúc rút khỏi Dawn Field. Các phần dưới đây ghi rõ phạm vi của năm tài liệu thiết kế trong thư mục `docs`. Bản này dùng để kiểm tra gameplay, chưa đủ điều kiện phát hành thương mại.

![Menu, trực thăng, trạm, bản đồ và chiến đấu](../qa/hordefall-18.png)

## Một lượt chơi

1. Chọn **Viễn chinh**. Sáu lớp có sẵn. Mười lớp còn lại mở bằng tín dụng. Mỗi lớp mở thêm một lựa chọn vũ khí khởi đầu ở mốc 40 điểm thành thạo. Có thể đổi vũ khí khởi đầu, độ nguy hiểm, điều kiện chiến trường và mã lượt chơi. Chọn **Xuất phát**.
2. Sau khi trực thăng rơi, tìm hòm, vật tư và người sống sót. Bản đồ cho biết vị trí cửa, đồ chưa nhặt, tín hiệu vô tuyến và ba điểm rút. Những công trình ngoài khu trung tâm dùng cùng cách ẩn mái, phá từng phần và lưu hư hỏng như các công trình cũ.
3. Giữ tiền đồn, cứu người hoặc tìm thùng tiếp tế. Có thể bỏ qua nhiệm vụ. Hoàn thành nhiệm vụ giúp tăng quân số, gọi yểm trợ hoặc giảm áp lực khi rút. Để gọi trực thăng, cần có lượt yểm trợ, sau đó mở bản đồ và đổi sang **Gunship Support**.
4. Trạm chính mở sau 30 giây. Hai trạm ngoài rìa có nhiệm vụ kèm thưởng. Thất bại ở đó vẫn có thể rút qua trạm giữa. Nếu chưa gọi, sau 195, 245, 285 và 330 giây tương ứng với bốn khu, trò chơi tự bắt đầu giai đoạn chuẩn bị.
5. Người chơi có 15 giây chuẩn bị, được tự do di chuyển suốt trận. Đợt hai bắt đầu ở giây 45. Alpha có thể xuất hiện từ giây 75 khi đã điều đủ 52 địch thuộc bầy và người chơi hạ ít nhất 44 con. Boss của nhiệm vụ phụ được tính riêng.
6. Hạ Alpha, nhặt đồ, nâng cấp và chọn tuyến. Hai lần chọn đầu có hai hướng đi. Chặng cuối dẫn tới Dawn Field. Hạ boss cuối sẽ ghi nhận chiến thắng. Chọn rút để kết thúc hoặc ở lại trên cùng chiến trường. Chết trong Endless vẫn giữ chiến thắng. Có thể tự rút khi đang chơi Endless.
7. Mỗi lượt mới đặt lại kỹ năng trong trận, vật phẩm, trang bị và đồng đội. Hồ sơ giữ tín dụng, mẫu nghiên cứu, lớp mở khóa, độ thành thạo, độ nguy hiểm, sổ tay và tối đa 30 kết quả. Có thể đánh dấu tối đa 10 lượt yêu thích. Khi đầy, trò chơi loại kết quả cũ nhất chưa đánh dấu. Chơi lại dùng mã bản đồ, lớp, điều kiện và độ nguy hiểm của lượt đó. Phải tự xây dựng lại trang bị.

## Những phần đã nối vào game

[Bảng đối chiếu từng mục](Hordefall-Catalog.md) ghi mẫu gốc của từng boss, nhóm địch, hướng xử lý sự kiện, bố cục khu và vai trò của đơn vị.

| Tài liệu | Phạm vi có thể thử | Giới hạn |
| --- | --- | --- |
| 01 | Bốn khu, chọn tuyến, trạm rút, hai đợt địch, Alpha, hậu quả sự kiện, thắng và ở lại. | Chưa có dữ liệu phân bố thời lượng từ người chơi thật. |
| 02 | 16 lớp, hai nhánh mỗi lớp, 12 nút mỗi cây, chiêu cuối, 5 ô nâng cấp, 8 vật phẩm cộng dồn. Có 12 loại tháp, 14 drone, 10 đồng minh, 8 sinh vật và 12 loại yểm trợ. | Nhiều nút, đơn vị và kỹ năng dùng chung hiệu ứng hoặc mô hình. Chưa cân bằng hết các tổ hợp. |
| 03 | Hướng tấn công, sườn thứ hai, giới hạn số lượng và chi phí địch, cảnh báo đòn, boss chuyển pha, 20 cấu hình bầy. Dữ liệu có 80 hồ sơ địch, 32 biến thể tinh nhuệ và 40 boss. | Boss dùng chung 10 mẫu tạo hình cơ sở. Chưa nghiệm thu riêng cách khắc chế và hiệu ứng từng loại. |
| 04 | Viễn chinh là chế độ chính, có trường bắn và lối tiếp tục lượt cũ. Có độ nguy hiểm 0–10, điều kiện trận, nghiên cứu, lịch sử, tiến trình sau chiến thắng và boss đồng thời trong Endless. | Đã có bảng chi tiết trang bị, đánh dấu yêu thích và chơi lại. Còn thiếu một số nhánh nghiên cứu, nhóm huy hiệu và thống kê đóng góp sát thương theo nguồn. |
| 05 | 30 cấu hình khu dùng 12 bố cục trung tâm. Bố trí theo mã lượt, 11–16 công trình vào được, 8 hướng địch, 3 trạm, 80 sự kiện dùng 7 nhóm hành vi. Có 11 nhiệm vụ rút quân ngoài trạm chính. | 40 loại công trình dùng chung mô-đun và 5 nhóm nội thất ngoài trung tâm. Chưa có đủ 10 hoạt cảnh phương tiện rút quân, mọi loại công trình độc bản và toàn bộ đạo cụ trong danh mục. |

`qa/catalog.cjs` tạo dữ liệu `game/catalog.gd` từ các bảng thiết kế. Mục có trong bảng chỉ được tính là đã chạy khi có logic và bài thử tương ứng. Bộ sinh khu phiên bản 2 tách luồng ngẫu nhiên của lô đất, vật phẩm, sự kiện, tuyến và bầy. Bố cục vẫn theo một trục đường, ngắn hơn mục tiêu đi bộ xuyên bản đồ trong tài liệu 05. Các lượt 1.7 tiếp tục dùng luật một khu cũ.

## Điều kiện và thử thách

Chọn một điều kiện cho mỗi lượt. Mức tăng tín dụng hiển thị ngay dưới nút chọn. Điều kiện cấp 3 mở khi hồ sơ đạt độ nguy hiểm 1. Cấp 4 mở ở độ nguy hiểm 2. Độ khó của lượt đang chơi có thể thấp hơn mốc mở khóa. Bản này có luật thường, Blood Moon và 20 điều kiện của tài liệu 04.

- **Double Alpha** thêm một Alpha vào đợt hai. **Boss Invasion** đưa Alpha vào giai đoạn khám phá. Hạ Alpha phụ chỉ hoàn thành mục tiêu liên quan đến nó.
- **One Weapon** giữ súng chính đã chọn và đổi hòm vũ khí thành phế liệu. **Random Arsenal** chọn vũ khí đầu trận theo mã lượt chơi.
- **No Reinforcement** chặn yểm trợ quân sự. Vẫn có thể cứu người và dùng kỹ năng của lớp mình.
- **Nightmare Protocol** kết hợp mất điện, địch di chuyển nhanh, địch có giáp và tần suất xuất hiện địch tinh nhuệ cao hơn.

![Thiết lập thử thách và xem lại trang bị](../qa/p19-archive.png)

## Kiểm tra

Dùng Godot 4.7.2 trên Windows, hồ sơ riêng trong `qa/profile-exp19` và `qa/profile-exp18`. Chạy từ thư mục gốc bằng PowerShell.

```powershell
./qa/check.ps1 -Godot "Godot_v4.7.2-stable_win64_console.exe" -Extended
```

| Bài thử | Kết quả quan sát |
| --- | --- |
| `protocols.gd` | Khởi tạo 22 cấu hình. Kiểm tra điều kiện mở, Alpha phụ, một súng chính, đột biến bất ổn, loại trừ yểm trợ, đánh dấu yêu thích và chơi lại. Chưa cân bằng từng điều kiện qua trọn lượt. |
| `operation.gd` | Vượt bốn khu, tải lại giữa trận boss và ở màn chọn tuyến, ở lại Dawn Field, chết sau khi thắng và bắt đầu lượt mới. |
| `persistence.gd` | Ghi và đọc tệp thật. Kiểm tra hòm đã mở, hố nổ ở lô ngoài, đội hình, chuyến bay yểm trợ, tiến độ trạm phụ, đổi tuyến và sang khu mới. |
| `regions.gd` | Mỗi mã lượt 53808 và 7292 chạy 30 cấu hình. Mỗi lần kiểm tra 357 mặt tiền, 507 điểm tương tác, các điểm rút và nhiệm vụ. |
| `contracts.gd` | Mô phỏng điều kiện thành công của 80 sự kiện, kiểm tra trả thưởng một lần và 11 nhiệm vụ rút phụ. Bài thử di chuyển thẳng đến mục tiêu và tự hạ địch. |
| `roster.gd` | Khởi tạo các lớp, 192 nút kỹ năng, 44 đơn vị, 12 lệnh hỗ trợ, 80 hồ sơ địch và 40 boss. Kiểm tra kích hoạt và chuyển pha cơ bản. |
| `endless.gd` | Mô phỏng tăng tốc 1.800 giây, tải lại ở phút 15, lên mức 25, cùng lúc có hai boss và rút thành công. Số node quan sát sau giai đoạn đầu từ 380 đến 533. Bài thử chủ động dọn địch, chưa đo FPS hoặc bộ nhớ trên máy thật. |
| `layout.gd`, `destruction.gd`, `sections.gd` | 50 mặt tiền và 117 điểm cũ. Thử mở đường qua nhà, phá sáu phía xe, sập khi mất nửa kết cấu, nổ dây chuyền, tắt máu và cấu hình thấp. Còn 199 mảnh sau 36 giây trong bài thử phá hủy. |
| `expedition.gd`, `expedition_save.gd` | Bản một khu vẫn cho rút thủ công và tự động. Đọc lại đủ tám giai đoạn và kiểm tra tách hồ sơ. |

Với mã lượt 5247 và lớp Drone Operator, bot đứng gần trạm thắng sau 461,6 giây khi gọi rút ngay, hạ 255 địch và gặp tối đa 10 địch cùng lúc. Khi chờ rút tự động, bot thắng sau 1.402,6 giây, hạ 595 địch và gặp tối đa 16 địch cùng lúc. Hai bài thử dùng thời gian mô phỏng với bước 1/30 giây. Chỉ lượt chờ rút tự động nằm trong mục tiêu 20–30 phút.

![Cảnh trong công trình, ban đêm và lúc chọn tuyến](../qa/hordefall-windows.png)

Đối chiếu [300 đề xuất](../RotGun-300.md), các thay đổi lần này liên quan đến cứu hộ, đồng đội, chọn tuyến, chiến đấu và phá hủy. Vẫn cần đo nhịp bắn ở nhiều tốc độ khung hình, độ trễ khi dồn nhiều vụ nổ và độ ổn định trên điện thoại thật. Sáu ảnh gốc ở `references/` được giữ riêng trên máy phát triển.

## Những phần cần kiểm tra thêm

- Danh sách 40 tình huống trong tài liệu 03 và 80 sự kiện trong tài liệu 05 có phần trùng nhau. Trò chơi dùng danh sách 80 sự kiện qua bộ điều phối chung. Chưa đối chiếu từng tình huống của tài liệu 03 với hành vi cuối cùng. Một số cuộc gọi vẫn chỉ là biến thể của cứu hộ, tiếp tế hoặc phòng thủ.
- Danh mục chiến trường còn có 12 vật liệu, 60 đồ vật, 24 loại địa điểm, 18 loại quân, 6 xe, 9 máy bay và 10 cách thể hiện cảnh rút quân. Đây là số mục trong tài liệu thiết kế. Phải kiểm tra riêng mô hình, phản ứng va chạm, hiệu ứng và đường đi trước khi nghiệm thu từng mục. Xe lái được đã có ở bản cũ được giữ lại ở Black Pine, căn cứ, sân bay và trường bắn.
- Tâm bản đồ dùng lại bố cục dựng sẵn. Hai dải lô phụ, nội thất và vật phẩm thay đổi theo mã lượt. Chưa có đủ nhánh đường khác nhau cho từng địa điểm. Kiểm tra hai mã lượt chưa bao phủ mọi mã có thể sinh. Độ phân giải lưới hố nổ trên bản đồ mở rộng thấp hơn bản đồ cũ.
- Bài thử trên giả lập Android dùng màn hình 2400 × 1080. Đã chọn lớp, bỏ qua phim mở đầu, xem bản đồ và kỹ năng, bắn, tạm dừng rồi khởi động lại. Khi tiếp tục, vẫn còn 35/38 viên, góc nhà bị phá và hiện trường cháy. Godot có lúc biên dịch lại bộ đổ bóng khi mở lại ứng dụng.

![Bắn, tạm dừng, mở lại và tiếp tục](../qa/p19-reenter.png)

## Đóng gói

Godot 4.7.2 trên Windows từng dừng lúc chuyển đổi hai phông chữ đồng thời sau khi giải nén mã nguồn. Trình biên tập hiện nhập từng tệp lần lượt. Cấu hình này chỉ áp dụng cho bước nhập tài nguyên.

Mã nguồn có trong Git. Ảnh tham chiếu gốc, thư mục Gradle, khóa ký, hồ sơ QA và tệp cài đặt được giữ riêng.

Tên hiển thị là **Hordefall Protocol**. Giữ mã ứng dụng di động `com.rotgun.survival` để tương thích với bản cũ khi ký bằng cùng khóa. Trên Windows, game sao chép hồ sơ RotGun hợp lệ nếu chưa có tệp đích. Thư mục lưu cũ được giữ nguyên.

Windows dùng bản x64. Android có APK thử nghiệm arm64 và x86_64, cùng AAB arm64 chưa ký, mã bản dựng 11. iOS có dự án Xcode, cần cấu hình Apple Team ID và ký trên macOS. Godot cảnh báo về thuộc tính màn hình khởi động khi xuất iOS. Chưa có IPA, Steamworks hay bản phát hành trên cửa hàng. Chưa kiểm tra trên điện thoại thật. Một số tên kỹ năng, mô tả, sự kiện và chuỗi ghép vẫn còn tiếng Anh.
