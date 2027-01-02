extends RefCounted
# Small surprises without a word, and the hand that spaces them. Tension rises
# with infected close by, wounds and low health and settles slowly. Something
# only happens while it is low, never twice of a kind in a region. After a
# hard moment the field stays quiet for a while: no surprise, no newcomer.
const Props=preload("res://old/encounter_props.gd")
const Under=preload("res://old/underground.gd")
const Play=preload("res://old/encounters.gd")
const Rags=preload("res://old/rags.gd")
const Horde=preload("res://old/horde.gd")
const Geo=preload("res://old/geometry.gd")
const KINDS=["crows","alarm","runner","flare","pole","wreck","fuel","hounds","bats"]
const LIMIT=[3,4,4,4]
const FIRST=16.
const SPACE=[26.,40.]   # seconds between two surprises
const REST=[16.,24.]    # seconds of quiet after a peak
const PEAK=.72
const LOW=.34
const CHASER=3001
const CARRIER=3002
const HOARDER=3003
const HOUND=90
const RATS=92
const BAT=99
var tension=0.
var peak=false
var rest=0.
var wait=FIRST
var pain=0.
var last_health=0.
var live={}
var birds=[]
var clock=0.
var cans={}
var rng=RandomNumberGenerator.new()

func setup(g):
	rng.seed=g.run_seed*67+g.room*331+19
	tension=0.
	peak=false
	rest=0.
	wait=FIRST
	pain=0.
	last_health=0.
	live={}
	birds=[]
	cans={}
	clock=0.

func book(g):
	var s=g.op.s
	if not s.has("omens"):s.omens={"room":-1,"done":[],"last":"","heat":0}
	if s.omens.room!=g.room:
		s.omens.heat=0
		s.omens.room=g.room
		s.omens.done=[]
	return s.omens

func calm():return rest>0.

# ---------------------------------------------------------------- tension
func feel(g,dt,me):
	var close=0
	for z in g.enemies:
		if z.health>0 and not z.has_meta("habit") and g.flat(z).distance_squared_to(me)<90.:close+=1
	var hp=g.player.health
	if hp<last_health-.5:pain=minf(1.,pain+.12+(last_health-hp)/50.)
	last_health=hp
	pain=maxf(0.,pain-dt*.09)
	var goal=clampf(close/8.+pain*.6+maxf(0.,.55-hp/g.max_health())*.9,0.,1.)
	tension=lerpf(tension,goal,1.-exp(-dt*(.8 if goal>tension else .13)))
	rest=maxf(0.,rest-dt)
	if tension>PEAK:peak=true
	elif peak and tension<LOW+.08:
		peak=false
		rest=rng.randf_range(REST[0],REST[1])
		wait=maxf(wait,rest+4.)

func tick(g,dt,me):
	clock+=dt
	feel(g,dt,me)
	flight(g,dt,me)
	carriers(g,dt)
	longer(g,me)
	if live:
		live.t+=dt
		call(live.kind,g,live,dt,me)
		if live.get("over",false):live={}
	wait-=dt
	if wait>0. or live or not ripe(g,me):return
	if not strike(g):wait=5.

# Room for a surprise: a quiet hero, still searching, nothing else going on.
func ripe(g,me):
	if g.expedition.phase>2 or g.expedition.first.hold(g) or tension>LOW or rest>0. or g.convoy.driving or g.feel.haunt.creep or g.feel.haunt.dim>.3:return false
	if g.feel.haunt.pursuer.near(g):return false
	var j=g.op.director.current()
	if j and j.has("goal") and (j.status=="engaged" or j.pos.distance_to(me)<14.):return false
	return book(g).done.size()<LIMIT[clampi(g.room,0,3)] and g.enemies.size()<g.op.threat.cap-5

func strike(g,only=""):
	var b=book(g)
	var deck=KINDS.filter(func(k):return k not in b.done and k!=b.last) if not only else [only]
	# Crows and the alarm teach the first region, the rest follows.
	if not only and g.room==0:deck=deck.filter(func(k):return k!="fuel" or b.done.size()>1)
	while deck:
		var kind=deck.pop_at(rng.randi_range(0,deck.size()-1))
		var row=find(g,kind)
		if row==null:continue
		row.merge({"kind":kind,"t":0.,"step":-1})
		b.done.append(kind)
		b.last=kind
		live=row
		wait=rng.randf_range(SPACE[0],SPACE[1])
		return true
	return false

