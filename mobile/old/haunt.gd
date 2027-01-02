extends RefCounted
# What the infected do while nobody bothers them, and what is left of others.
# Dark houses with sleepers, small habits, one herd that belongs to the region,
# the body of the last lost run and a few radio lines that point the way.
# A quiet body wears two metas: "sleep" (seconds left) and "habit"
# [kind, place, yaw]. Losing the first one wakes it. Members of a den or a herd
# also share "den", so one that wakes calls the others.
const Rags=preload("res://old/rags.gd")
const Tactics=preload("res://old/tactics.gd")
const Horde=preload("res://old/horde.gd")
const Lots=preload("res://old/lots.gd")
const KINDS=["doze","eat","knock","bang","stand","march","pray"]
const WAY=["EAST","SOUTHEAST","SOUTH","SOUTHWEST","WEST","NORTHWEST","NORTH","NORTHEAST"]
const DEN=[2,3,3,4]
const BEDS=[Vector2(-1.7,.85),Vector2(1.75,.2),Vector2(-1.3,-1.8),Vector2(1.35,-1.75)]
const NEAR=13.
const LEAVE=27.
const HERD=[4,5,5,6]
const HERD_DEN=1000
# Town, works, clinic, army, water, country, hive, desert, shore, hills.
const SHAPES=["queue","car","meal","rows","shore","file","circle","file","shore","circle"]
const FOREVER=99999.
var dim=0.
var creep=false
var sheet
var body=null
var clock=0.
var scan=0.
var start=Vector2.INF
var rng=RandomNumberGenerator.new()
var omens=preload("res://old/omens.gd").new()
var pursuer=preload("res://old/pursuer.gd").new()
var clues=preload("res://old/clues.gd").new()
var voices=preload("res://old/voices.gd").new()
var prizes=preload("res://old/prizes.gd").new()

func setup(g):
	omens.setup(g)
	pursuer.setup(g)
	clues.setup(g)
	voices.setup(g)
	prizes.setup(g)
	rng.seed=g.run_seed*41+g.room*613+77
	dim=0.
	creep=false
	sheet=null
	body=null
	clock=0.
	scan=0.
	start=Vector2.INF

func live(g):
	return g.op.enabled and g.bag.on and not g.drill.profile and g.mode=="expedition" and g.arena.region>=0 and not g.op.s.endless

func notes(g):
	var s=g.op.s
	if not s.has("haunt") or s.haunt.room!=g.room or s.haunt.map!=s.map:
		s.haunt={"room":g.room,"map":s.map,"herd":0,"at":Vector2.INF,"yaw":0.,"said":0,"gift":[],"bones":Vector2.INF,"took":false}
	return s.haunt

# ---------------------------------------------------------------- every frame
func tick(g,dt):
	if not live(g):
		dim=0.
		creep=false
		return
	clock+=dt
	var me=g.flat(g.player)
	if start==Vector2.INF:start=me
	scan-=dt
	if scan<=0.:
		scan=.3
		var n=notes(g)
		revive(g)
		houses(g,me,n)
		herd(g,me,n)
		remains(g,n)
		radio(g,me,n)
		voices.tick(g,me,.3)
		clues.look(g,start,n)
		prizes.look(g)
	omens.tick(g,dt,me)
	pursuer.tick(g,dt,me)
	clues.tick(g,dt)
	prizes.tick(g,dt,me)
	if body and not notes(g).took and me.distance_to(notes(g).bones)<1.5 and not g.convoy.driving:mourn(g)
	shade(g,dt,me)

# Where a body that belongs to a surprise walks. Null keeps its own mind.
func steer(g,z,p,dist):
	if z.has_meta("torch"):return g.feel.spectacle.run(g,z,p)
	if not z.has_meta("den") or not live(g):return null
	var way=pursuer.steer(g,z,p,dist)
	return way if way!=null else omens.steer(g,z,p,dist)

func fallen(g,z):
	if not live(g):return
	pursuer.fallen(g,z)
	omens.fallen(g,z)

static func asleep(z):return z.has_meta("habit") and z.has_meta("sleep")

func lull(g,z,kind,p,yaw,life=FOREVER,extra={}):
	z.set_meta("sleep",life)
	z.set_meta("habit",[kind,p,yaw])
	var row={"p":p,"yaw":yaw,"look":rng.randf()*.3,"seed":rng.randf()*TAU}
	row.merge(extra)
	z.feel.enter=[kind,rng.randf()*3.,row,-1]
	z.position=g.surface(p)
	z.rotation.y=yaw

