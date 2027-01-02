extends Node
## Tables of the mobile game: elements, forms, heroes, guns, infected, regions and stages.
## Numbers are first proposals of the design note (docs/Hordefall Protocol hướng thiết kế bản mobile.md).

const FIRE := 0
const ELEC := 1
const ICE := 2
const ACID := 3
const EL := ["fire", "elec", "ice", "acid"]
const EL_COL := [Color("ff7a1f"), Color("58c6ff"), Color("a9ecff"), Color("a8e62e")]
const EL_DARK := [Color("7a2208"), Color("123c7a"), Color("1f5a78"), Color("2f5a0a")]
const FORM := ["bounce", "spread", "pierce", "explode", "split"]
# element x form, names kept from the PC version
const COMBO := [
	["Đốm Nhảy", "Cháy Rừng", "Vệt Lửa", "Cầu Lửa", "Tàn Hoa"],
	["Sét Nảy", "Bão Điện", "Dây Cao Thế", "Bóng Sét", "Nhánh Sét"],
	["Mảnh Nảy", "Mùa Đông", "Hàng Băng", "Vỡ Vụn", "Gai Sương"],
	["Giọt Nảy", "Dịch Bệnh", "Vệt Rạch", "Bãi Axit", "Mưa Axit"],
]
const COMBO_EN := [
	["Spark Hop", "Wildfire", "Fire Lane", "Fireball", "Ember Bloom"],
	["Arc Hop", "Storm", "High Line", "Ball Lightning", "Fork"],
	["Shard Hop", "Winter", "Ice Row", "Shatter", "Frost Spikes"],
	["Drop Hop", "Plague", "Gash", "Acid Pool", "Acid Rain"],
]
# reactions: key = low element * 4 + high element
const REACT := {
	1: {"id": "overload", "vi": "QUÁ TẢI", "en": "OVERLOAD", "col": Color("ffd23e")},
	2: {"id": "steam", "vi": "HƠI NƯỚC", "en": "STEAM BURST", "col": Color("e8f4ff")},
	3: {"id": "chemical", "vi": "NỔ HÓA CHẤT", "en": "CHEMICAL BLAST", "col": Color("ffb02e")},
	6: {"id": "shatter", "vi": "VỠ VỤN", "en": "SHATTER", "col": Color("bfeaff")},
	7: {"id": "liveacid", "vi": "AXIT DẪN ĐIỆN", "en": "LIVE ACID", "col": Color("c8ff4a")},
	11: {"id": "brittle", "vi": "GIÁP GIÒN", "en": "BRITTLE", "col": Color("9ff0d0")},
}
const MARK_TIME := 4.2
const SWAP_CD := 3.0
const ULT_NEED := 12   # reactions to fill the ultimate

const HEROES := [
	{"id": "striker", "vi": "Xung Kích", "en": "Vanguard", "col": Color("e5533a"), "swap": "dash", "unlock": 0,
		"hp": 120, "spd": 5.4, "ult": "Cỗ Máy Chiến Tranh", "ult_en": "War Machine",
		"swap_vi": "Lao theo hướng đang kéo", "swap_en": "Dashes the way you drag", "h": 1.8},
	{"id": "engineer", "vi": "Kỹ Sư", "en": "Engineer", "col": Color("f2b233"), "swap": "turret", "unlock": 5,
		"hp": 110, "spd": 5.2, "ult": "Pháo Đài Công Thành", "ult_en": "Siege Fortress",
		"swap_vi": "Để lại ụ súng bắn bằng hệ vừa cất", "swap_en": "Leaves a turret firing the stowed element", "h": 1.78},
	{"id": "medic", "vi": "Quân Y", "en": "Medic", "col": Color("3ec6b0"), "swap": "heal", "unlock": 10,
		"hp": 105, "spd": 5.5, "ult": "Cấp Cứu Khẩn", "ult_en": "Emergency Aid",
		"swap_vi": "Hồi máu theo số phản ứng", "swap_en": "Heals for each reaction", "h": 1.68},
	{"id": "juggernaut", "vi": "Thiết Giáp", "en": "Juggernaut", "col": Color("5b86c9"), "swap": "push", "unlock": 20,
		"hp": 180, "spd": 4.6, "ult": "Không Thể Gục", "ult_en": "Unbreakable",
		"swap_vi": "Đẩy bật zombie xung quanh", "swap_en": "Knocks back the infected around", "h": 1.98},
	{"id": "sniper", "vi": "Bắn Tỉa", "en": "Sharpshooter", "col": Color("6fae4f"), "swap": "pierce", "unlock": 30,
		"hp": 95, "spd": 5.4, "ult": "Án Tử", "ult_en": "Death Sentence",
		"swap_vi": "Phát đầu xuyên cả hàng, chí mạng", "swap_en": "First shot pierces the line and crits", "h": 1.72},
	{"id": "ghost", "vi": "Bóng Ma", "en": "Ghost", "col": Color("37d6e8"), "swap": "decoy", "unlock": 40,
		"hp": 95, "spd": 6.0, "ult": "Hóa Bóng Ma", "ult_en": "Phantom",
		"swap_vi": "Để lại mồi nhử", "swap_en": "Leaves a decoy", "h": 1.74},
	{"id": "demolitionist", "vi": "Bộc Phá", "en": "Demolitionist", "col": Color("f0762b"), "swap": "mines", "unlock": 60,
		"hp": 130, "spd": 5.0, "ult": "Bão Bom", "ult_en": "Bomb Storm",
		"swap_vi": "Ném một chùm mìn", "swap_en": "Throws a cluster of mines", "h": 1.7},
	{"id": "necromancer", "vi": "Chiêu Hồn", "en": "Soul Caller", "col": Color("a56be0"), "swap": "raise", "unlock": 70,
		"hp": 100, "spd": 5.3, "ult": "Quân Đoàn Xác Sống", "ult_en": "Legion of the Dead",
		"swap_vi": "Dựng zombie vừa hạ thành tay sai", "swap_en": "Raises the last kills as minions", "h": 1.72},
	{"id": "chemist", "vi": "Nhà Hóa Học", "en": "Chemist", "col": Color("b9e34f"), "swap": "flask", "unlock": 15,
		"hp": 100, "spd": 5.4, "ult": "Phản Ứng Dây Chuyền", "ult_en": "Chain Reaction",
		"swap_vi": "Ném bình mang hệ của súng vừa cất", "swap_en": "Throws a flask of the stowed element", "h": 1.7},
	{"id": "pilot", "vi": "Phi Công", "en": "Pilot", "col": Color("8fb35a"), "swap": "flare", "unlock": 25,
		"hp": 110, "spd": 5.3, "ult": "Yểm Trợ Trên Không", "ult_en": "Air Support",
		"swap_vi": "Pháo hiệu: vùng đó dính hệ rồi bị dội bom", "swap_en": "A flare: the spot is marked, then bombed", "h": 1.8},
	{"id": "courier", "vi": "Người Đưa Tin", "en": "Courier", "col": Color("ffe44d"), "swap": "slide", "unlock": 45,
		"hp": 90, "spd": 6.2, "ult": "Giờ Chết", "ult_en": "Dead Time",
		"swap_vi": "Trượt dài, để lại vệt mang hệ vừa cất", "swap_en": "A long slide that leaves a trail of the stowed element", "h": 1.68},
	{"id": "firefighter", "vi": "Lính Cứu Hỏa", "en": "Firefighter", "col": Color("d9b380"), "swap": "foam", "unlock": 50,
		"hp": 165, "spd": 4.8, "ult": "Vòi Rồng", "ult_en": "Water Cannon",
		"swap_vi": "Phun bọt: dập vũng của địch, làm chậm zombie", "swap_en": "Foam: puts out enemy pools and slows the infected", "h": 1.9},
	# six who do not fight alone, or not with two guns (2027-01-02)
	{"id": "shield", "vi": "Lính Khiên", "en": "Shield Trooper", "col": Color("5a7fd0"), "swap": "bash", "unlock": 18,
		"hp": 170, "spd": 4.7, "ult": "Tường Khiên", "ult_en": "Shield Wall", "guard": 0.5,
		"swap_vi": "Húc khiên: hất lùi và làm choáng phía trước. Khiên giảm nửa sát thương từ phía trước", "swap_en": "Shield bash: throws back and stuns what is in front. The shield halves damage from the front", "h": 1.82},
	{"id": "blade", "vi": "Kiếm Sĩ", "en": "Swordsman", "col": Color("e05a5a"), "swap": "slash", "unlock": 28,
		"hp": 125, "spd": 6.0, "ult": "Bão Kiếm", "ult_en": "Blade Storm", "tough": 0.5, "leech": 0.02,
		"swap_vi": "Lướt chém xuyên qua cả hàng. Giỏi cận chiến: khi cầm lưỡi, chịu đòn giảm 50% và mỗi mạng hồi 2% máu (tướng khác: 40% và 1,2%)", "swap_en": "A dash that cuts through the line. Best up close: with a blade in hand takes 50% less damage and heals 2% per kill (other heroes: 40% and 1.2%)", "h": 1.8},
	{"id": "handler", "vi": "Huấn Luyện Thú", "en": "Handler", "col": Color("4f8fe0"), "swap": "sic", "unlock": 35,
		"hp": 105, "spd": 5.6, "ult": "Bầy Chó Săn", "ult_en": "The Pack",
		"swap_vi": "Chó lao vào con mạnh nhất, cắn giữ nó 2 giây", "swap_en": "The dog goes for the strongest one and holds it for 2 seconds", "h": 1.7},
	{"id": "droner", "vi": "Điều Khiển Drone", "en": "Drone Operator", "col": Color("ff8a3a"), "swap": "drones", "unlock": 55,
		"hp": 95, "spd": 5.5, "ult": "Bầy Drone Cảm Tử", "ult_en": "Kamikaze Swarm",
		"swap_vi": "Hai drone bắn bằng hệ của súng đang cất; đổi súng thì chúng bắn dồn 4 giây", "swap_en": "Two drones fire the stowed gun's element; a swap makes them fire fast for 4 seconds", "h": 1.68},
	{"id": "captain", "vi": "Đội Trưởng", "en": "Captain", "col": Color("7fae5a"), "swap": "volley", "unlock": 65,
		"hp": 125, "spd": 5.1, "ult": "Tiếp Viện", "ult_en": "Reinforcements",
		"swap_vi": "Ba lính đi theo; đổi súng thì cả đội xả một loạt bằng hệ vừa cất", "swap_en": "Three riflemen follow; a swap has the squad fire a volley of the stowed element", "h": 1.8},
	{"id": "mechanic", "vi": "Thợ Máy", "en": "Mechanic", "col": Color("f2c230"), "swap": "slam", "unlock": 75,
		"hp": 135, "spd": 4.9, "ult": "Quá Tải", "ult_en": "Overdrive",
		"swap_vi": "Robot chắn đòn đi cùng; đổi súng thì nó nện đất bằng hệ vừa cất và kéo địch về phía nó", "swap_en": "A robot takes the hits; on a swap it slams the ground with the stowed element and draws them in", "h": 1.78},
]

