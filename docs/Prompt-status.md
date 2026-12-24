# Hordefall Protocol • Tiến độ 5 master prompt

Cập nhật ngày 24/12/2026 cho bản thử Routes, sau bản Nano Banana. Cả năm nhóm đã có chức năng chơi được. Chưa nhóm nào đủ bằng chứng để nghiệm thu toàn bộ. Bảng dùng số **tên tệp** vì tiêu đề bên trong lần lượt là 01, 05, 06, 08 và 09.

| Tệp và mục nghiệm thu | Đã có trong game | Việc cần làm trước khi nghiệm thu |
| --- | --- | --- |
| [01 · Viễn chinh, mục 30](master_prompt_01.md) | Bốn khu từ Black Pine tới Dawn Field, loot cộng dồn, chọn tuyến, sự kiện, bầy đánh theo hướng, gọi rút chủ động hoặc tự động, trùm và lựa chọn ở lại. | Đo thời lượng với người chơi thật. Kiểm tra cách chạy vòng và lợi thế khi chờ hết giờ. |
| [02 · Lớp và đồng đội, mục 37](master_prompt_02.md) | 16 lớp, 192 nút kỹ năng, 16 chiêu cuối, 44 cấu hình đơn vị thân thiện, bốn lệnh, 12 lệnh yểm trợ. | So sánh tỉ lệ thắng của từng nhánh ở nhiều cấp nguy hiểm. Kiểm tra đội đông trên điện thoại thật. |
| [03 · Địch và boss, mục 64](master_prompt_03.md) | 80 hồ sơ địch, 32 biến thể tinh anh, 20 kiểu bầy, 40 boss, 80 sự kiện, trạm rút trung tâm và 11 dạng hợp đồng. Đã thử 320 lần ra đòn qua ba pha của 40 boss. | 40 boss dùng chung 44 hành động. Kiểm tra khả năng đọc tín hiệu né khi nhiều đòn chồng nhau, đặc biệt với hai boss. |
| [04 · Tiến trình và Vô tận, mục 44](master_prompt_04.md) | Sở chỉ huy, thành thạo lớp, nghiên cứu, bản vẽ, sổ tay, lịch sử, thử trang bị, lưu chiến thắng trước khi ở lại chiến trường. | Đo tốc độ mở khóa, mức tiêu thụ bộ nhớ, pin và nhiệt độ qua nhiều giờ chơi thực. Còn mã tương thích cho các lượt cũ. |
| [05 · Chiến trường, mục 56](master_prompt_05.md) | 30 cấu hình khu vực trên 12 bố cục chính, 40 loại nội thất nhà phụ, 24 loại địa điểm, 60 đạo cụ, 12 vật liệu phá hủy, 10 cảnh rút. | Tăng khác biệt hình học giữa những khu dùng chung bố cục. Thử thêm seed, lối đi khi phá nhiều vị trí và tình huống chiến trường đông trên máy yếu. |

## Chọn tuyến sau khi rút

![Hai lựa chọn có phần thưởng, điểm khám phá, nguy cơ và trùm khác nhau](../qa/hordefall-regional.png)

- Mỗi thẻ cho biết địa hình, bầy mở đầu, nguy cơ, một điểm khám phá, khả năng yểm trợ, món được cộng khi đến và nhóm súng ưu tiên. Độ nguy hiểm áp dụng cho cả lượt nên nằm ở đầu màn hình. [Bản tiếng Anh với cỡ chữ lớn](../qa/hordefall-regional-large.png).
- Trùm chưa có trong sổ tay hiện là **Chưa rõ**. Dấu sao cho biết hợp đồng mở khu cách ly có thể thay trùm. Luật hỗn loạn vẫn thay đổi bầy khi giao tranh.
- [Dữ liệu tuyến](../game/routes.gd) dùng cùng seed với khi vào khu. Ví dụ Mercy Clinic cho gel y tế và ưu tiên súng sinh học. Last Fill cho đạn bọc và ưu tiên súng lửa. Sau bước xét bản vẽ và sở thích cá nhân, súng đủ điều kiện còn 30% cơ hội được chọn từ nhóm của khu. Không giới hạn lớp.
- Đổi tuyến chỉ thay thẻ thứ hai, giữ nguyên chặng, tránh khu đã thăm và bố cục của thẻ thứ nhất. Việc xem hoặc đổi thẻ không tiêu thụ số ngẫu nhiên của trận đánh hay vật phẩm.

## Lệnh đội hình và kinh tế trận đấu