# A loaded save brings the bodies back without their pose.
func revive(g):
	for z in g.enemies:
		if asleep(z) and z.health>0 and not z.feel.has("enter"):
			var h=z.get_meta("habit")
			lull(g,z,h[0],h[1],h[2],z.get_meta("sleep"),{"back":z.get_meta("den",0)%2==0})

# ---------------------------------------------------------------- dark houses
static func dark(lot):return lot.state==Lots.INFESTED

func building(g,lot) -> Variant:
	for b in g.story.district.buildings:
		if b[0]==lot.p:return b
	return null

func houses(g,me,n):
	var quiet=g.expedition.phase<=2
	for lot in g.op.front.lots.list:
		if not dark(lot) or lot.s.done:continue
		var b=building(g,lot)
		var dist=me.distance_to(lot.p)
		var mine=g.enemies.filter(func(z):return z.health>0 and z.get_meta("den",-1)==lot.address)
		if not lot.s.woken:
			if quiet and dist<NEAR and b and b[4].intact:fill(g,lot,n)
			continue
		if mine.is_empty():
			g.op.front.lots.finish(g,lot)
			continue
		lot.s.left=mine.size()
		if mine.all(asleep) and dist>(LEAVE if quiet else 16.):
			for z in mine:gone(g,z)
			lot.s.woken=false

func gone(g,z):
	# A part it carried goes to the next one that turns up.
	if z.has_meta("carry"):g.bag.s.plan.push_front(["time",0.,z.get_meta("carry")])
	g.enemies.erase(z)
	z.queue_free()

func fill(g,lot,n):
	var pool=Tactics.LOCALS[Tactics.HABITAT[g.op.s.map]][0]
	var many=lot.s.get("left",DEN[clampi(g.room,0,3)])
	var made=0
	for i in many:
		var p=g.resolve(lot.p+(BEDS[i]*lot.size).rotated(-lot.yaw),.42)
		if not g.op.threat.spawn(g,p,0,false,pool[(i*3+lot.address)%pool.size()]):break
		var z=g.enemies.back()
		z.set_meta("den",lot.address)
		lull(g,z,"doze",p,rng.randf()*TAU,FOREVER,{"back":i%2==0})
		made+=1
	if not made:return
	lot.s.woken=true
	lot.s.left=made
	# The part this region keeps for a house waits behind the sleepers.
	if not lot.s.get("gift",false) and (clues.home<0 or clues.home==lot.address):
		lot.s.gift=true
		for r in g.bag.s.house.duplicate():
			if r[0]!="item":continue
			g.bag.s.house.erase(r)
			# Whoever searched longer finds a doubled one, where parts may be fused.
			var rank=mini(g.bag.FUSE[clampi(g.room,0,3)],(r[2] if r.size()>2 else 1)+int(g.expedition.heat>0))
			g.bag.spill(g,lot.p+(Vector2(1.55,-2.)*lot.size).rotated(-lot.yaw),"item",r[1],rank)
			break

# The nearest dark house whose roof is off, as district.gd shows it.
func open_roof(g,me) -> Variant:
	for lot in g.op.front.lots.list:
		if not dark(lot):continue
		var q=(me-lot.p).rotated(lot.yaw).abs()
		if q.x<3.95*lot.size.x+.49 and q.y<3.18*lot.size.y+2.:
			var b=building(g,lot)
			if b and b[4].intact:return lot
	return null

