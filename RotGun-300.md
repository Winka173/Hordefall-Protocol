# RotGun • 300 đề xuất cho bản chơi tiếp theo

Giữ góc máy chéo từ trên xuống, nhân vật low-poly, màu xe đỏ gạch, cỏ ô liu và đêm xanh thẫm của sáu ảnh gốc. Tạo sức nặng cho phát bắn bằng chuyển động của súng, phản ứng của địch và môi trường. Khi tắt rung màn hình, từng khẩu vẫn phải có cảm giác riêng.

## Thứ tự thử nghiệm

- **Đợt 1 • Cảm giác bắn** — #001–006, #011–014, #041–042 và #241. Xả trọn băng rifle, bắn shotgun cự ly gần, thử lại khi tắt rung. So sánh cả độ ổn định tâm ngắm và thời gian mỗi khung hình.
- **Đợt 2 • Cây xăng** — #021–028, #043, #081, #141 và #271. Dụ bầy vào giữa các trụ bơm, bắn thủng bình gas rồi châm lửa. Thử cùng tình huống ban ngày và trong phòng mất điện.
- **Đợt 3 • Ghép đồ** — #015, #111–114, #121, #123, #207 và #220. Nhặt tay, chọn ô, ghép với mắt, dùng phát bồi rồi ném để thoát vây.
- **Đợt 4 • Nội dung** — thử trước #051, #061, #064, #082, #083, #102, #131 và #151. Đo xem mỗi món hoặc đối thủ mới thay đổi cách di chuyển, ngắm và chọn mục tiêu ra sao.

Các con số về thời gian, góc giật và hiệu năng là mục tiêu thử nghiệm. P0 là việc cần kiểm tra trước phát hành, P1 là nội dung ưu tiên mở rộng, P2 là thử nghiệm dài hạn. Mã mỗi mục trùng với mã trong bảng Excel.

## Cảm giác bắn

- [ ] **001 · P0 · Tách độ giật súng khỏi camera** — Giữ camera yên khi xả hết băng rifle. Chỉ cho nòng súng lùi và vai nhún nhẹ.
- [ ] **002 · P0 · Hạ độ giật thân người** — Thử giảm khoảng 80% góc bật thân hiện tại. Bàn chân trụ chắc, đầu giữ hướng ngắm.
- [ ] **003 · P0 · Làm mượt nhịp hồi súng** — Cho súng lùi nhanh, hồi mềm trong 80–130 ms. Bắn liên thanh vẫn giữ nòng gần tâm.
- [ ] **004 · P0 · Ổn định tâm ngắm** — Giữ chuột đứng yên và bắn vào bia. Tâm ngắm phải đứng tại cùng một điểm khi màn hình rung.
- [ ] **005 · P0 · Giữ nhịp bắn ở 30 FPS** — Đo thời gian xả một băng ở 30, 60 và 120 FPS. Độ lệch mục tiêu dưới 5%.
- [ ] **006 · P0 · Thanh chỉnh rung** — Thêm mức tắt, nhẹ, vừa và mạnh. Mặc định nhẹ, lưu lựa chọn sau khi thoát.
- [ ] **007 · P1 · Độ nảy riêng từng súng** — Pistol nảy cổ tay, shotgun đẩy vai, súng phun lửa chỉ rung đầu vòi.
- [ ] **008 · P1 · Báo đạn sắp cạn** — Ba viên cuối có tiếng kim loại khô và đèn báo cạnh ổ đạn.
- [ ] **009 · P1 · Đổi súng khi đang nạp** — Rút súng phụ ngay lúc nguy cấp. Khi quay lại, súng chính giữ đúng số viên còn lại.
- [ ] **010 · P1 · Tâm ngắm theo độ tản** — Vòng ngắm nở theo loạt bắn và co lại khi nhả cò. Shotgun hiển thị cả góc chùm đạn.

## Máu và phản ứng trúng đạn

- [ ] **011 · P0 · Máu phun theo hướng đạn** — Mỗi phát trúng tạo một vệt ngắn phía sau vết thương và vài giọt văng lệch, nhìn rõ khi thu nhỏ.
- [ ] **012 · P0 · Vết máu bám nền** — Đạn trúng khi zombie còn sống cũng để lại vệt trên đường. Vệt cũ sẫm dần và mờ đi.
- [ ] **013 · P0 · Phản ứng đúng vùng trúng** — Vai lệch khi trúng tay, đầu hất khi trúng đầu, thân gập khi trúng bụng.
- [ ] **014 · P0 · Gộp phản ứng đạn ghém** — Một phát shotgun tạo một cú bật mạnh và một quạt máu, gộp sát thương từ các viên ghém.
- [ ] **015 · P1 · Bắn rụng tay** — Zombie cụt tay đổi tư thế và mất đòn vồ ở phía đó. Cánh tay rơi trở thành vật phẩm.
- [ ] **016 · P1 · Bắn gãy chân** — Zombie chuyển sang bò và có thể luồn dưới gầm xe. Vẫn thấy rõ trên nền tối.
- [ ] **017 · P1 · Phá giáp từng mảng** — Mũ sắt văng ra trước khi đầu lộ. Tia lửa chuyển sang máu khi xuyên giáp.
- [ ] **018 · P1 · Hạ gục theo lực đạn** — Pistol làm khuỵu gối, shotgun hất ngã, đạn xuyên kéo xác theo hướng bắn.
- [ ] **019 · P1 · Máu theo loài** — Máu đỏ sẫm cho zombie thường, dịch vàng cho loại nhiễm độc, dầu đen cho thợ máy.
- [ ] **020 · P1 · Tuỳ chọn mức máu** — Ba mức đầy đủ, giảm và tắt. Mức tắt dùng bụi và chuyển động để báo trúng.

## Cháy nổ và phá huỷ

- [ ] **021 · P0 · Vụ nổ nhiều lớp** — Lõi trắng vàng loé ngắn, cầu lửa cam cuộn lên, khói đen trôi và tàn lửa rơi xuống.
- [ ] **022 · P0 · Sóng xung kích** — Một vòng bụi ép sát mặt đường, cỏ rạp theo bán kính nổ, mảnh vỡ bật khỏi tâm.
- [ ] **023 · P0 · Nổ dây chuyền** — Đặt ba thùng gần nhau ở cây xăng. Mỗi thùng bén lửa sau 0,15–0,3 giây và chỉ nổ một lần.
- [ ] **024 · P0 · Ánh sáng từ vụ nổ** — Ánh cam hắt lên xe và xác trong phòng tối. Hạ sáng nhanh để giữ rõ vùng nguy hiểm.
- [ ] **025 · P0 · Lực hất của vụ nổ** — Zombie gần tâm bay xa, zombie ngoài rìa lảo đảo. Hiển thị hướng đẩy rõ khi tắt rung.
- [ ] **026 · P1 · Xe bốc cháy** — Khói thoát từ nắp ca-pô rồi mới nổ. Xe cháy trơ khung vẫn có thể làm vật cản.
- [ ] **027 · P1 · Vệt xăng bắt lửa** — Bắn thủng trụ bơm để xăng chảy. Một phát đạn lửa có thể đốt dọc cả vệt.
- [ ] **028 · P1 · Mảnh vỡ theo vật liệu** — Kính vỡ thành mảnh sáng, bao cát bung bụi, gỗ tách thanh và kim loại bắn tia lửa.
- [ ] **029 · P1 · Dấu cháy sau nổ** — Để lại quầng đen, thép đỏ nguội dần và khói mỏng. Màu vòng axit vẫn nổi bật.
- [ ] **030 · P1 · Nổ riêng cho từng bộ phận** — Tay đấm văng địch, đầu gào phát sóng âm, tuỷ bắn mảnh xương, túi mật văng axit.

