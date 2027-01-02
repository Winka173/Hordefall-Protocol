extends RefCounted
const Road=preload("res://old/district.gd")
const F=preload("res://old/fixtures.gd")
const STATES=["FRIENDLY","CONTESTED","HOSTILE","OVERRUN","NEUTRAL","HAZARDOUS","SECURED"]
const COLORS=["8bcada","efaf43","d56850","ea4236","999686","c2cd45","7fd88d"]
const REWARDS=["WEAPON KIT","ARMOR","MEDICAL KIT","SUPPLIES","UPGRADE","MUTATION","INTEL","SUPPORT"]
enum {FRIENDLY,CONTESTED,HOSTILE,OVERRUN,NEUTRAL,HAZARDOUS,SECURED}
var grid=preload("res://old/grid.gd").new()
var lots=preload("res://old/lots.gd").new()
var elements=preload("res://old/elements.gd").new()
var perils=preload("res://old/perils.gd").new()
var annex
var sprinklers=[]
var bypass
var sites=[]
var objects=[]
var sectors=[]
var interval=0.

func sector(p):
	var nearest=INF
	var match_id=-1
	for i in sectors.size():
		var d=sectors[i].p.distance_squared_to(p)
		if d<nearest:
			nearest=d
			match_id=i
	return match_id

func add_sector(p):
	sectors.append({"p":p,"state":NEUTRAL,"friend":0,"foe":0,"danger":false,"secured":false})

func make(g,saved={}):
	sprinklers=saved.get("sprinklers",[]).duplicate()
	for p in sprinklers:water(g,p)
	grid.setup(g,saved.get("grid",{}))
	bypass=g.arena.detour
	annex=g.arena.annex
	if g.arena.layout_version>=4:bypass.enter(g,saved.get("bypass",{}))
	sites.clear()
	objects.clear()
	sectors.clear()
	if g.op.s.version<3:
		elements.setup(g,{},false)
		return
	var area=g.arena.area
	for p in (area.plan.DISTRICTS.map(func(d):return Vector2(d.at[0],d.at[1])) if area else [-13,0,13].map(func(x):return Road.street(x,0))):add_sector(p)
	var plans=g.op.Routes.sites(g.run_seed,g.room,g.op.s.map)
	for i in plans.size():
		var side=1 if i%2 else -1
		var along=1 if i%4>=2 else -1
		var x=(29.1+12.*(i/4))*along
		var yaw=-Road.FORWARD.angle()+(PI if side>0 else 0.)
		var id=plans[i][0]
		var aux=plans[i][1]
		var p=Road.street(x,side*7.22)
		var right=Road.FORWARD.normalized()*along
		var ahead=Road.street(0.,-side)
		if area:
			p=area.works[i][0]
			yaw=area.works[i][1]
			right=Vector2(cos(yaw),-sin(yaw))*along
			ahead=Vector2(sin(yaw),cos(yaw))
		add_sector(p)
		var data={"id":id,"on":false,"done":false,"seen":false,"alert":false,"cool":0.,"hp":[],"aux":aux,"spill":false}
		if saved:data=saved.sites[i].duplicate(true)
		var site={"p":p,"ahead":ahead,"s":data,"slots":[],"ring":null,"light":null}
		sites.append(site)
		var plan=F.PLANS[data.id]
		for slot in 3:
			if slot==1 and not plan[1]:continue
			var kind=[plan[0],6,data.aux][slot]
			var at=Road.street(x+along*[0.,-2.62,2.79][slot],side*(7.22 if slot==0 else 6.86)) if not area else p+right*[0.,-2.62,2.79][slot]+ahead*(0. if slot==0 else .36)
			var wall=[at,yaw,F.size(kind)]
			var hp=F.DATA[F.MAT[kind]][0]
			if not saved:data.hp.append(hp)
			var obj={"site":i,"index":site.slots.size(),"slot":slot,"kind":kind,"pos":at,"wall":wall,"node":null,"max":hp}
			site.slots.append(obj)
			objects.append(obj)
			if alive(obj):
				obj.node=F.model(g.level,kind)
				obj.node.rotation.y=yaw
				obj.node.position=g.surface(at)
				g.arena.walls.append(wall)
				if F.vehicle(kind):
					wall[1]+=PI*.5
					wall[2]=Vector2(wall[2].y,wall[2].x)
					obj["target"]=g.arena.wreckage.register(g.arena,g.arena.walls.size()-1,[obj.node],"car",hp,F.tint(kind),at)
			elif kind in range(12,18):water(g,at)
		if data.spill:site["toxic"]=g.disc(site.slots.back().pos,2.5,"b6db41",.24,"pool")
		indicate(g,site)
	lots.setup(g,saved.get("lots",[]))
	perils.enter(g,saved)
	if annex:annex.enter(g,saved.get("annex",{}))
	elements.setup(g,saved.get("elements",{}),saved.is_empty())
	g.reroute()
	g.origin=Vector2i(99,99)
	if saved:
		for i in sectors.size():sectors[i].secured=saved.secured[i]
	assess(g)

