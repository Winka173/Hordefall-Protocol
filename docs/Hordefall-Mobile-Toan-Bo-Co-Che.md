# Hordefall Protocol (mobile): toàn bộ cơ chế và nội dung

Ngày lập: 2027-01-02. Lấy từ mã nguồn hiện tại (kể cả phần chưa commit). Chưa chạy game để kiểm tra lại.

Số lượng: 12 tướng, 24 súng, 4 hệ, 6 phản ứng, 5 dạng đạn, 38 mục địch (24 loại thường, 1 tinh anh lớn, 10 trùm, cặp Song Sinh; Kẻ Lang Thang có 2 model), 8 vùng, 80 ải, 14 thẻ, 3 đột biến, 10 đặc tính tinh anh, 9 luật biến thể, 0 trang bị.

## 1. Tổng quan vòng chơi

- Mỗi ải là một đoạn đường. Người chơi mang **một tướng và hai súng**, cầm một khẩu, cất một khẩu.
- Súng tự bắn. Người chơi di chuyển, chọn hướng nhắm và bấm **ĐỔI SÚNG**.
- Hai súng nên mang hai hệ khác nhau: khẩu này gắn dấu hệ lên zombie, đổi sang khẩu kia bắn vào là **phản ứng**. Phản ứng nạp chiêu cuối.
- Mỗi ải có một nhiệm vụ. Xong nhiệm vụ thì trực thăng tới: trụ 20 giây (ải Alpha 6 giây, không còn zombie mới) là thắng.
- Thua khi hết máu. Một số nhiệm vụ còn thua theo điều kiện riêng (để lọt 3 kẻ mang đồ, xe bồn hỏng).
- Gục ngã: được hồi sinh **một lần mỗi ải** bằng xem quảng cáo (60% máu, bất tử 3 giây, đẩy lùi zombie trong 5,5 m).
- 3 sao: thắng; còn từ nửa máu trở lên; gây từ 10 phản ứng.
- Không có thể lực, không giới hạn tổng đạn.

## 2. Điều khiển và nhắm bắn

| Thao tác | Cách hoạt động |
|---|---|
| Di chuyển | Kéo ngón tay ở bất kỳ đâu (trừ dải trên cùng). Một cần ảo, cần đi theo ngón tay. |
| Tự bắn | Bắn khi có mục tiêu trong tầm, tướng đã quay gần đúng hướng, còn đạn và không đang lướt. |
| Tự chọn mục tiêu | Ưu tiên con gần nhất. Được ưu tiên thêm: con đang lao/đang tung đòn, trùm, con có điểm yếu đúng hệ súng đang cầm, con đang mang dấu hệ khác, con đang bắn dở. Không bắn xuyên vật chắn. |
| Nhắm theo cần | Đẩy cần quá 35%: địch trong khoảng 39 độ quanh hướng cần được bắn trước. Không có ai ở hướng đó thì theo luật tự chọn. |
| Kén, ổ kén | Được bắn khi không có gì gần hơn hẳn, hoặc khi đẩy cần về phía chúng. |
| Thùng nổ | Khi không có mục tiêu nào khác và có từ 3 zombie đứng quanh thùng. |
| Bắn tường | Đẩy cần vào tường vỡ được, không có địch hướng đó và không con nào trong 2,6 m thì tướng bắn tường. **Chỉ có trên bản đồ cũ, bản đồ này chưa bật mặc định**, nên bản chơi hiện tại chưa phá được nhà. |
| Đổi súng | Một nút lớn. Hồi 3 giây. |
| Chiêu cuối | Không có nút riêng. Khi thanh chiêu cuối đầy, **lần đổi súng kế tiếp tự tung chiêu cuối**. |

Mỗi lần đổi súng:
- Tướng tung chiêu đổi súng riêng.
- Trong 1,4 giây sau đó, phản ứng mạnh hơn 50%.
- Đinh của Súng Bắn Đinh trên mọi zombie phát nổ.
- Súng nhặt tạm bị bỏ.

## 3. Hệ và phản ứng

### Bốn hệ

| Hệ | Có từ | Khi gắn dấu lên zombie |
|---|---|---|
| Lửa | Đầu game | Cháy 2,5 giây, mỗi giây mất 35% lượng sát thương của đòn gắn dấu |
| Điện | Đầu game | Chậm 0,5 giây |
| Băng | Qua ải 10 | Chậm 1,8 giây. Đủ 5 lần gắn thì đóng băng 1,6 giây (trùm: 14 lần, 0,6 giây). Đang đóng băng nhận thêm 25% sát thương |
| Axit | Qua ải 30 | Nhận thêm 20% sát thương khi còn dấu |

- Dấu giữ 4,2 giây. Gắn hệ khác lên con đang có dấu thì nổ phản ứng, xóa dấu, 0,5 giây sau mới gắn lại được.
- Địch gần như không sợ hệ của chính nó: nhận 45% sát thương và không bị gắn dấu.
- Tinh anh và trùm có **một điểm yếu** (một hệ người chơi đã mở, khác hệ của nó): nhận gấp đôi, và đòn đúng hệ lúc nó đang tung chiêu sẽ **ngắt đòn**, choáng 2 giây.

### Sáu phản ứng

Sức cơ bản của phản ứng (gọi là **S**) = (26 + 1,1 x sát thương đòn kích) x sức mạnh tướng x sức mạnh súng đang cầm. "Sát thương đòn kích" bị chặn ở 1,5 lần một phát của súng mạnh nhất đang mang. Nhân thêm 1,5 nếu vừa đổi súng, và nhân các điểm cộng phản ứng (kỹ năng, thẻ).

| Phản ứng | Cặp hệ | Bán kính | Tác dụng |
|---|---|---|---|
| QUÁ TẢI | Lửa + Điện | 3,2 m | Nổ rộng 1,5 S, hất lùi mạnh |
| HƠI NƯỚC | Lửa + Băng | 3,4 m | 0,8 S, choáng 1,7 giây |
| NỔ HÓA CHẤT | Lửa + Axit | 2,8 m | 1,15 S, để lại vũng cháy 4 giây (0,45 S mỗi giây) |
| VỠ VỤN | Điện + Băng | 4,5 m (mảnh văng) | Con bị kích nhận 2,4 S (4 S nếu đang đóng băng), tối đa 5 con gần đó nhận 0,7 S |
| AXIT DẪN ĐIỆN | Điện + Axit | tới 7 m | Điện chuyền qua tối đa 7 con (con dính axit trong 7 m hoặc con đứng trong 3 m), mỗi con S, choáng 0,5 giây |
| GIÁP GIÒN | Băng + Axit | 2,6 m | 0,6 S, zombie trong vùng nhận thêm 60% sát thương trong 6 giây |

