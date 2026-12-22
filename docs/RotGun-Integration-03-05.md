# RotGun · Đối chiếu các tài liệu mới với bản 1.7.0

Đây là ghi chú trước khi thay đổi kiến trúc. Phần đã chạy thử được ghi riêng trong [báo cáo Viễn chinh](RotGun-Phase-1.md). Tên tệp và số ghi ở đầu tài liệu mới khác nhau. Bảng dưới dùng cả hai để tiện trao đổi khi review.

| Tệp | Số trong tài liệu | Nội dung cần giữ |
| --- | --- | --- |
| [master_prompt_03.md](master_prompt_03.md) | 06 | Hành vi, mục tiêu, bầy, Alpha, sự kiện, quy tắc sinh địch và phần thưởng |
| [master_prompt_04.md](master_prompt_04.md) | 08 | Một hành trình Viễn chinh, tiến trình tài khoản, quyết định sau khi thắng và Endless liên tục |
| [master_prompt_05.md](master_prompt_05.md) | 09 | Bản đồ theo seed, công trình, chiến trường, yểm trợ tạm thời và Dawn Field |

Chưa thấy tài liệu mang số nội bộ 03–05 và 07. Các đề xuất dưới đây dựa trên [01](master_prompt_01.md), [02](master_prompt_02.md) và ba tệp trong bảng.

## Những phần có thể dùng lại

| Trong bản chơi hiện tại | Khi mở rộng |
| --- | --- |
| `main.gd` quản lý trận, sát thương, đạn, kỹ năng và lưu. `story.gd` dựng các điểm tương tác, mở mái và tạo người đồng hành. | Chuyển dần quyền quản lý sự kiện sang Viễn chinh. Mỗi sự kiện cần mã cố định, điều kiện thành công, thất bại, bỏ qua và trạng thái đã trả thưởng. |
| `actor.gd`, `feral.gd` và `main.update_enemies()` điều khiển địch. `special_attack()` dùng mã biến thể, khoảng cách và máu. | Bọc hành vi cũ trong định nghĩa có mã ổn định. Tách chọn mục tiêu, điểm yếu, tín hiệu báo đòn, thời gian hồi và pha boss. Dùng chung luật phe cho đồng đội, tháp súng, drone và địch. |
| `horde.gd` chọn một hướng, kiểm tra đường tới người chơi và giới hạn quân. `expedition.gd` giữ đồng hồ, chỉ tiêu, phần thưởng và trạng thái chuyển khu. | Bộ điều phối thế giới quyết định thời điểm, địa điểm và số sự kiện. Bộ điều phối chiến đấu quyết định thành phần địch và chi phí theo độ nguy hiểm. Chỉ một nơi được phép đưa quân vào bản đồ. Giữ kiểm tra khoảng cách, đường đi và cảnh báo khi đổi hướng. |
| `scenery.gd`, `district.gd`, `lots.gd` và `outposts.gd` dựng khu, đường, lô, công trình và nội thất. Hàm `refresh_flow()` dùng lưới bám theo trục đường. | Lưu phiên bản bộ sinh cùng seed gốc. Tách chuỗi ngẫu nhiên cho tuyến, công trình, vật phẩm, sự kiện và bầy. Đặt đường, đường ray và sân bay trước, sau đó kiểm tra lô, hướng cửa, mái chiếu xuống mặt đường và lối đi. Chọn bố cục dự phòng nếu không tìm được lối hợp lệ. |
| `wreckage.gd`, `terrain.gd` và `field.gd` giữ mảng vỡ, hố nổ và các vùng nguy hiểm. | Gán mã ổn định cho công trình và từng phần bị phá. Phục hồi hình học, va chạm và đường đạn trước khi khởi động lại AI. Giữ mảnh vỡ đã nằm yên. Dùng một phép biến đổi cho mái, nội thất, cửa và điểm nhặt. |
| Hòm, vật phẩm rơi, tháp súng, đồng đội được cứu và yểm trợ trong `convoy.gd` đã có hành vi riêng. | Đánh dấu đồ nhìn thấy từ cửa, kiểm tra đường tiếp cận và tầm nhặt. Dùng chung vòng đời yêu cầu, đến nơi, hoạt động, rút lui và kết thúc cho hỗ trợ tạm thời. Tách hỗ trợ của bản đồ khỏi đơn vị do lớp nhân vật tạo. |

