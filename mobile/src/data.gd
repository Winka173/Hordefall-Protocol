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
]

# kind: bullet, shell (pellets), arc (lobbed, bursts), stream (cone), beam (chain lightning), arrow (returns)
const GUNS := [
	{"id": "smg", "vi": "Tiểu Liên Đôi", "en": "Twin SMGs", "role_vi": "Bắn nhanh, phủ hệ lên nhiều con", "role_en": "Fast, spreads an element wide",
		"unlock": 0, "innate": -1, "kind": "bullet", "dmg": 6.0, "rate": 13.0, "mag": 56, "reload": 1.5, "range": 10.5, "spread": 7.0, "speed": 40.0, "pellets": 1, "dual": true, "len": 0.62, "knock": 0.2},
	{"id": "shotgun", "vi": "Súng Săn", "en": "Shotgun", "role_vi": "Tầm gần, đẩy lùi", "role_en": "Close range, knockback",
		"unlock": 0, "innate": -1, "kind": "shell", "dmg": 8.0, "rate": 1.35, "mag": 6, "reload": 1.9, "range": 7.0, "spread": 26.0, "speed": 36.0, "pellets": 8, "dual": false, "len": 0.95, "knock": 2.4},
	{"id": "rifle", "vi": "Súng Trường", "en": "Rifle", "role_vi": "Đều tay, đa dụng", "role_en": "Steady all-rounder",
		"unlock": 3, "innate": -1, "kind": "bullet", "dmg": 15.0, "rate": 6.5, "mag": 30, "reload": 1.7, "range": 13.0, "spread": 2.5, "speed": 48.0, "pellets": 1, "dual": false, "len": 1.05, "knock": 0.5},
	{"id": "launcher", "vi": "Súng Phóng Lựu", "en": "Grenade Launcher", "role_vi": "Nổ bầy, bắn vòng qua vật cản", "role_en": "Bursts packs, lobs over cover",
		"unlock": 8, "innate": -1, "kind": "arc", "dmg": 55.0, "rate": 1.15, "mag": 6, "reload": 2.4, "range": 12.0, "spread": 0.0, "speed": 17.0, "pellets": 1, "dual": false, "len": 0.9, "knock": 2.0, "radius": 2.6},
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
]

# anim: walk clip, speed of the clip at scale 1 (m/s the feet cover), lib
const ZEDS := {
	"walker": {"vi": "Kẻ Lang Thang", "en": "Walker", "model": "zed_walker", "hp": 30.0, "spd": 1.5, "dmg": 8.0, "walk": "walk", "r": 0.38, "h": 1.75, "xp": 1},
	"walker_f": {"vi": "Kẻ Lang Thang", "en": "Walker", "model": "zed_walker_f", "hp": 26.0, "spd": 1.7, "dmg": 7.0, "walk": "unsteady", "r": 0.36, "h": 1.68, "xp": 1},
	"runner": {"vi": "Kẻ Chạy", "en": "Runner", "model": "zed_runner", "hp": 20.0, "spd": 4.4, "dmg": 6.0, "walk": "run", "r": 0.34, "h": 1.7, "xp": 1},
	"dragger": {"vi": "Kẻ Lê Bước", "en": "Dragger", "model": "zed_dragger", "hp": 85.0, "spd": 1.0, "dmg": 14.0, "walk": "limp", "r": 0.5, "h": 1.82, "xp": 2},
	"bloater": {"vi": "Kẻ Trương", "en": "Bloater", "model": "zed_bloater", "hp": 60.0, "spd": 1.25, "dmg": 10.0, "walk": "stagger", "r": 0.62, "h": 1.7, "xp": 3, "burst": ACID, "el": ACID},
	"brute": {"vi": "Đồ Tể Công Trường", "en": "Site Brute", "model": "zed_brute", "hp": 900.0, "spd": 1.7, "dmg": 18.0, "walk": "heavy", "r": 0.85, "h": 2.5, "xp": 25, "big": true},
	"colossus": {"vi": "Khổng Thú", "en": "The Colossus", "model": "alpha_colossus", "hp": 5200.0, "spd": 1.5, "dmg": 20.0, "walk": "heavy", "r": 1.5, "h": 4.2, "xp": 200, "big": true, "alpha": true, "el": ACID},
}

