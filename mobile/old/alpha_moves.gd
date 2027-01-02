extends RefCounted
# Attacks that need more than one blow on marked ground: slow shots, a sweeping
# beam, thrown wrecks, a grab, chains of blows, and what they leave behind.
# alpha.gd still owns the schedule and the way out. Everything here is stored as
# plain values and its nodes are rebuilt on demand, so a save keeps the attack.
const Mark=preload("res://old/telegraph.gd")
const Geo=preload("res://old/geometry.gd")
# What phase three adds. Indexed like Catalog.BOSSES. The last four use FINAL.
const RAGE=[
	["stampede","hurl"],["grab","batter"],["grab","frenzy"],["quake","hurl"],
	["spikes","regrow"],["hurl","quake"],["stampede","quake"],["reap","grab"],
	["drum","beam"],["fan","beam"],["trail","volley"],["beam","spikes"],
	["beam","fan"],["trail","beam"],["quake","volley"],["rain","drum"],
	["volley","regrow"],["volley","grab"],["grab","frenzy"],["spikes","regrow"],
	["fan","grab"],["rain","fan"],["regrow","grab"],["volley","rain"],
	["pounce","grab"],["undermine","quake"],["frenzy","pounce"],["stalk","grab"],
	["flicker","fan"],["stampede","grab"],
	["beam","fan"],["rain","volley"],["quake","hurl"],["rain","hurl"],
	["regrow","quake"],["beam","volley"]]
const SPARE=["quake","fan"]
# Blows that follow each other without the usual pause. A long recovery ends them.
const CHAINS={"stampede":["charge","charge","charge"],"batter":["bash","bash"],"frenzy":["rush","sweep","sweep"],
	"reap":["rush","execute","execute"],"pounce":["leap","leap","leap"],"undermine":["burrow","burrow"],
	"stalk":["ambush","ambush"],"flicker":["blink","blink","blink"]}
const KINDS=["quake","grab","trail","hurl","drum","rain","spikes","fan","volley","beam","regrow","silence"]
const OWN=["fan","volley","beam"]
const CHANNEL=["regrow","silence"]
const TIME={"quake":1.5,"grab":1.45,"trail":1.54,"hurl":1.75,"drum":1.75,"rain":1.4,"spikes":1.4,"fan":1.3,"volley":1.3,"beam":1.5,"regrow":2.4,"silence":2.2}
# none, cold, energy, bio, fire. Same numbers as the signs in telegraph.gd.
const TINT=["ff4e2b","bfe6ff","74dbff","c2e954","ff9b34"]
const THEME=[0,0,0,0,0,0,0,0,4,2,3,1,3,4,2,4,3,3,0,3,0,3,0,3,0,0,0,0,2,0,0,0,0,0,0,2,3,0,3,2]
const RAIN=["impact","frost","shock","spores","fire"]
# What drives the phases besides health.
const CAUSE=["organ","armor","organ","organ","armor","time","organ","time","organ","organ","time","organ","organ","time","organ","time",
	"kin","kin","feast","organ","time","time","organ","kin","time","organ","time","time","time","time","kin","kin","time","kin","armor","organ","time","organ","kin","organ","organ","kin","armor","time"]
const SIGNS={"organ":"ORGAN LOST","armor":"ARMOR BROKEN","kin":"ESCORT LOST","time":"ENRAGED","feast":"WELL FED"}
const SPEED=5.6      # shots, a little faster than a walk
const FAR=10.
const BEAM=7.4
const ARC=1.95
const TURN=.92
const HOLD=2.6
const JAM=10.
var salvos=[]
var wrecks=[]
var routes=[]
var falls=[]
var fling=[]
var jam=0.
var spark=0.
var signs=preload("res://old/alpha_signs.gd").new()
var deaths=preload("res://old/alpha_deaths.gd").new()
static var stock={}

static func theme(id):return THEME[id] if id<THEME.size() else 0
static func rage(id,deck):
	var more=RAGE[id] if id<RAGE.size() else SPARE
	return [more[0],deck[0],deck[1],more[1]]+deck.slice(2)
static func look(id):return [TINT[theme(id)],theme(id)]

func clear(g):
	for s in salvos:drop_salvo(s)
	for w in wrecks:
		g.arena.walls.erase(w.get("wall"))
		if is_instance_valid(w.get("node")):w.node.queue_free()
	for r in routes:lose(r)
	for f in falls:
		if is_instance_valid(f[3]):f[3].queue_free()
	salvos=[]
	wrecks=[]
	routes=[]
	falls=[]
	fling=[]
	jam=0.
	signs.clear()
	deaths.clear()

func pack():
	var shots=salvos.map(func(s):
		var row=s.duplicate(true)
		row.erase("nodes")
		row.erase("mark")
		return row)
	return {"shots":shots,"wrecks":wrecks.map(func(w):return [w.p,w.yaw,w.style,w.tint,w.hp,w.solid,w.life]),"routes":routes.map(func(r):return [r.p,r.left,r.time]),"jam":jam,"things":signs.pack()}

func restore(g,data):
	clear(g)
	for row in data.get("shots",[]):salvos.append(row.duplicate(true))
	for w in data.get("wrecks",[]):place(g,w[0],w[1],w[2],w[3],w[4],w[5],w[6])
	for r in data.get("routes",[]):routes.append({"p":r[0],"left":r[1],"time":r[2]})
	jam=data.get("jam",0.)
	signs.restore(g,data.get("things",[]))

# ---- Phases ----------------------------------------------------------------
func phase(z,a,now,dt):
	var id=z.get_meta("boss")
	var cause=CAUSE[id] if id<CAUSE.size() else "time"
	a.age=a.get("age",0.)+dt
	if z.shield>0.:a.armored=true
	var steps=0
	match cause:
		"organ":steps=int(a.organs[0]<=0.)+int(a.organs[1]<=0.)
		"armor":steps=int(a.get("armored",false) and z.shield<=0.)
		"kin":steps=int(a.get("kin",0.)/3.)
		"feast":steps=2-a.meals
		"time":steps=int(a.age/55.)
	steps=mini(2,steps)
	a.why=SIGNS[cause] if steps>now else ""
	return maxi(now,steps)

