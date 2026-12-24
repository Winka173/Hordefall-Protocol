extends RefCounted
const Fixtures=preload("res://fixtures.gd")
const Rules=preload("res://protocols.gd")
const Catalog=preload("res://catalog.gd")
const Focus=preload("res://focus.gd")
const Skills=preload("res://skills.gd")
const Evac=preload("res://evac.gd")

# Indexed like Catalog.MAPS. Biome, preferred weapon pool, arrival passive,
# then three possible opening hordes. A region never restricts class choice.
const REGIONS=[
	["SUBURBS","NGOẠI Ô",7,4,[0,1,5]],
	["CITY CENTER","TRUNG TÂM",8,2,[5,9,10]],
	["HOSPITAL","BỆNH VIỆN",4,3,[4,7,14]],
	["MALL","THƯƠNG XÁ",7,1,[0,6,10]],
	["CAMPUS","HỌC XÁ",8,6,[1,5,6]],
	["PRISON","NHÀ TÙ",7,4,[2,3,15]],
	["FOUNDRY","XƯỞNG ĐÚC",5,5,[2,3,12]],
	["GAS STATION","TRẠM XĂNG",2,0,[4,11,11]],
	["DOCKS","BẾN TÀU",5,1,[2,5,9]],
	["RAIL YARD","GA TÀU",8,2,[1,3,5]],
	["HIGHWAY","CAO TỐC",6,0,[1,5,10]],
	["FLOODGATES","ĐẬP TRÀN",1,5,[4,9,12]],
	["PINE FOREST","RỪNG THÔNG",0,4,[0,0,0]],
	["FARMLAND","NÔNG TRẠI",8,6,[0,1,16]],
	["MARSH","ĐẦM LẦY",4,3,[4,14,16]],
	["QUARRY","MỎ ĐÁ",9,0,[2,15,16]],
	["FROZEN VALLEY","THUNG LŨNG BĂNG",3,7,[13,13,5]],
	["BURN SCAR","RỪNG CHÁY",2,6,[11,11,1]],
	["RADAR BASE","TRẠM RADAR",1,7,[6,12,17]],
	["GARRISON","DOANH TRẠI",6,4,[3,8,17]],
	["BLACK SITE","CĂN CỨ MẬT",1,7,[7,12,14]],
	["BIO LAB","PHÒNG SINH HỌC",4,3,[4,7,14]],
	["REACTOR","LÒ PHẢN ỨNG",1,5,[4,12,12]],
	["FACTORY","NHÀ MÁY",5,5,[3,8,12]],
	["AMMO DUMP","KHO ĐẠN",9,0,[3,11,17]],
	["BUNKER","HẦM TRÚ ẨN",7,4,[2,3,15]],
	["QUARANTINE","KHU CÁCH LY",4,7,[4,7,14]],
	["MISSILE BASE","BỆ TÊN LỬA",9,1,[8,11,17]],
	["HIVE","Ổ DỊCH",4,3,[7,14,16]],
	["AIRFIELD","SÂN BAY",6,4,[18,18,18]]]
const WAVES_VI=["Bầy thường","Bầy chạy nhanh","Phá công trình","Bọc giáp","Phun độc","Đánh sườn","Gọi viện binh","Đột biến","Tinh anh","Hỗn hợp","Đại bầy","Bốc cháy","Phóng điện","Đóng băng","Ký sinh","Giáp xương","Đào hang","Chỉ huy","Đầu đàn","Vô tận"]
const SITES_VI=["Kho súng","Kho giáp","Tủ cứu thương","Kho tiếp tế","Xưởng sửa","Xưởng nâng cấp","Phòng sinh học","Kho nghiên cứu","Tháp radio","Tiền đồn","Trại trú ẩn","Ổ xác sống","Ổ Alpha","Kén Apex","Rương nhiễm độc","Kho thử nghiệm","Đoàn xe bỏ lại","Trực thăng rơi","Trạm cấp cứu","Trạm điện","Hầm bí mật","Điểm trao đổi","Tháp canh","Điểm rút"]
const ITEMS_VI=["Đạn bọc","Băng đạn nhanh","Ống ngắm","Gel y tế","Giáp Kevlar","Tụ điện","Khung nhẹ","Chip hồi phục"]
const POOLS_VI=["","Điện","Lửa","Băng","Sinh học","Cơ khí","Quân sự","Phòng thủ","Chính xác","Chất nổ"]
const EARLY=[7,2,10,0,3,4,5,13,14,15,16,17]
const LATE=[6,8,9,11,18,19,20,21,22,23,24,25,26,27,28]

static func stream(seed_id,room,id,salt):
	var channel=RandomNumberGenerator.new()
	channel.seed=seed_id*9973+room*137+id*37+salt
	return channel

static func encounter(seed_id,room,id,regional):
	# Original saves rolled encounters before incrementing the room number.
	var rng=stream(seed_id,room-1,id,5274)
	var wave=(id*7+rng.randi_range(0,6))%18
	var boss=(id*5+rng.randi_range(0,4))%39
	if regional:wave=REGIONS[id][4][rng.randi_range(0,2)]
	if id==29:return [18,39]
	return [wave,boss]

static func reward(id,regional):
	return REGIONS[id][3] if regional else id%8

static func sites(seed_id,room,id):
	var rng=stream(seed_id,room,id,7311)
	var deck=range(Fixtures.PLANS.size())
	var rows=[]
	for i in (8 if id==29 else 4):
		var site=deck.pop_at(rng.randi_range(0,deck.size()-1))
		var props=Fixtures.PLANS[site][2]
		rows.append([site,props[rng.randi_range(0,props.size()-1)]])
	return rows

