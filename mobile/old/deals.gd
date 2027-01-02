extends RefCounted
# Trades, workbenches and take-or-leave finds. A radio call opens one, and it
# stays on the field for a while afterwards so the player can come back to it.
# grant() is the one place that hands out an encounter reward: add a kind here
# and any call, offer or follow-up can use it.
const Post=preload("res://old/post.gd")
const TITLE={"trader":"BLACK MARKET","merchant":"WANDERING MERCHANT","workshop":"EMERGENCY WORKSHOP","evolve":"EVOLUTION STATION",
	"armory":"ABANDONED ARMORY","trial":"EXPERIMENTAL DROP","pods":"MUTATION CACHE","cursed":"CORRUPTED CACHE"}
const HINT={"trader":"RARE GOODS    /    THE PRICE IS NOT ALWAYS SCRAP","merchant":"SUPPLIES FOR SCRAP","workshop":"UPGRADES COST 40% LESS HERE",
	"evolve":"ONE PROCEDURE ONLY","armory":"TAKE ONE WEAPON","trial":"TAKE ONE PROTOTYPE","pods":"TAKE ONE MUTATION","cursed":"TAKE ONE AND PAY, OR LEAVE IT SEALED"}
const PROP={"trader":"stall","merchant":"cart","workshop":"bench","evolve":"tank","armory":"rack","trial":"testcrate","pods":"pods","cursed":"chest"}
const STAY={"trader":60.,"merchant":70.,"workshop":60.,"evolve":45.,"armory":30.,"trial":30.,"pods":30.,"cursed":30.}
# One choice empties these.
const ONCE=["evolve","armory","trial","pods","cursed"]
const MODS=["NONE","TOXIN","FROST","FIRE"]

static func make(g,kind,p):
	var st={"kind":kind,"pos":p,"left":STAY[kind],"stock":[],"rolls":0,"salt":g.op.s.heard.size()*31+g.op.s.events*7}
	fill(g,st)
	return st

static func dice(g,st):
	var r=RandomNumberGenerator.new()
	r.seed=g.run_seed*131+g.room*977+g.op.s.map*53+st.salt*7919+st.rolls*17+TITLE.keys().find(st.kind)*4801
	return r

static func offer(t,v,c=0):return {"t":t,"v":v,"c":c,"used":false}

static func pick(r,list,n):
	var pool=list.duplicate()
	var out=[]
	while out.size()<n and pool:out.append(pool.pop_at(r.randi_range(0,pool.size()-1)))
	return out

static func fill(g,st):
	var r=dice(g,st)
	var b=g.op.build
	var single=g.op.Rules.active(g.op.s,g.op.Rules.SINGLE)
	var guns=range(6,g.GUNS.size()).filter(func(i):return i!=g.primary)
	var rare=range(15,g.GUNS.size()).filter(func(i):return i!=g.primary)
	var cut=mini(4,2*b.perk("craft"))
	var list=[]
	match st.kind:
		"trader":
			if not single:list.append(offer("gun",pick(r,rare,1)[0],24-cut))
			for i in pick(r,range(b.LOOT.size()),2):list.append(offer("item",i,13-cut))
			list.append(offer("part",pick(r,[1,2,5,6,8,9,10,11],1)[0],15-cut))
			list.append(offer("shady",pick(r,range(b.LOOT.size()),1)[0],5))
			list.append(offer("call",r.randi_range(0,11),16-cut) if not g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED) else offer("armor",1,9))
			list.append(offer("rerolls",1,12))
		"merchant":
			list=[offer("heal",45,8),offer("tools",2,7),offer("armor",1,9),offer("ammo",1,4)]
			for i in pick(r,range(b.LOOT.size()),2):list.append(offer("item",i,11-cut))
			if g.parts:list.append(offer("sell",0,0))
		"workshop":
			for i in 5:list.append(offer("gear",i))
			list.append(offer("mod",1+(b.s.mod+r.randi_range(0,1))%3,3))
			list.append(offer("swap",0,5))
		"evolve":
			var ready=range(5).filter(func(i):return b.s.gear[i]<4)
			ready.sort_custom(func(x,y):return b.s.gear[x]>b.s.gear[y])
			for i in ready.slice(0,3):list.append(offer("evolve",i,[0,30,22,12][b.s.gear[i]]))
			if g.parts:list.append(offer("rank",0,14))
			list.append(offer("skill",1,0))
		"armory":
			if single:list=[offer("item",0),offer("item",1),offer("item",2)]
			else:
				for i in pick(r,guns,3):list.append(offer("gun",i))
		"trial":
			if not single:list.append(offer("gun",pick(r,rare,1)[0]))
			list.append(offer("mod",1+(b.s.mod+r.randi_range(0,1))%3))
			for i in pick(r,range(b.LOOT.size()),1):list.append(offer("double",i))
		"pods":
			for i in pick(r,[0,1,2,3,5,6,7,8,9,10,11,13,14,15,16],3):list.append(offer("part",i))
		"cursed":
			list=[offer("blood",3),offer("hunted",1),offer("eclipse",pick(r,rare,1)[0] if not single else -1),offer("leave",6)]
	st.stock=list

