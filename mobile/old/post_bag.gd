extends RefCounted
# The helicopter screen between two regions, and the bag from the pause page.
# Tap an item: the places it fits light up. Tap a lit place, or the item again.
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const ORDER=["grip","form","under","core","nade"]
# Pictures of ordinary parts on the item pages. Those left out are drawn here.
const ART={5:29,6:10,7:11,13:9,14:0,16:20,22:1,23:12,24:2,28:16}
const HOLD_TINT=["b9a27a","7f8a4d","d8d4c4","6c7466","c9584a","b46bf0"]
var sel=[]
var over=""
var body=0
var seed_gun=-1
var want=0
var note=""

func reset():
	sel=[]
	over=""
	note=""

static func live(g):
	var b=g.get("bag")
	return b!=null and b.on

func vi(g):return int(g.language==1)

# ---------------------------------------------------------------- presses
func choose(g,a):
	if not g.state in ["paths","bag"] or not live(g):return false
	var b=g.bag
	if a.begins_with("travel_") and g.state=="paths":
		go(g,int(a.trim_prefix("travel_")))
		return true
	if not a.begins_with("b_"):return false
	var bits=a.split("_")
	var i=int(bits[2]) if bits.size()>2 else -1
	note=""
	match bits[1]:
		"fit":
			var key=bits[2]
			if sel and sel[0]=="hold" and b.accepts(key,b.s.hold[sel[1]][0]):b.place(g,key,sel[1])
			elif sel and sel[0]=="tray" and fits_tray(b,key,sel[1]):mount(g,key,sel[1])
			elif sel==["fit",key]:b.strip(g,key)
			elif b.fitted(key):
				sel=["fit",key]
				return true
			sel=[]
		"hold":
			if i>=b.s.hold.size():
				if sel and sel[0]=="fit":b.strip(g,sel[1])
				elif sel and sel[0]=="tray":b.stow(g,sel[1])
				sel=[]
			elif sel==["hold",i]:
				b.place(g,b.ITEMS[b.s.hold[i][0]][0],i)
				sel=[]
			elif sel and sel[0]=="tray" and b.s.tray[sel[1]].kind=="item":
				b.toss(g,i)
				b.stow(g,sel[1])
				sel=[]
			elif sel and sel[0]=="fit" and b.accepts(sel[1],b.s.hold[i][0]):
				b.place(g,sel[1],i)
				sel=[]
			else:sel=["hold",i]
		"tray":
			if sel==["tray",i]:use(g,i)
			else:sel=["tray",i]
		"use":use(g,i)
		"out":
			b.toss(g,i)
			sel=[]
		"lock":b.lock(i)
		"scrap":
			b.scrap(g,i)
			sel=[]
		"all":
			b.scrap_all(g)
			sel=[]
		"gun":
			g.gun=b.s.guns[i].id if i>=0 and i<b.s.guns.size() else 0
			b.drawn(g)
			g.player.equip(g.gun,g.parts)
			g.sound.play("click")
			if i>=0:sel=[]
		"buy":
			if bits[2]=="pack":
				if b.price(g,"pack")>=0 and g.scrap>=b.price(g,"pack"):show(g,"pack")
			else:b.buy(g,bits[2])
			sel=[]
		"pack":
			b.buy(g,"pack",i)
			over=""
		"merge":
			body=maxi(0,b.s.guns.find_custom(func(r):return r.shell<0))
			seed_gun=-1
			show(g,"merge")
		"body":
			body=i
			seed_gun=-1
		"seed":seed_gun=i
		"fuse":
			if seed_gun>=0 and b.merge(g,body,b.guns_all()[seed_gun]):over=""
		"card":b.pick(g,i)
		"close":over=""
		"sure":depart(g)
	if bits[1] in ["close","pack","fuse","card"]:g.focus=0
	return true

func show(g,name):
	over=name
	sel=[]
	g.focus=0

func use(g,i):
	var b=g.bag
	var row=b.s.tray[i]
	if row.kind=="item" and b.s.hold.size()>=b.hold_cap():note=["The bag is full. Tap an item in it to swap.","Ba lô đầy. Chạm món trong ba lô để đổi chỗ."][vi(g)]
	else:
		b.take_back(g,i)
		sel=[]

func fits_tray(b,key,i):return b.s.tray[i].kind=="item" and b.accepts(key,b.s.tray[i].id)

# From the tray straight onto the gun. A full bag sends the old part to the tray.
func mount(g,key,i):
	var b=g.bag
	var full=b.s.hold.size()>=b.hold_cap()
	if full:b.toss(g,b.s.hold.size()-1)
	b.stow(g,i)
	var had=b.fitted(key)!=null
	b.place(g,key,b.s.hold.size()-1)
	if full:
		if had:b.toss(g,b.s.hold.size()-1)
		b.stow(g,b.s.tray.size()-(2 if had else 1))

func go(g,i):
	want=i
	if g.bag.cards(g):return
	if g.bag.s.tray:show(g,"leave")
	else:depart(g)

