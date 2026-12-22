# RotGun — Flight 07 | Đánh giá tương thích trước khi làm Expedition

**Mốc đối chiếu** · Godot 4.7.2, RotGun 1.6.0, bản dựng di động 9.  
**Quyết định cần duyệt** · Thử một khu ở Black Pine với nút vào và điểm lưu riêng. Giữ nguyên Story, Arcade, trường bắn, chất lượng hình ảnh và các chế độ hiện có trong thời gian thử.

[Prompt 01, mục 29–31](master_prompt_01.md#29-implementation-roadmap) quy định thứ tự triển khai và yêu cầu duyệt trước khi thay đổi kiến trúc lớn. [File thứ hai](master_prompt_02.md) mang tiêu đề **Master Prompt 05** và dẫn chiếu 01–04. Thư mục hiện chỉ có hai file. Báo cáo dùng nội dung thực có trong hai file, giữ chỗ cho quy tắc về địch và Alpha sau này.

## 1. Kiến trúc và vòng chơi hiện tại

[main.tscn](../game/main.tscn) có một nút gốc 3D. [main.gd](../game/main.gd) điều phối đầu vào, vòng mô phỏng, chuyển màn, chiến đấu, vật phẩm, thành tích và điểm lưu. Các mô-đun nhận tham chiếu tới game để dùng chung cảnh, nhân vật và danh sách đối tượng. Khi qua khu, `load_level()` thay nút `level`, dựng lại bản đồ và đặt lại bộ nhớ tìm đường.

- **Story** có 8 chặng qua 12 địa điểm. [story.gd](../game/story.gd) tạo các điểm tương tác, bắt buộc ba mục tiêu theo thứ tự, rồi kiểm tra thời gian giữ vòng và trạng thái Alpha. Black Pine hiện cho rời đi sau ba tương tác, chưa có trận Alpha. Ở các khu sau, Alpha có thể chết trước khi giữ đủ thời gian.
- **Arcade và Endless hiện tại** sử dụng số phòng, bộ đếm quái và thời gian riêng trong `main.tick()`. Chuyển khu của Story dùng `Story.PATHS`. Kết thúc bằng trực thăng gọi thẳng `finish(true)` trong [flight.gd](../game/flight.gd).
- **Tiến trình** có ba hồ sơ. Mỗi hồ sơ có một trường `run`, một bản sao dự phòng, tùy chọn và kỷ lục. `start()` có thể tạo điểm lưu mới ngay khi bắt đầu. `finish()` có thể xóa điểm tiếp tục và chuyển súng bảo hiểm sang lượt sau. Chỉ thêm một nút menu sẽ chưa bảo vệ được lượt Story đang chơi.
- **Đồ họa** dùng mô hình low-poly ghép từ hình học, chuyển động khớp theo thời gian, camera chéo, đổ bóng và hiệu ứng có giới hạn. Giữ nguyên góc máy, bảng màu sáu ảnh gốc, vật liệu, mức khử răng cưa, khói lửa A + C, máu, địa hình và mảnh vỡ. Chỉ bổ sung tín hiệu hướng tấn công, thời gian và thao tác cần cho luật mới.

## 2. Thành phần có thể dùng lại

| Hệ thống | Nguồn và cách sử dụng |
| --- | --- |
| Bản đồ | [scenery.gd](../game/scenery.gd), [district.gd](../game/district.gd), [outposts.gd](../game/outposts.gd), [airbase.gd](../game/airbase.gd) đã có lô đất, cửa, nội thất, vị trí đồ và ẩn mái. Lấy điểm từ hệ tọa độ của nhà. Giữ Fort 07 và Dawn Airfield ở mã khu 4 và 11. |
| Di chuyển và bắn | Dùng lại hai hướng chạy và ngắm, lăn né, đường đạn, va chạm, ba kiểu điều khiển và phản hồi trúng đích. [weapons.gd](../game/weapons.gd) có 33 súng tính cả Pistol. |
| Đối thủ | `main.spawn()`, `update_enemies()`, `special_attack()` và [feral.gd](../game/feral.gd) đã cung cấp Walker, 28 biến thể, chó săn và 10 mẫu Alpha. Dùng một Alpha có sẵn ở đợt thử đầu. |
| Phá hủy | [wreckage.gd](../game/wreckage.gd), [terrain.gd](../game/terrain.gd), [shock.gd](../game/shock.gd), [pyro.gd](../game/pyro.gd) quản lý các mảng bị phá, va chạm, hố nổ, sóng và mảnh văng. Khi đường mở, tận dụng cờ cập nhật lưới hiện có. |
| Chiến lợi phẩm | Hạ địch cho Scrap, điểm và cơ hội rơi đồ. Có 11 bộ phận gắn, Medkit, ba ô, hợp nhất tối đa III và ném bộ phận. [relics.gd](../game/relics.gd) có hòm hai lựa chọn. |
| Kinh tế | [supply.gd](../game/supply.gd) có mua đồ, đổi món, hợp đồng, nâng sát thương và đổi máu lấy sức mạnh. Tái dùng giao dịch có chi phí và kiểm tra điều kiện. |
| Đồng đội và hỗ trợ | Có đồng minh cứu được, chó của Handler, tháp súng, mồi nhử, pháo sáng, xe lái được và không kích ba quả trong [convoy.gd](../game/convoy.gd). Phần dưới phân biệt chức năng đang có và chức năng dự kiến. |
| Trình bày | Giữ cảnh rơi, hoạt ảnh bò ra khỏi máy bay và lên trực thăng. Dùng [hud.gd](../game/hud.gd), [locale.gd](../game/locale.gd) và [audio.gd](../game/audio.gd) để báo hướng bằng chữ, mũi tên và âm thanh. |

## 3. Những phần cần thay đổi

| Hiện trạng | Điều chỉnh đề xuất riêng cho Expedition |
| --- | --- |
| `room` vừa chỉ số chặng, vừa quyết định độ khó, giao diện và điều kiện thắng. | Tách số chặng trong lượt, mã bản đồ và số vòng Endless. Không dùng phòng 7 làm điều kiện thắng Expedition. |
| `story.stage` chi phối đồ, cửa ra, lời thoại và [field.gd](../game/field.gd). | Tách việc dựng hiện trường khỏi tiến độ nhiệm vụ. Chỉ mở các biến cố tương ứng khi có sự kiện. Không gán giả giai đoạn 3 để bỏ qua nhiệm vụ. |
| Vòng Story chỉ tăng thời gian khi nhân vật đứng trong bán kính. | Dùng trạm liên lạc để bắt đầu. Sau đó cho chạy khắp khu, vào nhà, đi xe và thay đổi vị trí. |
| Nhiều nơi gọi sinh địch trực tiếp, kể cả khi phá nhà, nổ ổ hoặc Alpha triệu hồi. | Mọi yêu cầu sinh thêm trong Expedition phải qua cùng hạn mức. Dành sẵn chỗ cho Alpha, giảm quân tiếp viện lúc trùm ra. |
| Các đòn đều đi qua `damage()` nhưng nguồn gây sát thương chưa được phân biệt đầy đủ. | Mang theo chủ sở hữu, nguồn đòn, cờ cho phép kích hoạt và độ sâu chuỗi. Chỉ một nơi được ghi nhận điểm hạ và thưởng. |
| Ba ô gắn, một mã `gear`, số lượt chặn đòn `armor`, hai súng và dụng cụ đang tách rời. | Giữ ba ô gắn và súng phụ. Phân biệt áo giáp mặc với số lần chặn đòn. Thêm đồ cộng dồn ngoài các ô và tiến hóa thay đổi hành vi ở giai đoạn sau. |
| Chọn lại súng miễn phí, tháo súng lấy Scrap và bảo hiểm xuyên lượt. | Chưa đưa các giao dịch này vào Expedition. Bảo hiểm hiện có vẫn thuộc chế độ cũ. Đồ và sức mạnh trong lượt mới phải được đặt lại khi kết thúc. |
| `finish()` lưu kỷ lục theo điểm cao nhất. | Ghi nhận thắng chuẩn trước lựa chọn rút hoặc Endless. Nếu chết sau đó, giữ chiến thắng và ghi riêng mốc Endless. |

## 4. Hệ thống mới thực sự cần có

1. Bộ quản lý lượt Expedition giữ mã lượt, hạt giống, tuyến, sức mạnh tạm thời và thống kê. Hồ sơ lâu dài chỉ giữ mở khóa, khám phá, lịch sử và thành tích.
2. Bộ điều khiển rút quân có tám trạng thái, đồng hồ mô phỏng, đường vào tự nguyện và bắt buộc, với cùng điều kiện kết thúc.
3. Bộ điều phối áp lực và đợt tấn công theo hướng. Dùng điểm vào có đường đi, cảnh báo trước, hạn mức và khoảng nghỉ.
4. Sự kiện tự chọn dùng chung năm mẫu bảo vệ, cứu, hộ tống, tiêu diệt và nhận thưởng. Theo dõi chưa kích hoạt, đang làm, thành công, thất bại và bỏ dở. Chỉ áp dụng hệ quả một lần.
5. Bộ xử lý phần thưởng theo chủ đề, vật phẩm cộng dồn, chế tạo, tiến hóa và hiệu ứng dùng chung. Có mã nhận thưởng và giới hạn kích hoạt.
6. Hệ lớp, EXP, điểm kỹ năng, hai hướng chuyên môn, nâng cấp chiêu chủ động và các đơn vị đồng minh dùng chung. Xem bảng đối chiếu sau mục 11.
7. Màn lựa chọn cuối lượt, lịch sử lối chơi, chuyển tiếp Endless và kỷ lục riêng cho lượt chuẩn.

## 5. Phụ thuộc kỹ thuật

- Giữ Godot, GDScript và chế độ kết xuất Compatibility hiện tại. Chưa cần plugin, dịch vụ mạng hay thay engine.
- Điểm vào phải được kiểm tra sau khi bản đồ, xe và vật cản đã dựng xong. `resolve()` chỉ đẩy điểm khỏi vật cản. Cần kiểm tra thêm kết nối với lưới đường đi và khoảng cách tới người chơi trước khi sinh địch.
- Dùng đồng hồ mô phỏng khi đang chơi. Tạm dừng hoặc mở bảng lựa chọn sẽ dừng đếm. Tách bộ sinh số ngẫu nhiên của tuyến, đợt địch và phần thưởng để số hạt hiệu ứng không làm đổi kết quả.
- Điểm lưu cần phiên bản, trạng thái đợt, thời gian còn lại, các hướng đã báo, phần thưởng đã nhận, Alpha còn sống và máu còn lại. Dùng lại lưu kết cấu, địa hình, xe và đám cháy. Ghi ngay tại các mốc bắt đầu, hạ trùm và qua khu.
- Dùng phím tương tác hiện có, nút A và nút cảm ứng theo ngữ cảnh. Giữ V và D-pad lên cho yểm trợ. Khi thêm kỹ năng chủ động phải xét xung đột với lái xe, dụng cụ và ném bộ phận. Chiêu cuối thay thế kỹ năng chủ động.
- Xuất Windows và Android bằng cấu hình hiện có. iOS cần macOS, Xcode và cấu hình ký để chạy trên thiết bị. Đo hiệu năng trên điện thoại thật trước khi chốt hạn mức.

## 6. Rủi ro tương thích và cách kiểm tra

| Rủi ro | Biện pháp và tiêu chí đạt |
| --- | --- |
| Bắt đầu hoặc chết trong Expedition làm mất Story | Điểm lưu Expedition riêng theo hồ sơ. Mở lại Story phải có cùng mục tiêu, đồ, vị trí, xe, vết phá và mảnh vỡ. Không đổi cấu trúc dữ liệu cũ ở đợt thử. |
| Hai bộ sinh địch chạy song song | Chỉ bộ điều phối của chế độ đang chơi được tạo đợt. Ghi đếm theo nguồn, kể cả lúc đồng thời phá nhà và gọi quân. |
| Lưu giữa đợt làm trùm hồi đầy máu hoặc nhận thưởng hai lần | Lưu mã đợt, trạng thái trùm và trạng thái nhận thưởng cùng lần ghi. Tải lại trước và sau khi hạ Alpha, nhấn tương tác liên tiếp rồi kiểm tra số Scrap và số lần chuyển. |
| Nổ phá trạm, đỗ xe trước trạm hoặc người chơi bị kẹt trong nhà | Đặt điểm tương tác ngoài kết cấu có thể vỡ, kiểm tra lối tiếp cận trước khi chọn. Khi buộc rút vẫn cho tự di chuyển. Không dịch chuyển nhân vật. |
| Bỏ qua phim đi thẳng tới kết quả hoặc qua khu hai lần | Cảnh phim và nút bỏ qua đi qua cùng một hàm kết thúc có kiểm tra trạng thái. |
| Hệ lớp vô tình cộng hai lần đặc tính cũ | Dùng mã lớp riêng và bộ chuyển đổi cho nhân vật cũ. Kiểm tra từng nhân vật khi tạo lượt, tải lại và qua khu. |
| Cây kỹ năng dựa vào hệ chưa có | Điểm yếu hình học, hiệu ứng nguyền, lính sinh học và một số vũ khí khởi đầu là yêu cầu tương lai. Chưa coi chí mạng ngẫu nhiên là bắn trúng điểm yếu. |

## 7. Hiệu năng và số đo nền

Đã chạy lại [qa/pacing.gd](../qa/pacing.gd) trên Windows, RTX 5060 Laptop, 1280 × 720, giới hạn 60 FPS. Mỗi lần lấy 360 mẫu sau giai đoạn khởi động. Bảng làm tròn tới 0,01 ms. P95 là thời gian mà 95% số khung hình không vượt quá.

| Cấu hình | Trung vị | P95 | P99 | Chậm nhất | Khung trên 25 ms | Đỉnh lệnh vẽ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [Thường](../qa/audit16-normal.log) | 16,67 ms | 16,72 ms | 16,85 ms | 68,75 ms | 2 | 1.135 |
| [Thấp](../qa/audit16-low.log) | 16,67 ms | 16,71 ms | 16,85 ms | 36,89 ms | 1 | 1.090 |

Đây là trường bắn với bia tập, súng và nổ. Bài thử không bật AI đuổi theo của cả bầy. Chưa thể suy ra tốc độ trong Expedition hoặc trên điện thoại. Nhật ký 1.6.0 có [53.082 ô điều hướng không sai lệch](../qa/t17-navigation.log), [50 mặt tiền và 117 điểm tương tác](../qa/t17-layout.log). Trong đợt đánh giá này, [bài thử Story chạy lại](../qa/audit16-story.log) đã đi qua cả 12 khu và 10 mẫu trùm, đồng thời kiểm tra 33 súng, 10 dụng cụ và 20 biến thể gốc. Kịch bản tự động dùng hồ sơ QA riêng. Kết quả không đo độ khó khi người thật chơi.

- Vòng tách địch ở `main.gd` duyệt từng cặp. Tăng từ 20 lên 40 địch làm số lượt so sánh giữa hai địch khác nhau tăng từ 380 lên 1.560 mỗi bước. Đo trước khi tăng trần. Ưu tiên chia vùng lân cận nếu đây là nút thắt.
- Đồng minh tìm mục tiêu, đạn ghém xét nhiều tia và gọi quân theo đợt có thể cùng gây tải đột biến. Giãn lịch quét mục tiêu, giới hạn số đơn vị và số lần kích hoạt bổ sung.
- Phá nhà, không kích và ghi điểm lưu có thể cùng xảy ra. Đo riêng thời gian ghi, dựng lưới và số mảnh đang mô phỏng. Giữ mảnh đã nằm yên và mức đồ họa hiện tại.
- Kiểm tra sau này ở 30 và 60 FPS, cả hai cấu hình, cảnh ngày và đêm, khi vừa gọi không kích vừa có Alpha. Ghi P95, P99, số địch, đơn vị hỗ trợ, đỉnh lệnh vẽ và bộ nhớ theo thời gian.

## 8. Thứ tự triển khai đề xuất

| Đợt | Kết quả có thể chơi thử | Điều kiện chuyển tiếp |
| --- | --- | --- |
| 0 | Báo cáo hiện trạng và phương án tương thích này | Chủ dự án duyệt phạm vi đợt 1 |
| 1 | Black Pine, tự gọi hoặc buộc rút, một hướng, một Alpha, một lần chuyển khu | Hai đường rút hoạt động, không khóa người chơi trong vòng, không làm mất lượt cũ |
| 2 | Điều phối áp lực, giữ tiền đồn, cứu người, tiếp tế và yểm trợ | Mỗi sự kiện có thể bỏ qua, thất bại hoặc thành công. Hệ quả được áp dụng đúng một lần |
| 3 | Vật phẩm cộng dồn, nâng cấp, tiến hóa, sáu lớp nền và đồng minh dùng chung | Thử nhiều cách kết hợp, kiểm tra giới hạn kích hoạt và đặt lại sức mạnh |
| 4 | Bốn khu, tuyến lựa chọn theo phần thưởng, nhiều hướng đánh, Alpha từng khu | Đo thời lượng qua nhiều lượt. Mục tiêu 20–30 phút, chưa phải thời lượng đã đạt |
| 5 | Rút hoặc tiếp tục Endless, lịch sử, mở khóa và mở rộng tới 16 lớp | Chết trong Endless vẫn giữ thắng chuẩn, sức mạnh tạm thời không lọt sang lượt mới |

## 9. Bản chơi thử đầu tiên đề nghị duyệt

**Tình huống thử** · Sau cú rơi ở Black Pine, người chơi có thể vào gara tìm đồ hoặc đến trạm rút quân ngay khi trạm mở. Nếu nấn ná, cảnh báo tăng dần và trận đánh tự bắt đầu tại khu hiện tại. Người chơi có thể chọn góc nhà, chặn đường bằng xe hoặc phá tường để đổi vị trí. Sau khi giải quyết đợt địch và hạ Alpha, trạm mở đường sang Last Fill. Last Fill là mốc kiểm tra chuyển khu ở đợt 1.

| Trạng thái | Quy tắc thử, có thể chỉnh bằng dữ liệu |
| --- | --- |
| EXPLORATION | Trạm mở ở giây 30. Không yêu cầu lấy bộ đàm, bản đồ và mở gara. Đồ cũ trở thành cơ hội tự chọn. |
| THREAT_ESCALATION | Từ giây 120, tăng áp lực có giới hạn và báo hướng nguy hiểm. |
| EXTRACTION_WARNING | Từ giây 150, báo còn 30 giây trước khi tự chuẩn bị. Vẫn có thể gọi sớm. |
| EXTRACTION_PREPARATION | Tự gọi hoặc đến giây 180 đều vào cùng pha 15 giây. Báo hướng bằng radio và dấu ở rìa màn hình. Khóa gọi lặp. |
| HORDE_ASSAULT | Sau 15 giây chuẩn bị, đánh chính 30 giây rồi tăng áp lực 30 giây. Đợt đầu thử một hướng dọc đường. Nếu lối vào bị chặn, báo lại hướng thay thế trước khi thả địch. |
| BOSS_ENCOUNTER | Khoảng giây 75 kể từ lúc bắt đầu chuẩn bị, đưa một Alpha cũ vào sau khi đã giải quyết chỉ tiêu đợt. Dừng tăng quân vô hạn. |
| EXTRACTION_READY | Khi chỉ tiêu đợt đã đạt và Alpha đã chết, ngừng gọi quân, cấp thưởng một lần và cho tương tác tại lối ra. |
| ZONE_TRANSITION | Chuyển qua Last Fill một lần, giữ máu, súng, bộ phận và Scrap theo luật đã chọn. Dọn đối tượng của khu cũ. |

Các mốc 30, 120, 150 và 180 giây là giả định thử. Mốc 15, 45 và 75 giây của trận rút quân theo prompt 01. Đo riêng thời gian thám hiểm và giao tranh. Cần thử cả lúc người chơi rút ngay và lúc ở lại lâu. Đợt này chưa xác lập thời lượng chuẩn của cả lượt.

**Bài thử bắt buộc** · Chơi hai nhánh rút, bỏ qua phim, tạm dừng, tải lại từng pha, phá lối tiến quân, đứng đúng điểm sinh, lái xe qua trạm, hạ trùm bằng nổ dây chuyền, bấm tương tác liên tục, chết và bắt đầu lại. Kiểm tra HUD trên điện thoại và tay cầm. Chạy lại Story, phá hủy, bố trí, điều hướng và xe với thư mục hồ sơ QA riêng.

## 10. Tệp dự kiến tác động khi được duyệt

| Thời điểm | Tệp | Trách nhiệm |
| --- | --- | --- |
| Đợt 1, mới | `game/expedition.gd`, `game/horde.gd` | Trạng thái lượt thử, bộ đếm, quyền nhận thưởng, hướng, điểm vào và ngân sách đợt |
| Đợt 1, nối vào game | `game/main.gd`, `game/story.gd`, `game/field.gd` | Chọn chế độ, phân luồng cập nhật và lưu, dùng lại điểm đồ và tách biến cố khỏi nhiệm vụ bắt buộc |
| Đợt 1, giao diện | `game/hud.gd`, `game/locale.gd` | Nút vào, trạng thái trạm, hướng đánh, đếm ngược và chỉ dẫn hai ngôn ngữ |
| Đợt 1, kiểm tra | `qa/expedition.gd`, `qa/expedition_save.gd`, `qa/expedition_pacing.gd` | Kiểm thử hai đường rút, lưu và hiệu năng khi AI thực sự chạy |
| Sau khi kiểm chứng | `game/events.gd`, `game/build.gd`, `game/classes.gd`, `game/friendlies.gd`, `game/supply.gd`, `game/convoy.gd` | Sự kiện, kỹ năng, phần thưởng, đồng minh và hỗ trợ. Chỉ tách khi có trách nhiệm riêng |

Đợt 1 không cần đổi mô hình, shader, bố trí nhà, quy tắc phá hủy hay bộ kỹ năng của kẻ địch và boss.

## 11. Những giả định cần chủ dự án xác nhận

**Quyết định trước mắt** · Có duyệt đợt 1 như mục 9, dưới dạng chế độ thử riêng, dùng Black Pine → Last Fill và giữ điểm lưu độc lập với Story hay không?

Các quyết định để sau khi thử gồm thời điểm đưa Expedition lên vị trí chính ở menu, danh sách trang bị và lớp mở sẵn, quyền lợi của nhân vật cũ khi chọn lớp mới, mức thưởng khi rút sớm và quy tắc Endless. Chưa cần chốt các con số này để đánh giá một khu.

## Phụ lục A · Nhân vật, kỹ năng và đồng minh

### Giữ 11 nhân vật cũ thế nào?

Mã `pilot` hiện là số thứ tự trong danh sách. Luật nằm rải ở `start()`, `begin()`, `shoot()`, `dash()`, `advance()`, `attach()`, `detonate()` và `field.gd`. Đề xuất giữ mã gốc cho lượt cũ. Cột cuối chỉ ra cơ chế có thể dùng làm nền cho lớp mới. Chưa gộp hay đổi tên nhân vật.

| Nhân vật | Hành vi đang có | Hướng tái sử dụng |
| --- | --- | --- |
| Pilot | Rifle, cấu hình mặc định | Assault, mốc đo khi bắn liên tục |
| Mechanic | Nail Gun, tháp súng và sáu lượt dụng cụ | Engineer, tách khả năng triển khai khỏi số dụng cụ |
| Medic | Medkit hồi nhiều hơn | Medic, thêm vùng hồi phục có giới hạn |
| Firefighter | Phun lửa, chống sát thương từ xăng cháy | Alchemist hoặc hướng lửa của Assault. Giữ miễn nhiễm đúng nguồn |
| Hunter | Recall Bow và tăng chí mạng | Sniper, cần quy tắc điểm yếu trước khi làm nhánh đó |
| Driver | Shotgun, thêm Scrap từ một số vụ nổ | Demolitionist hoặc Scavenger. Kiểm tra ghi công nổ dây chuyền |
| Courier | Twin SMG và chạy nhanh | Phantom, dùng lại hướng lướt, giới hạn miễn thương |
| Scientist | Arc Rifle, bộ phận gắn mới ở cấp II | Technomancer hoặc Mutant, không nhân đôi cấp khởi đầu |
| Brawler | Sonic Cannon, lướt gây sát thương | Juggernaut hoặc Berserker, nối vào đòn áp sát |
| Handler | Burst Carbine, chó bám và cắn mục tiêu | Giữ cùng chó hiện tại, thử chuyển chó sang hệ đồng minh dùng chung |
| Carrier | Brood Gun, tăng nhịp bắn và mất máu có giới hạn | Mutant hoặc Berserker, giữ quy tắc không tự giết bằng chi phí bắn |

### Danh mục đích của file thứ hai

Mỗi lớp được mô tả với 12 nút mẫu, hai nhánh và một chiêu cuối thay thế chiêu chủ động. Đích 8–12 điểm kỹ năng trong một lượt có thể mở hết cây 12 nút nếu mọi nút đều giá một điểm. Nên thử mức 10 điểm hoặc dùng chi phí và điều kiện phân nhánh. Sáu dòng đầu là nhóm nền theo cả hai tài liệu.

| Lớp | Nội tại | Chủ động → chiêu cuối | Hai hướng phát triển |
| --- | --- | --- | --- |
| Assault | Combat Momentum | Overdrive → War Machine | Gun Master / Critical Hunter |
| Engineer | Mechanical Expert | Deploy Turret → Siege Fortress | Fortress Engineer / Demolition Engineer |
| Drone Operator | Drone Network | Drone Overclock → Drone Armada | Drone Swarm / Heavy Drone |
| Commander | Field Command | Call Reinforcement → Combined Assault | Squad Leader / Fire Support |
| Juggernaut | Heavy Plating | Fortress → Unbreakable | Guardian / Berserker |
| Mutant | Adaptive Biology | Mutation Surge → Apex Mutation | Plague Host / Chimera |
| Sniper | Predator Focus | Deadeye → Death Sentence | Marksman / Assassin |
| Demolitionist | Controlled Demolition | Cluster Barrage → Cataclysm Barrage | Artillery Specialist / Chain Reactor |
| Medic | Combat Recovery | Healing Field → Emergency Life Support | Field Doctor / Combat Medic |
| Berserker | Blood Rage | Rampage → Blood Frenzy | Blood Hunter / Rampager |
| Necromancer | Reanimation | Raise Horde → Undead Legion | Horde Master / Alpha Tamer |
| Alchemist | Chemical Expertise | Chemical Cloud → Chemical Catastrophe | Plague Chemist / Elemental Reactor |
| Phantom | Evasive Momentum | Phase Shift → Phantom Protocol | Ghost / Assassin |
| Technomancer | Energy Accumulation | EMP Pulse → Thunder Dominion | Storm Architect / Energy Engineer |
| Scavenger | Salvage Expert | Field Salvage → Emergency Arsenal | Treasure Hunter / Scrap Engineer |
| Gambler | High Stakes | Double or Nothing → Jackpot Protocol | Lucky Survivor / High Roller |

### Kiểm kê đơn vị hỗ trợ

- Tháp súng hiện là dụng cụ loại 7 trong danh sách bẫy. Cứ 0,22 giây nó có thể bắn 26 sát thương trong tầm 9. Chó của Handler chạy ở `main.advance()`. Người được cứu bắn trong `story.update()`, có một mô hình hỗ trợ và nhịp bắn tăng theo số người cứu. Mồi nhử và pháo sáng đổi hướng địch. Các hệ này chưa có chung vòng đời, máu, chủ sở hữu, lệnh hay hệ số kế thừa.
- Máy bay trong `convoy.gd` dùng ba quả bom, có lưu lượt đã dùng và thời gian bay. Điều kiện cấp hỗ trợ hiện gắn với bản đồ và xe. Sau này tách quyền gọi khỏi xe để Commander, trạm radio và sự kiện có thể cấp cùng loại hỗ trợ.
- File thứ hai đặt đích **12 tháp, 14 drone, 10 đồng minh người, 8 sinh vật hỗ trợ và 12 loại yểm trợ**. Drone theo người và hồi sinh xác làm đồng minh cần hành vi mới. Đề xuất dùng cùng cấu trúc chủ sở hữu, phe, máu, giáp, thời hạn, di chuyển, chọn mục tiêu, đòn đánh, lệnh hợp lệ và ghi công.
- Bốn lệnh dự kiến là đi theo, giữ chỗ, tập trung vào mục tiêu và gọi về. Chỉ hiện lệnh phù hợp với loại đơn vị. Khi chưa chốt hệ số, chỉ thử kế thừa các hiệu ứng được cho phép. Hệ số tham chiếu của prompt là 50% cho tháp, 35% cho drone, 25% cho người và sinh vật. Không truyền hiệu ứng hồi sinh khẩn cấp, tự gọi thêm quân hoặc tự cấp hỗ trợ.
- Chưa có EXP theo lượt, điểm kỹ năng, cây chuyên môn và nâng cấp chiêu cuối trong bản 1.6.0. Bộ phận ghép lên cấp III hiện tại là một cơ chế độc lập. Các chi tiết về kẻ địch và boss sẽ đối chiếu khi có tài liệu bổ sung.

## Phụ lục B · Nguyên tắc tham khảo cho các buổi thử

| Tài liệu tham khảo | Cách áp dụng đề xuất cho RotGun |
| --- | --- |
| [Left 4 Dead, trình bày của Valve về điều phối AI](https://cdn.cloudflare.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf#page=81) | Sau một đợt mạnh, chờ cuộc giao tranh hiện tại lắng xuống rồi mới tính khoảng nghỉ. Kiểm tra xem người chơi có đủ thời gian đổi chỗ và nạp súng hay không. |
| [Risk of Rain 2](https://store.steampowered.com/app/632360/) và [Vampire Survivors](https://store.steampowered.com/app/1794680/) | Đo tác động khi nhặt trùng đồ và so sức mạnh tích lũy với áp lực do ở lại lâu. |
| [Gunfire Reborn](https://store.steampowered.com/app/1217060/) và [Deep Rock Galactic: Survivor](https://store.steampowered.com/app/2321470/) | Cho hai lớp dùng cùng súng. Quan sát xem hỗ trợ tự động và kỹ năng chủ động có làm thay đổi vị trí chiến đấu. |
| [Brotato](https://store.steampowered.com/app/1942280/) và [Hades](https://store.steampowered.com/app/1145360/) | Tách quyết định nâng cấp nhanh trong lượt khỏi lựa chọn mở khóa sau lượt. Đo thời gian bị ngắt nhịp bởi giao diện. |
| [Noita](https://store.steampowered.com/app/881100/) và [Project Zomboid](https://store.steampowered.com/app/108600/) | Cho vật liệu, nhiên liệu, đường phá tường và nội thất tạo cơ hội chiến thuật trong một khu nhỏ. |