## Hình ảnh và chuyển động

- [ ] **031 · P0 · Giữ bảng màu gốc** — Đối chiếu cùng góc máy với sáu ảnh. Giữ nhựa đường xám tím, cỏ vàng ô liu, xe đỏ gạch và đêm xanh thẫm.
- [ ] **032 · P0 · Phân biệt nhân vật chính** — Giữ khăn đỏ, ba lô nâu và vai áo xanh rêu. Thêm viền sáng khi bị đám đông che.
- [ ] **033 · P0 · Hoạt ảnh chạy ngang** — Chân bước theo hướng chạy, vai xoay theo hướng bắn. Hạn chế trượt chân lúc đổi hướng.
- [ ] **034 · P1 · Dáng đi theo từng loài** — Kẻ què kéo chân, loại lao nhanh chạy chúi, loại nặng lắc vai. Nhận diện được từ bóng đổ.
- [ ] **035 · P1 · Thay băng bằng tay** — Tay trái tháo băng cũ và đẩy băng mới vào. Âm chốt khớp với lúc đạn cập nhật.
- [ ] **036 · P1 · Hơi nóng đầu nòng** — Sau loạt dài, nòng súng sẫm đỏ và nhả khói khi dừng bắn.
- [ ] **037 · P1 · Vỏ đạn có trọng lượng** — Vỏ xoay, chạm đường rồi nảy một lần. Vỏ shotgun to, thân đỏ và đáy đồng.
- [ ] **038 · P1 · Vật cản che người** — Làm mờ phần mái xe hoặc biển hiệu che nhân vật. Khôi phục khi đi qua.
- [ ] **039 · P1 · Đèn pin trong khói** — Hạt bụi chỉ nổi trong chùm sáng. Cột và thùng xe cắt mép sáng theo hình vật cản.
- [ ] **040 · P2 · Địa hình có dấu vết** — Vệt lốp, bùn khô, vết kéo lê và vỏ đạn cũ dẫn mắt tới nơi từng xảy ra giao tranh.

## Âm thanh và độ rung

- [ ] **041 · P0 · Phân lớp tiếng súng** — Ghép tiếng nổ đầu nòng, tiếng máy súng và tiếng vọng ngắn. Rifle nghe rõ nhịp khi bắn cả băng.
- [ ] **042 · P0 · Âm báo trúng đích** — Thịt, xương, giáp và tường có tiếng khác nhau. Giữ rõ tiếng trúng khi nhiều súng cùng nổ.
- [ ] **043 · P0 · Âm thanh vụ nổ** — Một tiếng rạn ngắn đi trước tiếng trầm, sau đó là kính và kim loại rơi rải rác.
- [ ] **044 · P1 · Tiếng gầm có hướng** — Phân biệt chó áp sát bên trái với zombie nặng sau lưng bằng vị trí âm thanh.
- [ ] **045 · P1 · Dấu hiệu trước đòn đặc biệt** — Tiếng hít của kẻ gào, tiếng ục của túi axit, tiếng kéo xích của tên đồ tể.
- [ ] **046 · P1 · Nhạc theo mật độ địch** — Thêm trống khi bị vây, hạ nhạc lúc dọn phòng và chuyển nhịp khi boss đổi pha.
- [ ] **047 · P1 · Chất âm theo địa điểm** — Bến xe vang kim loại, cánh đồng thoáng, tầng hầm có tiếng vọng dài.
- [ ] **048 · P1 · Rung tay cầm theo bên** — Bắn rung nhẹ tay phải, đòn đánh rung theo phía bị trúng. Có thể tắt riêng.
- [ ] **049 · P1 · Ưu tiên âm cảnh báo** — Khi nhiều vụ nổ chồng nhau, hạ tiếng nền để vẫn nghe tiếng báo lao tới.
- [ ] **050 · P2 · Radio sinh tồn** — Mỗi khu mở một đoạn bộ đàm ngắn hé lộ đường đi hoặc điểm yếu của boss.

## Súng mới

- [ ] **051 · P1 · Revolver ổ sáu viên** — Đạn xuyên mũ, lực hất mạnh, nạp từng viên. Có thể ngắt nạp để bắn ngay.
- [ ] **052 · P1 · Tiểu liên đôi** — Hai băng thay luân phiên, bắn liên tục ở cự ly gần nhưng tản rộng khi chạy.
- [ ] **053 · P1 · Carbine ba viên** — Giữ tâm đủ lâu để viên thứ ba xuyên giáp. Hợp người thích bắn từng nhịp.
- [ ] **054 · P1 · Súng trường đòn bẩy** — Mỗi lần lên đạn đẩy lùi mục tiêu gần nhất bằng báng nếu bị áp sát.
- [ ] **055 · P1 · Súng máy dây đạn** — Bắn lâu tăng tốc và nhiệt. Khi đứng trụ, đường đạn hẹp dần.
- [ ] **056 · P1 · Súng bắn tỉa** — Ngắm xuyên theo đường laser. Nạp lực càng lâu, số mục tiêu có thể xuyên càng nhiều.
- [ ] **057 · P1 · Shotgun hai nòng** — Bắn cả hai nòng khi nhấn giữ. Cú đẩy mở đường thoát khỏi đám đông.
- [ ] **058 · P2 · Súng hơi giảm thanh** — Hạ mục tiêu lẻ mà ít thu hút bầy đang ngủ. Nạp lại áp suất giữa các loạt.
- [ ] **059 · P2 · Súng trường ổ xoay** — Mỗi khoang mang một loại đạn. Đổi thứ tự đạn ở bàn chế tạo trước khi vào phòng.
- [ ] **060 · P2 · Súng săn nòng loe** — Nhồi phế liệu thu được để bắn chùm mảnh rộng. Tốn tài nguyên mua đồ.

## Vũ khí đặc biệt

- [ ] **061 · P1 · Súng phóng lựu** — Đạn nảy một lần rồi nổ, có đường ngắm cong để bắn qua xe.
- [ ] **062 · P1 · Súng phóng tên lửa** — Tên lửa bay thẳng, khói dày, gây sát thương diện rộng. Bắn sát tường có rủi ro.
- [ ] **063 · P1 · Súng đinh** — Ghim zombie vào cửa hoặc vách. Địch phía sau phải đi vòng qua xác.
- [ ] **064 · P1 · Súng điện** — Dòng điện nhảy qua mục tiêu đứng gần nhau và lan xa hơn trên nền ướt.
- [ ] **065 · P1 · Súng đóng băng** — Tích lạnh để làm đông đám đông. Shotgun đập vỡ băng thành mảnh gây sát thương.
- [ ] **066 · P1 · Nỏ thu hồi tên** — Mũi tên ghim nhiều địch. Khi gọi về, tên gây sát thương lần nữa trên đường quay lại.
- [ ] **067 · P2 · Máy phóng đĩa cưa** — Đĩa bật giữa các bức tường, mạnh trong hành lang hẹp.
- [ ] **068 · P2 · Súng móc xích** — Kéo zombie nhỏ về gần hoặc kéo người chơi về phía vật nặng.
- [ ] **069 · P2 · Pháo âm thanh** — Đẩy lùi cả hàng địch vào bẫy. Tăng lực khi bắn sát vách.
- [ ] **070 · P2 · Súng ký sinh** — Cấy trứng vào một mục tiêu. Khi vật chủ chết, ấu trùng tấn công bầy gần nhất.