- **Giữ vị trí** đặt [cờ](../qa/hordefall-orders-hold.png) trước vật cản. **Tập trung bắn** [đánh dấu địch](../qa/hordefall-orders-focus.png) theo hướng ngắm. Khi địch chết hoặc ra ngoài phạm vi, đội tìm lại mục tiêu trong tầm nhìn. **Gọi về** xóa dấu. Trên bàn phím nhấn T, trên điện thoại chạm nút lệnh đội.
- Địch do boss gọi, sinh từ ổ, tách từ tinh anh hoặc tiếp viện định kỳ cho sự kiện vẫn tính vào tổng số hạ. Chúng không cho XP, phế liệu, điểm, vật phẩm rơi hoặc tiến độ thành thạo súng. Mục tiêu săn có thưởng. Nhiệm vụ và hiệu ứng chiến đấu vẫn được xử lý. Xem [quy tắc theo nguồn](../game/threat.gd).
- Vào **Sở chỉ huy → Lịch sử → Nhật ký chiến đấu** để xem [số lần hạ không có thưởng, số đồng đội bị hạ và số lần gọi yểm trợ](../qa/hordefall-reward-history.png). Đơn vị rời trận do hết thời gian không tính là tổn thất.
- Lượt đang chơi từ phiên bản cũ giữ cách chọn bầy và thưởng cũ. Nguồn tiếp viện được lưu từ bản này. Những địch đã tồn tại trong điểm lưu cũ không có thông tin nguồn vẫn cho thưởng như trước. Lịch sử cũ không tự tạo số liệu mới.

## Kiểm tra và giới hạn

Với Godot 4.7.2, các bài kiểm tra dùng hồ sơ QA riêng. Bộ mở rộng chạy 44 lượt trong quá trình phát triển. Sau đó đã chạy riêng bài viện binh và kiểm tra lại các phần liên quan khi sửa lệnh đội và giao diện. Không tính một bài kiểm tra đạt là bằng chứng mọi trận đều cân bằng.

| Kiểm tra | Kết quả |
| --- | --- |
| [Tuyến](../qa/routes.gd) | 100 seed ở mỗi chặng có hai lựa chọn. Đã vào đủ 28 điểm đến sau Black Pine, đối chiếu bầy, thưởng, địa điểm, yểm trợ và trùm. Kiểm tra quy tắc cũ và thông tin ẩn. |
| [Đồng đội](../qa/companions.gd) và [viện binh](../qa/reinforcements.gd) | Kiểm tra cờ trước tường, giữ dấu qua lưu đĩa, chọn lại khi mục tiêu chết, ngân sách triệu hồi, phần thưởng sau khi tải, đòn trùng, tách đôi, đơn vị hết hạn và lịch sử. |
| [Bản đồ](../qa/regions.gd) | Seed 7292 đi qua 30 cấu hình, 357 mặt tiền và 533 điểm. Các bài bố trí, phá hủy và vỡ từng mảng đều đạt. |
| [Vô tận](../qa/endless.gd) | Mô phỏng tăng tốc 7.200 giây, cấp 97, 198 boss, 130 đợt yểm trợ. Có hai boss cùng lúc, tải lại rồi rút thành công. Bộ nhớ tĩnh từ 146 MiB ở phút 15 đến 159 MiB ở phút 120. Script chủ động hạ địch. Sau thay đổi phần thưởng, bài 30 phút cũng đạt. |
| [Tải chiến đấu](../qa/pressure.gd) | 16 lớp, 960 bước mô phỏng. Đỉnh 26 địch và 8 đồng đội. Thời gian CPU p95 là 5,35 ms, cao nhất 35,51 ms trên máy phát triển. Chưa đo tốc độ khung hình trên điện thoại thật. |
| Bản cài | Windows EXE khởi động và thoát bình thường. APK debug cài trên giả lập 1920×864, chọn Drone Operator, bỏ qua phim, [ra lệnh và bắn](../qa/hordefall-orders-android.png). Không thấy lỗi Godot trong nhật ký phiên này. Chưa thử iOS hoặc thiết bị thật. |

### Nhịp trận

[Bot thử nghiệm](../qa/survive.gd) dùng Drone Operator, seed 5247, độ nguy hiểm mặc định, tự ngắm địch gần nhất. Cột thời gian tính theo đồng hồ trong game.

| Cách chơi | Kết quả | Thời gian | HP bị mất cộng dồn |
| --- | --- | ---: | ---: |
| Đứng yên, gọi rút sớm | Gục ở Black Pine | 1:39 | 120 |
| Đứng yên, chờ tự động | Gục ở Black Pine | 4:17 | 120 |
| Chạy vòng khi có bầy, gọi rút sớm | Thắng | 7:51 | 55 |
| Chạy vòng khi có bầy, chờ tự động | Thắng | 23:08 | 0 |

Mục tiêu 20–30 phút mới đạt trong một tình huống. Lượt kéo dài có thể tích lũy sức mạnh đến mức tránh hết sát thương. Bước cân bằng tiếp theo là so cùng seed với các lớp cận chiến, cơ khí và tầm xa, đo thời điểm vượt trội của đội hình và sức ép từ hai bên sườn.

Hai tệp kiểm tra mới đã được đưa vào [qa/check.ps1](../qa/check.ps1). Đặt biến môi trường `QA_ENDURANCE` thành `2h` để chạy biến thể Vô tận kéo dài. Chạy bộ kiểm tra từ thư mục dự án bằng PowerShell với Godot console trong PATH.

```powershell
./qa/check.ps1 -Godot godot -Extended
```