func shade(g,dt,me):
	var lot=open_roof(g,me)
	dim=move_toward(dim,float(lot!=null),dt*5.)
	creep=false
	if lot:
		if sheet==null:
			sheet=MeshInstance3D.new()
			sheet.mesh=PlaneMesh.new()
			sheet.mesh.size=Vector2(1,1)
			sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sheet.material_override=ShaderMaterial.new()
			sheet.material_override.shader=preload("res://old/gloom.gdshader")
			sheet.material_override.render_priority=3
			g.level.add_child(sheet)
		var floor_y=g.arena.terrain.height(lot.p)
		var m=sheet.material_override
		sheet.position=Vector3(lot.p.x,floor_y+3.,lot.p.y+2.9)
		sheet.scale=Vector3.ONE*9.6*maxf(lot.size.x,lot.size.y)
		m.set_shader_parameter("home",lot.p)
		m.set_shader_parameter("turn",Vector2(cos(lot.yaw),sin(lot.yaw)))
		m.set_shader_parameter("room",Vector2(3.6,2.74)*lot.size)
		m.set_shader_parameter("base",floor_y)
		var q=(me-lot.p).rotated(lot.yaw).abs()
		var within=q.x<3.7*lot.size.x and q.y<3.6*lot.size.y
		# Near sleepers the walk turns careful by itself. A shot or a dash ends it.
		creep=within and g.shot_time<=0. and g.dash_time<=0. and g.enemies.any(func(z):return asleep(z) and z.get_meta("den",-1)==lot.address)
	if sheet:
		sheet.visible=dim>.01
		if sheet.visible:
			var m=sheet.material_override
			m.set_shader_parameter("eye",me)
			m.set_shader_parameter("aim",g.aim.normalized())
			m.set_shader_parameter("reach",g.lamp.spot_range+.4)
			m.set_shader_parameter("amount",dim*.72)
			m.set_shader_parameter("flash",clampf(g.flash_light.light_energy*.12,0.,.5))

# ---------------------------------------------------------------- the herd
func vacant(g,p):return g.flow.has(g.nav_cell(p)) and g.resolve(p,.45).is_equal_approx(p)

func cars(g):
	return g.arena.wreckage.targets.filter(func(t):return t.kind=="car" and t.intact and t!=g.convoy.vehicle)

func places(g,shape):
	var out=[]
	match shape:
		"queue":
			for lot in g.op.front.lots.list:
				if lot.state!=Lots.QUIET:continue
				var way=lot.p.direction_to(lot.porch)
				out.append([lot.porch-way*.55,(-way).angle()])
		"car":
			for t in cars(g):out.append([t.pos,-t.yaw])
	if not out:
		for i in 90:
			var a=rng.randf()*TAU
			var p=start+Vector2.from_angle(a)*rng.randf_range(22.,44.)
			if vacant(g,p):out.append([p,a+PI*.5])
	return out

# Seats of a shape: habit, place, direction to look at.
func seats(g,shape,at,angle,many):
	var out=[]
	var way=Vector2.from_angle(angle)
	var side=way.orthogonal()
	for i in many:
		match shape:
			"queue":out.append(["knock" if i==0 else "stand",at-way*1.15*i+side*.16*sin(i*2.3),way])
			"file":out.append(["march",at-way*1.25*i,way])
			"rows":out.append(["stand",at+side*1.35*(i%3-1)-way*1.4*(i/3),way])
			"shore":
				var v=way.rotated((i-(many-1)*.5)*.42)
				out.append(["stand",at-v*(2.3+.3*(i%2)),v])
			"circle":
				var v=way.rotated(i*TAU/many)
				out.append(["pray",at+v*1.75,-v])
			"meal":
				var v=way.rotated(i*TAU/many)
				out.append(["eat",at+v*1.38,-v])
			"car":
				var s=1. if i%2 else -1.
				out.append(["bang",at+side*s*1.72+way*(.95*(i/2)-.95),-side*s])
	return out

# The nearest standing room for a seat, null when something is in the way.
func seat(g,shape,at) -> Variant:
	var p=at if shape=="car" and g.resolve(at,.3).is_equal_approx(at) else g.resolve(at,.4)
	return p if p.distance_to(at)<=.7 and g.flow.has(g.nav_cell(p)) else null

