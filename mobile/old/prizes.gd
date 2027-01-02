extends RefCounted
# A reason to walk to the far districts. One thing worth the way lies at least
# 70 m from the start, sometimes a second one elsewhere. It is known by what
# stands over it: a parachute on a pole, a smoking wreck, a lamp that sweeps the
# dark, birds, a balloon, a banner. Smoke, birds, leaflets or the beam of the lamp
# also pass through the picture from its direction. No arrow and no word.
# What it holds is taken out of what the region gives anyway (bag.gd), so a run
# is not richer: the player has it before the wave and may choose. Whoever stays
# away gets the plain piece when the Alpha is down.
# haunt.gd calls this. Saved in op.s.prize.
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Marks=preload("res://old/ground_marks.gd")
const Props=preload("res://old/encounter_props.gd")
const Heli=preload("res://old/heli_model.gd")
const Rags=preload("res://old/rags.gd")
const Tactics=preload("res://old/tactics.gd")
const Horde=preload("res://old/horde.gd")
const SMOKE=preload("res://old/prize_smoke.gdshader")
const CLOTH=preload("res://old/prize_cloth.gdshader")
const FIELD=preload("res://old/fire_noise.png")
const FAR=70.        # metres from the start, and between two prizes
const ROOM=3.4       # radius of the ground it needs
const NEAR=34.       # the goods are laid out
const WATCH=31.      # the guards take their places
const LEAVE=48.
const DEN=1100       # guards of prize 0, 1 share this den, see haunt.gd
const GUARDS=[4,5,5,6]
const TOUGH=[1,20,21,22]
const SECOND=[0.,.5,.6,.7]
# sign, who guards it, colour of the sign. The run takes one of the two first.
# den: asleep around it. feast: bent over the last one who came. holder: one big
# body in front. powder: asleep beside drums.
const TABLE={
	0:[["balloon","feast","d9632f"],["chute","den","d9632f"]],
	1:[["chute","feast","d9632f"],["heli","holder","2b2826"]],
	2:[["heli","feast","2b2826"],["beacon","den","ff4a34"]],
	3:[["balloon","den","c9414f"],["flag","holder","c9414f"]],
	4:[["flag","feast","d2a03a"],["balloon","den","3f7fa6"]],
	5:[["beacon","holder","ffd9a0"],["flag","den","c25a2c"]],
	6:[["beacon","powder","ff9a3c"],["crows","feast",""]],
	7:[["balloon","powder","c9414f"],["heli","den","2b2826"]],
	8:[["beacon","den","7fe0c8"],["chute","holder","d9632f"]],
	9:[["beacon","holder","ffd9a0"],["crows","feast",""]],
	10:[["flag","den","d2a03a"],["crows","feast",""]],
	11:[["chute","holder","d9632f"],["beacon","den","ffd9a0"]],
	12:[["chute","feast","d9632f"],["crows","den",""]],
	13:[["crows","feast",""],["balloon","holder","d9d2bd"]],
	14:[["heli","den","2b2826"],["crows","feast",""]],
	15:[["beacon","powder","ff9a3c"],["flag","holder","c25a2c"]],
	16:[["chute","den","d9632f"],["beacon","feast","ff4a34"]],
	17:[["crows","feast",""],["heli","holder","2b2826"]],
	18:[["beacon","den","ff4a34"],["balloon","feast","d9d2bd"]],
	19:[["flag","holder","7f8f4a"],["heli","powder","2b2826"]],
	20:[["heli","den","2b2826"],["beacon","holder","ff4a34"]],
	21:[["balloon","den","d9d2bd"],["beacon","feast","b9ff6a"]],
	22:[["heli","feast","2b2826"],["crows","den",""]],
	23:[["balloon","holder","d9632f"],["chute","den","4f8fae"]],
	24:[["flag","powder","c25a2c"],["chute","holder","d9632f"]],
	25:[["beacon","den","ff4a34"],["beacon","holder","ffd9a0"]],
	26:[["flag","den","d2b83a"],["heli","feast","2b2826"]],
	27:[["chute","holder","d9632f"],["beacon","powder","ff4a34"]],
	28:[["crows","den",""],["heli","feast","2b2826"]],
	29:[["heli","powder","2b2826"],["chute","den","d9632f"]],
	30:[["balloon","feast","c9414f"],["crows","den",""]],
	31:[["chute","den","4f8fae"],["flag","feast","c9414f"]],
	32:[["flag","holder","8c3a5a"],["crows","feast",""]]}
# What one hears of it, faint and from its side: sound, volume, pitch.
const VOICE={"chute":["far_monitor",-17.,1.1],"heli":["far_metal",-16.,.9],"beacon":["far_horn",-19.,1.1],"crows":["crow",-14.,1.],"balloon":["far_tannoy",-18.,1.1],"flag":["sign_creak",-11.,.8]}
# The scripted tests keep the plain region unless they ask for more.
static var always=false
var rng=RandomNumberGenerator.new()
var looks={}         # by number: nodes and what moves
var clock=0.
var word=0.
var turn=0

