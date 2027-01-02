extends RefCounted
# How the horrors (100-109) fight: people who were put together wrong. Bodies
# are in horror_rig.gd. The state is the dictionary the other breeds use (meta
# "breed"), so saves, ground marks and freezing need nothing new. breeds.gd
# forwards to this file. Breed 30 and 31 are Alphas, alpha.gd fights for them.
const Mark=preload("res://old/telegraph.gd")
const Rig=preload("res://old/horror_rig.gd")
const FIRST=100
enum {TWINS,HEAP,WALKER,MATRON,INFANT,BEARER,CROWS,LURKER,CONVICT,WALL}
const RED="ff4e2b"
const VIGOR=[2.,1.1,1.6,1.05,1.,1.8,1.4,1.2,1.5,1.7]
# nearest and farthest start, windup, reach, blow, pause afterwards
const KIT={
	"clasp":[0.,2.4,1.05,2.6,15,2.6],"cross":[1.2,5.4,.95,1.15,9,2.2],
	"topple":[0.,2.4,1.25,1.7,16,3.],"reach":[1.4,5.4,.95,1.05,13,2.4],
	"birth":[2.4,12.,1.9,1.35,6,6.5],"wail":[0.,6.5,1.25,3.3,6,.4],"roll":[1.2,9.,1.1,1.2,12,3.4],
	"timber":[0.,4.1,1.55,1.2,20,4.],"flurry":[2.4,7.5,1.5,1.35,10,4.4],
	"drop":[0.,2.1,.95,1.2,8,3.],"lash":[1.4,5.4,1.05,1.05,11,3.],"lead":[0.,9.,.9,1.05,11,3.2],
	"press":[0.,3.,1.4,2.3,18,3.4]}
const OPENING=["clasp","topple","reach","birth","wail","timber","flurry","drop","lash","press"]
const LANES=["reach","roll","timber","lash","lead"]
const CLASP=2.5
# Half depth and half width of the ground the wall comes down on.
const SLAB=Vector2(1.15,1.85)
const CUE={"clasp":["voice_heavy",1.3],"cross":["voice_hunter",1.35],"topple":["gurgle",.5],"reach":["rattle",.6],"birth":["gurgle",.85],
	"wail":["howl",1.9],"roll":["voice_mutant",1.7],"timber":["planks",.6],"flurry":["crow",.8],"drop":["gurgle",1.35],
	"lash":["metal",.8],"lead":["metal",1.1],"press":["voice_heavy",.5]}
const VOICE=[["voice_hunter",.85],["voice_heavy",.6],["rattle",.7],["gurgle",.8],["voice_mutant",1.8],["voice_caller",.7],["crow",1.],["gurgle",1.3],["voice_hunter",1.1],["voice_heavy",.5]]
# Where they live and the first region they show up in.
# Town, industry, medical, military, flood, wild, containment, mesa, coast, hills.
const NATIVE=[
	[[106,0],[100,1],[108,1],[107,2]],[[108,1],[105,1],[101,2],[109,2]],[[103,1],[100,1],[104,2]],[[108,0],[105,2],[101,2]],
	[[103,1],[101,2],[109,3]],[[106,0],[107,1],[102,2],[105,2]],[[104,1],[101,1],[109,2],[102,2]],
	[[106,0],[105,1],[102,2]],[[106,1],[103,2],[109,3]],[[106,0],[102,1],[107,1],[104,3]]]
const TIPS=[
	"At half health they tear apart into two fast ones. Finish the pair with one big blow.",
	"It eats the dead and grows. Kill it first, or lure it off the bodies. It burns well.",
	"It only moves while you look away. Keep facing it.",
	"Shoot the belly while it strains. A burst belly gives birth to nothing.",
	"Break its line of sight when it screams. It rolls three times, then lies helpless.",
	"The pole falls straight ahead. Step aside, then strike while it is stuck.",
	"Shots scatter the flock and it gathers on you. Leave the mark, or use blasts.",
	"Step away from under it. It is helpless on the ground. Ice brings it down.",
	"The second lash lands where you are running. Stop after the first one.",
	"Its front shrugs off bullets. It turns slowly, so shoot the glowing back."]