## Đồ ném và dụng cụ

- [ ] **071 · P1 · Lựu đạn hẹn giờ** — Giữ để rút ngắn thời gian chờ. Hiện đồng hồ cạnh quỹ đạo ném.
- [ ] **072 · P1 · Chai xăng** — Tạo bức tường lửa ngắn để cắt đường truy đuổi.
- [ ] **073 · P1 · Mìn định hướng** — Đặt ở cửa, kích hoạt theo hình quạt khi bầy tràn qua.
- [ ] **074 · P1 · Pháo sáng** — Soi một vùng trong phòng tối và thu hút địch về điểm rơi.
- [ ] **075 · P1 · Mồi nhử phát tiếng** — Đặt radio hỏng cạnh thùng phuy, chờ bầy tụ lại rồi kích nổ.
- [ ] **076 · P1 · Bình chữa cháy** — Dập lửa, đẩy lùi zombie và tạo màn bụi trắng ngắn.
- [ ] **077 · P1 · Hàng rào gấp** — Chặn một lối vào trong vài giây. Zombie nặng có thể phá nhanh.
- [ ] **078 · P2 · Tháp súng phế liệu** — Chọn góc quét khi dựng. Có thể tháo lấy lại một phần vật liệu.
- [ ] **079 · P2 · Búa phá cửa** — Vung chậm, hất nhiều mục tiêu và mở lối tắt qua ván gỗ.
- [ ] **080 · P2 · Cưa máy** — Giữ để xẻ đường qua bầy. Tiếng động sẽ thu hút những đợt tiếp viện.

## Zombie đặc chủng

- [ ] **081 · P1 · Kẻ ôm bình gas** — Bình đỏ sau lưng nổ khi trúng đạn. Bắn chân để giữ nó lại giữa bầy.
- [ ] **082 · P1 · Kẻ gào gọi đàn** — Phồng cổ và đứng yên trước khi hét. Bắn trúng cổ để cắt tiếng.
- [ ] **083 · P1 · Cảnh sát chống bạo động** — Khiên chặn đạn phía trước. Bắn chân, đi vòng hoặc dùng đạn nảy.
- [ ] **084 · P1 · Kẻ bò gầm xe** — Ẩn dưới xe, bàn tay thò ra báo trước khi vồ vào chân.
- [ ] **085 · P1 · Người nhảy mái** — Bóng tròn thu nhỏ dần dưới điểm tiếp đất. Có thể bắn hạ giữa không trung.
- [ ] **086 · P1 · Kẻ kéo lưỡi** — Kéo người chơi về bầy. Bắn đứt lưỡi để thoát và nhặt bộ phận.
- [ ] **087 · P1 · Mẹ ổ trứng** — Mang bọc trứng trên lưng. Phá bọc trước khi trứng nở thành đàn nhỏ.
- [ ] **088 · P1 · Thợ hàn** — Mặt nạ phản đạn, bình nhiên liệu bên hông rò lửa khi bị bắn.
- [ ] **089 · P1 · Xác bất động** — Giả chết trong đống xác. Tiếng thở khò khè và ngón tay động đậy để lộ vị trí.
- [ ] **090 · P1 · Kẻ giáp xương** — Giáp mọc lại nếu rời giao tranh. Dồn đạn vào cùng một mảng để phá.

## Biến thể thay đổi chiến thuật

- [ ] **091 · P1 · Bác sĩ nhiễm bệnh** — Khâu hồi máu cho đồng loại. Phá hộp cứu thương để ngắt hiệu ứng.
- [ ] **092 · P1 · Kẻ tắt đèn** — Hút điện quanh trụ đèn. Hạ nó để bật sáng cả khu trong vài giây.
- [ ] **093 · P1 · Chó đầu đàn** — Tru gọi hai hướng tấn công. Hạ đầu đàn khiến chó con mất nhịp phối hợp.
- [ ] **094 · P1 · Xác phình khí** — Khi chết để lại đám khí dễ cháy. Dùng lửa đốt từ xa hoặc dụ bầy đi qua.
- [ ] **095 · P2 · Kẻ trộm bộ phận** — Nhặt bộ phận rơi trên đất và dùng chính đặc tính đó. Hạ nó để lấy lại.
- [ ] **096 · P2 · Kẻ đào đất** — Vệt đất gồ chạy tới chân. Lùi ngang để tránh cú trồi lên.
- [ ] **097 · P2 · Người gác đường** — Kéo biển báo như lưỡi rìu, quét thành vòng sau khi giơ cao hai tay.
- [ ] **098 · P2 · Kẻ đổi da** — Lột bỏ lớp vỏ khi còn nửa máu và chuyển từ đi chậm sang lao nhanh.
- [ ] **099 · P2 · Bầy dính liền** — Ba xác nối bằng gân. Bắn đứt dây để tách chúng trước khi bị bao vây.
- [ ] **100 · P2 · Thợ điện** — Phóng điện theo hàng rào và thân xe. Bãi đất khô là vùng đứng an toàn.

## Boss và trận đánh lớn

- [ ] **101 · P1 · Đồ Tể cải tiến** — Chém hình quạt, móc xích rồi lao xuyên vật chắn. Né cú lao để hắn mắc dao vào xe và lộ lưng.
- [ ] **102 · P1 · Trùm cây xăng** — Kéo vòi bơm vẽ vòng xăng. Bắn đứt vòi để lửa chạy ngược về bình sau lưng.
- [ ] **103 · P1 · Tài xế xe tù** — Xe lao theo vệt đèn pha rồi đâm rào. Boss bước xuống cùng tù nhân khi bánh bị phá.
- [ ] **104 · P1 · Mẹ Bầy** — Đẻ ổ trên ba mái nhà. Chọn phá ổ trước hoặc dồn sát thương lúc bụng mở.
- [ ] **105 · P2 · Gã Chuông Nhà Thờ** — Mỗi nhịp chuông gọi một đợt địch. Bắn gãy giá treo để chuông rơi trúng boss.
- [ ] **106 · P2 · Cá sấu đầm lầy** — Bơi dưới mặt nước, để lại vệt sóng. Dụ lên bờ bùn rồi bắn phần bụng.
- [ ] **107 · P2 · Cặp song sinh** — Một tên cầm khiên, một tên ném lao. Hạ từng tên theo thứ tự sẽ đổi phần thưởng.
- [ ] **108 · P2 · Bệnh nhân số 0** — Học bộ phận đang gắn trên súng. Ném bộ phận đúng lúc làm hắn mất chiêu tương ứng.
- [ ] **109 · P2 · Cần cẩu sống** — Quét móc ngang bến tàu, thả container xuống tạo lối đi mới. Phá tời để hạ cabin.
- [ ] **110 · P2 · Khối xác khổng lồ** — Càng ăn nhiều xác càng lớn. Hoả thiêu xác để cắt nguồn hồi máu trước pha cuối.