# kind: bullet, shell (pellets), arc (lobbed, bursts), stream (cone), beam (chain lightning), arrow (returns), rail (a line through everything),
# rocket (straight, bursts), laser (steady ray), pulse (a cone at once), orb (flies, then drags everything in).
# The guns that clear a crowd in one shot pay for it with a long reload: fire them, then swap.
const GUNS := [
	{"id": "smg", "vi": "Tiểu Liên Đôi", "en": "Twin SMGs", "role_vi": "Bắn nhanh, phủ hệ lên nhiều con", "role_en": "Fast, spreads an element wide",
		"unlock": 0, "innate": -1, "kind": "bullet", "dmg": 6.0, "rate": 13.0, "mag": 56, "reload": 1.5, "range": 10.5, "spread": 7.0, "speed": 40.0, "pellets": 1, "dual": true, "len": 0.62, "knock": 0.2},
	{"id": "shotgun", "vi": "Súng Săn", "en": "Shotgun", "role_vi": "Tầm gần, đẩy lùi", "role_en": "Close range, knockback",
		"unlock": 0, "innate": -1, "kind": "shell", "dmg": 8.0, "rate": 1.35, "mag": 6, "reload": 1.9, "range": 7.0, "spread": 26.0, "speed": 36.0, "pellets": 8, "dual": false, "len": 0.95, "knock": 2.4},
	{"id": "rifle", "vi": "Súng Trường", "en": "Rifle", "role_vi": "Đều tay, đa dụng", "role_en": "Steady all-rounder",
		"unlock": 3, "innate": -1, "kind": "bullet", "dmg": 15.0, "rate": 6.5, "mag": 30, "reload": 1.7, "range": 13.0, "spread": 2.5, "speed": 48.0, "pellets": 1, "dual": false, "len": 1.05, "knock": 0.5},
	{"id": "launcher", "vi": "Súng Phóng Lựu", "en": "Grenade Launcher", "role_vi": "Nổ bầy, bắn vòng qua vật cản", "role_en": "Bursts packs, lobs over cover",
		"unlock": 8, "innate": -1, "kind": "arc", "dmg": 55.0, "rate": 1.15, "mag": 6, "reload": 3.8, "range": 12.0, "spread": 0.0, "speed": 17.0, "pellets": 1, "dual": false, "len": 0.9, "knock": 2.0, "radius": 2.6},
	{"id": "bazooka", "vi": "Bazooka", "en": "Bazooka", "role_vi": "Một quả rocket, một vụ nổ lớn; bắn sập tường nhà", "role_en": "One rocket, one big blast; brings walls down",
		"unlock": 35, "innate": -1, "kind": "rocket", "dmg": 150.0, "rate": 0.6, "mag": 2, "reload": 6.0, "range": 16.0, "spread": 0.0, "speed": 21.0, "pellets": 1, "dual": false, "len": 1.25, "knock": 6.0, "radius": 4.4},
	{"id": "flamethrower", "vi": "Súng Phun Lửa", "en": "Flamethrower", "role_vi": "Quét vạt, hệ lửa có sẵn", "role_en": "Sweeps a cone, built-in fire",
		"unlock": 15, "innate": 0, "kind": "stream", "dmg": 4.2, "rate": 18.0, "mag": 110, "reload": 2.2, "range": 6.5, "spread": 24.0, "speed": 16.0, "pellets": 1, "dual": false, "len": 1.0, "knock": 0.0},
	{"id": "sniper", "vi": "Súng Bắn Xa", "en": "Long Rifle", "role_vi": "Xuyên hàng, trị trùm", "role_en": "Pierces lines, kills bosses",
		"unlock": 25, "innate": -1, "kind": "bullet", "dmg": 95.0, "rate": 0.95, "mag": 5, "reload": 2.3, "range": 18.0, "spread": 0.0, "speed": 90.0, "pellets": 1, "dual": false, "len": 1.35, "knock": 1.5, "pierce": 4},
	{"id": "tesla", "vi": "Súng Điện", "en": "Tesla Gun", "role_vi": "Sét nhảy, hệ điện có sẵn", "role_en": "Chain lightning, built-in shock",
		"unlock": 28, "innate": 1, "kind": "beam", "dmg": 13.0, "rate": 4.0, "mag": 40, "reload": 2.0, "range": 9.5, "spread": 0.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 0.95, "knock": 0.0, "chain": 3},
	{"id": "cryo", "vi": "Súng Băng", "en": "Cryo Gun", "role_vi": "Đóng băng bầy, hệ băng có sẵn", "role_en": "Freezes packs, built-in ice",
		"unlock": 35, "innate": 2, "kind": "stream", "dmg": 3.2, "rate": 16.0, "mag": 100, "reload": 2.2, "range": 7.0, "spread": 20.0, "speed": 18.0, "pellets": 1, "dual": false, "len": 1.0, "knock": 0.0},
	{"id": "minigun", "vi": "Súng Máy", "en": "Machine Gun", "role_vi": "Càng bắn càng nhanh", "role_en": "Speeds up as it fires",
		"unlock": 55, "innate": -1, "kind": "bullet", "dmg": 8.0, "rate": 7.0, "mag": 220, "reload": 3.0, "range": 12.0, "spread": 5.0, "speed": 46.0, "pellets": 1, "dual": false, "len": 1.25, "knock": 0.3, "ramp": 3.0},
	{"id": "bow", "vi": "Cung Thu Hồi", "en": "Recall Bow", "role_vi": "Tên bay về trúng lần nữa", "role_en": "Arrows fly back and hit again",
		"unlock": 65, "innate": -1, "kind": "arrow", "dmg": 42.0, "rate": 1.7, "mag": 12, "reload": 1.6, "range": 14.0, "spread": 0.0, "speed": 34.0, "pellets": 1, "dual": false, "len": 1.1, "knock": 0.8, "pierce": 3},
	{"id": "nailgun", "vi": "Súng Bắn Đinh", "en": "Nail Gun", "role_vi": "Ghim địch lại; đổi súng thì mọi đinh nổ", "role_en": "Pins them down; a swap blows every nail",
		"unlock": 12, "innate": -1, "kind": "bullet", "dmg": 11.0, "rate": 5.5, "mag": 24, "reload": 1.6, "range": 11.5, "spread": 3.0, "speed": 44.0, "pellets": 1, "dual": false, "len": 0.95, "knock": 0.1, "pin": true},
	{"id": "acid", "vi": "Súng Phun Axit", "en": "Acid Sprayer", "role_vi": "Dòng axit để lại vũng, hệ axit có sẵn", "role_en": "A stream that leaves pools, built-in acid",
		"unlock": 45, "innate": 3, "kind": "stream", "dmg": 3.5, "rate": 17.0, "mag": 105, "reload": 2.2, "range": 7.2, "spread": 20.0, "speed": 17.0, "pellets": 1, "dual": false, "len": 1.05, "knock": 0.0, "puddle": true},
	{"id": "sawgun", "vi": "Súng Cưa Đĩa", "en": "Saw Launcher", "role_vi": "Lưỡi cưa nảy giữa hai mép đường, càng nảy càng mạnh", "role_en": "Blades bounce between the kerbs and hit harder each time",
		"unlock": 50, "innate": -1, "kind": "bullet", "dmg": 34.0, "rate": 1.5, "mag": 8, "reload": 2.1, "range": 26.0, "spread": 0.0, "speed": 19.0, "pellets": 1, "dual": false, "len": 1.0, "knock": 0.6, "pierce": 6, "saw": true},
	{"id": "railgun", "vi": "Pháo Ray", "en": "Railgun", "role_vi": "Tích điện khi không bắn, một phát xuyên cả làn", "role_en": "Charges while it is not firing; one shot goes through the whole lane",
		"unlock": 75, "innate": -1, "kind": "rail", "dmg": 52.0, "rate": 0.7, "mag": 6, "reload": 3.4, "range": 22.0, "spread": 0.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 1.45, "knock": 1.0, "charge": 4.0},
	{"id": "pistols", "vi": "Súng Lục Đôi", "en": "Twin Pistols", "role_vi": "Hai tay bắn hai mục tiêu cùng lúc", "role_en": "Two hands, two targets at once",
		"unlock": 5, "innate": -1, "kind": "bullet", "dmg": 14.0, "rate": 7.0, "mag": 24, "reload": 1.3, "range": 11.0, "spread": 3.0, "speed": 46.0, "pellets": 1, "dual": true, "len": 0.62, "knock": 0.4, "two": true},
	{"id": "ricochet", "vi": "Súng Đạn Nảy", "en": "Ricochet Gun", "role_vi": "Viên đạn nảy từ con này sang con khác, càng nảy càng đau", "role_en": "The round skips from body to body and hits harder each time",
		"unlock": 18, "innate": -1, "kind": "bullet", "dmg": 24.0, "rate": 3.2, "mag": 14, "reload": 1.9, "range": 13.0, "spread": 1.0, "speed": 38.0, "pellets": 1, "dual": false, "len": 1.05, "knock": 0.5, "rico": 4},
	{"id": "sonic", "vi": "Súng Sóng Âm", "en": "Sonic Cannon", "role_vi": "Sóng ép hình nón, hất lùi cả bầy, xuyên qua tường", "role_en": "A cone of pressure that throws the pack back, through walls",
		"unlock": 22, "innate": -1, "kind": "pulse", "dmg": 36.0, "rate": 1.2, "mag": 6, "reload": 2.6, "range": 7.5, "spread": 55.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 0.95, "knock": 5.0},
	{"id": "mortar", "vi": "Súng Cối", "en": "Mortar", "role_vi": "Một quả bắn vòng rất xa, nổ lớn, nạp lâu", "role_en": "One shell lobbed very far, a big blast, a long reload",
		"unlock": 32, "innate": -1, "kind": "arc", "dmg": 170.0, "rate": 0.5, "mag": 1, "reload": 5.0, "range": 20.0, "spread": 0.0, "speed": 9.5, "pellets": 1, "dual": false, "len": 0.9, "knock": 4.0, "radius": 3.9, "high": 8.0},
	{"id": "cluster", "vi": "Súng Đạn Chùm", "en": "Cluster Launcher", "role_vi": "Quả đạn vỡ thành sáu quả con rải quanh", "role_en": "The shell breaks into six bomblets that scatter",
		"unlock": 42, "innate": -1, "kind": "rocket", "dmg": 70.0, "rate": 0.7, "mag": 2, "reload": 5.5, "range": 14.0, "spread": 0.0, "speed": 19.0, "pellets": 1, "dual": false, "len": 1.25, "knock": 3.0, "radius": 2.6, "cluster": 6},
	{"id": "laser", "vi": "Súng Laser", "en": "Laser", "role_vi": "Tia liên tục, càng giữ trên một con càng đau", "role_en": "A steady ray that bites harder the longer it stays on one body",
		"unlock": 48, "innate": -1, "kind": "laser", "dmg": 5.0, "rate": 15.0, "mag": 120, "reload": 2.6, "range": 12.5, "spread": 0.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 0.95, "knock": 0.0, "heat": 2.0},
	{"id": "rocketpod", "vi": "Dàn Rocket", "en": "Rocket Pod", "role_vi": "Xả một loạt tám quả rocket nhỏ, nạp rất lâu", "role_en": "A salvo of eight small rockets, a very long reload",
		"unlock": 58, "innate": -1, "kind": "rocket", "dmg": 46.0, "rate": 7.0, "mag": 8, "reload": 7.0, "range": 15.0, "spread": 10.0, "speed": 24.0, "pellets": 1, "dual": false, "len": 1.25, "knock": 2.0, "radius": 2.2},
	{"id": "blackhole", "vi": "Súng Hố Đen", "en": "Singularity Gun", "role_vi": "Hút cả bầy về một điểm rồi nổ sập, nạp rất lâu", "role_en": "Drags the pack to one point, then caves in; a very long reload",
		"unlock": 68, "innate": -1, "kind": "orb", "dmg": 120.0, "rate": 0.5, "mag": 1, "reload": 9.0, "range": 12.0, "spread": 0.0, "speed": 10.0, "pellets": 1, "dual": false, "len": 1.0, "knock": 0.0, "radius": 6.0, "hold": 2.6},
	{"id": "hellfire", "vi": "Tên Lửa Hủy Diệt", "en": "Hellfire Missile", "role_vi": "Một quả tên lửa san phẳng cả khu, nạp lâu nhất", "role_en": "One missile that levels the block; the longest reload of all",
		"unlock": 78, "innate": -1, "kind": "rocket", "dmg": 420.0, "rate": 0.4, "mag": 1, "reload": 11.0, "range": 18.0, "spread": 0.0, "speed": 15.0, "pellets": 1, "dual": false, "len": 1.25, "knock": 9.0, "radius": 7.0},
	# arm's length: anybody may carry one
	SWORD, KATANA, KNIVES, AXE, SPEAR,
]