func pack():
	return {"elements":elements.pack(),"annex":annex.pack() if annex else {},"lots":lots.pack(),"grid":grid.pack(),"sprinklers":sprinklers.duplicate(),"bypass":bypass.s.duplicate(true) if bypass else {},"sites":sites.map(func(a):return a.s.duplicate(true)),"secured":sectors.map(func(a):return a.secured)}

func alive(o):
	if o.has("target"):return o.target.intact
	return sites[o.site].s.hp[o.index]>0

func indicate(g,a):
	for node in [a.ring,a.light]:
		if is_instance_valid(node):node.queue_free()
	var s=a.s
	var power=F.PLANS[s.id][1]
	if s.on and power and alive(a.slots[0]):
		a.light=g.fx_field.marker(g,a.p,"ffe09c",2.35)
	if s.done or not alive(a.slots[0]):return
	var locked=power and not s.on
	var target=a.slots[1] if locked else a.slots[0]
	if not alive(target):return
	a.ring=g.disc(target.pos,1.04,"ffd05a" if locked else ("ef6241" if s.id in [11,12,13] else "a8e35e"),.115)

func water(g,p):
	g.fx_field.wet.append(p)
	g.fx_field.extinguish(p,3.5)
	g.disc(p,3.45,"6196ac",.3,"pool")

func shot(g,p,dir,damage):
	var boards=lots.shot(g,p,dir,damage)
	if boards:return boards
	if elements.shot(p,dir,damage):return "plate"
	for o in objects:
		if not o.has("target") and alive(o) and g.arena.wreckage.distance_to_wall(p+dir*.004,o.wall)<.023:
			if g.gun==18 and F.DATA[F.MAT[o.kind]][4]:g.chain(p,27,3)
			if F.MAT[o.kind]==10 and (g.gun==24 or g.power(13) or g.op.build.s.mod==1):
				damage*=1.5
				for z in g.enemies:
					if g.flat(z).distance_to(o.pos)<2.4:z.poison=maxf(z.poison,1.28)
			hit(g,o,damage,dir,false)
			return "plate"
	return ""

func pressure(g,p,r,damage):
	lots.pressure(g,p,r,damage)
	elements.pressure(p,r,damage)
	g.op.auxiliary.pressure(g,p,r,damage)
	if annex:annex.pressure(g,p,r,damage)
	for o in objects:
		if o.has("target") or not alive(o):continue
		var d=g.arena.wreckage.distance_to_wall(p,o.wall)
		if d<r:hit(g,o,damage*(1.-.74*d/r),p.direction_to(o.pos),true)