func depart(g):
	var b=g.bag
	for i in range(b.s.tray.size()-1,-1,-1):
		if b.s.tray[i].lock:b.stow(g,i)
	if b.leave_check():
		note=["Kept items need room in the bag.","Món đang giữ cần có chỗ trong ba lô."][vi(g)]
		over=""
		return
	b.scrap_all(g)
	reset()
	g.op.departure.start(g,want)

# ---------------------------------------------------------------- pictures
static func element(h,p,i,k,tint):
	match i:
		0:
			h.poly([p+Vector2(0,k),p+Vector2(-k*.72,k*.3),p+Vector2(-k*.5,-k*.3),p+Vector2(-k*.2,0),p+Vector2(k*.1,-k*1.05),p+Vector2(k*.5,-k*.2),p+Vector2(k*.75,k*.3)],tint)
			h.poly([p+Vector2(0,k*.85),p+Vector2(-k*.32,k*.4),p+Vector2(k*.04,-k*.15),p+Vector2(k*.34,k*.4)],"ffe07a")
		1:
			h.poly([p+Vector2(k*.3,-k),p+Vector2(-k*.62,k*.18),p+Vector2(-k*.02,k*.18)],tint)
			h.poly([p+Vector2(-k*.3,k),p+Vector2(k*.62,-k*.18),p+Vector2(k*.02,-k*.18)],tint)
		2:
			for j in 3:
				var a=Vector2.from_angle(j*PI/3.+PI*.5)
				h.line(p-a*k,p+a*k,tint,k*.2)
				for s in [-1,1]:
					for t in [-1,1]:h.line(p+a*k*.55*s,p+a*k*.85*s+a.orthogonal()*k*.3*t,tint,k*.15)
		3:
			h.disk(p+Vector2(0,k*.3),k*.66,Color(tint))
			h.poly([p+Vector2(0,-k),p+Vector2(k*.58,k*.06),p+Vector2(-k*.58,k*.06)],tint)
			h.disk(p+Vector2(-k*.2,k*.36),k*.18,Color("efffb0"))

static func form(h,p,i,k,tint="fff4df"):
	var w=k*.24
	match i:
		0:
			h.line(p+Vector2(-k,-k*.6),p+Vector2(-k*.25,k*.6),tint,w)
			h.line(p+Vector2(-k*.25,k*.6),p+Vector2(k*.45,-k*.5),tint,w)
			h.poly([p+Vector2(k*.8,-k),p+Vector2(k*.75,-k*.1),p+Vector2(k*.05,-k*.55)],tint)
		1:
			h.disk(p,k*.34,Color(tint))
			for j in 3:
				var a=Vector2.from_angle(j*TAU/3.-PI*.5)
				h.line(p,p+a*k*.8,tint,w*.6)
				h.disk(p+a*k*.8,k*.24,Color(tint))
		2:
			h.line(p+Vector2(-k,0),p+Vector2(k*.5,0),tint,w)
			h.poly([p+Vector2(k*1.05,0),p+Vector2(k*.4,-k*.42),p+Vector2(k*.4,k*.42)],tint)
			for x in [-.45,.05]:h.line(p+Vector2(k*x,-k*.7),p+Vector2(k*x,k*.7),tint,w*.7)
		3:
			for j in 8:
				var a=Vector2.from_angle(j*TAU/8.)
				h.line(p+a*k*.35,p+a*k*(1. if j%2==0 else .75),tint,w)
			h.disk(p,k*.3,Color(tint))
		4:
			h.line(p+Vector2(-k,0),p+Vector2(-k*.1,0),tint,w)
			for s in [-1,0,1]:
				h.line(p+Vector2(-k*.1,0),p+Vector2(k*.7,s*k*.62),tint,w*.8)
				h.disk(p+Vector2(k*.8,s*k*.68),k*.18,Color(tint))

static func grenade(h,p,k,n=1):
	for j in n:
		var q=p+Vector2((j-(n-1)*.5)*k*1.1,k*.2)
		h.disk(q,k*.68,Color("6f7d45"))
		h.disk(q-Vector2(k*.2,k*.2),k*.2,Color("9aa86a"))
		h.rect(q+Vector2(-k*.22,-k*1.02),k*.44,k*.4,"c9c7b4")
		h.arc_band(q+Vector2(k*.38,-k*.82),k*.2,0,TAU,14,Color("c9c7b4"),k*.08)

static func pack(h,p,i,k):
	var tint=Color(HOLD_TINT[i])
	var dark=tint.darkened(.35).to_html(false)
	for s in [-1,1]:h.bevel(p+Vector2(s*k*.86-k*.16,-k*.1),k*.32,k*.72,k*.1,dark)
	h.arc_band(p-Vector2(0,k*.74),k*.26,PI,TAU,9,Color(dark),k*.12)
	h.bevel(p-Vector2(k*.7,k*.8),k*1.4,k*1.6,k*.3,tint.to_html(false))
	h.bevel(p-Vector2(k*.7,k*.8),k*1.4,k*.62,k*.24,dark)
	h.rect(p+Vector2(-k*.1,-k*.3),k*.2,k*.26,"e8c98a")
	if i in [2,4]:
		h.rect(p+Vector2(-k*.1,k*.05),k*.2,k*.6,"d8402c")
		h.rect(p+Vector2(-k*.3,k*.25),k*.6,k*.2,"d8402c")
	else:h.bevel(p+Vector2(-k*.42,k*.12),k*.84,k*.46,k*.1,dark)