# anim: walk clip, speed of the clip at scale 1 (m/s the feet cover), lib
const ZEDS := {
	"walker": {"vi": "Kẻ Lang Thang", "en": "Walker", "model": "zed_walker", "hp": 30.0, "spd": 1.5, "dmg": 8.0, "walk": "walk", "r": 0.38, "h": 1.75, "xp": 1},
	"walker_f": {"vi": "Kẻ Lang Thang", "en": "Walker", "model": "zed_walker_f", "hp": 26.0, "spd": 1.7, "dmg": 7.0, "walk": "unsteady", "r": 0.36, "h": 1.68, "xp": 1},
	"runner": {"vi": "Kẻ Chạy", "en": "Runner", "model": "zed_runner", "hp": 20.0, "spd": 4.4, "dmg": 6.0, "walk": "run", "r": 0.34, "h": 1.7, "xp": 1},
	"dragger": {"vi": "Kẻ Lê Bước", "en": "Dragger", "model": "zed_dragger", "hp": 85.0, "spd": 1.0, "dmg": 14.0, "walk": "limp", "r": 0.5, "h": 1.82, "xp": 2},
	"bloater": {"vi": "Kẻ Trương", "en": "Bloater", "model": "zed_bloater", "hp": 60.0, "spd": 1.25, "dmg": 10.0, "walk": "stagger", "r": 0.62, "h": 1.7, "xp": 3, "burst": ACID, "el": ACID},
	"spitter": {"vi": "Kẻ Phun Axit", "en": "Spitter", "model": "zed_spitter", "hp": 34.0, "spd": 1.4, "dmg": 9.0, "walk": "stagger", "r": 0.4, "h": 1.72, "xp": 3, "spit": true, "el": ACID},
	"riot": {"vi": "Kẻ Cầm Khiên", "en": "Shieldbearer", "model": "zed_riot", "hp": 110.0, "spd": 1.3, "dmg": 13.0, "walk": "walk", "r": 0.5, "h": 1.86, "xp": 3, "shield": true},
	"screamer": {"vi": "Kẻ Gào", "en": "Screamer", "model": "zed_screamer", "hp": 40.0, "spd": 1.5, "dmg": 6.0, "walk": "unsteady", "r": 0.38, "h": 1.9, "xp": 3, "scream": true},
	"butcher": {"vi": "Đồ Tể", "en": "The Butcher", "model": "alpha_butcher", "hp": 4600.0, "spd": 1.9, "dmg": 16.0, "walk": "heavy", "r": 1.3, "h": 3.7, "xp": 200, "big": true, "alpha": true, "el": FIRE, "cleave": true},
	"burner": {"vi": "Kẻ Mang Lửa", "en": "Burner", "model": "zed_burner", "hp": 46.0, "spd": 1.8, "dmg": 9.0, "walk": "walk", "r": 0.4, "h": 1.8, "xp": 3, "el": FIRE, "ember": true},
	"leaper": {"vi": "Kẻ Vồ", "en": "Leaper", "model": "zed_leaper", "hp": 36.0, "spd": 3.0, "dmg": 11.0, "walk": "run", "r": 0.36, "h": 1.75, "xp": 3, "leap": true},
	"armored": {"vi": "Kẻ Thiết Giáp", "en": "Ironclad", "model": "zed_armored", "hp": 240.0, "spd": 1.0, "dmg": 16.0, "walk": "walk", "r": 0.55, "h": 1.95, "xp": 5, "steady": true},
	"charger": {"vi": "Xác Húc", "en": "Rammer", "model": "zed_charger", "hp": 150.0, "spd": 1.6, "dmg": 15.0, "walk": "walk", "r": 0.6, "h": 2.0, "xp": 5, "ram": true},
	"sparky": {"vi": "Thợ Điện", "en": "Live Wire", "model": "zed_sparky", "hp": 50.0, "spd": 1.5, "dmg": 8.0, "walk": "unsteady", "r": 0.4, "h": 1.78, "xp": 4, "el": ELEC, "zap": true},
	"frostspit": {"vi": "Kẻ Phun Băng", "en": "Frost Spitter", "model": "zed_frostspit", "hp": 40.0, "spd": 1.4, "dmg": 7.0, "walk": "stagger", "r": 0.4, "h": 1.75, "xp": 3, "el": ICE, "spit": true, "spit_el": ICE},
	"iceshell": {"vi": "Dị Thể Băng", "en": "Ice Shell", "model": "zed_iceshell", "hp": 130.0, "spd": 1.3, "dmg": 14.0, "walk": "walk", "r": 0.55, "h": 1.95, "xp": 5, "el": ICE, "shield": true, "melt": FIRE},
	"burrower": {"vi": "Kẻ Đào Hang", "en": "Burrower", "model": "zed_burrower", "hp": 44.0, "spd": 2.0, "dmg": 12.0, "walk": "limp", "r": 0.42, "h": 1.7, "xp": 3, "burrow": true},
	"plague": {"vi": "Kẻ Mang Dịch", "en": "Plague Host", "model": "zed_plague", "hp": 90.0, "spd": 1.2, "dmg": 10.0, "walk": "stagger", "r": 0.6, "h": 1.8, "xp": 4, "el": ACID, "cloud": true},
	"warden": {"vi": "Cai Ngục", "en": "The Warden", "model": "alpha_warden", "hp": 6800.0, "spd": 1.7, "dmg": 17.0, "walk": "heavy", "r": 1.3, "h": 3.8, "xp": 200, "big": true, "alpha": true, "el": ELEC, "sig": "bars"},
	"iceking": {"vi": "Quân Vương Băng", "en": "The Frost King", "model": "alpha_iceking", "hp": 5000.0, "spd": 1.5, "dmg": 18.0, "walk": "heavy", "r": 1.5, "h": 4.1, "xp": 200, "big": true, "alpha": true, "el": ICE, "sig": "spikes"},
	"plaguelord": {"vi": "Chúa Dịch Bệnh", "en": "The Plague Lord", "model": "alpha_plaguelord", "hp": 6200.0, "spd": 1.3, "dmg": 17.0, "walk": "heavy", "r": 1.6, "h": 4.0, "xp": 200, "big": true, "alpha": true, "el": ACID, "sig": "cloud"},
	"brute": {"vi": "Thợ Đập Công Trường", "en": "Site Brute", "model": "zed_brute", "hp": 900.0, "spd": 1.7, "dmg": 18.0, "walk": "heavy", "r": 0.85, "h": 2.5, "xp": 25, "big": true},
	"colossus": {"vi": "Khổng Thú", "en": "The Colossus", "model": "alpha_colossus", "hp": 4800.0, "spd": 1.5, "dmg": 16.5, "walk": "heavy", "r": 1.5, "h": 4.2, "xp": 200, "big": true, "alpha": true, "el": ACID},
	# the weekly boss: takes another element at each third of its health (its move and its weak point change with it)
	"zero": {"vi": "Bệnh Nhân Số 0", "en": "Patient Zero", "model": "alpha_zero", "hp": 2400.0, "spd": 1.6, "dmg": 14.5, "walk": "heavy", "r": 1.4, "h": 4.0, "xp": 200, "big": true, "alpha": true, "el": FIRE, "sig": "blaze", "shift": true},
	# the other weekly boss: it does not move. It breeds, lobs acid and whips the ground at its foot; one of its five
	# acid sacs bursts at every fifth of its health
	"spire": {"vi": "Tháp Tổ", "en": "The Hive Spire", "model": "boss_hive", "hp": 3600.0, "spd": 0.0, "dmg": 14.0, "walk": "heavy", "r": 1.9, "h": 6.5, "xp": 200, "big": true, "alpha": true, "el": ACID, "tower": true, "steady": true, "flash": 0.3, "size": 0.93, "yaw": 0.0},
	# the third weekly boss flies: blades and ground fire only reach it when it comes down. One of its four fuel sacs
	# bursts at every quarter of its health and it drops to the ground
	"gunship": {"vi": "Trực Thăng Nhiễm", "en": "The Infected Gunship", "model": "boss_gunship", "hp": 3000.0, "spd": 0.0, "dmg": 14.0, "walk": "heavy", "r": 2.5, "h": 2.6, "xp": 200, "big": true, "alpha": true, "el": FIRE, "flyer": true, "steady": true, "flash": 0.14, "size": 0.5},
	# the boss of endless: gets back up once, and knows one more move each time it returns
	"deathless": {"vi": "Kẻ Không Chết", "en": "The Deathless", "model": "alpha_deathless", "hp": 1800.0, "spd": 1.8, "dmg": 16.0, "walk": "heavy", "r": 1.4, "h": 4.0, "xp": 200, "big": true, "alpha": true, "cleave": true, "undying": true},
	# region 6
	"leaker": {"vi": "Kẻ Rò Xăng", "en": "Leaker", "model": "zed_leaker", "hp": 55.0, "spd": 1.5, "dmg": 9.0, "walk": "walk", "r": 0.42, "h": 1.8, "xp": 3, "el": FIRE, "fuel": true},
	"welder": {"vi": "Thợ Hàn", "en": "Welder", "model": "zed_welder", "hp": 80.0, "spd": 1.3, "dmg": 12.0, "walk": "walk", "r": 0.45, "h": 1.85, "xp": 4, "el": FIRE, "torch": true},
	"gasking": {"vi": "Vua Xăng", "en": "The Gas King", "model": "alpha_gasking", "hp": 6600.0, "spd": 1.5, "dmg": 17.5, "walk": "heavy", "r": 1.5, "h": 4.1, "xp": 200, "big": true, "alpha": true, "el": FIRE, "sig": "fuel"},
	# region 7
	"glow": {"vi": "Kẻ Nhiễm Xạ", "en": "Irradiated", "model": "zed_glow", "hp": 70.0, "spd": 1.3, "dmg": 9.0, "walk": "stagger", "r": 0.45, "h": 1.85, "xp": 4, "aura": true},
	"conductor": {"vi": "Xác Dẫn Điện", "en": "Conductor", "model": "zed_conductor", "hp": 75.0, "spd": 1.4, "dmg": 9.0, "walk": "unsteady", "r": 0.4, "h": 2.0, "xp": 4, "el": ELEC, "tether": true},
	"storm": {"vi": "Lõi Bão", "en": "The Storm Core", "model": "alpha_storm", "hp": 11000.0, "spd": 1.6, "dmg": 17.5, "walk": "heavy", "r": 1.5, "h": 4.1, "xp": 200, "big": true, "alpha": true, "el": ELEC, "sig": "grid"},
	# region 8
	"hatchling": {"vi": "Ấu Trùng", "en": "Hatchling", "model": "zed_hatchling", "hp": 12.0, "spd": 3.3, "dmg": 5.0, "walk": "run", "r": 0.28, "h": 1.1, "xp": 1, "pack": 6},
	"brood": {"vi": "Kẻ Ấp Trứng", "en": "Brood Carrier", "model": "zed_brood", "hp": 160.0, "spd": 1.0, "dmg": 12.0, "walk": "stagger", "r": 0.65, "h": 1.8, "xp": 5, "brood": true},
	"omega": {"vi": "Mẹ Tổ Omega", "en": "Omega, the Hive Mother", "model": "alpha_omega", "hp": 4600.0, "spd": 1.6, "dmg": 16.5, "walk": "heavy", "r": 1.6, "h": 4.3, "xp": 300, "big": true, "alpha": true, "el": FIRE, "sig": "blaze", "shift": true, "hatch": true},
	# met in several regions
	"mender": {"vi": "Kẻ Chữa Thương", "en": "Mender", "model": "zed_mender", "hp": 60.0, "spd": 1.4, "dmg": 7.0, "walk": "walk", "r": 0.4, "h": 1.8, "xp": 4, "mend": true},
	"marksman": {"vi": "Xạ Thủ Xác", "en": "Dead Marksman", "model": "zed_marksman", "hp": 45.0, "spd": 1.3, "dmg": 14.0, "walk": "walk", "r": 0.4, "h": 1.8, "xp": 4, "shoot": true},
	# the big elite of regions 6 to 8: two of them, one bar of health
	"twin_fire": {"vi": "Song Sinh", "en": "The Twins", "model": "alpha_twin_fire", "hp": 1500.0, "spd": 1.9, "dmg": 16.0, "walk": "heavy", "r": 1.0, "h": 3.0, "xp": 100, "big": true, "el": FIRE, "twin": "twin_ice", "size": 1.25},
	"twin_ice": {"vi": "Song Sinh", "en": "The Twins", "model": "alpha_twin_ice", "hp": 1500.0, "spd": 1.6, "dmg": 16.0, "walk": "heavy", "r": 1.0, "h": 3.0, "xp": 100, "big": true, "el": ICE, "twin": "twin_fire", "size": 1.25},
}

