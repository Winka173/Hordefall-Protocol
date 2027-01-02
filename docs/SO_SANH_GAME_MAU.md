# So sánh với game mẫu (2027-01-03)

Ghi chú nguồn: **[ảnh]** nhìn thấy trong ảnh đã lưu, **[nguồn]** đọc ở trang có link, **[chung]** hiểu biết chung chưa kiểm.
Ảnh game khác chỉ để học, nằm ngoài repo ở `F:\HordefallAssets\ref`, không đưa vào game và không đưa lên git.
Bảng ảnh: `F:\HordefallAssets\ref\bang_truoc.jpg` (trái: game mẫu, phải: game này trước khi sửa).

## 1. Game này

- **10 giây:** kéo ngón để đi, súng tự bắn; thấy nhiều con dính hệ thì bấm đổi súng để nổ phản ứng. **Một ván:** 1 đến 3 phút, một nhiệm vụ (diệt, trụ, đốt ổ kén, hộ tống...), chọn vài thẻ, trụ chờ trực thăng. **Một buổi:** vài ải, nâng súng và tướng, trùm tuần, vô tận.
- Màn dọc, 3D nhìn chéo 50 độ, Android, Godot 4.7 (GL Compatibility), tranh vẽ tay nét viền đậm, hậu tận thế.
- **Chủ dự án đã chốt, không lật lại:** lõi súng × hệ × dạng; một tay, một nút đổi súng; màn dọc; đánh trên bản đồ cũ phá được nhà; có máu; khói nổ đen; không battle pass, thẻ tháng, mùa; cân bằng để sau.

## 2. Chọn game mẫu

