extends RefCounted
const C=preload("res://catalog.gd")
const A=preload("res://adaptation.gd")
const Alpha=preload("res://alpha.gd")
const Strains=preload("res://strains.gd")
const FAMILY=["COMMON","HUNTER","HEAVY","RANGED","HAZARD","COMMANDER","MUTANT","EXPERIMENTAL"]
const FAMILY_VI=["THƯỜNG","THỢ SĂN","HẠNG NẶNG","TẦM XA","LÂY NHIỄM","CHỈ HUY","ĐỘT BIẾN","THÍ NGHIỆM"]
const COUNTER=["Keep a lane open and shoot through the crowd.","Dodge sideways as the hunter closes in.","Use critical hits to bypass armor.","Circle the shooter and avoid the warning zone.","Finish at range and keep moving after the kill.","Isolate from the pack before its next pulse.","Keep a clear flank and avoid the red markers.","Use bursts between attacks and save a dash."]
const COUNTER_VI=["Chừa đường lui và bắn xuyên hàng địch.","Lướt ngang khi thợ săn áp sát.","Dùng đòn chí mạng để xuyên giáp.","Di chuyển vòng quanh và né vùng báo đòn.","Hạ từ xa rồi tránh vị trí xác địch.","Tách khỏi bầy trước khi nó hỗ trợ đồng loại.","Giữ lối thoát bên sườn và né vùng đỏ.","Bắn từng loạt giữa các đòn và để dành một lần lướt."]
# Component indices are shared by geometry, encounter logic and the guide.
const HOSTS=[[23,28],[31,66],[37,47,71],[38,42,72],[43,45,73],[34,46,70,76],[39,74,79],[50,51,52,53,54,55,56,57,58,59,75]]
const PAINT=["f3bd55","b396d7","a0e4ed","f57b38","b6cd4c","65ceea","dc6e51","f0ad65"]
const POWER=["BREACH","PULL","FROST","FIRE","ACID","SHOCK","IMPACT","PACK SUPPORT"]
const POWER_VI=["PHÁ TƯỜNG","KÉO","BĂNG","LỬA","AXIT","ĐIỆN","CHẤN ĐỘNG","HỖ TRỢ BẦY"]

static func core(id):
	for i in HOSTS.size():
		if id in HOSTS[i]:return i
	return -1

static func mount(z,id,restore=false):
	preload("res://art/headgear.gd").infected(z,id,false)
	var k=core(id)
	if k<0:return
	if not restore:z.set_meta("core_hp",maxi(9,roundi(.37*z.vitality)))
	if z.get_meta("core_hp",0)<=0:return
	var n=z.piece(z.torso,"relay-core-"+str(k),func(m):
		var p=Vector3(.182,.555,-.215)
		m.box(p+Vector3(0.,-.107,.069),Vector3(.28,.46,.23),"423b32",Vector3(.18,0.,-.22))
		for j in [-1,1]:
			var a=p+Vector3(.116*j,.085,-.033)
			m.rod(a,a+Vector3(-.045,-.38,.027),.035,"928163",.4,5)
		if k in [0,3,5]:
			m.solid(p,Vector3(.245,.42,.267),PAINT[k],.39,Vector3(.07,0.,-.19),7)
			for y in [-.14,.12]:m.box(p+Vector3(0.,y,-.012),Vector3(.26,.043,.258),"4a4841")
			m.box(p+Vector3(.04,.224,0.),Vector3(.108,.086,.103),"775849")
		else:
			for j in 3:
				var offset=Vector3(.071*cos(j*2.1),.104*sin(j*2.1),-.04)
				m.solid(p+offset,Vector3(.209,.23,.208),PAINT[k],.57,Vector3(0.,j*.3,j*.24),6)
			m.rod(p+Vector3(.092,.07,0.),p+Vector3(.132,.237,-.075),.047,"76523e",.17,5))
	n.name="RelayCore"
	n.remove_meta("salvage")

static func break_core(g,z,amount,dir,critical,heavy):
	if z.get_meta("core_hp",0)<=0 or dir.is_zero_approx():return
	var front=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	if not critical and not heavy and dir.dot(front)<=.18:return
	var hp=maxi(0,z.get_meta("core_hp")-roundi(amount))
	z.set_meta("core_hp",hp)
	if hp>0:return
	var node=z.torso.get_node_or_null("RelayCore")
	if node:
		node.visible=false
		var color=PAINT[core(z.get_meta("type_id"))]
		g.arena.wreckage.scatter(g,node.global_position+Vector3.UP*.46,dir,"drum",color,3)
	z.shield=0.
	if z.plate:z.plate.visible=false
	z.stride*=.79
	g.op.s.breaks+=1
	g.add_float(g.flat(z),"BREAK","ffbe69",21)

