# Hordefall Protocol 1.12.0

Bản thử Viễn chinh trên Godot 4.7.2. [Ảnh trong game](../qa/hordefall-112.png) · [Ảnh Android](../qa/hordefall-112-android.png) · [Danh mục theo mã nội dung](Hordefall-Catalog.md) · [Bản trước](Hordefall-Protocol-1.11.md)

## Cách thử các thay đổi

1. Mở **Viễn chinh → Vật phẩm**, chọn **Băng giá**. Nếu đã mở khóa vũ khí trong Nghiên cứu, chạm **Bản vẽ** để đổi mẫu súng ưu tiên. Quay lại, kiểm tra tên nhóm và xuất phát.
2. Vào cửa hàng để lấy khẩu phần, trạm y tế để tìm thuốc, xưởng để nâng cấp trang bị. Một số phòng cách ly có thể gọi thêm địch khi mở thùng. Trạm vô tuyến giúp gọi quân và cũng phát tiếng động.
3. Tại công trình điện, lắp cả hai cầu chì. Đứng cạnh tủ 8 giây. Rời vòng hoặc lên xe sẽ tạm dừng đồng hồ. Khi có điện, dùng **E** hoặc nút tương tác để chuyển từ đèn sang hàng rào, rồi sang điểm rút phía ngoài và trở lại đèn.
4. Mở vòi phun nước hoặc phá bồn. Dùng Cryo Gun để làm chậm địch trên nước, dùng lửa để làm tan băng hoặc dùng súng điện để đánh lan. Tránh xa hóa chất tràn khi có lửa.
5. Mở **Lịch sử → Nhật ký trận** sau khi kết thúc. So sánh thời gian từng khu, thời gian chống bầy, trận Alpha và kết quả sự kiện. Chọn **Chơi lại cùng mã** để khôi phục lựa chọn ưu tiên của lượt đó.

## Đối chiếu năm tài liệu

| Phạm vi | Hệ thống dùng lại và thay đổi | Phần cần đánh giá thêm |
| --- | --- | --- |
| [01 · Viễn chinh](master_prompt_01.md) | Giữ hành trình bốn khu, tự chọn thời điểm gọi rút, di chuyển giữa khu và trận cuối. Phần thưởng ở nhà phụ tạo thêm lý do để đi xa trạm. Điểm thu phế liệu cũ vẫn cho 12 đơn vị một lần. | Đo nhịp khám phá của người chơi thật và thời lượng mục tiêu 20–30 phút. |
| [02 · Nhân vật](master_prompt_02.md) | Dùng lại 16 lớp, cây kỹ năng, đội hỗ trợ, trang bị và giới hạn điểm. Trạm quân sự gọi bộ binh, tuần tra hoặc yểm trợ tạm thời. Khi luật cấm hỗ trợ, phần thưởng chuyển sang tài nguyên. | Đã chạy thử đủ lớp và các đội hình đông. Cần so sánh tỷ lệ thắng theo lớp, trang bị và cấp nguy hiểm. |
| [03 · Địch và boss](master_prompt_03.md) | Ghi số địch xuất hiện và bị hạ theo loại, sát thương cận chiến nhận vào, sát thương lên Alpha theo nguồn, thời lượng các pha và kết quả sự kiện. Có báo cáo cục bộ cho nhóm thử nghiệm. | Đòn đánh tầm xa chưa được quy về từng loại địch trong thống kê tiếp xúc. 40 boss dùng chung một số đòn và hình mẫu. Cần người chơi đánh giá khả năng nhận biết trước khi né. |
| [04 · Tiến trình](master_prompt_04.md) | Thêm chín nhóm ưu tiên và lựa chọn cân bằng, bản vẽ đã nghiên cứu, nhật ký và khôi phục lựa chọn khi chơi lại. Giữ Vô tận trên chiến trường cuối, cơ chế rút tự nguyện và thành tích Viễn chinh. | Đo tốc độ mở khóa, tỷ lệ nhận trang bị và độ ổn định sau nhiều giờ. Chưa có số liệu từ người chơi thật. |
| [05 · Chiến trường](master_prompt_05.md) | 40 loại nhà phụ dùng 40 cặp nội thất theo công năng. Đạo cụ cùng hệ tọa độ với sàn, vỡ theo phần bị bắn. Có cầu chì, tủ điện, vật phẩm theo địa điểm và phản ứng với nước, hóa chất. | 30 khu vẫn dùng 12 bố cục chính. Có dùng lại mô hình, hoạt ảnh và hành vi. Hai mã thử không bao phủ hết bản đồ có thể sinh. |

## Quy tắc và dữ liệu

