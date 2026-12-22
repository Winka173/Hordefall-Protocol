# RotGun 1.5.0 • Flight 07

[Xem video 60 FPS](build/RotGun-1.5.0.mp4) · [Tám đối thủ trong trường bắn](qa/f16-pack.png) · [Trang súng mới](qa/f16-guns.png)

## Thử ngay

Vào **Chế độ và trang bị → Trường bắn → Đột biến**. Tám đối thủ sẽ bao vây nhân vật. Nhấn **Đặt lại** để trở về bia tập. Chọn **Đổi súng** rồi chuyển tới trang 4 để thử tám khẩu mới. Trường bắn cho phép quan sát đòn mà không mất máu.

Video quay bằng Godot với camera cận cảnh và tình huống dàn sẵn. Đoạn đầu quay chậm cú lăn. Từ 00:04 có tám loại địch, 00:19 có tám khẩu súng, 00:30 có bốn công trình và 00:38 có cảnh phá từng phần xe.

## Cách đọc đòn

Từ chặng 2, đợt địch có thể xuất hiện Dragger, Hopper, Hemlock và Acid Toad. Chặng 3 thêm Vaulter và Fourfold. Từ chặng 4 có cả Weaver và Sickle. Tần suất còn phụ thuộc chế độ và lượt chơi.

| Địch | Dấu hiệu và cách né |
| --- | --- |
| Dragger | Mất một phần chân, chống cẳng tay kéo người tới từng nhịp. Để ý sát mặt đường khi phía trước có địch cao. |
| Hopper | Co chân còn lại rồi bật tới. Bước ra khỏi vùng cam trước khi vòng thu hết. |
| Hemlock | Ngửa đầu và phun ba viên máu hình quạt. Chạy ngang khỏi ba vòng nhỏ. Khi tắt máu, đạn chuyển sang màu hổ phách. |
| Acid Toad | Phun hai quả axit theo cung. Vùng xanh còn gây sát thương sau khi đạn rơi. Mặt nạ chống được axit. |
| Vaulter | Hạ người lấy đà rồi nhảy xa. Có thể bắn hạ khi đang bay. |
| Fourfold | Quái bốn tay giơ nắm đấm và đập đất. Lùi khỏi vòng lớn hoặc hạ nó trước cú đập. |
| Weaver | Quái sáu chân áp sát rồi vồ. Đổi hướng sau khi nó chốt điểm rơi. |
| Sickle | Quái hai lưỡi hái khom người, chém vào vùng trước mặt. Lách qua bên hông. |

Nhân vật giữ hướng súng khi chạy ngang, thu người lăn theo hướng lướt và trở lại tư thế bắn. Nhịp ném và phản ứng khi trúng đòn cũng thay đổi. Cú lăn dài khoảng 0,37 giây. Khả năng né sát thương vẫn chỉ kéo dài 186 mili giây đầu.

## Súng và hòm trong Story

Bốn kiểu nhà phụ có mặt tại 9 trong 12 khu. Có thể bỏ qua hòm mà vẫn hoàn thành nhiệm vụ chính. Ở Black Pine, đi dọc đường về phía dưới bên phải, tìm biển **DINER** và vào lấy Cinder Six.

| Vũ khí | Tác dụng | Nơi tìm |
| --- | --- | --- |
| Rail Lance | Xuyên giáp, bắn trúng tối đa tám mục tiêu thẳng hàng trước khi cộng bộ phận | Xưởng đúc ở Iron Yard |
| Frost Buck | Đóng băng bằng loạt đạn ghém tầm gần | Vườn ươm ở Relay 07 |
| Cinder Six | Đạn gây cháy trong 2,4 giây | Quán ăn ở Black Pine |
| Fork Coil | Truyền điện sang tối đa bốn địch gần đó | Xưởng đúc ở Dry Dock |
| Pile Driver | Đẩy bật mục tiêu bằng đạn nặng | Trạm cứu hoả ở Last Fill |
| Cluster Mortar | Bắn ba quả qua vật cản, lần lượt phát nổ | Trạm cứu hoả ở Lockdown hoặc Dawn Field |
| Leech Carbine | Hồi 2 HP khi hạ trực tiếp bằng đạn | Vườn ươm ở Mercy Clinic |
| Shard Fan | Bắn mảnh theo hình quạt, gây chảy máu | Quán ăn ở Tollway |

[Xem mặt tiền và nội thất](qa/lots16.png) · [Xem xe trước và sau khi trúng đạn](qa/fleet16.png)

Xe cứu hoả, xe bồn, xe cứu thương, xe kéo và xe tuần tra là vật cản có thể phá từng phần. Người chơi chưa thể lái xe. Mảnh vỡ nằm lại cho đến khi rời khu hoặc đặt lại trường bắn.

## Kiểm tra và giới hạn

- Đã thử 33 súng, 10 dụng cụ, 20 biến thể cũ và 8 biến thể mới. Bài thử sát thương riêng bao gồm né ngang, giáp, mặt nạ, ngắt đòn, tắt máu hai con phun axit cùng lúc và hạ địch giữa cú nhảy. Bài thử vũ khí kiểm tra từng hiệu ứng, gồm cả giới hạn tám mục tiêu của Rail Lance và ba lần nổ của Cluster Mortar.
- Đã thử lăn ở 30, 60 và 120 FPS mô phỏng, kiểm tra nhân vật trở lại tư thế bình thường. Các mức này không đại diện cho tốc độ trên điện thoại.
- Đã kiểm tra 12 khu Story, 4 trạm Arcade, trường bắn, 50 mặt tiền và 117 điểm tương tác. Bài thử tải lại bao gồm hòm đã lấy, xe bị phá và điểm lưu cũ có 25 ô đạn.
- Đối chiếu với [RotGun-300](RotGun-300.md), các mục 016, 085 và 162 mới đạt một phần. Zombie chưa bò dưới gầm xe hay nhảy từ mái nhà. Các con Acid Toad giãn lượt khi vùng gần người chơi còn axit, nhưng chưa bảo đảm luôn có lối ra khi nhiều loại địch cùng tấn công.

### Bản chạy và video

- Windows đã mở bản 1.5.0 và thoát sau 40 khung hình. Trên giả lập Android API 36, đã cài APK bản 8, vào trường bắn, gọi bầy đột biến và bắn rocket. Lần kế tiếp đã mở [trang súng mới](qa/rail16-weapons.png), chọn [Rail Lance](qa/rail16-mobs.png) và [bắn vào bầy](qa/rail16-move.png).
- Công cụ so sánh ảnh đã đọc 2.767 khung hình của video và không phát hiện hai khung liên tiếp trùng nhau. Đã xem trực tiếp các khung tiêu biểu. Video dùng bước thời gian cố định nên không dùng để đo hiệu năng trên máy thật.
- APK dùng chữ ký thử nghiệm. AAB chưa ký. Dự án iOS cần cấu hình Apple Team và dựng bằng Xcode trên macOS. Chưa thử trên điện thoại thật hoặc tích hợp Steamworks.
