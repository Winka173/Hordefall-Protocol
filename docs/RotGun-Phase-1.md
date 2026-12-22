# RotGun 1.7.0 · Chơi thử Viễn chinh

[Ảnh giao tranh](../qa/e18-real.png) · [Ảnh chuyển khu](../qa/e18-arrival.png) · [Windows](../build/RotGun.exe) · [APK Android thử nghiệm](../build/RotGun.apk) · [Phạm vi đã duyệt](RotGun-Phase-0.md#9-bản-chơi-thử-đầu-tiên-đề-nghị-duyệt)

## Cách thử

Chọn **Viễn chinh** (Expedition) ở menu chính. Có thể xem hết cảnh rơi trực thăng hoặc bỏ qua. Đồng hồ bắt đầu khi phi công đứng dậy. Để so sánh hai cách chơi, thử gọi sớm ngay trên đường ở lượt đầu. Ở lượt sau, vào gara tìm súng, cứu người và chọn vị trí trước khi đợt tấn công tự bắt đầu.

| Thời điểm | Điều xảy ra ở Black Pine |
| --- | --- |
| Từ khi lấy lại điều khiển | Tìm súng, trang bị, người sống sót và phụ tùng. Ba hòm nhiệm vụ cũ trở thành nguồn đồ tùy chọn. |
| 30 giây | Trạm ở điểm xuất phát nhận lệnh. Xuống xe và bấm E, A trên tay cầm hoặc chạm **Gọi rút quân**. |
| 120 giây | Áp lực tăng. Mũi tên đỏ báo hướng nguy hiểm. Mũi tên vàng chỉ trạm khi ở xa. |
| 150 giây | Còn 30 giây để gọi sớm. |
| 180 giây | Tự chuẩn bị rút ở vị trí hiện tại. Người chơi vẫn di chuyển tự do. |

### Sau khi gọi

Hai cách gọi dùng chung một đồng hồ. Có 15 giây chuẩn bị, sau đó đợt đầu gồm 22 địch đi thành nhóm từ một hướng. Từ giây 45, đợt hai thêm 30 địch, có cả loại hạng nặng. Giới hạn 16 địch sống cùng lúc, tính cả địch lúc khám phá. Địch tự gọi quân và các nguồn sinh địch cũ tạm ngừng trong chế độ này.

Hệ thống thử hai đầu đường trước rồi đến hai hướng bên hông. Điểm sinh phải cách người chơi ít nhất 9 m, không vướng vật cản và có đường tới người chơi. Nếu không còn điểm hợp lệ trên hướng đã báo, game đổi hướng và báo trước 4 giây. Nếu mọi lối đều tắc, game chờ và thử lại.

Từ giây 75, sau khi cả 52 địch đã vào trận và ít nhất 44 con trong đợt bị hạ, **The Butcher** xuất hiện với 980 máu. Các mốc có thể lùi nếu đường bị chặn hoặc trên sân còn quá nhiều địch. Hạ Alpha nhận thêm 25 phế liệu một lần. Địch còn sống vẫn có thể tấn công trên đường về trạm.

Tương tác tại trạm để đến **Last Fill**. Máu, giáp, vũ khí, đạn trong băng, bộ phận, cấp ghép, trang bị, người được cứu và phế liệu đi cùng người chơi. Xe, bẫy, lửa, hố nổ và mảnh vỡ ở lại khu trước. Sau hai giây có thể chọn **Kết thúc bản thử** ở điểm đến.

## Điểm lưu và giới hạn

- Mỗi hồ sơ có mục lưu Viễn chinh riêng trong cùng tệp cấu hình. Vào **Tiếp tục viễn chinh** để tải lại. **Tiếp tục** vẫn dùng lượt cũ. Chết hoặc kết thúc bản thử sẽ xóa lượt Viễn chinh đang chơi.
- Game lưu khi tiếp đất, tạm dừng, nhặt đồ trong hòm, chuyển pha, chuyển khu và định kỳ 15 giây. Khi đóng cưỡng bức, có thể mất các hành động sau lần lưu cuối. Game khôi phục trạng thái chiến đấu, không phát lại chính xác từng hạt khói, âm thanh, tư thế hay chuỗi số ngẫu nhiên của mọi hiệu ứng.
- Các con số trên là thông số thử trong [expedition.gd](../game/expedition.gd) và [horde.gd](../game/horde.gd). Last Fill là nơi kiểm tra chuyển khu. Bản này dùng nhân vật, súng, bản đồ, ánh sáng, phá hủy và Alpha hiện có. Chưa có chuỗi bốn khu, sự kiện động, cây lớp nhân vật, boss mới hoặc Endless cho Viễn chinh.

## Kết quả kiểm tra

| Bài thử | Kết quả |
| --- | --- |
| [Gọi sớm và tự rút](../qa/t18-expedition.log) | Thử bỏ qua phim, nút A mô phỏng, tạm dừng, đứng tại điểm sinh, chặn lối, cảnh báo đổi hướng, tương tác liên tục, chết và chơi lại. Cả hai nhánh đến Last Fill. |
| [Ghi và đọc tệp](../qa/t18-save-summary.log) | Tải lại cả 8 trạng thái, gồm xe, máu Alpha, số địch, đồ nhặt, tháp súng, lựu đạn và nổ dây chuyền. Kiểm tra đổi hồ sơ và mở lại Story. |
| [Hai lượt dùng rifle](../qa/t18-expedition_play.log) | Bot tự ngắm, đứng tại trạm, không tăng máu. Gọi ở giây 30 và 180, hạ Alpha ở giây 115,3 và 264,4. Còn 26 và 27 máu. Hai lượt này chưa đủ để kết luận độ khó hoặc thời lượng chơi của người thật. |
| [Đồ họa thường](../qa/t18-pacing-normal.log) và [thấp](../qa/t18-pacing-low.log) | Windows, RTX 5060 Laptop, 1280 × 720, giới hạn 60 FPS. Mỗi mức đo 360 khung khi AI chạy, có bắn, nổ và ghi đĩa. Đỉnh 16 địch. P95 lần lượt 16,68 và 16,69 ms. Thời gian ghi 4,79 và 4,51 ms. Bài đo tải tăng máu nhân vật để tránh kết thúc sớm. |
| Hồi quy | Story qua 12 khu, Arcade qua 8 phòng. Kiểm tra 50 mặt tiền, 117 điểm, 53.082 ô điều hướng, phá hủy, chuyển động, xe và phục hồi sau cú rơi. Xem các tệp `qa/t18-*.log`. |

Đối chiếu [RotGun-300](../RotGun-300.md), kết quả đo trên bổ sung dữ liệu cho #241 và #244. Vẫn cần tách riêng phép đo từng súng và thử các mốc 20, 40, 80 địch để đánh giá hai mục này. Không thay đổi mức chi tiết hình ảnh hay đánh dấu hoàn tất các mục chưa thử.

## Bản xuất và thiết bị

- **Windows** · Đã mở bản EXE 1.7.0.0 với hồ sơ QA riêng, chạy 45 khung hình và thoát với mã 0. Các trận đầy đủ ở bảng trên chạy từ mã nguồn Godot.
- **Android** · Đã cài APK 1.7.0, mã bản dựng 10 trên giả lập Android 16 ở 2400 × 1080. Đã thử bỏ qua phim, bắn cảm ứng, gọi rút, tạm dừng, về menu và tải lại khi đang chuẩn bị. [Xem tám ảnh chụp](../qa/exp18b-review.png). Trong một đoạn giữ nút bắn 13,6 giây, đồng hồ trong game giảm khoảng 9 giây. Cần đo lại trên điện thoại thật trước khi chốt hiệu năng. Chưa thử trọn trận trên điện thoại.
- **Gói phát hành** · Đã kiểm tra [phiên bản và nội dung gói](../qa/t18-packages.log). [AAB ARM64](../build/RotGun-unsigned.aab) chưa ký. [Dự án Xcode](../build/ios/RotGun.xcodeproj/) có phiên bản 1.7.0, bản dựng 10. Cần macOS và tài khoản Apple để ký và kiểm thử iOS. Chưa tích hợp Steamworks.

Để mở mã nguồn, dùng Godot 4.7.2 và chọn `game/project.godot`. Bản nén nguồn không chứa bộ nhớ đệm, mẫu xuất Gradle, khóa ký hay hồ sơ người chơi. Khi cần tạo AAB từ nguồn, cài mẫu xuất và mẫu Gradle của cùng phiên bản Godot. Chạy tác vụ xuất riêng, tránh quay video cùng lúc.

Xem [đối chiếu các tài liệu mới](RotGun-Integration-03-05.md) để phân biệt bản thử này với các thay đổi dự kiến về địch, bản đồ và tiến trình dài hạn.
