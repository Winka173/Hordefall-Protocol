extends RefCounted
# Short words from the radio and from people who are still out here, and the
# writing they left on walls. haunt.gd calls tick() a few times a second. A line
# is only spoken when the field is calm, the radio is free and no warning is up,
# with a long pause in between and a small number per region.
# mark() hands the map files a sign, a wall writing or a note for a kind of land.
const Horde=preload("res://old/horde.gd")
const FIRST=48.          # seconds before the first line of a region
const PAUSE=[58.,88.]    # seconds between two lines
const HOLD=9.            # seconds of silence after any other radio call
const MOST=5             # lines per region
const CALM=.34
const NEAR=6.
const SOON=["beast","low","alpha","ready"]
# Moments: [English, Vietnamese], none longer than 60 characters.
const LINES={
	# In the order of beasts.gd, one for the first sight of each.
	"beast":[
		["Hounds. They smell it on you before you bleed.","Chó máu đấy. Chưa chảy máu chúng đã đánh hơi thấy."],
		["That used to be a guard dog. Somebody skinned it.","Trước nó là chó giữ kho. Ai đó đã lột da nó."],
		["Look at the ground. That is not one animal.","Nhìn dưới đất kìa. Không phải một con đâu."],
		["Boar. Do not trust the wall behind you.","Lợn nanh. Đừng tin bức tường sau lưng."],
		["Bear. I counted the graves it opened. Eleven.","Gấu. Tôi đếm rồi, nó đã bới mười một ngôi mộ."],
		["It has too many hands. Keep away from it.","Nó có quá nhiều tay. Tránh xa ra."],
		["Threads across the road. Something waits above them.","Có tơ giăng ngang đường. Con giăng nó còn quanh đây."],
		["If you feel a pull, it has already seen you.","Thấy bị hút tới là nó nhìn thấy mình rồi."],
		["A stag. The horns are not horn any more.","Con hươu kia. Cặp gạc ấy giờ là xương người."],
		["Bats over the roofs. They come down all at once.","Dơi trên mái nhà. Chúng bổ xuống cùng một lúc."],
		# In the order of horrors.gd.
		["Two of them in one skin. Somebody used a needle.","Hai người chung một lớp da. Có kẻ đã cầm kim khâu."],
		["It is eating the ones we shot. Burn it.","Nó đang ăn mấy cái xác mình bắn. Đốt đi."],
		["It stopped. Do not blink, Seven.","Nó đứng lại rồi. Đừng chớp mắt, Bảy."],
		["She is carrying. Not a child.","Bụng cô ta có gì đấy. Không phải đứa trẻ đâu."],
		["I know that cry. Do not go to it.","Tôi biết tiếng khóc ấy. Đừng lại gần."],
		["They nailed him up. He pulled the pole out.","Họ đóng đinh anh ta lên cột. Anh ta nhổ cả cột."],
		["That is not a man. Count the wings.","Không phải người đâu. Nhìn đám cánh kìa."],
		["Look up. Something hangs over the road.","Nhìn lên. Có thứ gì treo trên đường."],
		["Two heads, one chain. Only one of them talks.","Hai đầu, một dây xích. Chỉ một cái biết nói."],
		["The road is shut. The wall is breathing.","Đường bị chặn rồi. Bức tường kia đang thở."]],
	"night":[
		["That is the last of the light. Stay near a wall.","Hết sáng rồi. Bám sát tường mà đi."],
		["Dark already. They hear better than we see.","Tối rồi. Tai chúng thính hơn mắt mình."],
		["Night. Do not answer if somebody calls your name.","Đêm rồi. Nghe ai gọi tên thì đừng đáp."],
		["Keep the torch low. Light carries further than noise.","Chúi đèn xuống. Ánh sáng đi xa hơn tiếng động."],
		["My father locked up at dusk. Now I know why.","Bố tôi cứ sập tối là khóa cửa. Giờ tôi mới hiểu."]],
	"low":[
		["You are bleeding on the road. Find a door.","Máu nhỏ ra đường rồi. Tìm nhà nào mà vào."],
		["Sit down a minute. Breathe. Then move.","Ngồi xuống một lát. Thở đi rồi hãy đi tiếp."],
		["I have carried people in better shape than you.","Tôi từng cõng người còn khỏe hơn cậu lúc này."],
		["Press on it hard. Harder than that.","Ấn chặt vết thương vào. Chặt nữa."],
		["Stay with me, Seven. Tell me what you see.","Đừng ngủ, Bảy. Kể tôi nghe cậu đang thấy gì."],
		["Not here. Nobody would find you here.","Đừng gục ở đây. Chẳng ai tìm ra cậu đâu."]],
	"gun":[
		["Whoever left that gun was not coming back.","Người để lại khẩu đó không định quay về."],
		["Check the barrel first. They fell in the mud with it.","Xem nòng trước đã. Chủ cũ ngã xuống bùn cùng nó."],
		["Good weight. It has been used this week.","Cầm chắc tay đấy. Tuần này vẫn có người dùng."],
		["There is a name cut into the stock. Leave it there.","Trên báng có khắc tên. Cứ để nguyên thế."],
		["It pulls left. I knew the man who owned it.","Khẩu đó lệch trái. Tôi biết chủ cũ của nó."]],
	"quiet":[
		["Too quiet. Even the crows went somewhere else.","Im quá. Đến quạ cũng bỏ đi rồi."],
		["I can hear my watch. That is never good.","Nghe rõ cả tiếng đồng hồ. Chẳng lành đâu."],
		["Nobody shouts any more. I miss the shouting.","Không còn ai gào nữa. Tự nhiên thấy thiếu."],
		["When it is this still, they are standing up.","Lặng thế này là chúng đang đứng dậy đấy."],
		["Walk softly. This street is only asleep.","Bước khẽ thôi. Con phố này chỉ đang ngủ."],
		["Good. Use the quiet while it lasts.","Tốt. Còn yên lúc nào thì tranh thủ lúc ấy."],
		["Something moved the curtains. There is no wind.","Rèm vừa động. Mà trời có gió đâu."]],
	"late":[
		["No engine yet. He said he would come.","Chưa nghe tiếng máy. Anh ta hứa sẽ tới mà."],
		["The pickup is late. Look around while you wait.","Chuyến đón tới muộn. Đợi thì cứ tìm thêm đồ."],
		["They are still fuelling. Give them another minute.","Họ còn đang nạp nhiên liệu. Chờ thêm một phút."],
		["Late again. Last time it was the pilot's hands.","Lại muộn. Lần trước là do tay phi công run."],
		["Relay is warming up. Stay where you can run.","Trạm đang khởi động. Đứng chỗ nào dễ chạy."]],
	"ready":[
		["They will not wait all night. Come on.","Họ không đợi cả đêm đâu. Đi thôi."],
		["The way out is open. Leave the rest.","Đường ra mở rồi. Đồ còn lại bỏ đi."],
		["You can stop looking. There is nobody else.","Thôi tìm đi. Không còn ai nữa đâu."],
		["Last chance to leave with both legs.","Đi lúc này thì còn đủ hai chân."]],
	"alpha":[
		["The small ones have run off. Think about that.","Lũ nhỏ chạy hết rồi. Tự hiểu nhé."],
		["The ground shook. That was a footstep.","Đất vừa rung. Là một bước chân đấy."],
		["Reload everything. This one does not fall over.","Nạp đạn hết đi. Con này không dễ ngã đâu."],
		["We gave it a name. Then we stopped saying it.","Chúng tôi có đặt tên cho nó. Rồi thôi không gọi nữa."],
		["Four of us shot at it. I am the one talking.","Bốn người cùng bắn nó. Còn mình tôi kể lại."],
		["Pick your spot now. It will not let you later.","Chọn chỗ đứng ngay đi. Lát nữa không kịp đâu."]],
	# By Tactics.HABITAT: town, industry, medical, military, flood, wild,
	# containment, desert, coast, hills.
	"land0":[
		["Every porch light here was left on for someone.","Đèn hiên nhà nào cũng để chờ một người."],
		["Try the kitchens. Nobody packed the salt.","Thử tìm trong bếp. Chẳng ai mang muối theo."],
		["I used to deliver mail here. Third house had a dog.","Tôi từng đưa thư ở đây. Nhà thứ ba có nuôi chó."],
		["Doors open outward on this street. Mind that.","Cửa nhà phố này mở ra ngoài. Để ý nhé."]],
	"land1":[
		["Keep your sleeves in. Some of this still turns.","Xắn tay áo lên. Vài cái máy vẫn còn quay."],
		["The shift bell rang at six. Nobody rang it.","Sáu giờ chuông ca kêu. Không ai bấm cả."],
		["Steel carries sound. Do not drop anything.","Thép truyền tiếng xa lắm. Đừng làm rơi gì."],
		["Night crew never clocked out. Watch the lockers.","Ca đêm chưa ai quẹt thẻ ra. Coi chừng phòng tủ."]],
	"land2":[
		["If a bed is made, do not pull the sheet.","Giường nào còn phẳng thì đừng lật chăn."],
		["The tags were green, then yellow. Then they ran out.","Thẻ xanh, rồi thẻ vàng. Rồi hết cả thẻ."],
		["Drips are still running in there. Slowly.","Trong đó dây truyền vẫn nhỏ giọt. Chậm thôi."],
		["Doctors stayed longest here. Look for the coats.","Ở đây bác sĩ trụ lâu nhất. Tìm mấy áo blouse."]],
	"land3":[
		["The wall held. It was the gate they opened.","Tường vẫn trụ. Chính cổng mới là thứ bị mở."],
		["Dog tags on the fence. Do not count them.","Thẻ bài treo trên hàng rào. Đừng đếm."],
		["Their orders were to wait. So they waited.","Lệnh cho họ là chờ. Thế nên họ chờ."],
		["Check the bunks. A soldier hides the good things.","Lục giường tầng đi. Lính hay giấu đồ tốt ở đó."]],
	"land4":[
		["Stay off the edge. They do not need air.","Đừng ra sát mép nước. Chúng không cần thở."],
		["Water is up since morning. It brought things.","Nước dâng từ sáng. Kéo theo đủ thứ."],
		["If the weeds move against the current, run.","Rong trôi ngược dòng thì chạy ngay."],
		["The ropes are cut from below. All of them.","Dây neo đứt từ phía dưới. Cả loạt."]],
	"land5":[
		["Fields look empty. That is what fields do.","Đồng trông trống không. Đồng lúc nào chẳng thế."],
		["Follow the fence. The fence knows the way out.","Cứ men theo hàng rào. Nó dẫn ra ngoài đấy."],
		["Fresh tracks, and the feet are dragging.","Vết chân còn mới. Đi kéo lê cả bàn chân."],
		["No birds since Tuesday. I started writing it down.","Từ thứ Ba không còn chim. Tôi bắt đầu ghi lại."]],
	"land6":[
		["They built this to keep things in. Remember that.","Người ta xây chỗ này để nhốt. Nhớ lấy."],
		["Do not read the labels. You will sleep better.","Đừng đọc nhãn. Đọc rồi khó ngủ lắm."],
		["The walls are warm. Walls should not be warm.","Tường ấm lên rồi. Tường thì sao lại ấm."],
		["Whoever signed for this place wore no badge.","Người ký giấy lập chỗ này không đeo thẻ tên."]],
	"land7":[
		["Test the sand first. Something digs under it.","Dò cát trước đã. Có thứ đang đào bên dưới."],
		["The pump still nods. The crew does not.","Giàn bơm vẫn gật. Kíp thợ thì không."],
		["That shine on the road is tar, not water.","Vệt bóng trên đường là hắc ín, không phải nước."],
		["You can see them coming here. So can they.","Ở đây nhìn được rất xa. Chúng cũng thế."]],
	"land8":[
		["Tide is out. It left more than shells.","Triều rút rồi. Để lại không chỉ vỏ ốc."],
		["The lighthouse turns. Nobody has the key.","Hải đăng vẫn quay. Chẳng ai có chìa khóa."],
		["Brine takes a charge. Keep out of the pools.","Nước mặn dẫn điện đấy. Tránh mấy vũng nước."],
		["The boat came back without the men. Twice.","Thuyền về mà không có người. Hai lần rồi."]],
	"land9":[
		["If the bell rings, go the other way.","Nghe chuông thì đi hướng ngược lại."],
		["The cellars go deeper than the owners said.","Hầm rượu sâu hơn chủ nhà từng kể."],
		["Good soil, this. It took a lot of digging.","Đất này tốt. Người ta đã đào nhiều lắm."],
		["They set the table for harvest. It is still set.","Bàn tiệc mùa nho bày sẵn. Tới giờ vẫn nguyên."]]
}
# Forty per kind of land, in the order of Tactics.HABITAT. A sign is painted and
# short, a wall writing was done in a hurry, a note is a sentence on paper.
# "s", "w" or "n", then English, then Vietnamese.
const MARKS=[
	# town
	["s|HOME 12, EMPTY|NHÀ 12, KHÔNG NGƯỜI",
	"s|DOG INSIDE|TRONG NHÀ CÓ CHÓ",
	"s|SLOW, CHILDREN|ĐI CHẬM, CÓ TRẺ EM",
	"s|NO WATER HERE|Ở ĐÂY HẾT NƯỚC",
	"s|BUS STOPS HERE NO MORE|XE BUÝT KHÔNG DỪNG NỮA",
	"s|SCHOOL CLOSED|TRƯỜNG ĐÓNG CỬA",
	"s|CASH ONLY, THEN NOTHING|CHỈ NHẬN TIỀN MẶT, RỒI THÔI",
	"s|SHELTER FULL|CHỖ TRÚ ĐÃ KÍN",
	"s|ROAD BLOCKED AHEAD|PHÍA TRƯỚC BỊ CHẶN",
	"s|SEARCHED, 2 DEAD|ĐÃ TÌM, 2 NGƯỜI CHẾT",
	"s|SOLD OUT|HẾT HÀNG",
	"s|KEEP CURTAINS SHUT|KÉO KÍN RÈM",
	"s|LOST CAT, STILL LOST|LẠC MÈO, VẪN CHƯA THẤY",
	"w|WE WENT TO THE LAKE|CHÚNG TÔI RA HỒ RỒI",
	"w|DO NOT KNOCK|ĐỪNG GÕ CỬA",
	"w|NOT DAD ANY MORE|KHÔNG CÒN LÀ BỐ NỮA",
	"w|TAKE WHAT YOU NEED|CẦN GÌ CỨ LẤY",
	"w|UPSTAIRS IS OURS|TẦNG TRÊN LÀ CỦA CHÚNG TÔI",
	"w|THEY LEARN DOORS|CHÚNG BIẾT MỞ CỬA RỒI",
	"w|40 HOUSES, 3 LIGHTS|40 NHÀ, 3 NGỌN ĐÈN",
	"w|MIA WAIT AT GRANDMA'S|MIA ĐỢI Ở NHÀ BÀ NHÉ",
	"w|QUIET AFTER 6|SAU 6 GIỜ GIỮ IM LẶNG",
	"w|THE SCHOOL IS NOT SAFE|TRƯỜNG HỌC KHÔNG AN TOÀN",
	"w|HE ANSWERED THE BELL|ANH ẤY RA MỞ CỬA",
	"w|STILL HERE, DAY 19|VẪN CÒN ĐÂY, NGÀY 19",
	"w|GOD SAW THIS STREET|TRỜI CÓ THẤY PHỐ NÀY",
	"n|Key is under the blue pot. Lock it again, please.|Chìa khóa dưới chậu xanh. Xin khóa lại giúp.",
	"n|Fed the fish. Took the car. Sorry about the fence.|Đã cho cá ăn. Đã lấy xe. Xin lỗi vì cái hàng rào.",
	"n|Mrs Hall at 9 will not leave. Check on her.|Bà Hall nhà số 9 không chịu đi. Ghé xem bà nhé.",
	"n|If you read this, Ben, we took the north road.|Ben, nếu con đọc được thì cả nhà đi đường bắc.",
	"n|Milk, bread, batteries. Then just batteries.|Sữa, bánh mì, pin. Dòng dưới chỉ còn pin.",
	"n|The baby sleeps in the bath. It is the only quiet room.|Bé ngủ trong bồn tắm. Chỉ phòng đó là yên.",
	"n|I heard the neighbours all night. They left on Monday.|Cả đêm nghe tiếng nhà bên. Mà họ đi từ thứ Hai.",
	"n|Rent is paid until June. Funny thing to worry about.|Tiền nhà đã đóng tới tháng Sáu. Giờ lo làm gì nữa.",
	"n|Do not use the front stairs. I took out four steps.|Đừng đi cầu thang trước. Tôi tháo bốn bậc rồi.",
	"n|We buried him by the swing. Please walk around.|Chúng tôi chôn nó cạnh xích đu. Xin đi vòng.",
	"n|Bus 14 came back. Nobody got off.|Xe buýt 14 quay về. Không ai bước xuống.",
	"n|I left the radio on so the house sounds full.|Tôi để radio bật cho nhà đỡ vắng.",
	"n|Counted nine at the corner. They stand and wait.|Đếm được chín con ở góc phố. Chúng đứng đợi.",
	"n|Our door is the one with no handle. Whistle twice.|Cửa nhà tôi không có tay nắm. Huýt sáo hai tiếng."],
	# industry
	["s|HARD HATS BEYOND HERE|QUA ĐÂY PHẢI ĐỘI MŨ",
	"s|DANGER, LIVE RAIL|NGUY HIỂM, RAY CÓ ĐIỆN",
	"s|LOCK OUT BEFORE REPAIR|NGẮT ĐIỆN TRƯỚC KHI SỬA",
	"s|MAX LOAD 8 TONS|TẢI TRỌNG 8 TẤN",
	"s|SHIFT B, DO NOT ENTER|CA B, CẤM VÀO",
	"s|NO NAKED FLAME|CẤM LỬA",
	"s|DAYS WITHOUT INJURY: 0|SỐ NGÀY AN TOÀN: 0",
	"s|HOT PIPE|ỐNG NÓNG",
	"s|STOP, TRAIN CROSSING|DỪNG LẠI, CÓ TÀU",
	"s|EAR PROTECTION|ĐEO BỊT TAI",
	"s|OUT OF ORDER|MÁY HỎNG",
	"s|EMERGENCY STOP|DỪNG KHẨN CẤP",
	"s|LOADING, KEEP LEFT|BỐC HÀNG, ĐI BÊN TRÁI",
	"s|GENERATOR, DO NOT TOUCH|MÁY PHÁT, CẤM CHẠM",
	"w|THE LINE KEPT RUNNING|DÂY CHUYỀN VẪN CHẠY",
	"w|NIGHT SHIFT STAYED|CA ĐÊM Ở LẠI",
	"w|DO NOT START NO. 3|ĐỪNG BẬT MÁY SỐ 3",
	"w|THEY COME TO THE NOISE|CÓ TIẾNG ĐỘNG LÀ CHÚNG TỚI",
	"w|WE WELDED IT SHUT|CHÚNG TÔI HÀN KÍN RỒI",
	"w|LAST TRAIN 04:10|CHUYẾN CUỐI 04:10",
	"w|BOSS LEFT ON FRIDAY|SẾP CHUỒN TỪ THỨ SÁU",
	"w|UNPAID AND STILL HERE|KHÔNG LƯƠNG MÀ VẪN Ở ĐÂY",
	"w|POWER MEANS LIGHT MEANS THEM|CÓ ĐIỆN, CÓ SÁNG, CÓ CHÚNG",
	"w|SAFE UP ON THE CRANE|TRÊN CẦN CẨU THÌ AN TOÀN",
	"w|CRANE NOT SAFE|CẦN CẨU KHÔNG AN TOÀN",
	"w|DON'T LOOK IN THE FURNACE|ĐỪNG NHÌN VÀO LÒ",
	"w|11 IN, 4 OUT|11 VÀO, 4 RA",
	"n|Press jammed again. Not with metal this time.|Máy ép lại kẹt. Lần này không phải do kim loại.",
	"n|Fuses are in the canteen, inside the coffee tin.|Cầu chì để ở căng tin, trong hộp cà phê.",
	"n|Do not blow the whistle. We learned that on Monday.|Đừng thổi còi. Hôm thứ Hai đã trả giá rồi.",
	"n|Boiler holds until Thursday. After that, stay away.|Nồi hơi trụ được tới thứ Năm. Sau đó tránh xa.",
	"n|Signed out: Marek, Ola, Finn. Not signed out: the rest.|Đã ra: Marek, Ola, Finn. Chưa ra: những người còn lại.",
	"n|Forklift key is on the hook. It pulls to the right.|Chìa xe nâng treo trên móc. Xe hay lệch phải.",
	"n|Car 6 is cold storage. Car 7 was people. Do not open 7.|Toa 6 là hàng lạnh. Toa 7 là người. Đừng mở toa 7.",
	"n|The magnet lifts them too, if they wear plates.|Nam châm nhấc được cả chúng, nếu chúng mặc giáp.",
	"n|I ran the belt all night so they would follow it.|Tôi cho băng tải chạy cả đêm để dụ chúng theo.",
	"n|Pay packets are in the safe. Nobody asked for theirs.|Phong bì lương còn trong két. Chẳng ai hỏi lấy.",
	"n|Turn off the lights when you leave. Please, this once.|Đi thì nhớ tắt đèn. Lần này thôi, làm ơn.",
	"n|Oil on the stairs is on purpose.|Dầu trên cầu thang là cố ý đổ.",
	"n|Ola says the drain runs to the river. She went first.|Ola bảo cống thông ra sông. Cô ấy đi trước rồi."],
	# medical
	["s|TRIAGE, FORM A LINE|PHÂN LOẠI, XẾP HÀNG",
	"s|VISITING HOURS ENDED|HẾT GIỜ THĂM BỆNH",
	"s|WARD FULL|PHÒNG BỆNH ĐÃ KÍN",
	"s|WASH HANDS|RỬA TAY",
	"s|STERILE AREA|KHU VÔ TRÙNG",
	"s|NO VISITORS|CẤM THĂM",
	"s|BLOOD DONORS THIS WAY|HIẾN MÁU ĐI LỐI NÀY",
	"s|OXYGEN, NO FLAME|CÓ OXY, CẤM LỬA",
	"s|MASKS BEYOND THIS DOOR|QUA CỬA PHẢI ĐEO KHẨU TRANG",
	"s|MORGUE, STAFF ONLY|NHÀ XÁC, CHỈ NHÂN VIÊN",
	"s|QUIET, PATIENTS ASLEEP|GIỮ YÊN LẶNG, BỆNH NHÂN NGỦ",
	"s|TAG BEFORE ENTRY|ĐEO THẺ TRƯỚC KHI VÀO",
	"s|ISOLATION, KNOCK FIRST|KHU CÁCH LY, GÕ CỬA TRƯỚC",
	"s|EXIT SEALED|LỐI RA ĐÃ NIÊM PHONG",
	"w|WARD 5 IS AWAKE|PHÒNG 5 TỈNH RỒI",
	"w|WE RAN OUT OF BEDS FIRST|THIẾU GIƯỜNG TRƯỚC TIÊN",
	"w|NOT ASLEEP|KHÔNG PHẢI ĐANG NGỦ",
	"w|DO NOT TAKE THE LIFT|ĐỪNG ĐI THANG MÁY",
	"w|SHE STAYED WITH THEM|CÔ ẤY Ở LẠI VỚI HỌ",
	"w|IT IS IN THE BLOOD BANK|NÓ Ở TRONG KHO MÁU",
	"w|LEAVE THE STRAPS ON|ĐỪNG THÁO DÂY BUỘC",
	"w|NO MORE TAGS|HẾT THẺ RỒI",
	"w|COUNT TO TEN, THEN CHECK|ĐẾM TỚI MƯỜI RỒI HÃY XEM",
	"w|THEY WAKE WHEN YOU CRY|KHÓC LÀ CHÚNG TỈNH",
	"w|ROOM 9 WAS KIND|PHÒNG 9 LÀ NGƯỜI TỐT",
	"w|THE CURE IS A LIE|LÀM GÌ CÓ THUỐC CHỮA",
	"w|HELP WAS HERE, IT LEFT|CỨU TRỢ ĐÃ TỚI, RỒI ĐI MẤT",
	"n|Bed 14 asked for water after we signed the sheet.|Giường 14 xin nước sau khi đã ký giấy báo tử.",
	"n|Morphine is behind the hymn books. Use it well.|Morphine giấu sau chồng thánh ca. Dùng cho đáng.",
	"n|Dr Anwar has not slept for four days. Let him sit.|Bác sĩ Anwar thức bốn ngày rồi. Để ông ấy ngồi.",
	"n|The fever breaks at dawn. Then you must be quick.|Gần sáng thì hạ sốt. Lúc đó phải thật nhanh tay.",
	"n|Visitors stopped coming. The patients did not.|Người thăm thôi không đến. Bệnh nhân vẫn đến.",
	"n|Boil it twice. Then boil it again.|Đun sôi hai lần. Rồi đun lại lần nữa.",
	"n|I gave my daughter's bed away. She did not need it.|Tôi nhường giường của con gái. Nó không cần nữa.",
	"n|Names are on their wrists. Please write them down.|Tên ghi trên cổ tay họ. Xin chép lại giúp.",
	"n|The generator feeds ward 2 only. Nobody lives in 2.|Máy phát chỉ nuôi phòng 2. Phòng 2 còn ai sống đâu.",
	"n|Do not open the cold drawers. They push from inside.|Đừng mở ngăn lạnh. Bên trong có thứ đang đẩy.",
	"n|She sang to them. It worked for a while.|Cô ấy hát cho chúng nghe. Cũng yên được một lúc.",
	"n|Last clean needle went to a boy. I would do it again.|Kim sạch cuối cùng cho một cậu bé. Tôi không hối.",
	"n|If I am on this list, do not wait for me.|Nếu tên tôi có trong danh sách này thì đừng chờ."],
	# military
	["s|HALT, SHOW HANDS|ĐỨNG LẠI, GIƠ TAY LÊN",
	"s|RESTRICTED AREA|KHU VỰC HẠN CHẾ",
	"s|MINES|CÓ MÌN",
	"s|LIVE FIRE RANGE|TRƯỜNG BẮN ĐẠN THẬT",
	"s|CHECKPOINT 3|CHỐT KIỂM SOÁT 3",
	"s|ONE AT A TIME|TỪNG NGƯỜI MỘT",
	"s|TURN BACK OR BE SHOT|QUAY LẠI, KHÔNG SẼ BỊ BẮN",
	"s|CIVILIANS LEFT LANE|DÂN THƯỜNG ĐI LÀN TRÁI",
	"s|AMMO POINT|ĐIỂM CẤP ĐẠN",
	"s|NO LIGHTS AFTER DARK|TỐI ĐẾN CẤM BẬT ĐÈN",
	"s|MESS CLOSED|NHÀ ĂN ĐÓNG CỬA",
	"s|ARMORY, SIGN HERE|KHO SÚNG, KÝ TẠI ĐÂY",
	"s|EVACUATION, GATE 2|SƠ TÁN QUA CỔNG 2",
	"s|SECTOR LOST|KHU NÀY ĐÃ MẤT",
	"w|WE HELD NINE DAYS|CHÚNG TÔI GIỮ CHÍN NGÀY",
	"w|NO RELIEF IS COMING|KHÔNG CÓ AI TỚI THAY CA",
	"w|COUNT YOUR ROUNDS TWICE|ĐẾM ĐẠN HAI LẦN",
	"w|THEY WORE OUR UNIFORM|CHÚNG MẶC QUÂN PHỤC CỦA TA",
	"w|ORDERS STOPPED TUESDAY|TỪ THỨ BA KHÔNG CÒN LỆNH",
	"w|GATE OPENED FROM INSIDE|CỔNG BỊ MỞ TỪ BÊN TRONG",
	"w|SIX LEFT, FOUR GUNS|CÒN SÁU NGƯỜI, BỐN SÚNG",
	"w|SECOND SQUAD WAS HERE|TIỂU ĐỘI HAI ĐÃ Ở ĐÂY",
	"w|DO NOT SALUTE THEM|ĐỪNG CHÀO CHÚNG",
	"w|WE SHOT AT THE CROWD|CHÚNG TÔI ĐÃ BẮN VÀO ĐÁM ĐÔNG",
	"w|TELL MY BROTHER I STAYED|NHẮN ANH TÔI LÀ TÔI Ở LẠI",
	"w|AIM LOW, THEN HIGH|BẮN CHÂN TRƯỚC, ĐẦU SAU",
	"w|THE CAPTAIN WALKED OUT|ĐẠI ÚY TỰ ĐI RA NGOÀI",
	"n|Password was RIVER. Nobody has asked for a week.|Mật khẩu là SÔNG. Cả tuần nay chẳng ai hỏi.",
	"n|Sentry log 02:40. Movement. 02:41. More. End of log.|Sổ gác 02:40, có động. 02:41, thêm nữa. Hết sổ.",
	"n|Belts are counted. Friends are not. Fix that.|Đạn thì đếm kỹ. Anh em thì không. Sửa đi.",
	"n|We painted the gate again. It gave the men something.|Lại sơn cổng. Cho anh em có việc mà làm.",
	"n|Half rations from today. Quarter from Sunday.|Từ hôm nay nửa suất. Từ Chủ nhật còn một phần tư.",
	"n|If the siren stops, the tower is gone. Do not go up.|Còi tắt là mất tháp rồi. Đừng trèo lên.",
	"n|My boots are good. Size 43. Take them.|Đôi giày tôi còn tốt. Cỡ 43. Cứ lấy mà đi.",
	"n|They asked us to burn the lists. I kept one page.|Họ bắt đốt danh sách. Tôi giữ lại một trang.",
	"n|The radio plays our own message back to us.|Bộ đàm phát lại đúng lời của chúng tôi.",
	"n|Sergeant sleeps standing. We all pretend not to see.|Trung sĩ ngủ đứng. Ai cũng làm như không thấy.",
	"n|Wire holds until rain. It has been raining.|Rào thép trụ tới khi mưa. Mà trời đang mưa.",
	"n|Fuel for one truck. We drew cards for the seats.|Xăng đủ một xe. Chúng tôi rút bài chọn chỗ.",
	"n|I was on the wall when it opened. I heard the bolt.|Lúc cổng mở tôi ở trên tường. Tôi nghe tiếng then."],
	# flood
	["s|DEEP WATER|NƯỚC SÂU",
	"s|NO SWIMMING|CẤM BƠI",
	"s|BOATS FULL|THUYỀN ĐÃ KÍN CHỖ",
	"s|HIGH WATER MARK|VẠCH NƯỚC DÂNG",
	"s|PIER CLOSED|CẦU TÀU ĐÓNG",
	"s|FERRY DOES NOT RUN|PHÀ NGỪNG CHẠY",
	"s|SIREN MEANS CLIMB|CÒI HÚ LÀ LEO LÊN CAO",
	"s|DO NOT DRINK|KHÔNG UỐNG ĐƯỢC",
	"s|LIFE JACKETS|ÁO PHAO",
	"s|WEAK PLANKS|VÁN MỤC",
	"s|CARGO HELD, SICKNESS|GIỮ HÀNG VÌ DỊCH BỆNH",
	"s|FLOODGATE, KEEP BACK|CỬA XẢ, LÙI RA",
	"s|LAST DRY ROAD|ĐƯỜNG KHÔ CUỐI CÙNG",
	"s|NO FISHING, STILL|VẪN CẤM CÂU CÁ",
	"w|THEY WALK ON THE BOTTOM|CHÚNG ĐI DƯỚI ĐÁY",
	"w|ROPE CUT FROM BELOW|DÂY BỊ CẮT TỪ BÊN DƯỚI",
	"w|WATER WAS HERE|NƯỚC TỪNG TỚI ĐÂY",
	"w|WE TOOK THE ROOF|CHÚNG TÔI LÊN MÁI NHÀ",
	"w|DO NOT ANSWER THE HORN|ĐỪNG ĐÁP TIẾNG CÒI TÀU",
	"w|THE SHIP CAME IN DARK|TÀU VÀO BẾN KHÔNG BẬT ĐÈN",
	"w|HOLD 3 KNOCKS BACK|HẦM TÀU 3 CÓ TIẾNG GÕ LẠI",
	"w|FOLLOW THE HIGH WALL|MEN THEO BỜ TƯỜNG CAO",
	"w|NOT DROWNED ENOUGH|CHẾT ĐUỐI MÀ CHƯA CHẾT HẲN",
	"w|TWO BOATS, NO OARS|HAI THUYỀN, KHÔNG MÁI CHÈO",
	"w|SHE WENT IN AFTER HIM|CÔ ẤY NHẢY XUỐNG THEO ANH TA",
	"w|THE WEEDS ARE HAIR|RONG KIA LÀ TÓC",
	"w|KEEP YOUR FEET DRY|ĐỪNG ĐỂ ƯỚT CHÂN",
	"n|Level rose a hand since noon. Moving upstairs.|Từ trưa nước dâng một gang tay. Dọn lên lầu.",
	"n|Nets came up torn, then full, then I stopped looking.|Lưới lên thì rách, rồi đầy, rồi tôi thôi không nhìn.",
	"n|The lamp on the buoy is a trick. It moves.|Đèn trên phao là bẫy đấy. Nó biết di chuyển.",
	"n|Tie the boat short. They pull on a long rope.|Buộc thuyền dây ngắn thôi. Dây dài là chúng kéo.",
	"n|Manifest says 210 crates. 209 were crates.|Vận đơn ghi 210 kiện. 209 kiện là hàng thật.",
	"n|Salt keeps them slower. We are out of salt.|Muối làm chúng chậm đi. Nhà tôi hết muối rồi.",
	"n|Harbour master sleeps on the crane. Shout up.|Trưởng cảng ngủ trên cần cẩu. Gọi to lên.",
	"n|Do not wade after dark, not even to the knee.|Trời tối đừng lội nước, dù chỉ tới đầu gối.",
	"n|The gate wheel turns left. Forty turns. Count aloud.|Bánh cửa xả quay trái bốn mươi vòng. Đếm to lên.",
	"n|Father says the river gives back. I wish it did not.|Bố bảo sông sẽ trả lại. Tôi ước nó đừng trả.",
	"n|Found his boat at the reeds. Kettle still warm.|Thấy thuyền anh ấy ngoài bãi lau. Ấm nước còn nóng.",
	"n|We burn driftwood. It smells like the ones who came.|Chúng tôi đốt củi vớt. Khói có mùi của chúng.",
	"n|If the tide brings a bell, leave it ringing.|Triều có đưa chuông vào thì cứ để nó kêu."],
	# wild
	["s|TRAIL CLOSED|ĐƯỜNG MÒN ĐÓNG",
	"s|PRIVATE LAND|ĐẤT TƯ NHÂN",
	"s|FIRE RISK: EXTREME|NGUY CƠ CHÁY: RẤT CAO",
	"s|BEARS SEEN HERE|ĐÃ THẤY GẤU Ở ĐÂY",
	"s|FRESH EGGS|TRỨNG TƯƠI",
	"s|BEWARE OF THE BULL|COI CHỪNG BÒ ĐỰC",
	"s|CAMP 2 KM|TRẠI 2 KM",
	"s|NO HUNTING|CẤM SĂN BẮN",
	"s|THIN ICE|BĂNG MỎNG",
	"s|LOGGING, STAND CLEAR|ĐANG ĐỐN CÂY, TRÁNH XA",
	"s|WELL IS BAD|GIẾNG NHIỄM ĐỘC",
	"s|GATE STAYS SHUT|LUÔN ĐÓNG CỔNG",
	"s|RANGER ON PATROL|KIỂM LÂM ĐANG TUẦN",
	"s|GRAIN, DO NOT CLIMB|KHO THÓC, CẤM TRÈO",
	"w|SLEEP IN THE TREES|NGỦ TRÊN CÂY THÔI",
	"w|THEY FOLLOW THE CREEK|CHÚNG ĐI DỌC CON SUỐI",
	"w|THE CATTLE TURNED FIRST|ĐÀN BÒ BỊ TRƯỚC TIÊN",
	"w|DO NOT LIGHT THE STOVE|ĐỪNG NHÓM BẾP",
	"w|NORTH IS BURNT|PHÍA BẮC CHÁY HẾT RỒI",
	"w|SCARECROW MOVED|BÙ NHÌN ĐỔI CHỖ RỒI",
	"w|DUG FIVE, FILLED SIX|ĐÀO NĂM HỐ, LẤP SÁU",
	"w|HE WALKED INTO THE CORN|ÔNG ẤY ĐI VÀO RUỘNG NGÔ",
	"w|NO SMOKE BY DAY|BAN NGÀY ĐỪNG ĐỂ CÓ KHÓI",
	"w|SNOW HIDES THE DITCH|TUYẾT CHE MẤT CON MƯƠNG",
	"w|THE DOG CAME BACK WRONG|CON CHÓ VỀ, NHƯNG KHÁC RỒI",
	"w|TAKE THE HIGH FIELD|ĐI LỐI RUỘNG CAO",
	"w|WE PLANTED ANYWAY|CHÚNG TÔI VẪN GIEO HẠT",
	"n|Traps by the creek. Marked with red wool. Mostly.|Bẫy đặt dọc suối, buộc len đỏ. Hầu hết là vậy.",
	"n|Milked at five, as always. Hands need something to do.|Năm giờ vẫn vắt sữa. Tay chân phải có việc mà làm.",
	"n|If you hear an axe at night, it is not one of us.|Đêm nghe tiếng rìu thì không phải người của trại.",
	"n|Seed is in the loft. Someone will want a spring.|Hạt giống trên gác xép. Rồi sẽ có người cần mùa xuân.",
	"n|The scarecrow has my husband's coat. Leave it on him.|Bù nhìn mặc áo của chồng tôi. Xin đừng cởi ra.",
	"n|Tracks circle the tent. One set. All night.|Vết chân vòng quanh lều. Một người. Suốt đêm.",
	"n|Ranger cabin has a stove and a good door.|Nhà kiểm lâm có bếp lò và cửa chắc.",
	"n|We gave the horses their gate. They did not come back.|Chúng tôi mở cổng cho ngựa. Chúng không quay lại.",
	"n|Harvest was good this year. That is the worst of it.|Năm nay được mùa. Nghĩ mà xót.",
	"n|Wind from the south smells of smoke and of them.|Gió nam đưa mùi khói, lẫn cả mùi chúng.",
	"n|Walk in the old ruts. The soft ground is not soil.|Đi theo vết xe cũ. Chỗ đất mềm không phải đất.",
	"n|Grandpa stayed with the bees. He said they know him.|Ông ở lại với đàn ong. Ông bảo chúng quen ông.",
	"n|Map is wrong past the ridge. The road ends in a pit.|Bản đồ sai từ sau sống núi. Đường cụt ở miệng hố."],
	# containment
	["s|LEVEL 4, NO RETURN|TẦNG 4, ĐÃ VÀO KHÔNG RA",
	"s|SUBJECTS IN TRANSIT|ĐANG CHUYỂN MẪU VẬT",
	"s|DO NOT FEED|KHÔNG CHO ĂN",
	"s|CELL OPEN|BUỒNG GIAM ĐANG MỞ",
	"s|AIRLOCK CYCLE 40 s|KHOANG KHÍ CHỜ 40 GIÂY",
	"s|DESTROY AFTER READING|ĐỌC XONG THÌ HỦY",
	"s|BADGE AT ALL TIMES|LUÔN ĐEO THẺ",
	"s|SAMPLE B, KEEP COLD|MẪU B, GIỮ LẠNH",
	"s|BURN ROOM|PHÒNG ĐỐT",
	"s|LAMP RED: DO NOT RUN|ĐÈN ĐỎ: ĐỪNG CHẠY",
	"s|NO NAMES, NUMBERS ONLY|CHỈ GHI SỐ, KHÔNG GHI TÊN",
	"s|BREACH IN 3, 5, 8|VỠ BUỒNG 3, 5, 8",
	"s|OBSERVATION ONLY|CHỈ ĐƯỢC QUAN SÁT",
	"s|FILTERS OVERDUE|LỌC KHÍ QUÁ HẠN",
	"w|IT KNOWS THE CODES|NÓ BIẾT MÃ CỬA",
	"w|WE MADE THIS|CHÚNG TA ĐÃ TẠO RA NÓ",
	"w|39 SAYS HELLO|SỐ 39 GỬI LỜI CHÀO",
	"w|THE WALL IS BREATHING|TƯỜNG ĐANG THỞ",
	"w|NOT A WALL|KHÔNG PHẢI TƯỜNG",
	"w|IT ONLY WANTED OUT|NÓ CHỈ MUỐN RA NGOÀI",
	"w|DO NOT CUT THE ROOTS|ĐỪNG CẮT RỄ",
	"w|THE GLASS WAS FOR US|LỚP KÍNH LÀ ĐỂ NHỐT TA",
	"w|FEED IT AND IT SLEEPS|CHO ĂN THÌ NÓ NGỦ",
	"w|IT DOES NOT SLEEP NOW|GIỜ NÓ KHÔNG NGỦ NỮA",
	"w|WHO SIGNED THIS|AI ĐÃ KÝ GIẤY NÀY",
	"w|I CAN HEAR IT COUNT|TÔI NGHE THẤY NÓ ĐẾM",
	"w|CLOSE THE DOOR ON ME|CỨ ĐÓNG CỬA, KỆ TÔI",
	"n|Subject calm when lights are off. We are not.|Tắt đèn thì mẫu vật yên. Còn chúng tôi thì không.",
	"n|It grew eleven centimetres during my lunch.|Tôi đi ăn trưa, nó lớn thêm mười một phân.",
	"n|Request for more guards denied. Request for mops granted.|Xin thêm lính gác: từ chối. Xin thêm giẻ lau: duyệt.",
	"n|Do not hum near cell 5. It learns the tune.|Đừng ngân nga gần buồng 5. Nó học theo đấy.",
	"n|The tissue sample was mine. I was not told.|Mẫu mô đó là của tôi. Không ai báo cho tôi cả.",
	"n|Third floor is grown over. We use the ducts now.|Tầng ba bị thịt mọc kín. Giờ phải đi ống gió.",
	"n|Night staff: if it speaks, write nothing down.|Kíp đêm chú ý: nó có nói thì đừng ghi lại.",
	"n|Fire works. Fire also opens the doors. Think.|Lửa có tác dụng. Lửa cũng làm cửa mở. Nghĩ kỹ đi.",
	"n|He put his hand on the glass. It put a hand there too.|Anh ấy áp tay lên kính. Nó cũng áp tay lên.",
	"n|Shipment 12 left before the test came back.|Chuyến hàng 12 đi trước khi có kết quả thử.",
	"n|My badge still opens everything. I wish it did not.|Thẻ của tôi vẫn mở được mọi cửa. Giá mà không.",
	"n|We stopped using the word patient in March.|Từ tháng Ba chúng tôi thôi dùng chữ bệnh nhân.",
	"n|If the floor feels soft, go back the way you came.|Thấy sàn mềm dưới chân thì quay lại lối cũ."],
	# desert
	["s|NEXT GAS 99 MILES|TRẠM XĂNG KẾ 99 DẶM",
	"s|NO SERVICE|NGỪNG PHỤC VỤ",
	"s|ROOMS, NO QUESTIONS|CÓ PHÒNG, KHÔNG HỎI HAN",
	"s|ICE COLD WATER|NƯỚC ĐÁ",
	"s|TAR, KEEP OFF|HẮC ÍN, TRÁNH RA",
	"s|SAND ON ROAD|CÁT TRÀN MẶT ĐƯỜNG",
	"s|WELL DRY|GIẾNG CẠN",
	"s|OIL LEASE 7|MỎ DẦU LÔ 7",
	"s|MOTEL, VACANCY|NHÀ NGHỈ CÒN PHÒNG",
	"s|LAST SHADE|BÓNG RÂM CUỐI CÙNG",
	"s|RADIATOR WATER ONLY|NƯỚC CHỈ ĐỂ ĐỔ KÉT XE",
	"s|SINKHOLE|HỐ SỤT",
	"s|BORDER CLOSED|BIÊN GIỚI ĐÓNG",
	"s|TRADE BY DAY ONLY|CHỈ TRAO ĐỔI BAN NGÀY",
	"w|THEY COME UP FROM BELOW|CHÚNG TRỒI LÊN TỪ DƯỚI ĐẤT",
	"w|STAND ON THE ROCK|ĐỨNG TRÊN ĐÁ",
	"w|WALK AT NIGHT, DIE AT NIGHT|ĐI ĐÊM THÌ CHẾT ĐÊM",
	"w|THE PUMP CALLS THEM|TIẾNG BƠM GỌI CHÚNG TỚI",
	"w|WATER UNDER ROOM 6|DƯỚI PHÒNG 6 CÓ NƯỚC",
	"w|NO WATER UNDER ROOM 6|DƯỚI PHÒNG 6 HẾT NƯỚC RỒI",
	"w|SUN DOES NOT STOP THEM|NẮNG KHÔNG CẢN ĐƯỢC CHÚNG",
	"w|TIRES BURN ALL NIGHT|LỐP XE CHÁY ĐƯỢC CẢ ĐÊM",
	"w|WE HEADED FOR THE MESA|CHÚNG TÔI ĐI VỀ NÚI BÀN",
	"w|SHAKE OUT YOUR BOOTS|GIŨ GIÀY TRƯỚC KHI XỎ",
	"w|JUAN HAS THE TRUCK|JUAN ĐANG GIỮ XE",
	"w|JUAN DID NOT WAIT|JUAN KHÔNG ĐỢI",
	"w|OWE THE CANTINA 4|CÒN NỢ QUÁN RƯỢU 4 ĐỒNG",
	"n|Three days to the coast on foot. Two if you are chased.|Đi bộ ba ngày thì tới biển. Bị đuổi thì hai ngày.",
	"n|Do not camp in the wash. Rain comes from far away.|Đừng ngủ dưới lòng khô. Mưa đổ về từ nơi rất xa.",
	"n|The tar took a dog, then the man who went for the dog.|Hắc ín nuốt con chó, rồi nuốt người đi cứu nó.",
	"n|Rig 3 runs by itself. We cut the wire last week.|Giàn 3 tự chạy. Tuần trước đã cắt dây rồi mà.",
	"n|Drink before you are thirsty. Then ration that too.|Uống trước khi thấy khát. Rồi chia nhỏ phần đó ra.",
	"n|Vultures left. When they go, you should go.|Kền kền bỏ đi rồi. Chúng đi thì mình cũng nên đi.",
	"n|Room 2 has a bullet hole and the best mattress.|Phòng 2 có vết đạn và cái nệm êm nhất.",
	"n|Ground hums at noon. I put my ear to it once.|Giữa trưa đất kêu ù ù. Tôi áp tai nghe một lần thôi.",
	"n|She drew the stars on the ceiling so we could sleep.|Con bé vẽ sao lên trần để cả nhà dễ ngủ.",
	"n|Fuel is under the sign, two steps toward the hills.|Xăng chôn dưới tấm biển, hai bước về phía đồi.",
	"n|Heat makes them slower. It makes us stupid.|Nóng làm chúng chậm đi. Còn mình thì lú đi.",
	"n|Left the key in the bible. Seemed the place for it.|Chìa khóa kẹp trong kinh thánh. Để đó là hợp nhất.",
	"n|A convoy passed at dawn. All the drivers were asleep.|Rạng sáng có đoàn xe qua. Tài xế nào cũng nhắm mắt."],
	# coast
	["s|STRONG CURRENT|DÒNG CHẢY XIẾT",
	"s|LIFEBOAT 2, TAKEN|XUỒNG CỨU SINH 2, ĐÃ DÙNG",
	"s|LIGHTHOUSE, NO ENTRY|HẢI ĐĂNG, CẤM VÀO",
	"s|BRINE POOL, LIVE WIRE|HỒ MUỐI, CÓ ĐIỆN",
	"s|ICE HOUSE|NHÀ TRỮ ĐÁ",
	"s|TIDE TABLE: WRONG|BẢNG TRIỀU: SAI",
	"s|FISH TODAY: NONE|CÁ HÔM NAY: KHÔNG CÓ",
	"s|WRECK, KEEP CLEAR|XÁC TÀU, TRÁNH XA",
	"s|SALT WORKS|XƯỞNG MUỐI",
	"s|NETS, WATCH YOUR STEP|CÓ LƯỚI, NHÌN CHÂN",
	"s|HORN SOUNDS IN FOG|CÓ SƯƠNG LÀ HÚ CÒI",
	"s|SLIPWAY CLOSED|ĐƯỜNG TRƯỢT TÀU ĐÓNG",
	"s|BEACH CLOSED|BÃI BIỂN ĐÓNG CỬA",
	"s|MOORING FULL|HẾT CHỖ NEO",
	"w|THE SEA GAVE THEM BACK|BIỂN TRẢ CHÚNG LẠI",
	"w|DO NOT WAVE AT SHIPS|ĐỪNG VẪY TÀU",
	"w|KEEP THE LAMP TURNING|GIỮ CHO ĐÈN QUAY",
	"w|IT WAS IN THE ICE|NÓ NẰM TRONG ĐÁ LẠNH",
	"w|SEVEN WEEKS CLEAN|BẢY TUẦN KHÔNG AI BỆNH",
	"w|THEN WE LANDED|RỒI CHÚNG TÔI CẬP BỜ",
	"w|SLEEP ABOVE THE TIDE|NGỦ CAO HƠN MỰC TRIỀU",
	"w|SALT THE DOORSTEP|RẮC MUỐI TRƯỚC CỬA",
	"w|CREW OF 9, GRAVES 8|9 THỦY THỦ, 8 NẤM MỘ",
	"w|LISTEN FOR DRAGGING|NGHE XEM CÓ TIẾNG KÉO LÊ",
	"w|FOG IS THEIR HOUR|SƯƠNG XUỐNG LÀ GIỜ CỦA CHÚNG",
	"w|GULLS WON'T LAND|HẢI ÂU KHÔNG CHỊU ĐẬU",
	"w|WAIT FOR THE LOW TIDE|ĐỢI NƯỚC RÒNG",
	"n|Keeper's log. Lamp lit. Something lit it before me.|Sổ gác đèn. Đèn đã thắp. Có thứ thắp trước tôi.",
	"n|The captain went down to the hold with a hymn book.|Thuyền trưởng xuống hầm tàu, cầm theo sách thánh ca.",
	"n|We traded salt for shells. The other kind of shells.|Chúng tôi đổi muối lấy đạn. Chẳng ai cần ốc nữa.",
	"n|Low tide at 4. You have twenty minutes on the sand.|Bốn giờ nước ròng. Có hai mươi phút trên bãi cát.",
	"n|Every net has a hand in it. I sell no more fish.|Mẻ lưới nào cũng có bàn tay. Tôi thôi bán cá.",
	"n|Radio picked up a ship that sank in my father's time.|Bộ đàm bắt sóng con tàu chìm từ thời bố tôi.",
	"n|Do not drink the ice. It looks clean.|Đừng uống nước từ đá đó. Nhìn thì sạch lắm.",
	"n|She counts the waves. She says one is missing.|Con bé ngồi đếm sóng. Nó bảo thiếu mất một con.",
	"n|Boots dry on the stove. Owner did not come up.|Giày hong khô trên bếp. Chủ nó chưa lên bờ.",
	"n|The rope is good for two people. We are three.|Dây chịu được hai người. Chúng tôi có ba.",
	"n|Frozen brine holds a man until ten. Then it does not.|Mặt muối đóng băng chịu được tới mười giờ. Rồi thôi.",
	"n|I painted her name on the bow again. Just in case.|Tôi sơn lại tên cô ấy ở mũi thuyền. Biết đâu đấy.",
	"n|Fog came in at noon with footsteps inside it.|Trưa sương kéo vào. Trong sương có tiếng bước chân."],
	# hills
	["s|CELLAR TOURS CANCELLED|NGỪNG THĂM HẦM RƯỢU",
	"s|DO NOT RING THE BELL|CẤM RUNG CHUÔNG",
	"s|STEEP ROAD|ĐƯỜNG DỐC",
	"s|WINE FOR SALE|BÁN RƯỢU VANG",
	"s|FRESH BREAD, YESTERDAY|BÁNH MÌ, CỦA HÔM QUA",
	"s|CHAPEL OPEN ALL NIGHT|NHÀ NGUYỆN MỞ CẢ ĐÊM",
	"s|VINES SPRAYED, POISON|NHO ĐÃ PHUN THUỐC ĐỘC",
	"s|WALL UNSAFE|TƯỜNG SẮP ĐỔ",
	"s|HARVEST CANCELLED|HỦY MÙA THU HOẠCH",
	"s|NARROW LANE|NGÕ HẸP",
	"s|PRESS HOUSE|NHÀ ÉP NHO",
	"s|MIND THE STEPS|CẨN THẬN BẬC THANG",
	"s|VILLAGE CLOSED TO CARS|LÀNG CẤM Ô TÔ",
	"s|CASKS, DO NOT ROLL|THÙNG RƯỢU, KHÔNG LĂN",
	"w|ONE RING BRINGS TEN|MỘT TIẾNG CHUÔNG, MƯỜI CON TỚI",
	"w|WE RING IT FOR YOU|CHÚNG TÔI RUNG CHUÔNG CHO BẠN",
	"w|CELLAR 2 IS OCCUPIED|HẦM 2 CÓ KẺ Ở RỒI",
	"w|UP THE TERRACES|LÊN RUỘNG BẬC THANG",
	"w|SAINTS FACE THE WALL|TƯỢNG THÁNH QUAY VÀO TƯỜNG",
	"w|BREAD LEFT ON THE SILL|BÁNH ĐỂ TRÊN BẬU CỬA",
	"w|THE PRIEST LOCKED IT|CHA XỨ ĐÃ KHÓA CỬA",
	"w|THE PRIEST IS INSIDE|CHA XỨ Ở TRONG ĐÓ",
	"w|FOOTSTEPS IN THE CASKS|CÓ TIẾNG CHÂN TRONG HẦM THÙNG",
	"w|HIDE WHERE IT IS COLD|TRỐN Ở CHỖ LẠNH",
	"w|TWELVE CHAIRS, NO GUESTS|MƯỜI HAI GHẾ, KHÔNG KHÁCH",
	"w|FIRES ON THE OTHER HILL|ĐỒI BÊN KIA CÓ LỬA",
	"w|SOFT SHOES ONLY|CHỈ ĐI GIÀY MỀM",
	"n|My turn on the rope tonight. Bake for the children.|Tối nay tới lượt tôi kéo chuông. Làm bánh cho lũ trẻ.",
	"n|The old vintage is behind the false wall. Drink it.|Rượu lâu năm ở sau bức tường giả. Lấy mà uống.",
	"n|They fill the square when it rings, then they stand.|Chuông kêu là chúng kín quảng trường, rồi đứng yên.",
	"n|Goats went up the hill by themselves. We followed.|Đàn dê tự kéo nhau lên đồi. Chúng tôi đi theo.",
	"n|Anna rang until morning. We found the rope still swinging.|Anna rung tới sáng. Lúc chúng tôi tới, dây còn đung đưa.",
	"n|Three families in one cellar. We take turns at the air.|Ba nhà chung một hầm. Thay nhau ra hít thở.",
	"n|Grapes rot sweet. It hides the other smell.|Nho thối có mùi ngọt. Nó át cái mùi kia.",
	"n|The path behind the chapel is steep and nobody guards it.|Lối sau nhà nguyện dốc lắm, nhưng không ai canh.",
	"n|We buried the good knives. Look under the lemon tree.|Dao tốt chôn dưới gốc chanh. Đào lên mà dùng.",
	"n|Grandmother still sets a place for him. We let her.|Bà vẫn dọn chỗ cho ông. Chúng tôi cứ để bà làm.",
	"n|Bell is cracked. It carries further now, not less.|Chuông nứt rồi. Tiếng lại vang xa hơn trước.",
	"n|Do not lean on the terrace wall by the third olive.|Đừng tựa tường bậc thang chỗ cây ô liu thứ ba.",
	"n|If the lamps on the road go out, count us as gone.|Đèn dọc đường tắt hết thì coi như chúng tôi đã mất."]]
