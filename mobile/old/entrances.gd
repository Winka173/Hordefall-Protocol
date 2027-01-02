extends RefCounted
# Arrivals that use the place: digging out, climbing from a wreck, breaking a
# door, vaulting a fence, getting up from a meal. The spawn budget, the roads
# and the wave counters stay with horde.gd. A body that is still arriving
# cannot move or bite, and each arrival is heard and seen before it is free.
const Rags=preload("res://old/rags.gd")
const NEAR=7.5
const FAR=19.
const EVERY=6
const TIME={"dig":1.15,"rise":1.05,"car":2.7,"door":2.5,"vault":1.9,"feed":999.}
const MEALS=4
var gate=null
var used={}
var meals=[]
var rng=RandomNumberGenerator.new()

func setup(g):
	rng.seed=g.run_seed*31+g.room*977+5
	gate=null
	used={}
	meals=[]

# ---- where

func open(g,p):
	return g.flow.has(g.nav_cell(p)) and g.resolve(p,.5).is_equal_approx(p) and not g.enemies.any(func(z):return g.flat(z).distance_squared_to(p)<1.)

func within(g,p):
	var d=p.distance_to(g.flat(g.player))
	return d>NEAR and d<FAR

func spots(g):
	var out=[]
	var here=g.flat(g.player)
	for i in g.arena.wreckage.targets.size():
		var t=g.arena.wreckage.targets[i]
		if not t.intact or used.has(i) or t.kind not in ["car","fence"] or t==g.convoy.vehicle or not within(g,t.pos):continue
		var axis=Vector2(1,0).rotated(-t.yaw)
		if t.kind=="car":
			for side in [axis,-axis]:
				var p=t.pos+side*2.05
				if within(g,p) and open(g,p):
					out.append({"kind":"car","p":p,"from":t.pos,"target":t,"key":i})
					break
		else:
			var normal=axis.orthogonal()
			if normal.dot(here-t.pos)<0.:normal=-normal
			var p=t.pos+normal*1.1
			if within(g,p) and open(g,p):out.append({"kind":"vault","p":p,"from":t.pos-normal*1.15,"key":i})
	if g.op.enabled and g.op.front.lots:
		for lot in g.op.front.lots.list:
			if lot.state!=0 or used.has("d%d"%lot.address) or not within(g,lot.porch) or not open(g,lot.porch):continue
			if not g.story.district.buildings.any(func(b):return b[0]==lot.p and b[4].intact):continue
			out.append({"kind":"door","p":lot.porch,"from":lot.p.lerp(lot.door,.72),"door":lot.door,"yaw":lot.yaw,"wide":lot.size.x,"key":"d%d"%lot.address})
	return out

# Wrecks between two distances somebody can climb out of, nearest first.
func wrecks(g,near,far):
	var out=[]
	var here=g.flat(g.player)
	for i in g.arena.wreckage.targets.size():
		var t=g.arena.wreckage.targets[i]
		if not t.intact or used.has(i) or t.kind!="car" or t.has("tiny") or t==g.convoy.vehicle or not t.parts or not is_instance_valid(t.parts[0]):continue
		var gap=t.pos.distance_to(here)
		if gap<near or gap>far:continue
		var axis=Vector2(1,0).rotated(-t.yaw)
		for side in [axis,-axis]:
			var p=t.pos+side*2.05
			if p.distance_to(here)>2.6 and open(g,p):out.append({"kind":"car","p":p,"from":t.pos,"target":t,"key":i})
	out.sort_custom(func(a,b):return a.p.distance_to(here)<b.p.distance_to(here))
	return out

# Offered to the wave before it deploys. Returns the spawn point to use.
func offer(g,p,issued):
	gate=null
	if issued%EVERY!=3:return p
	var list=spots(g)
	if not list:return p
	# Doors and wrecks are rarer than fences, so take them first.
	var good=list.filter(func(s):return s.kind!="vault")
	if good:list=good
	gate=list[rng.randi_range(0,list.size()-1)]
	return gate.p

func admit(g,before):
	if gate==null:return
	var row=gate
	gate=null
	if g.enemies.size()<=before:return
	var z=g.enemies.back()
	if g.flat(z).distance_to(row.p)>.6 or z.kind in [7,8] or z.breed>9:return
	used[row.key]=true
	begin(g,z,row.kind,row)

