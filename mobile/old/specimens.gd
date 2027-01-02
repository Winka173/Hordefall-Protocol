extends RefCounted
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const A=preload("res://old/adaptation.gd")
const Alpha=preload("res://old/alpha.gd")
const Strains=preload("res://old/strains.gd")
const FAMILY=["COMMON","HUNTER","HEAVY","RANGED","HAZARD","COMMANDER","MUTANT","EXPERIMENTAL","DROWNED","FUSED","BEAST","HORROR"]
const FAMILY_VI=["THƯỜNG","THỢ SĂN","HẠNG NẶNG","TẦM XA","LÂY NHIỄM","CHỈ HUY","ĐỘT BIẾN","THÍ NGHIỆM","CHẾT ĐUỐI","LAI MÁY","QUÁI THÚ","QUÁI DỊ"]
# How to answer the newest Alphas, 40-43.
const DUEL=["Sidestep the anchor, then leave the ground it drags back over.","Stay beside the jaws, never in front. Geysers walk on in a line.","Close in past the flak gun, then walk across the line of shells.","Leave the line between the two rods. Dash as it drops.","Its three heads bite in turn. Stay out of the middle and behind it, and break the call for the pack.","Leave the front when it rears up, then keep turning as the bodies fall in a line."]
const DUEL_VI=["Bước ngang né neo, rồi tránh khoảng đất nó kéo neo về.","Đứng bên hông, đừng đứng trước miệng. Cột nước phun nối tiếp thành hàng.","Áp sát qua tầm pháo chùm, rồi chạy cắt ngang hàng đạn rơi.","Rời khỏi đường nối hai cọc. Lướt khi nó rơi xuống.","Ba đầu ngoạm lần lượt. Vòng ra sau, đừng đứng giữa, và cắt ngang tiếng gọi bầy.","Rời mặt trước khi nó chồm lên, rồi đổi hướng liên tục vì xác rơi thành hàng."]
static func clan(id):return id/10 if id<80 else 8+int(id>84)+int(id>89)+int(id>99)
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
	if id>=80:return preload("res://old/breeds.gd").mount(z,id)
	if not z.Forms.species(z,id):preload("res://old/art/headgear.gd").infected(z,id,false)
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
	var id=int(rows[desk.page].get_slice(".",1))
	var entry=(C.BOSSES if boss else C.ENEMIES)[id]
	Post.photo(h,c+Vector2(-526,-168),Vector2(400,400),("titan" if id>39 else "alpha") if boss else "hosts",id-40*int(boss and id>39))
	var at=c+Vector2(-98,-168)
	h.fit(entry[0],at+Vector2(0,32),620,42,Post.PEN,0,0)
	Post.words(h,entry[1],at+Vector2(0,78),620,22,Post.FADED,2)
	var tip=""
	if boss:
		tip="Bắn hai bên sườn. Tăng 25% sát thương khi Alpha sơ hở." if vi else "Hit both flank organs. Deal 25% extra damage during recovery."
		if id==1:tip="Đánh vòng sang sườn để vượt khiên và tăng 30% sát thương." if vi else "Flank the shield for 30% extra damage."
		if id>=40:tip=(DUEL_VI if vi else DUEL)[id-40]
	else:
		var Breeds=g.op.threat.Breeds
		tip=(COUNTER_VI if vi else COUNTER)[id/10] if id<80 else Breeds.tip(id,vi)
		if core(id)>=0:tip="Bắn từ sau hoặc chí mạng để phá lõi. Giữ lõi nguyên để dễ lấy bộ phận." if vi else "Rear hits or criticals break the core. Leave it whole for a better organ."
	Post.words(h,tip,at+Vector2(0,150),620,24,h.GOLD,3)
	var organs=A.FAMILIES[A.LINEAGE[id]] if not boss else g.op.tactics.ORGANS[id]
	if not boss and core(id)>=0:organs=[g.op.tactics.CORES[core(id)]]+organs.filter(func(i):return i!=g.op.tactics.CORES[core(id)])
	h.fit(Post.w(h,"MAY DROP","CÓ THỂ RƠI RA"),at+Vector2(0,258),300,20,Post.FADED,0,0)
	var step=minf(126.,624./maxi(1,organs.size()))
	for i in organs.size():
		var q=at+Vector2(i*step,280)
		Post.paper(h,q,step-8,120)
		h.part(q+Vector2(step*.5-4,44),organs[i],minf(76.,step-14))
		h.fit(g.PARTS[organs[i]],q+Vector2(step*.5-4,99),step-16,18,Post.PEN,.5,0)
	Post.pager(h,c+Vector2(266,248),desk.page,rows.size(),260)