- `rooms.gd` ghép đồ đạc theo loại nhà. `salvage.gd` chọn thùng, thao tác và phần thưởng. Nhận đồ xong thì điểm đó mất hiệu lực. Với trạm điện, hai cầu chì có trạng thái riêng. Tủ điện dã chiến vẫn dùng được khi tòa nhà đã vỡ.
- `grid.gd` chỉ cấp một tải tại mỗi trạm. Đèn soi và quét vùng lân cận. Hàng rào gây sát thương dọc mặt tiền. Nguồn cấp cho điểm rút hỗ trợ phòng thủ và một số nhiệm vụ, người chơi vẫn cần hoàn thành điều kiện rút. Đối chiếu mục 144 và 151 trong [300 đề xuất](../RotGun-300.md). Cửa thoát ở mục 144 được thể hiện bằng điểm rút ngoài trời.
- `reactions.gd` giữ tối đa sáu vùng phản ứng đồng thời. Băng tồn tại 5,2 giây, điện tồn tại 2,1 giây. Bắn lặp cùng loại làm mới thời gian. Nước đang tích điện không tiếp tục phát chuỗi sét mới mỗi viên. Lửa chạm hóa chất gây một vụ nổ và tiêu hao vũng hóa chất.
- `focus.gd` thử xác suất bản vẽ 12% trước ở các điểm súng phù hợp. Nếu chưa trúng, nhóm ưu tiên có 25% cơ hội thay kết quả thường. Đây là xác suất chọn nhánh. Kết quả thường vẫn có thể rơi đúng súng đó. Ưu tiên nội tại nhường chỗ cho hồi phục khẩn cấp dưới 60 HP. Bộ phận tinh nhuệ chỉ chọn trong nhóm tương thích.
- `battle_log.gd` lưu bộ đếm tổng hợp trong hồ sơ máy. Lịch sử giữ tối đa 30 lượt. Dữ liệu không gửi lên máy chủ. Công cụ dưới đây đọc một bản sao hồ sơ thử do người kiểm tra chỉ định, ghi JSON ra màn hình và không thay đổi tệp.

```powershell
godot --headless --path game --script ../qa/playtest_report.gd -- "C:\QA\player.cfg"
```

Báo cáo tách tỷ lệ rút thành công khỏi số lượt thắng. Người thắng Viễn chinh rồi chết trong Vô tận vẫn giữ chiến thắng. Tỷ lệ thành công và thất bại sự kiện tính trên mọi kết quả đã ghi, gồm cả hoàn thành một phần và bỏ qua. Khi chưa có mẫu, tỷ lệ trả về `null`. Thời gian khung hình là nhịp gọi xử lý trong trận, không tách riêng thời gian GPU.

## Lưu và tải

Lượt mới dùng bố cục phiên bản 5. Giữ thứ tự điểm nhặt và cách đặt nhà của bố cục 2–4 để bảo toàn các điểm đã nhận. Đã dùng ba bản mã nguồn 1.9.0, 1.10.0 và 1.11.0 tạo lượt thử với mã 37152 rồi tải lại bằng 1.12.0. Cả ba lần đều khớp 12 công trình và trạng thái được kiểm tra. Lượt cũ thiếu nhật ký vẫn xem được trang bị. Bắt đầu lượt mới để gặp các phòng và tủ điện mới.

## Chiến đấu, sổ tay và sân tập

