# Ánh sáng, không khí và mặt đất

Học cách làm của các game cùng góc nhìn, so với RotGun, rồi sửa. Ngày 24/12/2026.

## Nguyên tắc rút ra

| Nguyên tắc | Nguồn | Áp dụng |
|---|---|---|
| Dựa trên ánh sáng vật lý và chỉ lệch khỏi thực tế khi hợp với game. Nhiều bóng đổ. Phát sáng dành cho vật tương tác được | [Diablo IV, phần đồ họa](https://news.blizzard.com/en-gb/article/23964183/iv) | Bóng đổ lấy màu trời, không phải màu nắng bị làm tối |
| Bớt màu môi trường để nhân vật nổi. Tối viền để mắt nhìn vào giữa. Hơi nước, khói và đường ướt giữ cảnh đêm đọc được | [Left 4 Dead, Jason Mitchell](https://www.gamedeveloper.com/pc/migs-valve-s-mitchell-on-creating-i-left-4-dead-i-s-filmic-visual-style) | Tối viền theo giờ: ngày nhẹ, đêm rõ |
| Mỗi vùng và mỗi giờ có một bộ thông số riêng, chuyển mượt. Sương vừa tạo không khí vừa che chỗ chưa thấy | [V Rising, Unity](https://unity.com/resources/stunlock-studios-v-rising) | 14 sắc vùng nhân với 11 mốc giờ |
| Ánh sáng che giấu nhiều ngang với soi rõ | [Darkwood](https://gamedeveloper.com/design/how-i-darkwood-i-s-visibility-mechanics-create-a-new-kind-of-horror) | Đêm sâu tối hơn chập tối, đèn pin và đèn đường tạo hình |
| Mặt đất có chi tiết nhưng chênh sáng tối nhỏ. Mọi thứ đều tương phản thì không gì nổi | [Reducing Visual Confusion](https://gamedeveloper.com/design/how-to-reduce-visual-confusion-in-your-game) | Mảng phẳng, mép cắt gọn, không loang |
| Bảng màu hẹp dễ nhớ (đỏ và đen) | [Ruiner, PC Gamer](https://www.pcgamer.com/the-cyberpunk-art-of-benedykt-szneider-gave-ruiner-a-brutal-beauty) | Mỗi vùng một sắc chính |

Chưa tìm được bài gốc của nhóm Hades và The Ascent nói cụ thể về tương phản nhân vật với nền, nên không trích.

## Trước khi sửa, xếp theo mức nặng

1. Mặt đất loang như mây. Bóng mây làm sáng tối chênh hơn hai lần trên từng mảng 10 m, thêm lớp sương xám ban ngày.
2. Bê tông, nhựa, sỏi, đất và lá thông gần giống nhau, mép nhòe.
3. Chiều và chạng vạng gần như một, chập tối và đêm sâu cũng vậy. Các vùng chung một màu.
4. Đèn đường yếu, soi cỏ ra màu xám.
5. Bụi chân bị vùng chống khói quanh nhân vật che mất.

## Đã đổi

- **ground.gdshader**: bê tông tấm lớn có khe và gờ sáng, gạch lát, đá cuội, thép có đinh, nhựa có miếng vá và vết nứt, sỏi, đất nện, bùn đọng nước, lá thông, luống rau. Sàn cứng có bó vỉa, nền mềm có mép răng cưa. Mã `BALLAST` tự chia theo màu của khu, bảng ở dưới. Bản đồ khung 2–5 giữ bố cục, chỉ đổi cách vẽ.
- **weather.gd**: nắng gắt hơn, chạng vạng cam với bóng chàm, chập tối còn ánh trăng, đêm sâu tối hơn. Bảng `GRADE` và `CAST` cho màu từng vùng.
- **low_mist.gdshader**: ngày quang gần như không sương, đêm sương nằm ở rìa ảnh.
- **air.gd, air_puff.gdshader**: đèn đường và cửa sổ sáng hơn, trả lại màu thật của nền. Vệt nắng chỉ có khi mặt trời thấp. Bụi chân thấy được, thân nhân vật vẫn trống.
- **ambience.gd**: bụi, tiếng bước chân và vết đạn theo đúng loại nền của bản đồ mới (`floor_of`).

### Chọn màu cho nền `BALLAST`

| Màu của khu | Ra nền |
|---|---|
| Xanh lá bằng hoặc hơn đỏ | luống rau, cỏ dài |
| Độ đậm dưới 24% | sỏi |
| Sáng dưới 34% | bùn |
| Sáng 34–44% | lá thông, rễ |
| Sáng trên 44% | đất nện |

Khu `GRASS` nhuộm cỏ một nửa theo màu của khu.

## Số đo từ ảnh

Bản đồ 8, trước khi tinh chỉnh lần cuối. Số là độ sáng so với nền ngay quanh người.

| Giờ | Nhân vật | Zombie, con ở giữa |
|---|---|---|
| 15:54 | 99% | 133% |
| 18:06 | 102% | 126% |
| 20:06 | 153% | 172% |
| 22:36 | 173% | 194% |

Ban ngày nhân vật nổi nhờ màu cam và viền kem, chưa nhờ độ sáng. Sau số đo này đã giảm ánh đèn pin ban ngày trên nền, chưa đo lại.

Ảnh: `qa/light-before-12.png`, `qa/light-after-12.png`, `qa/light-after-8.png`, `qa/light-after-1.png`. Mỗi ảnh gồm chiều, chạng vạng, chập tối, đêm sâu.

## Còn thiếu

Xem docs/progress/light.md.