## Thứ tự tích hợp đề xuất

1. Thử lại Black Pine với các seed cố định. So sánh tuyến đường, lối vào và vật phẩm trước và sau khi phá một góc nhà. Lượt lưu cũ cần tiếp tục dùng bố cục cũ.
2. Chuẩn hóa định nghĩa địch và mục tiêu. Thêm ngân sách cho địch thường, tinh nhuệ, boss, đạn, quân hỗ trợ và sự kiện. Đo tải khi nhiều nhóm giao tranh. Khu xa chỉ cập nhật kết quả đơn giản, giữ đầy đủ cảnh báo đòn đánh ở gần người chơi.
3. Thử một tiền đồn, một nhiệm vụ cứu người và một điểm tiếp tế. Cho phép bỏ qua. Khi tải lại hoặc gọi rút giữa sự kiện, áp dụng hệ quả đúng một lần. Giữ đường thoát và vật phẩm dùng được nếu mục tiêu bị phá.
4. Khi hệ thống chung đã ổn định, nối lớp nhân vật, nâng cấp và đồng minh của tài liệu 02 vào tuyến nhiều khu. Chuẩn bị mô hình hư hỏng cho nhà và phương tiện, điểm gắn hiệu ứng, hoạt ảnh báo đòn, dấu hiệu phe, biểu tượng nhặt đồ và tín hiệu radio. Giữ bảng màu và góc máy hiện tại.
5. Tại Dawn Field, lưu chiến thắng chuẩn ngay khi hạ boss cuối. Nếu chọn ở lại, tiếp tục trên cùng chiến trường với bộ trang bị, công trình đã phá và mảnh vỡ hiện tại. Lưu riêng thành tích sau chiến thắng, kết quả Endless và phần thưởng tài khoản. Chết sau khi ở lại vẫn giữ chiến thắng trước đó.

Danh mục trong tài liệu 06 đặt mục tiêu 80 loại và biến thể địch, 32 biến thể tinh nhuệ, 40 boss, 20 kiểu bầy, 40 sự kiện và 12 cách rút. Cần kiểm tra hành vi, cách đối phó, điều kiện xuất hiện và phần thưởng trước khi tính một mục là hoàn tất.

## Quyết định cần chốt trước khi chuyển đổi

Tài liệu 08 yêu cầu chỉ có một chế độ chính là Viễn chinh. Bản 1.7.0 giữ Story và Arcade để đối chiếu và bảo toàn lượt đang chơi. Đề xuất cho phép hoàn thành các lượt cũ bằng luật cũ, giữ trường bắn để tập và chỉ cấp tiến trình mới từ Viễn chinh sau thời điểm chuyển đổi. Cần chốt cách chuyển hồ sơ, xử lý phần thưởng cũ và phiên bản bộ sinh trước khi thay đổi menu hoặc cấu trúc lưu chính thức.

Trước khi chuyển đổi, thử lại cùng seed trên nhiều máy, tải hồ sơ cũ, tải giữa sự kiện, chặn mọi đường xâm nhập, lái xe qua điểm rút, phá hủy liên tiếp và ở lại Dawn Field đủ lâu để đo bộ nhớ. Đo riêng thời gian khung hình, số địch, đường đi, đạn, mảnh vỡ và độ trễ ghi đĩa trên điện thoại thật. Bài thử Windows 16 địch chưa bao phủ các điều kiện này.