# One item, gun or piece of gear, k is half the edge.
static func pic(h,p,row,k):
	match row.kind:
		"gun":h.weapon_art(p,row.id,k/66.)
		"gear":
			if row.id==2:pack(h,p,row.rank,k*.72)
			else:Post.Gallery.tile(h,"items",[4,13][row.id],p-Vector2.ONE*k,Vector2.ONE*k*2.)
		"item":
			var id=row.id
			var graft=h.game.bag.ITEMS[id][4]
			if graft>=0:h.part(p,graft,k*2.)
			elif ART.has(id):Post.Gallery.tile(h,"items",ART[id],p-Vector2.ONE*k,Vector2.ONE*k*2.)
			else:drawn(h,p,id,k*.72)

static func drawn(h,p,id,k):
	match id:
		4:
			h.bevel(p+Vector2(-k*.7,-k*.6),k*1.4,k*1.5,k*.18,"b8321f")
			h.line(p+Vector2(-k*.45,-k*.3),p+Vector2(k*.45,k*.6),"7d1e12",k*.16)
			h.line(p+Vector2(k*.45,-k*.3),p+Vector2(-k*.45,k*.6),"7d1e12",k*.16)
			h.bevel(p+Vector2(-k*.55,-k*.95),k*.7,k*.24,k*.08,"7d1e12")
			h.rect(p+Vector2(k*.3,-k*.95),k*.26,k*.4,"d9c48a")
		15:
			h.rect(p+Vector2(-k,-k*.24),k*.9,k*.48,"8d8673")
			h.poly([p+Vector2(-k*.12,-k*.3),p+Vector2(k,-k*.85),p+Vector2(k,k*.85),p+Vector2(-k*.12,k*.3)],"6d675a")
			h.bevel(p+Vector2(k*.8,-k*.85),k*.24,k*1.7,k*.06,"c9bda3")
		25:
			h.bevel(p+Vector2(-k,-k*.34),k*2.,k*.68,k*.14,"4a4942")
			for j in 4:h.rect(p+Vector2(-k*.72+j*k*.42,-k*.34),k*.1,k*.68,"77746a")
			h.rect(p+Vector2(k*.86,-k*.14),k*.16,k*.28,"171516")
		26:
			for j in 12:
				var a=Vector2.from_angle(j*TAU/12.)
				h.poly([p+a*k,p+a.rotated(.3)*k*.76,p+a.rotated(-.22)*k*.74],"c9d3d6")
			h.disk(p,k*.8,Color("9aa5a8"))
			h.disk(p,k*.26,Color("4a4942"))
		27:h.weapon_art(p,2,k/48.)
		36:
			h.line(p+Vector2(-k*.3,k*.3),p+Vector2(-k*.92,k*.95),"f2b53a",k*.3)
			h.disk(p+Vector2(k*.18,-k*.2),k*.78,Color("3f6fb0"))
			h.disk(p+Vector2(k*.18,-k*.2),k*.62,Color("1a2233"))
			for j in 3:
				var q=(j-1)*k*.36
				h.line(p+Vector2(k*.18+q,-k*.2-k*(.6 if j==1 else .48)),p+Vector2(k*.18+q,-k*.2+k*(.6 if j==1 else .48)),"a9bcff",k*.07)
				h.line(p+Vector2(k*.18-k*(.6 if j==1 else .48),-k*.2+q),p+Vector2(k*.18+k*(.6 if j==1 else .48),-k*.2+q),"e8eeff",k*.07)
		37:
			h.rect(p+Vector2(-k,-k*.34),k*.3,k*.68,"4d555c")
			for j in 4:h.line(p+Vector2(-k*.7+j*k*.17,k*.3*(1. if j%2 else -1.)),p+Vector2(-k*.53+j*k*.17,k*.3*(-1. if j%2 else 1.)),"d9d2bd",k*.1)
			h.rect(p+Vector2(-k*.06,-k*.36),k*.24,k*.72,"f3efe2")
			h.disk(p+Vector2(k*.52,-k*.08),k*.54,Color("cf2f27"))
			h.disk(p+Vector2(k*.36,k*.38),k*.27,Color("b52620"))
			h.disk(p+Vector2(k*.42,-k*.28),k*.17,Color("ef7468"))