var wait=FIRST
var hold=0.
var still=0.
var ready=0.
var arms=null
var fresh={}
var kind=0
var rng=RandomNumberGenerator.new()

func setup(g):
	rng.seed=g.run_seed*53+g.room*271+7
	wait=FIRST
	hold=0.
	still=0.
	ready=0.
	arms=null
	fresh={}

# What has been said, kept with the run so a loaded save does not repeat it.
func book(g):
	var s=g.op.s
	if not s.has("voices"):s.voices={"room":-1,"said":0,"here":[],"used":[],"met":[]}
	if s.voices.room!=g.room:
		s.voices.room=g.room
		s.voices.said=0
		s.voices.here=[]
	return s.voices

func tick(g,me,dt):
	var b=book(g)
	watch(g,me,b,dt)
	wait-=dt
	if g.story.radio_time>0.:
		hold=HOLD
		return
	hold=maxf(0.,hold-dt)
	if hold>0. or b.said>=MOST or wait>PAUSE[0]*.5 or not clear(g,me):return
	var key=moment(g,b)
	if key=="" or wait>0. and not key in SOON:return
	speak(g,b,key)

# Things worth a word that pass quickly.
func watch(g,me,b,dt):
	for key in fresh.keys():
		fresh[key]-=dt
		if fresh[key]<=0.:fresh.erase(key)
	still=still+dt if g.feel.haunt.omens.tension<.07 else 0.
	ready=ready+dt if g.expedition.phase==g.expedition.Phase.EXTRACTION_READY else 0.
	var own=g.bag.s.guns.map(func(row):return row.id)
	if arms!=null and own.any(func(id):return not id in arms):fresh.gun=16.
	arms=own
	for z in g.enemies:
		if z.breed<10 or z.breed>29 or z.health<=0 or z.breed-10 in b.met:continue
		var p=g.flat(z)
		if p.distance_to(me)>NEAR and Horde.seen(g,p):
			fresh.beast=3.
			kind=z.breed-10
			return

