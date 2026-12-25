# Tiến độ sáu master prompt

Rà ngày 25/12/2026 bằng cách đọc code, đối chiếu từng mục của prompt 01–06 và [Plan-gameplay.md](Plan-gameplay.md). **Lần rà này không chạy game, không chạy bài kiểm tra nào.** Câu "có trong game" nghĩa là code có và một lượt chơi bình thường đi tới được chỗ đó. Kết quả chạy thử nằm ở [phần cuối](#kết-quả-chạy-thử-từ-trước) và đều có từ trước lần rà này.

Khi prompt 01–05 khác [prompt 06](master_prompt_06.md) thì theo prompt 06. Bảng dùng số trong tên tệp.

| Trạng thái | Nghĩa là |
| --- | --- |
| **Có** | Có trong game, người chơi gặp trong lượt bình thường. |
| **Bị khuất** | Có code nhưng người chơi không gặp: không có nút vào, hoặc điều kiện không bao giờ xảy ra. |
| **Thiếu** | Chưa có, hoặc mới có một phần. |
| **Đã bỏ** | Prompt 06 hoặc Plan-gameplay đã bỏ. Không khôi phục. |

## Chỗ trống lớn, xếp theo mức quan trọng

1. **Chưa có người chơi thật và điện thoại thật.** Độ dài lượt đo bằng bot là 15–18 phút, mục tiêu là 20–30. Đề xuất: chủ dự án chơi 3 lượt ở mức Chuẩn trên máy tính và 1 lượt trên điện thoại, ghi thời gian từng khu. Từ đó chỉnh giờ mở trạm và cỡ đợt lớn trong [horde.gd](../game/horde.gd), không thêm hệ thống mới.
2. **Cả 33 khu đã là vùng rộng**, mỗi khu có một cảnh lớn và phần thưởng ở góc xa. 27 khu có cảnh ở sân trống, năm khu có độ cao thật (7, 9, 16, 30, 31). Dawn Field rộng khoảng 500 × 390 m từ lượt chơi mới. Bản lớn của Red Mesa dựng dở, chưa bật ([mesa-grand.md](progress/mesa-grand.md)); Line Nine chưa bắt đầu.
3. **Luật chiến dịch đã gặp được:** từ khu 2, một trong hai thẻ chọn khu có thể mang một trong 15 luật ([qa/twists.gd](../qa/twists.gd) qua).
4. **Sự kiện:** lượt thường rút từ 59 trong 80 sự kiện, chọn theo loại khu, nhớ 8 sự kiện gần nhất. Sáu chuỗi nối các khu với nhau. 13 sự kiện trùng ý chỉ có ở Vô tận, 8 sự kiện buôn bán đã bỏ. Số liệu chưa cân bằng. Xem [Events.md](Events.md).
5. **Vô tận:** cửa hàng có thêm món Tăng lực khi súng đã hết bậc: +8% sát thương mỗi lần, giá 90 rồi tăng 45. Đã chạy [qa/late.gd](../qa/late.gd). Chưa đo cân bằng.
6. **Mẫu vật** tự đổi thành tiền, mỗi mẫu 2, cuối lượt và khi mở hồ sơ cũ. Trang [research.gd](../game/research.gd) vẫn còn trong code nhưng không có nút vào; các món đã mua vẫn giữ.
7. **Ác mộng khó dần:** thắng một lần thì lên bậc 9 (dị thể Apex tới sớm, tiền +90%), thắng tiếp thì lên bậc 10 (mất điện, tiền +100%). Không thêm nút. Bậc 1, 2, 4–7 vẫn không chọn được, đúng ý chỉ có ba mức khó.
8. **Kỷ lục** đã hiện ở trang lịch sử và trang thắng (25/12). Dấu hoàn thành theo lớp vẫn chưa có trang.

## Tình hình ngày 26/12

Đã xong, mỗi phần đã qua bài kiểm tra riêng, **chưa chơi trọn lượt**:

- Bốn tháp súng và năm drone từng bị khuất giờ tự đến khi cần. Thẻ có dấu tròn hổ phách hoặc thoi xanh cho biết nó nghiêng về chiêu cuối nào. [allies.md](progress/allies.md)
- 59 loại sự kiện ở lượt thường, sáu chuỗi nối các khu. [Events.md](Events.md)
- 39 Alpha có đòn riêng, 46 Alpha có cảnh gục riêng. [alpha-moves.md](progress/alpha-moves.md)
- Các mục trong [Visual-backlog.md](Visual-backlog.md).
- Sân trống ở 27 khu có cảnh; năm khu có độ cao; phần thưởng ở góc xa của 33 khu. [prizes.md](progress/prizes.md)
- 33 cảnh lớn, mỗi khu một cảnh. Chưa thử ban đêm ở đa số khu. [setpieces.md](progress/setpieces.md)
- Dawn Field lớn và tải bản đồ nhanh hơn 2–4 lần ở lần đầu. [perf.md](progress/perf.md)

Còn dở: Red Mesa lớn. Chủ dự án yêu cầu dừng chạy thử ngày 26/12.

Sau đó: cân bằng 16 lớp, 20 quái, ba mức khó; chạy hết bộ kiểm tra; đo khựng và Vô tận 2 giờ; xuất bản thử.

## Đã nối lại trong lần rà này

Đã viết, **chưa chạy**. Lần kiểm tra cú pháp có báo lỗi ở vài tệp khu đang dựng dở của người khác, không báo lỗi ở các tệp dưới đây, và không chạy tới hết.

| Trước | Bây giờ | Tệp |
| --- | --- | --- |
| Vô tận lặp mãi một sự kiện vì luôn bốc cùng một số ngẫu nhiên. Chuỗi sự kiện bị bỏ qua. | Vô tận rút từ mọi sự kiện không phải mua bán. Từ cấp 3 có thêm loại lớn và hiếm. Chuỗi sự kiện chạy lại. | [events.gd](../game/events.gd), [front.gd](../game/front.gd) |
| Yểm trợ tự gọi gần như luôn là không kích. | Chọn theo lúc cần: máu thấp thì quân y, hết giáp thì khiên, còn lại xoay vòng 16 kiểu, có cả xe và máy bay tiếp viện. Đường bị chặn thì gọi thứ khác. Vô tận cũng tự gọi. | [variety.gd](../game/variety.gd) (mới), [operation.gd](../game/operation.gd) |
| Tháp súng, drone, lính và zombie hồi sinh luôn là loại đầu tiên trong bảng. | Tháp và drone theo món gắn trên súng, lính xoay vòng, zombie hồi sinh theo hệ đã hạ nó. | [variety.gd](../game/variety.gd), [skills.gd](../game/skills.gd) |
| Mỗi lớp có hai nhánh chuyên môn, nhưng chiêu cuối luôn dùng nhánh đầu vì cây kỹ năng đã bỏ. | Nhánh tính theo các thẻ kỹ năng đã chọn. | [identity.gd](../game/identity.gd) |
| Sau khi thắng, phế liệu không mua được gì. | Trang ba lô có thêm cửa hàng và ghép súng. Nút báo khi có thẻ chờ chọn. | [post_bag.gd](../game/post_bag.gd), [post_desk.gd](../game/post_desk.gd) |
| Lịch sử lượt chơi không có nút vào. | Chạm bảng tưởng nhớ ở Căn cứ để mở. Mỗi lượt mới ghi lại năm món trên súng và các thẻ đã chọn. | [post_desk.gd](../game/post_desk.gd), [archive.gd](../game/archive.gd) |
| Thành tích không xem được, nhiều cái không thể đạt vì đòi hệ thống đã bỏ. | 30 huy hiệu có điều kiện mới, nằm trong Sổ sưu tập kèm cách đạt. | [honors.gd](../game/honors.gd) (mới), [codex.gd](../game/codex.gd) |
| Hai lớp mở bằng việc không làm được trong bốn khu: 6 sự kiện một lượt, giữ món nhiễm độc. | Đổi thành 3 sự kiện, và giữ súng sống tới cuối lượt. | [feats.gd](../game/feats.gd) |
| Vài ngoại hình đòi luật chiến dịch hoặc món nhiễm độc. | Đổi sang mức Ác mộng, kiểu kết hợp súng và món đã tìm thấy. Ai đã mở thì vẫn giữ. | [cosmetics.gd](../game/cosmetics.gd) |
| Red Mesa, Salt Strand và Vesper Hill hiện sai hệ khi chọn khu. | Lửa, băng, axit. | [bag.gd](../game/bag.gd) |

## Prompt 01 · Viễn chinh

| Mục | Trạng thái | Ghi chú và tệp |
| --- | --- | --- |
| 4–5 Vòng chơi, bốn khu | **Có** | Lục đồ, giữ trạm, hạ Alpha, chọn khu. [expedition.gd](../game/expedition.gd) |
| 5 Nhịp 20–30 phút | **Có** một phần | Phần giữa mỗi khu có tám kiểu khác nhau, bot đi 16–18 phút. Chưa đo với người. [rhythm.gd](../game/rhythm.gd) |
| 6 Bản đồ, chọn 1 trong 2 tuyến | **Có** | 33 khu, thẻ có biểu tượng hệ. [routes.gd](../game/routes.gd) |
| 6.3 Đổi thẻ tuyến | **Đã bỏ** | Không còn nút, màn hình giữa hai khu chỉ giữ thứ cần. |
| 7 Điểm khám phá | **Có** | Nhà, hòm, trạm, phòng kín, hộp đen. [front.gd](../game/front.gd), [annex.gd](../game/annex.gd) |
| 8, 10 Rút quân và giữ trạm | **Có** | Tự gọi hoặc bị ép khi hết giờ, hai đợt, nghỉ 22 giây, Alpha. [expedition.gd](../game/expedition.gd) |
| 9 Bầy đánh theo hướng | **Có** | 12 kiểu tấn công, có đánh vòng, đào hầm và chừa lối thoát. [tactics.gd](../game/tactics.gd) |
| 11–13 Sự kiện và hậu quả | **Có** | Mỗi khu một sự kiện, từ 59 loại, có sáu chuỗi quay lại ở khu sau. Xem chỗ trống 4. [encounters.gd](../game/encounters.gd) |
| 11.7 Người bán dạo | **Đã bỏ** | Chỉ mua ở màn hình giữa hai khu. |
| 14 Yểm trợ quân sự | **Có** | Tự đến từ khu 3, hoặc mọi khu sau khi đã thắng một lần. [variety.gd](../game/variety.gd) |
| 15 Làm lại từ đầu mỗi lượt | **Có** | Level và kinh nghiệm: **đã bỏ**. |
| 16.1, 17 Vật phẩm cộng dồn | **Đã bỏ** | Thay bằng đồ gắn súng. |
| 16.2 Trang bị | **Có** | Giáp, giày, ba lô. Ô phụ kiện: **đã bỏ**. [bag.gd](../game/bag.gd) |
| 16.3 Bộ phận zombie | **Có** | Gắn lên súng, thấy trên người zombie mang nó. |
| 16.4, 18 Phế liệu, nâng cấp | **Có** | Một cửa hàng. [post_bag.gd](../game/post_bag.gd) |
| 19–21 Lớp, đồng đội, chuyên môn | **Có** | Xem prompt 02. Cây kỹ năng: **đã bỏ**, thay bằng thẻ. |
| 22 Cộng hưởng | **Có** | Là 20 kiểu kết hợp súng và 6 phản ứng. Bảng cộng hưởng cũ **bị khuất**. [combo.gd](../game/combo.gd) |
| 23 Rủi ro và thưởng | **Có** | Ở lâu thì đợt sau lớn hơn. Hợp đồng tính cách ở trạm rút. Món nhiễm độc: **bị khuất**, chỉ người bán cũ có. [evac.gd](../game/evac.gd) |
| 24 Điều phối áp lực | **Có** | [threat.gd](../game/threat.gd), [events.gd](../game/events.gd), [omens.gd](../game/omens.gd) |
| 25 Thắng rồi ở lại | **Có** | Chiến thắng được ghi trước khi chọn. [operation.gd](../game/operation.gd) |
| 26 Tổng kết, chơi lại | **Có** | Trang kết quả và lịch sử. [post_front.gd](../game/post_front.gd), [archive.gd](../game/archive.gd) |

## Prompt 02 · Lớp và đồng đội

| Mục | Trạng thái | Ghi chú và tệp |
| --- | --- | --- |
| 5–20 Mười sáu lớp | **Có** | Mỗi lớp một nội tại gắn với súng, một kỹ năng, một chiêu cuối. [calling.gd](../game/calling.gd), [skills.gd](../game/skills.gd) |
| Súng riêng khi vào trận | **Đã bỏ** | Ai cũng bắt đầu với súng lục. Súng của lớp tìm được ở khu 1. |
| 21–22 Cây kỹ năng 192 nút | **Đã bỏ** | Các nút được dùng lại làm thẻ, trừ nút chỉ tăng sát thương súng. [talents.gd](../game/talents.gd) |
| Hai nhánh chuyên môn | **Có**, khó thấy | Nhánh nghiêng về phía các thẻ đã chọn, nhưng thẻ không ghi nó thuộc nhánh nào. [identity.gd](../game/identity.gd) |
| 23 Level lớp | **Đã bỏ** | |
| 24 Chiêu cuối | **Có** | Mở khi có 4 thẻ. |
| 26 Mười hai tháp súng | **Có** | Tám loại ra theo súng và thẻ. Khiên, sửa chữa, cứu thương và đẩy lùi tự đến khi cần: máu thấp, mất giáp, bị vây, máy hỏng. [variety.gd](../game/variety.gd) |
| 27 Mười bốn drone | **Có** | Tám loại ra theo súng. Khiên, sửa chữa, y tế, trinh sát và mẫu hạm tự đến khi cần. Xem [allies.md](progress/allies.md). |
| 28 Mười lính | **Có** | Xoay vòng đủ mười vai. |
| 29 Tám zombie phe mình | **Có** | Theo hệ đã hạ nó, theo tinh anh, theo dạng của súng và theo thẻ. |
| 30 Bốn lệnh cho đội | **Đã bỏ** | Đồng đội tự theo và tự đánh. |
| 31 Đồng đội hưởng đồ của bạn | **Có** | Hệ hoặc dạng của súng. [inherit.gd](../game/inherit.gd), [calling.gd](../game/calling.gd) |
| 33 Yểm trợ | **Có** | Xem prompt 01 mục 14. |
| 35 Mở lớp | **Có** | 35 tiền hoặc một việc làm được trong một lượt. [feats.gd](../game/feats.gd) |
| 36 Cân bằng 16 lớp | **Thiếu** | Mới có một lượt bot cho mỗi lớp, trước các thay đổi ngày 25/12. |

## Prompt 03 · Zombie, Alpha và sự kiện

| Mục | Trạng thái | Ghi chú và tệp |
| --- | --- | --- |
| 5–7 Tám mươi loại zombie | **Có** | Đều nằm trong bảng xuất hiện, thêm 20 loại mới. [catalog.gd](../game/catalog.gd), [threat.gd](../game/threat.gd), [breeds.gd](../game/breeds.gd) |
| 9–11 Chọn mục tiêu, dùng địa hình, nghe tiếng | **Có** | Súng to kéo zombie từ xa hơn. [instincts.gd](../game/instincts.gd), [targets.gd](../game/targets.gd) |
| 12 Giáp và điểm yếu | **Có** | Bắn mất tay chân, vỡ bộ phận Alpha. [reactions_body.gd](../game/reactions_body.gd), [specimens.gd](../game/specimens.gd) |
| 13 Lấy bộ phận | **Có** | Hạ con mang bộ phận. Ném bộ phận: **đã bỏ**. |
| 14–16 Ba mươi hai biến thể tinh anh | **Có** | Hai biến thể một con gặp từ khu 3 hoặc ở Ác mộng. [strains.gd](../game/strains.gd) |
| 17–19 Ngân sách và nhịp | **Có** | [threat.gd](../game/threat.gd), [tactics.gd](../game/tactics.gd) |
| 20–24 Hai mươi kiểu bầy | **Có** | Thêm hai kiểu mới. Kiểu 18 ở khu cuối, 19 ở Vô tận. |
| 25 Các pha rút quân | **Có** | |
| 26 Mười một dạng rút | **Có** | Trạm giữa và ba trạm phụ mỗi khu. [evac.gd](../game/evac.gd) |
| 28–33 Bốn mươi Alpha | **Có** | Thêm bốn. Loại Apex 36–38 từ khu 3. [alpha.gd](../game/alpha.gd), [titan_moves.gd](../game/titan_moves.gd) |
| 34–35 Lịch ra đòn, phối hợp với bầy | **Có** | [alpha_moves.gd](../game/alpha_moves.gd) |
| 36 Thưởng Alpha | **Có** | Một món gắn súng và một thẻ, vàng từ khu 2. |
| 37–41 Tám mươi sự kiện | **Có** | 59 loại ở lượt thường, 72 ở Vô tận. Xem chỗ trống 4. Người bán và chợ đen: **đã bỏ**. |
| 42 Người sống sót | **Có** | Cứu, dẫn đường, đi cùng một lúc. Cứu người có giá: **đã bỏ**. |
| 44 Bầy riêng từng vùng | **Có** | [tactics.gd](../game/tactics.gd), [haunt.gd](../game/haunt.gd) |
| 47–50 Vô tận, nhiều Alpha, Apex | **Có** | Hai Alpha cùng lúc từ cấp 5. |
| 53–54 Dễ đọc, âm thanh, bộ đàm | **Có** | Chưa ai nghe bằng tai. [audio.gd](../game/audio.gd) |
| 55–56 Hiệu năng | **Thiếu** | Chưa đo sau khi bản đồ rộng ra. Xem [perf.md](progress/perf.md). |
| 59 Công cụ thử trận | **Có** | Trường bắn. [encounter_lab.gd](../game/encounter_lab.gd) |
| 60 Sổ zombie | **Có** | [codex.gd](../game/codex.gd) |

## Prompt 04 · Ngoài trận và Vô tận

| Mục | Trạng thái | Ghi chú và tệp |
| --- | --- | --- |
| 2–4 Một chế độ, làm lại mỗi lượt | **Có** | Chế độ cũ chỉ còn để tiếp tục lượt đã lưu. |
| 5 Sở chỉ huy | **Có**, đã gọn | Bốn mục: lớp và ngoại hình, sổ sưu tập, trường bắn, cài đặt. [post_desk.gd](../game/post_desk.gd) |
| 6 Nhiều loại tiền | **Đã bỏ** | Còn một loại. Mẫu vật: xem chỗ trống 6. |
| 7–8 Thưởng và mở khóa | **Có** | |
| 9 Cấp thành thạo lớp | **Đã bỏ** | Mở theo số khu đã dọn. [mastery.gd](../game/mastery.gd) |
| 10 Chọn đồ khi vào trận | **Đã bỏ** | |
| 11–13 Nghiên cứu, bản vẽ, hướng loot | **Bị khuất** | Xem chỗ trống 6. [research.gd](../game/research.gd), [focus.gd](../game/focus.gd) |
| 14 Độ nguy hiểm 0–10 | **Có** ba mức | Xem chỗ trống 7. |
| 15 Hai mươi luật | **Có** 15 luật | Nằm trên thẻ chọn khu. [protocols.gd](../game/protocols.gd) |
| 16–20 Thắng, ở lại, cấp Vô tận | **Có** | [operation.gd](../game/operation.gd) |
| 21 Alpha kéo tới liên tục | **Có** | |
| 22–23 Quân bạn và can thiệp | **Có** | Vô tận có 15 loại xe và máy bay theo vòng. Trong bốn khu, chúng đến khi giữ trạm. [reinforcement.gd](../game/reinforcement.gd) |
| 24–26 Sự kiện trong Vô tận | **Có** | Vừa sửa lỗi lặp, chưa chạy. |
| 27 Mạnh lên trong Vô tận | **Thiếu** | Xem chỗ trống 5. |
| 28 Kinh tế Vô tận | **Có** | Vừa nối cửa hàng, chưa chạy. |
| 29 Rút khỏi Vô tận | **Có** | Gọi một lần, chờ 14 giây. |
| 31 Thành tích | **Có** | 30 huy hiệu trong sổ. Thử thách ngày: **đã bỏ**. |
| 32, 35 Dấu hoàn thành, kỷ lục | **Có** một phần | Có kỷ lục, chưa có trang dấu hoàn thành. |
| 33 Sổ sưu tập | **Có** tám trang | Kiểu kết hợp, đồ gắn, súng, zombie, Alpha, nơi chốn, hộp đen, huy hiệu. Các nhóm khác vẫn được ghi nhưng không hiện. |
| 34 Lịch sử | **Có** | 30 lượt. |
| 36 Trường bắn | **Có** | [drill.gd](../game/drill.gd) |
| 37 Nội dung bí mật | **Có** | Phòng kín, hộp đen. [hidden_tales.gd](../game/hidden_tales.gd) |
| 38 Ngoại hình | **Có** | [cosmetics.gd](../game/cosmetics.gd) |
| 39 Lưu | **Có** | Lưu khi tạm dừng, chuyển ứng dụng và thoát. |

## Prompt 05 · Thế giới

| Mục | Trạng thái | Ghi chú và tệp |
| --- | --- | --- |
| 5–7 Bản đồ rộng | **Có** | Đủ 33 khu. [area.gd](../game/area.gd) |
| 6 Sinh theo mã trận | **Có** | |
| 9 Tuyến đi | **Có** | |
| 10–13 Nhà, 40 loại, trạng thái | **Có** | Nhà bị chiếm, bịt ván, ngập, nhiễm độc, có lính, còn điện. [lots.gd](../game/lots.gd), [rooms.gd](../game/rooms.gd) |
| 14 Đồ nhìn thấy được | **Có** | Nhà có đồ gắn súng để lộ ánh sáng và vật dụng ngoài cửa. [clues.gd](../game/clues.gd) |
| 15–16 Phá hủy, 12 vật liệu | **Có** | [wreckage.gd](../game/wreckage.gd), [fixtures.gd](../game/fixtures.gd) |
| 17–20 Sáu mươi vật thể, điện, lửa, nước, hóa chất | **Có** | Hệ của súng cũng tác động lên chúng. [elements.gd](../game/elements.gd), [grid.gd](../game/grid.gd), [reactions.gd](../game/reactions.gd) |
| 21 Hai mươi bốn loại địa điểm | **Có** | [fixtures.gd](../game/fixtures.gd) |
| 22–26 Sự kiện | **Có** | Mỗi khu một sự kiện; việc làm ở khu trước quay lại ở khu sau. |
| 27–28 Quân tạm thời, 18 loại lính | **Có** | [squad.gd](../game/squad.gd) |
| 29–30 Xe và máy bay yểm trợ | **Có** | [reinforcement.gd](../game/reinforcement.gd), [gunship.gd](../game/gunship.gd) |
| 33–34 Khu vực, tiền tuyến | **Có**, khó thấy | Trạng thái từng góc bản đồ xem ở bản đồ khu. [front.gd](../game/front.gd) |
| 35–37 Điều phối, giới hạn cùng lúc | **Có** | |
| 40–41 Mười cảnh rút | **Có** | Trực thăng, xe, tàu, thuyền, hầm. [departure.gd](../game/departure.gd), [evac_craft.gd](../game/evac_craft.gd) |
| 42–47 Dawn Field và Vô tận | **Có** | |
| 48 Kể chuyện bằng cảnh | **Có** | |
| 49 Xe lái được, đường vòng | **Có** | [driving.gd](../game/driving.gd), [detour.gd](../game/detour.gd) |
| 52 Hiệu năng, ổn định | **Thiếu** | Lần đầu mở vùng rộng mất nhiều giây trên máy đang tải nặng. Xem [perf.md](progress/perf.md). |

## Prompt 06 và Plan-gameplay

| Mục | Trạng thái | Ghi chú và tệp |
| --- | --- | --- |
| Súng × hệ × dạng, 20 kiểu, 6 phản ứng | **Có** | [combo.gd](../game/combo.gd) |
| Siêu hệ, ghép hai khẩu | **Có** | Ghép từ sau khu 2, trên màn hình giữa hai khu. |
| Đồ gắn: nòng, thân, báng, dưới nòng, lựu đạn | **Có** | 36 món. [bag.gd](../game/bag.gd) |
| Bộ phận sống, Súng Sống, Súng Chuẩn | **Có** | |
| Sáu món vàng | **Có** | Từ Alpha khu 2 trở đi. |
| Sáu ba lô, đồ dư, tự chọn phế liệu, khóa món | **Có** | [post_bag.gd](../game/post_bag.gd) |
| Thẻ 1 trong 3 | **Có** | |
| Mười sáu nội tại theo lớp | **Có** | [calling.gd](../game/calling.gd) |
| Vào trận với súng lục, súng khó tìm | **Có** | Súng chính ra sau 50 giây, cách 36–64 mét. |
| Lựu đạn tự hồi, đạn không giới hạn | **Có** | |
| Chọn khu là chọn hệ | **Có** | |
| Chống xui, hạn mức đồ mỗi khu | **Có** | |
| Nhà tối có zombie ngủ, đi khẽ | **Có** | [haunt.gd](../game/haunt.gd) |
| Chiều tới đêm qua bốn khu | **Có** | [weather.gd](../game/weather.gd) |
| Kẻ săn đuổi, xác của chính bạn, bộ đàm dẫn đường, tưởng nhớ | **Có** | [pursuer.gd](../game/pursuer.gd) |
| Mở dần kỹ năng và yểm trợ | **Có** | Bỏ qua sau khi thắng một lần. |
| Ba mức khó | **Có** | |
| Chơi một tay | **Có** | Trong cài đặt điều khiển. [touch.gd](../game/touch.gd) |
| Chênh lệch giữa các kiểu dưới 40% | **Có** | 23% khi lấy trung bình bốn nhóm súng ([qa/combo_power.gd](../qa/combo_power.gd), 25/12). Riêng từng khẩu còn 31–86%. |
| Giữ 60 khung hình lúc 25 zombie | **Thiếu** | Chưa xác nhận được. Xem [look.md](progress/look.md). |

## Kết quả chạy thử từ trước

Không có kết quả nào ở đây được chạy lại ngày 25/12. Game đã đổi nhiều từ lúc đo.

### Ngày 24/12/2026, gameplay kết hợp súng

Nguồn: [progress/main.md](progress/main.md). Người chơi là bot, ngắm gần như không trượt.

- 16 lớp ở mức Chuẩn, mỗi lớp một lượt: thắng 15. Cộng thêm bốn lượt chạy lại: thắng 18 trên 20.
- Một lượt thắng dài 885–1.071 giây trong game.
- Mức Ác mộng, một mã trận: lớp Bắn tỉa thắng cả hai lần chạy, các lớp khác được thử đều gục ở khu 2.
- Thời gian hạ 24 zombie, kiểu chậm nhất chia kiểu nhanh nhất: 1,46 tới 2,22 tùy súng.
- Lần chạy đủ bộ lúc 14:45, trước khi đổi sang gameplay mới: 77 bài, đạt 76. Bài lỗi được sửa và chạy lại đạt.
- Chưa thử: iOS, điện thoại thật, pin và nhiệt, người chơi thật, người mù màu.

### Ngày 24/12/2026, bản thử Routes

Giữ nguyên nội dung cũ. Nhiều hệ thống trong đó đã bỏ theo prompt 06: lệnh cho đội, cây kỹ năng, đổi thẻ tuyến, nghiên cứu, XP. Câu "đã có" ở đây nói về bản lúc đó.

| Tệp và mục nghiệm thu | Đã có trong game | Việc cần làm trước khi nghiệm thu |
| --- | --- | --- |
| [01 · Viễn chinh, mục 30](master_prompt_01.md) | Bốn khu từ Black Pine tới Dawn Field, loot cộng dồn, chọn tuyến, sự kiện, bầy đánh theo hướng, gọi rút chủ động hoặc tự động, trùm và lựa chọn ở lại. | Đo thời lượng với người chơi thật. Kiểm tra cách chạy vòng và lợi thế khi chờ hết giờ. |
| [02 · Lớp và đồng đội, mục 37](master_prompt_02.md) | 16 lớp, 192 nút kỹ năng, 16 chiêu cuối, 44 cấu hình đơn vị thân thiện, bốn lệnh, 12 lệnh yểm trợ. | So sánh tỉ lệ thắng của từng nhánh ở nhiều cấp nguy hiểm. Kiểm tra đội đông trên điện thoại thật. |
| [03 · Địch và boss, mục 64](master_prompt_03.md) | 80 hồ sơ địch, 32 biến thể tinh anh, 20 kiểu bầy, 40 boss, 80 sự kiện, trạm rút trung tâm và 11 dạng hợp đồng. Đã thử 320 lần ra đòn qua ba pha của 40 boss. | 40 boss dùng chung 44 hành động. Kiểm tra khả năng đọc tín hiệu né khi nhiều đòn chồng nhau, đặc biệt với hai boss. |
| [04 · Tiến trình và Vô tận, mục 44](master_prompt_04.md) | Sở chỉ huy, thành thạo lớp, nghiên cứu, bản vẽ, sổ tay, lịch sử, thử trang bị, lưu chiến thắng trước khi ở lại chiến trường. | Đo tốc độ mở khóa, mức tiêu thụ bộ nhớ, pin và nhiệt độ qua nhiều giờ chơi thực. Còn mã tương thích cho các lượt cũ. |
| [05 · Chiến trường, mục 56](master_prompt_05.md) | 30 cấu hình khu vực trên 12 bố cục chính, 40 loại nội thất nhà phụ, 24 loại địa điểm, 60 đạo cụ, 12 vật liệu phá hủy, 10 cảnh rút. | Tăng khác biệt hình học giữa những khu dùng chung bố cục. Thử thêm seed, lối đi khi phá nhiều vị trí và tình huống chiến trường đông trên máy yếu. |

#### Chọn tuyến sau khi rút

![Hai lựa chọn có phần thưởng, điểm khám phá, nguy cơ và trùm khác nhau](../qa/hordefall-regional.png)

- Mỗi thẻ cho biết địa hình, bầy mở đầu, nguy cơ, một điểm khám phá, khả năng yểm trợ, món được cộng khi đến và nhóm súng ưu tiên. Độ nguy hiểm áp dụng cho cả lượt nên nằm ở đầu màn hình. [Bản tiếng Anh với cỡ chữ lớn](../qa/hordefall-regional-large.png).
- Trùm chưa có trong sổ tay hiện là **Chưa rõ**. Dấu sao cho biết hợp đồng mở khu cách ly có thể thay trùm. Luật hỗn loạn vẫn thay đổi bầy khi giao tranh.
- [Dữ liệu tuyến](../game/routes.gd) dùng cùng seed với khi vào khu. Ví dụ Mercy Clinic cho gel y tế và ưu tiên súng sinh học. Last Fill cho đạn bọc và ưu tiên súng lửa. Sau bước xét bản vẽ và sở thích cá nhân, súng đủ điều kiện còn 30% cơ hội được chọn từ nhóm của khu. Không giới hạn lớp.
- Đổi tuyến chỉ thay thẻ thứ hai, giữ nguyên chặng, tránh khu đã thăm và bố cục của thẻ thứ nhất. Việc xem hoặc đổi thẻ không tiêu thụ số ngẫu nhiên của trận đánh hay vật phẩm.

#### Lệnh đội hình và kinh tế trận đấu

- **Giữ vị trí** đặt [cờ](../qa/hordefall-orders-hold.png) trước vật cản. **Tập trung bắn** [đánh dấu địch](../qa/hordefall-orders-focus.png) theo hướng ngắm. Khi địch chết hoặc ra ngoài phạm vi, đội tìm lại mục tiêu trong tầm nhìn. **Gọi về** xóa dấu. Trên bàn phím nhấn T, trên điện thoại chạm nút lệnh đội.
- Địch do boss gọi, sinh từ ổ, tách từ tinh anh hoặc tiếp viện định kỳ cho sự kiện vẫn tính vào tổng số hạ. Chúng không cho XP, phế liệu, điểm, vật phẩm rơi hoặc tiến độ thành thạo súng. Mục tiêu săn có thưởng. Nhiệm vụ và hiệu ứng chiến đấu vẫn được xử lý. Xem [quy tắc theo nguồn](../game/threat.gd).
- Vào **Sở chỉ huy → Lịch sử → Nhật ký chiến đấu** để xem [số lần hạ không có thưởng, số đồng đội bị hạ và số lần gọi yểm trợ](../qa/hordefall-reward-history.png). Đơn vị rời trận do hết thời gian không tính là tổn thất.
- Lượt đang chơi từ phiên bản cũ giữ cách chọn bầy và thưởng cũ. Nguồn tiếp viện được lưu từ bản này. Những địch đã tồn tại trong điểm lưu cũ không có thông tin nguồn vẫn cho thưởng như trước. Lịch sử cũ không tự tạo số liệu mới.

#### Kiểm tra và giới hạn

Với Godot 4.7.2, các bài kiểm tra dùng hồ sơ QA riêng. Bộ mở rộng chạy 44 lượt trong quá trình phát triển. Sau đó đã chạy riêng bài viện binh và kiểm tra lại các phần liên quan khi sửa lệnh đội và giao diện. Không tính một bài kiểm tra đạt là bằng chứng mọi trận đều cân bằng.

| Kiểm tra | Kết quả |
| --- | --- |
| [Tuyến](../qa/routes.gd) | 100 seed ở mỗi chặng có hai lựa chọn. Đã vào đủ 28 điểm đến sau Black Pine, đối chiếu bầy, thưởng, địa điểm, yểm trợ và trùm. Kiểm tra quy tắc cũ và thông tin ẩn. |
| [Đồng đội](../qa/companions.gd) và [viện binh](../qa/reinforcements.gd) | Kiểm tra cờ trước tường, giữ dấu qua lưu đĩa, chọn lại khi mục tiêu chết, ngân sách triệu hồi, phần thưởng sau khi tải, đòn trùng, tách đôi, đơn vị hết hạn và lịch sử. |
| [Bản đồ](../qa/regions.gd) | Seed 7292 đi qua 30 cấu hình, 357 mặt tiền và 533 điểm. Các bài bố trí, phá hủy và vỡ từng mảng đều đạt. |
| [Vô tận](../qa/endless.gd) | Mô phỏng tăng tốc 7.200 giây, cấp 97, 198 boss, 130 đợt yểm trợ. Có hai boss cùng lúc, tải lại rồi rút thành công. Bộ nhớ tĩnh từ 146 MiB ở phút 15 đến 159 MiB ở phút 120. Script chủ động hạ địch. Sau thay đổi phần thưởng, bài 30 phút cũng đạt. |
| [Tải chiến đấu](../qa/pressure.gd) | 16 lớp, 960 bước mô phỏng. Đỉnh 26 địch và 8 đồng đội. Thời gian CPU p95 là 5,35 ms, cao nhất 35,51 ms trên máy phát triển. Chưa đo tốc độ khung hình trên điện thoại thật. |
| Bản cài | Windows EXE khởi động và thoát bình thường. APK debug cài trên giả lập 1920×864, chọn Drone Operator, bỏ qua phim, [ra lệnh và bắn](../qa/hordefall-orders-android.png). Không thấy lỗi Godot trong nhật ký phiên này. Chưa thử iOS hoặc thiết bị thật. |

##### Nhịp trận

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
