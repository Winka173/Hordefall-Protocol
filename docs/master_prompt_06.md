# MASTER PROMPT 10: Gameplay kết hợp súng

Người dùng duyệt ngày 24/12/2026 và cho làm liên tục tới hết các bước.

Chi tiết và thứ tự làm nằm ở [Plan-gameplay.md](Plan-gameplay.md). File này ghi điều đã chốt, điều được tự do, và phần sáng tạo thêm.

## 1. Thứ tự ưu tiên

Yêu cầu mới nhất của người dùng, rồi file này, rồi Plan-gameplay.md, rồi các prompt 01–05. Những phần sau của prompt cũ **không còn hiệu lực**:

| Prompt cũ | Thay bằng |
|---|---|
| 01 mục 15, 02 mục 23: level, EXP | Không có level. Thẻ đến từ Alpha và sự kiện |
| 02: cây kỹ năng 12 ô | Thẻ chọn 1 trong 3 |
| 01 mục 16.1, 17: vật phẩm bị động cộng dồn | Đồ gắn súng 3 ô |
| 01 mục 16.2: ô phụ kiện | Ba lô |
| 04 mục 9: cấp thành thạo lớp | Mở theo số khu đã dọn |
| 04: nhiều loại tiền ngoài trận | Một loại |
| Mỗi lớp vào trận với súng riêng | Mọi lớp chỉ có súng lục, súng của lớp tìm được ở khu 1 |

Các phần khác của prompt 01–05 (bản đồ, zombie, Alpha, Horde, sự kiện, Sở chỉ huy) vẫn giữ, miễn không làm game phức tạp hơn.

## 2. Người dùng đã chốt, không tự đổi

1. Gameplay chính là **kết hợp súng**: điện bắn lan, lửa nảy, axit đủ kiểu.
2. Gameplay **tuyệt đối đơn giản**. Giao diện chỉ hiện thứ cần.
3. Vào trận chậm, chỉ có súng lục. Súng khó tìm. Zombie trâu hơn. Chỗ có súng cho chọn 1 trong 2–3 khẩu.
4. Tự gắn bộ phận zombie lên súng. Đồ có độ hiếm, zombie mạnh rớt thứ khác.
5. Ba lô nhiều loại. Cái đầu mang 1 súng lục và 1 súng chính, cái sau mang nhiều súng và đồ khác.
6. Người chơi tự chọn món nào thành phế liệu.
7. Lựu đạn tự hồi theo thời gian. Đạn không giới hạn.
8. Không level, không vòng tròn mục tiêu.
9. Bản đồ rộng, nhiều khu khác nhau, không phải hình chữ nhật. Camera xa.
10. Custom súng (duyệt 24/12/2026): ghép hai khẩu thành một, bộ phận zombie còn sống, Súng Sống và Súng Chuẩn, ô dưới nòng tự đánh khi zombie áp sát, lựu đạn có ô gắn riêng, cộng dồn cùng hệ, tên và hình tự ghép. Không làm phần tùy chỉnh lúc kích hoạt.
11. Phụ kiện rớt hiếm. Khu đầu chỉ vài món, tránh mạnh quá nhanh quá sớm.
12. Những thứ trong mục "Không làm" của Plan-gameplay.md.

## 3. Được tự do sáng tạo

Người dùng giao phần còn lại cho agent tự quyết để ra gameplay chất lượng: con số, tên gọi, hiệu ứng, âm thanh, hoạt ảnh, thẻ, đồ vàng, cách zombie phản ứng, bố trí màn chơi, nhịp trận.

Cách dùng quyền này:

- Tự quyết và làm, không hỏi từng chi tiết. Ghi lại lựa chọn và lý do trong docs/progress/main.md.
- Ý mới phải phục vụ việc kết hợp súng, hoặc làm game dễ hiểu hơn. Không đạt một trong hai thì bỏ.
- Thêm một thứ thì tìm một thứ để cắt.
- Làm bản thử nhỏ trước, xem bằng ảnh và chơi thử, rồi mới nhân rộng. Không vui thì sửa hoặc bỏ, đừng giữ vì đã lỡ làm.
- Vẫn phải hỏi khi: đổi điều ở mục 2, xóa tiến độ của người chơi, commit hoặc phát hành.
- Cho người dùng xem ở ba mốc: bản thử Trường bắn, lượt chơi hoàn chỉnh đầu tiên, Dry Dock trong game.

## 4. Phần sáng tạo khởi đầu

Do phiên chính đề xuất trong phạm vi mục 3. Được chỉnh sau khi chơi thử.

### Tên 20 kiểu kết hợp

