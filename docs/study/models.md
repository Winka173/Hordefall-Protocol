# Học từ game khác: nhân vật, zombie, Alpha, đạo cụ

Cập nhật 24/12/2026. Phạm vi: hình dáng nhìn từ camera chơi thật, nơi một mét chỉ khoảng 38 điểm ảnh và một người cao khoảng 60 điểm ảnh.

## Nguyên tắc rút ra

1. **Bóng dáng đọc trước, chi tiết đọc sau.** Valve dựng nhân vật từ bóng dáng, người chơi phải nhận ra ngay lần nhìn đầu. ([Valve 2008](https://cdn.fastly.steamstatic.com/apps/valve/2008/MIGS08_ConnectingVisualsToGameplay.pdf), [Game Developer](https://gamedeveloper.com/art/in-depth-how-valve-makes-art-to-enhance-gameplay))
2. **Mỗi loài đặc biệt phóng đại đúng một chỗ.** Left 4 Dead 2: Charger phình một bên tay, Spitter có miệng rộng và axit sáng, Jockey nhỏ, gù, tay rất to. Zombie thường khác nhau nhờ quần áo và nghề. ([Game Developer](https://gamedeveloper.com/business/the-unique-creatures-and-characters-of-left-4-dead-2))
3. **Dựng cho camera của game trước.** Diablo 4 dùng khối lớn hơn, bớt chi tiết và chừa một màu nhấn. ([Blizzard](https://news.blizzard.com/en-us/article/23665024/diablo-iv-quarterly-updatejune-2021))
4. **Chân tối, đầu sáng, nhìn từ trên biết đang quay hướng nào.** Theo hướng dẫn nhân vật Dota 2, mới đọc phần trích trong kết quả tìm kiếm. ([Steam](https://help.steampowered.com/faqs/view/0688-7692-4D5A-1935))
5. **Tư thế lấy đà phải kể trước đòn đánh.** Một bài phân tích Dark Souls 3 đo tín hiệu cộng đòn tối thiểu 340 ms, tư thế kết thúc giữ ít nhất 170 ms. ([Game Developer](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3))
6. **Phản ứng trúng đạn đổi theo hướng và trạng thái.** ([Game Developer](https://gamedeveloper.com/programming/the-role-of-animations-in-hit-effects))
7. **Đạo cụ kể chuyện bằng cụm nhỏ, tự hiểu được.** ([Game Developer](https://gamedeveloper.com/design/environmental-storytelling))

Killing Floor 2 ([Kotaku](https://kotaku.com/the-people-trying-to-make-the-goriest-video-game-ever-1697101145)) và V Rising ([Capsule Computers](https://www.capsulecomputers.com.au/?p=314936)) được dùng làm tham khảo thêm. Chưa tìm được nguồn đủ tốt cho Hades, Alien Shooter và Death Road to Canada.

## Trước khi sửa

- Zombie thường và nhiều loài đặc biệt dùng chung một thân hình khối.
- Tinh anh khó phân biệt với zombie thường.
- Alpha 0–39 gần như cùng một thân màu cam, chỉ khác phần vai.
- Các lớp Assault, Demolitionist, Scavenger và Gambler đều ngả cam.

## Đã thay đổi

| Nhóm | Thay đổi | File |
|---|---|---|
| Zombie thường | Walker giữ vai đám đông. Shambler trùm áo choàng, gập người. Crawler hở sống lưng, kéo lê ruột. Civilian mang ba lô, túi chợ hoặc đàn. Worker bị ống thép xuyên người. Soldier đeo ba lô cao và súng. Police đeo khiên sau lưng, tay giơ cao. Prisoner mặc đồ cam, còng tay, thế đấm. Dormant mọc rêu và cây. Starved trơ xương sườn | `rags.gd`, `forms.gd` |
| Loài đặc biệt | Các loài 10–79 có tỉ lệ thân và tư thế riêng, phần lớn có thêm một khối nhận diện | `forms.gd`, `growths.gd` |
| Tinh anh | 32 kiểu mào, cao hơn đám đông 17% | `forms.gd`, `rags.gd` |
| Alpha 0–39 | Thân, đầu, tay và khối nhận diện riêng. Lắc người khi bị bắn dồn | `alpha_forms.gd`, `reactions_body.gd` |
| Lớp nhân vật | Demolitionist nâu sẫm, Scavenger màu cát, Gambler xanh lục | `attire.gd` |
| Đồ gắn | Mắt có mí và tròng hổ phách thay cho quả cầu trắng. Boomstick và Torch to hơn | `trappings.gd`, `combo_look.gd` |
| Tàu, thuyền | Tàu có khoang thật, cửa và bánh. Thuyền tuần tra dựng lại | `evac_craft.gd` |
| Đạo cụ | Bao cát, rào, cột đèn và lốp xe có vài biến thể kể chuyện, chỉ từ bố cục 6. Bố cục 2–5 giữ nguyên | `scenery.gd` |

Khối nhận diện của zombie thay cho đồ và mũ cũ nên không cố ý thêm lượt vẽ. Chưa có số đo trước và sau để khẳng định chi phí.

## Còn lại

- Xem `docs/progress/models.md` để biết phần đã xem ảnh và phần chưa. Chưa bài kiểm tra nào được chạy.
- Đòn đánh của zombie thường vẫn dùng chung một động tác vung tay.
- Zombie thường mới có một bộ trang phục cho mỗi nghề.