| Game | Vòng chơi | Góc nhìn | Nền tảng | Hình | Cảm giác | Kết luận |
| --- | --- | --- | --- | --- | --- | --- |
| **Zombie Waves** | 5 | 5 | 5 | 4 | 4 | **Mẫu chính.** Zombie, một tay, tự ngắm, 3D nhìn chéo, màn dọc, App Store 4,7 sao với 44 nghìn lượt ([nguồn](https://apps.apple.com/us/app/id6443760593)) |
| **Mighty DOOM** | 4 | 4 | 5 | 4 | 4 | Phụ: nhận ra ta và địch, báo đòn. Được khen nhịp nhanh ([nguồn](https://en.wikipedia.com/wiki/Mighty_Doom)) |
| **Archero 2** | 4 | 4 | 5 | 5 | 4 | Phụ: màu sắc, thanh máu trên đầu, HUD gọn |
| **Survivor.io** | 4 | 3 | 5 | 3 | 4 | Phụ: bầy đông mà vẫn đọc được |
| Zombero | 4 | 4 | 5 | 3 | 3 | Loại: cùng kiểu Mighty DOOM, hình đơn giản hơn |
| Zombie State | 3 | 2 | 5 | 4 | 4 | Loại: nhìn từ vai, hai tay ([nguồn](https://m-s-y.com/en/app/review/zombie-state-survival/)) |
| Pickle Pete | 4 | 4 | 5 | 3 | 4 | Loại: có lăn né, nút kỹ năng |

Điểm là đánh giá của tôi từ ảnh và mô tả, thang 5.

## 3. Ảnh

- Zombie Waves: 17 ảnh gameplay (5 từ App Store, 12 khung hình từ bốn video công khai). Mighty DOOM 5, Archero 2 5 khung hình, Survivor.io 3 ảnh gameplay trong 5 ảnh cửa hàng (đều có chữ quảng cáo đè lên, chưa đủ 4 ảnh sạch).
- Game này: 14 khoảnh khắc cố định, 1080 × 2220, chụp bằng một lệnh: `sh /f/HordefallAssets/qa/moments.sh <tên> [khoảnh khắc,...]` (mã: `mobile/qa/moments.gd`).

## 4. Đánh giá

| Mặt | Game mẫu | Game này | Hậu quả | Mức |
| --- | --- | --- | --- | --- |
| **Đọc hình: tìm ta** | Quầng sáng trắng xanh dưới chân (Zombie Waves), vòng xanh và thanh máu trên đầu (Mighty DOOM, Archero 2) [ảnh] | Không có gì. Áo ô liu trên đường xám tím; thu nhỏ đen trắng thì **không tìm ra tướng ở cả 5 ảnh** | Mất dấu mình khi đông, chết không hiểu vì sao | **Nặng** |
| **Ánh sáng, bóng** | Bóng ngắn, trong; vùng gần đen 1 đến 2% ở trận thường [đo] | Bóng đen đặc, dài gấp 2 đến 3 lần thân người; vùng gần đen tới 10 đến 16% | Bóng lẫn với zombie, ảnh nặng nề | **Nặng** |
| **Thứ nổi hơn mức cần** | Nền một tông nhạt; màu rực chỉ ở hiệu ứng, đồ nhặt, số [ảnh] | Hàng trăm vết máu đỏ đậm là thứ nổi nhất; đường có ô vá viền đen | Mắt bị kéo khỏi trận đấu | **Nặng** |
| **Che khuất** | Vật cản thấp, không che nhân vật [ảnh] | Xe bồn cao che nửa màn hình và che tướng; khói đen trùm lên tướng sau mỗi ổ kén | Không thấy để né | **Nặng** |
| **Góc máy khi đánh trùm** | Trùm luôn ở giữa phần trên [ảnh] | Trùm đứng lệch thì bị cắt mất nửa người ở mép | Không thấy đòn sắp ra | **Nặng** |
| Góc máy thường | Cao hơn, thấy rộng hơn; người chiếm khoảng 4 đến 5% chiều cao [đo bằng mắt] | Người 6,1 đến 6,7%, thấy ngang 10,8 m | Địch hiện ra muộn; đổi lại nhân vật đẹp và rõ | Vừa |
| Rung máy | Chưa đo được từ video | Lệch giữa các khung 0 đến 3 mm, không rung giật khi đứng yên | Tốt | Không |
| Phân biệt địch | Mục tiêu có vòng đỏ (Mighty DOOM) [ảnh] | Không biết súng đang bắn con nào | Khó chủ động | Vừa |
| Hiệu ứng cao trào | Màu rực chiếm 8,5% hình lúc đông, 14% lúc đánh trùm [đo] | 0,2% ở ảnh đổi súng, dù phản ứng là lõi game | Đổi súng đúng lúc mà không đã mắt | **Nặng** |
| Phản hồi chạm | [chung] game cùng loại có rung máy khi trúng và khi nhận thưởng | Có hình, tiếng, khựng hình; **không có rung** | Thiếu cảm giác tay | Vừa |
| HUD trong trận | Số to, ít chữ, tiến độ là một thanh chạy ngang đỉnh màn hình [ảnh] | Mục tiêu chữ 28 (bằng 2,6% bề ngang), nằm trong ô mờ nhỏ ở góc | Không nhớ mình đang làm gì | Vừa |
| Màn kết quả | Huy hiệu lớn, tia sáng, quà hiện riêng [ảnh] | Chữ lớn, ba sao có lý do, quà là chữ nhỏ trên nền tối | Thắng mà nhạt | Vừa |
| Khoảnh khắc cuối | Đồng hồ về 0, hiện chiến thắng ngay | Giống vậy; bầy zombie đứng đó, không có cú chốt | Thiếu cao trào | Vừa |
| Animation | Đơn giản [ảnh] | 29 clip tướng, nhiều kiểu chết, lấy đà và vung nguyên người | **Hơn mẫu** | Giữ |
| Nhân vật, môi trường | Ít chi tiết | Nét vẽ riêng, nhà phá được, mỗi vùng một cảnh | **Hơn mẫu** | Giữ |
| Màn chính | Nhân vật giữa, một nút lớn | Giống, nhận diện riêng rõ, tối hơn | Ổn | Nhẹ |
| Âm thanh | Chưa nghe | Có tiếng riêng từng súng, nhạc theo trận; **chưa ai nghe bằng tai** | Chưa kiểm | ? |
| Kỹ thuật | Chưa đo | Máy tính: 5,5 đến 9 ms một khung, 205 đến 307 lệnh vẽ. Máy ảo Android: 37 hình/giây, ải đầu khoảng 30 giây | Tải lâu | Vừa |

**Giữ, không biến thành bản sao:** nét vẽ viền đậm, hậu tận thế; phá nhà; ba sao có lý do; nút đổi súng lớn; nhân vật to hơn mẫu một chút vì ta có ít địch hơn nhưng chi tiết hơn.

**Chưa kiểm:** nhịp va chạm của game mẫu (chỉ có ảnh tĩnh), âm thanh hai bên, độ trễ chạm, điện thoại thật.