## Bộ phận gắn súng

- [x] **111 · P0 · Quyền chọn khi đầy ô** — Khi đủ ba ô, hiện món sẽ bị thay. Cho phép giữ nguyên cả ba hoặc đổi đúng ô mong muốn. [Kiểm tra ở bản 1.11.0](docs/Hordefall-Protocol-1.11.md).
- [ ] **112 · P0 · Chọn bộ phận để ném** — Chạm vào ô để chọn. Trên PC dùng phím chọn hoặc lăn qua ô rồi nhấn ném.
- [ ] **113 · P1 · Hiện hình trên súng** — Thay các khối màu bằng bàn tay, sọ và túi dịch có dáng riêng. Cấp cao biến đổi hình dạng.
- [ ] **114 · P1 · Mắt săn mồi** — Giữ tâm trên một mục tiêu để lộ điểm yếu. Đổi mục tiêu sẽ mất dấu.
- [ ] **115 · P1 · Tim thứ hai** — Hạ địch liên tục để tích nhịp. Khi đầy, phát tiếp theo hút máu trong phạm vi gần.
- [ ] **116 · P1 · Gân đàn hồi** — Đạn nảy thêm một lần khi chạm vật cứng. Góc phản xạ có thể dự đoán.
- [ ] **117 · P1 · Hàm răng** — Đạn ghim cắn thêm một lần khi mục tiêu di chuyển.
- [ ] **118 · P1 · Phổi độc** — Kết thúc một băng đạn giải phóng vòng khí đẩy địch sát người.
- [ ] **119 · P1 · Cột sống** — Sau khi xuyên qua địch, viên đạn tách thành hai mảnh xương.
- [ ] **120 · P1 · Dây thần kinh** — Đánh dấu các mục tiêu bị bắn. Lần thay băng kế tiếp phóng điện giữa chúng.

## Công thức hợp thể

- [ ] **121 · P1 · Tay thừa + mắt** — Một tay phụ tự bắn phát bồi vào điểm yếu vừa được đánh dấu.
- [ ] **122 · P1 · Đầu gào + phổi** — Mỗi lần thay băng phát ra một tiếng hét đẩy lùi theo hướng ngắm.
- [ ] **123 · P1 · Tuỷ + túi mật** — Mảnh xương cắm vào đất, rỉ axit thành một dải chắn tạm thời.
- [ ] **124 · P1 · Gân + cột sống** — Viên đạn nảy đầu tiên tách thành hai mảnh, mỗi mảnh chỉ nảy thêm một lần.
- [ ] **125 · P1 · Tim + hàm răng** — Hạ mục tiêu đang bị cắn để hồi một phần máu, có thời gian chờ giữa hai lần hồi.
- [ ] **126 · P1 · Thần kinh + mắt** — Tia điện ưu tiên điểm yếu của kẻ địch đã bị đánh dấu.
- [ ] **127 · P2 · Phổi + túi mật** — Vòng khí lúc thay băng mang độc. Đạn lửa có thể kích nổ đám khí.
- [ ] **128 · P2 · Tay thừa + gân** — Bộ phận ném ra quay về sau khi trúng hai mục tiêu. Có thể bắt lại nếu đứng đúng hướng.
- [ ] **129 · P2 · Tuỷ + tim** — Máu hồi vượt mức chuyển thành giáp xương, vỡ khi đỡ một cú cắn.
- [ ] **130 · P2 · Ba đầu gào** — Hy sinh cả ba cấp nâng cấp để đổi lấy một đợt sóng âm quét cả đường phố.

## Bản đồ mới

- [ ] **131 · P1 · Bãi xe trên cao** — Xe trượt xuống dốc, còi báo động và đường vòng qua cabin thu phí.
- [ ] **132 · P1 · Trạm thu phí bỏ hoang** — Barie lên xuống theo nguồn điện, buộc đổi làn khi bị truy đuổi.
- [ ] **133 · P1 · Phòng cấp cứu** — Cửa tự động ngăn bầy trong chốc lát. Tủ thuốc nằm sâu sau phòng cách ly.
- [ ] **134 · P1 · Siêu thị đổ nát** — Kệ nghiêng có thể đẩy đổ, quầy đông lạnh phun hơi khi bị bắn.
- [ ] **135 · P1 · Bãi phế liệu** — Nam châm nâng xe để lộ đồ và thả xe xuống theo chu kỳ.
- [ ] **136 · P1 · Nhà tù** — Bảng điều khiển mở từng dãy buồng giam. Cùng một cần gạt giải phóng cả tù nhân lẫn vật tư.
- [ ] **137 · P2 · Bến container** — Cần cẩu di chuyển vật cản, từng lượt mở các lối ngắm mới.
- [ ] **138 · P2 · Cánh đồng ngô** — Ngọn ngô rung báo bầy đi tới. Máy gặt tạo đường trống khi khởi động.
- [ ] **139 · P2 · Khu tàu điện ngầm** — Tàu chạy ngang sân ga khi điện bật. Đèn tín hiệu cảnh báo đường ray nguy hiểm.
- [ ] **140 · P2 · Đập thuỷ điện** — Mở van đẩy bầy ra khỏi cầu hẹp, đồng thời làm ngập đường quay về.

## Tương tác môi trường

- [ ] **141 · P0 · Đạn gặp vật cản** — Bắn vào thân xe phải có điểm va chạm. Quy định rõ vật nào xuyên được để laser báo đúng tầm.
- [ ] **142 · P1 · Báo động xe** — Bắn kính làm còi hú và gom bầy về phía xe. Đèn nhấp nháy báo thời gian còn lại.
- [ ] **143 · P1 · Cột đèn đổ** — Bắn chân cột để quật ngã hàng địch. Tạo vùng tối mới khi đèn tắt.
- [x] **144 · P1 · Cầu dao tổng** — Chọn cấp điện cho đèn, hàng rào hoặc cửa thoát. Chỉ duy trì được một hệ thống. [Cấp điện cho điểm rút quân ở bản 1.12.0](docs/Hordefall-Protocol-1.12.md).
- [ ] **145 · P1 · Bánh xe lăn** — Bắn bung lốp trên dốc để làm ngã bầy và đẩy đồ rơi xuống đường.
- [ ] **146 · P1 · Cửa cuốn** — Giữ nút để hạ cửa, ép địch đổi lối. Cửa kẹt giữa chừng nếu bị vật cản chặn.
- [x] **147 · P1 · Bồn nước** — Đục thủng bồn để dập cháy hoặc tạo đường dẫn cho súng điện. [Kiểm tra ở bản 1.10.0](docs/Hordefall-Protocol-1.10.md).
- [ ] **148 · P2 · Sàn yếu** — Dụ zombie nặng lên ván nứt. Sàn sập làm mất lối đi trong phần còn lại của phòng.
- [ ] **149 · P2 · Kính cửa hàng** — Đập kính mở lối tắt nhưng kéo thêm bầy từ phía trong.
- [ ] **150 · P2 · Quạt công nghiệp** — Bật quạt thổi khí độc về hướng địch. Đổi chiều quạt để mở đường thoát.

## Mục tiêu trong phòng

