extends RefCounted
# What an Alpha leaves behind: a choice of three with one paid redraw. The
# fight never waits for it. The choice opens by itself once things calm down,
# stays on the field button until then, and takes the first card if the squad
# moves on without choosing.
#
# For any other system that hands out rewards:
#   Spoils.give(g,[kind,value,amount])   pays at once, no screen
#   Spoils.offer(g,title,[opt,opt,opt])  queues a choice of up to three
# Kinds: "item" passive id, "pact" corrupted item id, and every kind listed in
# Deals.grant ("gear","part","armor","tools","scrap","skill","call","heal",...).
# value -1 lets the item kinds pick something that suits the build.
const Post=preload("res://old/post.gd")
const Passives=preload("res://old/passives.gd")
const Pacts=preload("res://old/pacts.gd")
const Deals=preload("res://old/deals.gd")
const Gallery=preload("res://old/art/gallery.gd")
const COST=8
const QUEUE=3
const GEAR_ICON=[0,4,13,17,16]
const ICON={"armor":12,"tools":16,"scrap":15,"xp":25,"skill":25,"call":17,"heal":3,"ammo":1}
static var opened=0

static func stream(g,entry):
	var r=RandomNumberGenerator.new()
	r.seed=hash("spoils.%d.%d.%d.%d.%d"%[g.run_seed,g.room,entry.boss,entry.count,entry.roll])
	return r

static func deal(g,entry):
	var b=g.op.build
	var r=stream(g,entry)
	var n=2 if entry.twice else 1
	var id=entry.boss
	var first=g.op.tactics.SPOIL[id] if entry.roll==0 else Passives.pick(b,g,r)
	var out=[["item",first,n]]
	var low=b.s.gear.find(b.s.gear.min())
	if r.randf()<.42 and b.s.gear[low]<3:out.append(["gear",low,1])
	else:out.append(["item",Passives.pick(b,g,r,[first]),n])
	var used=[first,out[1][1] if out[1][0]=="item" else first]
	var free=Pacts.open(b)
	if free and r.randf()<.45:out.append(["pact",free[r.randi_range(0,free.size()-1)],1])
	else:
		var theme=[["armor",2,1],["item",Passives.pick(b,g,r,used),n]]
		if id>=30:theme.append(["call",-1,1])
		elif id>=24:theme.append(["skill",1,1])
		elif id>=16:
			var pool=g.op.tactics.ORGANS[id]
			theme.append(["part",pool[r.randi_range(0,pool.size()-1)],1])
		else:theme.append(["scrap",16,1])
		if g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):theme=theme.filter(func(o):return o[0]!="call")
		out.append(theme[r.randi_range(0,theme.size()-1)])
	return out

static func queue(g,z):
	var s=g.op.s
	var entry={"boss":z.get_meta("boss",s.boss),"twice":z.has_meta("strain"),"count":s.bosses,"roll":0,"title":""}
	if entry.twice:g.op.discover(g,"variant",z.get_meta("strain"))
	entry["opts"]=deal(g,entry)
	push(g,entry)

static func offer(g,title,opts):
	push(g,{"boss":-1,"twice":false,"count":g.op.s.bosses,"roll":0,"title":title,"opts":opts.slice(0,3)})

static func push(g,entry):
	entry["wait"]=1.8
	entry["later"]=false
	if g.drill.profile:
		give(g,entry.opts[0])
		return
	if g.op.s.picks.size()>=QUEUE:claim(g,0)
	g.op.s.picks.append(entry)
	g.expedition.dirty=true

static func give(g,opt,at=null):
	var b=g.op.build
	var amount=opt[2] if opt.size()>2 else 1
	match opt[0]:
		"item":
			for i in amount:
				if opt[1]<0:b.smart_loot(g)
				else:b.loot(g,opt[1])
		"pact":
			var free=Pacts.open(b)
			if opt[1]>=0:Pacts.take(b,g,opt[1])
			elif free:Pacts.take(b,g,free[g.op.loot_rng.randi_range(0,free.size()-1)])
		_:Deals.grant(g,opt[0],opt[1],g.flat(g.player) if at==null else at)

static func claim(g,i):
	var picks=g.op.s.picks
	if not picks:return
	var entry=picks.pop_front()
	give(g,entry.opts[clampi(i,0,entry.opts.size()-1)])
	g.expedition.dirty=true