func hit(g,o,amount,dir,blast):
	if not alive(o):return
	var a=sites[o.site]
	var s=a.s
	var id=o.kind
	var mat=F.DATA[F.MAT[id]]
	s.hp[o.index]=maxf(0.,s.hp[o.index]-maxf(1.,amount*mat[2] if blast else amount-mat[1]))
	if o.slot==1 and s.on and s.hp[o.index]<o.max*.5:
		s.on=false
		indicate(g,a)
	if alive(o):return
	var p=o.pos
	o.node.queue_free()
	g.arena.walls.erase(o.wall)
	g.reroute()
	g.origin=Vector2i(99,99)
	g.arena.wreckage.scatter(g,g.surface(p),dir,"prop",F.tint(id),9)
	g.stain(p,1.41,"473c35",29.)
	if o.slot==0 and s.id in [11,12,13]:complete(g,a)
	if o.slot!=2:s.on=false
	if o.slot!=2:indicate(g,a)
	if id<6 or id==41:
		g.fx_field.fire(g,p,13.)
		g.detonate(p,3.6,145,true,F.NAMES[id].to_upper())
	elif id<12:g.chain(p,49,4)
	elif id<18:water(g,p)
	elif id<24 or id==54:
		if id==21:
			for z in g.enemies:
				if g.flat(z).distance_to(p)<4.:z.frozen=2.
		elif o.slot==2:
			s.spill=true
			a["toxic"]=g.disc(p,2.5,"b6db41",.24,"pool")
	elif blast and mat[3]:g.fx_field.fire(g,p,9.)
	elif id>=52:g.op.threat.send(g,0,38)
	elements.fixture(id,p,dir)
	g.expedition.dirty=true

func interact(g,item):
	if item.index>=sites.size() or g.convoy.driving:return
	var a=sites[item.index]
	var s=a.s
	var o=a.slots[item.slot]
	if not alive(o) or g.flat(g.player).distance_to(o.pos)>2.1:return
	if o.slot==1:
		if not alive(a.slots[0]):return
		s.on=not s.on
		if s.on and s.hp[1]<o.max*.5:s.hp[1]=o.max
		indicate(g,a)
		g.story.say(g,"LOCAL POWER  /  "+("ON" if s.on else "OFF"))
		g.expedition.dirty=true
	elif not s.done and (not F.PLANS[s.id][1] or s.on) and s.id not in [11,12,13]:complete(g,a)

func complete(g,a):
	var s=a.s
	if s.done:return
	s.done=true
	sectors[sector(a.p)].secured=true
	var reward=F.PLANS[s.id][3]
	match reward:
		0:
			g.op.build.loot(g,0)
			g.ammo[g.gun]=g.capacity(g.gun)
		1:g.armor+=1
		2:g.heal(42.)
		3:
			g.tools+=1
			g.scrap+=9
		4:g.op.build.smart_loot(g)
		5:g.drop(a.p+a.ahead*1.32,g.random_part())
		6:
			g.op.s.scan=24.
			g.scrap+=8
		7:
			if g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):g.scrap+=15
			else:g.op.s.calls+=1
	indicate(g,a)
	g.story.say(g,F.SITES[s.id].to_upper()+"  /  "+REWARDS[reward])
	g.expedition.dirty=true

static func state_for(friendly,hostile,hazard,secured):
	if hazard:return HAZARDOUS
	if hostile>=maxi(5,3*friendly):return OVERRUN
	if hostile:return CONTESTED if friendly else HOSTILE
	if secured:return SECURED
	return FRIENDLY if friendly else NEUTRAL

func assess(g):
	for v in sectors:
		v.friend=0
		v.foe=0
		v.danger=false
	for z in g.enemies:sectors[sector(g.flat(z))].foe+=1
	for u in g.op.team.units:sectors[sector(g.flat(u.node))].friend+=1
	if g.op.military.s and is_instance_valid(g.op.military.body):sectors[sector(g.flat(g.op.military.body))].friend+=2
	for f in g.fx_field.fires:sectors[sector(f[0])].danger=true
	for a in sites:
		if a.s.spill:sectors[sector(a.p)].danger=true
	for lot in lots.list:
		if lot.state==lots.CONTAMINATED and not lot.s.done:sectors[sector(lot.p)].danger=true
	for v in sectors:v.state=state_for(v.friend,v.foe,v.danger,v.secured)