const TIPS_VI=[
	"Còn nửa máu thì tách làm hai con chạy nhanh. Kết liễu cả đôi bằng một đòn thật mạnh.",
	"Nó ăn xác rồi lớn dần. Diệt nó trước hoặc dụ nó ra khỏi đống xác. Nó rất bén lửa.",
	"Nó chỉ di chuyển khi bạn quay đi. Hãy luôn nhìn về phía nó.",
	"Bắn vào bụng lúc nó đang rặn. Bụng vỡ rồi thì không đẻ được nữa.",
	"Nấp sau vật cản khi nó thét. Nó lăn ba lượt rồi nằm ngửa chịu trận.",
	"Cây cột đổ thẳng về phía trước. Bước sang bên rồi đánh lúc cột còn mắc kẹt.",
	"Trúng đạn, bầy quạ tản ra rồi tụ lại ngay chỗ bạn. Rời dấu hoặc dùng vụ nổ.",
	"Đừng đứng dưới nó. Rơi xuống đất thì nó bất lực. Băng cũng kéo được nó xuống.",
	"Đòn xích thứ hai đón đầu hướng bạn chạy. Hãy dừng lại sau đòn đầu.",
	"Mặt trước gần như trơ với đạn. Nó xoay chậm, hãy bắn vào lưng phát sáng."]
const EATS=6
const LITTER=3

static func born(z,id):
	var s=z.get_meta("breed")
	match id-FIRST:
		HEAP:
			s.mass=0
			s.base=z.vitality
		MATRON:s.births=0
		LURKER:s.high=1.

static func natives(g):
	var list=[]
	for row in NATIVE[g.op.tactics.HABITAT[g.op.s.map]]:
		if g.room>=row[1]:list.append(row[0])
	return list

static func front(z):return Vector2(sin(z.rotation.y),cos(z.rotation.y))

static func pace(g,z,s,dist):
	match z.breed-20:
		TWINS:return 1.45 if s.get("half",0) else .9
		HEAP:return .95-.05*s.get("mass",0)
		WALKER:return 0. if s.get("seen",0.)>0. else (1.15 if dist>2.4 else .8)
		MATRON:
			if s.get("small",false):return 1.7
			if s.get("burst",false) or s.get("births",0)>=LITTER:return 1.25
			return -.5 if dist<3.6 else (.95 if dist>7. else .3)
		INFANT:return 1.2 if dist>6. else .7
		BEARER:return .9 if dist>4. else .62
		CROWS:return 1.1
		LURKER:
			if s.get("ground",0.)>0.:return .5
			return (1.2 if dist>1. else .2) if s.get("high",0.)>.9 else 0.
		CONVICT:return 1.05 if dist>4.6 else .6
		WALL:return .7
	return 1.

# --- the clock --------------------------------------------------------------
static func tick(g,z,s,p,target,dt):
	match z.breed-20:
		TWINS:if s.get("split",false):part(g,z,s,p)
		HEAP:feast(g,z,s,p,dt)
		WALKER:watched(g,z,s,p,target,dt)
		MATRON:
			if s.get("small",false):z.kind=2
			elif s.get("spill",false):
				s.spill=false
				rupture(g,z,s,p)
		INFANT:if s.get("tired",false) and s.rest<=0.:s.tired=false
		CROWS:
			if s.get("scatter",false) and not s.cast and s.rest<=0. and z.frozen<=0.:s.wait=0.
		LURKER:dangle(g,z,s,dt)
		WALL:loom(g,z,s,p,target,dt)