func fallen(g,z):
	if z.has_meta("alpha_state"):
		var who=g.attack_id(z)
		for s in salvos.duplicate():
			if s.boss==who:
				salvos.erase(s)
				drop_salvo(s)
		# The noise dies away instead of ending with the last shot.
		if z.get_meta("boss")==35:jam=minf(jam,4.)
		signs.fallen(g,z)
		deaths.start(g,z)
		return
	for foe in g.enemies:
		if not foe.has_meta("alpha_state"):continue
		var a=foe.get_meta("alpha_state")
		a.kin=a.get("kin",0.)+(1. if z.get_meta("reinforcement","") in ["boss","nest"] else .25)

# ---- Choosing and aiming ---------------------------------------------------
func swap(g,z,a,move,p,target):
	var d=p.distance_to(target)
	match move:
		"fan","volley":if d>FAR-1.:return "charge"
		"beam":if d>BEAM:return "charge"
		"grab":if d>7.4 or g.convoy.driving:return "charge"
		"quake":if d>9.:return "charge"
		"hurl","drum":if d<2.7:return "crush"
		"regrow":
			if a.get("regrown",0)>=2 or (a.organs.min()>0. and z.shield>60.):return "slam" if d<3. else "quake"
		"silence":if jam>0. or a.get("mutes",0)>=3:return "bolt"
	return move

func aim(g,z,a,move,p,target):
	var dir=p.direction_to(target) if p.distance_to(target)>.1 else Vector2(sin(z.rotation.y),cos(z.rotation.y))
	a.aim=dir.angle()
	match move:
		"quake","grab":
			var length=minf(p.distance_to(target)+(1.1 if move=="grab" else 1.6),7.8 if move=="grab" else 9.6)
			return p+dir*maxf(.6,g.shot_limit(p,dir,length)-.3)
		"hurl","drum","rain","spikes":
			if move=="hurl":a.prop=pick(g,z,p)
			elif move=="drum":a.prop=["drum","b3472c"]
			elif move=="rain":a.prop=["rock",TINT[theme(z.get_meta("boss"))]]
			return g.resolve(target+g.walking.limit_length(1.)*.9,.4)
		"fan","volley":a.rays=spread(g,move,p,a.aim)
		"beam":
			# It starts on the side with more room to run out of the arc.
			a.side=1. if g.shot_limit(target,dir.orthogonal(),4.)>=g.shot_limit(target,-dir.orthogonal(),4.) else -1.
	if move in CHANNEL:a.channel=z.vitality*.055
	return p

func spread(g,move,p,at):
	var rays=[]
	for k in (5 if move=="fan" else 7):
		var turn=(k-2)*.34
		var wait=0.
		if move=="volley":
			# The second wave fills the gaps of the first.
			turn=(k-1)*.4 if k<3 else (k-4.5)*.4
			wait=0. if k<3 else .72
		rays.append([at+turn,g.shot_limit(p,Vector2.from_angle(at+turn),FAR),wait*SPEED,true])
	return rays

func marker(g,z,a,who):
	var id=z.get_meta("boss")
	if a.cast=="beam":
		var n=Mark.wedge(g,g.level,a.to,BEAM,TINT[theme(id)],a,a.aim,ARC*a.side,TURN,who)
		n.shade(Mark.sector(g,a.to,BEAM,a.aim,ARC))
		return n
	return Mark.fan(g,g.level,a.to,a.rays,FAR,TINT[theme(id)],a,a.aim,SPEED,who)

# Hazard rows for the way out: first and last moment, centre, radius, lane start.
func zones(a,now):
	var list=[]
	if a.cast=="beam":
		for k in 18:
			var way=Vector2.from_angle(a.aim+a.side*ARC*((k+.5)/18.-.5))
			var t=now+ARC/TURN*k/18.
			if t+.2<0.:continue
			list.append([maxf(0.,t-.1),t+ARC/TURN/18.+.1,a.to+way*BEAM,.45,a.to])
	elif a.has("rays"):list=lanes(a.to,a.rays,now)
	return list

func lanes(p,rays,now):
	var list=[]
	for ray in rays:
		if not ray[3]:continue
		var way=Vector2.from_angle(ray[0])
		for k in 3:
			var t=now+(ray[2]+ray[1]*k/3.)/SPEED
			if t+ray[1]/3./SPEED<0.:continue
			list.append([maxf(0.,t-.1),t+ray[1]/3./SPEED+.1,p+way*ray[1]*(k+1)/3.,.46,p+way*ray[1]*k/3.])
	return list

func flying_zones():
	var list=[]
	for s in salvos:list.append_array(lanes(s.from,s.rays,-s.ran))
	return list

func echoes(z,a,way,pair):
	var id=z.get_meta("boss")
	var p=a.to
	var list=[]
	match a.cast:
		"quake":list.append([p,"shock" if theme(id)==2 else "impact",2.1,1.02,11])
		"rain":
			for k in 4:list.append([p+way.rotated(TAU*k/4.+.6)*2.75,RAIN[theme(id)],1.45,.98+.27*k,10])
		"spikes":
			for j in 2:list.append([p+pair[j]*2.5,"spike",1.35,1.02+.2*j,10])
		"trail":
			var bio=theme(id)==3
			for k in (2 if bio else 3):
				var spot=p.lerp(a.from,(.18+.52*k) if bio else .1+.36*k)
				list.append([spot,"acid" if bio else "fire",1.9 if bio else 1.15,1.+.16*k,8])
	return list

# ---- The attack itself -----------------------------------------------------
# Things that move while the ground is marked: the prop, the wave, the claw.
func windup(g,z,a,t,last,dt):
	if a.cast in OWN or a.cast in ["quake","grab"]:z.rotation.y=lerp_angle(z.rotation.y,PI*.5-a.aim,1.-exp(-dt*9.))
	if a.cast in ["hurl","drum","rain"]:carry(g,z,a,t)
	elif a.cast in ["fan","volley","beam"]:gather(g,z,a,t,dt)
	elif a.cast in ["quake","grab"] and t>=.65:
		var ratio=smoothstep(.65,1.,t)
		var run=a.from.distance_to(a.to)
		var hit=Mark.in_strip(a.from,a.to,g.flat(g.player),run*(last-1.),run*(ratio-1.))
		if a.cast=="quake":
			ripple(g,a,last,ratio)
			if hit:g.injure(18,"ALPHA",a.from.lerp(a.to,last),g.attack_id(z),"quake")
			g.op.team.lane(g,a.from,a.to,run*(last-1.),run*(ratio-1.),18,"quake",g.attack_id(z))
		else:
			reach(g,z,a,run*ratio)
			if hit and seize(g,z,a):a.time=0.