# Moving on without looking takes the first card of each, never a corrupted one.
static func settle(g):
	while g.op.s.picks:claim(g,0)

static func open(g):
	opened=Time.get_ticks_msec()
	g.op.panel(g,"spoils")

static func close(g):
	g.op.panel(g,g.op.s.stage if g.op.s.stage else "play")

static func tick(g,dt):
	if not g.op.s.picks or g.preview or g.state!="play":return
	var entry=g.op.s.picks[0]
	if entry.later:return
	entry.wait-=dt
	if entry.wait>0.:return
	var p=g.flat(g.player)
	var calm=not g.op.threat.pending and not g.enemies.any(func(z):return g.flat(z).distance_squared_to(p)<30.)
	if (calm or entry.wait<-7.) and not g.convoy.driving:open(g)

static func choose(g,a):
	if a=="claim":
		if g.op.s.picks and g.state in ["play","paths","decision"]:open(g)
		return true
	if g.state!="spoils" or not g.op.s.picks:return false
	# A thumb still on the stick must not choose a card.
	if not g.preview and Time.get_ticks_msec()-opened<380:return true
	var entry=g.op.s.picks[0]
	if a.begins_with("pick_"):
		var i=int(a.trim_prefix("pick_"))
		if i<0 or i>=entry.opts.size():return true
		# Parts may need their own screen, so the field comes back first.
		close(g)
		claim(g,i)
		if g.op.s.picks and g.state in ["play","paths","decision"]:open(g)
		elif not g.preview:g.checkpoint()
	elif a=="reroll":
		if entry.roll>0 or entry.boss<0 or g.scrap<COST:return true
		g.scrap-=COST
		entry.roll+=1
		entry.opts=deal(g,entry)
		g.sound.play("reload")
	elif a=="later":back(g)
	else:return false
	return true

static func back(g):
	if g.op.s.picks:g.op.s.picks[0].later=true
	close(g)

static func icon(h,p,edge,opt):
	var g=h.game
	var index=opt[1]
	match opt[0]:
		"part":
			h.part(p+Vector2.ONE*edge*.5,index,edge)
			return
		"pact":index=30+opt[1]
		"gear":index=GEAR_ICON[opt[1]]
		"item":pass
		_:index=ICON.get(opt[0],15)
	Gallery.tile(h,"items",maxi(0,index),p,Vector2.ONE*edge)

# Name, what it does, second line, footnote.
static func describe(g,opt):
	var b=g.op.build
	var vi=g.language==1
	match opt[0]:
		"item":
			var have=b.count(opt[1])
			return [Passives.LOOT[opt[1]]+("   ×2" if opt[2]>1 else ""),Passives.text(opt[1],vi),"×3:  "+Passives.text(opt[1],vi,1),("ĐANG CÓ ×%d" if vi else "OWNED ×%d")%have if have else ("MÓN MỚI" if vi else "NEW ITEM")]
		"pact":return [Pacts.LOOT[opt[1]],Pacts.text(opt[1],vi),Pacts.text(opt[1],vi,1),("NHIỄM ĐỘC   %d / %d" if vi else "CORRUPTED   %d / %d")%[Pacts.held(b),Pacts.MAX]]
		"part":return [g.PARTS[opt[1]],g.TRAITS[opt[1]],"","MUTATION"]
	var row=Deals.text(g,{"t":opt[0],"v":opt[1],"c":0}) if opt[0] not in ["scrap","call"] else []
	if opt[0]=="scrap":row=["SCRAP","+%d SCRAP"%opt[1]]
	if opt[0]=="call":row=["RADIO CODES","+1 LƯỢT YỂM TRỢ" if vi else "+1 SUPPORT CALL"]
	return [row[0],row[1],"","SUPPLIES"]

# Splits a sentence that is too wide instead of shrinking it.
static func folded(h,text,p,w,sz,tint,rows=2,anchor=.5):
	text=str(h.Locale.vi(text) if h.game.language==1 else text)
	var lines=[""]
	for word in text.split(" "):
		if h.text_width((lines[-1]+" "+word).strip_edges(),sz)>w and lines[-1] and lines.size()<rows:lines.append("")
		lines[-1]=(lines[-1]+" "+word).strip_edges()
	for i in lines.size():h.fit(lines[i],p+Vector2(0,i*(sz+5)),w,sz,tint,anchor)
	return lines.size()