- [x] **151 · P1 · Kéo điện trở lại** — Lắp hai cầu chì rồi giữ vị trí khi máy phát khởi động. Ánh sáng trở về theo từng khu. [Kiểm tra ở bản 1.12.0](docs/Hordefall-Protocol-1.12.md).
- [ ] **152 · P1 · Cứu người trong xe** — Đập cửa, mở khoá và dẫn người sống sót qua đám đông tới điểm đón.
- [ ] **153 · P1 · Phá ổ lây nhiễm** — Tìm ba ổ bằng tiếng đập và vệt dịch. Mỗi ổ bị phá giảm một loại zombie trong phòng.
- [ ] **154 · P1 · Gom nhiên liệu** — Khiêng can xăng bằng một tay và dùng pistol. Có thể thả can xuống để đổi súng.
- [ ] **155 · P1 · Bảo vệ xe tù** — Mỗi phía xe có độ bền riêng. Vá lỗ thủng giữa hai đợt tấn công.
- [ ] **156 · P1 · Đón trực thăng** — Chọn lúc bắn pháo hiệu. Càng chờ lâu càng nhiều đồ nhặt nhưng đường băng càng đông.
- [ ] **157 · P1 · Săn mục tiêu đặc biệt** — Theo dấu chân lẫn vệt máu trước khi con mồi thoát khỏi bản đồ.
- [ ] **158 · P1 · Vùng phòng thủ di chuyển** — Đi theo luồng đèn pha của xe cứu viện. Xe dừng nếu mất người hộ tống.
- [ ] **159 · P2 · Khoảnh khắc im lặng** — Luồn qua bầy ngủ. Tiếng súng làm từng cụm tỉnh dậy theo khoảng cách.
- [ ] **160 · P2 · Giả vờ rút lui** — Dụ đủ số địch qua cổng, đóng cổng rồi kích hoạt bẫy trong sân.

## Nhịp trận và hành vi bầy

- [ ] **161 · P0 · Báo trước địch lao vào** — Dấu vuốt ở rìa màn hình chỉ hướng chó sắp lao. Cho đủ thời gian né khi chơi bằng ngón cái.
- [ ] **162 · P0 · Chống dồn axit** — Giãn thời điểm phun khi hai vùng nguy hiểm chồng nhau. Phải có ít nhất một hướng thoát.
- [ ] **163 · P0 · Chống kẹt đường** — Nếu zombie đứng nguyên sau xe quá lâu, tìm lối khác và kiểm tra lại phòng còn một địch.
- [ ] **164 · P1 · Đổi nhịp sau đợt lớn** — Sau mỗi đợt dày cho 3–5 giây gom đồ, thay băng và chọn vị trí mới.
- [ ] **165 · P1 · Bao vây theo nhóm** — Nhóm chậm ép từ trước, hai con nhanh vòng hai bên. Chừa một đường thoát có thể nhận biết.
- [ ] **166 · P1 · Phản ứng với tiếng súng** — Zombie ở xa điều tra vị trí phát tiếng cuối. Cho phép bắn nhử rồi đổi chỗ.
- [ ] **167 · P1 · Phá thế đứng yên** — Nếu đứng một góc quá lâu, gửi loại kéo lưỡi hoặc ép góc bằng axit có báo trước.
- [ ] **168 · P1 · Bầy đi qua hậu cảnh** — Địch đập hàng rào ngoài sân trước khi tràn vào. Tiếng va đập báo hướng đợt kế tiếp.
- [ ] **169 · P2 · Cạnh tranh giữa các loài** — Zombie nặng hất đám nhỏ ra khi lao. Chó tránh đường lửa và chọn lối vòng.
- [ ] **170 · P2 · Sự kiện vỡ trận** — Một xe cứu thương mất lái đâm rào, mở đợt phụ và để lại hòm cứu thương.

## Tiến trình một lượt chơi

- [ ] **171 · P1 · Chọn nhánh trên bản đồ** — Ngã rẽ cho xem trước loại phòng, độ nguy hiểm và phần thưởng để chọn đường.
- [ ] **172 · P1 · Phòng tinh anh** — Biển cảnh báo đỏ trước cửa. Đổi rủi ro cao lấy bộ phận hiếm được chọn.
- [ ] **173 · P1 · Phòng nghỉ** — Chọn chữa thương, sửa giáp hoặc tháo bộ phận giữ lại cho súng khác.
- [ ] **174 · P1 · Phòng bí mật** — Theo vệt sơn vàng tới cửa có thể phá. Mỗi khu chỉ có tối đa một phòng ẩn.
- [ ] **175 · P1 · Đề nghị sau boss** — Chọn một trong ba biến đổi lớn cho súng. Hiển thị rõ hiệu ứng mất đi khi đổi.
- [ ] **176 · P1 · Đánh cược với thùng hàng** — Mở miễn phí để lấy ít đồ hoặc bật báo động để mở ngăn có đồ hiếm.
- [ ] **177 · P1 · Chạy tiếp sau chiến thắng** — Sau boss cuối, rút lui ghi điểm hoặc vào vòng mới với bản đồ bị biến đổi.
- [ ] **178 · P2 · Hạt giống màn chơi** — Lưu mã tạo màn để chơi lại cùng hướng đi, vật phẩm và thứ tự đợt tấn công.
- [ ] **179 · P2 · Đột biến theo khu** — Mưa dẫn điện, trời nóng làm lửa kéo dài, sương dày làm tầm nhìn thu hẹp.
- [ ] **180 · P2 · Kết thúc theo lựa chọn** — Số người được cứu và những trạm đã cấp điện thay đổi cảnh rút quân.

## Nhân vật và lối chơi

- [ ] **181 · P1 · Thợ máy** — Sửa tháp súng bằng phế liệu, mang thêm một công cụ và khởi đầu với súng đinh.
- [ ] **182 · P1 · Nhân viên cấp cứu** — Hồi máu từ việc cứu người, ném túi cứu thương tạo vùng hồi nhỏ.
- [ ] **183 · P1 · Lính cứu hoả** — Đi qua vệt cháy ngắn, dùng bình dập lửa đẩy bầy ra khỏi cửa.
- [ ] **184 · P1 · Thợ săn** — Nhìn thấy dấu chân tinh anh và thu hồi tên nỏ xuyên nhiều mục tiêu.
- [ ] **185 · P2 · Tài xế** — Khởi động xe để húc địch trên đường thẳng. Có thể châm xăng cho xe bị bỏ lại.
- [ ] **186 · P2 · Người đưa thư** — Chạy càng lâu càng tích đà. Đổi súng trong lúc chạy giữ được đà.
- [ ] **187 · P2 · Nhà nghiên cứu** — Nhìn trước đột biến khi ghép bộ phận và tách lại một công thức mỗi khu.
- [ ] **188 · P2 · Võ sĩ** — Cú đẩy bằng báng có thể bật địch vào tường. Sau khi né đúng lúc, cú tiếp theo mạnh hơn.
- [ ] **189 · P2 · Người huấn luyện chó** — Chó đồng hành nhặt đồ ngoài tầm và cảnh báo kẻ bò dưới xe.
- [ ] **190 · P2 · Kẻ mang mầm bệnh** — Chấp nhận mất dần máu để sử dụng một kỹ năng của zombie vừa hạ.