# One square. Rarity is a colour and a number of ticks, a double shows its count.
func cell(h,p,edge,row,action,lit=false,on=false,pay=false):
	var b=h.game.bag
	if lit:h.rect(p-Vector2.ONE*4,edge+8,edge+8,h.LIME)
	elif on:h.rect(p-Vector2.ONE*4,edge+8,edge+8,h.GOLD)
	if row:
		var rare=clampi(b.rare(row),0,3)
		h.rect(p,edge,edge,b.RARE[rare])
		h.rect(p+Vector2.ONE*3,edge-6,edge-6,"141311")
		pic(h,p+Vector2.ONE*edge*.5,row,edge*.5-5)
		for j in rare+1:h.rect(p+Vector2(6+j*7,edge-12),5,7,b.RARE[rare])
		if row.kind=="item" and row.rank>1:h.label("×%d"%row.rank,p+Vector2(edge-6,14),20,Post.PEN,1,5)
		if row.get("lock",false):Post.icon(h,p+Vector2(16,18),"lock")
		if pay:
			h.label(str(b.worth(row)),p+Vector2(edge-7,edge-14),19,"f0c79c",1,5)
	else:
		h.rect(p,edge,edge,"5a5442")
		h.rect(p+Vector2.ONE*2,edge-4,edge-4,"2c3a18" if lit else "191815")
	if Post.focused(h):Post.bracket(h,p,edge,edge)
	h.actions.append([Rect2(p-Vector2.ONE*3,Vector2.ONE*(edge+6)),action])

func item(r):return {"kind":"item","id":r[0],"rank":r[1]} if r else null

# ---------------------------------------------------------------- the screen
func render(h,c,travel=true):
	var g=h.game
	var b=g.bag
	if sel and (sel[0]=="hold" and sel[1]>=b.s.hold.size() or sel[0]=="tray" and sel[1]>=b.s.tray.size()):sel=[]
	# From the win on there is no helicopter page, so buying moves in here.
	var trade=travel or g.op.s.won
	Post.panel(h,c,1132,655 if travel else (550 if trade else 456))
	var o=c if travel else c+Vector2(0,52 if trade else 104)
	rifle(h,o+Vector2(-546,-308),trade)
	info(h,o+Vector2(-546,-8))
	hold(h,o+Vector2(-14,-308))
	tray(h,o+Vector2(-14,-98))
	if not travel:
		if not trade:return
		shop(h,o+Vector2(-546,110))
		if b.cards(g):cards(h,c)
		elif over=="merge":merging(h,c)
		elif over=="pack":packs(h,c)
		return
	shop(h,o+Vector2(-546,110))
	var one=g.op.s.route.size()<2
	for i in g.op.s.route.size():region(h,o+Vector2(-546+i*551+(275 if one else 0),204),i)
	if b.cards(g):cards(h,c)
	elif over=="merge":merging(h,c)
	elif over=="pack":packs(h,c)
	elif over=="leave":leaving(h,c)

func chosen(b):
	match sel[0] if sel else "":
		"hold":return item(b.s.hold[sel[1]])
		"tray":return b.s.tray[sel[1]]
		"fit":return item(b.fitted(sel[1]))
	return null

func rifle(h,p,travel):
	var g=h.game
	var b=g.bag
	Post.paper(h,p,520,290)
	Post.slab(h,p+Vector2(10,10),60,54,"return")
	Post.chevron(h,p+Vector2(39,36),Post.PEN,-1,1.2)
	var fuse=travel and mergeable(g)
	var room=276 if fuse else 420
	var name=g.mix.title(g)
	var tint=h.GOLD if g.mix.mine(g) else Post.PEN
	if h.text_width(name,22)>room:Post.words(h,name,p+Vector2(84,24),room,20,tint,2)
	else:h.fit(name,p+Vector2(84,37),room,28,tint,0,0)
	if fuse:Post.key(h,p+Vector2(372,10),138,Post.w(h,"MERGE","GHÉP"),"b_merge",false,54,23)
	# The gun lies on a mat, lit from above.
	h.bevel(p+Vector2(14,68),280,98,6,"141311")
	for i in 5:h.line(p+Vector2(34+i*60,158),p+Vector2(34+i*60,164),"4a4538",2.)
	h.weapon_art(p+Vector2(154,119),g.gun,1.58)
	var kind=b.nature()
	if kind:h.fit(Post.w(h,"LIVING GUN","SÚNG SỐNG") if kind>0 else Post.w(h,"STANDARD GUN","SÚNG CHUẨN"),p+Vector2(24,82),200,18,"e08a9a" if kind>0 else "9fc4d8",0,3)
	var guns=b.s.guns.map(func(r):return r.id)+[0]
	for i in guns.size():
		var at=p+Vector2(306+(i%2)*104,72+(i/2)*56)
		Post.slab(h,at,98,50,"b_gun_%d"%(i if i<b.s.guns.size() else -1),false,g.gun==guns[i])
		h.weapon_icon(at+Vector2(49,25),guns[i],.44 if guns[i] else .7)
	var row=chosen(b)
	for i in 5:
		var key=ORDER[i]
		var at=p+Vector2(14+i*102+(4 if i==4 else 0),196)
		var slot=b.SLOTS.filter(func(s):return s[0]==key)[0]
		h.fit(slot[1+vi(g)],at+Vector2(42,-17),98,18,Post.FADED,.5,0)
		var fit=row!=null and row.kind=="item" and sel[0]!="fit" and b.accepts(key,row.id)
		cell(h,at,84,item(b.fitted(key)),"b_fit_"+key,fit,sel==["fit",key])
		if b.fitted(key)==null:shade(h,at+Vector2(42,42),key,"6d7f45" if fit else "3d392f")