# No line over a warning, a wound, a radio job or somebody at arm's length.
func clear(g,me):
	var ex=g.expedition
	var ph=ex.Phase
	if g.convoy.driving or ex.horde.warning>0. or g.op.threat.alert>0. or g.op.tactics.s.warn>0. or g.op.threat.alpha.moves.jam>0.:return false
	if ex.phase==ph.HORDE_ASSAULT:
		if ex.lull<=5.:return false
	elif not ex.phase in [ph.EXPLORATION,ph.THREAT_ESCALATION,ph.EXTRACTION_READY]:return false
	if is_instance_valid(g.current_boss) and g.current_boss.health>0:return false
	var omens=g.feel.haunt.omens
	if omens.live or omens.tension>(.5 if hurt(g) else CALM) or g.feel.haunt.pursuer.near(g):return false
	for j in g.op.director.active():
		if j.status=="engaged" or j.get("age",99.)<9.:return false
	for z in g.enemies:
		if z.health>0 and not z.has_meta("sleep") and g.flat(z).distance_to(me)<NEAR:return false
	return true

func hurt(g):return g.player.health<g.max_health()*.35

func moment(g,b):
	var ex=g.expedition
	var ph=ex.Phase
	var first=func(key):return not key in b.here
	if ex.phase==ph.EXTRACTION_READY:return "ready" if ready>14. and first.call("ready") else ""
	if ex.phase==ph.HORDE_ASSAULT:return "alpha" if first.call("alpha") else ""
	if fresh.has("beast"):return "beast"
	if hurt(g) and first.call("low"):return "low"
	if fresh.has("gun") and first.call("gun"):return "gun"
	var w=g.op.weather
	if w.active and first.call("night"):
		var h=fposmod(w.s.clock,24.)
		if h>=19.7 and h<21.2:return "night"
	# Every third region has to wait for its ride.
	if posmod(int(g.run_seed)+g.room,3)==0 and ex.explored>ex.opens*.5 and ex.explored<ex.opens*.95 and first.call("late"):return "late"
	if still>26. and first.call("quiet"):return "quiet"
	var place="land%d"%land(g)
	return place if b.here.count(place)<2 else ""