func herd(g,me,n):
	if n.herd>1:return
	var id=Tactics.HABITAT[g.op.s.map]
	var shape=n.get("shape",SHAPES[id])
	if n.herd==1:
		var mine=g.enemies.filter(func(z):return z.health>0 and z.get_meta("den",-1)==HERD_DEN)
		if mine.is_empty() or not mine.all(asleep):n.herd=2
		elif me.distance_to(g.flat(mine[0]))>40. or g.expedition.phase>2 and me.distance_to(g.flat(mine[0]))>20.:
			n.at=g.flat(mine[0])
			for z in mine:gone(g,z)
			n.herd=0
		return
	if g.expedition.phase>2 or g.op.front.lots.list.is_empty():return
	if n.at==Vector2.INF:
		var list=places(g,shape)
		var best=null
		for row in list:
			var d=row[0].distance_to(start)
			if d<19. or d>64. or best and absf(d-32.)>=absf(best[0].distance_to(start)-32.):continue
			if seats(g,shape,row[0],row[1],4).filter(func(s):return seat(g,shape,s[1])!=null).size()>=3:best=row
		if best==null:
			# No door or car with room around it: they gather over a carcass instead.
			if shape in ["queue","car"]:n.shape="meal"
			elif clock>8.:n.herd=2
			return
		n.at=best[0]
		n.yaw=best[1]
	var dist=me.distance_to(n.at)
	if dist>31. or Horde.seen(g,n.at):return
	var made=0
	var last=null
	var pool=Tactics.LOCALS[id][0]
	for s in seats(g,shape,n.at,n.yaw,HERD[clampi(g.room,0,3)]):
		var p=seat(g,shape,s[1])
		if p==null:continue
		if not g.op.threat.spawn(g,p,0,false,pool[(made*2+g.room)%pool.size()]):break
		var z=g.enemies.back()
		z.set_meta("den",HERD_DEN)
		var extra={"lead":last} if s[0]=="march" else {}
		if s[0]=="eat":extra.from=n.at
		lull(g,z,s[0],p,atan2(s[2].x,s[2].y),FOREVER,extra)
		last=z
		made+=1
	if made:
		n.herd=1
		if shape=="meal":Rags.carcass(g,n.at,n.yaw)
	elif clock>20.:n.herd=2

# An infected that just wandered in finds something to do near the place where
# it appeared. Never moved to a spot the player can see.
func settle(g,z,phase):
	if not live(g):return false
	if phase>0 or z.kind not in [1,2,3,4,5] or z.crippled or z.has_meta("sleep") or z.mutation>=21 or z.has_meta("assault"):return true
	var p=g.flat(z)
	var far=p.distance_to(g.flat(g.player))
	if far<10. or rng.randf()>.8:return true
	var near=func(q):return q.distance_to(p)<10. and not Horde.seen(g,q) and vacant(g,q)
	var options=[["stand",p,rng.randf()*TAU,{}],["march",p,rng.randf()*TAU,{}]]
	for t in cars(g):
		var axis=Vector2(0,1).rotated(-t.yaw)
		for s in [-1.,1.]:
			var q=t.pos+axis*s*1.75
			if near.call(q):options.append(["bang",q,atan2(-axis.x*s,-axis.y*s),{}])
	for lot in g.op.front.lots.list:
		var way=lot.porch.direction_to(lot.door)
		var q=lot.porch+way*.5
		if not dark(lot) and near.call(q):options.append(["knock",q,atan2(way.x,way.y),{}])
	var meals=g.feel.entrances.meals
	if meals.size()<4:
		var from=p+Vector2.from_angle(rng.randf()*TAU)*.75
		options.append(["eat",p,atan2(from.x-p.x,from.y-p.y),{"from":from}])
	var pick=options[rng.randi_range(0,options.size()-1)]
	if options.size()>3 and pick[0]=="stand":pick=options.back()
	if pick[0]=="eat":meals.append(Rags.carcass(g,pick[3].from,rng.randf()*TAU))
	lull(g,z,pick[0],pick[1],pick[2],rng.randf_range(18.,30.),pick[3])
	return true

# ---------------------------------------------------------------- one quiet body
func bothered(g,z,kind,p,yaw):
	for a in g.op.threat.sounds:
		if p.distance_to(a[0])<a[2]:return true
	var me=g.flat(g.player)
	var d=p.distance_to(me)
	if kind=="doze":return d<.8 or g.dash_time>0. and d<4.6
	var facing=Vector2(sin(yaw),cos(yaw)).dot(p.direction_to(me))
	var far=(6.2 if kind in ["eat","pray","bang","knock"] else 7.4)*g.op.weather.sight*(1. if facing>-.1 else .62)
	return d<far and g.shot_limit(p,p.direction_to(me),d)>=d-.4

func rouse(g,z,kind,row):
	z.remove_meta("sleep")
	z.remove_meta("habit")
	row.woke=0.
	if z.has_meta("den"):
		var den=z.get_meta("den")
		for o in g.enemies:
			if o==z or o.get_meta("den",-1)!=den or not asleep(o) or not o.feel.has("enter"):continue
			var other=o.feel.enter[2]
			if not other.has("wake"):other.wake=rng.randf_range(.35,1.3)
	g.sound.warning(g.feel.voice(z),g.flat(z)-g.flat(g.player),-13.,rng.randf_range(.9,1.1))

func hear(g,p,key,db,pitch=1.):
	var off=p-g.flat(g.player)
	if off.length()<21.:g.sound.warning(key,off,db-off.length()*.35,pitch)