func setup(g):
	rng.seed=g.run_seed*53+g.room*419+23
	looks={}
	clock=0.
	word=6.
	turn=0

static func on(g):return g.arena.area!=null and TABLE.has(g.arena.region) and (always or not g.preview or OS.has_environment("QA_PRIZES"))

func book(g):
	var s=g.op.s
	if s.has("prize") and s.prize.room==g.room and s.prize.map==s.map:return s.prize
	# Saves from before this file stay as they were dealt until the next region.
	s.prize={"room":g.room,"map":s.map,"list":[]}
	if g.expedition.explored<4. and g.expedition.phase==0:deal(g,s.prize)
	return s.prize

# ---------------------------------------------------------------- dealing
func deal(g,b):
	var signs=TABLE[g.arena.region].duplicate()
	if rng.randf()<.5:signs.reverse()
	var goods=take(g)
	var at=place(g,[])
	if at==null:
		give_back(g,goods)
		return
	if goods.is_empty() and salvage(g)<1:return
	b.list.append(row(at,signs[0],goods,scrap_from(g,1)))
	if rng.randf()>=SECOND[clampi(g.room,0,3)] or salvage(g)<2:return
	at=place(g,[at.p])
	if at:b.list.append(row(at,signs[1],{},scrap_from(g,2)))

static func row(at,look,goods,scrap):
	return {"p":at.p,"yaw":at.yaw,"sign":look[0],"guard":look[1],"tint":look[2],"pick":goods.get("pick",[]),"owed":goods.get("owed",[]),"scrap":scrap,"group":0,"woken":false,"left":-1,"safe":false,"taken":false}

# The rarest thing the region still has to give, and a second one to choose from.
func take(g):
	var s=g.bag.s
	for r in s.plan:
		if r[0]!="horde":continue
		s.plan.erase(r)
		var id=r[2]
		# As rare as the first, for another place on the gun.
		var all=g.bag.ITEMS
		var pair=range(all.size()).filter(func(i):return i!=id and all[i][2]==all[id][2] and all[i][0] in ["form","grip"])
		var other=pair.filter(func(i):return all[i][0]!=all[id][0] and i not in s.found)
		if not other:other=pair
		return {"pick":[["item",id,1],["item",other[rng.randi_range(0,other.size()-1)],1]],"owed":["plan",r]}
	for i in s.house.size():
		var r=s.house[i]
		if r[0]!="gear":continue
		if r[1]==2 and s.pack>0 or r[1]<2 and g.op.build.s.gear[r[1]+1]>=r[2]:continue
		s.house[i]=["sold"]
		return {"pick":[["gear",2,1],["gear",2,2]] if r[1]==2 else [["gear",0,r[2]],["gear",1,r[2]]],"owed":["house",r]}
	return {}

func give_back(g,goods):
	if goods.is_empty():return
	var s=g.bag.s
	if goods.owed[0]=="plan":s.plan.append(goods.owed[1])
	else:s.house[s.house.find(["sold"])]=goods.owed[1]

func loose(g):return g.story.spots.filter(func(v):return v.kind=="salvage" and not v.done and not v.has("address"))
func salvage(g):return loose(g).size()

# Scrap is moved here from boxes that lie elsewhere, the farthest ones first.
func scrap_from(g,n):
	var out=0
	var me=g.flat(g.player)
	for k in n:
		var list=loose(g)
		if list.is_empty():break
		list.sort_custom(func(a,b):return a.pos.distance_squared_to(me)>b.pos.distance_squared_to(me))
		list[0].done=true
		g.story.collected.append(g.story.spots.find(list[0]))
		if is_instance_valid(list[0].node):list[0].node.visible=false
		out+=12
	return out

# ---------------------------------------------------------------- where
# Open ground in a district away from the start, off the road but in reach of it.
func place(g,taken):
	var area=g.arena.area
	if g.walkable.is_empty():g.rebuild_navigation()
	if g.stale or g.mending:g.patch_navigation()
	var from=area.start_point()
	var home=area.district(from)
	var busy=keep_off(g)
	var list=area.quarters.filter(func(q):return not is_same(q[0],home) and q[1].size()>2)
	for r in [ROOM,2.9]:
		var found=[]
		for k in 900:
			var q=list[rng.randi_range(0,list.size()-1)]
			var p=q[2].position+Vector2(rng.randf(),rng.randf())*q[2].size
			var far=p.distance_to(from)
			# Neither next door nor at the end of the world.
			if far<FAR or far>(165. if r==ROOM else 260.) or taken.any(func(v):return v.distance_to(p)<FAR):continue
			var gap=area.road_gap(p)
			if gap<r+.4 or gap>26. or not Geometry2D.is_point_in_polygon(p,q[1]) or not area.inside(p) or area.room(p)<r+1.4:continue
			if busy.any(func(v):return v[0].distance_squared_to(p)<v[1]*v[1]) or not clear(g,p,r):continue
			found.append([absf(far-105.)+rng.randf()*46.,p])
			if found.size()>=5:break
		found.sort_custom(func(a,b):return a[0]<b[0])
		for v in found:
			if not linked(g,v[1]):continue
			var way=v[1].direction_to(area.near_road(v[1]).p)
			# Its face to the road, but never turned away from the camera.
			return {"p":v[1],"yaw":clampf(atan2(way.x,way.y),-.75,.75)}
	return null