## The big move that goes with each element (fire, shock, ice, acid).
const SIG_OF := ["blaze", "bars", "spikes", "cloud"]

const REGIONS := [
	{"id": "suburb", "name": "Dead Suburb", "vi": "Ngoại Ô Chết", "el": ACID, "alpha": "colossus", "rule_vi": "Không có luật riêng", "rule_en": "No special rule", "sky": Color("f4b27a"), "zeds": ["walker", "walker_f", "runner", "dragger", "bloater", "spitter", "riot", "screamer"],
		"mix": [["runner", 1, 0.22, 0], ["dragger", 2, 0.12, 0], ["bloater", 3, 0.10, 0], ["spitter", 4, 0.045, 2], ["riot", 5, 0.04, 2], ["screamer", 6, 0.02, 1]]},
	{"id": "mall", "name": "Dead Mall", "vi": "Thương Xá Chết", "el": FIRE, "alpha": "butcher", "rule_vi": "Mất điện từng khu, đạn lửa soi sáng", "rule_en": "Blackouts; fire rounds light the way", "sky": Color("e08a5a"), "zeds": ["walker", "walker_f", "runner", "burner", "riot", "leaper", "bloater"],
		"mix": [["runner", 0, 0.15, 0], ["burner", 0, 0.12, 6], ["riot", 1, 0.06, 3], ["leaper", 2, 0.08, 3], ["bloater", 5, 0.05, 0]]},
	{"id": "lockdown", "name": "Lockdown", "vi": "Khu Phong Tỏa", "el": ELEC, "alpha": "warden", "rule_vi": "Cửa song sắt đóng mở theo nhịp", "rule_en": "Gates open and close on a beat", "sky": Color("8fb4d9"), "zeds": ["walker", "walker_f", "runner", "dragger", "armored", "charger", "sparky"],
		"mix": [["runner", 0, 0.12, 0], ["dragger", 1, 0.10, 0], ["armored", 0, 0.06, 3], ["charger", 2, 0.05, 2], ["sparky", 3, 0.05, 2], ["marksman", 6, 0.03, 2]]},
	{"id": "silence", "name": "White Silence", "vi": "Lặng Trắng", "el": ICE, "alpha": "iceking", "rule_vi": "Đứng yên lâu bị cóng", "rule_en": "Stand still too long and you freeze", "sky": Color("cfe6f5"), "zeds": ["walker", "walker_f", "runner", "dragger", "frostspit", "iceshell", "burrower"],
		"mix": [["runner", 0, 0.12, 0], ["frostspit", 0, 0.06, 3], ["iceshell", 1, 0.07, 4], ["burrower", 2, 0.07, 3], ["dragger", 3, 0.08, 0], ["marksman", 4, 0.03, 2]]},
	{"id": "marsh", "name": "Toxic Marsh", "vi": "Đầm Độc", "el": ACID, "alpha": "plaguelord", "rule_vi": "Vũng độc lan dần", "rule_en": "Toxic pools spread", "sky": Color("a9c26a"), "zeds": ["walker", "walker_f", "runner", "bloater", "spitter", "plague", "screamer", "riot"],
		"mix": [["runner", 0, 0.14, 0], ["bloater", 0, 0.10, 0], ["spitter", 0, 0.06, 3], ["plague", 1, 0.07, 3], ["screamer", 3, 0.03, 1], ["riot", 5, 0.04, 2], ["mender", 2, 0.04, 2], ["marksman", 6, 0.03, 2]]},
	{"id": "fill", "name": "Last Fill", "vi": "Trạm Xăng Cuối", "el": FIRE, "alpha": "gasking", "rule_vi": "Xe bồn nổ dây chuyền", "rule_en": "Tankers chain-explode", "sky": Color("f09a4a"), "zeds": ["walker", "walker_f", "runner", "burner", "leaker", "welder", "charger", "marksman"],
		"mix": [["runner", 0, 0.13, 0], ["leaker", 0, 0.10, 5], ["burner", 1, 0.08, 5], ["welder", 2, 0.06, 3], ["marksman", 3, 0.04, 2], ["charger", 5, 0.04, 2]]},
	{"id": "reactor", "name": "Reactor Zero", "vi": "Lò Số Không", "el": ELEC, "alpha": "storm", "rule_vi": "Sàn phóng điện theo nhịp", "rule_en": "Floors discharge on a beat", "sky": Color("7aa0e0"), "zeds": ["walker", "walker_f", "runner", "sparky", "glow", "conductor", "armored", "mender"],
		"mix": [["runner", 0, 0.12, 0], ["glow", 0, 0.06, 3], ["conductor", 1, 0.07, 4], ["sparky", 2, 0.05, 3], ["mender", 3, 0.04, 2], ["armored", 5, 0.05, 3]]},
	{"id": "hive", "name": "Hive Territory", "vi": "Lãnh Địa Tổ", "el": -1, "alpha": "omega", "rule_vi": "Tường thịt khép dần lối đi", "rule_en": "Flesh walls close the paths", "sky": Color("c06a8a"), "zeds": ["walker", "walker_f", "runner", "hatchling", "brood", "plague", "leaper", "mender", "marksman"],
		"mix": [["hatchling", 0, 0.14, 18], ["runner", 0, 0.10, 0], ["brood", 1, 0.05, 2], ["leaper", 2, 0.07, 3], ["plague", 3, 0.05, 3], ["mender", 4, 0.04, 2], ["marksman", 6, 0.03, 2]]},
]

