# Sự kiện ngẫu nhiên và nhịp chơi

Học nguyên tắc từ các game khác rồi sửa phần sự kiện của RotGun. Ngày 24/12/2026. Chỉ lấy ý, không lấy tên, hình hay mã. **Phần lớn mã dưới đây đã viết nhưng chưa chạy test** (máy đang được giữ nhẹ), xem mục cuối.

## Nguyên tắc rút ra

| Nguyên tắc | Nguồn | Áp dụng |
|---|---|---|
| Nhịp đi theo vòng: dồn lên, đỉnh, nghỉ. Đỉnh ngắn, quãng nghỉ có thật | [Left 4 Dead 2, Director Scripts](https://developer.valvesoftware.com/wiki/Left_4_Dead_2/Scripting/Director_Scripts), [PaceMaker](https://arxiv.org/pdf/2408.15001) | `omens.gd` đo căng thẳng. Sau đỉnh có 16–24 giây không ai tới thêm |
| Ở lại càng lâu càng khó, nên người chơi tự cân nhắc đi hay ở | [Risk of Rain 2, Directors](https://riskofrain2.wiki.gg/wiki/Directors) | Mỗi nấc thời gian: đợt vây đông thêm 17%, tiếng hú từ nhiều phía, một con mang đồ tốt |
| Kẻ săn được định vị bằng tai trước khi thấy | [Dying Light](https://dyinglightgame.com/news/beauty-by-day-horror-by-night), [Mr. X, PC Gamer](https://www.pcgamer.com/resident-evil-2s-director-talks-mr-xs-ai-scary-footsteps-and-the-dmx-mod) | Lưỡi thép kéo lê trên đường, to dần khi lại gần |
| Có thước đo áp lực. Áp lực đầy thì kẻ săn phải lui | [Alien: Isolation](https://www.gamedeveloper.com/design/the-perfect-organism-the-ai-of-alien-isolation) | Kẻ săn đuổi chém một nhát rồi lui, đau nặng thì bỏ chạy |
| Nỗi sợ đến từ tiếng động và thứ chưa thấy, không phải giật mình liên tục | [Darkwood](https://blog.eu.playstation.com/2019/05/01/darkwood-is-a-ps4-survival-horror-that-favours-creepy-atmosphere-over-cheap-jump-scares/) | Có bất ngờ vô hại (đàn quạ), không loại nào lặp trong một vùng |
| Việc phụ nằm ngay trên đường, ai muốn thì ghé | [Deep Rock Galactic, Machine Events](https://deeprockgalactic.wiki.gg/wiki/Machine_Events) | Sự kiện nằm chờ cách 19–43 m, đi vào là bắt đầu, bỏ qua không mất gì |

Vài nguồn chỉ đọc được phần trích trong kết quả tìm kiếm, không phải toàn bài.

## Trước khi sửa

1. 80 sự kiện bốc gần như ngang nhau. Nhiều cái trùng việc "hạ N con", tám cái là mua bán, trái luật "không thương nhân trên bản đồ".
2. Sự kiện tự chạy ngay khi vào vùng và báo bằng chữ. Không thấy gì từ xa.
3. Không có bất ngờ nhỏ, không có quãng nghỉ có chủ đích.
4. Kẻ săn đuổi đã duyệt nhưng chưa có.
5. Ở lại lâu chỉ thêm 5 con mỗi nấc, khó nhận ra.
6. Nhà giữ linh kiện súng giống mọi nhà khác.

## Xếp hạng 80 sự kiện

Số trong ngoặc là mã sự kiện. Các sự kiện bị bỏ chỉ rời khỏi danh sách của lượt chơi có balô, vẫn còn cho bản lưu cũ.

- **Nhóm tốt nhất, dùng hệ của súng (10):** sửa bệ máy (6), sửa drone (12), thay cầu chì (54), khoá van xăng (56), trung hoà vũng độc (57), cắt điện (60), tắt máy (61), đóng cửa xả (62), mở trụ nước (63), hạ thanh điều khiển (65). Súng đúng hệ làm nhanh gấp đôi.
- **Tốt, việc riêng dễ hiểu (17):** cứu lính (1, 2, 4), cứu dân kẹt (66), dẫn dân (67), hộ tống xe (8), chốt chặn (10), giữ nhà (39), đánh cùng thiết giáp (14), giữ trực thăng (19), lục xác máy bay (21), đào hòm (42), chạy khỏi nhà sập (59), hai bàn điều khiển (64), hầm quân nhu (77), chặn bầy di cư (29), con sổng chuồng (31).
- **Khá, giữ để đổi vị (8):** bắn tỉa (7), hòm tiếp tế (16), gọi trực thăng (17), gọi không kích (18), đốt ổ (30), bầy bọc giáp (35), kẻ gào (36), phá nguồn lây (78).
- **Bỏ vì là mua bán hoặc phải đọc (8):** 43, 44, 45, 47, 48, 49, 52, 70.
- **Bỏ vì nhạt hoặc trùng (37):** 0, 3, 5, 9, 11, 13, 15, 20, 22–28, 32–34, 37, 38, 40, 41, 46, 50, 51, 53, 55, 58, 68, 69, 71–76, 79.

## Đã đổi

- **Chọn sự kiện:** hợp địa hình nặng gấp mười lần không hợp, đúng hệ của vùng thêm 1,7 lần, trùng loại việc với lần trước còn 0,12. Mỗi vùng một sự kiện.
- **Thấy từ xa:** pháo sáng, khói màu, tia điện, hơi nước, khói độc hoặc quạ. Tới gần 21 m thì sự kiện thức dậy. Không nút, không chữ dài. Phần thưởng rơi ra đất.
- **Chín bất ngờ nhỏ** (`omens.gd`): quạ bay, còi xe, người chạy trốn, pháo sáng cuối cùng, cột điện đổ, phục kích trong xe hỏng (có khi là cả ổ chuột), kẻ xách can lửa, chó săn hú gọi nhau, đàn dơi. Mỗi vùng tối đa 3–4 lần, cách nhau 26–40 giây, chỉ khi đang yên. Chó, chuột, dơi chỉ có ở vùng chúng sinh sống.
- **Kẻ săn đuổi** (`pursuer.gd`, `pursuer_rig.gd`): từ vùng 3. Tám giây báo trước bằng tiếng gọi, quạ, xác và vệt máu. Nó lượn ở rìa khung hình, chém một nhát rồi lui. Mất nửa máu thì chạy, lần sau thêm giáp rồi thêm gai. Hạ hẳn thì rơi linh kiện hiếm. Trạng thái nằm trong bản lưu.
- **Ở lại lâu:** nấc một có con mang linh kiện, nấc hai có con vác bao đồ. Linh kiện trong nhà tăng một bậc nếu vùng cho ghép.
- **Nhà giữ linh kiện** (`clues.gd`): ánh sáng ở cửa, đồ chất trước hiên và khói trên mái mang màu của hệ.

## Còn lại

- Chưa chạy: `qa/events_mix.gd` và toàn bộ các test liên quan. Chưa đo tốc độ khung hình.
- Nhịp nghỉ, máu của kẻ săn đuổi và giá trị phần thưởng là số ước lượng, cần chơi thử.
