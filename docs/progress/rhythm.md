# Nhịp vùng, thời lượng, lượt đầu (25-12-2026)

## Phần giữa vùng: `game/rhythm.gd` (`expedition.beat`)
Mỗi vùng rút một kiểu theo khu (`Tactics.HABITAT`) và seed, không trùng trong lượt (`op.s.beats`).
- `front` chạy tới bãi đáp, đạn pháo nổ dọc đường phía sau
- `masts` thắp 2–3 cột đèn, đứng cạnh là thắp
- `truck` hộ tống xe tải trên đường, xe cháy thì lối thoát chuyển tới xác xe
- `dark` mất điện, đứng cạnh máy phát là nổ máy, hết xăng phải quay lại (từ vùng 2)
- `nest` 3–4 ổ sinh zombie, đốt nhanh thì đợt tấn công nhỏ hơn
- `hunt` Alpha tới sớm, bỏ chạy ba lần, lần theo vết máu (từ vùng 2)
- `siege` giữ một ngôi nhà, ba mảng tường vỡ dần
- `hounds` năm bầy chó, mỗi bầy một hướng
- `hold` kiểu cũ. Vùng đầu của lượt đầu tiên luôn dùng kiểu này.

Pha của `expedition.gd` giữ nguyên. Quá 210 giây thì Alpha tới dù việc chưa xong. Gọi ở bãi có hợp đồng thì chỉ rút `dark`, `nest`, `hunt`, `hounds`, `hold`. Lưu ở `record.beat`, bản lưu cũ chơi như `hold`.
Test giữ kiểu cũ, `QA_RHYTHM=1` bật. Bot bật sẵn: `QA_RHYTHM=0` tắt, `QA_BEAT=front,nest` ép kiểu, `QA_MAP=23` mở thẳng một vùng.

## Lượt đầu: `game/first_run.gd` (`op.s.first`)
Chỉ khi hồ sơ chưa có lượt nào. Bốn cảnh, không chữ: một con đi chậm; một con báo trước rồi lao; thùng nổ giữa năm con đang ăn; Cuộn Dây nằm trước sáu con đứng trong vũng nước. Sau 72 giây có con mang Gân để ghép hệ và dạng. Mỗi cảnh hết khi hạ xong, hết giờ (15–34 giây) hoặc đã đi xa 34 m.

## Kiểm tra
- `qa/rhythm.gd`: 8 kiểu trên khu 12 và dải cũ 11: bắt đầu, lưu và tải giữa chừng, thắng, tới được lối thoát. 24 lượt rút không trùng kiểu. `front` không vừa dải cũ.
- `qa/first_run.gd`: ba seed chơi theo cảnh, một lượt chỉ chạy, một lượt đã từng thắng.
- PASS với `QA_RHYTHM=1` (bản mới nhất): operation, expedition_save, persistence.
- PASS ở kiểu cũ, chạy trước lần chỉnh cuối: expedition (cần cửa sổ), survive, advance, two_alphas, contracts, waiting, words, endless.
- Bot đi từ góc xa về lối thoát trên khu 10, 17, 20, 21, 23: 23–46 giây, không kẹt.
- Đã xem ảnh cả 8 kiểu và 4 cảnh đầu. Chưa thử trên điện thoại.

## Thời lượng (bot, độ khó 3, giây chơi, không tính màn hình và phim)
- Seed 5247: kiểu cũ 952, nhịp mới 1032 và 1174 (lượt sau có khoảng 150 giây kẹt).
- Seed 911: kiểu cũ 1107, nhịp mới 1079. Nhịp mới đổi cách chơi, gần như không làm lượt dài hơn.
- Mỗi vùng khoảng 200–310 giây, tức 16–18 phút cho bốn vùng.
- Mở ở khu 23, seed 5247: khu 23 `hold` 266, khu 10 `nest` 234, khu 27 `dark` khoảng 265. Vùng 4 không đo được vì một tệp khu đang được sửa lúc nạp.

## Còn yếu
- Chưa có người chơi thật. Mốc 20–30 phút cho người chỉ suy ra từ bot, chưa đo.
- Seed 4242: bot chết ở vùng 4 (`dark`). Bot đã sửa cách giữ máy phát, chưa chạy lại seed đó.
- `siege` cần nhà nguyên trong 43 m, `truck` cần đường trong 20 m, `front` cần 56 m đường. Không có thì rút kiểu khác.
- Xe tải không va chạm với zombie và xác xe. Cột đèn có thể mọc trong cửa hàng.