Phản ứng cũng phá khiên của địch. Trùm chỉ bị choáng bằng 30% thời gian so với zombie thường.

## 4. Dạng đạn, tiến hóa súng

### Năm dạng

| Dạng | Có từ | Tác dụng |
|---|---|---|
| Nảy | Đầu game | Trúng xong nảy sang con gần nhất, tối đa 2 lần, còn 70% sát thương |
| Nổ | Đầu game | Trúng là nổ vùng 1,5 m, 50% sát thương |
| Xuyên | Qua ải 10 | Xuyên thêm 2 con (mỗi con xuyên qua còn 85%) |
| Tách | Qua ải 30 | Trúng là tách 2 viên, mỗi viên 50% |
| Lan | Qua ải 40 | Hệ lan sang mọi con trong 2 m |

Mỗi súng gắn một hệ và một dạng (súng có hệ sẵn thì không đổi được hệ). Đổi lúc nào cũng được. Lúc bắt đầu: Tiểu Liên Đôi là Lửa + Nảy, Súng Săn là Điện + Nổ.

**Dạng chỉ có tác dụng thật trên một số kiểu súng** (xem cột cuối bảng vũ khí):

| Kiểu súng | Dạng có tác dụng |
|---|---|
| Đạn thường, đạn ghém, tên | Cả 5 |
| Lựu, cối | Chỉ Tách (thêm 3 vụ nổ phụ, 40%) |
| Dòng phun | Xuyên (tầm +25%), Lan (góc +50%) |
| Súng Điện | Nảy (nhảy thêm 2 con), Nổ |
| Pháo Ray | Chỉ Nổ |
| Rocket, laser, sóng âm, hố đen | Không dạng nào |

### Tên kết hợp hệ x dạng (hiện ở màn súng)

| Hệ | Nảy | Lan | Xuyên | Nổ | Tách |
|---|---|---|---|---|---|
| Lửa | Đốm Nhảy | Cháy Rừng | Vệt Lửa | Cầu Lửa | Tàn Hoa |
| Điện | Sét Nảy | Bão Điện | Dây Cao Thế | Bóng Sét | Nhánh Sét |
| Băng | Mảnh Nảy | Mùa Đông | Hàng Băng | Vỡ Vụn | Gai Sương |
| Axit | Giọt Nảy | Dịch Bệnh | Vệt Rạch | Bãi Axit | Mưa Axit |

### Cấp và độ hiếm súng

| Bậc | Cấp tối đa | Đột phá tốn |
|---|---|---|
| Trắng | 15 | 5 bản vẽ |
| Xanh | 30 | 15 bản vẽ |
| Tím | 45 | 40 bản vẽ |
| Vàng | 60 | hết |

Sát thương súng = gốc x (1 + 4,5% mỗi cấp) x (1 + 22% mỗi bậc) x sức mạnh tướng.

### Súng Sống (bậc Vàng, chọn 1 trong 2, đổi tự do)

| Lựa chọn | Tác dụng |
|---|---|
| Háu đói | Mỗi lần hạ địch trả lại 2 viên đạn |
| Cộng sinh | 6 phát đầu sau khi đổi súng mạnh hơn 60% |

## 5. Vũ khí (24 khẩu)

Số liệu cấp 1, bậc Trắng. "Tốc độ" là số phát mỗi giây. "Nạp" là thời gian gốc tính bằng giây. "Ải mở" 0 nghĩa là có sẵn; số khác nghĩa là mở sau khi qua ải đó (hoặc mua sớm bằng kim cương: 40 + 3 x số ải).

(*) = mới thêm 2027-01-02, đang dùng tạm hình súng cũ. Bazooka cũng mới, có model riêng.