# the ten-stage rhythm of a region
const MISSIONS := [
	{"id": "kill", "vi": "Diệt đủ số", "en": "Clear them out"},
	{"id": "hunt", "vi": "Săn mục tiêu", "en": "Hunt the carriers"},
	{"id": "nests", "vi": "Đốt ổ kén", "en": "Burn the nests"},
	{"id": "survive", "vi": "Trụ vững", "en": "Hold out"},
	{"id": "elite", "vi": "Tinh anh lớn", "en": "Big elite"},
	{"id": "sweep", "vi": "Càn quét", "en": "Sweep"},
	{"id": "hunt", "vi": "Săn mục tiêu", "en": "Hunt the carriers"},
	{"id": "siege", "vi": "Vây hãm", "en": "Siege"},
	{"id": "swarm", "vi": "Bầy tràn", "en": "Swarm"},
	{"id": "alpha", "vi": "Alpha", "en": "Alpha"},
]
## Taken out of the stage table on 2027-01-02 (the owner: no events that keep one waiting in a ring or beside
## a truck, every stage is about shooting): escort, generator, hold, rescue, flee, bomb, cores. Their steps
## are still in battle.gd; to bring one back, name it in MISSIONS.
const LAUNCH_REGIONS := 8
const BUILT_STAGES := 80     # stages that have their ground and cast today


func hero(id: String) -> Dictionary:
	for h in HEROES:
		if h.id == id:
			return h
	return HEROES[0]


## The blades. They sit in GUNS: opened by stage, bought early, levelled and fitted like any gun, for every hero.
const SWORD := {"id": "sword", "vi": "Kiếm Phế Liệu", "en": "Scrap Blade", "role_vi": "Chém vạt rộng trước mặt", "role_en": "Wide cut in front",
	"unlock": 2, "innate": -1, "kind": "melee", "dmg": 38.0, "rate": 2.6, "mag": 999, "reload": 0.1, "range": 2.7, "spread": 150.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 1.44, "knock": 2.0, "wind": 0.09, "swings": ["s1", "s2", "s3"]}
const KATANA := {"id": "katana", "vi": "Katana", "en": "Katana", "role_vi": "Chém hẹp, xa, con gần nhất ăn đòn nặng", "role_en": "Narrow long cut, the nearest takes it hard",
	"unlock": 10, "innate": -1, "kind": "melee", "dmg": 63.0, "rate": 1.9, "mag": 999, "reload": 0.1, "range": 3.3, "spread": 75.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 1.58, "knock": 1.0, "focus": 1.7, "wind": 0.09, "swings": ["draw", "up", "back"]}
const KNIVES := {"id": "knives", "vi": "Song Dao", "en": "Twin Knives", "role_vi": "Đâm rất nhanh, tầm ngắn, chạy nhanh hơn", "role_en": "Very fast stabs, short reach, faster feet",
	"unlock": 16, "innate": -1, "kind": "melee", "dmg": 17.0, "rate": 6.5, "mag": 999, "reload": 0.1, "range": 2.0, "spread": 120.0, "speed": 0.0, "pellets": 1, "dual": true, "len": 0.66, "knock": 0.3, "light": 1.1, "wind": 0.05, "swings": ["down", "down~", "up", "up~"]}
const AXE := {"id": "axe", "vi": "Rìu Cứu Hỏa", "en": "Fire Axe", "role_vi": "Bổ chậm, rất nặng, hất văng và làm choáng", "role_en": "Slow heavy chop, throws them back and stuns",
	"unlock": 38, "innate": -1, "kind": "melee", "dmg": 112.0, "rate": 1.15, "mag": 999, "reload": 0.1, "range": 3.0, "spread": 120.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 1.25, "knock": 4.5, "stun": 0.6, "wind": 0.17, "swings": ["fell", "reap1", "drop"]}
const SPEAR := {"id": "spear", "vi": "Giáo Phế Liệu", "en": "Scrap Spear", "role_vi": "Đâm thẳng, rất xa, xuyên cả hàng", "role_en": "Straight thrust, very long, through the whole line",
	"unlock": 52, "innate": -1, "kind": "melee", "dmg": 64.0, "rate": 2.3, "mag": 999, "reload": 0.1, "range": 4.8, "spread": 42.0, "speed": 0.0, "pellets": 1, "dual": false, "len": 2.1, "knock": 1.2, "thrust": true, "wind": 0.09, "swings": []}
const BLADES := [SWORD, KATANA, KNIVES, AXE, SPEAR]


func gun(id: String) -> Dictionary:
	for g in GUNS:
		if g.id == id:
			return g
	return GUNS[0]


func react_key(a: int, b: int) -> int:
	return mini(a, b) * 4 + maxi(a, b)


## stage number counts from 1 to 80
func stage(n: int) -> Dictionary:
	var r := clampi((n - 1) / 10, 0, REGIONS.size() - 1)
	var i := (n - 1) % 10
	var m: Dictionary = MISSIONS[i]
	if i == 6 and r % 2 == 1:
		m = MISSIONS[2]      # every other region burns nests a second time instead of a second hunt
	if REGIONS[r].id == "fill" and m.id == "survive":
		m = {"id": "pump", "vi": "Giữ xe bồn", "en": "Guard the tanker"}
	return {"n": n, "region": r, "index": i, "mission": m.id, "vi": m.vi, "en": m.en,
		"power": 1.0 + (n - 1) * 0.11, "time": 300.0 if m.id == "alpha" else 180.0,
		"kills": 40 + i * 6 + r * 8}


func level_cost(lv: int) -> int:
	return int(30 + lv * 14 + lv * lv * 0.9)


## A gun's level carries what a hero's level used to add to damage (3.5% a level), so the sums come out as before.
func gun_power(lv: int, tier: int) -> float:
	return (1.0 + (lv - 1) * 0.045) * (1.0 + (lv - 1) * 0.035) * (1.0 + tier * 0.22)


## A hero's level gives health and nothing else; every third level gives a point for the tree.
func hero_hp(lv: int) -> float:
	return 1.0 + (lv - 1) * 0.035


func hero_power(lv: int) -> float:
	return hero_hp(lv)


## What the hero's own moves (swap skill, ultimate, followers) hit for: it follows the level of the guns carried.
func skill_power(gun_lv: float) -> float:
	return 1.0 + (gun_lv - 1.0) * 0.035