static func render(h,c,desk):
	var g=h.game
	if not g.op.s.picks:return
	var vi=g.language==1
	var entry=g.op.s.picks[0]
	var reroll=entry.boss>=0 and entry.roll==0
	if reroll:Post.purse(h,c,[["scrap",g.scrap]])
	for i in entry.opts.size():
		var opt=entry.opts[i]
		var p=c+Vector2(-526+359*i+(3-entry.opts.size())*179,-222)
		var rect=Rect2(p,Vector2(334,448))
		var cursed=opt[0]=="pact"
		var row=describe(g,opt)
		Post.paper(h,p,334,448)
		if Post.focused(h):Post.bracket(h,p,334,448)
		h.rect(p+Vector2(82,20),170,170,"141311")
		icon(h,p+Vector2(87,25),160,opt)
		h.fit(h.caps(row[0]),p+Vector2(167,222),304,29,"e9a5e4" if cursed else Post.PEN,.5,0)
		var used=Post.words(h,row[1],p+Vector2(167,262),296,22,Post.FADED,3,.5)
		if cursed and row[2]:Post.words(h,row[2],p+Vector2(167,268+used*28),296,21,Post.RED,2,.5)
		Post.plate(h,p+Vector2(14,372),306,62,true)
		h.fit(Post.w(h,"TAKE","LẤY"),p+Vector2(167,402),290,28,h.INK,.5,0)
		h.actions.append([rect,"pick_%d"%i])
	if reroll:
		var p=c+Vector2(166,248)
		Post.slab(h,p,360,58,"reroll")
		h.fit(Post.w(h,"NEW CHOICES","ĐỔI MÓN KHÁC"),p+Vector2(20,28),220,23,Post.PEN,0,0)
		Post.chip(h,p+Vector2(346,28),COST,"scrap",g.scrap)

# Carried finds as [kind, id, count]: corrupted ones first.
static func owned(g):
	var b=g.op.build
	var list=[]
	for id in Pacts.LOOT.size():
		if b.cursed(id):list.append(["pact",id,1])
	for id in Passives.LOOT.size():
		if b.count(id):list.append(["item",id,b.count(id)])
	return list

# Fitted parts and found items in the workshop. Tapping one explains it.
static func bag(h,p,desk):
	var g=h.game
	var b=g.op.build
	var vi=g.language==1
	var items=owned(g)
	var all=range(g.parts.size()).map(func(i):return ["part",g.parts[i],int(g.ranks[i])])+items
	Post.paper(h,p,468,413)
	if not all:
		h.fit(Post.w(h,"Nothing carried yet","Chưa mang theo gì"),p+Vector2(234,200),420,24,Post.FADED,.5,0)
		return
	var key=desk.held
	if not all.any(func(o):return [o[0],o[1]]==key):key=[all[0][0],all[0][1]]
	var n=all.size()
	var cols=6 if n<=24 else (8 if n<=40 else 10)
	var gap=8.
	var edge=(436.-gap*(cols-1))/cols
	if n<=18:edge=minf(edge,66.)
	for i in n:
		var o=all[i]
		var at=p+Vector2(16+(i%cols)*(edge+gap),16+(i/cols)*(edge+gap))
		var hot=[o[0],o[1]]==key
		h.rect(at-Vector2.ONE*(3 if hot else 1),edge+(6 if hot else 2),edge+(6 if hot else 2),h.GOLD if hot else ("8f5b8b" if o[0]=="pact" else "565140"))
		h.rect(at,edge,edge,"141311")
		icon(h,at,edge,o)
		if o[2]>1:h.label("×%d"%o[2],at+Vector2(edge-4,edge-11),18,Post.PEN,1.,5)
		if Post.focused(h):Post.bracket(h,at,edge,edge)
		h.actions.append([Rect2(at,Vector2.ONE*edge),"bag_%d_%d"%[["item","pact","part"].find(o[0]),o[1]]])
	var row=describe(g,key+[1])
	var y=316. if n<=24 or n>30 else 326.
	h.fit(h.caps(row[0]),p+Vector2(18,y),432,24,"e9a5e4" if key[0]=="pact" else Post.PEN,0,0)
	var used=Post.words(h,row[1],p+Vector2(18,y+31),432,20,Post.FADED,1 if key[0]=="pact" else 2)
	if key[0]=="pact":h.fit(row[2],p+Vector2(18,y+31+used*26),432,20,Post.RED,0,0)