| Tên | id | Ải mở | Kiểu bắn | Sát thương | Tốc độ | Băng | Nạp | Tầm (m) | Điểm riêng | Dạng ăn |
|---|---|---|---|---|---|---|---|---|---|---|
| Tiểu Liên Đôi | smg | 0 | Đạn, hai tay | 6 | 13 | 56 | 1,5 | 10,5 | Phủ hệ nhanh | Cả 5 |
| Súng Săn | shotgun | 0 | Đạn ghém 8 viên | 8 x 8 | 1,35 | 6 | 1,9 | 7 | Đẩy lùi mạnh | Cả 5 |
| Súng Trường | rifle | 3 | Đạn | 15 | 6,5 | 30 | 1,7 | 13 | Đa dụng | Cả 5 |
| Súng Lục Đôi (*) | pistols | 5 | Đạn, hai tay | 14 | 7 | 24 | 1,3 | 11 | Tay thứ hai bắn con khác | Cả 5 |
| Súng Phóng Lựu | launcher | 8 | Lựu vòng cầu | 55 | 1,15 | 6 | 3,8 | 12 | Nổ 2,6 m, qua vật cản | Tách |
| Súng Bắn Đinh | nailgun | 12 | Đạn | 11 | 5,5 | 24 | 1,6 | 11,5 | Ghim chậm; tối đa 8 đinh mỗi con; đổi súng thì nổ (1,6 m, 90% sát thương mỗi đinh) | Cả 5 |
| Súng Phun Lửa | flamethrower | 15 | Dòng hình nón | 4,2 | 18 | 110 | 2,2 | 6,5 | Hệ Lửa sẵn | Xuyên, Lan |
| Súng Đạn Nảy (*) | ricochet | 18 | Đạn | 24 | 3,2 | 14 | 1,9 | 13 | Nảy 4 lần trong 7 m, mỗi lần +25% | Cả 5 |
| Súng Sóng Âm (*) | sonic | 22 | Sóng nón 55 độ | 36 | 1,2 | 6 | 2,6 | 7,5 | Trúng cả nón, hất lùi, choáng 0,45 giây, xuyên tường; xa còn 50% | Không |
| Súng Bắn Xa | sniper | 25 | Đạn | 95 | 0,95 | 5 | 2,3 | 18 | Xuyên 4 con | Cả 5 |
| Súng Điện | tesla | 28 | Tia sét chuỗi | 13 | 4 | 40 | 2,0 | 9,5 | Hệ Điện sẵn, nhảy thêm 3 con, mỗi lần còn 80% | Nảy, Nổ |
| Súng Cối (*) | mortar | 32 | Đạn bắn cầu cao | 170 | 0,5 | 1 | 5,0 | 20 | Nổ 3,9 m | Tách |
| Bazooka | bazooka | 35 | Rocket thẳng | 150 | 0,6 | 2 | 6,0 | 16 | Nổ 4,4 m | Không |
| Súng Băng | cryo | 35 | Dòng hình nón | 3,2 | 16 | 100 | 2,2 | 7 | Hệ Băng sẵn | Xuyên, Lan |
| Súng Đạn Chùm (*) | cluster | 42 | Rocket | 70 | 0,7 | 2 | 5,5 | 14 | Nổ 2,6 m rồi vỡ 6 quả con (45%, 1,9 m) | Không |
| Súng Phun Axit | acid | 45 | Dòng hình nón | 3,5 | 17 | 105 | 2,2 | 7,2 | Hệ Axit sẵn, để lại vũng | Xuyên, Lan |
| Súng Laser (*) | laser | 48 | Tia liên tục | 5 | 15 | 120 | 2,6 | 12,5 | Giữ trên một con 2 giây thì tăng dần tới x2,5 | Không |
| Súng Cưa Đĩa | sawgun | 50 | Lưỡi cưa | 34 | 1,5 | 8 | 2,1 | 26 | Nảy giữa hai mép đường tối đa 5 lần, mỗi lần +30%; xuyên 6 | Cả 5 |
| Súng Máy | minigun | 55 | Đạn | 8 | 7 | 220 | 3,0 | 12 | Bắn liên tục thì nhanh dần tới x4 | Cả 5 |
| Dàn Rocket (*) | rocketpod | 58 | Loạt rocket nhỏ | 46 | 7 | 8 | 7,0 | 15 | Mỗi quả nổ 2,2 m | Không |
| Cung Thu Hồi | bow | 65 | Tên | 42 | 1,7 | 12 | 1,6 | 14 | Xuyên 3, bay về xuyên thêm 6 | Cả 5 |
| Súng Hố Đen (*) | blackhole | 68 | Quả cầu hút | 120 | 0,5 | 1 | 9,0 | 12 | Treo 2,6 giây hút mọi con trong 6 m rồi sập nổ | Không |
| Pháo Ray | railgun | 75 | Đường thẳng | 52 | 0,7 | 6 | 3,4 | 22 | Xuyên cả làn; không bắn thì tích điện tối đa 4 giây, tới x4 | Nổ |
| Tên Lửa Hủy Diệt (*) | hellfire | 78 | Rocket | 420 | 0,4 | 1 | 11,0 | 18 | Nổ 7 m, thêm 6 vụ nổ phụ và đất cháy 4,5 giây | Không |

Vũ khí nổ của người chơi không làm tướng mất máu. Thùng nổ trên đường thì có.

### Luật nạp đạn

- Chỉ nạp tự động, không có nút nạp.
- **Súng đang cầm**: chỉ nạp khi cạn băng, mất 1,25 lần thời gian gốc.
- **Súng đang cất**: tự nạp ngay khi băng chưa đầy, mất 0,6 lần thời gian gốc. Đổi súng là cách nạp nhanh nhất.
- Súng nhặt tạm không nạp.

### Súng nhặt tạm

Rương vàng rơi từ zombie (khoảng 0,6% mỗi lần hạ, không rơi ở ải Alpha) cho Súng Máy hoặc Súng Phun Lửa trong 10 giây, mạnh hơn 30%.

## 6. Tướng (12 người)

Máu và tốc độ ở cấp 1. Máu và sát thương tăng 3,5% mỗi cấp.

### Cơ chế chung

**Chiêu cuối**: cần 12 phản ứng, kéo dài 6 giây. Với mọi tướng, khi tung: zombie trong 7 m nhận 45 sát thương (hệ súng đang cầm), choáng 1 giây; sát thương súng +25% suốt thời gian chiêu chạy.

**Kỹ năng nội tại theo cấp** (mọi tướng giống nhau, mỗi mốc chọn 1 trong 2, đổi miễn phí):

| Mốc | Lựa chọn A | Lựa chọn B |
|---|---|---|
| Cấp 10 | +12% sát thương lên tinh anh | +12% sát thương lên địch dưới nửa máu |
| Cấp 30 | +15% máu | +8% tốc độ chạy |
| Cấp 50 | Hồi đổi súng nhanh hơn 0,5 giây | Phản ứng mạnh hơn 20% |
| Cấp 70 | Chiêu cuối chỉ cần 10 phản ứng (chữ trong game ghi "nạp nhanh hơn 20%") | Chiêu cuối kéo dài thêm 2 giây |

**Nhánh chiêu cuối**: mở ở lần đột phá thứ hai (cấp 40), chọn 1 trong 2.

**Đột phá tướng**: cấp tối đa 20, 40, 60, 70, 80; tốn lần lượt 1, 2, 3, 4 lõi Alpha.

### 6.1 Xung Kích (Vanguard)

Vai trò: cơ động, đánh đều (dữ liệu không ghi vai trò). Máu 120, tốc độ 5,4. Có sẵn.
- Đổi súng: lướt theo hướng đang kéo, bất tử 0,4 giây, gây 18 sát thương dọc đường.
- Chiêu cuối "Cỗ Máy Chiến Tranh": bắn nhanh hơn 35%.
- Nhánh A: hạ địch là đầy băng đạn. Nhánh B: 25% phát bắn gây gấp đôi.

### 6.2 Kỹ Sư (Engineer)