| | Nảy | Lan | Xuyên | Nổ | Tách |
|---|---|---|---|---|---|
| Lửa | Đốm Nhảy | Cháy Rừng | Vệt Lửa | Cầu Lửa | Tàn Hoa |
| Điện | Sét Nảy | Bão Điện | Dây Cao Thế | Bóng Sét | Nhánh Sét |
| Băng | Mảnh Nảy | Mùa Đông | Hàng Băng | Vỡ Vụn | Gai Sương |
| Axit | Giọt Nảy | Dịch Bệnh | Vết Rạch | Đầm Axit | Mưa Axit |

### Sáu món vàng

| Món | Ô | Tác dụng |
|---|---|---|
| Não Alpha | Nòng | Lửa và điện cùng lúc |
| Tuyến Kép | Nòng | Axit và băng cùng lúc |
| Hàm Alpha | Thân | Xuyên rồi nổ ở con cuối |
| Xúc Tu | Thân | Nảy, và mỗi lần nảy thì lan |
| Tim Đôi | Báng | Mỗi phản ứng hồi một ít máu |
| Mắt Bầy Đàn | Báng | Chí mạng kích hoạt phản ứng ngay |

### Mỗi lớp một cách kết hợp

Nội tại của lớp gắn với trụ cột. Một câu là hiểu.

| Lớp | Nội tại |
|---|---|
| Assault | Vừa đổi súng xong, phản ứng mạnh hơn trong 3 giây |
| Engineer | Tháp súng bắn cùng hệ với súng đang cầm |
| Drone Operator | Drone bắn cùng dạng với súng đang cầm |
| Commander | Đồng đội bắn cùng hệ với bạn |
| Juggernaut | Bị đánh thì phát hệ đang cầm ra xung quanh |
| Mutant | Bộ phận zombie mạnh hơn một bậc |
| Sniper | Trúng con đầy máu thì dạng kích hoạt hai lần |
| Demolitionist | Lựu đạn mang hệ của súng đang cầm |
| Medic | Phản ứng hồi máu cho cả đội |
| Berserker | Càng ít máu, hệ càng mạnh |
| Necromancer | Zombie hồi sinh mang hệ đã hạ nó |
| Alchemist | Phản ứng để lại vũng trên đất |
| Phantom | Lướt xuyên địch truyền hệ đang cầm |
| Technomancer | Điện luôn đi thêm một con |
| Scavenger | Đồ hiếm rớt nhiều hơn |
| Gambler | Mỗi lần nạp đạn đổi sang một hệ ngẫu nhiên |

### Bản đồ tham gia kết hợp

Người chơi nhìn là đoán được, không cần chữ: nước dẫn điện và đóng băng được, xăng bắt lửa, bồn hóa chất vỡ thành vũng axit, lửa gặp nước thành hơi. Mỗi vùng nghiêng về một hệ: cảng là nước và điện, trạm xăng là lửa, bệnh viện và phòng thí nghiệm là axit, vùng tuyết là băng.

### Zombie đọc được bằng mắt

Con đang cháy không sợ lửa, con ướt dễ bị giật, con bọc giáp sợ axit, con to khó đóng băng nhưng vỡ thì mất tay chân. Không có bảng khắc chế phải học thuộc. Hệ nào cũng dùng được với mọi con, chỉ khác mức hiệu quả.

## 5. Thước đo chất lượng

1. Người mới ghép được kiểu đầu tiên khi bước vào khu 2 mà không đọc hướng dẫn.
2. Nhìn ảnh tĩnh, tắt chữ, vẫn phân biệt được 4 hệ và 5 dạng.
3. Hai kiểu kết hợp khác nhau phải khiến người chơi đứng và di chuyển khác nhau, không chỉ khác màu.
4. Không kiểu nào thắng áp đảo: chênh lệch thời gian dọn bầy giữa kiểu mạnh nhất và yếu nhất dưới 40%.
5. Lúc 25 zombie và hiệu ứng dày nhất vẫn thấy nhân vật, và giữ được 60 khung hình trên máy đang phát triển. Điện thoại phải đo riêng.
6. Không có lúc nào trong trận phải dừng để đọc hoặc chọn, trừ chọn súng.
7. Chơi xong một lượt, người chơi kể lại được kiểu kết hợp của mình bằng một câu.

## 6. Ràng buộc kỹ thuật

- Nảy tối đa 2 lần, lan tối đa 3 con. Hiệu ứng phụ không kích hoạt lại hiệu ứng phụ.
- Hệ và dạng viết thành dữ liệu, một chỗ xử lý chung cho mọi súng. Không viết riêng cho từng khẩu.
- Màu cố định: lửa cam, điện xanh dương, băng trắng xanh, axit xanh vàng. Mỗi hệ có thêm hình dạng riêng cho người mù màu.
- Tuân theo AGENTS.md: phối lửa A + C, súng giật nhẹ, mảnh vỡ nằm lại, chế độ tắt máu.
- Sao lưu trước khi gỡ hệ thống cũ. Lượt đã lưu và đồ đã mở phải chuyển được.
- Mỗi bước có bài kiểm tra trong qa/ và ảnh chụp trong game.