# Two halves with their own share of what is left.
static func part(g,z,s,p):
	s.split=false
	s.half=1
	if s.cast:g.op.threat.Breeds.stop(z,s,.5)
	s.rest=.5
	s.wait=.9
	var share=maxi(1,roundi(z.vitality*.3))
	g.sound.warning("splat",p-g.flat(g.player),-7.,.7)
	g.arena.wreckage.scatter(g,z.position+Vector3.UP,Vector2.ZERO,"flesh","94342b",4)
	var side=front(z).orthogonal()*.6
	if g.op.threat.spawn(g,g.resolve(p+side,.4),0,false,FIRST+TWINS,-1,"split"):
		var n=g.enemies.back()
		var other=g.op.threat.Breeds.state(n)
		other.half=1
		other.rest=.8
		n.health=share
		n.vitality=share
		n.knock=side*4.
		z.vitality=share
		z.health=mini(z.health,share)
	z.position=g.surface(g.resolve(p-side,.4))

# It takes in the dead around it. Fire keeps it from eating.
static func feast(g,z,s,p,dt):
	s.meal=maxf(0.,s.get("meal",0.)-dt)
	if s.get("mass",0)>0:z.scale=Vector3.ONE*Rig.SIZE[HEAP]*(1.+.075*s.mass)
	if s.meal>0. or s.mass>=EATS or z.burning>0. or z.frozen>0. or s.cast:return
	for b in g.fallen:
		if not is_instance_valid(b) or b==z or b.kind==7 or b.fall<1. or not b.visible or b.feel.has("drag") or b.feel.has("stray") or g.flat(b).distance_to(p)>1.1+.65*z.scale.x:continue
		b.visible=false
		s.meal=.6
		s.mass+=1
		var gain=roundi(s.get("base",z.vitality)*.16)
		z.vitality+=gain
		z.health=minf(z.vitality,z.health+gain)
		g.sound.warning("feed" if g.sound.samples.has("feed") else "gurgle",p-g.flat(g.player),-10.,.7)
		for i in (4 if g.reduced else 9):g.particle(g.surface(g.flat(b),.3),g.world(g.flat(b).direction_to(p).rotated(.5*sin(i*2.4))*(2.+i%3),1.6),.07+.02*(i%3),"6b1813",.5,true)
		return

# A statue while somebody faces it. Turning round in time stops the blow too.
static func watched(g,z,s,p,target,dt):
	var gap=target.distance_to(p)
	var way=target.direction_to(p)
	if gap>.2 and gap<15. and g.aim.normalized().dot(way)>.64 and g.expedition.horde.seen(g,p) and g.shot_limit(target,way,gap)>=gap-.3:
		if s.get("seen",0.)<=0.:g.sound.warning("rattle",p-target,-15.,.5)
		s.seen=.22
	else:s.seen=maxf(0.,s.get("seen",0.)-dt)
	if s.seen<=0.:return
	z.cooldown=maxf(z.cooldown,.3)
	if s.cast and s.time>.4*s.duration:
		g.op.threat.Breeds.stop(z,s,.2)
		s.wait=1.1

static func dangle(g,z,s,dt):
	s.ground=maxf(0.,s.get("ground",0.)-dt)
	if s.get("high",0.)>.3 and z.frozen>0.:
		s.high=0.
		s.ground=2.8
		if s.cast:g.op.threat.Breeds.stop(z,s,0.)
		g.sound.warning("thud",g.flat(z)-g.flat(g.player),-8.,.9)
		return
	if s.get("hold",0.)>0.:
		s.ground=1.4
		return
	if s.cast or s.ground>0.:return
	if s.high<1.:s.high=minf(1.,s.high+dt*1.15)
	if s.high>.4:z.cooldown=maxf(z.cooldown,.3)

