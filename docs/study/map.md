# Bố trí bản đồ: quy tắc rút từ các game khác

Dùng cho mọi `area_*.gd`. **[N]** là điều nguồn nói. **[T]** là con số tự tính từ camera, tốc độ và thời gian chơi của game này. Nguồn hiếm khi cho số đo, nên phần lớn con số là [T] và có thể chỉnh sau khi chơi thử.

## Chủ dự án đã chốt (24/12)

1. **Nền theo công năng.** Bệnh viện, công an, trường, văn phòng, cửa hàng, nhà máy, căn cứ đứng trên bê tông hoặc gạch: tấm có khe, bó vỉa, ô đỗ, mũi tên, vạch xe cấp cứu, rãnh nước. Mỗi vùng có từ 4 loại nền khác hẳn, ngăn nhau bằng một mép thật.
2. **Lô nào cũng có ranh và lối vào** hợp với nó, thủng vài chỗ để luôn còn từ hai lối.
3. **Nhà đúng nghề, đúng tuổi.** Nhà hiện đại: tường bê tông, mái bằng, kính, mái đón, biển sáng. Dùng `area_modern.gd`, xem `modern-kit.md`.
4. **Mỗi khu một ý mạnh** kể được trong một câu.
5. **Bản đồ 300–340 × 260–300 m, 6–8 khu**, đi hết từ đầu này sang đầu kia mất 75–95 giây. Rộng thêm là thêm chỗ đáng tới, không phải thêm cỏ.
6. **Mỗi bản đồ một tính cách**: thành phố hiện đại, ngoại ô, công nghiệp và quân sự, thị trấn ven đường, hoặc nông thôn. Bản đồ nông thôn có tối đa một lô hiện đại, đứng trên nền bê tông riêng sau hàng rào riêng.

## Số đo gốc của game

- Chạy 5,2 m/s. Bản đồ rộng 320 m mất khoảng 62 giây theo đường thẳng, 75–95 giây theo đường đi.
- Khung hình 16:9 thấy khoảng 33 × 29 m mặt đất: 16 m sang mỗi bên, 14 m lên và xuống. Điện thoại 20:9 thấy khoảng 42 m ngang.
- Camera nhìn từ phía nam, chếch 40°. Vật cao *h* ở phía nam người chơi còn thấy đỉnh khi cách 14 + 1,2*h* m. Ở phía bắc, chỉ thấy khi chân vật vào khung.
- Có 240–330 giây khám phá, trạm phát mở sau 75–90 giây. Trừ thời gian đánh và lục đồ, người chơi ghé được khoảng 8–12 chỗ mỗi màn, tức chỉ 3–4 trong 6–8 khu. Vì vậy từ điểm xuất phát phải chọn được hướng, và khu nào cũng phải đủ hay để đi một mình. Địch của đợt thủ vào từ cách khoảng 25 m.

## Quy tắc

**1. Nhịp điểm đáng ghé.** Các game thế giới mở để 35–63 giây giữa hai điểm (người chơi tự đo), bài hướng dẫn khuyên 60–120 giây [N1, N2]. Màn ở đây chỉ 4–5 phút nên phải dày hơn [T]:
- Điểm nhỏ (cửa nhà, thùng đồ, cảnh kể chuyện): cách nhau **4–7 giây, 20–35 m**. Từ một điểm luôn thấy dấu hiệu của điểm kế.
- Chỗ đáng đi tới (cảnh lớn, nhà lớn, mốc phụ): cách nhau **12–15 giây, 60–80 m**. Giữa hai chỗ là một đoạn lặng.
- Từ điểm xuất phát: nhà vào được đầu tiên trong **5–8 giây**, có ít nhất 3 hướng để chọn.
- Xen kẽ loại điểm. Không đặt ba nhà cùng kiểu liền nhau. Chỗ xa đường phải có thưởng hoặc cảnh đáng xem.

**2. Đất trống 55–65%** [T]. Nhà và vật cản lớn 12–18%, đường 12–16%, phần còn lại là bụi, vật nhỏ. Mỗi khu có **một khoảng trống liền từ 18 × 18 m** để lùi và bắn. Đất trống phải có nền riêng (vết bánh xe, luống, tuyết xéo, vạch sân), không để trơn: Foxhole từng phải làm lại vùng có "đất trống không có gì" và "đường không dẫn tới đâu" [N3]. Không quá **8 giây (40 m)** chạy mà chẳng gặp gì.