func ripple(g,a,last,ratio):
	var run=a.from.distance_to(a.to)
	for k in range(int(run*last/.8),int(run*ratio/.8)):
		var p=a.from.lerp(a.to,(k+.6)*.8/run)
		var side=a.from.direction_to(a.to).orthogonal()*(1. if k%2 else -1.)
		g.arena.terrain.impact(p,.3)
		g.pyro.emit(g.Pyro.DUST,g.surface(p,.3),g.world(side*.8,1.7),.95,.8,.05,.7)
		for j in (1 if g.reduced else 2):
			g.arena.wreckage.fragment(g,g.surface(p,.25),side*(1.1-2.2*j),2.6+.3*(k%3),0,["433d42","796e67","755035"][k%3],.34+.1*(k%2),0.)
		if k%3==0:g.sound.warning("crush",p-g.flat(g.player),-12.,.7)

# The first instant after the warning. True keeps the attack running.
func open(g,z,a):
	if a.cast=="beam":
		a.act=ARC/TURN
		a.ran=0.
		g.sound.play("shock" if theme(z.get_meta("boss")) in [1,2] else "flame")
		return true
	if a.cast=="grab" and a.get("caught",false):
		a.act=HOLD
		a.ran=0.
		a.free=0.
		a.squeeze=.8
		a.rolls=g.op.s.rolls
		a.push=Vector2.ZERO
		if is_instance_valid(z.marker):z.marker.queue_free()
		z.marker=null
		return true
	return false

func act(g,z,a,dt):
	if a.cast=="beam":sweep(g,z,a,dt)
	else:hold(g,z,a,dt)

func launch(g,z,a):
	var s={"time":0.,"ran":0.,"from":a.to,"rays":a.rays.duplicate(true),"boss":g.attack_id(z),"skin":theme(z.get_meta("boss")),"id":z.get_meta("boss"),"aim":a.aim,"move":"fan","power":13 if a.cast=="fan" else 11,"who":a.get("slot",0)}
	# The mark stays under the shots and closes behind them.
	if is_instance_valid(z.marker):
		s.mark=z.marker
		s.mark.source=s
		z.marker=null
	salvos.append(s)
	g.sound.play("spit" if s.skin in [0,3,4] else "shock")

# Extra results of a blow that has just landed.
func land(g,z,a):
	var id=z.get_meta("boss")
	match a.cast:
		"hurl":
			var yaw=a.from.angle_to_point(a.to)+.7
			g.arena.wreckage.scatter(g,g.surface(a.to,.6),a.from.direction_to(a.to),"car" if a.prop[0]=="car" else "drum",a.prop[1],9)
			g.sound.play("boom")
			place(g,a.to,yaw,a.prop[0],a.prop[1])
		"drum":
			g.burst(a.to,.8)
			g.sound.play("boom")
			g.arena.wreckage.scatter(g,g.surface(a.to,.6),Vector2.ZERO,"drum",a.prop[1],8)
		"quake":g.arena.wreckage.pressure(g,a.to,2.2,96.)
		"spikes":raise(g,a.to,g.attack_id(z))
		"rain":
			for row in g.op.threat.pending.slice(-4):
				if row[6]==g.attack_id(z):falls.append([row[0],row[1],theme(id),null])
	drop_props(z)

func aura(g,z,a):
	var p=g.flat(z)
	if a.cast=="silence":
		a.mutes=a.get("mutes",0)+1
		jam=JAM
		g.beam(z.position+Vector3.UP*2.4,z.position+Vector3.UP*19.,.16,"96faff",.7)
		g.story.say(g,"SIGNAL JAMMED    /    EXTRACTION STOPPED")
		g.sound.play("shock")
		return
	a.regrown=a.get("regrown",0)+1
	var i=0 if a.organs[0]<=0. else 1
	if a.organs[i]<=0.:
		a.organs[i]=z.vitality*.07
		z.sockets[i].visible=true
	else:z.shield=minf(190.,z.shield+100.)
	for j in 12:g.particle(z.position+Vector3(0,1.4,0)+g.world(Vector2.from_angle(j*.52)*.8),g.world(Vector2.from_angle(j*.52)*-1.2,1.),.12,"d7d064",.7,false)
	g.sound.play("howl")

# Enough damage breaks the channelled actions.
func interrupt(g,z,a,damage):
	if a.cast not in CHANNEL or a.get("channel",0.)<=0.:return false
	a.channel-=damage
	if a.channel>0.:return false
	g.add_float(g.flat(z),"INTERRUPTED","ffb73a",26)
	return true

# A lost organ loosens the grip and cuts the beam short.
static func breaks(a):return a.has("sig") or a.cast in ["grab","beam"] and a.get("act",0.)>0.

func finish(z,a):
	a.erase("sig")
	a.act=0.
	a.ran=0.
	a.caught=false
	if a.cast=="grab" and a.get("free",0.)>=1.:a.rest=1.9
	elif a.cast=="beam":a.rest=1.5
	a.free=0.
	if a.get("queue",[]):
		a.rest=.28
		z.set_meta("ability",.05)
	elif a.get("chained",false):
		a.chained=false
		a.rest=1.7
	a.erase("rays")

# ---- Sweeping beam ---------------------------------------------------------
func sweep(g,z,a,dt):
	var before=a.ran
	a.ran+=dt
	a.act=maxf(0.,a.act-dt)
	var turn=a.aim+a.side*(a.ran*TURN-ARC*.5)
	z.rotation.y=PI*.5-turn
	var p=a.to
	var at=g.flat(g.player)
	var d=maxf(.5,p.distance_to(at))
	var u=angle_difference(a.aim,(at-p).angle())*a.side+ARC*.5
	if g.dash_time<=0. and u>before*TURN-.3/d and u<a.ran*TURN+.3/d and is_instance_valid(z.marker) and Mark.inside(p,z.marker.table,at):
		var hp=g.player.health
		g.injure(17,"ALPHA",p,g.attack_id(z),"beam")
		if g.player.health<hp:taint(g,z)
	if is_instance_valid(z.marker):g.op.team.sweep(g,p,a.aim-a.side*ARC*.5,a.side,before*TURN,a.ran*TURN,17,"beam",g.attack_id(z),z.marker.table)
	var skin=theme(z.get_meta("boss"))
	var way=Vector2.from_angle(turn)
	var i=int(fposmod(turn/TAU,1.)*Mark.RAYS)%Mark.RAYS
	var end=maxf(1.,lerpf(z.marker.table[i],z.marker.table[(i+1)%Mark.RAYS],.5)) if is_instance_valid(z.marker) else BEAM
	var node=prop(g,z,"ray")
	ray(node,skin,z.position+g.world(way*.7,1.75*z.scale.y*.75),g.surface(p+way*minf(end,2.1),.22),g.surface(p+way*end,.22),a.ran)
	spark-=dt
	if spark<=0.:
		spark=.07 if g.reduced else .04
		var spot=p+way*g.pyro.rng.randf_range(1.4,end)
		if skin==4:
			g.pyro.emit(g.Pyro.TONGUE,g.surface(spot,.3),g.world(way*1.6,.7),.9,.5,.9,.9)
			g.pyro.emit(g.Pyro.TONGUE,g.surface(p+way*end*.96,.3),g.world(way*.6,1.1),1.2,.6,.9,.9)
		else:
			g.particle(g.surface(spot,.25),g.world(way.orthogonal()*g.pyro.rng.randf_range(-2.,2.),2.4),.08,TINT[skin],.4,true)
			g.pyro.emit(g.Pyro.DUST,g.surface(p+way*end*.97,.2),g.world(way*.5,1.),.7,.5,.1,.5)
		g.stain(p+way*end*g.pyro.rng.randf_range(.3,.98),.42,["3a2a26","cfe6ee","2d3440","6d7f2c","2c211d"][skin],7.)