const TREE_EVERY := 3
const PAL_HEROES := ["engineer", "necromancer", "droner", "captain", "handler", "mechanic"]
const BRANCHES := [["HỎA LỰC", "FIREPOWER", Color("ff8a3a")], ["SINH TỒN", "SURVIVAL", Color("6fd36f")], ["CHIẾN THUẬT", "TACTICS", Color("5cb8ff")], ["SỞ TRƯỜNG", "SPECIALTY", Color("e0b84a")]]
# br: branch; max: ranks; need: points already in the branch before it opens. The last of each branch is its prize.
const TREE := [
	{"id": "a1", "br": 0, "max": 3, "need": 0, "vi": "Đạn nặng", "en": "Heavy rounds", "d_vi": "Sát thương súng +4% mỗi bậc", "d_en": "Gun damage +4% a rank"},
	{"id": "a2", "br": 0, "max": 3, "need": 0, "vi": "Tay nhanh", "en": "Quick hands", "d_vi": "Bắn nhanh hơn 4% mỗi bậc", "d_en": "Fires 4% faster a rank"},
	{"id": "a3", "br": 0, "max": 3, "need": 0, "vi": "Thợ săn", "en": "Hunter", "d_vi": "Tinh anh và trùm nhận thêm 8% mỗi bậc", "d_en": "Elites and bosses take 8% more a rank"},
	{"id": "a4", "br": 0, "max": 3, "need": 2, "vi": "Kết liễu", "en": "Finisher", "d_vi": "Địch dưới nửa máu nhận thêm 8% mỗi bậc", "d_en": "Enemies below half health take 8% more a rank"},
	{"id": "a5", "br": 0, "max": 3, "need": 2, "vi": "Nạp liền tay", "en": "Fast reload", "d_vi": "Nạp đạn nhanh hơn 6% mỗi bậc", "d_en": "Reloads 6% faster a rank"},
	{"id": "a6", "br": 0, "max": 1, "need": 6, "vi": "Đạn xuyên", "en": "Through and through", "d_vi": "Mọi viên đạn xuyên thêm một con", "d_en": "Every round goes through one more body"},
	{"id": "b1", "br": 1, "max": 3, "need": 0, "vi": "Da dày", "en": "Thick skin", "d_vi": "Máu +6% mỗi bậc", "d_en": "Health +6% a rank"},
	{"id": "b2", "br": 1, "max": 3, "need": 0, "vi": "Chân nhẹ", "en": "Light feet", "d_vi": "Chạy nhanh hơn 3% mỗi bậc", "d_en": "Runs 3% faster a rank"},
	{"id": "b3", "br": 1, "max": 3, "need": 0, "vi": "Sơ cứu", "en": "First aid", "d_vi": "Túi cứu thương hồi thêm 10% mỗi bậc", "d_en": "Medkits heal 10% more a rank"},
	{"id": "b4", "br": 1, "max": 3, "need": 2, "vi": "Giáp lót", "en": "Padding", "d_vi": "Nhận ít hơn 4% sát thương mỗi bậc", "d_en": "Takes 4% less damage a rank"},
	{"id": "b5", "br": 1, "max": 3, "need": 2, "vi": "Phản xạ", "en": "Reflexes", "d_vi": "Sau khi trúng đòn, không thể bị thương thêm 0,15 giây mỗi bậc", "d_en": "After a hit, 0.15 s longer without harm a rank"},
	{"id": "b6", "br": 1, "max": 1, "need": 6, "vi": "Ý chí", "en": "Will", "d_vi": "Mỗi ải một lần: đòn chí tử chỉ để lại 15% máu và 2 giây không thể bị thương", "d_en": "Once a stage: a killing blow leaves 15% health and 2 s without harm"},
	{"id": "c1", "br": 2, "max": 3, "need": 0, "vi": "Cổ tay dẻo", "en": "Loose wrists", "d_vi": "Đổi súng hồi nhanh hơn 0,2 giây mỗi bậc", "d_en": "Swap comes back 0.2 s sooner a rank"},
	{"id": "c2", "br": 2, "max": 3, "need": 0, "vi": "Chất xúc tác", "en": "Catalyst", "d_vi": "Phản ứng mạnh hơn 7% mỗi bậc", "d_en": "Reactions 7% stronger a rank"},
	{"id": "c3", "br": 2, "max": 3, "need": 0, "vi": "Dấu bám lâu", "en": "Lasting marks", "d_vi": "Dấu hệ giữ thêm 0,6 giây mỗi bậc", "d_en": "Marks last 0.6 s longer a rank"},
	{"id": "c4", "br": 2, "max": 2, "need": 2, "vi": "Nạp chiêu", "en": "Quick charge", "d_vi": "Chiêu cuối cần ít hơn 1 phản ứng mỗi bậc", "d_en": "The ultimate needs 1 reaction fewer a rank"},
	{"id": "c5", "br": 2, "max": 2, "need": 2, "vi": "Kéo dài", "en": "Drawn out", "d_vi": "Chiêu cuối dài thêm 1 giây mỗi bậc", "d_en": "The ultimate lasts 1 s longer a rank"},
	{"id": "c6", "br": 2, "max": 1, "need": 6, "vi": "Cửa sổ vàng", "en": "Golden window", "d_vi": "Sau khi đổi súng, phản ứng được cộng sức trong 2,2 giây thay vì 1,4, và mạnh thêm 25%", "d_en": "After a swap reactions are boosted for 2.2 s instead of 1.4, and 25% more"},
	{"id": "d1", "br": 3, "max": 3, "need": 0, "vi": "Chiêu thuần thục", "en": "Practised move", "d_vi": "Chiêu khi đổi súng mạnh hơn 12% mỗi bậc", "d_en": "The swap skill hits 12% harder a rank"},
	{"id": "d2", "br": 3, "max": 3, "need": 0, "vi": "Đồng đội", "en": "Company", "d_vi": "Quân đi theo, ụ súng và tay sai mạnh hơn 12% mỗi bậc", "d_en": "Followers, turrets and minions hit 12% harder a rank",
		"alt_vi": "Bền bỉ", "alt_en": "Steady", "altd_vi": "Sau khi đổi súng, không thể bị thương 0,15 giây mỗi bậc", "altd_en": "After a swap, 0.15 s without harm a rank"},
	{"id": "d3", "br": 3, "max": 2, "need": 2, "vi": "Sóng chiêu cuối", "en": "Shockwave", "d_vi": "Vụ nổ khi tung chiêu cuối mạnh hơn 25% mỗi bậc", "d_en": "The blast of the ultimate is 25% stronger a rank"},
	{"id": "d4", "br": 3, "max": 1, "need": 4, "vi": "Nhịp dồn", "en": "Flow", "d_vi": "Khi chiêu cuối đang chạy, đổi súng chỉ hồi 0,8 giây", "d_en": "While the ultimate runs, a swap comes back in 0.8 s"},
]


func tree_points(lv: int) -> int:
	return lv / TREE_EVERY


# The shelter. Rooms are built and raised with scrap, three levels each; a room can be built once that many stages are cleared.
# v: what one level gives (the %d of its line); cost: scrap for the first level, then 2.5 and 6 times that.
const ROOM_MAX := 3
const ROOMS := [
	{"id": "workshop", "vi": "XƯỞNG SÚNG", "en": "WORKSHOP", "ico": "ico_scrap", "open": 0, "cost": 400, "v": 5, "d_vi": "Nâng cấp súng rẻ hơn %d%%", "d_en": "Gun levels cost %d%% less"},
	{"id": "infirmary", "vi": "TRẠM Y TẾ", "en": "INFIRMARY", "ico": "ico_medkit", "open": 3, "cost": 500, "v": 4, "d_vi": "Mọi tướng thêm %d%% máu", "d_en": "Every hero has %d%% more health"},
	{"id": "board", "vi": "BÀN NHIỆM VỤ", "en": "JOB BOARD", "ico": "ico_gem", "open": 6, "cost": 600, "v": 1, "d_vi": "Mỗi nhiệm vụ ngày thêm %d kim cương", "d_en": "Each daily job pays %d more gems"},
	{"id": "kitchen", "vi": "BẾP ĂN", "en": "KITCHEN", "ico": "ico_medkit", "open": 10, "cost": 700, "v": 10, "d_vi": "Túi cứu thương hồi thêm %d%%", "d_en": "Medkits heal %d%% more"},
	{"id": "tower", "vi": "THÁP CANH", "en": "WATCHTOWER", "ico": "ico_chest", "open": 15, "cost": 800, "v": 6, "d_vi": "Phế liệu mỗi ải thêm %d%%", "d_en": "%d%% more scrap from every stage"},
	{"id": "lab", "vi": "PHÒNG THÍ NGHIỆM", "en": "LAB", "ico": "ico_core", "open": 20, "cost": 1000, "v": 4, "d_vi": "Phản ứng mạnh hơn %d%%", "d_en": "Reactions %d%% stronger"},
	{"id": "depot", "vi": "KHO ĐẠN", "en": "AMMO DEPOT", "ico": "ico_blueprint", "open": 30, "cost": 1200, "v": 4, "d_vi": "Nạp đạn nhanh hơn %d%%", "d_en": "Reloads %d%% faster"},
	{"id": "yard", "vi": "SÂN TẬP", "en": "TRAINING YARD", "ico": "ico_xp", "open": 40, "cost": 1400, "v": 15, "d_vi": "Kinh nghiệm của tướng thêm %d%%", "d_en": "%d%% more hero experience"},
	{"id": "kennel", "vi": "CHUỒNG VÀ XƯỞNG MÁY", "en": "KENNEL AND BAY", "ico": "ico_star", "open": 50, "cost": 1600, "v": 8, "d_vi": "Quân đi theo, ụ súng và tay sai mạnh hơn %d%%", "d_en": "Followers, turrets and minions %d%% stronger"},
	{"id": "radio", "vi": "ĐÀI PHÁT THANH", "en": "RADIO ROOM", "ico": "ico_star", "open": 60, "cost": 2000, "v": 3, "d_vi": "Tinh anh và trùm nhận thêm %d%% sát thương", "d_en": "Elites and bosses take %d%% more damage"},
]


func room(id: String) -> Dictionary:
	for r: Dictionary in ROOMS:
		if r.id == id:
			return r
	return ROOMS[0]


## scrap to raise a room that stands at lv (0 to ROOM_MAX - 1)
func room_cost(r: Dictionary, lv: int) -> int:
	return int(float(r.cost) * [1.0, 2.5, 6.0][clampi(lv, 0, 2)])


# ------------------------------------------------------------------ variant rules: wild path, daily, weekly, nightmare
const RULES := [
	{"id": "horde", "vi": "Bầy đông hơn 40%", "en": "40% more infected"},
	{"id": "tough", "vi": "Zombie trâu hơn 50%", "en": "Infected have 50% more health"},
	{"id": "fast", "vi": "Zombie nhanh hơn 25%", "en": "Infected move 25% faster"},
	{"id": "elites", "vi": "Tinh anh nhiều gấp bốn", "en": "Four times the elites"},
	{"id": "fragile", "vi": "Bạn nhận thêm 40% sát thương", "en": "You take 40% more damage"},
	{"id": "slowswap", "vi": "Đổi súng hồi 5 giây", "en": "The swap takes 5 seconds"},
	{"id": "nomed", "vi": "Không rớt túi máu", "en": "No medkits drop"},
	{"id": "shortmark", "vi": "Dấu hệ chỉ còn 2 giây", "en": "Marks last 2 seconds"},
	{"id": "bloat", "vi": "Xác trương ở khắp nơi", "en": "Bloaters everywhere"},
]

