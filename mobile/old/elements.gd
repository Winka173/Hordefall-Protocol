extends RefCounted
# Street reactions: something breaks, leaves a field on the ground, and fields
# act on each other. Gas burns, water carries current, coolant freezes water,
# steam and smoke hide the player. Anyone standing in it is hurt. A field never
# breaks a prop or starts a blast in the same step, so chains always unwind.
const Road=preload("res://old/district.gd")
const Props=preload("res://old/element_props.gd")
const Marks=preload("res://old/ground_marks.gd")
enum {GAS,BOARD,BOILER,HYDRANT,COOLANT,TOWER,COIL}
enum {FLASH,LIVE,BURST,STEAM,JET,FREEZE,FALL,CABLE}
const REACTIONS=[
	["Gas Flash","Leaking gas ignites on fire, sparks or gunfire."],
	["Live Water","A broken switchboard electrifies nearby water."],
	["Transformer Burst","An overloaded transformer explodes in arcs and oil."],
	["Steam Blast","A ruptured boiler scalds and blinds the infected."],
	["Hydrant Burst","A water jet puts out fire and pushes the horde."],
	["Flash Freeze","Leaking coolant freezes bodies and wet ground."],
	["Tower Collapse","A falling water tower crushes and floods the road."],
	["Live Cable","A fallen lamp post leaves a sparking cable."]]
const CALLS=["GAS LEAK","LIVE WIRES","","STEAM","HYDRANT OPEN","COOLANT LEAK","TOWER FALLING"]
const HP=[34.,40.,62.,36.,44.,84.,56.]
const SPAN=[Vector2(.84,.45),Vector2(.71,.4),Vector2(1.24,.55),Vector2(.32,.32),Vector2(.65,.55),Vector2(1.1,1.1),Vector2(.3,.3)]
const TINT=["b9a468","6c7a6d","a86f43","b13a28","c9d6d4","a5603c","7d8886"]
const PAIRS=[[GAS,BOARD],[BOARD,HYDRANT],[GAS,BOILER],[TOWER,BOARD],[COOLANT,HYDRANT],[GAS,COIL],[COIL,HYDRANT]]
const GAS_R=3.1
const WATER_R=3.3
const STEAM_R=2.7
const CHILL_R=3.1
const LIMIT=14
const REACH=5.4
var active=false
var g
var props=[]
var fields=[]
var clouds=[]
var nodes={}
var models=[]
var live={}
var next=0
var vapor=preload("res://old/vapor.gd").new()
var rng=RandomNumberGenerator.new()

func setup(game,saved,fresh):
	g=game
	active=g.arena.region>=0 and g.arena.layout_version>=6 and g.op.tactics.paired(g)
	props=[]
	fields=[]
	clouds=[]
	models=[]
	nodes.clear()
	live.clear()
	next=0
	rng.seed=g.run_seed+g.room*97+51
	vapor.setup(g)
	if fresh:
		if active:plan()
	elif saved:props=saved.props.duplicate(true)
	for r in props:raise(r)
	if saved and not fresh:
		for f in saved.fields:start(f.duplicate(true))

func pack():
	return {"props":props.duplicate(true),"fields":fields.duplicate(true)}

# Two or three pairs on the verges. Each pair can set the other one off.
func plan():
	var stream=g.op.stream(g,9173)
	var deck=PAIRS.duplicate()
	var used=[]
	for n in (2 if g.room==0 else 3):
		var pair=deck.pop_at(stream.randi_range(0,deck.size()-1))
		for attempt in 90:
			# The tower stands on the far verge, where it never hides the road.
			var side=-1 if TOWER in pair or stream.randf()<.5 else 1
			var x:Variant=stream.randf_range(9.,g.arena.half_length-8.)*(1 if stream.randf()<.5 else -1)
			var y=side*stream.randf_range(6.1,7.3)
			var gap=stream.randf_range(3.5,4.2)*(1 if stream.randf()<.5 else -1)
			if not g.arena.area and used.any(func(v):return absf(v-x)<11.):continue
			var a=Road.street(x,y)
			var b=Road.street(x+gap,side*stream.randf_range(6.1,7.1))
			var yaw=-Road.FORWARD.angle()+(PI if side>0 else 0.)
			if g.arena.area:
				# Two spots on the same roadside. The tower stays off the south side.
				var spot=g.arena.area.verge(stream,1.5,used,30.)
				if spot==null:continue
				yaw=spot[1]
				var to=Vector2(sin(yaw),cos(yaw))
				if TOWER in pair and to.y<.3:continue
				a=spot[0]
				b=a+to.orthogonal()*gap
				if g.arena.area.road_gap(b)<1.2:continue
				x=a
			if not vacant(a,pair[0]) or not vacant(b,pair[1]):continue
			used.append(x)
			for i in 2:props.append({"k":pair[i],"p":[a,b][i],"yaw":yaw,"hp":HP[pair[i]],"lay":null})
			break

