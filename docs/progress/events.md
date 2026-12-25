# Sự kiện (events)

Trạng thái: đã nối vào game. Các kết quả "đạt" bên dưới có TRƯỚC đợt sửa 24/12 (bất ngờ nhỏ, kẻ săn đuổi, nhà có dấu hiệu, danh sách chọn), phải chạy lại.

- Đã chạy đạt: consequences (80 thất bại / bỏ qua / một phần), contracts (80 thành công), operation, roster.
- Đã chạy đạt thêm: `qa/calls.gd`, `qa/encounter_save.gd` (lưu giữa cả 80 sự kiện, hai sự kiện cùng lúc, cửa hàng).
- Chưa làm: xem lại ảnh chụp từng sự kiện trong game.
- File mới: game/encounters.gd, game/encounter_props.gd, game/deals.gd.
- File sửa: game/events.gd, operation.gd, squad.gd, tactics.gd, reinforcement.gd, interface.gd, atlas.gd, main.gd.

## Đợt 24/12: nhịp, bất ngờ, kẻ săn đuổi

- File mới: game/omens.gd, pursuer.gd, pursuer_rig.gd, clues.gd, qa/events_mix.gd, qa/events_shots.gd, docs/study/events.md.
- Sửa thêm: game/events.gd, encounters.gd, haunt.gd, entrances.gd, horde.gd, operation.gd (ba dòng gọi `director.make`).

### To run later (CHƯA CHẠY)

qa/events_mix.gd (QA_PART = p w e s t h l m), calls, encounters, encounter_save, operation, tactics, lots, atmosphere, advance, survive, persistence, consequences, contracts, layout. Lần thử events_mix trước đó không có giá trị vì lúc ấy một file khác trong thư mục chung chưa biên dịch được.

### Kết thúc đợt (25/12)

- **Xong phần viết:** danh sách chọn sự kiện, thấy từ xa và tự chạy khi tới gần, chín bất ngờ nhỏ, quãng nghỉ sau đỉnh, kẻ săn đuổi, phần thưởng khi ở lại lâu, nhà có dấu hiệu theo hệ.
- **Đã xác nhận:** game nạp và biên dịch được với các file này (một lần mở `qa/events_shots.gd`). Lần đó hết 100 giây khi còn đang dựng bản đồ, nên **chưa có ảnh nào và chưa thấy phần mới nào chạy**.
- **Chưa làm:** xem ảnh kẻ săn đuổi, nhà có dấu hiệu, pháo sáng; so với `references/`; đo tốc độ khung hình; chỉnh số.
- **Lỗi của file khác thấy trong lần mở đó:** `game/street_props.gd:497` nhân hai chuỗi (`draw`, gọi từ `area_build.gd:189`).

## Đợt 25/12: sự kiện của lượt thường, quay lại ở khu sau

- **Rút:** 59/80 sự kiện vào lượt thường (trước là 35). Tám cái mua bán bỏ hẳn, mười ba cái trùng ý chỉ còn trong Endless. Bảng đầy đủ ở [docs/Events.md](../Events.md). Rút theo loại khu, hệ của khu và số khu. Tám sự kiện gần nhất nằm trong hồ sơ (`account.calls`).
- **Quay lại:** sáu mạch nối sang khu sau, một mạch một lúc, lưu trong `op.s.thread`. Ổ zombie bỏ lại thì to lên, người được cứu và drone thì quay lại giúp.
- **Thưởng:** món gắn súng đúng thứ sự kiện nói tới, trong hạn mức `bag.gd`. Hết hạn mức thì trả phế liệu.
- **Nâng 13 sự kiện:** 5, 9, 11, 22, 23, 37, 46, 50, 55, 58, 64, 68, 75.
- **File sửa:** game/events.gd, encounters.gd, encounter_props.gd, sáu dòng dịch trong game/locale.gd, qa/events_mix.gd (cho phép mạch quay lại và số 75). File mới: qa/event_life.gd, qa/event_sheet.gd.

- **Chỗ đặt:** từ khi bản đồ mở rộng, địa chỉ nằm cách điểm xuất phát 55–170 m nên sự kiện rơi vào đường dự phòng, tức ngay trước mặt (8 m), đè lên điểm truyện hoặc xa tới 76 m. Giờ lấy thêm điểm trên đường quanh nơi xuất phát, quanh điểm trống 2 m.

### Chỗ nối với file khác

- `events.gd` thêm tạm một kiểu vào `op.s.beats` (`lend`, `give_back`, bảng `LIKE`) để `rhythm.gd` không rút giữa vùng giống sự kiện vừa chơi. Ai đổi tên kiểu trong `rhythm.gd` thì sửa `LIKE`.
- Sự kiện đóng trong `op.prepare` (`director.withdraw`) trước khi `beat.choose` chạy, nên hai thứ không chồng thời gian.
- Endless và luật khu 25 (`underground.gd`: `calls`, `AIR`) không đổi.

### Đã chạy (25/12, không hiện cửa sổ)

- `qa/event_life.gd`: ĐẠT. 1600 lần rút ra 59 sự kiện khác nhau, nhiều nhất 88 lần (số 0), 85% đúng loại khu, trung bình 0,09 sự kiện trùng với lượt trước, 185 lần quay lại trong 400 lượt, không có mua bán. 24 sự kiện mới mở: chờ, bắt đầu, lưu và dựng lại, xong, bỏ đi. Sáu mạch quay lại, trong đó hai mạch qua lưu và tải thật.
- `qa/event_life.gd` với `QA_PART=p`: ĐẠT ở cả 33 khu, bốn lần chạy, cách 27–39 m.
- `qa/events_mix.gd` với `QA_PART=p` (danh sách rút): ĐẠT. Các phần khác chưa chạy lại.
- Đã xem `qa/event-sheet.jpg` (16 cảnh ở khu y tế) và `qa/event-sheet-places.jpg` (4 khu).

### Chưa làm

- Chưa chạy lại contracts, consequences, calls, encounter_save, operation. Chưa chơi trọn một lượt, chưa chơi sự kiện nối với giữa vùng thật, chưa thử trên điện thoại, chưa đo khung hình.
- Số chưa chỉnh: tốc độ vỡ bọc và tan băng, máu ổ lớn 520·(1+0,3·khu), trọng số rút.
- Apex hoặc ổ lớn bỏ lại thì vẫn ở trên bãi khi gọi trực thăng.