## Cửa hàng và chiến lợi phẩm

- [ ] **191 · P0 · Xem trước khi mua** — Hiện tốc độ bắn, sát thương, dung lượng băng và thời gian nạp thay đổi trên chính khẩu đang dùng.
- [ ] **192 · P0 · Mua khi hết tiền** — Làm mờ món vượt ngân sách và hiện số phế liệu còn thiếu ngay trên nút.
- [ ] **193 · P1 · Khoá món muốn giữ** — Đánh dấu một món để nó xuất hiện ở trạm nghỉ tiếp theo.
- [ ] **194 · P1 · Đổi hàng có giá tăng** — Mỗi lần làm mới trong một trạm tốn thêm phế liệu. Lần đầu ở trạm mới được giảm giá.
- [ ] **195 · P1 · Tháo dỡ súng** — Đổi súng bỏ đi lấy lò xo, báng hoặc nòng có thể gắn sang súng khác.
- [ ] **196 · P1 · Bảo hiểm một món** — Trả phí để giữ một bộ phận sau khi chết. Chỉ có hiệu lực cho lượt kế.
- [ ] **197 · P1 · Hòm chọn nhanh** — Hòm mở ra ba món đặt theo ba hướng, bước tới món muốn lấy để giữ nhịp chơi.
- [ ] **198 · P1 · Tự gom sau khi dọn phòng** — Hút phế liệu và đồ tiêu hao còn lại. Cho chọn phụ kiện trước khi chuyển phòng.
- [ ] **199 · P2 · Người bán đồ nhiễm bệnh** — Bán món rất mạnh kèm tác dụng phụ ghi rõ, như tăng tầm lửa nhưng làm lộ vị trí.
- [ ] **200 · P2 · Hợp đồng săn tiền thưởng** — Chọn một mục tiêu phụ ở trạm nghỉ và nhận thưởng ngay khi hoàn thành.

## Giao diện và hướng dẫn

- [ ] **201 · P0 · Giảm chồng số sát thương** — Gộp số trùng vị trí trong khoảng 0,1 giây. Cho số chí mạng nổi cao hơn số thường.
- [ ] **202 · P0 · Thanh nạp sát nhân vật** — Vòng nhỏ quanh chân báo tiến độ. Đạn đã đầy thì vòng tự biến mất.
- [ ] **203 · P0 · Thẻ nhặt đồ gọn** — Dời thẻ khỏi đường ngắm và thu nhỏ sau lần đầu đọc. Hàng chờ chỉ giữ món mới nhất.
- [ ] **204 · P0 · Phân biệt vùng độc và vùng thủ** — Vùng thủ có viền kép và chevron hướng vào. Vùng độc có bọt, vạch đứt và vòng đếm ngược.
- [ ] **205 · P0 · Hướng trúng đòn** — Cạnh màn hình đỏ ở đúng phía bị đánh. Giảm diện tích phủ để vẫn thấy con tiếp theo.
- [ ] **206 · P1 · Bài tập mở màn** — Bắn một bia, hạ một zombie, nhặt tay, ghép cấp rồi ném. Cho phép bỏ qua hoặc tập lại.
- [ ] **207 · P1 · So sánh ba ô gắn súng** — Giữ ô để xem tác dụng, cấp, hiệu ứng khi ném và công thức có thể ghép.
- [ ] **208 · P1 · Thanh máu boss cố định** — Luôn hiện ở mép trên khi boss khuất màn hình. Vạch chia pha trùng mốc đổi chiêu.
- [x] **209 · P1 · Tóm tắt nguyên nhân chết** — Hiện đòn kết liễu, sát thương gần nhất, súng và bộ phận đã dùng. [Màn hình tử trận và lịch sử](docs/Combat-log.md#đòn-kết-liễu).
- [ ] **210 · P1 · Tuỳ chọn chữ** — Ba cỡ chữ, viền đậm cho nền sáng, biểu tượng đi kèm màu độ hiếm.

## Điều khiển điện thoại

- [x] **211 · P0 · Chỉnh vị trí hai cần** — Cho kéo, đổi kích thước, đổi độ mờ và khôi phục bố cục gốc. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).
- [x] **212 · P0 · Chế độ thuận tay trái** — Đảo cả hai cần lẫn nút ném, đổi súng và nạp đạn. Giữ HUD ngoài vùng ngón tay. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).
- [x] **213 · P0 · Cần di chuyển cố định hoặc nổi** — Cho chọn điểm gốc tại vị trí chạm hay vị trí đặt sẵn. Kéo ra xa vẫn giữ hướng. [Thử cảm ứng ở bản 1.12.1](docs/Hordefall-Protocol-1.12.1.md).
- [x] **214 · P0 · Vùng chết khi ngắm** — Kéo ngắn để giữ hướng hiện tại, vượt ngưỡng mới xoay súng. Tránh đổi hướng do tay run. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).
- [x] **215 · P0 · Hỗ trợ ngắm có thể chỉnh** — Chọn tắt, nhẹ hoặc mạnh. Khi tự ngắm, giữ mục tiêu tới khi ra khỏi góc bắt mục tiêu. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).
- [x] **216 · P0 · Chống bắn nhầm thùng** — Tự ngắm ưu tiên zombie. Thùng phuy cạnh người chỉ bị nhắm khi chủ động kéo cần về phía đó. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).
- [x] **217 · P0 · Chạm ba ngón** — Vừa di chuyển vừa bắn vẫn bấm được ném và đổi súng. Nhả từng ngón phải dừng đúng hành động. [Thử cảm ứng ở bản 1.12.1](docs/Hordefall-Protocol-1.12.1.md).
- [x] **218 · P0 · Chống kẹt cò** — Sau cuộc gọi, khoá máy hay đổi ứng dụng, trả cả hai cần về giữa và tạm dừng. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).
- [x] **219 · P1 · Nút lướt ngắn** — Có một lần tích sẵn, hiện rõ thời gian hồi. Hướng lướt theo cần trái hoặc hướng chạy gần nhất. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).
- [x] **220 · P1 · Ngắm ném bằng kéo thả** — Giữ ô bộ phận để xem vùng nổ, kéo ra để ném, kéo về tâm để huỷ. [Điều khiển 1.12.3](docs/Hordefall-Protocol-1.12.3.md).

## PC và tay cầm

- [ ] **221 · P0 · Ngắm đúng cao độ** — Đối chiếu laser, tâm chuột và điểm trúng ở cả bốn góc màn hình, kể cả khi đứng sát xe.
- [ ] **222 · P1 · Gán lại phím** — Cho đổi phím chạy, nạp, ném, chọn ô và đổi súng. Báo ngay nếu trùng phím.
- [ ] **223 · P1 · Chuyển thiết bị tức thì** — Chạm tay cầm thì đổi biểu tượng nút. Di chuột thì hiện lại con trỏ.
- [ ] **224 · P1 · Hiệu chỉnh cần analog** — Chỉnh vùng chết và đường cong độ nhạy riêng từng cần. Có khung thử ngay trong menu.
- [ ] **225 · P1 · Ngắt tay cầm** — Tự tạm dừng khi mất kết nối. Cắm lại vẫn giữ lựa chọn trong menu.
- [ ] **226 · P1 · Hỗ trợ màn hình rộng** — Kiểm tra 16∶9, 16∶10 và 21∶9. Quái mới xuất hiện ngoài vùng nhìn thực tế.
- [ ] **227 · P1 · Chế độ cửa sổ** — Toàn màn hình, cửa sổ và tràn viền. Lưu kích thước và màn hình đã chọn.
- [ ] **228 · P1 · Giới hạn FPS** — Cho chọn 30, 60, 90, 120 hoặc theo màn hình. Giảm tải khi thu nhỏ cửa sổ.
- [ ] **229 · P2 · Steam Deck** — Duyệt mọi menu bằng tay cầm và đọc được bảng ghép đồ ở 1280 × 800.
- [ ] **230 · P2 · Gợi ý bộ phím** — Bảng trợ giúp đổi theo thiết bị đang dùng, kể cả nút đã gán lại.