func vacant(p,kind):
	var r=1.2+SPAN[kind].x*.75
	if g.resolve(p,r).distance_to(p)>.001:return false
	if g.arena.barrels.any(func(b):return b[0].distance_to(p)<2.6):return false
	if g.story.spots.any(func(s):return s.pos.distance_to(p)<2.6):return false
	if g.expedition.evac.sites.any(func(s):return s.distance_to(p)<6.):return false
	for b in g.story.district.buildings:
		var local=(p-b[0]).rotated(b[3])
		if absf(local.x)<1.6+SPAN[kind].x and local.y>0.:return false
	return true

func raise(r):
	var n=Props.fallen(g.level) if r.lay!=null else Props.node(g.level,r.k,r.hp<=0.)
	n.position=g.surface(r.p)
	n.rotation.y=atan2(r.lay.x,r.lay.y) if r.lay!=null else r.yaw
	models.append(n)
	r["wall"]=null
	if r.lay!=null:
		# The tank blocks the way, but never covers something worth reaching.
		var at=r.p+r.lay*5.3
		if not g.story.spots.any(func(s):return not s.done and s.pos.distance_to(at)<2.4):g.arena.walls.append([at,atan2(r.lay.x,r.lay.y),Vector2(1.1,1.25)])
	elif r.hp>0.:
		r.wall=[r.p,r.yaw,SPAN[r.k]]
		g.arena.walls.append(r.wall)

func shot(p,dir,amount):
	for r in props:
		if r.wall and g.arena.wreckage.distance_to_wall(p+dir*.004,r.wall)<.023:
			hit(r,amount,dir,false)
			return "plate"
	return ""

func pressure(p,r,amount):
	for f in fields:
		if f.k=="gas" and f.p.distance_to(p)<r+f.r*.5:light(f)
	for prop in props:
		if not prop.wall:continue
		var d=g.arena.wreckage.distance_to_wall(p,prop.wall)
		if d<r:hit(prop,amount*(1.-.7*d/r),p.direction_to(prop.p),true)

func hit(r,amount,dir,blast):
	if r.hp<=0.:return
	r.hp-=maxf(1.,amount)
	if r.hp>0.:return
	r.hp=0.
	g.arena.walls.erase(r.wall)
	r.wall=null
	rebuild()
	if dir.length_squared()<.01:dir=Vector2.from_angle(r.p.x)
	dir=dir.normalized()
	var node=models[props.find(r)]
	if r.k!=TOWER and r.k!=COIL:node.mesh=Props.mesh(r.k,true)
	g.arena.wreckage.scatter(g,g.surface(r.p,.7),dir,"prop",TINT[r.k],7)
	if CALLS[r.k]:g.fx_field.hint(g,CALLS[r.k],"metal",r.p)
	match r.k:
		GAS:
			start({"k":"gas","p":r.p,"dir":-dir,"left":14.,"r":.5})
			if blast:light(fields.back())
		BOARD:start({"k":"spark","p":r.p+Vector2(0,.5).rotated(-r.yaw),"dir":dir,"left":22.})
		BOILER:steam(r.p,-dir)
		HYDRANT:jet(r.p,dir)
		COOLANT:chill(r.p-dir*.7)
		TOWER:
			start({"k":"fall","p":r.p,"dir":dir,"left":1.35,"prop":props.find(r)})
			hear("scrape","metal",r.p,-5.,.55)
		COIL:start({"k":"charge","p":r.p,"dir":dir,"left":1.25,"prop":props.find(r)})
	g.expedition.dirty=true