# What belongs on an empty place, as a shadow of the thing.
static func shade(h,p,key,tint):
	match key:
		"grip":
			h.poly([p+Vector2(-26,-10),p+Vector2(26,-16),p+Vector2(26,-4),p+Vector2(2,2),p+Vector2(-10,6),p+Vector2(-26,20)],tint)
		"form":
			h.rect(p+Vector2(-26,-7),40,14,tint)
			h.rect(p+Vector2(16,-11),11,22,tint)
		"under":
			h.rect(p+Vector2(-26,-16),52,8,tint)
			h.poly([p+Vector2(-9,-6),p+Vector2(9,-6),p+Vector2(5,22),p+Vector2(-7,22)],tint)
		"core":
			var ring=[]
			for j in 6:ring.append(p+Vector2.from_angle(j*TAU/6.+PI/6.)*25.)
			h.poly(ring,tint)
			h.disk(p,11.,Color("191815"))
		"nade":
			h.disk(p+Vector2(0,6),18.,Color(tint))
			h.rect(p+Vector2(-6,-22),12,12,tint)
			h.line(p+Vector2(6,-20),p+Vector2(17,-6),tint,5.)

# The gun and what is on it, on the pause page. A press opens the bag.
func glance(h,p,w):
	var g=h.game
	var b=g.bag
	Post.slab(h,p,w,272,"bag")
	h.weapon_art(p+Vector2(w*.5,66),g.gun,1.6)
	h.fit(g.mix.title(g),p+Vector2(w*.5,134),w-30,25,h.GOLD if g.mix.mine(g) else Post.PEN,.5,0)
	var edge=60.
	for i in 5:
		var at=p+Vector2(23+i*71,158)
		var row=item(b.fitted(ORDER[i]))
		h.rect(at,edge,edge,b.RARE[clampi(b.rare(row),0,3)] if row else "5a5442")
		h.rect(at+Vector2.ONE*2,edge-4,edge-4,"141311")
		if row:pic(h,at+Vector2.ONE*edge*.5,row,edge*.5-4)
	var card=g.op.s.won and b.s.due>0
	h.fit(Post.w(h,"CHOOSE A CARD","CHỌN MỘT THẺ") if card else Post.w(h,"OPEN THE BAG","MỞ BA LÔ")+("  •  %d"%b.s.tray.size() if b.s.tray else ""),p+Vector2(w*.5,246),w-60,24,h.GOLD if card else Post.PEN,.5,0)

# What the chosen thing does and what can be done with it.
func info(h,p):
	var g=h.game
	var b=g.bag
	Post.paper(h,p,520,108)
	var row=chosen(b)
	if note:
		Post.words(h,note,p+Vector2(260,40),480,23,h.GOLD,2,.5)
		return
	if not row and g.op.build.Identity.tally(g.op.build).max()>0:
		# Nothing in hand: what the class has grown into, and what its skill does.
		var b2=g.op.build
		var side=b2.Identity.side(b2)
		var crest=load("res://old/crest.gd")
		crest.badge(h,p+Vector2(48,54),29.,b2.job,side,b2.s.ultimate)
		h.fit(crest.name(h,b2.job,side),p+Vector2(98,27),406,24,crest.TINT[side],0,0)
		Post.words(h,b2.Identity.text(b2.job,1+side,g.language==1),p+Vector2(98,57),406,20,Post.PEN if b2.s.ultimate else Post.FADED,2)
		return
	if not row:
		h.fit(Post.w(h,"Tap an item, then a lit place","Chạm một món, rồi chạm ô sáng"),p+Vector2(260,53),480,23,Post.FADED,.5,0)
		return
	var rare=clampi(b.rare(row),0,3)
	h.fit(b.label(g,row),p+Vector2(16,20),240,24,b.RARE[rare],0,0)
	h.fit(about(g,row),p+Vector2(504,20),250,20,Post.PEN,1,0)
	var keys=[]
	match sel[0]:
		"fit":keys=[[Post.w(h,"TAKE OFF","THÁO RA"),"b_fit_"+sel[1]]]
		"hold":keys=[[Post.w(h,"FIT","GẮN"),"b_hold_%d"%sel[1]],[Post.w(h,"TAKE OUT","BỎ RA"),"b_out_%d"%sel[1]]]
		"tray":
			keys=[[Post.w(h,"TO BAG","VÀO BA LÔ") if row.kind=="item" else Post.w(h,"USE","DÙNG"),"b_use_%d"%sel[1]],[Post.w(h,"UNLOCK","MỞ KHÓA") if row.lock else Post.w(h,"KEEP","KHÓA GIỮ"),"b_lock_%d"%sel[1]]]
			if not row.lock:keys.append(["","b_scrap_%d"%sel[1]])
	var w=(488.-12.*(keys.size()-1))/keys.size()
	for i in keys.size():
		var at=p+Vector2(16+i*(w+12),42)
		if keys[i][0]:Post.key(h,at,w,keys[i][0],keys[i][1],i==0,56,22)
		else:
			Post.slab(h,at,w,56,keys[i][1])
			Post.icon(h,at+Vector2(w*.5+26,27),"scrap",1.1)
			h.label("+%d"%b.worth(row),at+Vector2(w*.5+6,27),25,Post.PEN,1,0)

