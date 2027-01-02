# Kế hoạch polish theo game mẫu (2027-01-03)

Dựa trên [SO_SANH_GAME_MAU.md](SO_SANH_GAME_MAU.md). Không đổi luật chơi, cân bằng, giá.

## Cách làm học được

| Phát hiện | Nguồn | Việc trong game này |
| --- | --- | --- |
| Chỉ chỉnh sáng tối là đủ tách nhân vật khỏi nền; nhưng chỗ nào cũng tương phản thì không chỗ nào nổi | [gamedeveloper.com](https://gamedeveloper.com/design/how-to-reduce-visual-confusion-in-your-game) | Bóng trong và ngắn hơn, máu khô dịu đi, rồi mới thêm vòng sáng cho tướng |
| Giữ nền trong một khoảng xám cố định, chỉ nhân vật và địch được vượt ra | [Unity, Tempest Tower](https://unity.com/blog/half-past-yellow-creating-enemy-visuals-tempest-tower) | Đo phần trăm vùng gần đen trong ảnh, mục tiêu dưới 5% |
| Nhìn từ trên xuống thì hình dáng khó đọc, phát sáng giúp địch tách ra | [Cryptark](https://gamedeveloper.com/design/game-design-deep-dive-visualizing-i-cryptark-s-i-2d-sci-fi-world) | Vòng dưới chân tướng, vòng đỏ dưới mục tiêu |
| Chớp nòng, khựng hình, địch lùi, dấu vết ở lại, máy quay giật ngược | [bản dựng lại The Art of Screenshake](https://dkliao.itch.io/the-art-of-screenshake-recreation/devlog/451576/quick-breakdown-of-all-the-effects) | Đã có gần đủ. Thiếu: đổi súng kích phản ứng phải là khoảnh khắc lớn nhất |
| `Light3D.shadow_opacity` làm bóng trong hơn | [tài liệu Godot](https://docs.godotengine.org/en/stable/tutorials/3d/lights_and_shadows.html) | Dùng trực tiếp, không tốn hiệu năng |

## Việc, theo thứ tự

| # | Việc | Xong khi |
| --- | --- | --- |
| 1 | Khói không che tướng; xe cao tự đục lỗ quanh tướng | Ảnh `fight`, `hive`, `blade` thấy rõ tướng |
| 2 | Máy quay giữ trùm trong khung; thử 3 khoảng cách và góc | Ảnh `boss`, `heli`: trùm trọn người; bảng 3 phương án |
| 3 | Bóng và ánh sáng; thử 3 phương án | Vùng gần đen dưới 5% ở `fight`, `swap`, `end` |
| 4 | Máu khô dịu đi sau vài giây | Trong ảnh thu nhỏ, máu không còn là thứ nổi nhất |
| 5 | Vòng dưới chân tướng, thanh máu trên đầu, vòng đỏ dưới mục tiêu; thử 3 phương án | Ảnh thu 90 điểm đen trắng vẫn chỉ ra được tướng |
| 6 | Đổi súng kích phản ứng thành khoảnh khắc lớn: màu hệ, sóng lan, tên phản ứng | Màu rực ở `swap` từ 0,2% lên trên 4% |
| 7 | Rung điện thoại, có nút tắt | Có ở: phản ứng, trúng đòn, chiêu cuối, hạ trùm |
| 8 | HUD: tiến độ thành thanh ở đỉnh, chữ mục tiêu to hơn | Chữ trong trận không nhỏ hơn 32 (3% bề ngang) |
| 9 | Cú chốt cuối ải và màn kết quả | Ảnh `end`, `result` có cao trào và quà rõ |
| 10 | Kiểm tra: 24 ải, menu, Android, số đo khung hình | 0 lỗi mới, khung hình không chậm quá 10% |