func rebuild():
	g.reroute()
	g.origin=Vector2i(99,99)

# Existing service sites join in: a hydrant gushes, a cryo tank freezes, a
# transformer overloads. Called once, when the fixture is destroyed.
func fixture(id,p,dir):
	if not active:return
	match id:
		7:start({"k":"charge","p":p,"dir":dir,"left":1.25,"prop":-1})
		6,10,11:start({"k":"spark","p":p,"dir":dir,"left":10.})
		13,14:jet(p,dir)
		21:chill(p)

func cable(p):
	if not active:return
	start({"k":"spark","p":p,"dir":Vector2.RIGHT,"left":12.})
	note(CABLE)

func steam(p,dir):
	start({"k":"steam","p":p,"dir":dir,"left":8.,"r":STEAM_R})
	note(STEAM)
	hear("jet","flame",p,-7.,1.3)
	for z in g.enemies.duplicate():
		if in_jet(g.flat(z),p,dir):g.damage(z,30,dir,false,false,"STEAM")
	if in_jet(g.flat(g.player),p,dir) and g.flat(g.player).distance_to(p)<2.6:g.injure(9,"STEAM",p)

func jet(p,dir):
	start({"k":"jet","p":p,"dir":dir,"left":11.,"r":2.7})
	soak(p,WATER_R,34.)
	note(JET)
	hear("splash","ice",p,-6.)

func chill(p):
	start({"k":"chill","p":p,"dir":Vector2.DOWN,"left":9.,"r":CHILL_R})
	hear("crack_ice","ice",p,-7.)

func in_jet(q,p,dir):
	var d=q-p
	var along=d.dot(dir)
	return along>-.6 and along<4.2 and absf(d.cross(dir))<.8+.3*maxf(0.,along)

func light(f,by=""):
	if f.lit:return
	f.lit=true
	f.left=.2
	f.by=by

func hear(key,other,p,db,pitch=1.):
	g.sound.warning(key if g.sound.samples.has(key) else other,p-g.flat(g.player),db,pitch)

func note(i):g.op.discover(g,"reaction",i)

# Weather and other systems may call these two. A small pour becomes a puddle
# that puts out fire and carries current. Above 6 m it only counts as wet ground.
func wet(p):
	if g.op.weather.active and g.op.weather.s.get("wet",0.)>.5:return true
	if g.fx_field.wet.any(func(w):return w.distance_squared_to(p)<WATER_R*WATER_R):return true
	return fields.any(func(f):return f.k=="rain" and f.p.distance_to(p)<f.r)

func soak(p,r=WATER_R,time=30.):
	if r>6.:
		for f in fields:
			if f.k=="rain":drop(f)
		start({"k":"rain","p":p,"dir":Vector2.DOWN,"left":time,"r":r})
		return
	for f in fields:
		if f.k=="puddle" and f.p.distance_to(p)<1.6:
			f.left=maxf(f.left,time)
			return
	if g.fx_field.fires.any(func(f):return f[0].distance_to(p)<r):
		for i in 5:vapor.cloud(g,p,r*.7,"dfe6e6",.5,1.1)
	g.fx_field.extinguish(p,r)
	start({"k":"puddle","p":p,"dir":Vector2.DOWN,"left":time,"r":r})