func tick(g,dt):
	if sites.is_empty():return
	if bypass.active:bypass.tick(g,dt)
	grid.tick(g,dt)
	lots.tick(g,dt)
	perils.tick(g,dt)
	if annex:annex.tick(g,dt)
	interval-=dt
	var pulse=interval<=0.
	if pulse:
		interval=.52
		assess(g)
	var p=g.flat(g.player)
	var closest=2.
	var candidate=null
	for i in sites.size():
		var a=sites[i]
		var s=a.s
		if is_instance_valid(a.ring) and not alive(a.slots[0]):a.ring.visible=false
		var plan=F.PLANS[s.id]
		var dist=p.distance_to(a.p)
		if dist<8. and not s.seen:
			s.seen=true
			g.op.discover(g,"sites",s.id)
			g.notify_player(F.SITES[s.id].to_upper())
		if not s.alert and not s.done and dist<6. and plan[4]:
			s.alert=true
			for j in plan[4]:g.op.threat.send(g,1,38 if j else 29)
		if pulse:react(g,a)
		if pulse and s.spill:
			var point=a.slots.back().pos
			if g.fx_field.wet.any(func(w):return point.distance_to(w)<3.5):
				s.spill=false
				a.toxic.queue_free()
			elif g.fx_field.fires.any(func(f):return point.distance_to(f[0])<2.5):
				g.fx_field.reactions.combust(g,a,point)
			else:
				if p.distance_to(point)<2.5:g.injure(4,"TOXIN",point)
				for z in g.enemies.duplicate():
					if g.flat(z).distance_to(point)<2.5:g.damage(z,11,point.direction_to(g.flat(z)),false,false,"TOXIN")
		s.cool-=dt
		if s.on and s.cool<=0 and alive(a.slots[0]):
			s.cool=2.3
			g.op.threat.noise(a.p,"power",7.,1.3,1.3)
			var device=a.slots.back()
			if alive(device) and device.kind in [8,9,10]:
				g.chain(device.pos,32,3)
			elif s.id in [5,8,19,22]:g.chain(a.p,27,2)
			if s.id==18 and dist<4.:g.heal(2.)
			if s.id==23 and dist<5.:g.op.s.scan=maxf(g.op.s.scan,3.)
		if dist>5. or g.story.near or g.convoy.driving:continue
		for o in a.slots:
			if o.slot==2 or not alive(o):continue
			var d=p.distance_to(o.pos)
			if d>=closest:continue
			var label=""
			if o.slot==1 and not alive(a.slots[0]):continue
			if o.slot==1:label="POWER OFF" if s.on else ("REPAIR GENERATOR" if s.hp[1]<o.max*.5 else "POWER ON")
			elif s.done or s.id in [11,12,13] or plan[1] and not s.on:continue
			else:label=F.SITES[s.id].to_upper()
			closest=d
			candidate={"index":i,"slot":o.index,"kind":"fixture","pos":o.pos,"label":label}
	if candidate:g.story.near=candidate