Vai trò: đặt ụ súng. Máu 110, tốc độ 5,2. Mở sau ải 5.
- Đổi súng: để lại ụ súng 9 giây, bắn bằng hệ và 55% sát thương của khẩu vừa cất, tầm 9 m. Chỉ có một ụ.
- Chiêu cuối "Pháo Đài Công Thành": chỉ có hiệu ứng chung, chưa có gì riêng nếu chưa chọn nhánh.
- Nhánh A: bất tử 3 giây. Nhánh B: dội 6 quả tên lửa quanh mình.

### 6.3 Quân Y (Medic)

Vai trò: hồi máu. Máu 105, tốc độ 5,5. Mở sau ải 10.
- Đổi súng: hồi 4% máu + 1,2% cho mỗi phản ứng đã gây trong ải (tính tối đa 12, tức tối đa 18,4%).
- Nội tại thêm: mỗi phản ứng trong 1,4 giây sau khi đổi súng hồi 1,5% máu.
- Chiêu cuối "Cấp Cứu Khẩn": hồi ngay 50% máu.
- Nhánh A: giảm 40% sát thương nhận khi chiêu chạy. Nhánh B: sát thương thêm 30% khi chiêu chạy.

### 6.4 Thiết Giáp (Juggernaut)

Vai trò: trâu, đẩy lùi. Máu 180, tốc độ 4,6. Mở sau ải 20.
- Đổi súng: đẩy bật zombie trong 4,2 m, 14 sát thương, choáng 0,5 giây.
- Chiêu cuối "Không Thể Gục": bất tử 6 giây.
- Nhánh A: đẩy rất xa (7 m) và hồi 25% máu. Nhánh B: sóng nổ quanh mình mạnh gấp 2,5.

### 6.5 Bắn Tỉa (Sharpshooter)

Vai trò: xuyên hàng. Máu 95, tốc độ 5,4. Mở sau ải 30 (hoặc mua Gói Bắn Tỉa).
- Đổi súng: phát đầu xuyên cả hàng, gây x2,5.
- Chiêu cuối "Án Tử": chỉ có hiệu ứng chung nếu chưa chọn nhánh.
- Nhánh A: mọi viên đạn đều xuyên cả hàng. Nhánh B: chiêu kéo dài thêm 3 giây.
- Lưu ý: phát xuyên và nhánh A chỉ áp dụng cho súng bắn đạn và tên.

### 6.6 Bóng Ma (Ghost)

Vai trò: nhanh, lừa địch. Máu 95, tốc độ 6,0. Mở sau ải 40.
- Đổi súng: để lại mồi nhử 4,5 giây (trùm không bị lừa).
- Chiêu cuối "Hóa Bóng Ma": bất tử 3 giây, chạy nhanh hơn 25%.
- Nhánh A: để thêm một mồi nhử 7 giây. Nhánh B: sát thương thêm 45% khi chiêu chạy.

### 6.7 Bộc Phá (Demolitionist)

Vai trò: mìn và bom. Máu 130, tốc độ 5,0. Mở sau ải 60.
- Đổi súng: ném 4 mìn quanh mình, tồn tại 12 giây, địch lại gần 1,3 m thì nổ (70 sát thương, 2,4 m).
- Chiêu cuối "Bão Bom": dội 9 quả bom lửa.
- Nhánh A: thêm 8 quả, vùng rộng hơn. Nhánh B: mỗi quả nổ hai lần.

### 6.8 Chiêu Hồn (Soul Caller)

Vai trò: gọi quân. Máu 100, tốc độ 5,3. Mở sau ải 70.
- Đổi súng: dựng tối đa 2 xác vừa hạ (trong 4 giây) thành tay sai. Tay sai sống 12 giây, 60% máu, đánh 16 sát thương mỗi 0,8 giây.
- Chiêu cuối "Quân Đoàn Xác Sống": gọi 5 tay sai.
- Nhánh A: thêm 4 tay sai. Nhánh B: trói trùm 3 giây.

### 6.9 Nhà Hóa Học (Chemist)

Vai trò: kích phản ứng. Máu 100, tốc độ 5,4. Mở sau ải 15.
- Đổi súng: ném bình mang hệ khẩu vừa cất (không có hệ thì Lửa): nổ rồi để lại vũng 3 giây tiếp tục gắn dấu.
- Chiêu cuối "Phản Ứng Dây Chuyền": mọi con đang dính hệ trong 18 m nổ phản ứng ngay; con còn lại bị gắn hệ súng đang cầm.
- Nhánh A: phản ứng mạnh hơn 50% khi chiêu chạy. Nhánh B: mỗi lần đổi súng ném hai bình (có tác dụng mọi lúc).

### 6.10 Phi Công (Pilot)

Vai trò: yểm trợ từ trên không. Máu 110, tốc độ 5,3. Mở sau ải 25.
- Đổi súng: bắn pháo hiệu vào địch gần nhất, vùng 3,2 m bị gắn hệ khẩu vừa cất rồi bị dội 3 quả bom.
- Chiêu cuối "Yểm Trợ Trên Không": trực thăng bay dọc đường xả hai hàng đạn nổ.
- Nhánh A: trực thăng bay thêm một lượt. Nhánh B: bom để lại lửa 4 giây.

### 6.11 Người Đưa Tin (Courier)

Vai trò: tốc độ. Máu 90, tốc độ 6,2. Mở sau ải 45.
- Đổi súng: trượt dài (bất tử 0,55 giây), để lại vệt 5 vũng mang hệ khẩu vừa cất trong 3,2 giây.
- Chiêu cuối "Giờ Chết": cả bầy chậm lại, tướng bắn nhanh gấp đôi, nạp gấp đôi, chạy nhanh hơn 15%.
- Nhánh A: chiêu kéo dài thêm 3 giây. Nhánh B: bất tử 3 giây đầu.

### 6.12 Lính Cứu Hỏa (Firefighter)

Vai trò: trâu, khống chế. Máu 165, tốc độ 4,8. Mở sau ải 50.
- Đổi súng: phun bọt vùng 4,4 m trong 4 giây, dập vũng của địch và làm chậm zombie.
- Chiêu cuối "Vòi Rồng": phun nước phía trước (9 m), đẩy lùi liên tục, 11 sát thương mỗi 0,22 giây.
- Nhánh A: hồi 25% máu. Nhánh B: địch trong 9 m đóng băng 2 giây.

### Ngoại hình (150 kim cương, chỉ đổi dáng)