func speak(g,b,key):
	var list=LINES[key]
	var i=0
	if key=="beast":
		i=clampi(kind,0,list.size()-1)
		b.met.append(i)
		fresh.erase("beast")
	else:
		var left=range(list.size()).filter(func(n):return not key+str(n) in b.used)
		if left.is_empty():
			for n in list.size():b.used.erase(key+str(n))
			left=range(list.size())
		i=left[rng.randi_range(0,left.size()-1)]
		b.used.append(key+str(i))
	b.here.append(key)
	b.said+=1
	wait=rng.randf_range(PAUSE[0],PAUSE[1])
	g.story.say(g,list[i][int(g.language==1)])

# One sign, wall writing or note for a kind of land. roll is any whole number, so
# a map can use its own seed. only: "s", "w", "n", or "" for all of them.
# Returns {"kind","en","vi"}. Painted signs in the world normally use "en".
static func mark(habitat,roll,only=""):
	var list=MARKS[clampi(habitat,0,MARKS.size()-1)]
	if only!="":list=list.filter(func(row):return row.begins_with(only+"|"))
	if list.is_empty():return {"kind":"","en":"","vi":""}
	var row=list[posmod(int(roll),list.size())].split("|")
	return {"kind":row[0],"en":row[1],"vi":row[2]}

# The same as one finished text.
static func text(habitat,roll,language=0,only=""):return mark(habitat,roll,only)["vi" if language else "en"]

static func land(g):return g.op.tactics.HABITAT[clampi(g.op.s.map,0,32)]