func about(g,row):
	var b=g.bag
	match row.kind:
		"item":return b.note(g,row.id)
		"gun":return g.hud.Locale.vi(g.Arms.INFO[row.id]) if g.language else g.Arms.INFO[row.id]
	if row.id==2:return carries(g,row.rank)
	return [["Less damage taken","Giảm sát thương nhận"],["Run and dash faster","Chạy và lướt nhanh hơn"]][row.id][vi(g)]

func carries(g,i):
	var r=g.bag.PACKS[i]
	return ["%d guns, %d parts","%d súng, %d đồ gắn"][vi(g)]%[r[3],r[4]]+([", %d medkits",", %d túi máu"][vi(g)]%r[5] if r[5] else "")+([", +%d grenade",", +%d lựu đạn"][vi(g)]%r[6] if r[6] else "")

func hold(h,p):
	var g=h.game
	var b=g.bag
	Post.paper(h,p,560,200)
	pack(h,p+Vector2(28,20),b.s.pack,14.)
	h.fit(h.caps(b.PACKS[b.s.pack][vi(g)]),p+Vector2(54,20),300,23,Post.PEN,0,0)
	h.label("%d / %d"%[b.s.hold.size(),b.hold_cap()],p+Vector2(546,20),22,Post.FADED,1,0)
	# A small bag has one row of large places, a large one two rows.
	var cap=b.hold_cap()
	var edge=84. if cap<=6 else 74.
	for i in cap:
		var at=p+Vector2(14+i*89.6,72) if cap<=6 else p+Vector2(16+(i%6)*90,38+(i/6)*80)
		var own=i<b.s.hold.size()
		var lit=sel and (sel[0]=="tray" and b.s.tray[sel[1]].kind=="item" and (own or b.s.hold.size()<b.hold_cap()) or sel[0]=="fit" and (b.accepts(sel[1],b.s.hold[i][0]) if own else true))
		cell(h,at,edge,item(b.s.hold[i]) if own else null,"b_hold_%d"%i,lit,sel==["hold",i])

func tray(h,p):
	var g=h.game
	var b=g.bag
	Post.paper(h,p,560,198)
	h.fit(Post.w(h,"LEFTOVERS","ĐỒ DƯ"),p+Vector2(16,28),180,23,Post.PEN,0,0)
	var rows=b.s.tray
	if not rows:
		h.fit(Post.w(h,"Nothing left over","Không có món nào dư"),p+Vector2(280,110),500,22,Post.FADED,.5,0)
		return
	var sum=0
	for r in rows:if not r.lock:sum+=b.worth(r)
	if sum:
		var at=p+Vector2(258,6)
		Post.slab(h,at,294,48,"b_all")
		h.fit(Post.w(h,"SCRAP ALL","ĐỔI HẾT"),at+Vector2(18,23),150,22,Post.PEN,0,0)
		h.label("+%d"%sum,at+Vector2(248,23),24,Post.PEN,1,0)
		Post.icon(h,at+Vector2(270,23),"scrap")
	var many=rows.size()>6
	var edge=60. if many else 84.
	var pitch=67. if many else 90.
	for i in mini(rows.size(),16):
		cell(h,p+Vector2(16+(i%8 if many else i)*pitch,(62 if many else 78)+(i/8 if many else 0)*66),edge,rows[i],"b_tray_%d"%i,false,sel==["tray",i],true)

func shop(h,p):
	var g=h.game
	var b=g.bag
	Post.icon(h,p+Vector2(26,42),"scrap",1.6)
	h.fit(str(g.scrap),p+Vector2(50,41),76,34,Post.PEN,0,0)
	var gun=b.gun_row(g)
	var rows=[["gun",Post.w(h,"GUN","SÚNG"),gun.tier if gun else b.s.pistol],["over",Post.w(h,"OVERHEAT","TĂNG LỰC"),int(b.s.get("over",0))],["armor",Post.w(h,"ARMOR","GIÁP"),g.op.build.s.gear[1]],["boots",Post.w(h,"BOOTS","GIÀY"),g.op.build.s.gear[2]],["pack",Post.w(h,"BAG","BA LÔ"),b.PACKS[b.s.pack][2]+1],["heal",Post.w(h,"HEAL","HỒI MÁU"),0]]
	# Wounds are treated at the helicopter, never in the middle of a fight.
	rows=rows.filter(func(r):return b.price(g,r[0])>=0 and (r[0]!="heal" or g.state=="paths"))
	var x=132
	for row in rows:
		var i=["gun","armor","boots","pack","heal","over"].find(row[0])
		var at=p+Vector2(x,0)
		x+=192
		var n=b.price(g,row[0])
		var tint=Post.slab(h,at,184,84,"b_buy_"+row[0])
		var q=at+Vector2(36,41)
		match i:
			0,5:h.weapon_icon(q,gun.id if gun else 0,.36 if gun else .6)
			1:Post.Gallery.tile(h,"items",4,q-Vector2(28,28),Vector2(56,56))
			2:Post.Gallery.tile(h,"items",13,q-Vector2(28,28),Vector2(56,56))
			3:pack(h,q,b.s.pack,21.)
			4:Post.icon(h,q,"health",1.8)
		h.fit(row[1],at+Vector2(72,24),104,21,tint,0,0)
		if i==5:h.fit("+%d%%"%(8*row[2]+8),at+Vector2(72,44),100,18,h.GOLD,0,0)
		elif i<4:Post.pips(h,at+Vector2(72,42),row[2],4,"ffe85c",9.,4.)
		else:h.fit("%d / %d"%[ceili(maxf(0.,g.player.health)),roundi(g.max_health())],at+Vector2(72,44),100,18,Post.FADED,0,0)
		Post.icon(h,at+Vector2(82,65),"scrap",.8)
		h.label(str(n),at+Vector2(98,65),21,h.GOLD if g.scrap>=n else Post.RED,0,0)