Xung Kích: Kẻ Cướp Hoang Mạc. Kỹ Sư: Kỹ Thuật Hiểm Họa. Quân Y: Bác Sĩ Chiến Trường. Thiết Giáp: Giáp Công Thành. Bắn Tỉa: Thợ Săn Tuyết. Bóng Ma: Bóng Đỏ. Sáu tướng sau chưa có.

## 7. Địch, tinh anh, trùm

Máu, tốc độ, sát thương dưới đây là số gốc. Trong trận:
- Máu = gốc x 1,7 x (độ mạnh ải)^1,25. Độ mạnh ải = 1 + 0,11 x (số ải - 1).
- Sát thương = gốc x (1,15 + 0,048 x (số ải - 1)).
- Trùm: máu = gốc x 0,75 x (1 + 0,36 x thứ tự vùng tính từ 0) x (độ mạnh ải)^1,25.

### 7.1 Địch thường

| Tên | id | Máu | Tốc | ST | Hệ | Hành vi |
|---|---|---|---|---|---|---|
| Kẻ Lang Thang (nam) | walker | 30 | 1,5 | 8 | | Đi tới đánh gần |
| Kẻ Lang Thang (nữ) | walker_f | 26 | 1,7 | 7 | | Đi loạng choạng, hơi nhanh |
| Kẻ Chạy | runner | 20 | 4,4 | 6 | | Lao thẳng tới |
| Kẻ Lê Bước | dragger | 85 | 1,0 | 14 | | Trâu, đánh đau |
| Kẻ Trương | bloater | 60 | 1,25 | 10 | Axit | Chết nổ axit 2,6 m, trúng cả tướng lẫn zombie |
| Kẻ Phun Axit | spitter | 34 | 1,4 | 9 | Axit | Đứng xa nhổ axit vào chỗ tướng đứng (4,6 giây một lần) |
| Kẻ Cầm Khiên | riot | 110 | 1,3 | 13 | | Khiên: chỉ nhận 45% tới khi dính phản ứng |
| Kẻ Gào | screamer | 40 | 1,5 | 6 | | Gào cho bầy trong 7 m nhanh hơn 25% trong 3 giây |
| Kẻ Mang Lửa | burner | 46 | 1,8 | 9 | Lửa | Chết để lại lửa |
| Kẻ Vồ | leaper | 36 | 3,0 | 11 | | Khom rồi nhảy vào vòng đỏ (3 đến 8 m) |
| Kẻ Thiết Giáp | armored | 240 | 1,0 | 16 | | Không bị đẩy lùi |
| Xác Húc | charger | 150 | 1,6 | 15 | | Dậm chân rồi húc thẳng |
| Thợ Điện | sparky | 50 | 1,5 | 8 | Điện | Phóng sét, trúng thì kẹt nút đổi súng 2,2 giây |
| Kẻ Phun Băng | frostspit | 40 | 1,4 | 7 | Băng | Nhổ vũng băng làm chậm |
| Dị Thể Băng | iceshell | 130 | 1,3 | 14 | Băng | Giáp băng; Lửa làm tan ngay |
| Kẻ Đào Hang | burrower | 44 | 2,0 | 12 | | Trồi lên cạnh tướng, có vòng nâu báo trước |
| Kẻ Mang Dịch | plague | 90 | 1,2 | 10 | Axit | Chết nhả mây độc và 2 zombie |
| Kẻ Rò Xăng | leaker | 55 | 1,5 | 9 | Lửa | Rỉ vệt xăng; gặp lửa cháy cả vệt, đốt cả hai phía |
| Thợ Hàn | welder | 80 | 1,3 | 12 | Lửa | Phun nón lửa dưới 5 m, có báo trước |
| Kẻ Nhiễm Xạ | glow | 70 | 1,3 | 9 | | Hào quang làm bầy trong 5 m nhanh hơn |
| Xác Dẫn Điện | conductor | 75 | 1,4 | 9 | Điện | Hai con nối dây điện; chạm dây mất máu, hạ một con là đứt |
| Ấu Trùng | hatchling | 12 | 3,3 | 5 | | Nhỏ, nhanh, ra từng bầy 6 con |
| Kẻ Ấp Trứng | brood | 160 | 1,0 | 12 | | 7,5 giây đẻ một kén; 4,5 giây không phá thì nở 3 Ấu Trùng |
| Kẻ Chữa Thương | mender | 60 | 1,4 | 7 | | Hồi 5% máu mỗi 0,5 giây cho con bị thương nặng nhất trong 7 m (trùm: 0,6%) |
| Xạ Thủ Xác | marksman | 45 | 1,3 | 14 | | Ngắm đường đỏ rồi bắn (5 đến 16 m) |

### 7.2 Tinh anh

Bất kỳ zombie thường nào (trừ Kẻ Trương) đều có thể là tinh anh: xấp xỉ 2,2% mỗi con từ ải thứ ba trở đi, máu x5, to hơn, có điểm yếu. Từ ải 4 (hoặc ở chế độ khác) kèm một đặc tính:

| Đặc tính | Tác dụng |
|---|---|
| Bọc giáp | Hệ không phải điểm yếu chỉ gây 55% |
| Tái sinh | Hồi 2% máu mỗi giây |
| Phát nổ | Chết nổ axit |
| Gọi bầy | 6 giây gọi 2 zombie |
| Cuồng bạo | Dưới nửa máu chạy nhanh hơn 60% |
| Khiên | Lớp khiên bằng 35% máu; điểm yếu phá nhanh gấp đôi |
| Cháy | Chết để lại lửa |
| Điện | 5 giây phóng một vòng điện |
| Độc | Rải vệt axit |
| Băng | Đòn đánh làm tướng chậm 1,6 giây |

### 7.3 Tinh anh lớn

| Tên | id | Máu | Tốc | ST | Ghi chú |
|---|---|---|---|---|---|
| Thợ Đập Công Trường | brute | 900 | 1,7 | 18 | Chỉ biết húc. Tinh anh lớn của vùng 1 |
| Song Sinh (lửa) | twin_fire | 1500 | 1,9 | 16 | Vùng 6 đến 8. Chung một thanh máu, chỉ húc |
| Song Sinh (băng) | twin_ice | 1500 | 1,6 | 16 | Hạ một con mà con kia sống quá 7 giây thì nó đứng dậy với 50% máu |