# True while the habit owns the body for this frame.
func step(g,z,dt):
	var e=z.feel.enter
	var kind=e[0]
	var row=e[2]
	e[1]+=dt
	var t=e[1]
	var p=row.p
	var flat_out=kind=="doze" and row.get("back",false)
	if row.has("woke"):
		row.woke+=dt
		z.cooldown=maxf(z.cooldown,.4)
		z.position=g.surface(p)
		z.animate(dt,0.,0.)
		if flat_out and row.woke<.6:
			var u=smoothstep(0.,.6,row.woke)
			z.rotation.x=-1.5*(1.-u)
			z.position.y+=.17*(1.-u)
			g.feel.entrances.crouch(z,u)
			return true
		z.rotation.x=0.
		z.feel.erase("enter")
		if kind in ["doze","eat","pray"]:g.feel.entrances.begin(g,z,"rise",{"from":p-Vector2(sin(row.yaw),cos(row.yaw))*.5})
		return true
	if not z.has_meta("sleep") or z.health<z.vitality:
		rouse(g,z,kind,row)
		return true
	if row.has("wake"):
		row.wake-=dt
		if row.wake<=0.:
			rouse(g,z,kind,row)
			return true
	else:
		row.look-=dt
		if row.look<=0.:
			row.look=.16
			if bothered(g,z,kind,p,row.yaw):row.wake=rng.randf_range(.02,.22)
	var s=row.seed
	z.rotation.y=row.yaw
	z.position=g.surface(p)
	if kind!="march":z.animate(dt,0.,0.)
	var beat=0
	match kind:
		"doze":
			var breath=sin(t*1.5+s)
			var stir=1.-smoothstep(1.2,2.6,p.distance_to(g.flat(g.player)))
			if flat_out:
				z.rotation.x=-1.5
				z.position.y+=.17
				z.torso.rotation.x+=.045*breath
				z.head.rotation.y=.5*sin(s)+.35*stir*sin(t*2.3)
				for i in 2:z.arms[i].rotation=Vector3(-.12,0.,(i*2-1)*(.55+.2*sin(s+i)))
			else:
				g.feel.entrances.crouch(z,1.)
				z.torso.rotation.x+=.1+.05*breath
				z.torso.rotation.z=.09*sin(t*.7+s)
				z.head.rotation.x=.62-.5*stir
				z.head.rotation.y=.3*stir*sin(t*2.1)
				for i in 2:z.arms[i].rotation=Vector3(-.35-.05*breath,0.,(i*2-1)*.12)
			beat=floori((t+s)/4.2)
			if beat!=e[3]:hear(g,p,"rasp%d"%(beat%2),-24.,.6)
		"eat":
			g.feel.entrances.crouch(z,1.)
			z.torso.rotation.x+=.13*sin(t*9.)
			z.head.rotation.x+=.24*sin(t*13.)
			for i in 2:z.arms[i].rotation.x=-1.15-.3*sin(t*9.)*(i*2-1)
			beat=floori(t/2.6)
			if beat!=e[3]:hear(g,p,"feed",-15.)
		"pray":
			g.feel.entrances.crouch(z,1.)
			var bow=.5+.5*sin(t*1.4)
			z.torso.rotation.x+=.45*bow-.35
			z.head.rotation.x=.3*bow-.35
			for i in 2:z.arms[i].rotation=Vector3(-2.2+1.2*bow,0.,(i*2-1)*.25)
			beat=floori((t+s)/5.)
			if beat!=e[3] and beat%3==0:hear(g,p,"rasp1",-22.,.7)
		"stand":
			z.torso.rotation.x+=.12+.04*sin(t*1.1+s)
			z.torso.rotation.z=.08*sin(t*.8+s)
			z.head.rotation.x=.4 if fposmod(s,1.)<.6 else -.45
			z.head.rotation.z=.28*sin(s*3.)
			for i in 2:z.arms[i].rotation.x=-.1+.06*sin(t+i*2.+s)
			beat=floori((t+s)/6.)
			if beat!=e[3] and beat%2==0:hear(g,p,"rasp0",-23.,.8)
		"knock","bang":
			var car=kind=="bang"
			var pace=.62 if car else .85
			var rest=floori((t+s)/pace)%7>(4 if car else 2)
			var hit=exp(-fposmod(t+s,pace)*(5. if car else 7.))
			var which=floori((t+s)/pace)%2
			z.torso.rotation.x+=.22+.1*hit*float(not rest)
			z.head.rotation.x=.25
			for i in 2:z.arms[i].rotation.x=-1.45 if rest else (-1.35-.75*(1.-hit) if i==which else -1.5)
			beat=floori((t+s)/pace)
			if beat!=e[3] and not rest:hear(g,p,"metal" if car else "knock",-18.,.62 if car else .8+.05*(beat%3))
		"march":
			var lead=row.get("lead")
			var way=Vector2(sin(row.yaw),cos(row.yaw))
			var speed=.72
			if is_instance_valid(lead) and asleep(lead) and lead.feel.has("enter"):
				var gap=p.distance_to(lead.feel.enter[2].p)
				way=p.direction_to(lead.feel.enter[2].p)
				speed=clampf((gap-1.1)*1.6,0.,1.1)
			elif not vacant(g,p+way*1.3):
				row.yaw+=dt*1.7*(1. if s<PI else -1.)
				speed=.2
				way=Vector2(sin(row.yaw),cos(row.yaw))
			var q=g.resolve(p+way*speed*dt,.32)
			if speed>.05:row.yaw=lerp_angle(row.yaw,atan2(way.x,way.y),1.-exp(-dt*4.))
			z.animate(dt,speed*1.4,0.)
			z.head.rotation.x+=.28
			row.p=q
			z.position=g.surface(q)
			z.get_meta("habit")[1]=q
			z.get_meta("habit")[2]=row.yaw
			beat=floori((t+s)/5.)
			if beat!=e[3] and beat%2==0:hear(g,p,"rasp0",-22.,.75)
	e[3]=beat
	return true