# cards picked inside a stage: twice a stage, one of three, gone when the stage ends
const CARDS := [
	{"id": "rate", "vi": "Tay nhanh", "en": "Quick hands", "d_vi": "Bắn nhanh hơn 18%", "d_en": "Fire 18% faster", "stack": true, "art": "form1"},
	{"id": "dmg", "vi": "Đạn nặng", "en": "Heavy rounds", "d_vi": "Sát thương súng +18%", "d_en": "Gun damage +18%", "stack": true, "art": "form2"},
	{"id": "reload", "vi": "Nạp liền tay", "en": "Fast reload", "d_vi": "Nạp đạn nhanh hơn 35%", "d_en": "Reload 35% faster", "stack": false, "art": "form0"},
	{"id": "swap", "vi": "Cổ tay dẻo", "en": "Loose wrist", "d_vi": "Đổi súng hồi nhanh hơn 0,6 giây", "d_en": "The swap comes back 0.6 s sooner", "stack": false, "art": "bolt"},
	{"id": "react", "vi": "Chất xúc tác", "en": "Catalyst", "d_vi": "Phản ứng mạnh hơn 30%", "d_en": "Reactions hit 30% harder", "stack": true, "art": "el1"},
	{"id": "mark", "vi": "Dấu bám lâu", "en": "Lasting marks", "d_vi": "Dấu hệ giữ thêm 2 giây", "d_en": "Marks last 2 seconds longer", "stack": false, "art": "el0"},
	{"id": "hp", "vi": "Da dày", "en": "Thick skin", "d_vi": "Máu tối đa +25%, hồi ngay 25%", "d_en": "Max health +25%, heal 25% now", "stack": true, "art": "heart"},
	{"id": "speed", "vi": "Chân nhẹ", "en": "Light feet", "d_vi": "Chạy nhanh hơn 10%", "d_en": "Move 10% faster", "stack": false, "art": "form4"},
	{"id": "med", "vi": "Túi cứu thương", "en": "Field kit", "d_vi": "Túi máu rớt nhiều gấp ba", "d_en": "Three times the medkits", "stack": false, "art": "heart"},
	{"id": "scrap", "vi": "Nhặt nhạnh", "en": "Scavenger", "d_vi": "Phế liệu của ải +40%", "d_en": "Stage scrap +40%", "stack": false, "art": "star"},
	{"id": "ult", "vi": "Nạp nhanh", "en": "Quick charge", "d_vi": "Chiêu cuối cần ít hơn 3 phản ứng", "d_en": "The ultimate needs 3 fewer reactions", "stack": false, "art": "star"},
	{"id": "wave", "vi": "Sóng đổi súng", "en": "Swap shockwave", "d_vi": "Mỗi lần đổi súng đánh bật zombie quanh bạn", "d_en": "Every swap blasts the infected around you", "stack": false, "art": "form3"},
	{"id": "leech", "vi": "Hút sinh lực", "en": "Leech", "d_vi": "Mỗi phản ứng hồi 1,5% máu", "d_en": "Every reaction heals 1.5% health", "stack": false, "art": "el3"},
	{"id": "hunter", "vi": "Thợ săn", "en": "Hunter", "d_vi": "Tinh anh và trùm nhận thêm 25% sát thương", "d_en": "Elites and bosses take 25% more damage", "stack": true, "art": "el2"},
]

# what an elite can carry; ten kept from the old thirty-two, five built so far
const TRAITS := [
	{"id": "armored", "vi": "Bọc giáp", "en": "Armoured", "d_vi": "Chỉ hệ điểm yếu mới gây đủ sát thương", "d_en": "Only its weak element hurts it fully"},
	{"id": "regen", "vi": "Tái sinh", "en": "Regrowing", "d_vi": "Hồi máu liên tục", "d_en": "Heals all the time"},
	{"id": "burst", "vi": "Phát nổ", "en": "Bursting", "d_vi": "Chết thì nổ axit", "d_en": "Bursts into acid when it dies"},
	{"id": "caller", "vi": "Gọi bầy", "en": "Caller", "d_vi": "Gọi thêm zombie", "d_en": "Calls more infected"},
	{"id": "berserk", "vi": "Cuồng bạo", "en": "Berserk", "d_vi": "Dưới nửa máu thì lao nhanh", "d_en": "Rushes when under half health"},
	{"id": "warded", "vi": "Khiên", "en": "Warded", "d_vi": "Một lớp khiên chịu đòn trước, hệ điểm yếu phá nhanh gấp đôi", "d_en": "A ward takes the hits first; its weak element breaks it twice as fast"},
	{"id": "blazing", "vi": "Cháy", "en": "Blazing", "d_vi": "Chết để lại lửa", "d_en": "Leaves fire where it dies"},
	{"id": "charged", "vi": "Điện", "en": "Charged", "d_vi": "Phóng vòng điện quanh mình", "d_en": "Lets off rings of lightning"},
	{"id": "venom", "vi": "Độc", "en": "Venomous", "d_vi": "Rải vệt axit sau lưng", "d_en": "Trails acid behind it"},
	{"id": "frozen", "vi": "Băng", "en": "Frostbitten", "d_vi": "Đòn đánh làm bạn chậm lại", "d_en": "Its hits slow you down"},
]

# a carrier's load: the gun in hand grows a piece of the infected until the stage ends
const MUTS := [
	{"id": "heart", "vi": "Tim đập", "en": "Beating heart", "d_vi": "Bắn nhanh hơn 30%", "d_en": "Fires 30% faster", "col": Color("ff4a5a")},
	{"id": "spikes", "vi": "Gai xương", "en": "Bone spikes", "d_vi": "Sát thương +30%", "d_en": "Damage +30%", "col": Color("f2e6c8")},
	{"id": "claw", "vi": "Móng vuốt", "en": "Claws", "d_vi": "Nạp đạn nhanh gấp đôi", "d_en": "Reloads twice as fast", "col": Color("a8e62e")},
	# six more (2027-01-02). battle.gd knows them by their place in this list: do not reorder.
	{"id": "maw", "vi": "Hàm răng", "en": "Maw", "d_vi": "Mỗi lần hạ địch hồi 1% máu", "d_en": "Every kill heals 1%", "col": Color("d8342b")},
	{"id": "sac", "vi": "Túi nổ", "en": "Burst sac", "d_vi": "Địch bị hạ thì phát nổ", "d_en": "What it kills bursts", "col": Color("ffb02e")},
	{"id": "tendril", "vi": "Xúc tu", "en": "Tendrils", "d_vi": "Địch trúng đòn bị chậm lại", "d_en": "What is hit is slowed", "col": Color("9a6be0")},
	{"id": "marrow", "vi": "Tủy sống", "en": "Marrow", "d_vi": "Băng đạn lớn hơn 50%", "d_en": "Magazine 50% larger", "col": Color("ff8fb8")},
	{"id": "bile", "vi": "Mật đắng", "en": "Bile", "d_vi": "Phản ứng mạnh hơn 35%", "d_en": "Reactions 35% stronger", "col": Color("c9e23a")},
	{"id": "nerve", "vi": "Dây thần kinh", "en": "Nerves", "d_vi": "Đổi súng hồi nhanh hơn 1 giây", "d_en": "Swaps come back 1 second sooner", "col": Color("5ce0ff")},
]

# the two ways of an ultimate, chosen at the breakthrough of level 40
const ULT_BRANCH := {
	"striker": [["Hạ địch là đầy đạn", "A kill refills the magazine"], ["Thêm 25% chí mạng", "25% more critical hits"]],
	"engineer": [["Ụ khiên: miễn sát thương 3 giây", "Shield post: no damage for 3 seconds"], ["Ụ tên lửa: dội 6 quả", "Rocket post: six rockets fall"]],
	"medic": [["Giảm 40% sát thương nhận", "Take 40% less damage"], ["Sát thương +30% khi chiêu chạy", "Damage +30% while it runs"]],
	"juggernaut": [["Đẩy xa và hồi 25% máu", "Push far and heal 25%"], ["Sóng phản công mạnh gấp 2,5", "A counter blast 2.5 times as strong"]],
	"sniper": [["Mọi phát đều xuyên cả hàng", "Every shot pierces the line"], ["Chiêu kéo dài thêm 3 giây", "It lasts 3 seconds longer"]],
	"ghost": [["Để lại thêm một mồi nhử", "Leaves one more decoy"], ["Sát thương +45% khi chiêu chạy", "Damage +45% while it runs"]],
	"demolitionist": [["Bom rơi xa và nhiều hơn", "More bombs, over a wider field"], ["Mỗi quả nổ hai lần", "Every bomb goes off twice"]],
	"necromancer": [["Thêm 4 tay sai", "Four more minions"], ["Trói trùm 3 giây", "Binds a boss for 3 seconds"]],
	"chemist": [["Phản ứng mạnh hơn 50% khi chiêu chạy", "Reactions 50% stronger while it runs"], ["Mỗi lần đổi súng ném hai bình", "Every swap throws two flasks"]],
	"pilot": [["Trực thăng bay thêm một lượt", "The helicopter makes a second pass"], ["Bom để lại lửa cháy 4 giây", "The bombs leave fire for 4 seconds"]],
	"courier": [["Chiêu kéo dài thêm 3 giây", "It lasts 3 seconds longer"], ["3 giây đầu không thể bị thương", "No damage for the first 3 seconds"]],
	"shield": [["Đỡ được mọi phía", "Blocks from every side"], ["Kẻ đánh vào khiên bị phản đòn", "What strikes the shield is struck back"]],
	"blade": [["Mỗi nhát trong bão hồi máu", "Every cut of the storm heals"], ["Vòng chém rộng hơn", "A wider storm"]],
	"handler": [["Thêm 3 con chó", "Three more dogs"], ["Chó cắn thì hồi máu cho chủ", "Bites heal the handler"]],
	"droner": [["Thêm 4 drone cảm tử", "Four more kamikaze drones"], ["Thêm 2 drone bắn trong lúc chiêu chạy", "Two more gun drones while it runs"]],
	"captain": [["Tiếp viện ở lại 20 giây", "Reinforcements stay 20 seconds"], ["Cả đội bắn mạnh hơn 50% khi chiêu chạy", "The squad hits 50% harder while it runs"]],
	"mechanic": [["Hết quá tải robot xả một vụ nổ lớn", "When it ends the robot lets off a great blast"], ["Chủ nhận ít hơn 40% sát thương khi chiêu chạy", "The mechanic takes 40% less while it runs"]],
	"firefighter": [["Vòi rồng hồi 25% máu", "The cannon heals 25%"], ["Địch bị đẩy đóng băng 2 giây", "What it pushes freezes for 2 seconds"]],
}