Vùng 2 đến 5: tinh anh lớn là Alpha của vùng trước quay lại với nửa máu.

### 7.4 Trùm

Đòn chung của Alpha (đều có vùng báo trước):
- **Lao**: xông thẳng.
- **Nện**: nổ vùng 3 m chỗ tướng đứng.
- **Đòn riêng** hoặc **Chém ba vòng** hoặc **Mưa vũng** (4 vũng theo hệ).
- **Gọi bầy**: 4 zombie.

Dưới nửa máu ra đòn nhanh hơn. Cứ mất một phần ba máu rơi một túi cứu thương. Hạ Alpha được 1 lõi và 2 bản vẽ.

| Trùm | id | Vùng | Máu | Tốc | ST | Hệ | Đòn riêng |
|---|---|---|---|---|---|---|---|
| Khổng Thú | colossus | 1 | 4800 | 1,5 | 16,5 | Axit | Lao, nện, mưa axit, gọi bầy |
| Đồ Tể | butcher | 2 | 4600 | 1,9 | 16 | Lửa | Chém ba vòng ngay trước mặt |
| Cai Ngục | warden | 3 | 6800 | 1,7 | 17 | Điện | Ba hàng sét giáng ngang đường lần lượt |
| Quân Vương Băng | iceking | 4 | 5000 | 1,5 | 18 | Băng | Ba đường gai băng tỏa ra |
| Chúa Dịch Bệnh | plaguelord | 5 | 6200 | 1,3 | 17 | Axit | Bãi dịch 6 vũng và 3 zombie bò ra |
| Vua Xăng | gasking | 6 | 6600 | 1,5 | 17,5 | Lửa | Phun vệt xăng rồi châm lửa, kích nổ thùng và xe bồn gần đó |
| Lõi Bão | storm | 7 | 11000 | 1,6 | 17,5 | Điện | Sàn phóng điện kiểu bàn cờ, rồi hút tướng về phía nó 2,4 giây |
| Mẹ Tổ Omega | omega | 8 | 4600 | 1,6 | 16,5 | Đổi | Trùm cuối: đổi hệ mỗi phần ba máu (đòn riêng đổi theo), đẻ 2 kén (mỗi kén 4 Ấu Trùng) |
| Bệnh Nhân Số 0 | zero | Trùm tuần | 2400 | 1,6 | 14,5 | Đổi | Mỗi phần ba máu đổi hệ, đổi đòn và điểm yếu. Hệ khởi đầu thay đổi theo tuần |
| Kẻ Không Chết | deathless | Vô tận | 1800 | 1,8 | 16 | | Chém ba vòng; đứng dậy một lần với 40% máu; mỗi lần quay lại học thêm một đòn: sét, gai băng, mây dịch, vòng lửa |

Đòn **vòng lửa** (của trùm đổi hệ): vòng vây quanh tướng chừa một khe, sau đó giữa vòng bùng lên.

## 8. Vùng và ải

### 8.1 Vùng (mỗi vùng 10 ải)

| # | Vùng | Ải | Hệ địch | Luật riêng | Alpha | Địch xuất hiện (ngoài Kẻ Lang Thang) |
|---|---|---|---|---|---|---|
| 1 | Ngoại Ô Chết | 1-10 | Axit | Không có | Khổng Thú | Chạy, Lê Bước, Trương, Phun Axit, Cầm Khiên, Gào |
| 2 | Thương Xá Chết | 11-20 | Lửa | Mất điện: cứ 26 giây thì tối 9 giây, tướng có đèn riêng | Đồ Tể | Chạy, Mang Lửa, Cầm Khiên, Vồ, Trương |
| 3 | Khu Phong Tỏa | 21-30 | Điện | Cửa song sắt chắn đường: chu kỳ 10 giây, đóng 4 giây (không có ở một số nhiệm vụ) | Cai Ngục | Chạy, Lê Bước, Thiết Giáp, Húc, Thợ Điện, Xạ Thủ |
| 4 | Lặng Trắng | 31-40 | Băng | Đứng yên lâu bị cóng: sau 2,5 giây bắn chậm 30%, sau 4,5 giây mất 5% máu mỗi giây | Quân Vương Băng | Chạy, Phun Băng, Dị Thể Băng, Đào Hang, Lê Bước, Xạ Thủ |
| 5 | Đầm Độc | 41-50 | Axit | Cứ 8 giây mở một vũng độc quanh tướng, giữ 8 giây | Chúa Dịch Bệnh | Chạy, Trương, Phun Axit, Mang Dịch, Gào, Cầm Khiên, Chữa Thương, Xạ Thủ |
| 6 | Trạm Xăng Cuối | 51-60 | Lửa | Xe bồn nổ dây chuyền (15 m), thùng nổ dày hơn | Vua Xăng | Chạy, Rò Xăng, Mang Lửa, Thợ Hàn, Xạ Thủ, Húc |
| 7 | Lò Số Không | 61-70 | Điện | Cứ 9 giây sàn phóng điện theo dải ngang | Lõi Bão | Chạy, Nhiễm Xạ, Dẫn Điện, Thợ Điện, Chữa Thương, Thiết Giáp |
| 8 | Lãnh Địa Tổ | 71-80 | Không | Tường thịt khép dần hai bên; mỗi phản ứng đẩy lùi 0,45 m | Mẹ Tổ Omega | Ấu Trùng, Chạy, Ấp Trứng, Vồ, Mang Dịch, Chữa Thương, Xạ Thủ |

Trong mỗi vùng, loại địch mới được đưa vào dần theo số ải.

**Thùng nổ trên đường**: gây 140 sát thương (nhân độ mạnh ải) cho zombie và 18 cho tướng nếu đứng gần. Lửa để lại đám cháy, băng đóng băng 2,6 giây, axit để lại vũng, điện nổ sốc. Loại thùng đổi theo vùng.

### 8.2 Nhiệm vụ theo thứ tự ải trong vùng