static func record(g,z,killed):
	if g.drill.profile:return
	var boss=z.has_meta("boss")
	var id=z.get_meta("boss",-1) if boss else z.get_meta("type_id",-1)
	if id<0:return
	var key=("boss." if boss else "enemy.")+str(id)
	var book=g.account.encounters
	if not book.has(key):book[key]={"seen":0,"down":0,"places":[],"mods":[],"broken":0}
	var row=book[key]
	if killed:
		row.down+=1
		if z.get_meta("core_hp",-1)==0:row.broken+=1
	else:row.seen+=1
	if not g.op.s.map in row.places:row.places.append(g.op.s.map)
	if killed and z.has_meta("elite"):
		for i in Strains.list(z):
			if not i in row.mods:row.mods.append(i)

static func show(h,c,desk,rows):
	var g=h.game
	var vi=g.language==1
	var boss=desk.filter==2
	desk.page=wrapi(desk.page,0,rows.size())
	var key=rows[desk.page]
	var id=int(key.get_slice(".",1))
	var entry=(C.BOSSES if boss else C.ENEMIES)[id]
	var row=g.account.encounters.get(key,{"seen":0,"down":0,"places":[],"mods":[],"broken":0})
	desk.key(h,c+Vector2(-499,-243),195,"<","prevgroup")
	desk.key(h,c+Vector2(304,-243),195,">","newgroup")
	desk.Gallery.portrait(h,"alpha" if boss else "hosts",id,c+Vector2(-492,-145),211,"ee8050" if boss else h.GOLD)
	var text_center=c+Vector2(118,0)
	var family="ALPHA" if boss else (FAMILY_VI if vi else FAMILY)[id/10]
	h.label("%s     /     %s"%[family,entry[0]],text_center+Vector2(0,-147),33,h.GOLD)
	h.label(entry[1],text_center+Vector2(0,-106),22)
	var line="ĐÃ GẶP %d    /    ĐÃ HẠ %d    /    PHÁ LÕI %d" if vi else "SEEN %d    /    KILLS %d    /    CORES %d"
	h.label(line%[row.seen,row.down,row.broken],text_center+Vector2(0,-67),21,h.LIME)
	if boss:
		var decks=Alpha.FINAL[id-36] if id>=36 else [Alpha.DECK[id]]
		for i in decks.size():h.label("   >   ".join(decks[i]).to_upper(),text_center+Vector2(0,-29+i*22),18,h.GOLD)
		var hint="Bắn hai bên sườn. Tăng 25% sát thương khi boss sơ hở." if vi else "Hit both flank organs. Deal 25% extra damage during recovery."
		if id==1:hint="Đánh vòng sang sườn để vượt khiên và tăng 30% sát thương." if vi else "Flank the shield for 30% extra damage."
		h.label(hint,text_center+Vector2(0,49),22)
	else:
		var k=core(id)
		var tip=(COUNTER_VI if vi else COUNTER)[id/10]
		if k>=0:
			var ability=(POWER_VI if vi else POWER)[k]
			h.label(ability+"    /    "+("PHÁ LÕI" if vi else "BREAK CORE"),text_center+Vector2(0,-24),21,h.GOLD)
			tip="Bắn từ sau hoặc chí mạng để ngắt xung và làm chậm." if vi else "Rear hits or criticals break the core, stop pulses and slow movement."
		h.label(tip,text_center+Vector2(0,12),22)
		var mods=row.mods.slice(-4).map(func(i):return Strains.LABELS[i])
		h.label(("TINH ANH    /    " if vi else "ELITE    /    ")+("   +   ".join(mods) if mods else "—"),text_center+Vector2(0,50),19,h.GOLD)
	var items=A.FAMILIES[11 if boss else A.LINEAGE[id]].map(func(i):return g.PARTS[i])
	h.label("CÓ THỂ THU" if vi else "POSSIBLE DROPS",c+Vector2(0,89),18,h.LIME)
	for i in ceili(items.size()/3.):h.label("   /   ".join(items.slice(3*i,3*i+3)),c+Vector2(0,120+i*27),20)
	var places=row.places.slice(-4).map(func(i):return C.MAPS[i][0])
	h.label(("ĐÃ GẶP TẠI" if vi else "LOCATIONS")+"    /    "+("   •   ".join(places) if places else "—"),c+Vector2(0,195),20,h.LIME)
	desk.key(h,c+Vector2(-157,252),148,"<","prevpage")
	h.label("%d / %d"%[desk.page+1,rows.size()],c+Vector2(90,278),22)
	desk.key(h,c+Vector2(195,252),148,">","nextpage")
