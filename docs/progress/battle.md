# battle — địch, đồng đội, chọn mục tiêu (audit 2, 3, 12, 14, 16, 18)
## Đã làm, đã qua qa/allies.gd
- Chọn mục tiêu theo điểm: khoảng cách, sát thương vừa nhận, vai đồng đội, loài địch; giữ mục tiêu 1,8 s, tối đa khoảng 3 địch mỗi đồng đội (`game/targets.gd`).
- Một cửa sát thương cho đồng đội: `op.team.strike / lane / sweep / hurt` (`game/squad.gd`). Đã nối đòn Alpha (cả quake, beam, đạn), vùng báo, lửa, axit, nổ, đòn feral.
- Drone chỉ bị cắn bởi loài nhảy vồ, hoặc trúng đạn, điện, nổ. Đạn nổ của người chơi không giết đồng đội.
- Đồng đội có giáp, khiên, né vùng báo; Swarm Drone gồm 4 thân (`game/swarm.gd`); vật phẩm kế thừa theo bảng (`game/inherit.gd`).
- Elite giữ kỹ năng loài, luân phiên với hiệu ứng; Apex mạnh và rộng hơn.
- Screech Hunter (nêm choáng), Bone Shooter (xương xuyên hàng), Gasbag (mây khí nở, cháy được): `game/barrage.gd`, có lưu và nạp.
- Địch ngoài màn hình (21 m) mô phỏng 1/3 nhịp, đang ngủ 1/8 nhịp.
## Chưa làm
- So sánh cân bằng năm lớp sau thay đổi (qa/balance.gd); chưa xem ảnh.
- `Inherit.text` chưa hiện trong sổ tay.
## Bước tiếp
- Chạy qa/balance.gd danger 2, seed 5247 và 811, job 3 1 2 10 8; so với số trong phần dưới.