# ---------------------------------------------------------------- where
func vacant(g,p):return g.flow.has(g.nav_cell(p)) and g.resolve(p,.45).is_equal_approx(p)

func heading(g):
	return g.walking.normalized() if g.walking.length()>.3 else g.aim.normalized()

# Open ground around the player between two distances, out of the picture or not.
func ground(g,near,far,hidden,way=null):
	var me=g.flat(g.player)
	for i in 40:
		var dir=Vector2.from_angle(rng.randf()*TAU) if way==null else way.rotated(rng.randf_range(-.7,.7))
		var p=me+dir*rng.randf_range(near,far)
		if vacant(g,p) and g.within_map(p).is_equal_approx(p) and Horde.seen(g,p)!=hidden:return p
	return null

func target(g,kind,near,far):
	var me=g.flat(g.player)
	var best=null
	for t in g.arena.wreckage.targets:
		if t.kind!=kind or not t.intact or t==g.convoy.vehicle or t.has("tiny"):continue
		var d=t.pos.distance_to(me)
		if d<near or d>far or best and d>best.pos.distance_to(me):continue
		best=t
	return best

func find(g,kind):
	match kind:
		"crows":
			if Under.at(g.arena):return null
			var p=ground(g,13.,19.,true,heading(g))
			return null if p==null else {"p":p}
		"alarm":
			var t=target(g,"car",3.5,9.)
			return null if t==null else {"car":t}
		"pole":
			var t=target(g,"pole",3.2,9.5)
			return null if t==null else {"pole":t}
		"wreck":
			var list=g.feel.entrances.wrecks(g,3.6,8.5)
			return {"doors":list.slice(0,2)} if list else null
		"runner":
			var from=ground(g,16.,22.,true)
			if from==null:return null
			var me=g.flat(g.player)
			var to=null
			for i in 14:
				var q=me+from.direction_to(me).rotated(rng.randf_range(-.8,.8))*rng.randf_range(14.,20.)
				if vacant(g,q):
					to=q
					break
			if to==null:return null
			# By way of the hero, a few steps to one side.
			var mid=g.resolve(me+from.direction_to(me).orthogonal()*(3.4 if rng.randf()<.5 else -3.4),.45)
			var path=Play.trail(g,from,mid,60.)
			var rest_of=Play.trail(g,mid,to,40.)
			if path.size()<4 or path[-1].distance_to(mid)>3.:return null
			return {"path":path+rest_of.slice(1)}
		"flare":
			var p=ground(g,17.,25.,true)
			return null if p==null else {"p":p}
		"fuel":
			var p=null
			for side in 8:
				p=g.expedition.horde.point(g,(side+rng.randi_range(0,7))%8)
				if p!=null:break
			return null if p==null else {"p":p}
		"hounds":
			if not HOUND in natives(g):return null
			var gates=[]
			var turn=rng.randi_range(0,7)
			for side in 8:
				var p=g.expedition.horde.point(g,(side*3+turn)%8)
				if p!=null and gates.all(func(q):return q.distance_to(p)>9.):gates.append(p)
				if gates.size()>=2:break
			return {"gates":gates} if gates else null
		"bats":
			if not BAT in natives(g):return null
			var p=ground(g,8.,12.,false,heading(g))
			return null if p==null else {"p":p}
	return null

# The beasts that live in this kind of country, see beasts.gd.
func natives(g):return g.op.threat.Breeds.Beasts.natives(g)

# ---------------------------------------------------------------- crows
static var crow_mesh
func bird(g,p):
	if crow_mesh==null:
		var m=Geo.new()
		m.solid(Vector3(0,.15,0),Vector3(.15,.14,.32),"15161c",.7,Vector3(-.35,0,0),7)
		m.solid(Vector3(0,.27,.14),Vector3(.11,.11,.13),"1b1c24",.8,Vector3.ZERO,6)
		m.rod(Vector3(0,.26,.19),Vector3(0,.24,.29),.022,"3a3936",.2,5)
		m.box(Vector3(0,.13,-.2),Vector3(.1,.025,.17),"101116",Vector3(.3,0,0))
		crow_mesh=m.mesh(Geo.Paint.MACHINE)
	var n=MeshInstance3D.new()
	n.mesh=crow_mesh
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(n)
	n.position=g.surface(p)
	n.rotation.y=rng.randf()*TAU
	return n

