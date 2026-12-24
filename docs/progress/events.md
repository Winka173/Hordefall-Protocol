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