func start(f):
	f.merge({"cool":0.,"beat":0.,"by":"","lit":false,"r":1.})
	if fields.size()>=LIMIT:
		var oldest=null
		for other in fields:
			if other.k in ["puddle","jet","steam"] and (oldest==null or other.left<oldest.left):oldest=other
		drop(oldest if oldest else fields[0])
	next+=1
	f["id"]=next
	fields.append(f)
	var own=[]
	if f.get("prop",-1)>=0:models[f.prop].mesh=Props.mesh(props[f.prop].k)
	match f.k:
		"puddle":
			g.fx_field.wet.append(f.p)
			own.append(g.disc(f.p,f.r,"6196ac",.3,"pool"))
		"gas":own.append(g.disc(f.p,GAS_R,"d9cf7a",.2,"pool"))
		"chill":
			own.append(g.disc(f.p,f.r,"cfeaf2",.4,"pool"))
			var m=preload("res://old/geometry.gd").new()
			for j in 11:
				var at=Vector2.from_angle(j*2.4)*(.7+.2*j)
				m.solid(Vector3(at.x,.12,at.y),Vector3(.2,.34+.16*(j%3),.2),"c6e6ee",.12,Vector3(at.y*.14,j,-at.x*.14),5)
			own.append(m.build(g.level))
		"spark":
			if not g.reduced:own.append(g.fx_field.marker(g,f.p,"9fd6ff",1.1))
		"fall":own.append(lane(f.p,f.dir,7.,1.5,"ff6a2e"))
		"charge":own.append(g.disc(f.p,2.9,"74c8ff",.2,"crack"))
	for n in own:
		if f.k!="fall" and f.k!="spark":n.position=g.surface(f.p,.05)
	nodes[f.id]=own

func drop(f):
	fields.erase(f)
	if f.k=="puddle":g.fx_field.wet.erase(f.p)
	for n in nodes.get(f.id,[]):
		if is_instance_valid(n):n.queue_free()
	nodes.erase(f.id)

# Torn strip with arrowheads: says where something is about to land or fall.
func lane(p,dir,length,half,tint):
	var verts=PackedVector3Array()
	var colors=PackedColorArray()
	var edge=Color(tint,.0)
	var core=Color(tint,.34)
	for i in 7:
		var a=length*i/7.
		var b=length*(i+.82+.16*sin(i*3.))/7.
		var w=half*(.86+.14*sin(i*2.3))
		for s in [-1,1]:
			for v in [[Vector3(0,0,a),core],[Vector3(s*w*.75,0,a+.08),core],[Vector3(s*w*.7,0,b),core],[Vector3(0,0,a),core],[Vector3(s*w*.7,0,b),core],[Vector3(0,0,b),core],
				[Vector3(s*w*.75,0,a+.08),core],[Vector3(s*w,0,a+.2),edge],[Vector3(s*w*.7,0,b),core]]:
				verts.append(v[0])
				colors.append(v[1])
		if i%2==0:
			for s in [-1,1]:Marks.strip(verts,colors,Vector3(0,.012,b),Vector3(s*w*.62,.012,b-.62),.11,.06,Color("fff0c2"),Color(tint,.9))
	var n=MeshInstance3D.new()
	n.mesh=Marks.shape(verts,colors)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(n)
	n.position=g.surface(p,.05)
	n.rotation.y=atan2(dir.x,dir.y)
	return n

# True when a cloud covers the infected or lies across its view.
func hides(a,b):
	for c in clouds:
		if a.distance_squared_to(c[0])<c[1]*c[1]:return true
		if Geometry2D.get_closest_point_to_segment(c[0],a,b).distance_squared_to(c[0])<c[1]*c[1]*.6:return true
	return false

# A shot through a leak, or fired inside one, sets it off.
func fired(start_at,dir,reach,hot):
	for f in fields:
		if f.k!="gas" or f.lit:continue
		var d=f.p-start_at
		var along=clampf(d.dot(dir),0.,reach)
		if d.length()<f.r*.85 or hot and (start_at+dir*along).distance_to(f.p)<f.r:light(f)

func tick(dt):
	if g==null:return
	clouds=[]
	for f in fields.duplicate():
		if not f in fields:continue
		f.left-=dt
		f.cool-=dt
		f.beat-=dt
		var due=f.cool<=0.
		call("on_"+f.k,f,dt,due)
		if f.left<=0.:drop(f)
	for p in live.keys():
		live[p][1]-=dt
		if live[p][1]<=0.:
			live[p][0].queue_free()
			live.erase(p)
	vapor.update(dt)

func on_puddle(_f,_dt,_due):pass
func on_rain(_f,_dt,_due):pass