# It turns like a gate and nobody walks through it.
static func loom(g,z,s,p,target,dt):
	if not s.has("yaw"):s.yaw=p.direction_to(target).angle()
	if not s.cast and s.rest<=0. and z.frozen<=0.:s.yaw+=clampf(angle_difference(s.yaw,p.direction_to(target).angle()),-.75*dt,.75*dt)
	var at=(target-p).rotated(-s.yaw)
	# Nothing on its back can bite.
	if at.x<.3:z.cooldown=maxf(z.cooldown,.3)
	if absf(at.y)<1.55 and absf(at.x)<.78 and g.dash_time<=0. and z.frozen<=0.:
		at.x=move_toward(at.x,.8 if at.x>=0. else -.8,dt*6.)
		g.player.position=g.surface(g.resolve(p+at.rotated(s.yaw),.34))

# --- choosing a blow ----------------------------------------------------------
static func start(g,z,s,p,target,dist):
	var kind=z.breed-20
	var move=OPENING[[0,1,2,3,4,5,6,7,8,9][kind]]
	match kind:
		TWINS:if s.get("half",0):move="cross"
		WALKER:if s.get("seen",0.)>0.:return
		MATRON:if s.get("small",false) or s.get("burst",false) or s.get("births",0)>=LITTER or litter(g)>=4:return
		INFANT:if s.get("cried",false):move="roll"
		LURKER:if s.get("high",0.)<.95:return
	var row=KIT[move]
	var angry=kind==CROWS and s.get("scatter",false)
	if z.has_meta("sleep") or not angry and (dist<row[0] or dist>row[1]*(g.op.weather.sight if row[1]>4. else 1.)):return
	if g.op.threat.Breeds.busy(g)>=2:return
	var dir=p.direction_to(target) if dist>.1 else front(z)
	if g.shot_limit(p,dir,dist)<dist-.1 and kind not in [CROWS,LURKER]:return
	s.from=p
	s.to=p
	s.aim=dir.angle()
	s.reach=row[3]
	var lead=g.walking.limit_length(1.)
	match move:
		"cross":s.to=g.resolve(target+lead*1.,.4)
		"topple":
			s.reach=row[3]*(1.+.07*s.get("mass",0))
			s.to=p+dir*minf(dist,s.reach*.8)
		"birth":s.to=g.resolve(p+dir*1.7,.4)
		"flurry":s.to=g.resolve(target+lead*.9,.4)
		"drop":s.to=g.resolve(target+lead*.6,.34)
		"reach":lane(g,s,p,dir,dist+1.2)
		"roll":lane(g,s,p,dir,dist+2.4)
		"timber":lane(g,s,p,dir,4.1)
		"lash":lane(g,s,p,dir,dist+1.1)
		"press":
			# The slab lies in front of the wall, wherever the player stands.
			if absf(angle_difference(s.yaw,dir.angle()))>.8:return
			s.aim=s.yaw
			s.to=p+Vector2.from_angle(s.yaw)*1.55
	begin(g,z,s,move,p-target)

static func litter(g):
	var n=0
	for z in g.enemies:n+=int(z.breed==20+MATRON and z.health>0 and z.has_meta("breed") and z.get_meta("breed").get("small",false))
	return n

static func lane(g,s,p,dir,far):
	var limit=g.shot_limit(p,dir,far)
	s.wall=limit<far-.1
	s.from=p
	s.to=p+dir*maxf(.8,limit-.45)
	s.aim=dir.angle()

static func begin(g,z,s,move,away,quick=1.):
	var row=KIT[move]
	s.cast=move
	s.duration=row[2]*quick
	s.time=s.duration
	s.wait=row[5]
	s.struck=false
	s.hurt=0
	if not g.op.threat.Breeds.fair(g):
		# Never close the last way out. Wait for the other marks to go off.
		s.cast=""
		s.wait=.5
		return false
	mark(g,z,s)
	g.sound.warning(CUE[move][0],away,-11.,CUE[move][1])
	return true

static func shape(g,s):
	match s.cast:
		"clasp":return Mark.sector(g,s.to,s.reach,s.aim,CLASP)
		"wail":return Mark.cover(g,s.to,s.reach)
		"press":return slab(s.aim)
	return Mark.outline(s.to,s.reach,0)