func settle_birds(g,p,many=7):
	if Under.at(g.arena):return
	var list=[]
	for i in many:
		var q=p+Vector2.from_angle(i*2.4)*(.35+.33*i)
		if vacant(g,q):list.append(bird(g,q))
	birds.append({"p":p,"list":list})

func scare(g,row,from):
	birds.erase(row)
	g.sound.warning("crow",row.p-from,-5.)
	for i in row.list.size():
		var n=row.list[i]
		var way=(from.direction_to(g.flat(n))+Vector2.from_angle(rng.randf()*TAU)*.5).normalized()*rng.randf_range(4.5,7.5)
		g.air.puff(n.position+Vector3.UP*.2,Vector3(way.x,rng.randf_range(2.2,3.6),way.y),g.air.CROW,.72,1.05,3.6,Color(.04,.045,.065),1.,.05,.8,1.,0.,rng.randf()*.22)
		n.queue_free()

func flight(g,_dt,me):
	for row in birds.duplicate():
		var gap=row.p.distance_to(me)
		var noisy=g.op.threat.sounds.any(func(a):return a[0].distance_to(row.p)<minf(a[2],9.))
		if gap<4.8 or noisy and gap<15.:scare(g,row,me)
		elif gap>45.:
			for n in row.list:n.queue_free()
			birds.erase(row)

func crows(g,s,_dt,_me):
	settle_birds(g,s.p)
	s.over=true

# ---------------------------------------------------------------- car alarm
func alarm(g,s,_dt,me):
	var t=s.car
	if s.step<0:
		s.step=0
		g.fx_field.alarms.append([t.pos,g.fx_field.marker(g,t.pos,"ff9a24",2.1),8.5])
		g.op.threat.noise(t.pos,"howl",17.,2.,7.)
	var beat=floori(s.t/.95)
	if beat>=s.step and s.t<8.:
		s.step=beat+1
		g.sound.warning("alarm",t.pos-me,-6.,1.18 if beat%2 else 1.)
		# Whoever sleeps within earshot is up.
		for z in g.enemies:
			if z.has_meta("sleep") and g.flat(z).distance_to(t.pos)<15. and z.get_meta("den",0)<1000:z.remove_meta("sleep")
		if beat in [1,3,5]:g.op.threat.send(g,0,[0,3,9][beat/2])
	if s.t>8.5 or not t.intact:s.over=true

# ---------------------------------------------------------------- a falling pole
func pole(g,s,_dt,me):
	var t=s.pole
	if not t.intact:
		s.over=true
		return
	var beat=floori(s.t/.16)
	if beat>s.step:
		s.step=beat
		if beat%4==0:g.sound.warning("scrape",t.pos-me,-7.,.6+.05*beat)
		var top=g.surface(t.pos,3.6)
		g.particle(top,Vector3(rng.randf_range(-2.,2.),rng.randf_range(-.5,2.),rng.randf_range(-2.,2.)),.07,"bfe0ff",.8,true)
		preload("res://old/bundle.gd").loosen(t)
		if t.parts and is_instance_valid(t.parts[0]):t.parts[0].rotation.x=.012*beat*sin(s.t*30.)
	if s.t<1.35:return
	s.over=true
	var dir=t.pos.direction_to(me).orthogonal()
	if t.parts and is_instance_valid(t.parts[0]):t.parts[0].rotation.x=0.
	g.arena.wreckage.hit(g,t,0,t.pos,999.,dir)
	g.shake=maxf(g.shake,.1)
	g.sound.warning("wreck",t.pos-me,-5.)
	for z in g.enemies.duplicate():
		if g.flat(z).distance_to(t.pos)<2.4:g.damage(z,120,dir,false,true,"FIELD")
	g.op.threat.noise(t.pos,"howl",13.,2.,2.5)

# ---------------------------------------------------------------- out of a wreck
func wreck(g,s,_dt,_me):
	var beat=floori(s.t/.5)
	if beat<=s.step:return
	s.step=beat
	if beat>=s.doors.size():
		s.over=true
		return
	var row=s.doors[beat]
	if beat==0:s.rats=RATS in natives(g) and rng.randf()<.4
	if s.rats:
		# Not a man this time: the whole nest comes out from under the car.
		s.over=true
		g.sound.warning("scrape",row.p-g.flat(g.player),-6.,2.)
		g.op.threat.spawn(g,row.p,0,false,RATS)
		return
	if g.op.threat.spawn(g,row.p,0,false,[9,10,14][rng.randi_range(0,2)]):
		g.feel.entrances.begin(g,g.enemies.back(),"car",row)

