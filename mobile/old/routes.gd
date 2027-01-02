extends RefCounted
const Post=preload("res://old/post.gd")
const Fixtures=preload("res://old/fixtures.gd")
const Rules=preload("res://old/protocols.gd")
const Catalog=preload("res://old/catalog.gd")
const Focus=preload("res://old/focus.gd")
const Skills=preload("res://old/skills.gd")
const Evac=preload("res://old/evac.gd")
const Wild=preload("res://old/sector_wild.gd")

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
	["AIRFIELD","SÂN BAY",6,4,[18,18,18]],
	["RED DESERT","SA MẠC ĐỎ",8,1,[16,11,1]],
	["SALT COAST","BỜ BIỂN MUỐI",5,7,[15,5,6]],
	["HILL TOWN","PHỐ ĐỒI NHO",7,3,[6,10,17]]]
const WAVES_VI=["Bầy thường","Bầy chạy nhanh","Phá công trình","Bọc giáp","Phun độc","Đánh sườn","Gọi viện binh","Đột biến","Tinh anh","Hỗn hợp","Đại bầy","Bốc cháy","Phóng điện","Đóng băng","Ký sinh","Giáp xương","Đào hang","Chỉ huy","Đầu đàn","Vô tận","Triều xác đuối","Đoàn lai máy"]
const SITES_VI=["Kho súng","Kho giáp","Tủ thuốc","Kho tiếp tế","Xưởng sửa","Xưởng cải tiến","Phòng sinh học","Kho dữ liệu","Tháp vô tuyến","Tiền đồn","Nơi trú ẩn","Ổ xác sống","Ổ Alpha","Kén Apex","Hòm nhiễm độc","Hòm thử nghiệm","Đoàn xe bỏ lại","Xác trực thăng","Bệnh viện dã chiến","Trạm điện","Hầm bí mật","Điểm trao đổi","Đài quan sát","Điểm rút quân"]
const ITEMS_VI=["Đạn bọc thép","Băng nhanh","Ống ngắm","Gel y tế","Giáp Kevlar","Tụ điện","Khung nhẹ","Chip hồi phục"]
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
	if regional is int and regional>=2:
		var roll=rng.randi_range(0,999)
		var family=preload("res://old/breeds.gd").horde(preload("res://old/tactics.gd").HABITAT[id],room,stream(seed_id,room,id,6113).randf())
		if family>0:wave=family
		boss=Wild.alpha(id,wave,roll) if id>=Wild.FIRST else -1
		if boss<0:boss=preload("res://old/tactics.gd").partner(wave,room,roll)
	return [wave,boss]

static func reward(id,regional):
	return REGIONS[id][3] if regional else id%8

static func sites(seed_id,room,id):
	var rng=stream(seed_id,room,id,7311)
	var deck=range(Fixtures.PLANS.size())
	var rows=[]
	for i in (8 if id==29 else 4):
		var site=Wild.site(id,deck,i,rng.randi_range(0,deck.size()-1))
		deck.erase(site)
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
		"site":poi[0][0] if poi else -1,"hazard":hazard,"support":-1 if Rules.active(s,Rules.ISOLATED) else int(support),
		"alternate":room<3 and 11 in Evac.options(g.run_seed,room,id),"sky":preload("res://old/weather.gd").forecast(g,id)}

# Where the helicopter may fly next. Runs with a bag only see the regions that
# are laid out as open ground, the second time from the whole list.
static func open(g):
	var s=g.op.s
	var pool=Wild.pool(s,EARLY if g.room==0 else LATE)
	if g.bag.on:
		if g.room>0:pool=pool+EARLY
		pool=pool.filter(func(id):return id in preload("res://old/area.gd").PLANS)
	return pool.filter(func(id):return id not in s.zones)

static func reroll(g):
	var o=g.op
	var s=o.s
	if g.state!="paths" or s.stage!="paths" or s.rerolls<=0 or s.route.size()!=2:return
	var pool=[]
	for id in open(g):
		if id in s.route or o.FORMS[id]==o.FORMS[s.route[0]]:continue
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
	var one=s.route.size()<2
	for i in s.route.size():
		var id=s.route[i]
		var report=preview(g,id)
		var p=c+Vector2(-259 if one else -526+i*534,-236)
		var rect=Rect2(p,Vector2(518,470))
		Post.paper(h,p,518,470)
		if Post.focused(h):Post.bracket(h,p,518,470)
		Post.photo(h,p+Vector2(14,14),Vector2(490,232),"scene",id)
		h.fit(Catalog.MAPS[id][0].to_upper(),p+Vector2(259,278),480,38,Post.PEN,.5,0)
		var danger=(["Thùng nổ","Điện giật","Tràn độc","Đóng băng"] if vi else ["Explosives","Live wires","Toxic spills","Freezing"])[report.hazard]
		if id>=Wild.FIRST:danger=Wild.PERIL[int(vi)][id-Wild.FIRST].capitalize() if not vi else Wild.PERIL[1][id-Wild.FIRST]
		danger=danger.left(1).to_upper()+danger.substr(1)
		var gain=ITEMS_VI[report.reward] if vi else Skills.LOOT[report.reward]
		desk.Gallery.tile(h,"items",report.reward,p+Vector2(26,312),Vector2(54,54))
		h.fit(h.caps(gain),p+Vector2(92,339),180,23,Post.GREEN,0,0)
		Post.icon(h,p+Vector2(302,339),"danger",1.4)
		h.fit(h.caps(danger),p+Vector2(330,339),170,23,Post.PEN,0,0)
		Post.plate(h,p+Vector2(14,388),490,68,true)
		h.fit(Post.w(h,"GO","ĐI"),p+Vector2(259,421),440,36,h.INK,.5,0)
		h.actions.append([rect,"travel_"+str(i)])
	var n=g.op.build.s.points
	Post.key(h,c+Vector2(-328,248),270,h.caps("SKILLS")+("   •   %d"%n if n else ""),"skills",false,58)
	Post.key(h,c+Vector2(-46,248),230,"WORKSHOP","forge",false,58)
	if s.rerolls and s.route.size()>1:Post.key(h,c+Vector2(196,248),330,Post.w(h,"CHANGE ROUTE 2","ĐỔI ĐƯỜNG 2")+"   ×"+str(s.rerolls),"swaproute",false,58)