func begin(g,z,kind,row={}):
	if z.breed>9 or z.kind in [7,8] and kind!="rise" or z.has_meta("hop"):return
	var s=z.feel
	s.enter=[kind,0.,row,-1]
	var at=g.flat(z)
	if row:z.rotation.y=atan2((at-row.from).x,(at-row.from).y)
	if kind in ["car","door"]:z.visible=false
	if kind=="door":
		row.node=Rags.door(g,row)
	if kind!="feed":hear(g,z,"scrape" if kind in ["dig","vault","rise"] else "knock",-12.)

func hear(g,z,key,db,pitch=1.):g.sound.warning(key,g.flat(z)-g.flat(g.player),db,pitch)

# Ambient infected may be found at a body. Noise or company wakes them, with
# the same limits as the dormant kind.
func settle(g,z,phase):
	if z.breed>9:return # Beasts do not sleep in bus seats.
	if g.feel.haunt.settle(g,z,phase):return
	if meals.size()>=MEALS or phase>0 or z.kind not in [1,2,3,4,5] or z.crippled or z.has_meta("sleep") or z.mutation>=21:return
	var p=g.flat(z)
	if p.distance_to(g.flat(g.player))<10. or z.has_meta("assault") or rng.randf()>.55:return
	z.set_meta("sleep",4.5)
	var row={"from":p-Vector2.from_angle(rng.randf()*TAU)*.75}
	begin(g,z,"feed",row)
	z.rotation.y=atan2(row.from.x-p.x,row.from.y-p.y)
	meals.append(Rags.carcass(g,row.from,rng.randf()*TAU))

# ---- motion. True while the arrival owns the body.

func step(g,z,dt):
	var s=z.feel
	if not s.has("enter"):return false
	var e=s.enter
	var kind=e[0]
	var row=e[2]
	if kind in g.feel.haunt.KINDS:return g.feel.haunt.step(g,z,dt)
	e[1]+=dt
	var t=e[1]
	var u=clampf(t/TIME[kind],0.,1.)
	var p=row.get("p",g.flat(z))
	if kind=="feed":
		if not z.has_meta("sleep") or z.health<z.vitality:
			s.erase("enter")
			begin(g,z,"rise",{"from":row.from})
			return true
		if g.op.threat.sounds.any(func(a):return p.distance_to(a[0])<a[2]):z.remove_meta("sleep")
		z.position=g.surface(p)
		z.animate(dt,0.,0.)
		crouch(z,1.)
		var bob=sin(t*9.)
		z.torso.rotation.x+=.13*bob
		z.head.rotation.x+=.24*sin(t*13.)
		for i in 2:z.arms[i].rotation.x=-1.15-.3*bob*(i*2-1)
		if floori(t/2.6)!=e[3]:
			e[3]=floori(t/2.6)
			hear(g,z,"feed",-19.)
		return true
	z.cooldown=maxf(z.cooldown,.45)
	match kind:
		"dig":
			var up=smoothstep(.12,.85,u)
			z.position=g.surface(p,-1.62*z.scale.y*(1.-up))
			z.animate(dt,.6,0.)
			for i in 2:
				z.arms[i].rotation.x=lerpf(-2.75+.35*sin(t*11.+i*2.),z.arms[i].rotation.x,smoothstep(.55,1.,u))
				z.arms[i].rotation.z=(i*2-1)*lerpf(.1,.5,up)
			z.torso.rotation.x+=.5*sin(PI*up)
			z.torso.rotation.z=.2*sin(t*9.)*(1.-up)
			burst(g,p,e,u,"6d5238",.09)
		"rise":
			z.position=g.surface(p)
			z.animate(dt,0.,0.)
			var down=1.-smoothstep(.1,.95,u)
			crouch(z,down)
			z.torso.rotation.x+=.45*down
			z.head.rotation.x-=.75*down
			z.torso.rotation.z+=.17*sin(t*8.)*down
		"car":
			var body=row.target.parts[0]
			if not e.size()>4:e.append(body.position if is_instance_valid(body) else Vector3.ZERO)
			var shake=1. if t<1.55 else 0.
			if is_instance_valid(body):body.position=e[4]+Vector3(sin(t*47.),0.,cos(t*39.))*.036*shake*maxf(0.,sin(t*7.5))
			if t<1.55:
				if floori(t/.5)!=e[3]:
					e[3]=floori(t/.5)
					hear(g,z,"knock",-9.,.9+.1*e[3])
					dust(g,row.from,.9)
				return true
			if not z.visible:
				z.visible=true
				hear(g,z,"planks",-12.,1.35)
				for i in 7:g.particle(g.surface(row.from,1.2),g.world((p-row.from).rotated(rng.randf_range(-.8,.8))*2.,rng.randf_range(1.,3.)),.08,"b5cfd2",.9,true)
			var v=(t-1.55)/1.15
			var slide=smoothstep(.3,1.,v)
			z.position=g.surface(row.from.lerp(p,slide),lerpf(.55,1.15,smoothstep(0.,.4,v))*(1.-smoothstep(.55,1.,v)))
			z.animate(dt,1.,0.)
			crouch(z,.8*(1.-smoothstep(.6,1.,v)))
			for i in 2:z.arms[i].rotation.x=lerpf(-1.9+.5*sin(t*12.+i*3.),z.arms[i].rotation.x,smoothstep(.6,1.,v))
		"door":
			var hit=floori(t/.55)
			if t<1.65:
				if hit!=e[3]:
					e[3]=hit
					hear(g,z,"knock",-6.,.82+.08*hit)
					dust(g,row.door,.7)
				var recoil=exp(-fposmod(t,.55)*11.)
				if is_instance_valid(row.node):
					row.node.rotation.x=-.085*recoil*(1.+hit*.7)
					row.node.position=row.home+g.world((row.p-row.from).normalized()*.1*recoil*(1.+hit))
				return true
			if not z.visible:
				z.visible=true
				hear(g,z,"planks",-5.)
				Rags.smash(g,row)
			var v=smoothstep(0.,.8,(t-1.65)/.85)
			z.position=g.surface(row.from.lerp(p,v))
			z.animate(dt,2.6,0.)
			for i in 2:z.arms[i].rotation.x=lerpf(-1.9,z.arms[i].rotation.x,v)
			z.torso.rotation.x+=.3*(1.-v)
		"vault":
			if floori(t/.35)!=e[3] and t<1.2:
				e[3]=floori(t/.35)
				hear(g,z,"rattle",-14.,.95+.05*e[3])
			var v=clampf((t-.5)/1.2,0.,1.)
			z.position=g.surface(row.from.lerp(p,smoothstep(.3,1.,v)),sin(PI*smoothstep(0.,1.,v))*1.25)
			z.animate(dt,.8,0.)
			g.feel.body.vault(z,v)
			if t<.5:
				for i in 2:z.arms[i].rotation.x=-2.3+.3*sin(t*20.+i*2.)
	if u>=1.:finish(g,z)
	return true