static func price(g,o):
	if o.t=="gear":return maxi(4,ceili(g.op.build.cost(o.v)*.6))
	return o.c

# Two short lines per offer: what it is, and what it does or demands.
static func text(g,o):
	var b=g.op.build
	match o.t:
		"gun":
			if o.v<0:return ["+12 SCRAP","LIGHTS OUT FOR 40 s"]
			return [g.GUNS[o.v],g.Arms.INFO[o.v]]
		"item":return [b.LOOT[o.v]+"   x%d"%(b.count(o.v)+1),b.detail(g,o.v)]
		"double":return [b.LOOT[o.v]+"   +2",b.detail(g,o.v)]
		"shady":return [b.LOOT[o.v]+"   +2","DRAWS A PACK OF HUNTERS"]
		"part":return [g.PARTS[o.v],g.TRAITS[o.v]]
		"heal":return ["FIELD MEDICINE","+%d HP"%o.v]
		"armor":return ["ARMOR PLATE","+%d ARMOR"%o.v]
		"tools":return ["FIELD TOOLS","+%d TOOLS"%o.v]
		"ammo":return ["AMMUNITION","ALL WEAPONS RELOADED"]
		"call":return ["RADIO CODES",g.op.C.SUPPORT[o.v][0]]
		"rerolls":return ["ROUTE MAPS","+1 REROLL"]
		"sell":return ["SELL LAST PART","+10 SCRAP"]
		"gear":return [b.KIT[o.v]+"   +1","%d / 4"%b.s.gear[o.v]]
		"mod":return ["WEAPON MOD",MODS[o.v]]
		"swap":return ["REBUILD A PASSIVE",b.LOOT[spare(b)]+"    >    ?" if b.s.loot.max() else "NO PASSIVE YET"]
		"evolve":return [b.EVOLVED[o.v],"%s    %d / 4    >    4 / 4"%[b.KIT[o.v],b.s.gear[o.v]]]
		"rank":return ["FUSE A MUTATION",g.PARTS[g.parts[0]]+"    +1" if g.parts else "NO MUTATION YET"]
		"skill","xp":return ["FIELD TRAINING","+1 SKILL POINT"]
		"blood":return ["BLOOD PRICE    /    3 PASSIVES","LOSE HALF YOUR HP AND BLEED"]
		"hunted":return ["MARKED ONE    /    +1 SKILL POINT","THREAT +2 AND ELITES COME"]
		"eclipse":return ["LAST LIGHT    /    "+(g.GUNS[o.v] if o.v>=0 else "+12 SCRAP"),"LIGHTS OUT FOR 40 s"]
		"leave":return ["LEAVE IT SEALED","+%d SCRAP"%o.v]
	return [o.t.to_upper(),""]

# The passive the player owns least of, never one already at a x3 bonus.
static func spare(b):
	var best=-1
	for i in b.s.loot.size():
		if b.s.loot[i]>0 and (best<0 or b.s.loot[i]<b.s.loot[best]):best=i
	return maxi(0,best)