static func slab(aim):
	var out=PackedFloat32Array()
	for i in Mark.RAYS:
		var way=Vector2.from_angle(TAU*i/Mark.RAYS-aim).abs()
		out.append(minf(SLAB.x/maxf(.001,way.x),SLAB.y/maxf(.001,way.y))*(.9+.1*fposmod(i*.618,1.)))
	return out

static func mark(g,z,s):
	var strip=s.cast in LANES
	z.marker=Mark.lay(g,g.level,Mark.LANE if strip else Mark.LEAVE,s.to,s.reach,RED,s,0,0,s.from if strip else null)
	if s.cast in ["clasp","wail","press"]:
		z.marker.shade(shape(g,s))
		z.marker.split(s.to,s.reach)

# Hazard rows in the format of alpha.gd.
static func zones(z,s,list):
	match s.cast:
		"clasp":
			for k in 5:list.append([s.time,s.time+.06,s.to+Vector2.from_angle(s.aim+CLASP*((k+.5)/5.-.5))*s.reach,s.reach*CLASP*.12,s.to])
			return
		"press":
			var side=Vector2.from_angle(s.aim).orthogonal()
			for k in 3:list.append([s.time,s.time+.06,s.to+side*(k-1)*1.05,1.2,null])
			return
	list.append([s.time,s.time+.06,s.to,s.reach,null])
	if s.cast in LANES:list.append([maxf(0.,s.time-.35*s.duration),s.time,s.to,Mark.BODY,s.from])

# --- the blow -------------------------------------------------------------------
static func run(g,z,s,p,target,dt):
	if not is_instance_valid(z.marker):mark(g,z,s)
	z.cooldown=maxf(z.cooldown,.3)
	var before=1.-s.time/s.duration
	s.time=maxf(0.,s.time-dt)
	var t=1.-s.time/s.duration
	match s.cast:
		"cross":if t>=.62:z.position=g.surface(g.resolve(s.from.lerp(s.to,smoothstep(.62,.98,t)),.4))
		"flurry":
			z.position=g.surface(s.from.lerp(s.to,smoothstep(.12,.86,t)))
			if t>.1 and not g.reduced and int(t*20.)!=int(before*20.):g.particle(z.position+Vector3(randf_range(-1.,1.),randf_range(.6,2.2),randf_range(-1.,1.)),Vector3(0,-.5,0),.05,"262934",.9,false)
		"drop":
			s.high=1.-smoothstep(.64,.96,t)
			z.position=g.surface(g.resolve(s.from.lerp(s.to,smoothstep(.3,.9,t)),.34))
		"birth":if int(t*9.)!=int(before*9.):g.particle(z.position+g.world(front(z)*.7,.8),g.world(front(z)*1.2,.7),.06,"d9c06f",.5,true)
	if s.cast in LANES and t>=.65:
		var last=smoothstep(.65,1.,before)
		var ratio=smoothstep(.65,1.,t)
		var span=s.from.distance_to(s.to)
		if s.cast=="roll":
			z.position=g.surface(g.resolve(s.from.lerp(s.to,ratio),.42))
			if not g.reduced and int(t*24.)!=int(before*24.):g.pyro.emit(g.Pyro.DUST,z.position+Vector3(0,.15,0),Vector3(0,.5,0),.9,.45,.04,.4)
		# The walker strides in behind its arm.
		elif s.cast=="reach":z.position=g.surface(g.resolve(s.from.move_toward(s.to,maxf(0.,span-1.5)*ratio),.34))
		if not s.struck and g.dash_time<=0. and Mark.in_strip(s.from,s.to,target,span*(last-1.),span*(ratio-1.)):
			s.struck=true
			wound(g,z,s,p)
			if s.cast in ["roll","timber"]:g.op.threat.Breeds.shove(g,p,1.3)
	if s.time<=0.:land(g,z,s,target)

