extends RefCounted
# Looks earned by the account. Nothing here changes a number in a fight, and
# every choice falls back to the plain one when its condition is not met.
const Post=preload("res://old/post.gd")
const Gallery=preload("res://old/art/gallery.gd")
const SLOTS=["squad","dash","fall","emblem","banner"]
const TITLES=["SQUAD UNIFORM","DASH TRAIL","LAST HIT","EMBLEM","VICTORY BANNER"]
# name | how it is earned, English and Vietnamese. The first of each is free.
const LOOKS={
	# The three later uniforms use the darker cloth and marks of the class ranks.
	"squad":["FIELD|","RECON|Finish 3 runs|Chơi xong 3 lượt","NIGHT|Win on Standard|Thắng ở mức Chuẩn","VETERAN|Win with 6 classes|Thắng với 6 lớp"],
	"dash":["DUST|","EMBERS|Win once|Thắng một lượt","FROST|Fit 6 kinds of living parts|Gắn 6 loại bộ phận zombie","ARC|Reach Endless 3|Tới Vô tận 3","CORRUPTED|Find 10 gun combinations|Tìm ra 10 kiểu kết hợp súng"],
	"fall":["PLAIN|","SPARKS|Defeat 5 kinds of Alpha|Hạ 5 loại Alpha","ASH|Win on Nightmare|Thắng ở mức Ác mộng","BRASS|Discover 15 weapons|Tìm thấy 15 khẩu súng","SPORES|Discover 40 kinds of infected|Gặp 40 loại địch"],
	"emblem":["NONE|","CARTRIDGE|Finish 3 runs|Chơi xong 3 lượt","BULWARK|Earn IRON WALL|Đạt BỨC TƯỜNG THÉP","RADIO|Recover 3 black boxes|Thu 3 hộp đen","SKULL|Earn ALPHA SLAYER|Đạt DIỆT ALPHA","DICE|Find all 20 gun combinations|Tìm đủ 20 kiểu kết hợp súng","STAG|Find 24 gun parts|Tìm thấy 24 món gắn súng","MIND|Discover 200 codex entries|Khám phá 200 mục","APEX|Defeat an Apex Alpha|Hạ một Alpha Apex"],
	"banner":["STANDARD|","DAWN|Win once|Thắng một lượt","IRON|Defeat 15 kinds of Alpha|Hạ 15 loại Alpha","CRIMSON|Win on Nightmare|Thắng ở mức Ác mộng","VOID|Reach Endless 6|Tới Vô tận 6"]}
const EMBLEMS=[[],["items",0],["items",12],["items",17],["items",34],["items",26],["grafts",8],["grafts",19],["alpha",36]]
const TRAIL=["",["ff8a35","ffd06a"],["bfe9f4","7fc4dc"],["7fd6ff","e8fbff"],["b05ad0","5a2a6c"]]
const FALL=["",["ffd27a","ff9d3c"],["8d8882","4b4744"],["e6b85a","b98335"],["cfe07a","8fa53e"]]
const BANNER=[["efc443","1b1816"],["f0a35a","4a2a2c"],["b9c3c8","2b3238"],["d8513d","2a1113"],["b37be0","1c1228"]]

static func wearing(a):return a.get("looks",{})
static func boxes(a):return count(a,"secret")
static func count(a,group):
	return a.codex.filter(func(key):return key.begins_with(group+".")).size()

static func best(a,key):
	return a.board.values().reduce(func(top,row):return maxi(top,row.get(key,-1)),-1) if a.get("board",{}) else -1

static func earned(g):
	var a=g.account
	var done=a.history.size()
	var r=a.get("records",{})
	var feats=a.get("feats",{})
	return {"squad":[true,done>=3,best(a,"danger")>=3,a.marks.size()>=6],"dash":[true,a.wins>0,count(a,"mutation")>=6,r.get("tier",0)>=3,count(a,"corrupt")>=4 or count(a,"mix")>=10],
		"fall":[true,count(a,"boss")>=5,feats.get("pair",0)>0 or best(a,"danger")>=8,count(a,"weapon")>=15,count(a,"enemy")>=40],
		"emblem":[true,done>=3,g.achievements.has("IRON WALL"),boxes(a)>=3,g.achievements.has("ALPHA SLAYER"),feats.get("rating",0)>=3 or count(a,"mix")>=20,feats.get("pacts",0)>=3 or count(a,"part")>=24,a.codex.size()>=200,a.get("board",{}).values().any(func(row):return row.get("apex",false))],
		"banner":[true,a.wins>0,count(a,"boss")>=15,best(a,"danger")>=8,r.get("tier",0)>=6]}