# ---------------------------------------------------------------- hounds
# One calls, another answers from elsewhere, then both sides come running.
func hounds(g,s,_dt,me):
	for i in s.gates.size():
		if s.step<i and s.t>1.5*i:
			s.step=i
			g.sound.warning("howl",s.gates[i]-me,-5.,1.3-.12*i)
	if s.t<3.6:return
	s.over=true
	for i in mini(4,2+g.room/2):
		g.op.threat.spawn(g,g.resolve(s.gates[i%s.gates.size()]+Vector2(.9*(i/2),0),.4),0,false,HOUND)

# ---------------------------------------------------------------- bats
# A cloud leaves the roofs in front of the hero, and some of it stays.
func bats(g,s,_dt,me):
	if s.step<0:
		s.step=0
		g.sound.warning("voice_hunter",s.p-me,-9.,1.9)
		for i in (7 if g.reduced else 15):
			var way=(s.p.direction_to(me)+Vector2.from_angle(i*2.4)*.7).normalized()*rng.randf_range(4.,7.)
			g.air.puff(g.surface(s.p+Vector2.from_angle(i*2.4)*.12*i,3.4),Vector3(way.x,rng.randf_range(.2,1.8),way.y),g.air.CROW,.5,1.05,3.4,Color(.05,.035,.05),1.,.05,.5,1.,0.,.05*i)
	if s.t<.8:return
	s.over=true
	for i in 1+int(g.room>1):g.op.threat.spawn(g,g.resolve(s.p+Vector2(i,0),.4),0,false,BAT)

# ---------------------------------------------------------------- someone runs for it
func runner(g,s,dt,me):
	if not s.has("node"):
		s.node=Props.person(g,s.path[0],["civ0","civ1","civ2","civ3"][rng.randi_range(0,3)])
		s.run=2.2
		s.hp=3.
		s.speed=3.35
		var made=0
		for i in 3+mini(2,g.room):
			var p=g.resolve(s.path[0]+Vector2.from_angle(i*1.9)*(.4+.3*i),.45)
			if g.op.threat.spawn(g,p,0,false,[0,3,10,9,3][i]):
				g.enemies.back().set_meta("den",CHASER)
				made+=1
		if not made:
			s.node.queue_free()
			s.over=true
			return
	var n=s.node
	var pack=g.enemies.filter(func(z):return z.health>0 and z.get_meta("den",-1)==CHASER)
	s.at=g.flat(n)
	if floori(s.t/2.1)>s.step:
		s.step=floori(s.t/2.1)
		g.sound.warning("hurt",s.at-me,-11.-.4*s.at.distance_to(me),1.25+.1*(s.step%2))
	var length=Play.span(s.path)
	if s.has("down"):
		if s.at.distance_to(me)>24.:
			n.queue_free()
			s.over=true
		return
	if pack.is_empty():
		# Safe. Whatever was in the pockets stays here.
		g.bag.spill(g,s.at,"med")
		g.bag.spill(g,s.at+Vector2(.7,.4),"scrap",0,6+2*g.room)
		g.sound.warning("loot",s.at-me,-8.)
		g.op.director.leaving.append([n,"walk",0.])
		s.over=true
		return
	s.run=minf(length,s.run+s.speed*dt)
	var next=Play.along(s.path,s.run)
	var dir=s.at.direction_to(next)
	n.position=g.surface(next)
	if dir.length()>.1:n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.y),1.-exp(-dt*9.))
	n.animate(dt,s.speed if s.run<length else 0.,0.)
	for z in pack:
		if g.flat(z).distance_to(next)<1.1:
			s.hp-=dt*2.
			if z.cooldown<=0.:
				z.swipe=.35
				z.cooldown=.9
	# Tired legs: without help it ends badly.
	s.speed=maxf(1.7,s.speed-dt*.13)
	if s.hp<=0.:
		s.down=true
		Props.lie(n)
		g.stain(next,.9,"5d2620",29.)
		g.sound.warning("die1",next-me,-10.)
	elif s.run>=length and next.distance_to(me)>17.:
		n.queue_free()
		s.over=true