**3. Mốc nhìn.** Darkwood không chỉ rõ người chơi đang ở đâu, họ phải nhớ mốc [N4]. Kevin Lynch: mốc, đường, rìa, nút giao, khu [N5].
- Một mốc chính cho cả vùng, cao **12–20 m**, đặt ở nửa **nam** hoặc giữa để đỉnh lọt khung từ xa. Mốc 16 m ở phía nam lọt khung từ 33 m. Mỗi khu có một mốc phụ cao 5–9 m, hình bóng khác hẳn nhau.
- Mốc nằm ở ngã ba, cuối đường hoặc chỗ đường cong, không ở giữa bãi trống.
- Nơi không thấy mốc thì chỉ bằng thứ kéo dài: đường ray, dây cáp, ống, vệt máu, hàng cột, dòng nước.
- Thử: xem ảnh camera chơi ở 10 chỗ bất kỳ, che chữ. Phải nói đúng tên khu ở ít nhất 8 chỗ.

**4. Vòng, không ngõ cụt.** Cho nhiều đường tới cùng một chỗ và mỗi lượt mở, đóng đường khác nhau [N6].
- Một vòng lớn 80–110 giây, mỗi khu một vòng nhỏ **10–18 giây**. Mỗi khu có từ 3 lối vào.
- Ngõ cụt dài tối đa 4 giây (20 m) và phải có thưởng ở cuối.
- Khoảng cách ngã ba: 40–70 m.

**5. Chỗ thắt.** Vật chắn buộc đi vòng như hố hoặc xe đỗ ngang [N6].
- Rộng **3,5–5 m**, dài tối đa 8 m, 1–2 chỗ mỗi ranh giới lớn. Hẹp hơn 2,5 m thì đồng đội kẹt.
- Luôn có lối thứ hai cách không quá 8 giây. Hai đầu chỗ thắt phải thoáng 10 m để thấy trước.

**6. Sân thủ quanh trạm phát.** Left 4 Dead giữ người chơi ở một chỗ phải đánh, tránh chỗ quá dễ thủ, và cho thời gian chuẩn bị trước [N6]. Hades: cảnh không che đòn đánh [N7].
- Lòng sân trống **bán kính 9–12 m**, địch thấy được từ 14 m. Có 4–7 vật chắn thấp (cao 1–1,3 m, dài 2–4 m) cách tâm 5–9 m, giữa chúng hở từ 3 m.
- 3–5 lối vào ở các hướng khác nhau, không góc nào thủ được mọi phía.
- Không đặt vật cao hơn 3 m trong 8 m phía **nam** của tâm vì nó che nhân vật.
- Một vật nguy hiểm dùng được (bình, vũng, tủ điện) ở mép sân, không ở tâm.

**7. Ánh sáng và màu dẫn đường.** Người chơi đi về chỗ sáng. Đường tối cần một đèn ở xa làm đích, đèn xe bỏ lại là cớ tốt [N6, N8].
- Đèn ấm chỉ ở chỗ **đáng tới**: cửa có đồ, ngã ba, lối thoát. Cách nhau 20–30 m theo đường, mỗi khung hình 1–3 vũng sáng. Trong phòng trống để tối.
- Khoảng một phần ba đèn đường còn sáng. Mỗi khu có một nhiệt màu, không dùng bốn màu hệ cho đèn thường.
- Nền bạc màu để bóng người nổi [N8]. Theo `docs/Color-guide.md`: mặt đất lệch sáng tối tại chỗ dưới 6%.

**8. Mật độ vật dụng.** Trong một khung hình [T]: 2–4 khối lớn, 6–10 vật vừa, 15–25 vật nhỏ. Gom **70% vật nhỏ thành cụm 3–6 món** sát tường, hàng rào, xe, để giữa sân trống. Mỗi cụm kể một việc. Cây cao không đứng sát phía nam của lối đi.

**9. Ranh giới khu.** Người chơi phải biết mình sang khu khác trong 2 giây. Đổi ít nhất **3 trong 5 thứ**: màu nền, kiểu nền, loại nhà, vật dụng, ánh sáng. Nền chuyển mềm trong 3–6 m, hoặc cắt bằng rìa thật (tường, mương, đường ray, bờ dốc) có 2–3 cửa. 6–8 khu, mỗi khu 70–110 m, một khu là "nghỉ mắt" ít nhà.

**10. Thị trấn tin được** (Project Zomboid, đường chia nhiều cấp như Foxhole [N3]). Ba cấp đường: trục 8 m, phố 6 m, lối 3–4 m. Nhà lùi 4–7 m từ mép đường, cách nhau 3–8 m không đều, mặt tiền ra đường. Công năng đi theo cụm: nhà thuốc gần bệnh viện, kho gần ray. Rìa bản đồ là thứ có lý do: rừng, nước, vách, hàng rào.

