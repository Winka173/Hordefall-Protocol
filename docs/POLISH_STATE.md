# Trạng thái polish

Kế hoạch: [KE_HOACH_POLISH.md](KE_HOACH_POLISH.md). So sánh: [SO_SANH_GAME_MAU.md](SO_SANH_GAME_MAU.md).

Chụp lại ảnh: `sh /f/HordefallAssets/qa/moments.sh <nhãn> [thời điểm,...]`, ảnh ra `F:\HordefallAssets\qa\mo_<nhãn>.jpg`. Ảnh trước khi sửa: `F:\HordefallAssets\qa\keep\mo_before_*.png`.

## Đã làm

- Việc 1 đến 5: khói mỏng đi trước nhân vật, xe lớn đục lỗ quanh nhân vật, máy quay giữ trọn trùm, bóng ngắn và nhạt hơn, máu khô dần, vòng chân và thanh máu trên đầu. Đã thử 3 phương án: `F:\HordefallAssets\qa\mo_thu1.jpg`. Chọn máy quay 11,5 m / 52 độ vì lùi 12,5 m làm nhân vật nhỏ; bóng 0,5 và nắng cao 1,9 vì vùng tối giảm mạnh mà vẫn còn bóng.
- Bỏ dấu đỏ dưới mục tiêu: AGENTS.md ghi "không vòng tròn mục tiêu".
- Việc 6: sóng hai màu của hai hệ vừa kết hợp, tên phản ứng gộp thành một chữ lớn có số đếm.
- Việc 7: rung máy, có nút tắt trong Cài đặt. Chưa thử trên máy thật.
- Việc 8 và 9: chữ mục tiêu 34, thanh tiến độ dày gấp đôi, màn thắng giữ nhân vật lớn trong khung, dọn quái quanh nhân vật, vàng rơi.
- Lỗi cũ đã sửa: số sát thương, mũi tên và dấu trên đầu lệch chỗ trên màn hình không rộng đúng 1080 (`hud.gd::to_screen` nhân tỉ lệ hai lần).
- Việc 10: 24 ải mẫu 23 thắng, 0 lỗi mã. Ải 80 chạy xen kẽ 12 lượt mỗi bản: mới thắng 3, cũ thắng 2, nên độ khó không đổi. Máy ảo Android, cùng thời điểm: cũ 25,7, mới 26,1 khung hình/giây. Bảng so: `F:\HordefallAssets\ref\bang_sau.jpg`, clip: `F:\HordefallAssets\video\polish-sau.mp4`.

## Số đo ảnh (trước → sau)

| Thời điểm | Vùng tối | Màu đậm |
|---|---|---|
| fight | 9,8 % → 0,6 % | 0,9 % → 1,8 % |
| swap | 6,7 % → 1,4 % | 0,2 % → 7,7 % |
| blade | 5,2 % → 0,9 % | 0,2 % → 0,1 % |
| end | 15,6 % → 6,2 % (chưa đạt mức dưới 5 %) | 0,4 % → 0,6 % |

## Còn lại

- Chưa thử trên điện thoại thật (rung, tốc độ), chưa nghe âm thanh bằng tai, chưa có người chơi tay.
- Xe bồn lớn vẫn chiếm nhiều khung hình ở vài ải; màn chính còn tối hơn game mẫu.
- Ải 80 khó với máy tự chơi (khoảng 1/4 đến 1/5 lượt thắng ở cấp 80): để dành cho đợt cân bằng.