# a gun of the Gold tier is alive: one of two hungers
const LIVING := [
	{"vi": "Háu đói", "en": "Ravenous", "d_vi": "Mỗi lần hạ địch trả lại 2 viên đạn", "d_en": "Every kill gives back 2 rounds"},
	{"vi": "Cộng sinh", "en": "Symbiote", "d_vi": "6 phát đầu sau khi đổi súng mạnh hơn 60%", "d_en": "The first 6 shots after a swap hit 60% harder"},
]


func rule(id: String) -> Dictionary:
	for r in RULES:
		if r.id == id:
			return r
	return RULES[0]


func card(id: String) -> Dictionary:
	for c in CARDS:
		if c.id == id:
			return c
	return CARDS[0]


## Two rules out of a number: the same for everybody on the same day or week.
func rules_of(seed_n: int, count := 2) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = seed_n * 2654435761 + 97
	var ids := []
	while ids.size() < count:
		var id: String = RULES[r.randi() % RULES.size()].id
		if not (id in ids):
			ids.append(id)
	return ids


# one line about each of them for the notebook
const NOTES := {
	"walker": ["Chậm và đông. Gom chúng lại rồi nổ phản ứng.", "Slow and many. Bunch them up, then set off a reaction."],
	"walker_f": ["Lảo đảo nhưng nhanh hơn bạn tưởng.", "Unsteady, and quicker than it looks."],
	"runner": ["Lao thẳng tới. Súng đẩy lùi giữ chúng ở xa.", "Comes straight at you. Knockback keeps it off."],
	"dragger": ["Trâu và đánh đau. Đừng để nó áp sát.", "Tough and hits hard. Do not let it close in."],
	"bloater": ["Chết là nổ axit. Hạ nó giữa bầy của nó.", "Bursts into acid. Kill it among its own."],
	"spitter": ["Nhổ axit từ xa vào chỗ bạn đứng. Cứ đi là tránh được.", "Spits acid at where you stand. Keep moving."],
	"riot": ["Tấm khiên chặn đạn tới khi dính một phản ứng.", "The plate stops rounds until a reaction breaks it."],
	"screamer": ["Tiếng gào làm cả bầy chạy nhanh. Hạ nó trước.", "Its scream speeds the pack up. Kill it first."],
	"burner": ["Chết để lại lửa. Hầu như không sợ hệ lửa.", "Leaves fire where it falls. Hardly fears fire."],
	"leaper": ["Khom người rồi vồ vào vòng đỏ. Bước ra khỏi vòng.", "Crouches, then leaps onto the red ring. Step out of it."],
	"armored": ["Không bị đẩy lùi, máu rất dày. Phản ứng là cách nhanh nhất.", "Cannot be pushed, a lot of health. Reactions are the quick way."],
	"charger": ["Dậm chân rồi húc thẳng một đường. Né sang ngang.", "Stamps, then rams along a line. Step aside."],
	"sparky": ["Tia sét của nó làm kẹt nút đổi súng trong giây lát.", "Its bolt jams the swap button for a moment."],
	"frostspit": ["Vũng băng làm bạn chậm lại.", "Its frost patch slows you down."],
	"iceshell": ["Giáp băng chặn đạn. Lửa làm tan giáp ngay.", "An ice shell stops rounds. Fire melts it at once."],
	"burrower": ["Chui lên ngay cạnh bạn. Vòng nâu báo trước chỗ nó trồi.", "Comes up right beside you. A brown ring shows where."],
	"plague": ["Chết nhả mây độc và vài con nhỏ.", "Dies into a toxic cloud and a few small ones."],
	"brute": ["Tinh anh lớn đầu tiên. Đổi sang hệ điểm yếu để ngắt đòn.", "The first big elite. Swap to its weak element to break its moves."],
	"colossus": ["Alpha của Ngoại Ô Chết. Lao, nện, ném axit và gọi bầy.", "Alpha of the Dead Suburb. Charges, slams, lobs acid and calls the pack."],
	"butcher": ["Alpha của Thương Xá Chết. Đòn chém ba vòng ngay trước mặt.", "Alpha of the Dead Mall. A cleave of three rings in front of it."],
	"warden": ["Alpha của Khu Phong Tỏa. Ba hàng sét lần lượt giáng ngang đường.", "Alpha of the Lockdown. Three rows of lightning fall across the road in turn."],
	"iceking": ["Alpha của Lặng Trắng. Ba đường gai băng tỏa ra từ nó.", "Alpha of the White Silence. Three lines of ice spikes run out from it."],
	"plaguelord": ["Alpha của Đầm Độc. Rải cả một bãi dịch và gọi xác bò ra.", "Alpha of the Toxic Marsh. Lays a field of plague and calls things out of it."],
	"zero": ["Trùm tuần. Cứ mất một phần ba máu là đổi hệ: đòn lớn và điểm yếu đổi theo, nên phải đổi súng.", "The weekly boss. Every third of its health it takes another element: its big move and its weak point change, so swap guns."],
	"deathless": ["Trùm của Vô tận. Ngã một lần rồi đứng dậy với 40% máu. Mỗi lần quay lại biết thêm một đòn của các Alpha.", "The boss of Endless. Falls once, then gets back up at 40% health. Each return it knows one more Alpha move."],
	"leaker": ["Để lại vệt xăng. Bắn lửa vào là cả vệt cháy, đốt luôn bầy đứng trên. Đừng đứng trên vệt.", "Leaves a trail of fuel. Fire lights the whole trail under the pack. Keep off it."],
	"welder": ["Phun nón lửa tầm ngắn, có vòng báo trước. Giữ khoảng cách.", "A short cone of fire with a warning. Keep your distance."],
	"glow": ["Vầng sáng làm bầy xung quanh nhanh hơn. Hạ nó trước.", "Its glow speeds up the pack around it. Kill it first."],
	"conductor": ["Hai con nối nhau bằng dây điện chắn ngang đường. Hạ một con là đứt.", "Two of them link with a live wire across the road. Kill one and it breaks."],
	"spire": ["Trùm tuần thứ hai, không di chuyển. Đẻ ấu trùng, phun axit vào chỗ bạn đứng và quật đất quanh chân: thấy vòng đỏ thì lùi ra. Mỗi 20% máu một túi axit vỡ, nó choáng vài giây và đổi điểm yếu.", "The second weekly boss. It does not move. It breeds hatchlings, lobs acid where you stand and whips the ground at its foot: back off when the red ring shows. A sac bursts at every fifth of its health: it reels for a moment and its weak point changes."],
	"gunship": ["Trùm tuần thứ ba, biết bay. Trên cao thì dao kiếm không với tới. Nó khạc một vệt lửa qua chỗ bạn, thả xác sống và lao xuống chém bằng cánh quạt: né khỏi dải đỏ rồi đánh lúc nó còn bay thấp. Mỗi 25% máu một túi nhiên liệu nổ, nó rơi xuống đất vài giây. Làm choáng, đóng băng, hoặc chém trúng 3 nhát trong một lần nó bay thấp cũng kéo nó xuống.", "The third weekly boss, and it flies. Blades cannot reach it up there. It spits a line of fire across you, drops infected and dives to cut with its rotor: step out of the red lane, then hit it while it is still low. A fuel sac bursts at every quarter of its health and it falls to the ground for a few seconds. A stun, a freeze, or three blade strikes in one low pass bring it down too."],
	"hatchling": ["Nhỏ, nhanh, tràn ra từng bầy. Đạn lan và nổ dọn sạch nhanh nhất.", "Small, fast, in packs. Spread and blasts clear them quickest."],
	"brood": ["Đẻ kén. Kén nở thành Ấu Trùng nếu không phá kịp.", "Lays pods. A pod hatches into Hatchlings unless you break it in time."],
	"mender": ["Hồi máu cho con bị thương nặng nhất gần nó bằng một tia hồng.", "Heals the most wounded one near it with a pink beam."],
	"marksman": ["Đứng xa, ngắm một đường đỏ rồi bắn. Bước ngang khỏi đường ngắm.", "Stands far off, aims a red line, then fires. Step out of the line."],
	"gasking": ["Alpha của Trạm Xăng Cuối. Phun vệt xăng rồi châm lửa, kích nổ xe bồn gần đó.", "Alpha of the Last Fill. Sprays a line of fuel, lights it and sets off the tankers nearby."],
	"storm": ["Alpha của Lò Số Không. Sàn phóng điện theo ô, rồi hút bạn về phía nó.", "Alpha of Reactor Zero. The floor discharges in squares, then it pulls you in."],
	"omega": ["Trùm cuối. Đổi hệ theo từng phần ba máu, dùng đòn của mọi Alpha và đẻ Ấu Trùng.", "The last boss. Another element each third of its health, every Alpha's move, and Hatchlings."],
	"twin_fire": ["Song Sinh chung một thanh máu. Hạ một con mà để con kia sống quá 7 giây thì nó đứng dậy.", "The Twins share one bar. Drop one and leave the other alive for 7 seconds, and it gets back up."],
}


# one more outfit for each hero of the launch, bought with gems
const SKINS := {
	"striker": ["Kẻ Cướp Hoang Mạc", "Wasteland Raider"],
	"engineer": ["Kỹ Thuật Hiểm Họa", "Hazard Tech"],
	"medic": ["Bác Sĩ Chiến Trường", "Field Surgeon"],
	"juggernaut": ["Giáp Công Thành", "Siege Plate"],
	"sniper": ["Thợ Săn Tuyết", "Snow Hunter"],
	"ghost": ["Bóng Đỏ", "Crimson Shade"],
}
const SKIN_PRICE := 150
