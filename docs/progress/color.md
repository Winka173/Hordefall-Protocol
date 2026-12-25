# Màu: ai nổi, ai chìm (24/12/2026)

Làm theo docs/Color-guide.md. Ảnh: qa/color-before.png, qa/color-after.png. Đo lại: `qa.sh -w color` (qa/color.gd, biến QA_TAG, QA_MAPS, QA_FIGHT).

## Đã đổi

- **Mặt đất** (ground.gdshader): hai màu phẳng thành mảng lớn mép mềm, hạt giấy còn khoảng một phần tư, tuyết và tro bị chặn độ sáng để không át zombie.
- **Vật liệu chung** (art/paint.gdshaderinc, hàm `settle`): nhà, xe, cây, máy móc bị chặn độ đậm và độ sáng. Màu xe `coat` cũng đi qua hàm này.
- **Zombie** (materials.gd `actor` thêm vai trò 1 thân, 2 chân, 3 bộ phận mọc thêm): thân trên sáng và nhạt, chân tối, bộ phận đặc biệt giữ màu đậm. Ban đêm có viền xanh nhạt và tự sáng nhẹ (`paint_glow`).
- **Nhân vật** (art/wear.gdshader, wardrobe.gd): viền kem `HALO` chỉ người chơi có, thân trên sáng hơn, chân tối. Đồng đội nhuộm xanh ngọc (`clan`).
- **Ánh sáng** (weather.gd bảng DAY, `plain`): bóng ban ngày nhạt hơn, chạng vạng bớt đỏ nâu, đêm sáng hơn một chút. Biến chung mới `sky_dark` trong project.godot.
- **Máu** (gore.gdshader, air_ground.gdshader, main.gd): đỏ sẫm, tối theo trời đêm.
- **Đòn sắp đánh của địch** (telegraph.gd `DANGER`): mọi vệt sắp trúng đều đỏ hồng `ff2f4e`. Vũng lửa, axit giữ màu hệ, chỉ mép đỏ hồng.
- **Kỹ năng** (combo_look.gd): chỉ đổi giá trị TINT, HOT và màu vũng.

## Số đo (bản đồ 0, L là độ sáng ảnh xám)

| | Trước | Sau |
|---|---|---|
| Ngày: zombie so với nền, con tối nhất (trừ con bị xe che) | 103% | 149% |
| Chạng vạng: số con tối hơn nền trên 12 | 8 | 0 |
| Đêm: con tối nhất so với nền | 45% | 163% |
| Độ sáng V thân zombie ngày / chạng vạng / đêm | 59 / 32 / 24 | 67 / 48 / 41 |
| Nhân vật V ngày / chạng vạng / đêm | 55 / 35 / 28 | 73 / 63 / 54 |
| Hạt cỏ (lệch chuẩn trong ô 20 px) | 4,4 | 2,6 |

Đã đo thêm bản đồ 1, 2, 3, 4, 6, 12, 15, 16, 17, 21, 28.

## Còn thiếu

- Đã sửa 25/12: xác zombie tối dần theo ba bậc sau khi ngã (qa/touch-dead.png); nhân vật ban ngày sáng hơn 10% và đậm màu hơn 14% (qa/touch-eye.png); bóng mây trên cỏ nhạt hơn; tuyết hạ độ sáng.
- Chưa đo lại các số V, S bằng qa/color.gd sau khi sửa. Chưa chụp lại vùng tuyết. Chưa đo trên điện thoại thật.