# Ground that belongs to others: what one walks to, where the dead come from.
func keep_off(g):
	var area=g.arena.area
	var out=[]
	for v in g.story.spots:out.append([v.pos,6.4])
	for v in g.expedition.evac.sites:out.append([v,20.])
	for v in area.mouths():out.append([v,11.])
	for v in area.posts:out.append([v,11.])
	for v in area.works:out.append([v[0],8.5])
	for v in area.shut:out.append([v,8.])
	for l in g.op.front.lots.list:out.append([l.porch,7.5])
	for v in g.arena.fixtures:out.append([v[1],3.3])
	out.append([Vector2(area.plan.MARK[0],area.plan.MARK[1]),15.])
	for j in g.op.director.jobs:if j.get("pos")!=null:out.append([j.pos,12.])
	for v in g.bag.s.ground:out.append([v.pos,6.4])
	if g.convoy.vehicle:out.append([g.convoy.vehicle.pos,7.])
	# The big moment of the region, when it has one.
	var piece=g.arena.get("setpiece")
	if piece and piece.get("play") and piece.at!=Vector2.INF:out.append([piece.at,19.])
	return out

func clear(g,p,r):
	var h=g.arena.terrain.height(p)
	if h<-.4:return false
	for reach in [r,r*.66,1.1]:
		for i in 10:
			var q=p+Vector2.from_angle(i*TAU/10.+reach)*reach
			if absf(g.arena.terrain.height(q)-h)>.32 or not g.walkable.has(g.nav_cell(q)) or not g.resolve(q,.4).is_equal_approx(q):return false
	return not g.arena.barrels.any(func(v):return v[0].distance_to(p)<r+1.)

# A way to the nearest wide road on foot.
func linked(g,p):
	var road=g.arena.area.near_road(p,2.4)
	if road.gap==INF:return false
	var q=g.resolve(road.p,.5)
	return g.lead(q,p).has(g.nav_cell(q))

static func at(r,x,z):return r.p+Vector2(x,z).rotated(-r.yaw)

# ---------------------------------------------------------------- a few times a second
func look(g):
	if not on(g):return
	var b=book(g)
	var me=g.flat(g.player)
	for i in b.list.size():
		var r=b.list[i]
		if not looks.has(i):looks[i]=raise(g,r)
		var d=me.distance_to(r.p)
		if not r.taken:
			hold(g,i,r,d)
			goods(g,r,d,me)
			if g.expedition.rewarded and not r.taken:late(g,r,me)
		elif looks[i].get("live",false):quiet(g,looks[i],r)

func goods(g,r,d,me):
	if not r.pick:
		if me.distance_to(at(r,0.,1.))<2.2 and not g.convoy.driving:claim(g,r)
		return
	if not r.group:
		if d>NEAR:return
		g.bag.s.serial+=1
		r.group=g.bag.s.serial
		for k in r.pick.size():
			var v=r.pick[k]
			g.bag.lay(g,{"kind":v[0],"id":v[1],"rank":v[2],"pos":at(r,(k-(r.pick.size()-1)*.5)*1.8,1.35),"set":r.group})
	elif not g.bag.s.ground.any(func(v):return v.get("set",0)==r.group):claim(g,r)

func claim(g,r):
	r.taken=true
	var c=at(r,0.,1.5)
	var n=r.scrap/6
	for k in n:g.bag.spill(g,c+Vector2.from_angle(k*2.4)*.8,"scrap",0,6)
	if not r.pick:g.bag.spill(g,c+Vector2(0,.5),"med")
	g.expedition.dirty=true

# The Alpha is down and nobody went there: what the region owed is paid plainly.
func late(g,r,me):
	r.taken=true
	if r.group:
		for v in g.bag.s.ground.duplicate():if v.get("set",0)==r.group:g.bag.remove(v)
	if r.owed:
		var v=r.owed[1]
		if r.owed[0]=="plan":g.bag.spill(g,me+Vector2(1.2,.4),"item",v[2])
		else:g.bag.spill(g,me+Vector2(1.2,.4),"gear",v[1],v[2])