func taint(g,z):
	match theme(z.get_meta("boss")):
		1:g.op.s.slow=maxf(g.op.s.slow,1.6)
		2:g.op.build.s.cool+=.8
		3:g.armor=maxi(0,g.armor-1)
		0:if z.get_meta("boss")==30:g.op.s.slow=maxf(g.op.s.slow,1.2)
	if z.get_meta("boss")==20:z.health=minf(z.vitality,z.health+z.vitality*.02)

func ray(node,skin,mouth,bend,end,t):
	for k in 2:
		var from=[mouth,bend][k]
		var to=[bend,end][k]
		var along=to-from
		if along.length()<.1:continue
		var turn=Basis(Quaternion(Vector3.UP,along.normalized()))
		for j in 2:
			var part=node.get_child(k*2+j)
			part.mesh=stick(TINT[skin],j)
			var wide=([.20,.40][j])*(1.+.16*sin(t*47.+k*2.+j))
			part.transform=Transform3D(turn*Basis.from_scale(Vector3(wide,along.length(),wide)),(from+to)*.5)

static func stick(tint,glow):
	var key="stick"+tint+str(glow)
	if not stock.has(key):
		var m=CylinderMesh.new()
		m.top_radius=.5
		m.bottom_radius=.5
		m.height=1.
		m.radial_segments=7
		m.rings=1
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color(tint,.42) if glow else Color(tint).lerp(Color.WHITE,.72)
		if glow:
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		m.material=mat
		stock[key]=m
	return stock[key]

# A glow in the mouth, so a shot or a beam is visible before the ground is read.
func gather(g,z,a,t,_dt):
	var skin=theme(z.get_meta("boss"))
	var way=Vector2.from_angle(a.aim)
	var node=prop(g,z,"orb")
	node.mesh=orb(skin)
	node.position=z.position+g.world(way*.8,1.55*z.scale.y*.75)
	node.scale=Vector3.ONE*(.35+1.1*t+.12*sin(t*60.))
	node.rotation=Vector3(t*9.,t*13.,0.)

# ---- Grab and struggle -----------------------------------------------------
func reach(g,z,a,length):
	var way=a.from.direction_to(a.to)
	var node=prop(g,z,"claw")
	var root=z.position+g.world(way*.45,1.35)
	var tip=g.surface(a.from+way*maxf(.6,length),.75)
	arm(node,z,root,tip)

func arm(node,z,root,tip):
	var way=(tip-root)
	if way.length()<.05:return
	var turn=Basis(Quaternion(Vector3.UP,way.normalized()))
	var hook=z.get_meta("boss") in [2,7]
	node.get_child(0).mesh=claw("chain" if hook else "tendril")
	node.get_child(0).transform=Transform3D(turn*Basis.from_scale(Vector3(1.,way.length(),1.)),(root+tip)*.5)
	node.get_child(1).mesh=claw("hook" if hook else "hand")
	node.get_child(1).transform=Transform3D(turn,tip)

func seize(g,z,a):
	if a.get("caught",false) or g.dash_time>0. or g.hurt>0. or g.convoy.driving:return false
	a.caught=true
	a.grip=a.from.distance_to(g.flat(g.player))
	g.injure(8,"ALPHA",g.flat(z),g.attack_id(z),"grab")
	g.sound.play("crush")
	return g.player.health>0.

func hold(g,z,a,dt):
	a.act=maxf(0.,a.act-dt)
	a.ran+=dt
	var way=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	var p=g.flat(z)
	if g.convoy.driving or g.player.health<=0. or z.frozen>0.:a.free=1.
	# Pull away, change direction, roll, or hurt the hand that holds.
	var push=g.walking.limit_length(1.)
	if push.length()>.25:
		a.free+=dt*.27
		var last=a.get("push",Vector2.ZERO)
		if last==Vector2.ZERO or absf(last.angle_to(push))>.9:
			a.push=push
			a.free+=.12
	if g.op.s.rolls>a.rolls:
		a.rolls=g.op.s.rolls
		a.free+=.55
	a.grip=move_toward(a.grip,1.75,dt*13.)
	var shake=sin(a.ran*38.)*.05*(1.+a.free)
	var at=g.resolve(p+way*a.grip+way.orthogonal()*shake,.34)
	g.player.position=g.surface(at,.5*clampf(a.ran*4.,0.,1.))
	arm(prop(g,z,"claw"),z,z.position+g.world(way*.45,1.5),g.player.position+Vector3.UP*.8)
	a.squeeze-=dt
	if a.squeeze<=0. and a.act>.3 and a.free<1.:
		a.squeeze=.85
		var hp=g.player.health
		g.injure(6,"ALPHA",p,g.attack_id(z),"grab")
		if hp>g.player.health and z.get_meta("boss") in [17,18,20]:z.health=minf(z.vitality,z.health+z.vitality*.018)
	if a.free>=1.:
		g.add_float(at,"FREE","6ffad2",26)
		toss(g,at,-way.rotated(PI) if g.walking==Vector2.ZERO else g.walking.normalized(),1.7,.2)
		z.stagger=.61
		a.act=0.
	elif a.act<=0.:
		g.hurt=0.
		g.injure(11,"ALPHA",p,g.attack_id(z),"grab")
		toss(g,at,way,3.8,.42)
		g.sound.play("crush")