**Lõi trên vai.** 31 loại địch có lõi, chia theo tám chức năng trong [bảng kẻ địch](Hordefall-Catalog.md#kẻ-địch). Đạn từ sau, đòn chí mạng và vũ khí hạng nặng làm giảm độ bền lõi. Phá được lõi sẽ hạ giáp, giảm 21% tốc độ di chuyển và ngắt xung đặc trưng. Biến thể tinh anh vẫn giữ hiệu ứng riêng. Khi hạ mục tiêu đã vỡ lõi, người chơi nhận một bộ phận theo họ đột biến. Đạn thường vào phía trước vẫn trừ máu địch. Boss giữ cơ chế riêng với hai điểm yếu hai bên thân.

**Sổ tay.** Chọn nhóm địch hoặc boss đã phát hiện, dùng mũi tên dưới để đổi mục. Xem số lần gặp, số đã hạ, địa điểm đã phát hiện, các biến thể đã hạ, nhóm bộ phận, cách khắc chế và chuỗi đòn của Alpha. Hồ sơ cũ chỉ có tên khám phá sẽ bắt đầu đếm từ lần gặp tiếp theo. Trang hiển thị tối đa bốn địa điểm và bốn biến thể mới phát hiện.

**Thử giao tranh.** Trong **Thử trang bị**, chọn **Thử giao tranh**. Chọn loài, biến thể tinh anh, hướng tiếp cận và nhóm bầy. Gọi Alpha trước khi đặt pha. Có thể kích hoạt một sự kiện, đặt mức áp lực và bắt đầu một trong 12 kiểu rút quân. Mức áp lực sẽ thay đổi theo diễn biến trận. Bật theo dõi để xem giới hạn địch, thời gian hồi chiêu, máu và điểm yếu của địch gần nhất. Vẫn áp dụng kiểm tra vị trí, số lượng và sức mạnh của bầy. Mọi thay đổi trong sân tập chỉ dùng hồ sơ tạm.

**Kỹ năng lớp.** Medic hồi máu cho đồng đội trong vòng sáng. Alchemist ăn mòn giáp bằng hóa chất. Technomancer tích tối đa 12 điện tích khi bắn trúng rồi tiêu hao khi kích hoạt EMP. Sniper đánh dấu mục tiêu ưu tiên, Mutant phát huy các bộ phận đã ghép, Berserker hồi tối đa sáu lần khi dùng chiêu cuối. Juggernaut và Phantom có ít nhất bốn giây trống giữa hai lần miễn thương. Hạ địch bằng tay sai không tự tạo thêm tay sai. Scavenger và Gambler chỉ nhận phần thưởng kinh tế từ kỹ năng một lần mỗi khu hoặc mỗi cấp Vô tận. Đây là thông số cân bằng ban đầu.

[Ảnh sổ tay, thử giao tranh và kỹ năng lớp](../qa/hordefall-112-combat.png)

## Kiểm thử


Dùng hồ sơ QA riêng, giữ nguyên dữ liệu người chơi. Lệnh `./qa/check.ps1 -Godot godot -Extended` nhập tài nguyên, chạy bài kiểm tra logic và mở cửa sổ 1280 × 720 cho các bài cần dựng hình. Đạt 34 lượt kiểm tra, gồm 32 bài và hai lượt đổi điều kiện. Đã tạo thêm bản sao từ các tệp chuẩn bị đưa vào Git, nhập lại tài nguyên vào thư mục trống rồi chạy lại sáu bài về danh mục, sân tập, lõi, ưu tiên đồ, phản ứng và công trình.

| Nhóm | Kết quả |
| --- | --- |
| Hành trình | Mã 5247, lớp Drone Operator. Gọi trạm ngay khi mở thắng sau 7 phút 31 giây, hạ 250 địch. Chờ trạm tự gọi thắng sau 23 phút 14 giây, hạ 582 địch. |
| Bản đồ | 12 khu Story, 4 trạm Arcade và sân tập, tổng cộng 50 mặt tiền và 117 điểm. Bài Viễn chinh dùng mã 53808 và 7292. Mỗi mã duyệt 30 cấu hình với 357 mặt tiền và 533 điểm. |
| Phá hủy | Kiểm tra hai phía của đầu, thân và đuôi xe, sập nửa công trình, nổ dây chuyền, lối đi, cấu hình thấp, tắt máu và tải lại. Bài trực thăng còn 199 mảnh sau 36 giây. |
| Phòng, điện và nước | Kiểm tra 40 cặp nội thất, lặp lại thao tác nhặt, gián đoạn khởi động, ba chế độ, bốn lần lưu và phá một góc nhà. Bài phản ứng kiểm tra tầm đạn, đóng băng, tải lại, làm tan, dẫn điện, thời gian hết hiệu lực và chống nổ lặp. |
| Tổ đội và địch | Kiểm tra 16 cây kỹ năng, 192 nút, 16 chiêu cuối, 44 cấu hình đồng đội và 12 lệnh hỗ trợ. Đã tạo 80 loại địch và 40 boss. Thử ba pha, 320 lần ra đòn của boss và 44 hành động dùng chung. Kiểm tra 31 loại lõi và bộ đếm sổ tay. |
| Sự kiện | Thử bỏ qua, để sự kiện quá hạn, hoàn thành một phần, thu hồi đối tượng và ngăn trả thưởng trùng cho 80 sự kiện. Thử 11 hợp đồng rút phụ, 10 cảnh chuyển khu, 18 loại bộ binh, 6 phương tiện mặt đất và 9 phương tiện trên không. |
| Ưu tiên và lịch sử | Trong 1.200 lần chọn với mã 47102, bản vẽ Longshot xuất hiện 138 lần, súng nhóm băng xuất hiện 294 lần. Kiểm tra lại cùng mã, cứu nguy khi ít máu, khôi phục qua tệp, thống kê trống, lịch sử cũ và bộ đếm sau lượt. |
| Vô tận | Kiểm tra thêm bằng `QA_ENDURANCE=2h`. Mô phỏng 7.200 giây, đạt cấp 97, ghi 198 lần hạ boss tính cả boss cuối, 130 lượt tiếp viện và có hai boss cùng lúc. Tải lại ở phút 15 và 75, sau đó rút thành công. |

### So sánh các lớp

`qa/class_trials.gd` cho từng lớp 10 điểm, dùng súng khởi đầu và tự bắn mục tiêu gần nhất. Nhân vật đứng tại trạm, dùng kỹ năng khi bầy đến. Với mã 5247, 15/16 lớp hạ Alpha khu đầu. Demolitionist chết trong pha boss sau 48 lần hạ địch. Khi đặt `QA_KITE=1`, nhân vật lùi và ngừng bắn lúc địch vào gần 4,3 đơn vị. Demolitionist vượt qua cả ba mã 5247, 70721 và 35849, còn 110, 115 và 102 HP. Cần kiểm tra thêm khả năng sống sót khi người chơi dùng vũ khí nổ sát người.

Mô phỏng Vô tận chủ động hạ địch để tạo lượt xâm nhập mới. Các mẫu bộ nhớ tĩnh Godot cách nhau 15 phút dao động từ 100 đến 117 MiB, mẫu cuối là 113 MiB. Phép đo này chỉ bao gồm phần bộ nhớ mà Godot theo dõi. Cần đo thêm RAM toàn tiến trình, bộ nhớ đồ họa và nhiệt độ trên điện thoại thật. Mảnh vỡ tồn tại đến khi rời khu nên tệp lưu có thể lớn khi phá nhiều nhà.

### Hiệu năng và gói thử

Bài áp lực chạy 960 bước ở 30 Hz với 16 lớp, đạt đỉnh 26 địch và 8 đồng đội. Trung vị thời gian xử lý CPU là 4,66 ms, phân vị 95 là 9,40 ms, cao nhất 59,06 ms. Mức cao nhất vượt ngân sách một khung ở 30 Hz. Phép đo chưa tính dựng hình. Cần tìm nguyên nhân các khung chậm trước khi chốt cấu hình phát hành.

Gói nằm trong `build/` trên máy phát triển. Kho Git giữ mã nguồn, ảnh và tài liệu. Không quay video khi xuất AAB.

| Gói | Kết quả |
| --- | --- |
| `HordefallProtocol.exe` | Phiên bản 1.12.0.0. Chạy thử Windows ở 1280 × 720, thoát mã 0. Chưa ký Windows hoặc tích hợp Steamworks. |
| `HordefallProtocol.apk` | Phiên bản 1.12.0, mã 15, ARM64 và x86_64. Dùng khóa thử. Đã cài và chạy trên giả lập Android API 36. |
| `HordefallProtocol-unsigned.aab` | Có thư viện ARM64 và các mô-đun mới đã biên dịch. Cần khóa phát hành. |
| `HordefallProtocol-1.12.0-Xcode.zip` | Dự án Xcode có số bản dựng 15. Godot cảnh báo về tùy chọn màn hình khởi động. Chưa có IPA. Cần máy Mac và chứng chỉ Apple để biên dịch, ký và kiểm tra iOS. |
| `HordefallProtocol-1.12.0-source.zip` | Mã nguồn theo commit. Dùng Godot 4.7.2 và mẫu xuất phù hợp để dựng lại. |

Đã chạy `qa/android-smoke.ps1` trên giả lập 2400 × 1080 ở chế độ chỉ đọc. Chạm để chọn Băng giá, mở hồ sơ, vào sân tập, tạo địch tinh anh và bật theo dõi. Quay lại Viễn chinh, mở bản đồ, vuốt bắn, tạm dừng, đóng hẳn ứng dụng rồi mở lại. Ảnh tải lại ở Black Pine còn 35/38 viên, đám cháy và góc nhà đã vỡ. Nhật ký có cảnh báo biên dịch lại shader, không ghi nhận lỗi kịch bản hoặc ứng dụng bị dừng đột ngột.

**Giới hạn nghiệm thu.** Cần đo trên điện thoại thật, kiểm tra thao tác tay cầm, thử chơi dài với người chơi và tinh chỉnh cân bằng. Tên riêng cùng một số mô tả vẫn dùng tiếng Anh. Duy trì góc máy, màu sắc và phong cách của bản dựng hiện có. Sáu ảnh tham chiếu không đủ để xác nhận khớp từng khung hình với game cũ.