# ---------------------------------------------------------------- the guards
func hold(g,i,r,d):
	var calm=g.expedition.phase<=2
	if r.woken:
		var haunt=g.feel.haunt
		var mine=g.enemies.filter(func(z):return z.health>0 and z.get_meta("den",-1)==DEN+i)
		if mine.is_empty():
			r.safe=true
			r.woken=false
		else:
			r.left=mine.size()
			if mine.all(func(z):return haunt.asleep(z)) and d>(LEAVE if calm else 20.):
				for z in mine:haunt.gone(g,z)
				r.woken=false
		return
	if r.safe or not calm or d>WATCH or Horde.seen(g,r.p):return
	var pool=Tactics.LOCALS[Tactics.HABITAT[g.op.s.map]][0]
	var many=GUARDS[clampi(g.room,0,3)]
	if r.guard=="holder":many=3
	if r.left>=0:many=mini(many,r.left)
	var made=0
	for k in many:
		var big=r.guard=="holder" and k==0 and r.left!=1
		var habit="doze"
		var p
		var face=r.p
		match r.guard:
			"feast":
				face=at(r,0.,2.7)
				p=face+Vector2.from_angle(k*TAU/many+.3)*1.38
				habit="eat"
			"holder":
				p=at(r,0.,2.5) if big else at(r,-2.3 if k==1 else 2.4,1.9)
				if big:habit="stand"
			"powder":p=at(r,[-2.5,2.6,-1.4,1.5,-2.9,2.9][k],[1.1,.8,2.6,2.7,-.3,-.6][k])
			_:p=r.p+Vector2.from_angle(PI*.5-r.yaw+(k-(many-1)*.5)*.86)*(2.5+.45*(k%2))
		p=g.resolve(p,.42)
		if not g.op.threat.spawn(g,p,0,false,TOUGH[clampi(g.room,0,3)] if big else pool[(k*3+i+g.room)%pool.size()]):break
		var z=g.enemies.back()
		z.set_meta("den",DEN+i)
		if big:
			z.health=roundi(z.health*1.6)
			z.vitality=z.health
			z.scale*=1.14
		var way=p.direction_to(face) if habit=="eat" else r.p.direction_to(p)
		g.feel.haunt.lull(g,z,habit,p,atan2(way.x,way.y) if habit!="doze" else rng.randf()*TAU,g.feel.haunt.FOREVER,{"from":face} if habit=="eat" else {"back":k%2==0})
		made+=1
	if made:r.woken=true