# ---------------------------------------------------------------- the last run
static func remember(g):
	if g.op.s.map<0 or g.convoy.driving:return
	g.account.fallen={"map":g.op.s.map,"at":[g.player.position.x,g.player.position.z],"job":g.op.s.job,"gun":g.gun}

func remains(g,n):
	var f=g.account.get("fallen",{})
	if body or n.took or f.is_empty() or int(f.map)!=g.op.s.map:return
	if n.bones==Vector2.INF:
		var p=g.loot_position(Vector2(f.at[0],f.at[1]))
		if not vacant(g,p) or p.distance_to(start)<7.:p=g.loot_position(start+Vector2(8.5,-3.))
		n.bones=p
	body=g.make_actor(0,n.bones)
	var kit=g.Actor.Wardrobe
	var o=kit.bare("j%d"%int(f.job))
	kit.dress(body,o)
	body.equip(int(f.gun),[])
	if body.fabric:body.fabric.set_shader_parameter("grime",Vector4(.34,.35,0.,0.))
	body.rotation.y=2.2
	body.Poses.fall(body,1,1.)
	for i in 60:body.animate(.05,0.,0.)
	body.position.y+=g.surface(n.bones).y-body.position.y if body.position.y<g.surface(n.bones).y else 0.

func mourn(g):
	notes(g).took=true
	g.account.fallen={}
	var pay=12+4*g.room
	g.scrap+=pay
	g.notify_player("YOUR LAST RUN    +%d SCRAP"%pay)
	g.sound.play("pickup")
	g.expedition.dirty=true

# ---------------------------------------------------------------- radio
static func toward(from,to):return WAY[posmod(roundi((to-from).angle()/(TAU/8.)),8)]

func radio(g,me,n):
	if n.said>=2 or g.story.radio_time>0. or g.expedition.phase>2 or g.convoy.driving:return
	if clock<(11. if n.said==0 else 34.):return
	n.said+=1
	if n.said==1:
		var gun=null
		for r in g.bag.s.ground:
			if r.kind=="gun" and (gun==null or me.distance_squared_to(r.pos)<me.distance_squared_to(gun.pos)):gun=r
		if gun and me.distance_to(gun.pos)>7.:g.story.say(g,"SOMEBODY LEFT A GUN    /    "+toward(me,gun.pos))
		return
	var best=null
	for lot in g.op.front.lots.list:
		if dark(lot) and lot.address==clues.home:
			best=lot
			break
		if dark(lot) and not lot.s.done and (best==null or me.distance_squared_to(lot.p)<me.distance_squared_to(best.p)):best=lot
	if best:g.story.say(g,"DARK HOUSE    /    "+toward(me,best.p)+"    /    THEY SLEEP, DO NOT SHOOT")