# At least one gun still whole, and another that goes into it.
func mergeable(g):
	var b=g.bag
	if not b.can_merge(g):return false
	var all=b.guns_all()
	for i in b.s.guns.size():
		if b.s.guns[i].shell<0 and all.any(func(r):return not (r[0]=="guns" and r[1]==i) and g.mix.fits(b.s.guns[i].id,r[2])):return true
	return false

func region(h,p,i):
	var g=h.game
	var b=g.bag
	var id=g.op.s.route[i]
	var w=541.
	var on=Rect2(p,Vector2(w,104)).has_point(h.mouse) and not g.mobile
	Post.plate(h,p,w,104,false,false,on)
	Post.scene(h,id,p+Vector2(4,4),Vector2(176,96))
	var ways=g.op.s.get("ways",[])
	var twist=ways[i] if i<ways.size() else 0
	var high=[24,54,82] if twist else [34,74]
	h.fit(C.MAPS[id][0].to_upper(),p+Vector2(196,high[0]),220,28 if not twist else 26,Post.PEN,0,0)
	var e=b.NATIVE.get(id,id%4)
	element(h,p+Vector2(212,high[1]),e,15. if not twist else 12.,g.mix.look.TINT[e])
	h.fit(g.mix.ELEMENTS[e][vi(g)],p+Vector2(240,high[1]),170,23 if not twist else 21,g.mix.look.TINT[e],0,0)
	if twist:
		Post.icon(h,p+Vector2(212,high[2]),"danger",.95)
		h.fit(g.op.Rules.said(twist,g.language==1),p+Vector2(234,high[2]),182,21,Post.RED,0,0)
		# The prize sits on the picture, in the colour of rare parts.
		h.rect(p+Vector2(10,68),84,28,Color("131210e0"))
		h.rect(p+Vector2(10,68),4,28,Color(b.RARE[2]))
		h.fit(Post.w(h,"+1 RARE","+1 HIẾM"),p+Vector2(53,82),70,18,Color(b.RARE[2]).lightened(.25),.5,0)
	Post.plate(h,p+Vector2(w-116,8),108,88,true)
	h.fit(Post.w(h,"GO","ĐI"),p+Vector2(w-62,51),96,36,h.INK,.5,0)
	if Post.focused(h):Post.bracket(h,p,w,104)
	h.actions.append([Rect2(p,Vector2(w,104)),"travel_%d"%i])

# ---------------------------------------------------------------- questions on top
func sheet(h,c,w,high,title):
	h.actions.clear()
	h.rect(Vector2.ZERO,h.view.x,h.view.y,"0c0b0dd0")
	Post.panel(h,c,w,high)
	h.fit(h.caps(title),c+Vector2(0,-high*.5+42),w-80,36,Post.PEN,.5,0)

func cards(h,c):
	var g=h.game
	var rows=g.bag.cards(g)
	sheet(h,c,1100,500,Post.w(h,"CHOOSE A CARD","CHỌN MỘT THẺ"))
	# Both sides of the class with what was picked so far. The leading one is lit
	# and decides what the great skill does.
	var b=g.op.build
	var crest=load("res://old/crest.gd")
	for i in 2:crest.scale(h,c+Vector2(-526 if i==0 else 526,-208),330.,b,i)
	for i in rows.size():
		var p=c+Vector2(-526+i*356,-166)
		var r=rows[i]
		Post.slab(h,p,340,386,"b_card_%d"%i)
		var side=b.Identity.lean(b,r[0])
		if side>=0:
			h.rect(p+Vector2(5,4),330,6,crest.TINT[side])
			crest.badge(h,p+Vector2(40 if side==0 else 300,46),25.,b.job,side)
		var at=p+Vector2(170,104)
		h.disk(at,74,Color("141311"))
		if r[0].begins_with("el"):element(h,at,int(r[0].right(1)),50.,g.mix.look.TINT[int(r[0].right(1))])
		elif r[0].begins_with("fo"):form(h,at,int(r[0].right(1)),46.)
		elif r[0].begins_with("nade"):grenade(h,at,40.,2 if r[0]=="nade2" else 1)
		elif r[0]=="dash":h.glyph("dash",at,40.,Post.PEN)
		elif r[0] in ["frame","regen","health"]:Post.icon(h,at,"health",4.)
		else:Post.Gallery.tile(h,"operators",g.op.build.job,at-Vector2(52,52),Vector2(104,104))
		var name=r[1+vi(g)]
		if not name:
			name=h.Locale.vi(r[1])
			if name==r[1]:name=""
		if name:h.fit(h.caps(name),p+Vector2(170,218),308,30,h.GOLD,.5,0)
		Post.words(h,r[3+vi(g)],p+Vector2(170,264 if name else 232),300,24,Post.PEN,4,.5)