# ---------------------------------------------------------------- what stands there
func raise(g,r):
	var root=Node3D.new()
	g.level.add_child(root)
	root.position=g.surface(r.p)
	root.rotation.y=r.yaw
	var n={"root":root,"live":true,"seed":fposmod(r.p.x*.37+r.p.y*.21,6.28)}
	var tint=Color(r.tint) if r.tint else Color.WHITE
	match r.sign:
		"chute":
			solid(g,r,-1.25,-1.35,.22,.22)
			crate(g,r,.35,-.35)
			model(root,func(m):pole(m,Vector3(-1.25,0,-1.35)))
			n.cloth=cloth(root,Vector3(-1.25,6.7,-1.35),canopy(tint),.1)
			model(root,func(m):
				for k in 5:m.rod(Vector3(-1.25+cos(k*1.3)*1.7,4.2-.3*k,-1.35+absf(sin(k*1.3))*1.5),Vector3(.35+.3*(k-2),.86,-.35+.2*(k%2)),.014,"d9d2bd",1.,3))
			n.smoke=smoke(g,root,Vector3(1.3,.1,-.9),tint,13.,3.2,n.seed)
		"heli":
			var w=Heli.place(root,"wreck",Heli.EVAC,2,g.reduced)
			w.position=Vector3(.2,.92,-1.)
			w.rotation=Vector3(.07,PI*.5+.12,.16)
			var tail=Heli.place(root,"boom",Heli.EVAC,2,g.reduced)
			tail.position=Vector3(-2.7,1.5,-1.9)
			tail.rotation=Vector3(-1.05,2.2,.2)
			model(root,func(m):P.stain(m,Vector3(0,.02,-.7),Vector2(6.6,4.6),"241d1a"),Geo.Paint.OUTDOOR)
			solid(g,r,.2,-1.,2.45,1.1)
			n.smoke=smoke(g,root,Vector3(.5,1.3,-1.2),tint,18.,5.4,n.seed)
			n.embers=Vector3(.4,1.5,-1.)
		"beacon":
			solid(g,r,-.7,-1.2,.6,.6)
			crate(g,r,1.,-.5)
			model(root,func(m):
				m.box(Vector3(-.7,.1,-1.2),Vector3(1.5,.2,1.5),"8b8678")
				for k in 4:P.truss(m,Vector3(-.7,.2+1.8*k,-1.2),Vector3(-.7,2.+1.8*k,-1.2),1.-.14*k,2,"b8442e" if k%2==0 else "d8d2c2",.055)
				m.box(Vector3(-.7,7.45,-1.2),Vector3(.9,.12,.9),"4a4644")
				m.solid(Vector3(-.7,8.15,-1.2),Vector3(.62,.16,.62),"4a4644",.4))
			n.head=Node3D.new()
			root.add_child(n.head)
			n.head.position=Vector3(-.7,7.78,-1.2)
			var lamp=Color(r.tint)
			var hot=shine(n.head,func(m):m.solid(Vector3.ZERO,Vector3(.44,.5,.44),lamp.lightened(.35),.9,Vector3.ZERO,10))
			hot.name="lamp"
			n.beam=beam(n.head,lamp)
		"crows":
			solid(g,r,-.9,-1.3,.35,.35)
			crate(g,r,.6,-.6)
			model(root,func(m):snag(m,Vector3(-.9,0,-1.3)),Geo.Paint.TIMBER)
			n.flock=flock(root,7 if g.reduced else 13)
		"balloon":
			solid(g,r,-.6,-1.1,.7,.55)
			crate(g,r,1.05,-.5)
			model(root,func(m):
				m.box(Vector3(-.6,.32,-1.1),Vector3(1.4,.64,1.1),"6b6f5c")
				m.rod(Vector3(-1.1,.86,-1.1),Vector3(-.1,.86,-1.1),.26,"3d3b3a",1.,10)
				for s in [-1,1]:m.solid(Vector3(-.6+s*.56,.86,-1.1),Vector3(.08,.74,.74),"b8442e",1.,Vector3(0,0,PI*.5),10))
			n.air=Node3D.new()
			root.add_child(n.air)
			n.air.position=Vector3(-.6,.9,-1.1)
			model(n.air,func(m):m.rod(Vector3.ZERO,Vector3(0,8.1,0),.025,"d9d2bd",1.,4))
			model(n.air,func(m):globe(m,Vector3(0,10.,0),tint),Geo.Paint.UNIFORM)
		"flag":
			solid(g,r,-1.1,-1.2,.25,.25)
			crate(g,r,.6,-.5)
			model(root,func(m):
				m.rod(Vector3(-1.1,0,-1.2),Vector3(-1.1,9.2,-1.2),.085,"8b8678",.6,8)
				m.solid(Vector3(-1.1,9.3,-1.2),Vector3(.24,.24,.24),"c9a23c",.8)
				for k in 7:P.rock(m,Vector3(-1.1+cos(k*.9)*.6,0,-1.2+sin(k*.9)*.6),Vector3(.5,.34,.42),"857a68",k)
				P.sandbags(m,Vector3(-2.1,0,.5),Vector3(-1.,0,.9),2))
			n.cloth=cloth(root,Vector3(-1.02,7.55,-1.2),banner(tint),.17)
	if r.guard=="feast":Rags.carcass(g,at(r,0.,2.7),r.yaw+1.)
	if r.guard=="powder":
		for v in [Vector2(-2.15,2.05),Vector2(2.35,1.75)]:
			var q=at(r,v.x,v.y)
			if not g.arena.wreckage.broken_drums.any(func(o):return o.distance_to(q)<.1) and not g.arena.barrels.any(func(o):return o[0].distance_to(q)<.1):g.arena.drum(q)
	n.light=g.fx_field.marker(g,at(r,.3,.9),r.tint if r.sign in ["beacon","chute"] else "ffc27a",2.2)
	n.light.omni_range=7.5
	n.light.position=g.surface(at(r,.3,.9),n.light.position.y)
	g.reroute()
	if r.taken:quiet(g,n,r)
	return n

func solid(g,r,x,z,hx,hz):g.arena.walls.append([at(r,x,z),r.yaw,Vector2(hx,hz)])

func crate(g,r,x,z):
	var n=Props.node(g.level,"box")
	n.position=g.surface(at(r,x,z))
	n.rotation.y=r.yaw+.25
	n.scale=Vector3.ONE*1.35
	g.arena.walls.append([at(r,x,z),r.yaw+.45,Vector2(.58,.4),-1])

static func model(parent,draw,paint=Geo.Paint.MACHINE):
	var m=Geo.new()
	draw.call(m)
	return m.build(parent,paint)

static var glow
static func shine(parent,draw):
	if not glow:
		glow=StandardMaterial3D.new()
		glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		glow.vertex_color_use_as_albedo=true
	var n=model(parent,draw)
	n.material_override=glow
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

static func pole(m,p):
	m.rod(p,p+Vector3(.12,7.1,0),.15,"5d4a35",.75,8)
	m.box(p+Vector3(.1,6.3,0),Vector3(2.,.16,.16),"5d4a35",Vector3(0,.3,.05))
	for s in [-1,1]:m.solid(p+Vector3(.1+s*.8,6.5,-s*.24),Vector3(.14,.26,.14),"7fa09a",.6)
	P.stain(m,p+Vector3(1.4,.02,1.3),Vector2(2.6,1.8),"4a3b2c")