## Xem lại hai vùng đã có

Dựa trên `qa/dock-turned.png`, `qa/pine-over.png` và ảnh camera chơi. Chưa chạy thử lại.

**Dry Dock.** Đạt: hình bờ biển riêng, tám khu, vòng đường, mốc tàu và cần trục. Nên sửa:
1. Vùng trống quanh Harbour Square và đầu Yard Ring chỉ là nền xám, quá 8 giây không có gì. Thêm vạch bãi đỗ, ray cần trục cũ, hai cụm xe buýt tản cư.
2. Ba khu bê tông (Square, Berths, North Quay) khác nhau quá ít khi nhìn gần: ảnh ngày 1 và 4 gần như một chỗ. Cho mỗi khu một màu vạch sơn và một loại vật riêng.
3. Tám cụm mái container giống nhau ở phía nam. Đổ vài cái, mở một lối xuyên 4 m.
4. Các bến dài là ngõ cụt 8–15 giây. Nối đầu bến giữa với boong tàu bằng cầu ván để thành vòng.
5. Nhà container lẻ ở góc đông nam nằm ngoài vùng chơi nhưng trông vào được. Kéo hàng rào hoặc làm tối.
6. Cây tây bắc và bãi cỏ sau hàng rào không có lý do để tới. Đặt một thùng đồ hoặc thu hẹp.

**Black Pine.** Đạt: suối làm rìa thật với bốn chỗ qua, mỗi khu một chức năng, đất trống tốt. Nên sửa:
1. Mốc chính (lò đốt mùn cưa) ở tây bắc nên từ nam không thấy sớm. Thêm mốc cao ở nửa nam: tháp nước hoặc silo của nông trại cao 12–15 m.
2. Rừng ngoài cùng là một dải dày đều. Khoét 3–4 vịnh sâu 8–12 m, để vài cây lẻ và gốc cụt ở mép.
3. Bãi giữa suối và Ranger Road (quanh 45, –20) ít thứ đáng ghé. Thêm xe tải gỗ lật hoặc chòi săn.
4. Đường và nền cỏ mịn như nhau ở cả sáu khu khi nhìn gần. Trải mùn cưa vàng ở xưởng, rơm ở nông trại, lá thông dưới cây cho rõ hơn.
5. Suối thắt đều một bề rộng. Mở rộng một chỗ thành vũng, thêm bãi sỏi ở chỗ lội để thấy lối qua.
6. Đèn đêm: bốn chỗ qua suối cần mỗi chỗ một đèn, vì đó là nơi phải tìm thấy khi chạy.

## Nguồn

- N1 [Đo thời gian giữa các điểm, diễn đàn](https://resetera.com/threads/40-second-rule-of-open-world-games.142132) (người chơi tự đo, không chính thức)
- N2 [Nhịp thế giới mở](https://www.strayspark.studio/blog/open-world-design-pacing-player-freedom)
- N3 Foxhole [devblog 71](https://www.foxholegame.com/post/devblog-71), [devblog 83](https://www.foxholegame.com/post/devblog-83)
- N4 [Darkwood, PlayStation Blog](https://blog.eu.playstation.com/2019/05/01/darkwood-is-a-ps4-survival-horror-that-favours-creepy-atmosphere-over-cheap-jump-scares/)
- N5 [Brian Upton về Lynch](https://gamedeveloper.com/game-platforms/post-gdc-i-rainbow-six-i-s-upton-talks-landscaping-game-worlds)
- N6 [Hướng dẫn làm màn Left 4 Dead 2](https://www.worldofleveldesign.com/categories/left4dead2_mapping/l4d2-visual-gameplay-reference-guide-campaign-design.php) (tác giả ngoài Valve)
- N7 [Supergiant trả lời về Hades](https://lr.us.psf.lt/r/NintendoSwitch/comments/ixri6b/we_are_supergiant_games_creators_of_hades_pyre/g68ec1o) (đọc qua kết quả tìm kiếm)
- N8 [Valve về hình ảnh Left 4 Dead](https://www.gamedeveloper.com/pc/migs-valve-s-mitchell-on-creating-i-left-4-dead-i-s-filmic-visual-style)

N1, N3 (devblog 83), N4, N5 và N7 mới đọc qua trích đoạn kết quả tìm kiếm, chưa mở toàn bài. Không tìm được tài liệu của nhà phát triển về bố trí bản đồ Diablo 4, V Rising, Helldivers 2 và Project Zomboid. Các quy tắc không ghi [N] là suy luận riêng, không phải lời của các game đó.
