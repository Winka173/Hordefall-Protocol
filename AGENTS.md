# Hordefall Protocol (tên cũ: RotGun) — quy tắc của dự án

Áp dụng cho mọi thay đổi về model, màn chơi, hoạt ảnh và giao diện trong dự án này. Ưu tiên yêu cầu mới nhất của chủ dự án.

## Gameplay

- Trụ cột là kết hợp súng: súng × hệ × dạng. Theo [docs/master_prompt_06.md](docs/master_prompt_06.md) và [docs/Plan-gameplay.md](docs/Plan-gameplay.md); hai file này thắng các prompt 01–05 khi mâu thuẫn.
- Gameplay và giao diện phải đơn giản. Không level, không vòng tròn mục tiêu, không giới hạn đạn.
- Phần chưa chốt thì tự sáng tạo trong phạm vi mục 3 của prompt đó.

## Mỹ thuật

- Sáu PNG trong `references/` là chuẩn hình ảnh. Đối chiếu đường và xe với ảnh 01–03, trạm xăng với ảnh 04, cảnh đêm với ảnh 05–06. Giữ bản gốc để so sánh. Bỏ qua lớp chữ quảng cáo, nút và phụ đề của mạng xã hội.
- Giữ chất sinh tồn hậu tận thế, góc máy chéo từ trên xuống, bóng đổ rõ, low-poly nhiều chi tiết, tỉ lệ cơ thể tự nhiên và vật liệu có dấu sử dụng. Ban ngày dùng cỏ ô liu pha vàng khô, đường nhựa xám tím, đất nâu, xe đỏ gạch bạc màu. Ban đêm dùng xanh chàm, vùng sáng đèn pin có hướng và vùng độc xanh vàng. Dành màu nổi cho tín hiệu chiến đấu.
- Model phải có độ chi tiết cao hơn đáng kể so với bản demo. Làm rõ hình khối, cấu tạo, mối nối, chất liệu và hao mòn ở cả cự ly chơi lẫn cảnh cận. Thể hiện được mái, hiên, cửa, biển, nội thất theo công năng, các chi tiết máy, trang phục và bộ phận gắn súng. Tránh các khối hộp trơn, nhà đồng dạng sạch như đồ chơi, chất liệu quá bóng và hình trang trí lặp đều.
- Mỗi khu cần có đặc trưng nhận diện, vật dụng và dấu vết kể chuyện phù hợp địa điểm. Ưu tiên khả năng đọc đường đi và địch trên màn hình điện thoại. Dùng chung mesh và vật liệu khi có thể.

## Bố trí thế giới

- Đặt nhà theo trục đường và khoảng lùi của lô đất. Kiểm tra toàn bộ móng, hiên, mái và vùng va chạm ở cả hai bên đường. Giữ nhà ngoài lòng đường, vạch phân làn, đường ray và bãi đáp. Chỉ đặt vật cản có chủ đích trong làn xe.
- Tách nền sân, lề và đường khỏi đất xây nhà. Kiểm tra cả hình chiếu của mái từ góc máy chơi, bề rộng mặt đường trong shader và ảnh toàn cảnh của Story, Arcade và Firing Range. Để khoảng đất trống nhìn thấy rõ giữa nhà và mép đường.
- Quay mặt tiền và cửa chính về đường, sân hoặc lối tiếp cận hợp lý. Biển hiệu, bậc thềm, lối vào, vật phẩm, tường va chạm, AI và cơ chế ẩn mái phải dùng chung phép biến đổi từ hệ toạ độ của nhà.
- Để lối từ đường tới cửa đủ rộng cho nhân vật và đồng đội. Tránh chồng lấn với xe, cây, hàng rào, cánh quạt hoặc điểm xuất hiện. Giữ mọi điểm tương tác trong vùng có thể tới được.

## Kiểm tra

- Khi đổi bản đồ, kiểm tra từng khu và nhánh đường, cả hướng cửa, khoảng lùi, va chạm và đường đi thực tế từ điểm xuất phát tới đồ vật và lối thoát. Xem ảnh chụp trong game ở ngoài đường, trong nhà, ban đêm và ở khung hình điện thoại.
- Khi đổi hoạt ảnh, xem các thời điểm chuyển cảnh, va chạm, điều khiển trở lại và bỏ qua phim. Giữ chuyển động súng nhẹ, tâm ngắm ổn định, hiệu ứng máu và nổ dễ nhận biết.
- Đối chiếu tiến độ với `RotGun-300.md`. Ghi rõ những hạng mục đã chạy thử và những hạng mục còn thiếu. Dùng thư mục lưu riêng cho QA để bảo toàn lượt chơi của người dùng.