| Ải | Nhiệm vụ | Yêu cầu |
|---|---|---|
| 1 | Diệt đủ số | 160 + 6 x (thứ tự ải từ 0) + 12 x (thứ tự vùng từ 0) zombie |
| 2 | Săn mục tiêu | Hạ 3 kẻ mang đồ đang bỏ chạy (máu x10); để lọt 3 là thua |
| 3 | Đốt ổ kén | Phá 5 ổ; ổ ở gần tướng đẻ 2 Ấu Trùng mỗi 6,5 giây; lửa phá nhanh gấp đôi |
| 4 | Trụ vững | Sống 95 giây. Riêng vùng 6 là **Giữ xe bồn**: đứng gần xe đủ 90 giây, địch bám vào làm xe hỏng |
| 5 | Tinh anh lớn | Hạ 70 zombie rồi hạ tinh anh lớn |
| 6 | Càn quét | Hạ 230 + 6 x thứ tự ải + 14 x thứ tự vùng zombie, bầy tới nhanh hơn |
| 7 | Săn mục tiêu | Như ải 2. Ở vùng 2, 4, 6, 8 thay bằng Đốt ổ kén |
| 8 | Vây hãm | Sống 120 giây, zombie rất dày |
| 9 | Bầy tràn | Hạ 320 + 25 x thứ tự vùng zombie |
| 10 | Alpha | Hạ trùm vùng |

Nhiệm vụ đã gỡ theo yêu cầu (mã còn nhưng không dùng): hộ tống xe, máy phát, giữ điểm, giải cứu, chạy trốn, đặt bom, tắt lõi lò. Ngã rẽ lối êm / lối dữ cũng đã gỡ.

## 9. Thẻ nâng cấp, đột biến, vật rơi

### 9.1 Thẻ trong ải

Được chọn 1 trong 3, **hai lần mỗi ải** (lần 1 khi hạ 25 con hoặc sau 30 giây; lần 2 khi hạ 80 con hoặc sau 75 giây). Vô tận: mỗi 35 giây. Thẻ mất khi hết ải.

| Thẻ | Tác dụng | Cộng dồn |
|---|---|---|
| Tay nhanh | Bắn nhanh hơn 18% | Có |
| Đạn nặng | Sát thương súng +18% | Có |
| Nạp liền tay | Nạp nhanh hơn 35% | Không |
| Cổ tay dẻo | Đổi súng hồi nhanh hơn 0,6 giây | Không |
| Chất xúc tác | Phản ứng mạnh hơn 30% | Có |
| Dấu bám lâu | Dấu giữ thêm 2 giây | Không |
| Da dày | Máu tối đa +25%, hồi ngay 25% | Có |
| Chân nhẹ | Chạy nhanh hơn 10% | Không |
| Túi cứu thương | Túi máu rơi gấp ba | Không |
| Nhặt nhạnh | Phế liệu của ải +40% | Không |
| Nạp nhanh | Chiêu cuối cần ít hơn 3 phản ứng | Không |
| Sóng đổi súng | Mỗi lần đổi súng đánh bật zombie trong 3,6 m (22 sát thương) | Không |
| Hút sinh lực | Mỗi phản ứng hồi 1,5% máu | Không |
| Thợ săn | Tinh anh và trùm nhận thêm 25% | Có |

### 9.2 Đột biến súng

Từ ải 3 (không có ở ải Alpha), một Kẻ Mang Đồ xuất hiện sau khoảng 22 giây (Vô tận: lặp lại mỗi 90 giây). Hạ nó và nhặt lõi: khẩu đang cầm mọc thịt tới hết ải, ngẫu nhiên:

| Đột biến | Tác dụng |
|---|---|
| Tim đập | Bắn nhanh hơn 30% |
| Gai xương | Sát thương +30% |
| Móng vuốt | Nạp nhanh gấp đôi |

### 9.3 Vật rơi

| Vật | Rơi khi | Tác dụng |
|---|---|---|
| Phế liệu | Nhiều con; tinh anh 7 phần, trùm 26 phần | Tiền nâng cấp, tự hút trong 3,2 m |
| Bản vẽ | Tinh anh (60%), kẻ mang đồ nhiệm vụ săn | Đột phá súng |
| Túi cứu thương | 2% (14% khi có trùm), tối đa 2 cái trên đất; trùm rơi theo mốc máu | Hồi 25% máu |
| Lõi đột biến | Kẻ Mang Đồ | Đột biến súng |
| Rương súng | 0,6% | Súng tạm 10 giây |

## 10. Hệ thống ngoài trận

### 10.1 Tiền tệ

| Tiền | Kiếm từ | Dùng để |
|---|---|---|
| Phế liệu | Thắng/thua ải, nhặt, rương sao, quảng cáo, mua gói | Nâng cấp súng và tướng |
| Bản vẽ | Tinh anh, rương sao, thử thách, ải khó | Đột phá súng |
| Lõi Alpha | Hạ Alpha (thắng ải), trùm tuần | Đột phá tướng |
| Kim cương | Điểm danh, nhiệm vụ, quảng cáo, mua | Mua sớm tướng/súng, ngoại hình |

Bắt đầu với 120 phế liệu và 20 kim cương.

- Phế liệu một ải = (30 + 6 x số ải + phế liệu nhặt) ; thua còn 50%; thắng lại ải cũ còn 60%; chế độ khác x1,5.
- Thua vẫn giữ bản vẽ và một nửa phế liệu. Lõi chỉ nhận khi thắng.

### 10.2 Nâng cấp và mở khóa

- Tướng: lên cấp bằng điểm kinh nghiệm (mỗi ải 20 + 5 x số ải, thua còn 40%, tự lên tới cấp 60) hoặc trả phế liệu. Đột phá bằng lõi Alpha.
- Súng: lên cấp bằng phế liệu (giá bằng 80% giá cấp tướng), đột phá bằng bản vẽ.
- Giá một cấp: 30 + 14 x cấp + 0,9 x cấp x cấp.
- Mở khóa tướng, súng, hệ, dạng theo ải đã qua. Tướng mua sớm: 60 + 4 x số ải kim cương.
- **Không có trang bị** (giáp, phụ kiện). Chỉ có tướng, súng, hệ, dạng.

### 10.3 Trại

| Phòng | Cần số người cứu | Tác dụng |
|---|---|---|
| Xưởng súng | 1 | Nâng cấp súng rẻ hơn 10% |
| Trạm y tế | 3 | Máu +8% |
| Bàn nhiệm vụ | 5 | Mỗi nhiệm vụ ngày thêm 1 kim cương |

