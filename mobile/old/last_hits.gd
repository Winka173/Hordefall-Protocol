extends RefCounted

const C=preload("res://old/catalog.gd")
const Post=preload("res://old/post.gd")
const LIMIT=4
const WINDOW=12.
const RED="ff8060"
const MUTED="c7bca7"
const MOVES={
	"slam":"NỆN ĐẤT","wave":"SÓNG CHẤN ĐỘNG","sweep":"QUÉT NGANG","execute":"KẾT LIỄU",
	"drain":"HÚT MÁU","bleed":"RẠCH","jam":"GÂY NHIỄU","freeze":"ĐÓNG BĂNG",
	"charge":"LAO HÚC","rush":"XÔNG TỚI","leap":"VỒ","ambush":"PHỤC KÍCH",
	"blink":"DỊCH CHUYỂN","burrow":"ĐỘN THỔ","bash":"HÚC KHIÊN","breach":"PHÁ TƯỜNG",
	"siege":"CÔNG PHÁ","crush":"NGHIỀN NÁT","bolt":"TIA ĐIỆN","shock":"GIẬT ĐIỆN",
	"chain":"NỔ DÂY CHUYỀN","fuel":"NHIÊN LIỆU","ignite":"CHÂM LỬA","inferno":"BIỂN LỬA",
	"acid":"AXIT","corrode":"ĂN MÒN","spore":"BÀO TỬ","plague":"DỊCH BỆNH",
	"frost":"BĂNG GIÁ","hail":"MƯA ĐÁ","fire":"LỬA","spores":"BÀO TỬ",
	"rupture":"NỨT ĐẤT","pull":"KÉO","impact":"VA ĐẬP","melee":"CẬN CHIẾN",
	"screech":"TIẾNG THÉT","bone":"GAI XƯƠNG","gas":"KHÍ ĐỘC",
	"volley":"ĐẠN MÁU","emp":"EMP",
	"quake":"ĐỊA CHẤN","grab":"TÓM","trail":"VỆT CHÁY","hurl":"NÉM ĐỒ VẬT","drum":"NÉM THÙNG XĂNG",
	"rain":"MƯA ĐÁ TẢNG","spikes":"GAI ĐẤT","spike":"GAI ĐẤT","fan":"ĐẠN QUẠT","beam":"TIA QUÉT",
	"hook":"MÓC CÂU","grip":"GHÌ CHẶT","burst":"PHUN NƯỚC","rake":"CÀO","lure":"MỒI SÁNG","ram":"HÚC GIÁP","jet":"GIÁNG XUỐNG",
	"arc":"DÒNG ĐIỆN","foam":"BỌT ĂN MÒN","shell":"NỔ","soak":"CỘT NƯỚC",
	"pounce":"VỒ","gnaw":"GẶM","gore":"HÚC NANH","maul":"TÁT","snap":"KẸP","web":"TƠ NHỆN","gulp":"NUỐT","gallop":"HÚC GẠC","swoop":"BỔ NHÀO",
	"anchor":"QUĂNG NEO","tide":"SÓNG DỮ","maw":"NGOẠM","geyser":"PHUN TRÀO","flak":"PHÁO CHÙM","barrage":"PHÁO DÃ CHIẾN","pylon":"CỌC ĐIỆN","skyfall":"GIÁNG THẾ",
	"clasp":"ÔM SIẾT","cross":"NHẢY CHÉO","topple":"ĐỔ ẬP","reach":"VƯƠN TAY","birth":"NHẢ ẤU TRÙNG","wail":"TIẾNG KHÓC","roll":"LĂN","timber":"BỔ CỘT",
	"flurry":"BẦY QUẠ","drop":"RƠI XUỐNG","lash":"QUẬT XÍCH","press":"ĐÈ BẸP","triple":"BA HÀM","heave":"SÓNG XÁC","bodies":"MƯA XÁC",
	"plough":"CÀY ĐẤT","cell":"LỒNG SẮT","cleaver":"NÉM DAO PHAY","recall":"GỌI XƯƠNG VỀ","freight":"HÚC KHÔNG DỪNG","verdict":"PHÁN QUYẾT","fuse":"NGÒI CHÁY",
	"hunt":"SÉT SĂN MỒI","miasma":"CHƯỚNG KHÍ","whiteout":"BÃO TRẮNG","sump":"HỐ AXIT","loop":"VÒNG LỬA","clap":"VỖ SẤM","charges":"CHUỖI THUỐC NỔ","clutch":"Ổ TRỨNG",
	"leech":"VÒI HÚT","inhale":"HÍT VÀO","loom":"KHUNG THỊT","scourge":"ROI MÁU","drift":"MÂY BÀO TỬ","limb":"CÁNH TAY RỜI","crossing":"ĐÀN CON TRÀN QUA","feint":"ĐÒN NHỬ",
	"tunnel":"ĐƯỜNG HẦM","shred":"NĂM NHÁT","shades":"BÓNG ĐEN","images":"ẢNH ẢO","hound":"TRUY ĐUỔI","crescendo":"TIẾNG THÉT DÂNG","crossfire":"BẮN CHÉO","march":"HÀNH QUÂN",
	"raze":"SAN PHẲNG","ward":"LÁ CHẮN SỐNG","heads":"BỐN ĐẦU","rise":"XÁC TRỖI DẬY","roots":"RỄ CHẰNG CHỊT","omega":"QUÁ TẢI"
}
var hits=[]
var fatal={}