func toss(g,from,way,length,time):
	length=maxf(0.,g.shot_limit(from,way,length+.4)-.4)
	fling=[time,time,from,g.resolve(from+way*length,.34),length*.28]

# ---- Thrown and raised things ----------------------------------------------
func pick(g,z,p):
	# Take a real wreck from the street when one stands close.
	for t in g.arena.wreckage.targets:
		if t.kind!="car" or not t.intact or t.has("objective") or t.pos.distance_to(p)>4.6 or t.pos.distance_to(g.flat(g.player))<1.6:continue
		var paint=t.paint
		for i in t.hp.size():
			if t.hp[i]>0.:g.arena.wreckage.hit(g,t,i,t.bounds[i][0],t.max,Vector2.ZERO,true)
		g.arena.terrain.impact(t.pos,.5)
		return ["car",paint]
	if z.get_meta("boss") in [0,5,32]:return ["car",["8c3f2e","5b6a63","9a8a63"][int(absf(p.x*3.))%3]]
	return ["slab","6a6066"]

func carry(g,z,a,t):
	var node=prop(g,z,"prop")
	node.mesh=body(a.prop[0],a.prop[1])
	var way=a.from.direction_to(a.to)
	var top=2.85*z.scale.y*.78
	if a.cast=="rain":
		# Thrown up first. It comes down in the last moment.
		node.visible=t<.45 or t>.68
		var at=a.from.lerp(a.from+way*.8,t) if t<.6 else a.to
		var y=top+maxf(0.,t-.2)*38. if t<.6 else (1.-t)*a.duration*16.
		node.position=g.surface(at,y+.2)
		node.scale=Vector3.ONE*(.9 if t>.6 else .7)
		node.rotation=Vector3(t*9.,t*6.,0.)
		return
	var lift=smoothstep(0.,.34,t)
	var u=clampf((t-.56)/.44,0.,1.)
	var from=g.world(a.from+way*(1.1-1.1*lift),lerpf(.3,top,lift))+Vector3.UP*z.position.y
	var goal=g.surface(a.to,.4)
	node.position=from.lerp(goal,u)+Vector3.UP*sin(u*PI)*(1.2+a.from.distance_to(a.to)*.28)
	node.rotation=Vector3(u*5.2,z.rotation.y+PI*.5,sin(t*24.)*.05*lift+u*2.3)
	if t<.12 and g.pyro.rng.randf()<.5:
		g.pyro.emit(g.Pyro.DUST,g.surface(a.from+way*1.1,.2),g.world(way.orthogonal()*g.pyro.rng.randf_range(-1.4,1.4),1.1),.9,.7,.05,.6)

const SHAPE={"car":[Vector2(2.15,.86),150.,-1.],"slab":[Vector2(.95,.72),110.,-1.],"bone":[Vector2(.62,.62),70.,17.],"ice":[Vector2(.62,.62),60.,14.],"flesh":[Vector2(.66,.66),75.,17.],"bars":[Vector2(2.3,.16),90.,3.1]}

func raise(g,p,attacker):
	var id=int(attacker.get_slice(".",1)) if attacker.begins_with("boss.") else 4
	place(g,p,p.x*1.7,{1:"ice",3:"flesh"}.get(theme(id),"bone"),"d7be91")
	g.sound.play("metal" if theme(id)==1 else "crush")

# A new obstacle only blocks the way if a complete loop around it stays open.
func room(g,p,yaw,half):
	for list in [g.story.spots.map(func(s):return s.pos),g.expedition.evac.sites,[g.expedition.evac.s.pos]]:
		for q in list:
			if q.distance_to(p)<half.length()+1.5:return false
	for i in 18:
		var way=Vector2.from_angle(TAU*i/18.)
		var edge=(way*4.).clamp(-half,half)+way*.62
		var q=p+edge.rotated(-yaw)
		if not g.resolve(q,.42).is_equal_approx(q):return false
	return true

func place(g,p,yaw,style,tint,hp=-1.,solid=null,life=-2.):
	var shape=SHAPE[style]
	var w={"p":p,"yaw":yaw,"style":style,"tint":tint,"hp":shape[1] if hp<0. else hp,"life":shape[2] if life==-2. else life,"solid":room(g,p,yaw,shape[0]) if solid==null else solid}
	var node=MeshInstance3D.new()
	node.mesh=body(style,tint)
	g.level.add_child(node)
	w.node=node
	node.position=g.surface(p)
	node.rotation.y=yaw
	if style=="car":
		# On its roof, as it came down.
		node.rotation=Vector3(0,yaw+PI*.5,PI+.12)
		node.position.y+=1.42
	if w.solid:
		w.wall=[p,yaw,shape[0]]
		g.arena.walls.append(w.wall)
		g.arena.wreckage.dirty=true
	elif style!="car":node.scale.y=.4
	wrecks.append(w)
	var firm=wrecks.filter(func(v):return v.solid)
	if firm.size()>5:crumble(g,firm[0])
	if wrecks.size()>10:crumble(g,wrecks[0])

# Taken away whole, without rubble.
func lift(g,w):
	wrecks.erase(w)
	if w.has("wall"):
		g.arena.walls.erase(w.wall)
		g.arena.wreckage.dirty=true
	if is_instance_valid(w.node):w.node.queue_free()

# The pieces join the lasting rubble of the zone.
func crumble(g,w):
	wrecks.erase(w)
	if w.has("wall"):
		g.arena.walls.erase(w.wall)
		g.arena.wreckage.dirty=true
	if is_instance_valid(w.node):w.node.queue_free()
	g.arena.wreckage.scatter(g,g.surface(w.p,.5),Vector2.ZERO,"car" if w.style=="car" else "drum",w.tint,12)
	if w.style=="car":g.fx_field.kindle(g,w.p,1.1,11.)
	g.sound.play("crush")

func struck(g,point,dir,amount):
	for w in wrecks:
		if not w.has("wall") or g.arena.wreckage.distance_to_wall(point+dir*.004,w.wall)>.03:continue
		wear(g,w,amount)
		return "car" if w.style in ["car","slab","bars"] else "stone"
	return ""

func pressure(g,p,r,amount):
	for w in wrecks.duplicate():
		if w.has("wall") and g.arena.wreckage.distance_to_wall(p,w.wall)<r:wear(g,w,amount)

func wear(g,w,amount):
	w.hp-=amount
	if w.hp<=0.:crumble(g,w)