# The equipped look is stored only when it was open, so play never rechecks it.
static func look(g,slot):
	var id=wearing(g.account).get(slot,0)
	return id if id<LOOKS[slot].size() else 0

static func cycle(g,slot):
	var open=earned(g)[slot]
	if not g.account.has("looks"):g.account["looks"]={}
	var id=look(g,slot)
	for i in open.size():
		id=(id+1)%open.size()
		if open[id]:break
	g.account.looks[slot]=id
	g.save_game()
	g.sound.play("pickup")

static func choose(g,a):
	if not a.begins_with("look_") or g.state!="looks":return false
	var i=int(a.trim_prefix("look_"))
	if i>=0 and i<SLOTS.size():cycle(g,SLOTS[i])
	return true

# Best result of any run toward a look or a class. Only ever rises.
static func finish(g):
	var a=g.account
	var s=g.op.s
	if not a.has("feats"):a["feats"]={}
	var f=a.feats
	var ids=g.op.Rules.ids(s)
	f["pacts"]=maxi(f.get("pacts",0),g.op.build.Pacts.held(g.op.build))
	if s.won:
		if ids.size()>1:f["pair"]=1
		f["rating"]=maxi(f.get("rating",0),g.op.Rules.weight(ids))

static func trail(g):
	var id=look(g,"dash")
	if not id:return
	var tint=TRAIL[id]
	for i in (1 if g.reduced else 2):
		var side=g.dash_dir.orthogonal()*(-.3+.6*float(i))
		g.particle(g.player.position+g.world(side,.25+.3*i),g.world(-g.dash_dir*1.3+side,.7 if id!=2 else -.1),.075+.03*i,tint[i],.42,false)

static func fallen(g,z):
	var id=look(g,"fall")
	if not id:return
	var tint=FALL[id]
	var n=3 if g.reduced else 7
	for i in n:
		var dir=Vector2.from_angle(TAU*i/n+z.rotation.y)
		g.particle(z.position+Vector3.UP*.9,g.world(dir*(1.5+.4*(i%3)),2.1 if id!=2 else .9),.06+.02*(i%2),tint[i%2],.55 if id!=2 else .9,id in [1,3])

static func emblem(h,p,edge):
	var id=look(h.game,"emblem")
	if not id:return
	h.octagon(p,edge*.62,"d9a640")
	h.octagon(p,edge*.57,"171717")
	var row=EMBLEMS[id]
	Gallery.tile(h,row[0],row[1],p-Vector2.ONE*edge*.4,Vector2.ONE*edge*.8)

# Cloth behind the title of a won operation.
static func banner(h,c,sides=[-1,1]):
	var id=look(h.game,"banner")
	if not id:return
	var tint=BANNER[id]
	for side in sides:
		var x=c.x+side*470
		var top=c.y-318
		h.poly([Vector2(x-58,top),Vector2(x+58,top),Vector2(x+58,top+188),Vector2(x,top+160),Vector2(x-58,top+188)],tint[1])
		h.poly([Vector2(x-50,top),Vector2(x-40,top),Vector2(x-40,top+176),Vector2(x-50,top+180)],tint[0])
		h.poly([Vector2(x+40,top),Vector2(x+50,top),Vector2(x+50,top+180),Vector2(x+40,top+176)],tint[0])
		for i in 2+id%3:
			var y=top+46+i*26
			h.poly([Vector2(x-24,y+10),Vector2(x,y-8),Vector2(x+24,y+10),Vector2(x+24,y+18),Vector2(x,y),Vector2(x-24,y+18)],tint[0])