func packs(h,c):
	var g=h.game
	var ids=g.bag.next_packs()
	sheet(h,c,760,420,Post.w(h,"CHOOSE A BAG","CHỌN BA LÔ"))
	for i in ids.size():
		var p=c+Vector2(-350+i*356,-126)
		Post.slab(h,p,344,224,"b_pack_%d"%ids[i])
		pack(h,p+Vector2(172,76),ids[i],50.)
		h.fit(h.caps(g.bag.PACKS[ids[i]][vi(g)]),p+Vector2(172,156),320,27,Post.PEN,.5,0)
		h.fit(carries(g,ids[i]),p+Vector2(172,192),324,20,Post.FADED,.5,0)
	Post.key(h,c+Vector2(-350,120),170,"BACK","b_close",false,58)

func leaving(h,c):
	var g=h.game
	var b=g.bag
	var n=0
	var sum=0
	for r in b.s.tray:
		if r.lock:continue
		n+=1
		sum+=b.worth(r)
	sheet(h,c,680,320,Post.w(h,"LEAVE NOW?","ĐI NGAY?"))
	h.fit(Post.w(h,"%d leftover items become scrap","%d món dư sẽ đổi thành phế liệu")%n if n else Post.w(h,"Kept items go into the bag","Món đang giữ sẽ vào ba lô"),c+Vector2(0,-54),600,25,Post.FADED,.5,0)
	if n:
		h.label("+%d"%sum,c+Vector2(4,-6),38,Post.PEN,1,0)
		Post.icon(h,c+Vector2(32,-6),"scrap",1.6)
	Post.key(h,c+Vector2(-310,50),250,"BACK","b_close",false,76,26)
	Post.key(h,c+Vector2(-46,50),356,Post.w(h,"GO","ĐI"),"b_sure",true,76,36)

func merging(h,c):
	var g=h.game
	var b=g.bag
	sheet(h,c,1060,560,Post.w(h,"TWO GUNS INTO ONE","GHÉP HAI KHẨU THÀNH MỘT"))
	h.fit(Post.w(h,"HOW IT SHOOTS","CÁCH BẮN"),c+Vector2(-370,-180),260,22,Post.FADED,.5,0)
	h.fit(Post.w(h,"WHAT IT SHOOTS","LOẠI ĐẠN"),c+Vector2(-60,-180),260,22,Post.FADED,.5,0)
	for i in b.s.guns.size():
		if b.s.guns[i].shell>=0:continue
		var at=c+Vector2(-500,-158+i*98)
		Post.slab(h,at,260,88,"b_body_%d"%i,false,body==i)
		h.weapon_art(at+Vector2(130,43),b.s.guns[i].id,1.15)
	var all=b.guns_all()
	var y=0
	for i in all.size():
		if all[i][0]=="guns" and all[i][1]==body or y>=4:continue
		var fine=g.mix.fits(b.s.guns[body].id,all[i][2])
		var at=c+Vector2(-190,-158+y*98)
		y+=1
		if not fine:
			Post.paper(h,at,260,88)
			h.weapon_art(at+Vector2(130,43),all[i][2],1.15)
			h.rect(at,260,88,Color(.1,.09,.08,.7))
			continue
		Post.slab(h,at,260,88,"b_seed_%d"%i,false,seed_gun==i)
		h.weapon_art(at+Vector2(130,43),all[i][2],1.15)
	var p=c+Vector2(110,-158)
	Post.paper(h,p,390,284)
	h.weapon_art(p+Vector2(195,84),b.s.guns[body].id,2.1)
	if seed_gun>=0 and seed_gun<all.size():
		h.weapon_art(p+Vector2(195,192),all[seed_gun][2],1.2)
		h.label("+",p+Vector2(195,150),34,h.GOLD,.5,0)
		h.fit(Post.w(h,"The second gun is used up","Khẩu thứ hai sẽ mất"),p+Vector2(195,256),360,21,Post.FADED,.5,0)
		Post.key(h,c+Vector2(110,140),390,Post.w(h,"MERGE","GHÉP"),"b_fuse",true,96,38)
	else:h.fit(Post.w(h,"Choose the second gun","Chọn khẩu thứ hai"),p+Vector2(195,210),360,24,Post.FADED,.5,0)
	Post.key(h,c+Vector2(-500,192),170,"BACK","b_close",false,58)