# ---------------------------------------------------------------- the last flare
func flare(g,s,dt,me):
	if not s.has("light"):
		s.light=g.fx_field.marker(g,s.p,"ff3a22",2.)
		s.light.omni_range=13.
		s.body=g.make_actor(0,s.p)
		s.body.equip(0,[])
		s.body.scale=Vector3.ONE*.88
		g.op.team.uniform({"node":s.body,"family":2,"soldier":0,"role":"","hp":0,"maxhp":0},rng.randi_range(0,3))
		Props.lie(s.body)
		g.stain(s.p,1.1,"4d1512",29.)
		g.bag.spill(g,s.p+Vector2(.8,.2),"plate")
		g.bag.spill(g,s.p+Vector2(-.7,.5),"scrap",0,6+2*g.room)
		g.sound.warning("gun_launcher",s.p-me,-9.,1.3)
		s.drift=s.p.direction_to(me)*minf(9.,s.p.distance_to(me)-6.)
		for i in 3:
			var q=g.resolve(s.p+Vector2.from_angle(i*2.1+.4)*1.2,.4)
			if g.op.threat.spawn(g,q,0,false,[0,3,9][i]):
				var way=q.direction_to(s.p)
				g.feel.haunt.lull(g,g.enemies.back(),"eat",q,atan2(way.x,way.y),60.,{"from":s.p})
	# One shot into the sky that drifts over and dies.
	var u=clampf(s.t/8.5,0.,1.)
	var high=1.+9.*smoothstep(0.,.17,u)-7.*smoothstep(.22,1.,u)
	var at=s.p+s.drift*smoothstep(.05,.9,u)
	if u<1.:
		s.light.position=g.surface(at,high)
		s.light.light_energy=3.4*(1.-.3*sin(s.t*37.))*(1.-smoothstep(.85,1.,u))
		if floori(s.t/.06)>s.step:
			s.step=floori(s.t/.06)
			g.particle(g.surface(at,high),Vector3(0,-.4,0),.22,"ff5a35",.3,false)
			if s.step%3==0:g.air.puff(g.surface(at,high),Vector3(-.4,.7,.1),g.air.SMOKE,.28,1.,2.6,Color("d08c80"),.42)
	elif is_instance_valid(s.light):
		s.light.queue_free()
		s.light=null
	if s.t>9.:s.over=true

# ---------------------------------------------------------------- staying longer
# Each step of the region clock is heard from every side and brings somebody
# worth hunting: first the bearer of a part, later one who drags a full sack.
func longer(g,me):
	var b=book(g)
	var heat=g.expedition.heat
	if heat<=b.heat or heat>2 or g.expedition.phase>2:return
	var p=null
	for side in 8:
		p=g.expedition.horde.point(g,(side+g.room*3+heat)%8)
		if p!=null:break
	if p==null or not g.op.threat.spawn(g,p,0,false,[3,4,0,4][g.room%4]):return
	b.heat=heat
	var z=g.enemies.back()
	for i in 3:g.sound.warning("howl",Vector2.from_angle(i*2.1+g.room)*(8.+3.*i),-8.-3.*i,.72+.11*i)
	if heat==1:
		# It carries a part, so it is slower to fall and worth the walk.
		if not z.has_meta("carry"):g.bag.bear(g,z,wanted(g))
	else:
		z.set_meta("den",HOARDER)
		z.health=roundi(z.health*2.6)
		z.vitality=z.health
	z.stride*=.9
	g.expedition.dirty=true

# A double of what is on the gun where doubles may be fused, something new else.
func wanted(g):
	var b=g.bag
	var cap=b.FUSE[clampi(g.room,0,3)]
	for key in ["core","form"]:
		var row=b.s.fit[key]
		if row and row[1]<cap and b.ITEMS[row[0]][2]<3:return row[0]
	if not b.has("core"):return b.NATIVE.get(g.op.s.map,0)
	return b.form_item(rng,g.room)