## Phá hủy và hiệu ứng

- Dùng phối hợp **A + C** như [video đã tích hợp](build/Fire-AC.mp4). A tạo khối lửa và khói cuộn khi phát nổ. Cho ngọn lửa mảnh tạt theo gió của C nổi lên khi khối lửa còn đang tàn. Dùng C cho xác máy bay, nhiên liệu cháy lan và súng phun lửa. Giữ sóng xung kích, bụi, mảnh vỡ và khả năng nhìn thấy nhân vật ở cả hai mức đồ họa.

- Khi trực thăng chạm đất, làm nổ nhiều đợt. Cánh quạt gãy, đuôi, tua-bin, nắp động cơ và càng đáp văng hẳn ra, xoay và nảy khi rơi. Để lộ khung khoang lái cháy trơ. Giữ xác máy bay hư hỏng sau chuyển cảnh, kể cả khi bỏ qua phim hoặc tải lại.
- Bắn trúng đâu, phá đúng mảng kết cấu ở đó. Một góc nhà vỡ phải mất cả phần mái, hai mặt tường nối nhau, cửa sổ, sàn, nội thất và va chạm tương ứng. Với xe, phá theo đầu, thân hoặc đuôi, làm văng vỏ và bánh tại chỗ trúng để lộ khung gãy. Giữ phần còn lại nguyên vẹn.
- Tạo mép gãy ngẫu nhiên, nham nhở, có vết cháy, ván gãy và tôn rách. Tránh đường cắt thẳng và góc vuông. Mảnh bay phải khớp đường gãy. Giữ nguyên đường gãy khi tải lại. Cập nhật đường bắn và đường đi của AI qua đúng khoảng hở. Vật phẩm, đồng đội và lối thoát vẫn dùng được.
- Súng mạnh và chất nổ có thể làm zombie văng thành nhiều phần khi hạ gục. Tuân theo tùy chọn máu. Mảnh vỡ có quán tính, xoay, rơi và nảy. Giữ mảnh vỡ trên mặt đất đến khi rời khu hoặc đặt lại sân tập. Không làm nhỏ dần, xóa theo thời gian hoặc xóa mảnh cũ khi có vụ nổ mới. Chỉ giới hạn số mảnh đang mô phỏng, gộp mảnh đã nằm yên để vẽ và khôi phục chúng từ điểm lưu Story.
- Chạy `qa/destruction.gd`, `qa/sections.gd` và `qa/layout.gd`. Kiểm tra ảnh trước khi bắn, lúc nổ và sau khi khói tan. Thử bắn liên tiếp, nổ dây chuyền, bỏ qua phim, tải lại, tắt máu và dùng cấu hình thấp.

## Sáu mục sau bản 1.3.1 • Hoàn thành trong bản chơi thử 1.4.0

Xem [kết quả kiểm tra và giới hạn](Polish-1.4.md), [mô tả gameplay](RotGun-Gameplay-1.4.md) và [video](build/RotGun-1.4.0.mp4). Giữ các thay đổi sau khi chỉnh sửa tiếp.

- [x] **Hố nổ** — Làm địa hình lún xuống tại tâm vụ nổ, tạo hố có chiều sâu nhìn thấy được sau khi bụi tan.
- [x] **Lửa sau vụ nổ** — Giữ lửa cháy tiếp tại phần bị phá hủy, đặc biệt là mảng nhà vừa nổ. Giữ cách phối A + C đã chọn.
- [x] **Khói nổ** — Cho cột khói bốc cao hơn, lan rộng hơn và có màu đen đậm hơn.
- [x] **Hiệu ứng súng và đạn** — Nâng chất lượng chớp đầu nòng, đường đạn và phản ứng tại điểm trúng lên ngang mức hiệu ứng nổ. Giữ độ giật nhẹ.
- [x] **Thoát khỏi trực thăng** — Bổ sung hoạt ảnh nhân vật bò ra khỏi xác trực thăng, chống tay và đứng dậy trước khi người chơi lấy lại quyền điều khiển.
- [x] **Rà soát thêm** — Đã sửa góc máy che nhân vật, độ rung tồn dư lúc chuyển cảnh, độ cao vành hố, tia ngắm và nhịp bắn. Tiếp tục theo dõi các giới hạn ghi trong Polish-1.4.md.

