# Cân bằng: số đo bằng bot, 25–26/12/2026

Bot (`qa/bot.gd`) chơi trọn bốn khu ở mức Chuẩn (`QA_DANGER=1`) trên bản `726f2f0`. Đo dở 23 trên 32 lượt thì chủ dự án yêu cầu dừng chạy thử. **Chưa chỉnh con số nào theo bảng này.**

- 22 lượt thắng, 1 lượt chết (Engineer, chết vì lửa ở khu 3).
- Một lượt dài 877–1152 giây trong game, tức 15–19 phút, hạ 420–588 zombie. Bot không đọc thẻ và không đi lạc, nên người thật sẽ lâu hơn. Chưa đo với người thật.
- Chưa đo: Technomancer (13), Scavenger (14), Gambler (15); mức Dễ và Khó; Vô tận.

| Lớp | Seed | Kết quả | Giây | Hạ | Sát thương nhận ở khu 1 / 2 / 3 / 4 |
| --- | --- | --- | --- | --- | --- |
| Assault (0) | 4242 | thắng | 973 | 480 | 101 / 82 / 16 / 74 |
| Engineer (1) | 4242 | chết vì lửa | 924 | 464 | 31 / 23 / 0 |
| Engineer (1) | 808 | thắng | 1051 | 457 | 0 / 0 / 0 / 160 |
| Drone Operator (2) | 4242 | thắng | 934 | 449 | 22 / 7 / 0 / 0 |
| Drone Operator (2) | 808 | thắng | 1105 | 441 | 0 / 0 / 9 / 112 |
| Commander (3) | 4242 | thắng | 877 | 467 | 68 / 165 / 0 / 97 |
| Commander (3) | 808 | thắng | 1013 | 482 | 44 / 0 / 25 / 208 |
| Juggernaut (4) | 4242 | thắng | 1138 | 588 | 8 / 47 / 153 / 40 |
| Juggernaut (4) | 808 | thắng | 1068 | 479 | 12 / 49 / 0 / 180 |
| Mutant (5) | 4242 | thắng | 988 | 506 | 24 / 93 / 8 / 32 |
| Mutant (5) | 808 | thắng | 1011 | 463 | 0 / 0 / 39 / 27 |
| Sniper (6) | 4242 | thắng | 1024 | 505 | 8 / 34 / 0 / 282 |
| Sniper (6) | 808 | thắng | 951 | 473 | 21 / 28 / 7 / 81 |
| Demolitionist (7) | 808 | thắng | 1022 | 473 | 39 / 7 / 51 / 37 |
| Medic (8) | 4242 | thắng | 1146 | 549 | 9 / 7 / 74 / 100 |
| Medic (8) | 808 | thắng | 1152 | 494 | 9 / 46 / 18 / 131 |
| Berserker (9) | 4242 | thắng | 948 | 455 | 95 / 72 / 0 / 133 |
| Berserker (9) | 808 | thắng | 1070 | 433 | 0 / 0 / 16 / 247 |
| Necromancer (10) | 4242 | thắng | 1045 | 532 | 17 / 47 / 35 / 17 |
| Necromancer (10) | 808 | thắng | 1051 | 471 | 36 / 40 / 26 / 96 |
| Alchemist (11) | 4242 | thắng | 922 | 420 | 42 / 70 / 5 / 30 |
| Alchemist (11) | 808 | thắng | 1031 | 431 | 12 / 0 / 0 / 112 |
| Phantom (12) | 4242 | thắng | 956 | 491 | 65 / 58 / 6 / 0 |

## Đọc bảng này thế nào

- Chưa thấy lớp nào yếu hẳn: thời gian và số zombie hạ được chênh nhau ít. Mỗi lớp mới có một hoặc hai lượt.
- Khu 1–3 nhẹ tay với bot, khu 4 mới nặng. Bot ngắm chuẩn hơn người, nên **chưa kết luận là game dễ**.
- Nếu người chơi thật cũng thấy dễ: tăng sức ép ở khu 2 và 3 trước, giữ nguyên khu 1 cho người mới và khu 4.

Chạy lại một lượt: `QA_BATTLE_SEED=4242 QA_JOB=13 QA_ROOMS=4 QA_DANGER=1` với `qa/bot.gd --headless`, khoảng hai phút rưỡi.