static func wound(g,z,s,from):
	var health=g.player.health
	g.injure(KIT[s.cast][4]+g.room,"INFECTED",from,g.attack_id(z),"lash" if s.cast=="lead" else s.cast)
	if health<=g.player.health:return false
	if s.cast in ["wail","birth","lash","lead"]:g.op.s.slow=maxf(g.op.s.slow,1.4 if s.cast=="wail" else .8)
	return true

static func land(g,z,s,target):
	var move=s.cast
	var p=s.to
	var ahead=Vector2.from_angle(s.aim)
	var Breeds=g.op.threat.Breeds
	var hit=move not in LANES and g.dash_time<=0. and Mark.inside(p,shape(g,s),target)
	var hurt=hit and wound(g,z,s,p)
	Breeds.stop(z,s,.7)
	z.swipe=.35
	match move:
		"clasp":
			s.rest=1.2
			g.sound.play("crush")
		"cross":g.pyro.emit(g.Pyro.DUST,g.surface(p,.1),Vector3(0,.4,0),.8,.5,.04,.5)
		"topple":
			s.rest=1.5
			slam(g,p,s.reach*.8,70.)
		"reach":s.rest=.9
		"birth":deliver(g,z,s,p)
		"wail":
			s.cried=true
			s.rest=.25
			if hurt:Breeds.shove(g,p,1.1)
			for ally in g.enemies:
				if ally!=z and ally.kind!=7 and ally.health>0 and g.flat(ally).distance_to(p)<8.:ally.set_meta("haste",3.)
		"roll":tumble(g,z,s,target)
		"timber":
			s.rest=2.4
			for k in 3:g.arena.wreckage.pressure(g,s.from.lerp(p,.45+.27*k),1.1,95.)
			g.arena.terrain.impact(s.from.lerp(p,.8),.3)
			g.burst(s.from.lerp(p,.8),.5)
			g.sound.play("crush")
		"flurry":
			s.scatter=false
			s.peck=0
			s.rest=1.7
		"drop":
			s.high=0.
			s.ground=2.8
			s.rest=1.
			g.sound.warning("thud",p-target,-8.,.8)
			g.pyro.emit(g.Pyro.DUST,g.surface(p,.1),Vector3(0,.4,0),.8,.5,.04,.5)
			if hurt:
				s.hold=1.5
				s.rest=0.
				s.bites=.75
				s.pain=0
		"lash":
			# The second head has watched where the feet go.
			var at=g.flat(z)
			var goal=target+g.walking.limit_length(1.)*2.3
			var dir=at.direction_to(goal)
			var far=at.distance_to(goal)
			s.rest=.9
			if far>.8 and g.shot_limit(at,dir,far)>1.2:
				s.rest=0.
				lane(g,s,at,dir,minf(6.6,far+1.))
				s.reach=KIT.lead[3]
				if not begin(g,z,s,"lead",at-target):s.rest=.9
		"lead":s.rest=1.5
		"press":
			s.rest=1.9
			slam(g,p,1.8,150.)
			if hurt:Breeds.shove(g,g.flat(z),1.4)

static func slam(g,p,r,force):
	g.arena.wreckage.pressure(g,p,r,force)
	g.arena.terrain.impact(p,.3)
	g.burst(p,.5)
	g.sound.play("crush")

# Three runs, each from where the last one ended, then it is spent.
static func tumble(g,z,s,target):
	if s.get("wall",false):
		g.arena.wreckage.pressure(g,s.to+Vector2.from_angle(s.aim)*.6,1.3,80.)
		g.burst(s.to,.35)
	s.runs=s.get("runs",0)+1
	var at=g.flat(z)
	var dir=at.direction_to(target)
	var far=at.distance_to(target)
	if s.runs<3 and far>1. and far<11. and g.shot_limit(at,dir,far)>=far-.1:
		s.rest=0.
		lane(g,s,at,dir,far+2.2)
		s.reach=KIT.roll[3]
		if begin(g,z,s,"roll",at-target,.85):return
	s.runs=0
	s.cried=false
	s.tired=true
	s.rest=2.7
	g.sound.warning("voice_mutant",at-target,-10.,1.5)