static func render(h,c,desk):
	var g=h.game
	var vi=g.language==1
	var open=earned(g)
	for i in SLOTS.size():
		var slot=SLOTS[i]
		var p=c+Vector2(-526+534*(i%2),-236+160*(i/2))
		var id=look(g,slot)
		var rows=LOOKS[slot]
		Post.slab(h,p,518,146,"look_%d"%i)
		sample(h,p+Vector2(76,72),slot,id)
		h.fit(TITLES[i],p+Vector2(150,32),230,19,Post.FADED,0,0)
		Post.pips(h,p+Vector2(496-rows.size()*18,32),open[slot].count(true),rows.size())
		h.fit(h.caps(rows[id].get_slice("|",0)),p+Vector2(150,68),320,28,Post.PEN,0,0)
		Post.chevron(h,p+Vector2(494,72),Post.FADED)
		# How to earn the next one.
		var next=open[slot].find(false)
		if next>=0:
			Post.icon(h,p+Vector2(160,110),"lock",.8)
			h.fit(rows[next].get_slice("|",2 if vi else 1),p+Vector2(180,110),318,19,Post.FADED,0,0)

	# The paint on the gun, earned the same way.
	var P=g.Prestige
	var at=c+Vector2(8,84)
	var finish=P.pick(g.account,"finish",P.finishes(g.account))
	Post.slab(h,at,518,146,"kitfinish")
	h.rect(at+Vector2(20,16),112,112,"141311")
	h.weapon_art(at+Vector2(76,60),1,.86)
	h.rect(at+Vector2(30,104),92,12,P.FINISH_TINT[finish] if finish else "7f8a4d")
	h.fit("WEAPON FINISH",at+Vector2(150,32),230,19,Post.FADED,0,0)
	Post.pips(h,at+Vector2(496-4*18,32),P.finishes(g.account).size(),4)
	h.fit(h.caps(P.FINISH[finish]),at+Vector2(150,68),320,28,Post.PEN,0,0)
	Post.chevron(h,at+Vector2(494,72),Post.FADED)
	var next=range(1,4).filter(func(i):return i not in P.finishes(g.account))
	if next:
		Post.icon(h,at+Vector2(160,110),"lock",.8)
		h.fit([["Win once","Thắng một lượt"],["Win with 4 classes","Thắng với 4 lớp"],["Find 5 black boxes","Tìm 5 hộp đen"]][next[0]-1][int(vi)],at+Vector2(180,110),318,19,Post.FADED,0,0)

static func sample(h,p,slot,id):
	h.rect(p-Vector2(56,56),112,112,"141311")
	match slot:
		"squad":
			var tint=Color("7f8a4d").darkened([0.,.1,.36,.6][id])
			h.poly([p+Vector2(-30,30),p+Vector2(-24,-16),p+Vector2(-10,-26),p+Vector2(10,-26),p+Vector2(24,-16),p+Vector2(30,30)],tint.to_html(false))
			h.poly([p+Vector2(-10,-26),p+Vector2(0,-14),p+Vector2(10,-26)],tint.darkened(.45).to_html(false))
			h.rect(p+Vector2(-20,16),40,5,tint.darkened(.45).to_html(false))
			for i in id:h.poly([p+Vector2(-10,2+i*7),p+Vector2(0,-5+i*7),p+Vector2(10,2+i*7),p+Vector2(10,5+i*7),p+Vector2(0,-2+i*7),p+Vector2(-10,5+i*7)],"e7b84c")
		"dash":
			var pair=TRAIL[id] if id else ["a3937a","6d6250"]
			for i in 4:h.poly([p+Vector2(-34+17*i,18-5*i),p+Vector2(-20+17*i,-2-6*i),p+Vector2(-14+17*i,12-5*i)],pair[i%2])
		"fall":
			var pair=FALL[id] if id else ["8c1d18","5b1512"]
			for i in 7:
				var d=Vector2.from_angle(TAU*i/7.)
				h.line(p+d*10,p+d*(26+6*(i%2)),pair[i%2],6)
		"emblem":
			if id:emblem(h,p,86)
			else:h.label("—",p,30,"8c8173")
		"banner":
			var tint=BANNER[id]
			h.poly([p+Vector2(-26,-34),p+Vector2(26,-34),p+Vector2(26,32),p+Vector2(0,20),p+Vector2(-26,32)],tint[1])
			for i in 2:h.poly([p+Vector2(-16,-8+i*15),p+Vector2(0,-20+i*15),p+Vector2(16,-8+i*15),p+Vector2(16,-2+i*15),p+Vector2(0,-14+i*15),p+Vector2(-16,-2+i*15)],tint[0])