# ---- Shots -----------------------------------------------------------------
func ball(s,ray):return s.from+Vector2.from_angle(ray[0])*(.5+maxf(0.,s.ran*SPEED-ray[2]))

func fly(g,s,dt):
	s.ran+=dt
	if not s.has("nodes"):s.nodes=s.rays.map(func(_r):return null)
	if not is_instance_valid(s.get("mark")):
		s.mark=Mark.fan(g,g.level,s.from,s.rays,FAR,TINT[s.skin],s,s.aim,SPEED,s.who)
	var alive=false
	var at=g.flat(g.player)
	for k in s.rays.size():
		var shot=s.rays[k]
		if not shot[3]:continue
		alive=true
		var p=ball(s,shot)
		if p.distance_to(s.from)>=shot[1]:
			pop(g,s,k,false)
			continue
		if not is_instance_valid(s.nodes[k]):
			s.nodes[k]=MeshInstance3D.new()
			s.nodes[k].mesh=orb(s.skin)
			s.nodes[k].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.level.add_child(s.nodes[k])
		var way=Vector2.from_angle(shot[0])
		var born=s.ran*SPEED>=shot[2]
		s.nodes[k].position=g.surface(p,.55+(0. if born else .8))
		s.nodes[k].scale=Vector3.ONE*(1.05 if born else .55)
		s.nodes[k].rotation=Vector3(s.ran*11.,-shot[0],s.ran*7.+k)
		if not born:continue
		if not g.reduced or (k+int(s.ran*30.))%2==0:g.particle(g.surface(p-way*.3,.55),g.world(way*-.8,.4),.13,TINT[s.skin],.24,false)
		if g.op.team.strike(g,p,.55,s.power,s.move,s.boss):
			pop(g,s,k,false)
			continue
		var off=at-s.from
		if g.dash_time<=0. and absf(way.cross(off))<Mark.thin(way.dot(off)) and absf(way.dot(off-p+s.from))<.46:
			var hp=g.player.health
			g.injure(s.power,"ALPHA",p,s.boss,s.move)
			if g.player.health<hp:
				for z in g.enemies:
					if z.has_meta("alpha_state") and g.attack_id(z)==s.boss:taint(g,z)
			pop(g,s,k,false)
	return alive

func pop(g,s,k,shot):
	s.rays[k][3]=false
	var p=ball(s,s.rays[k])
	if s.has("nodes") and is_instance_valid(s.nodes[k]):s.nodes[k].queue_free()
	if is_instance_valid(s.get("mark")):s.mark.comb(s.rays)
	for j in (5 if g.reduced else 9):g.particle(g.surface(p,.6),g.world(Vector2.from_angle(j*2.4)*2.6,1.8),.11,TINT[s.skin],.34,true)
	g.sound.warning("ice" if s.skin==1 else ("shock" if s.skin==2 else "crush"),p-g.flat(g.player),-9. if shot else -14.,1.3)

func drop_salvo(s):
	for n in s.get("nodes",[]):
		if is_instance_valid(n):n.queue_free()
	if is_instance_valid(s.get("mark")):s.mark.queue_free()

# Bullets and blasts knock slow shots out of the air.
func shot(g,start,dir,limit):
	signs.shot(g,start,dir,limit)
	for s in salvos:
		for k in s.rays.size():
			if not s.rays[k][3]:continue
			var to=ball(s,s.rays[k])-start
			if dir.dot(to)>0. and dir.dot(to)<limit+.4 and absf(dir.cross(to))<.52:pop(g,s,k,true)

func blast(g,p,r):
	signs.blast(g,p,r)
	for s in salvos:
		for k in s.rays.size():
			if s.rays[k][3] and ball(s,s.rays[k]).distance_to(p)<r:pop(g,s,k,true)

# ---- Behemoth: a way in for the horde --------------------------------------
func breach(g,z,a):
	if z.get_meta("boss")!=0 or a.phase<1 or a.get("ways",0)>=3 or routes:return
	var gap=null
	var best=3.4
	for t in g.arena.wreckage.targets:
		if t.kind=="car" or t.pos.distance_to(a.to)>12.:continue
		for wall in t.bounds:
			if t.hp[wall[4]]<=0. and wall[0].distance_to(a.to)<best:
				best=wall[0].distance_to(a.to)
				gap=[wall[0],t.pos]
	if gap==null:return
	a.ways=a.get("ways",0)+1
	routes.append({"p":gap[0],"left":5+a.phase,"time":1.7,"from":gap[1]})
	g.story.say(g,"WALL BREACHED    /    INFECTED COMING THROUGH")
	g.sound.warning("howl",gap[0]-g.flat(g.player),-7.,.8)

func path(g,r,dt):
	r.time-=dt
	if not is_instance_valid(r.get("mark")):
		r.clock=[r.time]
		r.mark=Mark.lay(g,g.level,Mark.SPAWN,r.p,1.35,"ff7750",r.clock)
	r.clock[0]=r.time
	if r.time>0.:return
	r.time=.85
	r.tries=r.get("tries",0)+1
	var player=g.flat(g.player)
	g.recent_flow(player)
	# Out of the broken wall, on open ground, never on top of the player.
	for i in 12:
		var p=r.p+Vector2.from_angle(i*2.4+r.left)*(.5+.16*i)
		if p.distance_to(player)<2.6 or not g.flow.has(g.nav_cell(p)) or not g.resolve(p,.5).is_equal_approx(p):continue
		if g.op.threat.spawn(g,p,0,false,[2,9,0,6][int(r.left)%4],-1,"boss"):
			r.left-=1
			g.pyro.emit(g.Pyro.DUST,g.surface(p,.4),g.world(Vector2.from_angle(i),.9),1.2,.8,.05,.6)
			g.enemies.back().cooldown=.7
		break

func lose(r):
	if is_instance_valid(r.get("mark")):r.mark.queue_free()