static func allowed(g,o):
	var b=g.op.build
	if o.used or g.scrap<price(g,o):return false
	match o.t:
		"gear":return b.s.gear[o.v]<3 or b.s.gear[o.v]==3 and (g.parts or b.s.loot.max() or b.perk("workshop"))
		"heal":return g.player.health<g.max_health()
		"sell","rank":return not g.parts.is_empty()
		"swap":return b.s.loot.max()>0
		"evolve":return b.s.gear[o.v]<4
		"mod":return b.s.mod!=o.v
		"blood":return g.player.health>24.
	return true

static func take(g,st,i):
	if i<0 or i>=st.stock.size() or not allowed(g,st.stock[i]):return false
	var o=st.stock[i]
	g.scrap-=price(g,o)
	if o.t!="gear":o.used=true
	grant(g,o.t,o.v,st.pos)
	g.sound.play("pickup")
	g.expedition.dirty=true
	if st.kind in ONCE:
		for other in st.stock:other.used=true
		st.left=minf(st.left,1.5)
	return true

static func reroll(g,st):
	var fee=3+2*st.rolls
	if not st.kind in ["trader","merchant"] or g.scrap<fee:return
	g.scrap-=fee
	st.rolls+=1
	fill(g,st)
	g.sound.play("reload")

# Everything an encounter can pay out. `p` is where loose rewards land.
static func grant(g,t,v,p):
	var o=g.op
	var b=o.build
	match t:
		"scrap":g.scrap+=v
		"tools":g.tools+=1 if o.Rules.active(o.s,o.Rules.LIMITED) else v
		"armor":g.armor+=v
		"heal":g.heal(float(v))
		# Older checkpoints may still hold an "xp" reward.
		"skill","xp":b.train(g)
		"item":
			if v<0:b.smart_loot(g)
			else:b.loot(g,v)
		"double":
			for i in 2:b.loot(g,v)
		"shady":
			for i in 2:b.loot(g,v)
			for i in 3:o.threat.send(g,0,[10,13,17][i],"event")
		"part":g.drop(g.resolve(p+Vector2(1.3,1.1),.34),v if v>=0 else g.random_part())
		"gun":
			if v<0 or g.bag.on or o.Rules.active(o.s,o.Rules.SINGLE):g.scrap+=12
			else:
				o.s.switches+=1
				g.primary=v
				g.ammo[v]=g.capacity(v)
				g.switch_gun(v)
				o.discover(g,"weapon",v)
		"ammo":
			for i in g.ammo.size():g.ammo[i]=g.capacity(i)
		"call":
			if o.Rules.active(o.s,o.Rules.ISOLATED):g.scrap+=9
			else:
				o.s.calls+=1
				if v>=0:o.s.support=v
		"rerolls":o.s.rerolls+=v
		"scan":o.s.scan=maxf(o.s.scan,float(v))
		"sample":o.s["finds"]=o.s.get("finds",0)+v
		"gear":
			if v<0:v=b.s.gear.find(b.s.gear.min())
			if b.s.gear[v]<4:
				b.s.gear[v]+=1
				if v==1:g.armor+=1
				if b.s.gear[v]==4:o.discover(g,"evolution",v)
				g.refresh_outfit()
			else:g.scrap+=12
		"evolve":
			b.s.gear[v]=4
			o.discover(g,"evolution",v)
			g.refresh_outfit()
			g.notify_player(b.EVOLVED[v])
		"mod":
			b.s.mod=v if v>0 else 1+b.s.mod%3
			g.refresh_outfit()
		"swap":
			b.s.loot[spare(b)]-=1
			b.smart_loot(g)
		"rank":
			g.ranks[0]=mini(5,g.ranks[0]+1)
			o.s.mutations+=1
		"sell":
			var part=g.parts.pop_back()
			g.ranks.pop_back()
			g.selected=0
			g.scrap+=10
			g.player.equip(g.gun,g.parts)
			g.notify_player(g.PARTS[part]+"    /    +10 SCRAP")
		"blood":
			for i in v:b.smart_loot(g)
			# The bleeding costs 9 HP at most, so the bargain alone never kills.
			g.player.health=maxf(minf(g.player.health,12.),g.player.health*.5)
			o.s.wound=maxf(o.s.wound,3.)
		"hunted":
			b.s.points+=1
			o.s.risk+=2
			for i in 3:o.threat.send(g,2,[11,20,13][i],"hunt")
		"eclipse":
			grant(g,"gun",v,p)
			g.dark_time=maxf(g.dark_time,40.)
		"leave":g.scrap+=v