func reset(saved=[]):
	hits=saved.duplicate(true)
	fatal={}

func record(g,loss,reason,attacker,move):
	var now=g.run_time_total
	while hits and (hits.size()>=LIMIT or now-hits.back().time>WINDOW):hits.pop_back()
	hits.push_front({"time":now,"loss":loss,"reason":reason,"attacker":attacker,"move":move})
	# Capture before theft, automatic weapon changes or other end-of-tick effects.
	if g.player.health<=0:
		fatal={"hits":hits.duplicate(true),"weapon":g.gun,"parts":g.parts.duplicate(),"ranks":g.ranks.duplicate()}
	else:fatal={}

static func source_name(key):
	var id=key.get_slice(".",1)
	match key.get_slice(".",0):
		"enemy":return C.ENEMIES[int(id)][0]
		"boss":return C.BOSSES[int(id)][0]
		"mutant":return id
	return id

static func hp_text(value):
	return str(roundi(value)) if is_equal_approx(float(value),roundf(value)) else String.num(value,1)

static func elapsed_text(seconds):
	# Round ties identically across desktop and Android printf implementations.
	var tenths=roundi(seconds*10.)
	return "−%d.%d s"%[tenths/10,tenths%10]

static func killer_name(recap):
	var killer=recap.hits[0]
	return source_name(killer.attacker) if killer.attacker else killer.reason

static func results(h,c):preload("res://old/post_front.gd").ending(h,c)

static func render(h,p,recap):
	var g=h.game
	var vi=g.language==1
	var rows=recap.hits
	var hp=0.
	for row in rows:hp+=row.loss
	var line="ĐÒN VỪA NHẬN" if vi else "RECENT HITS"
	h.label(line,p+Vector2(0,0),21,h.GOLD,0)
	h.label("−"+hp_text(hp)+" HP",p+Vector2(620,0),21,RED,1)
	h.label("KHI GỤC NGÃ" if vi else "EQUIPPED AT DEATH",p+Vector2(673,0),21,h.GOLD,0)
	h.rect(p+Vector2(646,-6),2,192,"50443a")
	for i in rows.size():
		var hit=rows[i]
		var pos=p+Vector2(0,40+42*i)
		var tint=RED if i==0 else h.PAPER
		h.bevel(pos-Vector2(0,18),620,37,4,"44241f" if i==0 else "27221f")
		if i==0:
			h.skull(pos+Vector2(20,0),RED)
			h.label("FINAL HIT",pos+Vector2(40,0),18,tint,0)
		else:
			h.label(elapsed_text(rows[0].time-hit.time),pos+Vector2(17,0),19,MUTED,0)
		var name=source_name(hit.attacker) if hit.attacker else hit.reason
		h.label(name,pos+Vector2(134,0),19,tint,0)
		if hit.attacker:
			var action=hit.reason
			if hit.move:action=MOVES.get(hit.move,hit.move.to_upper()) if vi else hit.move.to_upper()
			h.label(action,pos+Vector2(352,0),18,MUTED,0)
		h.label("−"+hp_text(hit.loss)+" HP",pos+Vector2(606,0),20,tint,1)
	var slot=p+Vector2(673,40)
	h.weapon_icon(slot+Vector2(50,1),recap.weapon,.71 if recap.weapon else .95)
	h.label(g.GUNS[recap.weapon],slot+Vector2(121,0),21,h.PAPER,0)
	for i in 3:
		slot.y+=42
		h.octagon(slot+Vector2(22,0),20,"493f35")
		if i>=recap.parts.size():
			h.octagon(slot+Vector2(22,0),16,"241f1c")
			h.rect(slot+Vector2(16,-1),12,2,"766655")
			continue
		var part=recap.parts[i]
		h.part(slot+Vector2(22,0),part,28.)
		h.label(g.PARTS[part],slot+Vector2(55,0),19,h.PAPER,0)
		h.label("×"+str(recap.ranks[i]),slot+Vector2(332,0),20,h.LIME,1)
