# Bước 8: nhìn, cảm giác trúng đạn, tiếng (24/12/2026)

Ảnh: qa/look-combos-{before,after}-day.png, qa/look-combos-after-night.png, qa/look-react-{before,after}-day.png, qa/look-arms-{before,after}-day.png, qa/look-alive-after-day.png, qa/look-hits-after-day.png.
Chụp lại: `qa.sh -w look` (qa/look.gd). QA_LOOK = combos, react, arms, hits, loud, cost. QA_HOUR = day, night.

## Quy ước hình

- Hệ là chất liệu: lửa là lưỡi lửa, điện là tia gãy khúc, băng là tinh thể, axit là giọt có viền tối. Dạng là đường nét: nảy là vòng cung cao, lan chạy từ con này sang con kia, xuyên là một vệt dài, nổ là vành tỏa từ tâm, tách là chùm tia.
- game/combo_shape.gdshader vẽ tất cả trong một lô. Nó có thân đặc và viền tối nên vẫn rõ trên nền sáng ban ngày. Trước đây chỉ cộng sáng nên màu bị nhạt.
- Vũng: mép tròn, viền sáng rồi viền tối, có giọt bắn. Gai băng là một lô chung.
- 6 phản ứng nằm trong `event()` của combo_look.gd. Mỗi cái có hình và tiếng riêng.
- Zombie đang cháy còn thấy quần áo (remains.gdshader), không thành khối đen.

## Trên súng

- Đồ gắn vẽ to hơn 1,45 lần theo bề ngang nòng (`FAT`). Súng Sống: thịt bọc, gân sáng, răng ở nòng, một con mắt chớp, phập phồng. Súng Chuẩn: tấm trắng, một vạch sáng. Súng ghép: nòng thứ hai dài tới đầu nòng.

## Trúng đạn

- Mức giật tối thiểu 0,34 (trước 0,18), súng nặng ít nhất 0,74. Mất tay chân để lại mỏm đỏ có xương, máu và tiếng. Alpha không giật.

## Tiếng

- 22 mẫu mới (qa/bake_sounds.gd, hàm `elements`). Cả bầy trúng cùng lúc chỉ ra một tiếng: cách nhau 60 ms, cùng hệ cách nhau 140 ms.
- Đo ở đầu ra với 25 zombie (`QA_LOOK=loud`): súng thường -13,6 dB, năm kiểu kết hợp từ -17,1 đến -15,4 dB, nhiều nhất 30 tiếng cùng lúc. Sáu phản ứng từ -22,5 đến -20,2 dB.
- Chưa ai nghe bằng tai.

## Hiệu năng (cửa sổ, máy đang chạy nhiều phiên khác)

- `QA_LOOK=cost`, 25 zombie: khung giữa 9–10 ms ở vài lượt lúc máy rảnh, 14–19 ms lúc máy bận, có lúc 25–60 ms khi CPU bị chiếm hết. Súng thường trong cùng lượt cũng chậm theo. Chưa xác nhận được 60 khung hình ổn định, cần đo lại khi máy trống.
- qa/combos_live.gd: 37–76 khung hình lúc khá nhất, bầy chỉ tới 3–15 con nên có lượt báo "horde did not come".
- `kindle()` trong feel.gd vẽ trước các shader lửa, băng, kiểu kết hợp để phát bắn cháy đầu tiên khỏi khựng. Chưa đo được mức lợi.
- Phần vẽ kiểu kết hợp 0,15–0,8 ms mỗi khung, mức đồ họa thấp còn khoảng một nửa. Càng nhiều hiệu ứng thì mỗi hiệu ứng mới càng ít mảnh (`share()`).

## Còn thiếu

- qa/feel.gd báo "places [car]": bản đồ dùng trong bài kiểm tra không còn cửa nhà và hàng rào để zombie chui ra. Cần xem lại sau khi xong phần area_*.
- Chưa đo trên điện thoại, chưa nghe bằng tai.
- Đã sửa 25/12: nhặt đồ có gọi `sound.found()`, món đồ bay vào tay (qa/touch-pickup.png); mắt trên mũ không còn cháy trắng (qa/touch-eye.png).
