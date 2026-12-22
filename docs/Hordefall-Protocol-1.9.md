# Hordefall Protocol 1.9.0 • Báo cáo chơi thử

Bản này mở rộng [vòng chơi của 1.8.0](Hordefall-Protocol-1.8.md) ở ba thời điểm. Người chơi có thể chọn dụng cụ trước chuyến đi, phá bộ phận của Alpha trong trận và xem cách từng nguồn sát thương đóng góp vào kết quả. Khi ở lại Dawn Field, các đơn vị quân đội lần lượt tới hỗ trợ rồi rút đi.

![Bốn trận Alpha, bảng nghiên cứu và sát thương trong lịch sử](../qa/hordefall-19.png)

Ảnh chụp từ bài thử có điều khiển. Bảng sát thương trong ảnh gộp nhiều trận boss liên tiếp để kiểm tra cách hiển thị. Các số trong ảnh không đại diện cho một lượt chơi bình thường.

## Cách đọc trận Alpha

Thanh máu ở mép trên được chia thành ba pha. Vạch xanh là giáp. Hai vạch vàng biểu thị hai bộ phận có thể bị phá. Tên đòn hiện khi Alpha chuẩn bị tấn công. Hai đường dưới đất báo hướng lao. Vòng ngoài đánh dấu phạm vi, vòng trong nở dần đến lúc đòn đánh xảy ra. Sau đòn, nhãn **Sơ hở** đánh dấu khoảng phản công, sát thương tăng 25%.

- **The Warden** đỡ đạn từ trước. Bắn sườn hoặc sau lưng để tránh khiên. Sát thương mạnh và độc giúp phá khiên. Khi đạn phá vỡ khiên, Warden tiến nhanh hơn.
- **The Behemoth** có thể lao qua một vị trí rồi phá kết cấu quanh điểm va chạm. **Crusher King** ưu tiên mảng công trình còn nguyên gần hai bên giao tranh. Cả hai dùng lại hệ thống phá từng mảng của bản cũ.
- **Hive Mother** tạo ổ có thể bắn vỡ. Phá ổ sớm để chặn các đợt con non. **Devourer** chỉ có thể ăn tối đa hai địch thường ngoài chỉ tiêu của bầy. Việc nó tự ăn đồng loại không đem lại điểm hạ địch.
- **Storm Tyrant** làm gián đoạn thiết bị trong thời gian ngắn. Ở pha sau, dòng điện có thể lan sang chỗ ướt. **Fuel King** bén lửa ở vệt dầu. Bắn vỡ bình làm cháy ngay tại vị trí boss.
- **Apex Predator** đổi giữa nhảy vồ, quét và lao. **Patient Zero** có ba nhóm đòn riêng, chuyển từ va chạm vật lý sang ký sinh, rồi phối hợp các đòn ở pha cuối. Hai Alpha trong Endless dùng chung khoảng nghỉ giữa các lần báo đòn.

Đánh sườn, đòn chí mạng, hỏa lực mạnh và bắn trong lúc boss sơ hở có thể làm hỏng bộ phận. Hướng viên đạn so với hướng thân quyết định bên trúng. Cách tính này phù hợp với điều khiển hai cần. Game chưa dò chính xác từng điểm chạm trên lưới 3D. Một số kỹ năng gọi quân bị ngắt khi bộ phận vỡ. Chấn thương, thời gian chuẩn bị đòn và vị trí đích được lưu.

