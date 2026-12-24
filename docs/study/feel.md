# Cảm giác chơi: bấm, chạy, ngắm, bắn, né (24/12/2026)

## Học được gì

- Độ trễ dưới khoảng 100 ms thì người chơi thấy là tức thì ([InformIT](https://www.informit.com/articles/article.aspx?p=1272554)). Cách đo: đếm khung hình từ lúc bấm tới lúc thấy kết quả ([Game Developer](https://www.gamedeveloper.com/design/measuring-responsiveness-in-video-games)).
- Bấm hơi sớm vẫn phải được tính. Một ví dụ dùng cửa sổ 0,12 giây, và lần bấm đã dùng thì phải xóa để không thành hai ([Input buffering](https://medium.com/@yosispring/input-buffering-action-canceling-and-also-forbidden-knowledge-47a3f8a95151), [bản Godot](https://uhiyama-lab.com/en/notes/godot/jump-feel-coyote-time-buffer/)).
- Vlambeer: đẩy máy quay ngược hướng bắn, dừng hình rất ngắn khi trúng, giữ lại xác và vỏ đạn ([bài tóm tắt](https://gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games), [giáo trình](https://medienwissenschaft.uni-bayreuth.de/wp-content/uploads/GxD-10-Game-Feel.pdf)).
- Enter the Gungeon: nửa đầu cú lăn là bất tử, chạm đất thì hết ([blog của nhóm phát triển](https://blog.playstation.com/?p=172163)). Người chơi Hades II phàn nàn về độ trễ của cú lướt ([thảo luận](https://steamcommunity.com/app/1145350/discussions/0/4357872738330399478)). Đây là ý kiến người chơi, không phải số liệu của hãng.
- Brawl Stars: chạm nhanh vào cần bắn thì tự ngắm mục tiêu gần nhất, kéo thì ngắm tay ([Pocket Tactics](https://www.pockettactics.com/brawl-stars/download)).
- Trợ ngắm nên dò theo hình nón và tắt được ([Rogue Star Rescue](https://chuteapps.itch.io/rogue-star-rescue/devlog/68507/effective-aim-assist-in-2d-shooters)). Hướng ngắm nên xoay dần, không nhảy ([bài về hai cần](https://gamedeveloper.com/design/everything-i-learned-about-dual-stick-shooter-controls)).
- Tiếng súng gồm tiếng nổ đầu, thân, cơ khí và đuôi vang ([Splice](https://splice.com/blog/design-weapon-sound-video-games/)). SYNTHETIK làm nhịp súng khác nhau bằng độ giật và thao tác nạp ([trang vũ khí](https://www.synthetikgame.com/weapons)).

Không tìm được số liệu chính thức của Nuclear Throne, Helldivers, Killing Floor và Archero.

## Số đo

Đo bằng `qa/feel_time.gd` ở bước 1/120 giây, chạy không cửa sổ. Đây là thời gian trong game, chưa tính độ trễ của màn hình và bàn phím.

| Việc | Trước | Sau |
|---|---|---|
| Bấm tới phát bắn | 8 ms | 8 ms |
| Bấm và nhả trong cùng một khung hình | mất phát bắn | 8 ms |
| Bấm khi súng còn 100 ms mới sẵn sàng | mất | bắn sau 92 ms |
| Bấm khi còn 120 ms mới nạp xong | mất | bắn sau 108 ms |
| Bấm tới lúc lướt | 8 ms | 8 ms |
| Bấm lướt khi còn 120 ms mới hồi | mất | lướt sau 125 ms |
| Đi gần nửa cú lướt khi đang dừng hình 110 ms | 200 ms | 92 ms |
| Đẩy cần tới 90% tốc độ | 9 ms | 34 ms (cố ý, có đà) |
| Nhả cần tới lúc đứng yên | 0 ms | 50 ms (cố ý) |
| Kéo ngón ngược lại để quay đầu, khi ngón đã trôi 260 px | 304 px | 140 px |
| Tốc độ khi đẩy cần 60% | 62% | 100% |
| Chạm nhanh nửa màn hình ngắm | không có gì | bắn sau 8 ms vào con gần nhất |
| Bước nhảy lớn nhất của trợ ngắm khi xoay 1 độ | 24,6 độ | 7,6 độ (3,2 độ nếu có một con) |
| Trúng đạn: phần giật ngay khung hình đầu | 4% | 51% |
| Trúng đạn tới lúc giật mạnh nhất | 75 ms | 42 ms |

Trước khi sửa, đo trong cửa sổ từ lúc bấm tới khung hình vẽ xong: giữa 47,7 ms, lần chậm nhất 4974 ms (phát đầu tiên). Máy lúc đó đang chạy nhiều phiên khác. Chưa đo lại sau khi sửa.

## Đã đổi

- `feel.gd` nhớ lần bấm trong 0,18 giây cho bắn và lướt. Lướt luôn cắt ngang lúc dừng hình. Nạp đạn vốn đã nhận ngay lúc bấm nên không cần xếp hàng.
- Lướt nhanh lúc đầu rồi chậm lại, vẫn dài 2,6 m ở mọi tốc độ khung hình. Hết lướt còn 0,06 giây không trúng đòn.
- Trợ ngắm kéo hết sức khi gần mục tiêu và yếu dần về 0 ở mép. Nó đổi mục tiêu khi ngón tay chỉ rõ sang con khác. Cần phải của tay cầm giờ cũng có trợ ngắm.
- 18 nhóm súng có độ giật tay, độ đẩy máy quay và độ rung điện thoại riêng, đều nhẹ.
- Tiếng mới: lướt, viên cuối, hạ gục (cao dần khi hạ liên tiếp), đạn vào Alpha. Vài viên cuối kêu cao dần.
- Zombie trúng đạn sáng lên 2–4 khung hình. Mức đồ họa thấp thì tắt.
- Máu dưới 34%: mép màn hình đỏ theo nhịp tim. Tắt rung thì mép đỏ đứng yên.
- Khung nhìn nghiêng tối đa 1,7 m về phía đang ngắm. Tắt rung thì không nghiêng.
- Zombie thường giơ tay 0,18 giây rồi mới gây sát thương. Trước đây chạm là mất máu ngay. Lùi hoặc lướt ra kịp thì không trúng. Game dễ hơn một chút, cần xem lại khi cân bằng.
- `kindle()` trước đây vẽ shader kiểu kết hợp bằng mesh lẻ trong khi game vẽ theo lô, nên có thể đã làm nóng nhầm bản. Giờ nó vẽ đúng kiểu (lô, bóng đổ, có đèn) và chạy cả ngoài các khu. Mức lợi chưa đo.

## Còn thiếu

Xem `docs/progress/feel.md`, mục "To run later".