func finish(g,z):
	var s=z.feel
	var e=s.enter
	if e[0]=="car" and e.size()>4 and is_instance_valid(e[2].target.parts[0]):e[2].target.parts[0].position=e[4]
	z.visible=true
	z.position=g.surface(g.flat(z))
	s.erase("enter")

# Killed or blasted before it got out.
func cancel(z):
	var e=z.feel.get("enter")
	if e==null:return
	if e[0]=="car" and e.size()>4 and is_instance_valid(e[2].target.parts[0]):e[2].target.parts[0].position=e[4]
	if e[0]!="car":z.visible=true

static func crouch(z,w):
	z.position.y-=.5*w*z.scale.y
	z.torso.rotation.x=lerpf(z.torso.rotation.x,.72,w)
	for i in 2:
		z.thighs[i].rotation.x=lerpf(z.thighs[i].rotation.x,-1.55 if i else -.35,w)
		z.calves[i].rotation.x=lerpf(z.calves[i].rotation.x,1.85,w)

func dust(g,p,size):
	for i in 3:g.pyro.emit(g.Pyro.DUST,g.surface(p+Vector2.from_angle(i*2.1)*.6,.2),Vector3(0,.7,0),size,.7,.04,.55)

func burst(g,p,e,u,tint,size):
	var beat=floori(u*(5. if g.reduced else 9.))
	if beat==e[3]:return
	e[3]=beat
	dust(g,p,.8)
	for i in 4:
		var v=Vector2.from_angle(beat*2.4+i*1.6)
		g.particle(g.surface(p+v*.3,.1),g.world(v*rng.randf_range(.6,2.1),rng.randf_range(1.6,3.8)),size*rng.randf_range(.7,1.7),tint,.9,true)