## Động lực chơi lại

- [ ] **231 · P1 · Sổ tay zombie** — Hạ một loài để mở hình xoay, điểm yếu, âm báo và bộ phận có thể rơi.
- [ ] **232 · P1 · Sổ công thức** — Hiện bóng của tổ hợp chưa khám phá. Sau lần ghép đầu cho xem hiệu ứng và cấp cần có.
- [ ] **233 · P1 · Thành thạo từng khẩu** — Thử thách gắn với đặc tính súng, chẳng hạn xuyên ba địch bằng một phát để mở báng mới.
- [ ] **234 · P1 · Bàn trưng bày** — Mang súng đã thắng về gara với đúng ba món từng gắn trên nó.
- [ ] **235 · P1 · Bản ghi cá nhân** — Lưu phòng cao nhất, kỷ lục thời gian, chuỗi hạ địch và nguyên nhân chết thường gặp.
- [ ] **236 · P2 · Thử thách mỗi ngày** — Cùng mã màn, cùng súng ban đầu, cùng mục tiêu. Hiển thị điểm kỷ lục của ngày.
- [ ] **237 · P2 · Chế độ một mạng** — Bỏ hồi sinh giữa lượt, ghi mốc riêng cho người hoàn thành.
- [ ] **238 · P2 · Chế độ chỉ dùng đồ nhặt** — Khoá cửa hàng, buộc thay đổi lối chơi theo bộ phận rơi.
- [ ] **239 · P2 · Chế độ vô tận** — Sau mỗi năm đợt chọn một lợi thế và một bất lợi. Đổi đấu trường sau boss.
- [ ] **240 · P2 · Đấu boss liên tục** — Chọn bộ đồ trước khi vào, giới hạn lượng hồi máu giữa các trận.

## Hiệu năng và độ ổn định

- [ ] **241 · P0 · Đo khựng lúc bóp cò** — So thời gian mỗi khung hình khi đứng yên, bắn rifle và phun lửa. Tách giật hình khỏi rung camera.
- [ ] **242 · P0 · Dùng lại hiệu ứng** — Tái sử dụng vỏ đạn, giọt máu, khói và tia lửa. Đo số đối tượng phát sinh khi xả hai băng liên tục.
- [ ] **243 · P0 · Ngân sách hiệu ứng** — Khi quá tải, bỏ bớt tàn lửa xa và vết bẩn cũ trước. Luôn giữ cảnh báo đòn đánh.
- [ ] **244 · P0 · Tối ưu bầy đông** — Chia khu vực để mỗi zombie chỉ xét các con ở gần. So tốc độ khi có 20, 40 và 80 con.
- [ ] **245 · P0 · Chất lượng hình ảnh** — Ba cấu hình cho bóng, khói, khử răng cưa và độ phân giải. Giữ bảng màu, tầm bắn và vùng độc nhất quán.
- [ ] **246 · P0 · Tải cảnh có phản hồi** — Hiện hình khởi động ngay khi mở ứng dụng. Chuẩn bị trước hiệu ứng dùng ở phòng đầu.
- [ ] **247 · P0 · Lưu tiến độ an toàn** — Ghi tệp tạm rồi thay bản chính. Nếu ứng dụng dừng đúng lúc lưu, khôi phục bản hợp lệ gần nhất.
- [ ] **248 · P0 · Kiểm tra nhiệt** — Chạy 20 phút trên điện thoại thật. Ghi FPS, mức pin và thời điểm máy bắt đầu giảm hiệu năng.
- [ ] **249 · P0 · Thử nổ hàng loạt** — Kích nổ sáu thùng giữa bầy, đồng thời giữ súng phun lửa. Kiểm tra âm, sát thương và độ trễ thao tác.
- [ ] **250 · P0 · Dọn tài nguyên cuối phòng** — Chơi lại mười lượt, theo dõi bộ nhớ sau mỗi lần về menu. Xác, âm và đèn cũ phải được giải phóng.

## Cân bằng và kiểm thử

- [ ] **251 · P0 · Hiệu chỉnh năm khẩu đang có** — Đo thời gian hạ cùng một con thường, một con giáp và một nhóm đông. Mỗi khẩu phải có tình huống đáng chọn.
- [ ] **252 · P0 · Thử khi tắt âm** — Người chơi vẫn nhận ra thời điểm nạp xong, đòn lao, axit rơi và thùng sắp nổ.
- [ ] **253 · P0 · Thử khi tắt rung** — Vẫn cảm nhận được khác biệt giữa pistol và shotgun qua tư thế, chớp nòng, vệt đạn và lực hất.
- [ ] **254 · P0 · Tái hiện trận theo mã** — Ghi mã màn, phòng, súng, cấp phụ kiện và thời điểm lỗi để dựng lại đúng tổ hợp.
- [ ] **255 · P0 · Kiểm tra phát cuối** — Hạ boss đúng lúc người chơi hết máu, đồng hồ về 0 hoặc ném món cuối. Chốt một kết quả và một lần thưởng.
- [ ] **256 · P0 · Kiểm tra nhặt trùng** — Nhặt bộ phận cấp tối đa khi đủ ba ô. Hiện rõ số phế liệu quy đổi và giữ nguyên món đang dùng.
- [ ] **257 · P1 · Theo dõi lựa chọn** — Trong buổi chơi thử, ghi khẩu được chọn, món thường bị bỏ và phòng hay chết để tìm lựa chọn quá mạnh.
- [ ] **258 · P1 · Khó theo đội hình** — Tăng độ khó bằng cách phối hợp vai trò và lối vào. Giới hạn số đòn khống chế xảy ra cùng lúc.
- [ ] **259 · P1 · Phòng tập có bia** — Đặt bia đứng, bia chạy, giáp, thùng phuy và nút gọi bầy. Đo sát thương trong mười giây.
- [ ] **260 · P1 · Chơi thử lần đầu** — Quan sát người mới tự tìm cách bắn, ghép và ném. Ghi chỗ họ dừng lại hoặc bấm sai trong ba phút đầu.

## Hoàn thiện bản phát hành