func on_gas(f,dt,due):
	if f.lit:
		if f.left<=0.:explode(f)
		return
	f.r=minf(GAS_R,f.r+dt*.8)
	nodes[f.id][0].scale=Vector3.ONE*f.r/GAS_R
	if f.beat<=0.:
		f.beat=.1 if not g.reduced else .17
		vapor.cloud(g,f.p,f.r,"dfd68c",.34)
		vapor.puff(g,g.surface(f.p,.7),g.world(f.dir*1.6,.9),1.,.7,"f0ebc4",.5)
	if not due:return
	f.cool=.3
	for fire in g.fx_field.fires:
		if fire[0].distance_to(f.p)<f.r+.4:
			light(f,fire[3])
			return
	if g.fx_field.burning_debris.any(func(b):return b[0].distance_to(f.p)<f.r) or g.fx_field.reactions.patches.any(func(r):return r.kind==1 and r.pos.distance_to(f.p)<f.r+2.):light(f)
	elif g.enemies.any(func(z):return z.burning>0. and g.flat(z).distance_to(f.p)<f.r):light(f)

func explode(f):
	drop(f)
	var k=clampf(f.r/GAS_R,.25,1.)
	note(FLASH)
	for i in 3:g.fx_field.fire(g,f.p+Vector2.from_angle(i*2.1+f.p.x)*1.15*k*float(i>0),7.+3.*float(i==0),f.by)
	g.detonate(f.p,2.4+2.1*k,roundi(60+95*k),true,"GAS FLASH",f.by)

func bolt(a,b,tint="c5edff"):
	var mid=(a+b)*.5+Vector3(rng.randf_range(-.3,.3),rng.randf_range(.05,.3),rng.randf_range(-.3,.3))
	g.beam(a,mid,.045,tint,.13)
	g.beam(mid,b,.032,"89cfff",.12)

func on_spark(f,_dt,due):
	if not due:return
	f.cool=rng.randf_range(.38,.62)
	var top=g.surface(f.p,1.)
	for i in (2 if g.reduced else 3):bolt(top,g.surface(f.p+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.5,1.),.06))
	for i in 4:g.particle(top,Vector3(rng.randf_range(-2.4,2.4),rng.randf_range(1.,3.4),rng.randf_range(-2.4,2.4)),.05,"fff0b0",.5,true)
	if nodes[f.id]:nodes[f.id][0].light_energy=rng.randf_range(.5,2.6)
	if f.beat<=0.:
		f.beat=1.4
		g.sound.warning("shock",f.p-g.flat(g.player),-22.,1.2)
	g.fx_field.ignite(g,f.p,1.2)
	for other in fields:
		if other.k=="gas" and other.p.distance_to(f.p)<other.r+1.1:light(other)
	for z in g.enemies.duplicate():
		if g.flat(z).distance_to(f.p)<1.05:g.damage(z,14,f.p.direction_to(g.flat(z)),false,false,"LIVE WIRE")
	if g.flat(g.player).distance_to(f.p)<.95:g.injure(5,"LIVE WIRE",f.p)
	conduct(f.p)

# Current runs from pool to touching pool, five at most.
func conduct(p):
	var open=g.fx_field.wet.filter(func(w):return w.distance_to(p)<WATER_R+1.2)
	var hot=[]
	while open and hot.size()<5:
		var w=open.pop_front()
		if w in hot:continue
		hot.append(w)
		for other in g.fx_field.wet:
			if other not in hot and other.distance_to(w)<5.4:open.append(other)
	if hot.is_empty():return
	note(LIVE)
	var me=g.flat(g.player)
	for w in hot:
		if live.has(w):live[w][1]=.9
		else:
			var n=g.disc(w,WATER_R,"68bdf7",.26,"pool")
			n.position=g.surface(w,.075)
			live[w]=[n,.9]
		if w.distance_to(me)<17.:
			for i in (2 if g.reduced else 4):
				var a=w+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.4,2.6)
				bolt(g.surface(a,.1),g.surface(a+Vector2.from_angle(rng.randf()*TAU)*1.1,.14))
		for z in g.enemies.duplicate():
			var q=g.flat(z)
			if q.distance_to(w)<WATER_R-.2 and z.health>0:
				g.damage(z,15,w.direction_to(q),false,false,"LIVE WATER")
				if z.kind!=7:z.stagger=.6
	if hot.any(func(w):return w.distance_to(me)<WATER_R-.5):g.injure(6,"LIVE WATER",p)
	for other in fields:
		if other.k=="gas" and hot.any(func(w):return w.distance_to(other.p)<other.r+1.4):light(other)