# ---- Every step ------------------------------------------------------------
func tick(g,dt):
	signs.step(g,dt)
	deaths.tick(g,dt)
	if fling:
		fling[0]-=dt
		var t=clampf(1.-fling[0]/fling[1],0.,1.)
		g.player.position=g.surface(g.resolve(fling[2].lerp(fling[3],t),.34),sin(t*PI)*fling[4])
		if t>=1.:
			g.pyro.emit(g.Pyro.DUST,g.surface(fling[3],.2),Vector3(0,.8,0),1.1,.6,.05,.6)
			fling=[]
	for s in salvos.duplicate():
		if not fly(g,s,dt):
			salvos.erase(s)
			drop_salvo(s)
	for w in wrecks.duplicate():
		if w.life<0.:continue
		w.life-=dt
		if w.life<=0.:crumble(g,w)
	for r in routes.duplicate():
		path(g,r,dt)
		if r.left<=0 or r.get("tries",0)>16 or not g.enemies.any(func(z):return z.kind==7 and z.health>0):
			routes.erase(r)
			lose(r)
	for f in falls.duplicate():
		f[0]-=dt
		if f[0]<=0.:
			if is_instance_valid(f[3]):f[3].queue_free()
			falls.erase(f)
		elif f[0]<.75:
			if not is_instance_valid(f[3]):
				f[3]=MeshInstance3D.new()
				f[3].mesh=body("rock",TINT[f[2]])
				g.level.add_child(f[3])
			f[3].position=g.surface(f[1],f[0]*16.+.2)
			f[3].rotation=Vector3(f[0]*9.,f[0]*6.,0.)
	if jam>0.:
		jam=maxf(0.,jam-dt)
		spark-=dt
		if spark<=0.:
			spark=.22
			var p=g.expedition.evac.s.pos
			var way=Vector2.from_angle(g.pyro.rng.randf()*TAU)
			g.beam(g.surface(p,2.1),g.surface(p+way*1.3,.3+g.pyro.rng.randf()),.045,"96faff",.13)
		if jam==0.:g.story.say(g,"SIGNAL BACK")

# ---- Nodes owned by an Alpha -----------------------------------------------
func prop(g,z,key):
	var n=z.get_meta("fx_"+key) if z.has_meta("fx_"+key) else null
	if is_instance_valid(n):return n
	n=MeshInstance3D.new()
	for i in {"ray":4,"claw":2}.get(key,0):
		var part=MeshInstance3D.new()
		n.add_child(part)
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if key=="ray" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	g.level.add_child(n)
	z.set_meta("fx_"+key,n)
	return n

static func drop_props(z):
	for key in ["prop","orb","claw","ray"]:
		if z.has_meta("fx_"+key):
			var n=z.get_meta("fx_"+key)
			if is_instance_valid(n):n.queue_free()
			z.remove_meta("fx_"+key)

func pose(z,a,t):
	match a.cast:
		"hurl","drum":
			var up=smoothstep(0.,.34,t)*(1.-smoothstep(.56,.72,t))
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,-2.75,up)
			z.torso.rotation.x+=.34*smoothstep(.56,.72,t)*(1.-smoothstep(.8,1.,t))
		"grab":
			z.arms[1].rotation.x=-1.62
			if a.get("act",0.)>0.:z.arms[0].rotation.x=-1.4+.1*sin(a.ran*30.)
		"beam":
			z.head.rotation.x=.18
			for arm in z.arms:arm.rotation.x=.5
			if a.get("act",0.)>0.:z.torso.rotation.x=.34+.03*sin(a.ran*40.)
		"regrow","silence":
			z.torso.rotation.x=-.3*sin(minf(1.,t*3.)*PI*.5)+.04*sin(t*70.)
			for arm in z.arms:arm.rotation.x=-.4-1.9*float(a.cast=="silence")*minf(1.,t*3.)

# ---- Shared shapes ---------------------------------------------------------
static func orb(skin):
	var key="orb"+str(skin)
	if not stock.has(key):
		var g=Geo.new()
		var tint=["b3402c","bfe6ff","8fe6ff","b6dc48","ffb347"][skin]
		var dark=["5b1f1a","6fa5c4","2f6f96","5f7d22","a8431d"][skin]
		g.solid(Vector3.ZERO,Vector3(.40,.42,.40),tint,.62,Vector3(.3,.2,.1),6)
		for i in 7:
			var way=Vector3(sin(i*2.4),cos(i*1.7),cos(i*2.4)).normalized()
			g.rod(way*.12,way*(.40 if i%2 else .31),.09,dark if i%2 else tint,.05,5)
		stock[key]=lit(g,skin in [1,2,4])
	return stock[key]

static func lit(g,bright):
	var m=g.mesh(Geo.Paint.MUTATION)
	if bright:
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.surface_set_material(0,mat)
	return m

static func claw(part):
	if not stock.has(part):
		var g=Geo.new()
		match part:
			"chain":
				for i in 17:g.solid(Vector3(.028*(1 if i%2 else -1),-.5+i/16.,0),Vector3(.13 if i%2 else .07,.068,.07 if i%2 else .13),"4a4a50",.9,Vector3.ZERO,6)
			"tendril":
				var last=Vector3(0,-.5,0)
				for i in range(1,9):
					var next=Vector3(.075*sin(i*1.9),-.5+i/8.,.075*cos(i*1.4)) if i<8 else Vector3(0,.5,0)
					g.rod(last,next,.14-.008*i,"7d3d3c" if i%2 else "95504a",.9,6)
					last=next
			"hook":
				g.rod(Vector3(0,-.1,0),Vector3(0,.34,0),.06,"6b6660")
				g.rod(Vector3(0,.34,0),Vector3(.24,.52,0),.06,"6b6660",.9)
				g.rod(Vector3(.24,.52,0),Vector3(.42,.36,0),.055,"8f8778",.8)
				g.rod(Vector3(.42,.36,0),Vector3(.40,.08,0),.045,"b8ae98",.05)
			"hand":
				g.solid(Vector3.ZERO,Vector3(.42,.3,.34),"95504a",.8,Vector3.ZERO,7)
				for i in 4:
					var x=-.18+.12*i
					g.rod(Vector3(x,.1,.05),Vector3(x*1.7,.42,.16),.066,"7d3d3c",.7)
					g.rod(Vector3(x*1.7,.42,.16),Vector3(x*1.3,.66,-.06),.05,"d7be91",.04)
		stock[part]=g.mesh(Geo.Paint.MACHINE)
	return stock[part]