static func deliver(g,z,s,p):
	s.births=s.get("births",0)+1
	s.rest=1.
	g.sound.warning("splat",p-g.flat(g.player),-7.,.8)
	for i in (6 if g.reduced else 16):g.particle(g.surface(p,.3),g.world(Vector2.from_angle(i*2.4)*(1.+.5*(i%3)),1.8),.07+.02*(i%4),"cfae74" if i%3 else "8d3f3c",.6,true)
	for side in [-1,1]:larva(g,p+Vector2.from_angle(s.aim).orthogonal()*.5*side)

static func larva(g,p):
	if not g.op.threat.spawn(g,g.resolve(p,.3),0,false,FIRST+MATRON,-1,"nest"):return
	var n=g.enemies.back()
	g.op.threat.Breeds.state(n).small=true
	n.health=maxi(8,roundi(n.vitality*.09))
	n.vitality=n.health
	n.kind=2
	n.set_meta("weight",1)

# The belly gives way before the birth is over.
static func rupture(g,z,s,p):
	s.burst=true
	if s.cast:g.op.threat.Breeds.stop(z,s,1.8)
	else:s.rest=1.8
	g.op.s.breaks+=1
	g.add_float(p,"BREAK","ffbe69",21)
	g.arena.wreckage.scatter(g,z.position+Vector3.UP*.9,front(z),"flesh","cfae74",4)
	g.op.threat.alpha.spill(g,p,g.resolve(p+front(z)*.9,.3),.5,g.attack_id(z),0)
	g.sound.play("splat")

# --- taking damage ----------------------------------------------------------------
static func absorb(g,z,s,amount,dir,critical,heavy):
	if z.breed>29:return amount
	if s.get("hold",0.)>0.:s.pain=s.get("pain",0)+amount
	var side=0. if dir.is_zero_approx() else dir.dot(front(z))
	match z.breed-20:
		TWINS:
			var left=z.health-amount
			if not s.get("half",0) and left>0. and left<=z.vitality*.5:s.split=true
		HEAP:if z.burning>0.:amount*=1.35
		MATRON:
			if s.cast=="birth":
				amount*=1.2
				s.hurt=s.get("hurt",0)+amount
				if s.hurt>=z.vitality*.12 and z.health>amount:s.spill=true
		INFANT:if s.get("tired",false):amount*=1.5
		BEARER:if not s.cast and s.rest>.3:amount*=1.4
		CROWS:
			if s.cast=="flurry":amount*=1.6 if heavy else .25
			else:
				if s.rest>0.:amount*=1.35
				s.peck=s.get("peck",0)+amount
				if s.peck>=z.vitality*.14:s.scatter=true
		LURKER:
			if s.get("high",0.)>.4:amount*=.4
			elif s.get("ground",0.)>0.:amount*=1.35
		WALL:
			if side>.3:amount*=1.6
			elif side<-.3 and not (s.rest>.3 and not s.cast):amount*=.4
	return maxi(1,roundi(amount))

static func fallen(g,z,s):
	if z.breed>29:return
	var p=g.flat(z)
	match z.breed-20:
		HEAP:
			# Not everybody in there was finished.
			if s.get("mass",0)>=3:
				for side in [-1,1]:g.op.threat.spawn(g,g.resolve(p+Vector2(.8*side,.2),.4),0,false,2,-1,"split")
		MATRON:if not s.get("small",false) and not s.get("burst",false) and s.get("births",0)<LITTER:larva(g,p+front(z)*.5)
		CROWS:
			g.sound.warning("crow",p-g.flat(g.player),-8.,1.1)
			for i in (6 if g.reduced else 14):g.particle(z.position+Vector3(sin(i*2.4)*.4,1.+.1*(i%5),cos(i*2.4)*.4),g.world(Vector2.from_angle(i*2.4)*(2.5+i%3),4.+.6*(i%4)),.1,"20222b",1.3,false)