static func sack_mesh(m):
	m.solid(Vector3(0,.42,-.36),Vector3(.62,.74,.5),"8a744c",.62,Vector3(-.15,0,.1),9)
	m.solid(Vector3(.05,.83,-.33),Vector3(.2,.16,.2),"6d5a38",.6,Vector3(-.2,0,.2),7)
	m.rod(Vector3(-.2,.62,-.2),Vector3(.24,.1,.2),.04,"3d3226")
	m.box(Vector3(.2,.62,-.6),Vector3(.28,.1,.16),"b9c4c9",Vector3(.3,.4,.5))
	m.box(Vector3(-.22,.5,-.6),Vector3(.12,.4,.08),"c9a23c",Vector3(.2,0,-.4))

# ---------------------------------------------------------------- a lit can
static func can_mesh(m):
	m.box(Vector3(0,-.2,0),Vector3(.34,.42,.2),"a5301c")
	m.box(Vector3(0,-.2,.11),Vector3(.24,.08,.02),"e6c04a",Vector3(0,0,.7))
	m.box(Vector3(0,-.2,.112),Vector3(.24,.08,.02),"e6c04a",Vector3(0,0,-.7))
	m.rod(Vector3(-.12,.04,0),Vector3(.12,.04,0),.025,"3a3632")
	m.rod(Vector3(.12,0,0),Vector3(.19,.12,.03),.035,"3a3632")
	m.solid(Vector3(.2,.17,.03),Vector3(.09,.14,.09),"d8c7a0",.4,Vector3(0,0,.4),5)

func fuel(g,s,_dt,me):
	s.over=true
	if not g.op.threat.spawn(g,s.p,0,false,3):return
	g.enemies.back().set_meta("den",CARRIER)
	g.enemies.back().stride*=1.25
	g.sound.warning("el_shot_fire",s.p-me,-8.,.6)

func carriers(g,dt):
	for z in g.enemies:
		if z.get_meta("den",-1)==HOARDER and not z.has_meta("sack"):
			z.set_meta("sack",true)
			z.piece(z.torso,"sack",sack_mesh)
		if z.get_meta("den",-1)!=CARRIER or z.health<=0:continue
		var key=z.get_instance_id()
		if not cans.has(key):
			var n=z.piece(z.arms[1],"can",can_mesh)
			n.position=Vector3(0,-.62,.14)
			var lamp=null
			if not g.reduced:
				lamp=OmniLight3D.new()
				lamp.omni_range=5.
				lamp.light_color=Color("ff8a34")
				lamp.position=Vector3(0,.3,.2)
				n.add_child(lamp)
			cans[key]=[n,lamp,0.]
		var row=cans[key]
		row[2]+=dt
		if row[1]:row[1].light_energy=2.+.7*sin(clock*23.)
		if row[2]>.07:
			row[2]=0.
			g.particle(row[0].global_position+Vector3(.1,.25,0),Vector3(rng.randf_range(-.5,.5),1.9,0),.11,"ff9b36",.4,false)
			if rng.randf()<.3:g.air.puff(row[0].global_position+Vector3.UP*.4,Vector3(-.5,1.5,.1),g.air.SMOKE,.2,.8,1.6,Color("2c2826"),.6)
		var gap=g.flat(z).distance_to(g.flat(g.player))
		if z.burning>0. or gap<1.5:g.damage(z,9999,Vector2.ZERO,false,false,"BLAST")

func fallen(g,z):
	if z.get_meta("den",-1)==HOARDER:
		g.bag.spill(g,g.flat(z),"gear",int(g.op.build.s.gear[1]>g.op.build.s.gear[2]),mini(3,2+g.room/2))
		for i in 3:g.bag.spill(g,g.flat(z)+Vector2.from_angle(i*2.1)*.9,"scrap",0,4+g.room)
	if z.get_meta("den",-1)!=CARRIER:return
	cans.erase(z.get_instance_id())
	var p=g.flat(z)
	# After the shot that did it, never inside the same step.
	g.incidents.append([.05,"blast",p,1,"FUEL"])
	for i in 4:g.fx_field.fire(g,g.resolve(p+Vector2.from_angle(i*1.6)*(.9 if i else 0.),.1),7.)

func steer(g,z,p,dist):
	if z.get_meta("den",-1)!=CHASER or live.get("kind","")!="runner" or live.has("down") or not live.has("at"):return null
	if dist<3.4 or z.health<z.vitality:return null
	var gap=p.distance_to(live.at)
	if gap<.8:return Vector2.ZERO
	return p.direction_to(live.at) if g.shot_limit(p,p.direction_to(live.at),gap)>=gap-.4 else null