# Select an optional job using current pressure, without touching the
# layout stream or making the main extraction depend on a sector.
func next_event(g):
	var pool=[16,39,28,67,29,30,73,20,65]
	if sectors.any(func(v):return v.state in [CONTESTED,OVERRUN]):
		pool.append_array([9,39,0,40])
		if not g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):pool.append_array([3,5,76])
	if sectors.any(func(v):return v.state==HAZARDOUS):pool.append_array([56,57,63])
	if sites.any(func(a):return a.slots.size()==3 and alive(a.slots[1]) and not a.s.on):
		pool.append_array([55,72])
	if g.player.health<60:pool.append_array([16,23,46,68])
	if g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):pool.erase(73)
	if g.bag.on:pool.append_array(preload("res://old/variety.gd").calls(g))
	g.op.s.chain=g.op.director.plain(g,g.op.s.chain)
	if g.op.s.chain:return g.op.s.chain.pop_front()
	var stand_in=replacement(g)
	if stand_in>=0 and g.op.director.plain(g,[stand_in]):
		g.op.s.heard.append(stand_in)
		return stand_in
	pool=g.op.tactics.calls(g.op,g.op.director.plain(g,pool))
	var id=pool[g.op.rng.randi_range(0,pool.size()-1)]
	g.op.s.heard.append(id)
	return id

# Endless never rebuilds what was lost. A travelling service takes its place.
func replacement(g):
	if not g.op.s.endless or sites.is_empty() or g.op.rng.randf()>.5:return -1
	var options=[]
	for a in sites:
		if alive(a.slots[0]) or a.s.id in [11,12,13]:continue
		match a.s.id:
			4,5:options.append(47)
			2,18:options.append(5)
			9,22:options.append(3)
			10:options.append(69)
	if sites.all(func(a):return a.s.done or not alive(a.slots[0])):options.append(23)
	var recent=g.op.s.heard.slice(-3)
	options=options.filter(func(id):return id not in recent)
	return options[g.op.rng.randi_range(0,options.size()-1)] if options else -1

func restore_local(g,p):
	var nearest=null
	var d=INF
	for a in sites:
		if a.slots.size()!=3 or a.s.on or not alive(a.slots[0]) or not alive(a.slots[1]):continue
		if p.distance_squared_to(a.p)<d:
			nearest=a
			d=p.distance_squared_to(a.p)
	if nearest==null:return false
	nearest.s.hp[1]=nearest.slots[1].max
	nearest.s.on=true
	nearest.s.seen=true
	indicate(g,nearest)
	g.op.s.scan=maxf(g.op.s.scan,12.)
	return true

func consequence(g,j):
	if j.status=="success":
		if sectors:sectors[sector(j.pos)].secured=true
		if j.id in [6,54,55,60,72] and restore_local(g,j.pos):g.notify_player("GRID ONLINE")
		if j.id==73 and not g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):
			g.op.s.calls+=1
			g.op.s.support=4
		if j.id in [57,63]:
			for a in sites:
				if a.s.spill:
					a.s.spill=false
					a.toxic.queue_free()
	elif j.status in ["failed","partial"] and j.kind==g.op.director.ESCORT:
		g.drop(g.resolve(j.pos,.47),4)

func react(g,a):
	var o=a.slots.back()
	if not alive(o) or o.has("target"):return
	var p=o.pos
	if o.kind==4:
		if g.enemies.any(func(z):return g.flat(z).distance_squared_to(p)<2.25):
			hit(g,o,220,Vector2.UP,true)
	elif o.kind==17 and g.fx_field.fires.any(func(f):return f[0].distance_to(p)<3.8):
		hit(g,o,180,Vector2.UP,false)
	elif F.DATA[F.MAT[o.kind]][3] and g.fx_field.fires.any(func(f):return f[0].distance_to(p)<1.8):
		hit(g,o,17,Vector2.UP,false)
	elif a.s.on and o.kind in [36,37,38,39,40,41]:
		for z in g.enemies.duplicate():
			var d=g.flat(z).distance_to(p)
			if d>3.3:continue
			match o.kind:
				36:z.knock=Road.street(6.,0)
				37:z.knock=g.flat(z).direction_to(p)*9.
				38,39:
					if d<2.:g.damage(z,38,p.direction_to(g.flat(z)),false,true,"PRESS")
				40:z.knock=p.direction_to(g.flat(z))*11.
				41:g.fx_field.fire(g,p.lerp(g.flat(z),.78),3.)