static func preview(g,id):
	var s=g.op.s
	var room=g.room+1
	var pair=encounter(g.run_seed,room,id,s.regional)
	var poi=sites(g.run_seed,room,id) if s.version>=3 else []
	var support=false
	var hazard=0 # Explosive drums are also present on both service roads.
	for row in poi:
		if Fixtures.PLANS[row[0]][3]==7:support=true
		var kind=row[1]
		if kind in [7,8,9,10]:hazard=1
		elif kind in [18,19,20,22,23,54]:hazard=2
		elif kind==21:hazard=3
	var known="boss."+str(pair[1]) in g.account.codex
	return {"wave":pair[0],"boss":pair[1] if known else -1,"reward":reward(id,s.regional),
		"site":poi[0][0] if poi else -1,"hazard":hazard,"support":-1 if s.condition==Rules.ISOLATED else int(support),
		"alternate":room<3 and 11 in Evac.options(g.run_seed,room,id)}

static func reroll(g):
	var o=g.op
	var s=o.s
	if g.state!="paths" or s.stage!="paths" or s.rerolls<=0 or s.route.size()!=2:return
	var pool=[]
	for id in (EARLY if g.room==0 else LATE):
		if id in s.route or id in s.zones or o.FORMS[id]==o.FORMS[s.route[0]]:continue
		pool.append(id)
	if not pool:return
	var rng=o.stream(g,7641+s.rerolls)
	s.route[1]=pool[rng.randi_range(0,pool.size()-1)]
	s.rerolls-=1
	if not g.preview:g.checkpoint()

static func render(h,c,desk):
	var g=h.game
	var s=g.op.s
	var vi=g.language==1
	var title=("CHẶNG %d / 4      •      NGUY HIỂM %d      •      %d PHẾ LIỆU" if vi else "SECTOR %d / 4      •      DANGER %d      •      %d SCRAP")
	h.label(title%[g.room+2,s.danger,g.scrap],c-Vector2(0,236),21,h.PAPER)
	var alternate=false
	for i in s.route.size():
		var id=s.route[i]
		var report=preview(g,id)
		var biome=REGIONS[id][int(vi)]
		var p=c+Vector2(-521,(-206+183*i) if s.route.size()>1 else -118)
		var rect=Rect2(p,Vector2(1042,172))
		var active=g.focus==h.actions.size() or rect.has_point(h.mouse)
		var trim=h.GOLD if active else "a3957d"
		h.panel(p,1042,172,8,active)
		desk.Gallery.portrait(h,"sector",id,p+Vector2(21,20),132,trim)
		h.label(Catalog.MAPS[id][0].to_upper(),p+Vector2(178,33),32,trim,0)
		h.label(biome,p+Vector2(991,33),20,h.PAPER,1)
		h.label(">",p+Vector2(1013,83),38,trim)
		var wave=WAVES_VI[report.wave] if vi else Catalog.HORDES[report.wave][0]
		if s.condition==Rules.CHAOS:wave+=(" + đổi" if vi else " + shifts")
		var danger=(["Thùng nổ","Điện giật","Tràn độc","Đóng băng"] if vi else ["Explosives","Live wires","Toxic spills","Freezing"])[report.hazard]
		if Rules.active(s,Rules.DARK):danger+=(" + tối" if vi else " + dark")
		var boss=Catalog.BOSSES[report.boss][0] if report.boss>=0 else ("Chưa rõ" if vi else "Unknown")
		if report.alternate:
			boss+=" *"
			alternate=true
		h.label(wave+"   /   "+danger,p+Vector2(178,72),20,"f2ad81",0)
		h.label("ALPHA   /   "+boss,p+Vector2(990,72),20,"f2ad81",1)
		var site=Fixtures.SITES[report.site] if report.site>=0 else "—"
		if vi and report.site>=0:site=SITES_VI[report.site]
		var support=(["Không yểm trợ","Có thể gọi viện binh","Có trạm yểm trợ"] if vi else ["No support","Support possible","Support site"])[report.support+1]
		h.label(site+"   /   "+support,p+Vector2(178,103),20,"abdaef",0)
		var item=ITEMS_VI[report.reward] if vi else Skills.LOOT[report.reward]
		h.label("+ "+item,p+Vector2(178,136),22,h.LIME,0)
		var pool=REGIONS[id][2]
		if s.regional and pool and s.condition!=Rules.SINGLE:
			var preferred=POOLS_VI[pool] if vi else Focus.TITLES[pool]
			h.label(("Ưu tiên súng  /  " if vi else "Favored guns  /  ")+preferred,p+Vector2(990,136),20,h.LIME,1)
		h.actions.append([rect,"travel_"+str(i)])
	desk.key(h,c+Vector2(-514,168),322,"SKILLS    /    %d SP"%g.op.build.s.points,"skills")
	desk.key(h,c+Vector2(-161,168),322,"WORKSHOP","forge")
	if s.rerolls and s.route.size()>1:
		desk.key(h,c+Vector2(192,168),322,("ĐỔI TUYẾN 2" if vi else "REROLL ROUTE 2")+"   ×"+str(s.rerolls),"swaproute")
	var hint="Chọn một khu để đi tiếp." if vi else "Select a sector to deploy."
	if alternate:hint="* Mở khu cách ly sẽ đổi trùm." if vi else "* Unsealing quarantine changes the boss."
	h.label(hint,c+Vector2(141,277),19,h.PAPER)