# The canopy came down over the pole and hangs in folds, longer on one side.
static func canopy(tint):
	var verts=[]
	var gores=14
	var ring=func(i,k):
		var a=TAU*i/gores
		var u=k/4.
		var side=.5+.5*cos(a-.9)
		var fold=1.+.16*float(i%2)
		return Vector3(cos(a)*(.25+2.5*pow(u,.8))*fold,-(3.1+1.6*side)*pow(u,1.7),sin(a)*(.25+2.*pow(u,.8))*fold)
	for i in gores:
		var c=tint if i/2%2 else Color("dcd4be")
		for k in 4:
			if k==3 and i in [2,9] or k==2 and i==9:continue
			var q=[ring.call(i,k),ring.call(i+1,k),ring.call(i+1,k+1),ring.call(i,k+1)]
			verts.append([q[0],q[1],q[2],c.darkened(.05*k)])
			verts.append([q[0],q[2],q[3],c.darkened(.05*k+.05)])
	return verts

static func banner(tint):
	var verts=[]
	for i in 12:
		var a=i*.36
		var b=(i+1)*.36
		var hi=.74-.018*i
		var lo=-.74+.022*i
		# The tail is torn.
		var c=tint.darkened(.04*(i%3))
		if i==11:lo+=.7
		var mid=[-.16,.16]
		for v in [[hi,mid[1],c],[mid[1],mid[0],Color("e4dac0")],[mid[0],lo,c]]:
			if v[1]>=v[0] or i==10 and v[1]==lo:continue
			verts.append([Vector3(a,v[0],0),Vector3(b,v[0],0),Vector3(b,v[1],0),v[2]])
			verts.append([Vector3(a,v[0],0),Vector3(b,v[1],0),Vector3(a,v[1],0),v[2]])
	return verts

static func cloth(parent,p,faces,force):
	var m=Geo.new()
	for f in faces:m.tri(f[0],f[2],f[1],f[3])
	var n=m.build(parent)
	var mat=ShaderMaterial.new()
	mat.shader=CLOTH
	mat.set_shader_parameter("force",force)
	n.material_override=mat
	n.position=p
	return n

static func globe(m,c,tint):
	var rings=7
	var gores=12
	var spot=func(i,k):
		var a=TAU*i/gores
		var b=PI*k/rings
		var r=2.05*sin(b)*(1.-.12*maxf(0.,-cos(b)))
		return c+Vector3(cos(a)*r,cos(b)*2.2,sin(a)*r)
	for i in gores:
		var shade=tint if i%4<2 else Color("dcd4be")
		for k in rings:
			var hue=Color("dcd4be").darkened(.12) if k==rings-1 else shade
			m.tri(spot.call(i,k),spot.call(i+1,k+1),spot.call(i+1,k),hue)
			m.tri(spot.call(i,k),spot.call(i,k+1),spot.call(i+1,k+1),hue)
	m.solid(c-Vector3(0,2.3,0),Vector3(.3,.3,.3),"4a4644",.7)
	P.flakes(m,c+Vector3(.6,.4,1.95),Vector2(1.2,.8),5,"8a7f70",Vector3.ZERO,.3)

static func snag(m,p):
	var bark="4b4038"
	var a=p+Vector3(.2,2.6,.1)
	var b=p+Vector3(-.1,5.2,-.2)
	m.rod(p,a,.24,bark,.8,7)
	m.rod(a,b,.18,bark,.6,6)
	for v in [[a,Vector3(1.5,1.4,.5)],[a,Vector3(-1.4,1.1,-.3)],[b,Vector3(1.,1.3,-.2)],[b,Vector3(-.9,1.5,.3)],[a.lerp(b,.5),Vector3(-.5,.9,1.2)]]:
		m.rod(v[0],v[0]+v[1],.09,bark,.4,5)
		m.rod(v[0]+v[1]*.6,v[0]+v[1]*.6+Vector3(-v[1].z,.7,v[1].x)*.6,.05,bark,.4,4)

func smoke(g,root,p,tint,tall,wide,phase):
	var n=MeshInstance3D.new()
	n.mesh=PlaneMesh.new()
	n.mesh.orientation=PlaneMesh.FACE_Z
	n.mesh.size=Vector2(1,1)
	n.mesh.subdivide_depth=12
	# The sheet is stretched by its shader, so the box has to be told.
	n.custom_aabb=AABB(Vector3(-wide,0,-1),Vector3(wide*3.,tall,2.))
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=SMOKE
	mat.render_priority=2
	mat.set_shader_parameter("field",FIELD)
	mat.set_shader_parameter("tint",Vector3(tint.r,tint.g,tint.b))
	mat.set_shader_parameter("tall",tall)
	mat.set_shader_parameter("wide",wide)
	mat.set_shader_parameter("lean",-3.6 if g.air.wind.x<0. else 3.6)
	mat.set_shader_parameter("seed",phase)
	n.material_override=mat
	root.add_child(n)
	n.position=p
	n.rotation.y=-root.rotation.y
	return n