func on_steam(f,_dt,due):
	var c=f.p+f.dir*2.3
	clouds.append([c,f.r])
	if f.beat<=0.:
		f.beat=.055 if not g.reduced else .1
		var spray=f.dir.rotated(rng.randf_range(-.3,.3))
		vapor.puff(g,g.surface(f.p+f.dir*.6,1.),g.world(spray*rng.randf_range(4.2,6.4),rng.randf_range(.3,1.2)),rng.randf_range(1.5,2.5),rng.randf_range(.9,1.4),"f2f3ee",.62)
		if rng.randf()<.5:vapor.cloud(g,c,f.r,"e6e8e4",.5,.7)
	if not due:return
	f.cool=.5
	for z in g.enemies.duplicate():
		if in_jet(g.flat(z),f.p,f.dir) and g.flat(z).distance_to(f.p)<3.4:g.damage(z,8,f.dir,false,false,"STEAM")
	var me=g.flat(g.player)
	if in_jet(me,f.p,f.dir) and me.distance_to(f.p)<2.2:g.injure(5,"STEAM",f.p)

func on_smoke(f,_dt,_due):
	var k=smoothstep(0.,1.,f.left)
	clouds.append([f.p,f.r*k])
	if f.beat>0.:return
	f.beat=.085 if not g.reduced else .15
	vapor.cloud(g,f.p,f.r*1.05,"c9c6bd",.8*k,.25)
	vapor.puff(g,g.surface(f.p,.3),Vector3(-.6,1.9,.2),1.5,1.3,"e4e0d4",.7*k)

func on_jet(f,_dt,due):
	if f.beat<=0.:
		f.beat=.05 if not g.reduced else .09
		for i in 2:
			var a=Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.4,1.9)
			g.particle(g.surface(f.p,.5),g.world(a,rng.randf_range(7.,9.2)),rng.randf_range(.07,.14),"cfe9ee",1.5,true)
		vapor.puff(g,g.surface(f.p,1.1),g.world(Vector2.from_angle(rng.randf()*TAU)*.7,3.6),1.35,.8,"dcedf0",.6)
	if not due:return
	f.cool=.3
	g.fx_field.extinguish(f.p,WATER_R)
	for z in g.enemies:
		var q=g.flat(z)
		if q.distance_to(f.p)>=f.r or z.kind==7:continue
		z.burning=0.
		z.knock=(f.p.direction_to(q)+f.dir*.4).normalized()*7.

func on_chill(f,_dt,due):
	if f.beat<=0.:
		f.beat=.1 if not g.reduced else .17
		vapor.cloud(g,f.p,f.r,"dff2f7",.42,.1)
	if not due:return
	f.cool=.4
	g.fx_field.extinguish(f.p,f.r)
	var caught=false
	for z in g.enemies.duplicate():
		if g.flat(z).distance_to(f.p)>=f.r:continue
		caught=true
		if z.kind!=7 and 15 not in g.op.threat.Strains.list(z):z.frozen=maxf(z.frozen,.8)
		g.damage(z,4,Vector2.ZERO,false,false,"COOLANT")
	if g.flat(g.player).distance_to(f.p)<f.r-.4:
		g.op.s.slow=maxf(g.op.s.slow,.7)
		g.injure(3,"COOLANT",f.p)
	var ice=g.fx_field.reactions
	for w in g.fx_field.wet:
		if w.distance_to(f.p)>f.r+2.2:continue
		caught=true
		var at=ice.patches.find_custom(func(r):return r.pos==w)
		if at>=0 and ice.patches[at].kind==ice.ICE:ice.patches[at].left=maxf(ice.patches[at].left,2.)
		elif at<0 and ice.patches.size()<ice.LIMIT:ice.create(g,{"pos":w,"kind":ice.ICE,"left":ice.LIFE[ice.ICE],"cool":0.})
	if caught:note(FREEZE)