static func body(style,tint):
	var key=style+tint
	if stock.has(key):return stock[key]
	var g=Geo.new()
	var kind=Geo.Paint.STRUCTURE
	match style:
		"car":
			kind=Geo.Paint.VEHICLE
			hulk(g,tint)
		"slab":
			g.solid(Vector3(0,.34,0),Vector3(1.75,.62,1.35),tint,.86,Vector3(.06,.2,.11),7,Vector3(.1,0,.05))
			g.solid(Vector3(.1,.70,.02),Vector3(1.42,.14,1.1),"4a434b",.93,Vector3(.06,.2,.11),7)
			g.box(Vector3(.05,.785,.0),Vector3(.9,.02,.16),"d6c38a",Vector3(.06,.2,.11))
			g.solid(Vector3(-.62,.24,.42),Vector3(.7,.46,.6),"7b6f6c",.7,Vector3(.2,.8,.1),6)
			for i in 5:g.rod(Vector3(-.6+.3*i,.38,.5),Vector3(-.68+.33*i,.55+.09*(i%3),1.02),.026,"8a4a2f")
		"drum":
			g.solid(Vector3(0,.0,0),Vector3(.66,.98,.66),tint,1.,Vector3.ZERO,10)
			for y in [-.46,-.15,.16,.47]:g.solid(Vector3(0,y,0),Vector3(.71,.05,.71),"4a2a24",1.,Vector3.ZERO,10)
			g.box(Vector3(0,.02,.33),Vector3(.3,.24,.02),"f0b840")
		"rock":
			g.solid(Vector3.ZERO,Vector3(.72,.62,.6),Color(tint).lerp(Color("4d4246"),.55).to_html(false),.6,Vector3(.4,.2,.3),6)
			g.solid(Vector3(.16,.2,.08),Vector3(.44,.4,.42),tint,.3,Vector3(-.3,.6,.2),5)
		"bars":
			# A cell front, bent where it came down.
			kind=Geo.Paint.MACHINE
			for y in [.12,1.05,1.95]:g.box(Vector3(0,y,0),Vector3(4.6,.11,.13),"4b4f52",Vector3(0,0,.012*(1-y)))
			for i in 12:
				var x=-2.2+.4*i
				g.rod(Vector3(x,0,0),Vector3(x+.05*sin(i*2.1),2.15+.12*sin(i*3.3),.04*sin(i)),.05,tint if i%3 else "8a4a2f",.9,6)
			for x in [-2.28,2.28]:g.box(Vector3(x,1.05,0),Vector3(.16,2.2,.18),"3a3d40")
			g.box(Vector3(.5,1.05,.09),Vector3(.5,.36,.1),"9a8f7e")
		_:
			var pale={"bone":["d7be91","a58a63"],"ice":["cfeaf5","7fb0cd"],"flesh":["95504a","b8ce5a"]}[style]
			for i in 8:
				var way=Vector2.from_angle(i*2.4)*(.12+.055*i)
				var tall=2.1-.2*i+.25*(i%2)
				var base=Vector3(way.x,-.1,way.y)
				var tip=base+Vector3(way.x*.7,tall,way.y*.7)
				g.rod(base,tip,.27-.014*i,pale[0] if i%3 else pale[1],.08 if style!="flesh" else .4,6)
			g.solid(Vector3(0,.12,0),Vector3(1.35,.3,1.3),"5c4a40" if style!="ice" else "9cc3d6",.72,Vector3.ZERO,9)
	stock[key]=g.mesh(kind)
	return stock[key]

# A crushed sedan. Long side on X, wheels down.
static func hulk(g,tint):
	var dark="2c292c"
	g.solid(Vector3(0,.52,0),Vector3(4.2,.5,1.66),tint,.95)
	g.solid(Vector3(0,.30,0),Vector3(3.9,.2,1.5),dark)
	g.solid(Vector3(-.15,.98,0),Vector3(2.2,.56,1.46),dark,.78,Vector3(0,0,.03))
	g.solid(Vector3(-.15,1.28,0),Vector3(1.7,.1,1.28),tint,.9,Vector3(.05,0,-.05))
	g.solid(Vector3(1.5,.80,.05),Vector3(1.05,.09,1.45),tint,.9,Vector3(.05,.05,-.14))
	for s in [-1,1]:
		g.box(Vector3(1.0,.95,.62*s),Vector3(.09,.6,.09),tint,Vector3(0,0,.5))
		g.box(Vector3(-1.2,.95,.62*s),Vector3(.09,.6,.09),tint,Vector3(0,0,-.5))
		g.box(Vector3(-.1,.56,.84*s),Vector3(1.9,.05,.03),"9a8f7e")
		for x in [-1.32,1.32]:
			g.rod(Vector3(x,.31,.62*s),Vector3(x,.31,.88*s),.33,"1f1d20",1.,10)
			g.rod(Vector3(x,.31,.86*s),Vector3(x,.31,.90*s),.17,"8d8579",1.,8)
	g.box(Vector3(2.1,.46,0),Vector3(.1,.18,1.6),"837a6c",Vector3(0,.06,0))
	g.box(Vector3(-2.1,.46,0),Vector3(.1,.18,1.6),"837a6c",Vector3(0,-.08,0))
	for s in [-1,1]:g.box(Vector3(2.09,.64,.56*s),Vector3(.05,.13,.28),"e9d9a4" if s>0 else dark)
	g.rod(Vector3(-1.7,.22,.3),Vector3(1.2,.22,.24),.06,"6d4431")

# ---- What the player reads on the screen -----------------------------------
func overlay(h):
	var g=h.game
	for z in g.enemies:
		if not z.has_meta("alpha_state") or z.health<=0:continue
		var a=z.get_meta("alpha_state")
		if a.cast=="grab" and a.get("act",0.)>0.:
			var c=g.screen(g.flat(g.player),2.9)
			var sway=5.*sin(g.run_time*16.)
			h.label("BREAK FREE",c-Vector2(0,24),25,h.GOLD)
			h.rect(c-Vector2(68,4),136,16,h.PAPER)
			h.rect(c-Vector2(66,2),132,12,h.INK)
			h.rect(c-Vector2(64,0),128*clampf(a.get("free",0.),0.,1.),8,"6ffad2")
			for s in [-1,1]:h.poly([c+Vector2(s*(98+sway),4),c+Vector2(s*(78+sway),-9),c+Vector2(s*(78+sway),17)],h.GOLD)
		elif a.cast in CHANNEL:
			var c=g.screen(g.flat(z),3.7)
			h.rect(c-Vector2(53,3),106,12,h.INK)
			h.rect(c-Vector2(50,0),100*clampf(a.get("channel",0.)/(z.vitality*.055),0.,1.),6,"e9dfc6")
			h.label("SHOOT TO INTERRUPT",c-Vector2(0,17),19,h.GOLD)
	for r in routes:h.waypoint(r.p,"BREACH","ff7750")
	if jam>0.:
		h.label("SIGNAL JAMMED    /    %d s"%ceili(jam),Vector2(h.view.x*.5,h.top+232),22,"96faff")