const REGIONS := [
	{"id": "suburb", "name": "Dead Suburb", "vi": "Ngoại Ô Chết", "el": ACID, "alpha": "colossus", "rule_vi": "Không có luật riêng", "rule_en": "No special rule", "sky": Color("f4b27a"), "zeds": ["walker", "walker_f", "runner", "dragger", "bloater"]},
	{"id": "mall", "name": "Dead Mall", "vi": "Thương Xá Chết", "el": FIRE, "alpha": "butcher", "rule_vi": "Mất điện từng khu, đạn lửa soi sáng", "rule_en": "Blackouts; fire rounds light the way", "sky": Color("e08a5a"), "zeds": []},
	{"id": "lockdown", "name": "Lockdown", "vi": "Khu Phong Tỏa", "el": ELEC, "alpha": "warden", "rule_vi": "Cửa song sắt đóng mở theo nhịp", "rule_en": "Gates open and close on a beat", "sky": Color("8fb4d9"), "zeds": []},
	{"id": "silence", "name": "White Silence", "vi": "Lặng Trắng", "el": ICE, "alpha": "iceking", "rule_vi": "Đứng yên lâu bị cóng", "rule_en": "Stand still too long and you freeze", "sky": Color("cfe6f5"), "zeds": []},
	{"id": "marsh", "name": "Toxic Marsh", "vi": "Đầm Độc", "el": ACID, "alpha": "plague", "rule_vi": "Vũng độc lan dần", "rule_en": "Toxic pools spread", "sky": Color("a9c26a"), "zeds": []},
	{"id": "fill", "name": "Last Fill", "vi": "Trạm Xăng Cuối", "el": FIRE, "alpha": "gasking", "rule_vi": "Xe bồn nổ dây chuyền", "rule_en": "Tankers chain-explode", "sky": Color("f09a4a"), "zeds": []},
	{"id": "reactor", "name": "Reactor Zero", "vi": "Lò Số Không", "el": ELEC, "alpha": "storm", "rule_vi": "Sàn phóng điện theo nhịp", "rule_en": "Floors discharge on a beat", "sky": Color("7aa0e0"), "zeds": []},
	{"id": "hive", "name": "Hive Territory", "vi": "Lãnh Địa Tổ", "el": -1, "alpha": "omega", "rule_vi": "Tường thịt khép dần lối đi", "rule_en": "Flesh walls close the paths", "sky": Color("c06a8a"), "zeds": []},
]

# the ten-stage rhythm of a region
const MISSIONS := [
	{"id": "kill", "vi": "Diệt đủ số", "en": "Clear them out"},
	{"id": "escort", "vi": "Hộ tống xe", "en": "Escort the truck"},
	{"id": "generator", "vi": "Khởi động máy phát", "en": "Start the generators"},
	{"id": "hold", "vi": "Giữ vị trí", "en": "Hold the point"},
	{"id": "elite", "vi": "Tinh anh lớn", "en": "Big elite"},
	{"id": "rescue", "vi": "Giải cứu", "en": "Rescue"},
	{"id": "flee", "vi": "Chạy trốn", "en": "Run"},
	{"id": "bomb", "vi": "Đặt bom rồi rút", "en": "Plant and leave"},
	{"id": "swarm", "vi": "Bầy tràn", "en": "Swarm"},
	{"id": "alpha", "vi": "Alpha", "en": "Alpha"},
]
const LAUNCH_REGIONS := 5


func hero(id: String) -> Dictionary:
	for h in HEROES:
		if h.id == id:
			return h
	return HEROES[0]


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
	return {"n": n, "region": r, "index": i, "mission": m.id, "vi": m.vi, "en": m.en,
		"power": 1.0 + (n - 1) * 0.11, "time": 300.0 if m.id == "alpha" else 180.0,
		"kills": 40 + i * 6 + r * 8}


func level_cost(lv: int) -> int:
	return int(30 + lv * 14 + lv * lv * 0.9)


func gun_power(lv: int, tier: int) -> float:
	return (1.0 + (lv - 1) * 0.045) * (1.0 + tier * 0.22)


func hero_power(lv: int) -> float:
	return 1.0 + (lv - 1) * 0.035