- [ ] **261 · P0 · Chạy thử iPhone và iPad** — Kiểm tra hai hướng ngang, tai thỏ, vùng vuốt hệ thống, chuyển ứng dụng và âm thanh sau khi trở lại.
- [ ] **262 · P0 · Android cấu hình thấp** — Chơi trên máy ARM64 thật có GPU khác nhau. Thử vào phòng tối và đoạn nổ dày nhất.
- [ ] **263 · P0 · Nâng cấp qua bản cũ** — Cài đè phiên bản mới khi đang ở phòng 5. Kiểm tra chỉ số, nhạc, sơ đồ nút và đồ đã ghép.
- [ ] **264 · P0 · Kiểm tra bản ký phát hành** — Cài qua kênh thử nghiệm của từng nền tảng. Chơi trọn một lượt khi máy ở chế độ máy bay.
- [ ] **265 · P1 · Tiếng Việt và tiếng Anh** — Đưa chuỗi giao diện vào tệp dịch. Thử dấu tiếng Việt, tên súng dài và nút trên điện thoại nhỏ.
- [ ] **266 · P1 · Phụ đề âm thanh quan trọng** — Hiện biểu tượng kèm hướng cho tiếng chó, còi báo và tiếng gào. Chỉnh độ lớn riêng.
- [ ] **267 · P1 · Màn hình ghi công** — Ghi tác giả, giấy phép font, engine và thư viện dùng trong bản phân phối.
- [ ] **268 · P1 · Lưu nhiều hồ sơ** — Cho phép bắt đầu lượt riêng trên máy dùng chung. Xoá một hồ sơ yêu cầu xác nhận đúng tên.
- [ ] **269 · P2 · Steam Cloud** — Đồng bộ tiến độ và thành tích, giữ riêng bố cục điều khiển từng máy. Khi xung đột cho xem cả hai mốc lưu.
- [ ] **270 · P2 · Thành tựu Steam** — Thưởng cho kỹ năng đặc trưng như một chuỗi nổ hạ mười địch hoặc thắng boss bằng bộ phận ném.

## Cảnh cao trào trong trận

- [ ] **271 · P1 · Cây xăng bùng cháy** — Ba trụ bơm lần lượt phun lửa, biển giá đổ chặn đường và xe bồn lăn ra mở lối mới.
- [ ] **272 · P1 · Vỡ cửa xe tù** — Khoá bật tung theo nhịp đập từ bên trong. Một đàn tù nhân tràn xuống đúng lúc vùng phòng thủ đổi vị trí.
- [ ] **273 · P1 · Xa lộ mất điện** — Đèn đường tắt từ xa tới gần. Đôi mắt phản sáng của chó nhiễm bệnh hiện ra trước tiếng tru.
- [ ] **274 · P1 · Phát cuối của boss** — Chạy chậm riêng khoảnh khắc kết liễu ngắn, cho thấy bộ phận hiếm rơi ra rồi trả ngay quyền điều khiển.
- [ ] **275 · P2 · Đoàn xe di tản** — Chạy dọc đoàn xe đang rời bến. Mỗi xe cứu được bật đèn pha hỗ trợ đoạn cuối.
- [ ] **276 · P2 · Mưa tàn lửa** — Kho lốp cháy phía xa, gió đẩy tàn lửa ngang đường. Hướng gió cũng báo hướng khói độc sắp tràn.
- [ ] **277 · P2 · Biến cố trên cầu** — Mặt cầu nứt từng đoạn từ phía sau. Dùng xe làm điểm chặn khi rút lui về bờ.
- [ ] **278 · P2 · Vỡ đê** — Nước cuốn cả bầy lẫn chiến lợi phẩm về một phía. Tranh thủ chạy qua các bệ cao trước khi đường ngập.
- [ ] **279 · P2 · Tàu hàng xuyên sân** — Đoàn tàu chia đôi chiến trường, che đường bắn và kéo theo một toa hàng có thể cướp.
- [ ] **280 · P2 · Bình minh sau phòng cuối** — Ánh sáng chuyển dần từ xanh đêm sang vàng ô liu, làm lộ dấu tích trận đánh và đoàn người sống sót.

## Trang bị phòng thân

- [ ] **281 · P1 · Giày đinh** — Đi chậm hơn một chút nhưng giữ vị trí tốt khi bị hất, trượt dầu hoặc gặp dòng nước.
- [ ] **282 · P1 · Áo giáp gốm** — Chặn một đòn mạnh rồi vỡ thành mảnh. Thay tấm giáp tại thùng đồ.
- [ ] **283 · P1 · Găng bắt đồ** — Mở rộng khoảng bắt bộ phận ném quay lại và cho phép ném tiếp ngay sau khi bắt.
- [ ] **284 · P1 · Dây đeo súng** — Đổi sang pistol nhanh hơn. Khẩu cất sau lưng tự nạp chậm khi đang di chuyển.
- [ ] **285 · P1 · Mặt nạ lọc** — Đi qua khí độc trong thời gian ngắn. Kính mờ dần để báo lõi lọc gần hết.
- [ ] **286 · P2 · Pin đèn dự phòng** — Nhấn giữ để chiếu sáng diện rộng và làm choáng loại sợ sáng, sau đó pin cần hồi.
- [ ] **287 · P2 · Áo khoác phản quang** — Kẻ địch phát hiện sớm hơn nhưng đồng đội được hộ tống chạy nhanh hơn khi nhìn thấy áo.
- [ ] **288 · P2 · Ba lô cứu hộ** — Mang thêm một túi cứu thương, đổi lại giảm tốc khi nhặt quá nhiều phế liệu.
- [ ] **289 · P2 · Đồng hồ cơ** — Một lần mỗi phòng, né đòn sát thời điểm trúng sẽ làm chậm riêng đám địch gần nhất.
- [ ] **290 · P2 · Ống tay điện** — Khi bị tóm, phóng điện cắt đòn và nhảy sang kẻ đứng cạnh. Có đèn báo hồi.

## Vật phẩm và bí mật

- [ ] **291 · P1 · Chìa khoá xe cứu thương** — Mở khoang sau để lấy đồ cứu thương hoặc khởi động còi nhử bầy một lần.
- [ ] **292 · P1 · Băng cassette** — Mỗi cuộn mở một bản nhạc trong gara. Vỏ băng in hình địa điểm tìm được.
- [ ] **293 · P1 · Bản đồ nhàu** — Tiết lộ hai nhánh tiếp theo cùng vị trí cửa hàng, dùng xong tự biến mất.
- [ ] **294 · P1 · Túi máu** — Chọn hồi máu ngay hoặc ném làm mồi cho đám chó đang đuổi.
- [ ] **295 · P1 · Đồng xu máy bán hàng** — Chọn nước tăng lực để chạy nhanh hoặc lon rỗng để ném đánh lạc hướng.
- [ ] **296 · P2 · Két sắt ba số** — Tìm số trên biển xe, bảng giá và tờ biên nhận quanh trạm xăng để mở két.
- [ ] **297 · P2 · Thẻ nhân viên** — Mở cửa hậu ở siêu thị, có thể bỏ qua đợt chính để đánh một mục tiêu tinh anh.
- [ ] **298 · P2 · Máy ảnh lấy liền** — Ghi hình boss vừa hạ cùng khẩu đang dùng để treo trong gara.
- [ ] **299 · P2 · Radio tần số lạ** — Xoay núm tới tần số nghe rõ tiếng cầu cứu để mở nhánh bản đồ ẩn.
- [ ] **300 · P2 · Vé tàu cũ** — Mở chuyến tàu cuối đêm ở ga ngầm, dẫn tới phòng kho đặc biệt chỉ xuất hiện một lần mỗi lượt.
