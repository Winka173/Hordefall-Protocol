# HP đã mất trong Viễn chinh

Vào **Sở chỉ huy → Lịch sử → Sát thương → HP đã mất**. Bảng xếp theo lượng HP bị trừ trong cả lượt, mỗi trang tối đa năm nguồn. Màu cam đánh dấu boss, màu vàng chỉ địch thường và tinh anh theo loại gốc. Màu xám dành cho sát thương môi trường hoặc nguồn chưa xác định. Tỷ lệ trên từng trang đều tính theo tổng của cả lượt.

![Bảng HP đã mất trên giả lập Android 1920 × 864](../qa/hordefall-incoming-android.png)

Trong tình huống thử, The Butcher gây 12 HP khi đánh trúng và 3 HP do chảy máu. Fire Carrier gây 8 HP lúc tấn công và 6 HP từ lửa. Đòn cuối của Walker ở trang hai chỉ tính 2 HP vì đó là lượng máu còn lại. Sáu nguồn cộng lại đúng 58 HP. Đồng hồ hiện 0 giây do bài thử gọi trực tiếp từng đòn và từng bước mô phỏng.

## Cách ghi nhận

Game tính HP thực mất do đòn đánh sau các bước kiểm tra lướt, miễn thương, giảm sát thương và giáp. Độ bền xe cùng chi phí dùng HP để mua vật phẩm nằm ngoài bảng. Khi nhiều địch làm mới cùng một vết thương, game ghi các nhịp chảy máu tiếp theo cho kẻ vừa gây vết thương.

Đạn máu đang bay, axit, cảnh báo đòn đánh, lửa, vết thương và thùng sắp nổ giữ mã nguồn khi lưu. Nếu lượt cũ chỉ lưu tổng HP, phần chưa truy được ghi là **Chưa rõ nguồn**. Nếu hiệu ứng cũ tiếp tục gây sát thương, game có thể xác định loại đòn nhưng thiếu mã kẻ tấn công.

## Báo cáo thử nghiệm cục bộ

Chạy từ thư mục gốc với đường dẫn hồ sơ thử đã kết thúc ít nhất một lượt.

```powershell
godot --headless --path game --script ../qa/playtest_report.gd -- "C:\QA\player.cfg"
```

- `incoming` phân loại HP theo mã trong sổ tay, chẳng hạn `enemy.32` và `boss.2`. Các khóa `other.*` giữ loại sát thương khi thiếu mã địch.
- `injuries` nhóm cùng lượng HP theo loại đòn. `contact` giữ thống kê tiếp xúc cũ. Không cộng ba bảng với nhau.
- `untracked_hp` là lượng HP đã trừ mà hồ sơ cũ chỉ lưu trong tổng. Báo cáo đọc tệp được chỉ định và không gửi dữ liệu ra mạng.

## Kiểm tra

Bổ sung [bài thử lưu và tải lại](../qa/incoming.gd) vào [bộ kiểm tra](../qa/check.ps1) cho [mục 61 của master prompt 03](master_prompt_03.md). Đã chạy bộ mở rộng, thử riêng đòn của các biến thể, nổ dây chuyền, lưu cũ, sát thương sau khi địch chết và đòn kết liễu. Đã mở bản Windows và dùng hồ sơ thử trên giả lập Android để chạm chuyển trang, quay vòng và trở lại bảng vũ khí. Chưa thử trên điện thoại thật hay iOS.

Bảng này tổng hợp cả lượt. Mục 209 trong [RotGun-300](../RotGun-300.md) còn cần phần tóm tắt các đòn gần nhất khi chết.