static func choose(g,a):
	if a=="dealroll":reroll(g,g.op.director.counter)
	elif a.begins_with("deal_"):
		if take(g,g.op.director.counter,int(a.trim_prefix("deal_"))) and g.op.director.counter.kind in ONCE:g.op.panel(g,"play")
	else:return false
	return true

# Which picture stands for a kind of goods.
static func picture(o):
	match o.t:
		"gun","eclipse":return ["gun",o.v] if o.v>=0 else ["items",16]
		"item","double","shady":return ["items",o.v]
		"part":return ["grafts",o.v]
		"heal":return ["items",3]
		"armor":return ["items",12]
		"tools":return ["grafts",20]
		"ammo":return ["items",1]
		"call","rerolls":return ["items",17]
		"gear","evolve":return ["items",[0,4,13,17,16][o.v]]
		"mod":return ["items",[0,19,10,9][clampi(o.v,0,3)]]
		"swap":return ["items",26]
		"rank":return ["grafts",19]
		"skill","xp":return ["items",25]
		"blood":return ["items",28]
		"hunted":return ["items",32]
	return ["items",14]

static func render(h,st,c,desk):
	var g=h.game
	if st.is_empty():return
	Post.purse(h,c,[["clock","%d s"%ceili(st.left)],["scrap",g.scrap]])
	Post.paper(h,c+Vector2(-526,-236),1052,42,false)
	h.fit(HINT[st.kind],c+Vector2(0,-215),1010,20,Post.PEN,.5,0)
	var n=st.stock.size()
	var rows=maxi(1,ceili(n/2.))
	var high=minf(130.,(408.-rows*8.)/rows)
	Post.wood(h,c+Vector2(-522,-178),1044,rows*(high+8)+8,rows)
	for i in n:
		var o=st.stock[i]
		var p=c+Vector2(-514+(i%2)*518,-170+(i/2)*(high+8))
		var open=allowed(g,o)
		var row=text(g,o)
		var cost=price(g,o)
		var tint=Post.slab(h,p,510,high,"deal_%d"%i,false,false,not open)
		var edge=high-18.
		h.rect(p+Vector2(9,9),edge,edge,"0f0d0c")
		var art=picture(o)
		var at=p+Vector2(9,9)+Vector2.ONE*edge*.5
		if art[0]=="gun":h.weapon_art(at,art[1],(edge-6)/132.)
		elif art[0]=="grafts":h.part(at,art[1],edge-4)
		else:Post.Gallery.tile(h,"items",art[1],p+Vector2(10,10),Vector2.ONE*(edge-2))
		if not open:h.rect(p+Vector2(9,9),edge,edge,Color(.05,.045,.04,.6))
		var x=edge+24.
		var side=130.
		h.fit(h.caps(row[0].replace("    /    "," • ")),p+Vector2(x,high*.5-15),510-x-side,22,tint,0,0)
		Post.words(h,row[1],p+Vector2(x,high*.5+13),510-x-side,17,"cfe39b" if open else "a89c88",2 if high>96 else 1)
		if o.used:h.stamp(p+Vector2(446,high*.5-2),Post.w(h,"SOLD","HẾT"),"e06a50",22,-.12)
		elif cost>0:Post.chip(h,p+Vector2(496,high*.5-1),cost,"scrap",g.scrap)
		else:h.fit("FREE",p+Vector2(492,high*.5-1),110,21,h.LIME if open else "a89c88",1,0)
	if st.kind in ["trader","merchant"]:
		var p=c+Vector2(186,254)
		Post.slab(h,p,340,54,"dealroll")
		h.fit(h.caps("NEW STOCK"),p+Vector2(20,26),210,21,h.PAPER,0,0)
		Post.chip(h,p+Vector2(326,26),3+2*st.rolls,"scrap",g.scrap)