# Two arms of light that go round. They come down to the ground far out, so the
# sweep crosses the picture of whoever is within fifty metres.
static func beam(parent,tint):
	var verts=PackedVector3Array()
	var colors=PackedColorArray()
	for s in [-1.,1.]:
		for k in 6:
			var u=k/6.
			var v=(k+1)/6.
			for lane in [[-1.,0.],[0.,1.]]:
				var q=[]
				for w in [[u,lane[0]],[u,lane[1]],[v,lane[1]],[v,lane[0]]]:
					q.append([Vector3((.3+3.8*w[0])*w[1],-7.2*pow(w[0],1.15),s*(.3+56.*w[0])),(1.-absf(w[1]))*(1.-w[0])*(.55+.45*(1.-w[0]))])
				for j in [0,1,2,0,2,3]:
					verts.append(q[j][0])
					colors.append(Color(tint,q[j][1]))
	var n=MeshInstance3D.new()
	n.mesh=Marks.shape(verts,colors)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.disable_fog=true
	n.material_override=mat
	parent.add_child(n)
	return n

# One draw for the whole flock.
static func flock(root,many):
	var m=Geo.new()
	m.solid(Vector3(0,0,0),Vector3(.16,.13,.56),"17181f",.6,Vector3(PI*.5,0,0),5)
	for s in [-1.,1.]:
		m.tri(Vector3(s*.05,0,.17),Vector3(s*.05,0,-.13),Vector3(s*.5,.2,.02),"1b1c24")
		m.tri(Vector3(s*.5,.2,.02),Vector3(s*.05,0,-.13),Vector3(s*.82,.1,-.2),"101116")
		m.tri(Vector3(s*.05,0,-.13),Vector3(s*.05,0,.17),Vector3(s*.5,.2,.02),"1b1c24")
		m.tri(Vector3(s*.05,0,-.13),Vector3(s*.5,.2,.02),Vector3(s*.82,.1,-.2),"101116")
	m.tri(Vector3(-.12,0,-.45),Vector3(.12,0,-.45),Vector3(0,0,-.1),"101116")
	m.tri(Vector3(.12,0,-.45),Vector3(-.12,0,-.45),Vector3(0,0,-.1),"101116")
	var all=MultiMesh.new()
	all.transform_format=MultiMesh.TRANSFORM_3D
	all.mesh=m.mesh()
	all.instance_count=many
	var n=MultiMeshInstance3D.new()
	n.multimesh=all
	n.custom_aabb=AABB(Vector3(-9,0,-9),Vector3(18,12,18))
	root.add_child(n)
	return n

# Taken: the light goes out, the smoke dies, the birds leave.
func quiet(g,n,r):
	n.live=false
	if n.has("light") and is_instance_valid(n.light):n.light.queue_free()
	n.erase("light")
	if n.has("beam"):n.beam.visible=false
	if n.has("head"):n.head.get_node("lamp").visible=false
	n.fade=0.
	if n.has("flock") and g.flat(g.player).distance_to(r.p)<30.:
		for k in 7:
			var way=Vector2.from_angle(k*2.4)*6.
			g.air.puff(g.surface(r.p+way*.3,4.5),Vector3(way.x,2.6,way.y),g.air.CROW,.72,1.05,3.6,Color(.04,.045,.065),1.,.05,.8,1.,0.,.04*k)
		g.sound.warning("crow",r.p-g.flat(g.player),-9.)

# ---------------------------------------------------------------- every frame
func tick(g,dt,me):
	if looks.is_empty() or not on(g):return
	clock+=dt
	var b=book(g)
	var dark=g.air.dark
	var best=-1
	for i in looks:
		var n=looks[i]
		var r=b.list[i]
		var d=me.distance_to(r.p)
		if not n.live:
			if n.fade<1.:
				n.fade=minf(1.,n.fade+dt*.35)
				if n.has("smoke"):
					n.smoke.material_override.set_shader_parameter("amount",1.-n.fade)
					n.smoke.visible=n.fade<1.
				if n.has("flock"):n.flock.visible=false
				# Nothing holds it any more.
				if n.has("air"):
					n.air.position.y+=dt*(2.+10.*n.fade)
					n.air.visible=n.fade<1.
			continue
		if best<0 or d<me.distance_to(b.list[best].p):best=i
		if n.has("beam"):
			n.head.rotation.y=clock*.62+n.seed
			n.beam.material_override.albedo_color=Color(1,1,1,lerpf(.16,.62,dark))
			n.beam.visible=d<78.
		if d>52.:continue
		if n.has("smoke"):n.smoke.material_override.set_shader_parameter("light",lerpf(1.,.34,dark))
		if n.has("air"):n.air.rotation=Vector3(.05*sin(clock*.8+n.seed),clock*.1,.07*sin(clock*.57))
		if n.has("light"):
			var beat=1.
			if r.sign=="chute":beat=float(fmod(clock,1.3)<.22)*1.5+.25
			elif r.sign=="beacon":beat=.7+.3*sin(clock*1.24)
			n.light.light_energy=lerpf(.25,2.1,dark)*beat
		if n.has("flock"):birds(n.flock.multimesh,n.seed)
		if n.has("embers") and d<30. and fmod(clock,.12)<dt:g.particle(n.root.transform*n.embers,Vector3(sin(clock*9.)*.7,2.2,.3),.06,"ff9b36",1.1,false)
	if best>=0:tell(g,dt,me,b.list[best])