func on_charge(f,_dt,due):
	if f.left<=0.:
		overload(f)
		return
	Marks.open(nodes[f.id][0],1.-f.left/1.25)
	if not due:return
	f.cool=.11
	var top=g.surface(f.p,3.4 if f.prop>=0 else 1.2)
	bolt(top,top+Vector3(rng.randf_range(-1.,1.),rng.randf_range(-.8,.7),rng.randf_range(-.6,.6)))
	g.particle(top,Vector3(rng.randf_range(-3.,3.),rng.randf_range(0.,3.),rng.randf_range(-3.,3.)),.06,"ffe28a",.7,true)
	if f.beat<=0.:
		f.beat=.6
		g.sound.warning("shock",f.p-g.flat(g.player),-12.,.7)

func overload(f):
	drop(f)
	note(BURST)
	if f.prop>=0:models[f.prop].mesh=Props.mesh(COIL,true)
	g.arena.wreckage.scatter(g,g.surface(f.p,2.4),f.dir,"prop","4b5250",11)
	g.fx_field.fire(g,f.p+f.dir*.8,10.)
	g.detonate(f.p,2.9,92,true,"TRANSFORMER")
	g.chain(f.p,46,5)
	for i in 6:bolt(g.surface(f.p,2.6),g.surface(f.p+Vector2.from_angle(i*1.05)*2.8,.1))
	start({"k":"spark","p":f.p+f.dir*.9,"dir":f.dir,"left":9.})

func on_fall(f,_dt,_due):
	var n=models[f.prop]
	var t=1.-clampf(f.left/1.35,0.,1.)
	# A groan and a lean first, then the legs give way.
	var lean=.05*sin(t*22.)*(1.-t)+.1*smoothstep(0.,.5,t)+(PI*.5-.16)*pow(clampf((t-.4)/.6,0.,1.),2.2)
	n.basis=Basis(Vector3(f.dir.y,0,-f.dir.x),lean)*Basis(Vector3.UP,props[f.prop].yaw)
	if f.left>0.:return
	drop(f)
	crash(f)

func crash(f):
	note(FALL)
	var r=props[f.prop]
	r.lay=f.dir
	models[f.prop].queue_free()
	raise(r)
	models[f.prop]=models.pop_back()
	rebuild()
	g.sound.play("boom")
	hear("splash","ice",f.p+f.dir*REACH,-4.,.7)
	g.shake=maxf(g.shake,.12)
	for i in 9:g.pyro.emit(g.Pyro.DUST,g.surface(f.p+f.dir*(1.+i*.62),.2),g.world(f.dir.orthogonal()*(2.6 if i%2 else -2.6),.5),2.1,1.1,.1,.6)
	g.arena.wreckage.scatter(g,g.surface(f.p+f.dir*5.4,1.),f.dir,"prop","a5603c",16)
	for z in g.enemies.duplicate():
		if under(g.flat(z),f):
			g.damage(z,240 if z.kind==7 else 330,f.dir,false,true,"WATER TOWER")
	if under(g.flat(g.player),f):g.injure(26,"WATER TOWER",f.p)
	for i in props.size():
		var other=props[i]
		if other.wall and under(other.p,f):hit(other,200.,f.dir,true)
	soak(f.p+f.dir*REACH,WATER_R,48.)
	soak(f.p+f.dir*(REACH+3.7),WATER_R,48.)
	for i in 14:vapor.puff(g,g.surface(f.p+f.dir*REACH,.5),g.world((f.dir*rng.randf_range(1.,5.)).rotated(rng.randf_range(-1.,1.)),rng.randf_range(.3,1.6)),2.2,.9,"cfe3e8",.6)
	for i in (12 if g.reduced else 26):g.particle(g.surface(f.p+f.dir*REACH,.8),g.world(f.dir.rotated(rng.randf_range(-1.4,1.4))*rng.randf_range(2.,7.),rng.randf_range(1.,5.)),rng.randf_range(.08,.18),"cfe9ee",1.2,true)
	for z in g.enemies:
		var q=g.flat(z)
		if z.kind!=7 and q.distance_to(f.p+f.dir*REACH)<4.6:z.knock=(f.dir+(f.p+f.dir*REACH).direction_to(q)).normalized()*9.
	g.expedition.dirty=true

func under(q,f):
	var d=q-f.p
	return d.dot(f.dir)>.3 and d.dot(f.dir)<6.9 and absf(d.cross(f.dir))<1.45