Danh mục có [vòng đòn của từng Alpha](Hordefall-Catalog.md#boss). Khi mục tiêu xa hoặc bị che, boss có thể đổi sang lao hoặc phá vật cản. Bộ điều khiển cũ vẫn dùng cho các trận ngoài Viễn chinh. Trong Viễn chinh, mỗi Alpha chỉ chạy một bộ điều khiển đòn. Vẫn dùng chung khung xương, mười mẫu cơ sở và nhiều chuyển động. Phần mới gồm khiên, bộ phận hai bên, phụ kiện theo nhóm, màu vật liệu, tư thế lấy đà, nhảy và hồi sức.

## Nghiên cứu và hồ sơ

Vào **Tổng hành dinh → Nghiên cứu**, bấm tên bậc để chuyển giữa ba bậc. Mỗi nhánh yêu cầu mở bậc liền trước. Bậc I và II tốn 3 mẫu mỗi mục. Bậc III tốn 5. Chỉ tính các phát hiện khác nhau trong sổ tay. Ví dụ, gặp hai Alpha khác loại sẽ mở điều kiện nghiên cứu Rail Lance. Một số mục cần hoàn thành sự kiện, tiến hóa trang bị hoặc thử trạm rút phụ.

Sáu lựa chọn cũ giữ nguyên mã. Mười hai lựa chọn mới gắn với bản vẽ. Phát hiện được lưu theo hồ sơ qua các lần ghi điểm lưu và khi kết thúc trận, kể cả khi người chơi tử trận. Mở một lựa chọn cho phép mang món đó vào trận ở trạng thái ban đầu. Mỗi lớp có 30 bậc thành thạo, mỗi 20 điểm tăng một bậc, bắt đầu ở bậc 1. Mốc 40 mở súng thay thế, 80 mở dụng cụ riêng, 180 mở rào chắn. Bậc 30 hiện danh hiệu. Các bậc còn lại chưa có phần thưởng riêng.

Vào lịch sử, chọn **Sát thương** để xem tổng sát thương thực trừ vào máu địch, số lần phá bộ phận, số lần hạ địch và số chí mạng. Phần sát thương vượt quá máu còn lại không được cộng. Nếu có trên sáu nguồn, bảng giữ năm nguồn lớn nhất và gộp phần còn lại. Một số vụ nổ phụ và hiệu ứng kéo dài được tính chung theo loại. Các lượt cũ thiếu thống kê vẫn mở được. Khi chơi lại một mã lượt, game khôi phục súng và dụng cụ đầu trận nếu vẫn đủ điều kiện mang theo.

## Rút quân

![Mười cảnh chuyển khu](../qa/hordefall-19-evac.png)

Sau khi hạ Alpha và tới trạm, chọn tuyến để xem cảnh chuyển khu. Loại cảnh phụ thuộc khu hiện tại và kết quả trạm phụ. Có trực thăng, xe tải, thiết giáp, đường bộ, tàu hỏa, tàu tuần tra, hầm ngầm, đoàn xe, xe cứu thương và cầu. Bấm **Bỏ qua**, Space, Enter hoặc A trên tay cầm để đi tiếp ngay. Cảnh dài 5,3 giây. Đóng ứng dụng giữa cảnh chuyển tuyến sẽ quay về điểm lưu trước khi đi.

Các cảnh dùng một bối cảnh 3D riêng, tái sử dụng ánh sáng của khu, khung nhân vật, trực thăng cứu hộ và xe cũ. Đây là đoạn chuyển cảnh sau giao tranh. Xe trong phim không tham gia va chạm ở khu vừa rời. Chọn ở lại Dawn Field giữ nguyên chiến trường hiện hành.

## Quân tiếp viện

![Xe tiếp viện và yểm trợ trên không](../qa/hordefall-19-support.png)

Trong Endless, đợt tự động đầu tiên có thể tới sau 22 giây. Khoảng cách giữa các đợt tiếp theo giảm dần từ khoảng 71 xuống 54 giây. Trong lúc một phương tiện đang hoạt động, cần chờ nó rời đi rồi bấm gọi nếu muốn dùng lượt yểm trợ của mình. Điều kiện **No Reinforcement** chặn cả đợt tự động lẫn lệnh gọi của người chơi.

- Sáu cấu hình mặt đất gồm xe tải chở quân, thiết giáp, xe tăng, xe cứu thương, pháo tự hành và xe chiến đấu không người lái. Trò chơi dò đường từ hai đầu trục chính. Nếu không tìm được đoạn đường trống gần người chơi, có thể thay xe bằng trực thăng chở quân.
- Chín cấu hình trên không gồm ba loại trực thăng, drone trinh sát, drone chiến đấu, UAV hạng nặng, máy bay chở hàng, máy bay đánh phá và máy bay yểm trợ hỏa lực. Máy bay ném bom và trực thăng tấn công dùng lại hệ thống bay có sẵn.
- Mười tám vai trò bộ binh dùng chung AI đội hình. Có lính bắn tỉa ưu tiên địch tinh nhuệ, quân y, lính mang khiên, lính điều khiển drone và lính đặt tháp súng. Quân tạm thời dùng chung giới hạn quân số với đồng đội. Nếu hết chỗ, quân mới có thể không vào được. Lúc hết hạn, game giữ lại đơn vị lâu dài của lớp nhân vật.

Xe yểm trợ chạy theo đoạn đường đã dò lúc điều động và rút theo đường cũ. Chúng chưa tự tìm lại đường nếu người chơi đỗ xe chắn ngang sau đó. Các xe này chưa có hệ thống phá từng mảng như xe thường. Một số cấu hình dùng chung mẫu xe và máy bay.

## Đối chiếu năm tài liệu

| Tài liệu | Phần đã bổ sung | Cần tiếp tục |
| --- | --- | --- |
| 01 | Chuyển khu, cảnh rút sau chiến thắng, nối quân tiếp viện với Endless | Đo thời lượng trên người chơi thật, cân bằng giữa rút sớm và khám phá |
| 02 | Trang bị đầu trận theo lớp, thêm vai trò bộ binh và giới hạn thời hạn | Thử sức mạnh từng nhánh và từng tổ hợp đồ triệu hồi trên thiết bị đích |
| 03 | Vòng đòn, pha, bộ phận, giáp định hướng, ổ địch, cảnh báo và khoảng phản công | Tinh chỉnh độ khó, hình dáng và kỹ năng riêng của 80 hồ sơ địch, 32 biến thể tinh nhuệ và từng boss |
| 04 | Nghiên cứu, điều kiện mở bản vẽ, thành thạo, ghi sát thương theo nguồn, chơi lại bộ đồ | Bổ sung mốc thưởng, bí mật, mỹ phẩm và kỷ lục từng lớp |
| 05 | Cảnh chuyển khu, các nhóm yểm trợ, lưu khi phương tiện đang đến | Mở rộng đường nhánh, nội thất và vật liệu. Nhiều khu dùng chung bố cục giữa bản đồ. 80 sự kiện hiện vẫn dùng 7 nhóm hành vi |

Các mục 102, 104, 177, 180, 208 và 209 trong [300 đề xuất](../RotGun-300.md) có liên quan. Chi tiết như ống xăng có thể bắn đứt, ổ trên ba mái nhà và kết thúc thay đổi theo số người sống sót vẫn còn thiếu. Phiên bản này giữ lựa chọn ở lại cùng chiến trường theo tài liệu 04 và 05.

## Kiểm tra trên máy phát triển

Chạy Godot 4.7.2 trên Windows bằng `./qa/check.ps1 -Godot "Godot_v4.7.2-stable_win64_console.exe" -Extended`. Mọi bài thử ghi dữ liệu trong hồ sơ riêng ở `qa/`.

| Bài thử | Kết quả và phạm vi |
| --- | --- |
| `alphas.gd` | 40 boss, 3 pha, 320 lần bắt đầu và kết thúc đòn, 44 tên hành động. So sánh đạn xuyên từ sườn và đạn vào khiên. Tải lại tệp khi đang lấy đà, sau khi vỡ khiên và một bộ phận. Kiểm tra hủy cảnh báo khi boss chết. |
| `alpha_art.gd` | Chụp cận cảnh 6 boss tại cùng một đoạn đường để đối chiếu kích thước, phụ kiện, hướng và vòng báo đòn. |
| `departure.gd` | 10 cảnh rút, xen kẽ chạy đến hết và bỏ qua. So sánh khu đích, máu, số hạ địch, camera và xử lý kết thúc. |
| `military.gd` | 18 vai trò và 15 phương tiện. Đọc lại từ đĩa khi xe đang tới và khi vừa đổ quân. Kiểm tra giới hạn cùng lúc, lệnh cấm viện binh và drone của lớp sau khi quân đội rút. |
| `lab.gd` | 18 mục, 16 lớp. Chặn mua khi thiếu điều kiện và trừ tiền hai lần. Tải lại súng cối, dụng cụ, ổ địch và đạn chưa nổ. Kiểm tra nguồn sát thương sau khi đạn chạm đất. |
| `endless.gd` | 1.800 giây mô phỏng. Tải lại ở giây 900, 30 lượt điều quân, 44 boss, cấp 25, có hai boss cùng lúc. Số node quan sát sau giai đoạn đầu từ 417 đến 635. Thử nghiệm chủ động hạ địch và cập nhật bộ điều phối, đạn, chuyến bay và hiệu ứng. Không dùng số node để suy ra mức RAM hoặc FPS. |
| `contracts.gd` và `roster.gd` | 80 đường hoàn thành sự kiện, 11 hợp đồng ở trạm phụ. Khởi tạo 16 cây kỹ năng, 44 đơn vị gốc, 12 lệnh hỗ trợ, 80 hồ sơ địch và 40 boss. Bài thử cấp thêm điểm kỹ năng để duyệt toàn bộ nút. |
| `layout.gd` và `regions.gd` | Kiểm tra 50 mặt tiền, 117 điểm của bản đồ cũ. Với mỗi mã 53808 và 7292, kiểm tra 357 mặt tiền và 507 điểm trên 30 cấu hình Viễn chinh. |
| `destruction.gd` và `sections.gd` | Bắn từng mảng nhà và hai bên đầu, thân, đuôi xe, kiểm tra mở đường, mất nửa kết cấu, nổ dây chuyền, tắt máu và cấu hình thấp. Còn 199 mảnh sau 36 giây. |
| `operation.gd`, `persistence.gd`, `protocols.gd` | Qua bốn khu, tải lại giữa trận và khi chọn tuyến, giữ chiến thắng sau khi chết trong Endless, thử 22 cấu hình điều kiện và chơi lại. |
| `expedition.gd` và `expedition_save.gd` | Kiểm tra Viễn chinh một khu cũ và lưu qua tám giai đoạn. |
| `consequences.gd` | Mô phỏng bỏ qua, thất bại và hoàn thành một phần cho 80 sự kiện. Đặt tiến độ ngay trước hạn nhiệm vụ và kiểm tra dọn đạo cụ, tăng nguy cơ, trả thưởng một lần. Xóa bộ nhớ đệm mô hình rồi tải lại đủ các mảnh trong hai lần phá Warden, lần lượt 35 và 37 mảnh. |

Với mã lượt **5247**, bot Drone Operator thắng sau 455,4 giây khi gọi rút sớm, hạ 254 địch và gặp tối đa 10 địch cùng lúc. Khi đợi rút tự động, bot thắng sau 1.391,8 giây, hạ 594 địch và gặp tối đa 16 địch cùng lúc. Bot đứng gần trạm và bỏ qua phim. Lượt đợi rút đạt mục tiêu 20–30 phút. Các bài thử dùng bước 1/30 giây và chưa cho biết người chơi thực tế thường mất bao lâu.

## Tương thích và đóng gói

Tên gói di động vẫn là `com.rotgun.survival`. Giữ bản sao hồ sơ trước khi cài thử trên máy có dữ liệu thật. Phiên bản này bổ sung trạng thái đòn, điểm yếu, đợt tiếp viện và nguồn sát thương vào điểm lưu. Với hồ sơ cũ thiếu các trường này, game sử dụng giá trị mặc định. Chưa thử mọi tệp cũ qua các đời phiên bản.

Bài `qa/migration.gd` đã chạy trên hai bản cùng dùng thư mục tách biệt `qa/profile-migration-19`. Bản 1.8.0 ở commit `0cba76d` ghi tệp trong lúc gặp Warden. Bản mới đọc lại đúng 523 máu và 132 giáp, ba nghiên cứu, 90 điểm thành thạo Drone Operator và một viên đạn đang bay. Sau khi đạn nổ, game ghi nguồn sát thương và vẫn đọc lại được lần hai.

- **Windows x64** đã mở tệp EXE ngoài trình biên tập, chạy 45 khung hình rồi thoát với mã 0.
- **Android** đã kiểm tra mã phiên bản 12, tên 1.9.0 và các tệp script mới trong AAB arm64. APK thử nghiệm có thêm kiến trúc x86_64. AAB chưa ký.
- **iOS** có dự án Xcode 1.9.0, bản dựng 12. Godot vẫn cảnh báo không tìm được thuộc tính `application/boot_splash/fullsize`. Cần Apple Team ID và macOS để biên dịch, ký và thử IPA. Chưa kiểm tra trên iPhone.
- **Steam** chưa tích hợp Steamworks. Chưa phát hành lên cửa hàng nào.

Trên giả lập Android API 36 ở 2400 × 1080, APK đã cài được và chạy thử bằng thao tác chạm. Đã chọn Blood Moon, bỏ qua phim, mở bản đồ, xem cây kỹ năng, bắn, tạm dừng, buộc ứng dụng dừng rồi vào lại Viễn chinh. Băng súng vẫn còn 19/38 viên và góc nhà Dispatch vẫn hư hại. Địch tiếp tục đánh khi nhân vật đứng yên sau khi mở lại. Godot báo biên dịch lại một bộ đổ bóng đã lưu. Chưa đo tốc độ khung hình, nhiệt độ và mức dùng bộ nhớ trên điện thoại thật.

![Thử cảm ứng và khôi phục trận trên Android](../qa/hordefall-19-android.png)

Sáu ảnh PNG gốc vẫn nằm ở `references/` trên máy phát triển. Chỉ ảnh chụp trong bản chơi thử được đưa vào Git. Quá trình xuất AAB không quay video.