func birds(all,phase):
	for k in all.instance_count:
		var pace=.62+.06*(k%4)
		var a=clock*pace+k*2.4+phase
		var far=2.3+.42*(k%5)+.5*(k%3)
		var p=Vector3(cos(a)*far-.4,5.4+.38*(k%6)+.4*sin(clock*.9+k),sin(a)*far-.6)
		var basis=Basis(Vector3.UP,-a)*Basis(Vector3.BACK,.42)
		var beat=sin(clock*(8.+k%3)+k*1.7)
		all.set_instance_transform(k,Transform3D(basis.scaled_local(Vector3(1.35,1.35*(1.4*beat+.3),1.35)),p))

# Word of it reaches the picture: birds on their way there, or smoke, leaflets
# and shreds that the wind brings from there. And once in a while one hears it.
func tell(g,dt,me,r):
	word-=dt
	if word>0.:return
	var d=me.distance_to(r.p)
	var ex=g.expedition
	if d<15. or d>82. or ex.phase>2 or ex.first.hold(g) or g.convoy.driving:
		word=1.
		return
	word=rng.randf_range(8.5,12.)
	turn+=1
	var way=me.direction_to(r.p)
	var v=VOICE[r.sign]
	g.sound.warning(v[0],way*minf(d,30.)*.35,v[1]-.1*d,v[2])
	var half=g.framing()*.5
	var view=g.get_viewport().get_visible_rect().size
	# Where the line to it leaves the picture.
	var edge=minf(half*view.x/view.y/maxf(.05,absf(way.x)),half*1.45/maxf(.05,absf(way.y)))
	if d<edge-2.:return
	var side=way.orthogonal()
	var rim=me+way*(edge-.6)
	match r.sign:
		"crows":
			# Three birds pass over the hero, straight to the place, in moonlight at night.
			for k in 3:
				g.air.puff(g.surface(me-way*(4.+1.6*k)+side*(2.2+(k%2)*1.5),3.6),g.world(way*(6.6+.4*k),.12),g.air.CROW,.8,1.,4.4,Color(.04,.045,.065).lerp(Color(.4,.45,.58),g.air.dark),1.,.05,0.,0.,0.,.2*k)
		"chute","heli","beacon":
			var tint=Color(r.tint) if r.sign!="beacon" else Color("8a8782")
			if r.sign=="beacon" and g.air.dark>.4:return # its beam says more
			for k in 4 if g.reduced else 7:
				g.air.puff(g.surface(rim+side*rng.randf_range(-1.8,1.8),rng.randf_range(1.8,3.4)),g.world(-way*rng.randf_range(2.6,4.2)+side*rng.randf_range(-.4,.4),.1),g.air.SMOKE,1.1,rng.randf_range(2.6,3.9),rng.randf_range(5.,7.),tint,.66,.4,.02,.2,1.5*float(g.air.dark>.4),.2*k)
			# Smoke is lost in the dark, its sparks are not.
			if g.air.dark>.4:
				for k in 6 if g.reduced else 10:
					g.air.puff(g.surface(rim+side*rng.randf_range(-2.4,2.4),rng.randf_range(1.6,3.4)),g.world(-way*rng.randf_range(3.,5.6)+side*rng.randf_range(-.8,.8),.3),g.air.EMBER,.5,.26,rng.randf_range(4.,6.),Color("ff9b36"),1.,.4,-.05,.3,0.,.14*k)
		"balloon","flag":
			# Leaflets and shreds in its colour.
			for k in 6 if g.reduced else 11:
				g.air.puff(g.surface(rim+side*rng.randf_range(-3.,3.),rng.randf_range(2.2,4.)),g.world(-way*rng.randf_range(2.8,4.6)+side*rng.randf_range(-.9,.9),rng.randf_range(-.1,.3)),g.air.LEAF,.4,.4,rng.randf_range(4.,6.),Color(r.tint) if k%3 else Color("e4dac0"),1.,.28,-.18,.3,0.,.13*k)
