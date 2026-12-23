# Hordefall Protocol 1.12.3

## Chỉnh điều khiển trên điện thoại

Mở **Cài đặt → Tùy chọn khác → Bố trí cần**. Kéo từng vòng tròn đến vị trí vừa tầm ngón cái. Dùng **Cỡ cần** để chuyển giữa 80%, 100% và 120%. **Độ rõ** có bốn mức từ 40% đến 100%. Chọn **Xong** để lưu hoặc **Đặt lại bố cục** để khôi phục vị trí, cỡ, độ rõ, kiểu cần và tay thuận ban đầu.

Khi bật **Tay trái**, dùng cần trái để ngắm bắn và cần phải để chạy. Súng, ô nạp đạn và bộ phận ném chuyển sang trái. Máu, lựu đạn, lướt và kỹ năng chuyển sang phải. Chữ và hình súng vẫn đọc theo chiều cũ. Bản đồ, nút tạm dừng và nhóm lệnh phía trên giữ nguyên vị trí. Game giới hạn tâm cần theo không gian còn trống, nên vị trí trong trường bắn có thể khác Viễn chinh. Ở chế độ cần nổi, vị trí tùy chỉnh là chỗ hiển thị khi chưa chạm. Muốn giữ nguyên tâm trong lúc kéo, bật **Cần cố định**.

![Chỉnh cần và sử dụng bố cục thuận tay trái](../qa/hordefall-1123-layout.png)

## Ngắm và lướt

- Kéo cần ngắm vượt **Vùng chết** để bắt đầu bắn. Trong vùng chết, súng giữ hướng trước đó và không bắt đầu phát mới. Loạt đạn đã khai hỏa có thể bắn nốt.
- **Trợ ngắm** có ba mức. **Tắt** giữ hướng người chơi kéo. **Nhẹ** bắt mục tiêu trong 8° mỗi bên, **Mạnh** trong 17°. Mục tiêu đã bắt được giữ đến 11,2° hoặc 23,8° tương ứng. Game bỏ mục tiêu đã chết, bị che hoặc cách xa hơn 15 đơn vị. Hồ sơ cũ chuyển từ bật sang nhẹ và từ tắt sang tắt.
- Khi bật bảo vệ thùng, đạn bắn thẳng chỉ trúng thùng cách nhân vật dưới 3,6 đơn vị nếu hướng kéo thực sự đi qua thùng. Sát thương diện rộng và nổ dây chuyền vẫn có thể kích nổ thùng.
- **Lướt** ưu tiên hướng đang kéo bằng cần di chuyển. Nếu vừa nhả tay, nhân vật tiếp tục lướt theo hướng chạy gần nhất. Nếu chưa di chuyển, nhân vật dùng hướng ngắm. Nút hiện thời gian hồi sau mỗi lần dùng.

## Kéo để ném

Chạm nhanh một ô bộ phận để chọn. Kéo trực tiếp từ ô đó để xem vùng nổ và thả tay khi vòng chuyển xanh. Kéo ngược về tâm cho hiện **Hủy** rồi nhả tay để giữ món. Nút **Ném** vẫn cho phép chạm nhanh để ném món đã chọn theo hướng ngắm. Cả hai cách đều dùng được khi hai ngón khác đang giữ hai cần.

![Thử hướng ném và hủy thao tác](../qa/hordefall-1123-throw.png)

## Kiểm tra

Các mục 211–220 trong [danh sách tính năng](../RotGun-300.md) đã có trong game. Hai mục 213 và 217 được kiểm tra từ bản 1.12.1.

- **Thao tác chạm.** Bài `qa/mobile.gd` thử chạm và kéo, ném bằng ngón thứ ba, đổi súng, hủy ném, chỉnh bố cục và tạm dừng. Các vị trí được kiểm tra lại sau khi đổi tay. `qa/phone.gd` kiểm tra vùng chết, góc bắt và nhả mục tiêu, tường chắn, bảo vệ thùng, lướt, mất tiêu điểm và đọc hồ sơ cũ.
- **Độ phân giải.** Đã kiểm tra điều khiển trên Godot ở 1280 × 720, 1440 × 1080, 1920 × 1080 và 2400 × 1080. Hồ sơ kiểm tra nằm trong thư mục riêng. Ảnh vòng ném ở trên lấy từ bài thử Godot.
- **Hồi quy.** Đã chạy 17 bài gồm `mobile`, `phone`, `startup`, `encounters`, `drill`, `layout`, `destruction`, `sections`, `preferences`, `operation`, `persistence`, `departure`, `builds`, `front`, `alphas`, `rooms` và `pressure`. Đã xem ảnh nhà trước và sau khi bị phá, hiệu ứng nổ và cảnh đêm. Sau khi bổ sung giới hạn nhận chạm cho cần cố định, đã chạy lại ba bài đầu trên cả bốn độ phân giải.

### Android

Chạy `./qa/android-smoke.ps1 -Layout -Avd HordefallApi36` trên giả lập Android 16 x86_64 ở 2400 × 1080. Bài thử dùng vùng hiển thị của máy ảo này, gồm khoảng 136 px dành cho hệ thống ở mép trái. Nếu dùng ảnh máy ảo khác, cần đối chiếu vị trí nút với ảnh chụp trước khi kết luận.

Lần đầu, chạm lệch sang trái nút Ghép đã bắn một quả rocket. Game giờ bỏ qua lần chạm bắt đầu ngoài vùng an toàn. Với cần cố định, người chơi cần bắt đầu gần cần. Sau khi kéo, ngón tay có thể đi xa hơn vòng ngoài. Các nút riêng vẫn nhận thao tác chạm hoặc vuốt theo chức năng.

Lần chạy lại ở đúng điểm (133, 292) vẫn còn 2/2 rocket và bộ đếm phát bắn bằng 0. Khi chạm vào nút Ghép rồi kéo ô Dây thần kinh, vòng nổ bao quanh nhóm địch. Thả tay hạ bốn zombie mà số rocket vẫn là 2/2. Sau khi chủ động kéo cần ngắm, số rocket còn 1/2. Nhấn Home rồi mở lại game đưa người chơi về màn hình tạm dừng. Đã đọc lại tệp lưu của giả lập để xác nhận tay trái, cần cố định, cỡ 120%, độ rõ 40%, trợ ngắm mạnh và vị trí cần tùy chỉnh.

### Giới hạn

Các lần chạm đồng thời, thông báo mất tiêu điểm và thao tác kéo ngược để hủy được mô phỏng trong Godot. Chưa thử cuộc gọi đến, khóa màn hình, chơi ba ngón hoặc đo nhiệt độ trên điện thoại thật. Chế độ thử trang bị dùng hồ sơ tạm thời. Để lưu bố cục cho lần sau, hãy chỉnh từ menu chính.

APK 1.12.3 mã 18 dùng khóa thử cho ARM64 và x86_64. AAB ARM64 chưa ký phát hành. Bản Windows đã khởi chạy. Dự án Xcode xuất trên Windows có cảnh báo về thuộc tính `boot_splash/fullsize`. Chưa tạo IPA hoặc thử trên iPhone.