Người được cứu chỉ đến từ nhiệm vụ Giải cứu, mà nhiệm vụ này đã gỡ: **hiện người chơi mới không mở được phòng nào**.

Ngoài ra ở trại có: Sổ tay (mô tả địch) và Bãi thử súng (bia đứng yên, không mất máu).

### 10.4 Chế độ

| Chế độ | Mở khi | Luật | Thưởng |
|---|---|---|---|
| Chiến dịch | Đầu game | 80 ải | Như trên |
| Tinh Anh | Qua đủ 10 ải của vùng | Địch mạnh hơn 45%, sát thương +20%, tinh anh x3 | Lần đầu +2 bản vẽ |
| Ác Mộng | Qua đủ 10 ải Tinh Anh của vùng | Địch mạnh gấp đôi, sát thương +45%, tinh anh x4, thêm 1 luật | Lần đầu +3 bản vẽ |
| Thử thách ngày | Qua ải 3 | Một ải đã qua, 2 luật của ngày | Lần thắng đầu trong ngày +2 bản vẽ |
| Trùm tuần | Qua ải 10 | Bệnh Nhân Số 0, mạnh hơn 30%, 2 luật của tuần | Lần thắng đầu trong tuần thêm 2 lõi |
| Vô tận | Qua ải 10 | Mỗi 30 giây máu địch +17%, sát thương +10%; Kẻ Không Chết tới ở giây 75 rồi cách khoảng 100 giây; thẻ mỗi 35 giây | Phế liệu theo thời gian trụ, lưu kỷ lục |

**Chín luật biến thể**: bầy đông hơn 40%; máu địch +50%; địch nhanh hơn 25%; tinh anh x4; tướng nhận thêm 40% sát thương; đổi súng hồi 5 giây; không rơi túi máu; dấu hệ còn 2 giây; 30% zombie thành Kẻ Trương.

### 10.5 Quà và nhiệm vụ định kỳ

- Điểm danh 7 ngày: 2, 3, 4, 4, 5, 5, 7 kim cương.
- Ngày (mỗi việc 2 kim cương): thắng 2 ải; gây 30 phản ứng; hạ 200 zombie.
- Tuần (mỗi việc 5 kim cương): thắng 12 ải; hạ 2 Alpha hoặc tinh anh lớn; đổi súng đúng lúc 40 lần (khi đang có từ 3 con dính dấu).
- Rương sao mỗi vùng: 10 sao (300 phế liệu, 2 bản vẽ), 20 sao (600, 4), 30 sao (1200, 8), nhân với số thứ tự vùng.

### 10.6 Quảng cáo và mua

- Quảng cáo có thưởng: hồi sinh (1 lần mỗi ải); nhận đôi phế liệu sau ải; 2 kim cương (3 lần/ngày); 200 + 20 x số ải đã qua phế liệu (3 lần/ngày).
- Quảng cáo xen kẽ: sau khi qua 5 ải, mỗi 3 màn kết quả, cách nhau ít nhất 150 giây.
- Gói bán: Gỡ quảng cáo; Gói khởi đầu (60 kim cương, 2.000 phế liệu); Gói Bắn Tỉa (tướng và 100 kim cương, đã có tướng thì 200 kim cương); gói 30, 180, 400, 900 kim cương. Giá do Google Play trả về.
- Mã quảng cáo hiện là mã thử của Google.
- Không có battle pass, thẻ tháng, mùa.

## 11. Đã duyệt nhưng CHƯA có trong game

- **Tướng**: Điều Khiển Drone, Đội Trưởng, Huấn Luyện Thú, Thợ Máy, Lính Khiên (một tay cầm khiên đỡ đòn giảm sát thương), Kiếm Sĩ (một ô vũ khí cố định là kiếm để chém).
- **Trùm**: Quạ Chúa, Trực Thăng Nhiễm, Tháp Tổ, Ong Chúa.

## 12. Chỗ chưa chắc và chỗ dữ liệu lệch với mã

1. Chín súng mới: file model và ảnh trong thư mục hình lúc viết tài liệu này là bản chép tạm từ súng cũ. Model riêng đang được tạo dần (Tên Lửa Hủy Diệt và Súng Cối đã có), ảnh concept riêng của cả chín đã có.
2. Trại không mở được phòng nào vì nhiệm vụ Giải cứu đã gỡ (mục 10.3).
3. Dạng đạn không có tác dụng trên rocket, laser, sóng âm, hố đen, và chỉ một phần trên súng phun, lựu, cối, điện, ray. Màn súng vẫn cho chọn và hiện tên kết hợp.
4. Chiêu đổi súng và nhánh xuyên của Bắn Tỉa không có tác dụng khi cầm súng không bắn đạn hay tên.
5. Chiêu cuối của Kỹ Sư và Bắn Tỉa không có gì riêng nếu chưa chọn nhánh.
6. Phá nhà và bắn tường chỉ có trên bản đồ cũ, chưa bật mặc định.
7. Kỹ năng cấp 70 ghi "nạp nhanh hơn 20%" nhưng thực tế giảm từ 12 xuống 10 phản ứng (khoảng 17%).
8. Luật Thương Xá ghi "đạn lửa soi sáng" nhưng không thấy xử lý riêng cho đạn lửa; chỉ thấy đèn của tướng và ánh sáng hiệu ứng chung.
9. Dữ liệu ải có số "hạ cần thiết" và "thời gian" (180 hoặc 300 giây) nhưng trận đấu không dùng; số thật lấy từ bảng nhiệm vụ ở mục 8.2.
10. Vai trò của tướng không có trong dữ liệu; dòng "Vai trò" ở mục 6 là tôi tóm tắt từ bộ chiêu.
11. Ngoại hình chỉ có cho 6 tướng đầu.
12. Chưa ai chơi thử trên điện thoại thật; các con số cân bằng mới chỉ chạy bằng bot. Không rõ lần chạy thử gần nhất có bao gồm chín súng mới không.
13. Chưa đọc phần mã giao diện đầy đủ, nên có thể còn chi tiết hiển thị (màn kết quả, đăng nhập, lưu đám mây) chưa được liệt kê.
