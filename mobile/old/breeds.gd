extends RefCounted
# How the drowned (80-84) and the fused (85-89) fight. Bodies are in
# breed_rig.gd. The whole state is one dictionary of plain values in the meta
# "breed", which the save keeps. Marks and mines are rebuilt from it.
const Mark=preload("res://old/telegraph.gd")
const Rig=preload("res://old/breed_rig.gd")
const Beasts=preload("res://old/beasts.gd")
const Horrors=preload("res://old/horrors.gd")
const FIRST=80
enum {DIVER,UNDERTOW,BILGE,SILT,LANTERN,PLATED,JUMPER,COIL,FOAMER,SAPPER}
const DROWNED="7fd4ea"
const RED="ff4e2b"
const VIGOR=[1.15,.95,1.3,1.,1.2,1.35,.95,1.1,1.05,1.05]
# name, nearest and farthest start, windup, reach, blow, pause afterwards
const KIT=[
	["hook",2.6,7.4,1.15,1.15,8,3.2],["lunge",1.2,5.2,1.,1.3,6,3.4],["burst",0.,2.7,1.25,2.9,13,6.],
	["rake",0.,2.4,.95,2.7,13,2.2],["lure",2.2,8.5,1.35,1.9,7,4.6],["ram",2.4,7.,1.25,1.3,16,3.6],
	["jet",2.8,8.4,1.3,1.7,14,2.6],["arc",0.,6.4,1.2,.9,11,3.4],["foam",0.,4.3,1.05,4.6,5,3.8],["lay",2.6,11.,.6,0.,0,3.4]]
const LANES=["hook","ram","arc"]
const ARCS={"rake":1.55,"foam":.86}
const LOOKS={"hook":[RED,0],"lunge":[RED,0],"burst":[DROWNED,0],"rake":[RED,0],"lure":["9ff7dd",0],"ram":[RED,0],"jet":["ff9b34",0],"arc":["74dbff",2],"foam":["c2e954",3]}
const CUE={"hook":["scrape",.8],"lunge":["gurgle",1.2],"burst":["gurgle",.7],"rake":["splash",1.1],"lure":["howl",1.5],"ram":["servo",.8],"jet":["jet",1.],"arc":["shock",.8],"foam":["servo",1.4],"lay":["click",.7]}
const MINES=3
const MINE_REACH=1.25
# What walks here besides the locals: enemy and the first room it shows up in.
# Town, industry, medical, military, flood, wild, containment, mesa, coast, hills.
const NATIVE=[
	[[83,2]],[[87,1],[89,1],[86,2]],[],[[85,1],[86,1],[89,2],[88,2]],
	[[81,0],[82,1],[80,1],[83,1],[84,2]],[[83,2]],[[88,1],[87,1],[85,2]],[],[[80,0],[81,0],[82,1],[84,1],[83,2]],[]]
# Share of trips on which the horde itself belongs to the family.
const TIDE={4:.45,8:.4}
const COLUMN={1:.22,3:.3,6:.26}
const TIPS=[
	"Step sideways out of the lane. A dash tears you off the hook.",
	"Dash or deal damage fast to break its grip.",
	"Burst it from range. It is harmless for a while after it empties.",
	"Watch for moving weeds. It takes full damage only above water.",
	"Leave the lit ground and shoot the lamp out.",
	"Shoot from behind, or strip the plates one by one. A wall stuns it.",
	"Count two jumps, then punish the dry jet pack.",
	"Stay out of the line between it and its partner.",
	"Hit the tank on its back. Step out of the cone.",
	"Lure the pack over its own mines. They blow when it dies."]
const TIPS_VI=[
	"Bước ngang khỏi đường móc. Dính rồi thì lướt để giật ra.",
	"Lướt hoặc gây sát thương nhanh để thoát khi bị ghì.",
	"Bắn vỡ từ xa. Xả hết nước thì nó gần như vô hại.",
	"Để ý đám rong đang trôi. Nó chỉ chịu đủ sát thương khi trồi lên.",
	"Rời vùng sáng rồi bắn vỡ chiếc đèn.",
	"Bắn từ sau lưng hoặc bóc từng tấm giáp. Đâm vào tường thì nó choáng.",
	"Chờ nó nhảy hai lần rồi bắn khi bình phản lực cạn.",
	"Đừng đứng giữa nó và con đi cùng.",
	"Bắn vào bình sau lưng. Bước khỏi luồng phun.",
	"Dụ cả bầy giẫm lên mìn của nó. Mìn nổ khi nó chết."]
static var stock={}

static func vigor(id):return VIGOR[id-80] if id<90 else (Beasts.VIGOR[id-90] if id<100 else Horrors.VIGOR[id-100])
static func tip(id,vi):
	if id>=100:return (Horrors.TIPS_VI if vi else Horrors.TIPS)[id-100]
	if id>=90:return (Beasts.TIPS_VI if vi else Beasts.TIPS)[id-90]
	return (TIPS_VI if vi else TIPS)[id-80]

static func fresh():
	return {"cast":"","time":0.,"duration":1.,"from":Vector2.ZERO,"to":Vector2.ZERO,"aim":0.,"wait":1.4,"rest":0.}

static func state(z):
	if not z.has_meta("breed"):z.set_meta("breed",fresh())
	return z.get_meta("breed")

# Once per body, before its health is read by anyone else.
static func born(z,id):
	var s=state(z)
	if id>=100:return Horrors.born(z,id)
	if id>=90:return Beasts.born(z,id)
	match id-FIRST:
		SILT:s.sunk=1.
		LANTERN:
			s.lamp=1.
			s.lens=roundi(z.vitality*.24)
		PLATED:
			s.plates=4
			s.plate=roundi(z.vitality*.17)
		JUMPER:s.fuel=2
		FOAMER:s.tank=roundi(z.vitality*.3)
		SAPPER:s.mines=[]

# A body that comes back from a save shows what it has already lost.
static func mount(z,id):
	(Rig if id<90 else (Beasts.Rig if id<100 else Horrors.Rig)).dress(z,id)
	if not z.has_meta("breed"):born(z,id)
	if id-FIRST==FOAMER:z.limbs[0].visible=state(z).tank>0

static func natives(g):
	var place=g.op.tactics.HABITAT[g.op.s.map]
	var list=[]
	for row in NATIVE[place]:
		if g.room>=row[1]:list.append(row[0])
	# Rain lets the drowned out of the drains anywhere.
	if raining(g) and place not in TIDE:list.append_array([81,83] if g.room else [81])
	return list

static func raining(g):
	return g.op.weather.active and g.op.weather.s.get("wet",0.)>.5

static func damp(g,p):
	return raining(g) or g.fx_field.wet.any(func(w):return w.distance_squared_to(p)<9.)

static func horde(place,room,roll):
	if room<1:return -1
	if roll<TIDE.get(place,0.):return 20
	if roll<COLUMN.get(place,0.):return 21
	return -1

# ---- Movement --------------------------------------------------------------
static func pace(g,z,id,dist):
	var s=state(z)
	if s.cast or s.rest>0. or s.get("hold",0.)>0. or s.get("reel",0.)>0.:return 0.
	if id>=100:return Horrors.pace(g,z,s,dist)
	if id>=90:return Beasts.pace(g,z,s,dist)
	var brood=1.18 if id<85 and damp(g,g.flat(z)) else 1.
	match id-FIRST:
		DIVER:return (.5 if dist<6. and dist>2. else 1.)*brood
		UNDERTOW:return 1.2*brood
		BILGE:return 1.4 if s.get("dry",0.)>0. else .84
		SILT:return (1.25 if s.sunk>.5 else 1.)*brood
		LANTERN:return (.45 if dist<6. else 1.)*brood if s.lamp>0. else 1.32
		PLATED:return .74+.17*(4-s.plates)
		JUMPER:return .2 if s.get("stall",0.)>0. else 1.
		COIL:return .92
		FOAMER:return (.55 if dist<3.6 else 1.) if s.tank>0 else 1.2
		SAPPER:
			# It keeps its distance only while it has mines left to lay.
			if s.get("laid",0)>=5 or s.mines.size()>=MINES:return 1.15
			return -.62 if dist<4.2 else (.35 if dist<6.5 else 1.)
	return 1.

static func busy(g):
	var n=0
	for z in g.enemies:
		if z.breed>=0 and z.health>0 and z.has_meta("breed") and z.get_meta("breed").cast not in ["","lay"]:n+=1
	return n

static func drop(z):
	if is_instance_valid(z.marker):z.marker.queue_free()
	z.marker=null

static func stop(z,s,rest=.6):
	drop(z)
	s.cast=""
	s.rest=rest

static func tick(g,z,id,dt):
	var s=state(z)
	var p=g.flat(z)
	var target=g.flat(g.player)
	var dist=p.distance_to(target)
	for key in ["rest","dry","stall","lay"]:
		if s.get(key,0.)>0.:s[key]=maxf(0.,s[key]-dt)
	if id-FIRST==SAPPER:minefield(g,z,s,target,dt)
	if id>=100:Horrors.tick(g,z,s,p,target,dt)
	elif id>=90:Beasts.tick(g,z,s,p,target,dt)
	if z.frozen>0.:
		# Freezing breaks a windup and any grip.
		if s.cast:stop(z,s)
		s.hold=0.
		s.reel=0.
		return
	if id-FIRST==SILT:surface(g,z,s,p,dist,dt)
	if s.get("reel",0.)>0.:
		reel(g,z,s,p,target,dt)
		return
	if s.get("hold",0.)>0.:
		grip(g,z,s,p,target,dt)
		return
	if s.cast:
		if id>=100:Horrors.run(g,z,s,p,target,dt)
		elif id>=90:Beasts.run(g,z,s,p,target,dt)
		else:run(g,z,s,id,p,target,dt)
		return
	s.voice=s.get("voice",2.+fposmod(z.position.x,3.))-dt
	if s.voice<=0.:
		s.voice=6.4
		if id>=100:
			if dist<12.:g.sound.warning(Horrors.VOICE[id-100][0],p-target,-19.,Horrors.VOICE[id-100][1])
		elif id>=90:
			if dist<12.:g.sound.warning(Beasts.VOICE[id-90][0],p-target,-19.,Beasts.VOICE[id-90][1])
		elif dist<10. and s.get("sunk",0.)<.5:g.sound.warning("gurgle" if id<85 else "servo",p-target,-20.,.8+.05*(id%7))
	s.wait-=dt
	if s.wait>0. or s.rest>0.:return
	s.wait=.3
	if id>=100:Horrors.start(g,z,s,p,target,dist)
	elif id>=90:Beasts.start(g,z,s,p,target,dist)
	else:start(g,z,s,id-FIRST,p,target,dist)

# ---- Choosing a blow ---------------------------------------------------------
static func start(g,z,s,kind,p,target,dist):
	var kit=KIT[kind]
	var move=kit[0]
	if z.has_meta("sleep") or dist<kit[1] or dist>kit[2]*g.op.weather.sight+.01*float(kit[2]<3.):return
	match kind:
		BILGE:if s.get("dry",0.)>0.:return
		SILT:if s.sunk>.4:return
		LANTERN:if s.lamp<=0.:return
		JUMPER:if s.get("stall",0.)>0.:return
		FOAMER:if s.tank<=0:return
		SAPPER:if s.get("laid",0)>=5 or s.mines.size()>=MINES or s.mines.any(func(m):return m[0].distance_to(p)<2.):return
	if move!="lay" and busy(g)>=2:return
	var dir=p.direction_to(target) if dist>.1 else Vector2(sin(z.rotation.y),cos(z.rotation.y))
	var open=g.shot_limit(p,dir,dist)>=dist-.1
	if not open and move not in ["lay","burst"]:return
	s.from=p
	s.to=p
	s.aim=dir.angle()
	match move:
		"hook":s.to=p+dir*maxf(1.,g.shot_limit(p,dir,minf(kit[2],dist+1.5))-.2)
		"ram":
			var limit=g.shot_limit(p,dir,dist+2.2)
			s.wall=limit<dist+2.1
			s.to=p+dir*maxf(1.,limit-.55)
		"lunge":s.to=g.resolve(target+g.walking.limit_length(1.)*.8,.4)
		"lure":s.to=g.resolve(target+g.walking.limit_length(1.)*.7,.3)
		"jet":s.to=g.resolve(target+g.walking.limit_length(1.)*1.1,.45)
		"arc":
			var mate=partner(g,z,p,target)
			if mate!=null:
				s.to=mate
				s.aim=(mate-p).angle()
			elif dist<4.6:s.to=p+dir*maxf(1.,g.shot_limit(p,dir,5.)-.2)
			else:return
	s.cast=move
	s.duration=kit[3]
	s.time=s.duration
	s.wait=kit[6]
	if move!="lay" and not fair(g):
		# Never close the last way out. Wait for the other marks to go off.
		s.cast=""
		s.wait=.5
		return
	if move!="lay":mark(g,z,s,kit[4])
	g.sound.warning(CUE[move][0],p-target,-11.,CUE[move][1])

static func fair(g):
	var list=g.op.threat.alpha.zones(g)
	return list.size()<2 or g.op.threat.alpha.escape(g,list)

# The other end of an arc: any fused body the player walks past.
static func partner(g,z,p,target):
	var best=1.7
	var found=null
	for other in g.enemies:
		if other==z or other.health<=0 or other.breed<PLATED or other.breed>SAPPER:continue
		var q=g.flat(other)
		var gap=p.distance_to(q)
		if gap<2. or gap>7.5 or g.shot_limit(p,p.direction_to(q),gap)<gap-.1:continue
		var d=Geometry2D.get_closest_point_to_segment(target,p,q).distance_to(target)
		if d<best:
			best=d
			found=q
	return found

static func mark(g,z,s,r):
	var look=LOOKS[s.cast]
	var lane=s.cast in LANES
	z.marker=Mark.lay(g,g.level,Mark.LANE if lane else Mark.LEAVE,s.to,r,look[0],s,look[1],0,s.from if lane else null)
	if ARCS.has(s.cast) or s.cast=="burst":
		z.marker.shade(shape(g,s,r))
		z.marker.split(s.to,r)

static func shape(g,s,r):
	if ARCS.has(s.cast):return Mark.sector(g,s.to,r,s.aim,ARCS[s.cast])
	if s.cast=="burst":return Mark.cover(g,s.to,r)
	return Mark.outline(s.to,r,LOOKS[s.cast][1])

# Hazard rows in the format of alpha.gd.
static func zones(g):
	var list=[]
	for z in g.enemies:
		if z.breed<0 or z.health<=0 or not z.has_meta("breed"):continue
		var s=z.get_meta("breed")
		if s.cast in ["","lay"]:continue
		if z.breed>19:
			Horrors.zones(z,s,list)
			continue
		if z.breed>SAPPER:
			Beasts.zones(z,s,list)
			continue
		var r=KIT[z.breed][4]
		if ARCS.has(s.cast):
			for k in 5:list.append([s.time,s.time+.06,s.to+Vector2.from_angle(s.aim+ARCS[s.cast]*((k+.5)/5.-.5))*r,r*ARCS[s.cast]*.12,s.to])
			continue
		list.append([s.time,s.time+.06,s.to,r,null])
		if s.cast in LANES:list.append([maxf(0.,s.time-.35*s.duration),s.time,s.to,Mark.BODY,s.from])
	return list

# ---- The blow ----------------------------------------------------------------
static func run(g,z,s,id,p,target,dt):
	var kind=id-FIRST
	if s.cast=="lay":
		s.lay=.4
		s.time-=dt
		if s.time<=0.:
			s.cast=""
			s.mines.append([p,1.,-1.])
			s.laid=s.get("laid",0)+1
			g.sound.warning("click",p-target,-10.,.8)
		return
	if not is_instance_valid(z.marker):mark(g,z,s,KIT[kind][4])
	z.rotation.y=lerp_angle(z.rotation.y,PI*.5-s.aim,1.-exp(-dt*11.))
	var before=1.-s.time/s.duration
	s.time=maxf(0.,s.time-dt)
	var t=1.-s.time/s.duration
	if s.cast in LANES and t>=.65:
		var last=smoothstep(.65,1.,before)
		var ratio=smoothstep(.65,1.,t)
		var span=s.from.distance_to(s.to)
		if s.cast=="ram":z.position=g.surface(g.resolve(s.from.lerp(s.to,ratio),.5))
		else:line(g,z,s,ratio)
		if g.dash_time<=0. and Mark.in_strip(s.from,s.to,target,span*(last-1.),span*(ratio-1.)):
			var health=g.player.health
			g.injure(KIT[kind][5],"INFECTED",s.from,g.attack_id(z),s.cast)
			if s.cast=="hook":
				s.reel=.75
				s.bite=health>g.player.health
				g.sound.warning("scrape",p-target,-8.,1.3)
				stop(z,s,0.)
				return
			if s.cast=="arc" and health>g.player.health:g.op.build.s.cool+=.6
	elif s.cast=="lunge" and t>=.6:z.position=g.surface(g.resolve(s.from.lerp(s.to,smoothstep(.6,1.,t)),.4))
	elif s.cast=="jet" and t>=.4:
		z.position=g.surface(g.resolve(s.from.lerp(s.to,smoothstep(.4,.95,t)),.4))
		if not g.reduced:g.particle(z.position+Vector3(0,2.2*sin(PI*(t-.4)/.6)+.5,0),Vector3(0,-3.4,0),.12,"ffb14a",.3,false)
	if s.time<=0.:land(g,z,s,kind,target)

static func line(g,z,s,ratio):
	var a=z.position+Vector3.UP*1.2
	var b=g.surface(s.from.lerp(s.to,ratio),.6)
	if s.cast=="hook":g.beam(a,b,.035,"7a6a55",.05)
	else:zap(g,a,b)

static func zap(g,a,b):
	var last=a
	var n=3 if g.reduced else 5
	for i in range(1,n+1):
		var q=a.lerp(b,i/float(n))
		if i<n:q+=Vector3(sin(i*7.3+g.run_time*31.),cos(i*3.1+g.run_time*23.),cos(i*5.7+g.run_time*27.))*.28
		g.beam(last,q,.045,"a5f3ff",.09)
		last=q

static func land(g,z,s,kind,target):
	var move=s.cast
	var kit=KIT[kind]
	var p=s.to
	var who=g.attack_id(z)
	var hit=g.dash_time<=0. and move not in LANES and Mark.inside(p,shape(g,s,kit[4]),target)
	stop(z,s,.75)
	z.swipe=.35
	match move:
		"lunge":
			if hit:
				g.injure(kit[5],"INFECTED",p,who,"grip")
				s.hold=1.7
				s.rest=0.
				s.bites=.7
				s.pain=0
				g.sound.warning("gurgle",p-target,-6.,.9)
				return
		"burst":
			s.dry=7.
			splash(g,p,2.6)
			if g.op.elements.g:g.op.elements.soak(p,2.4,16.)
			if hit:shove(g,p,1.7)
		"rake":
			splash(g,p+Vector2.from_angle(s.aim)*1.4,.8)
			s.away=2.2
		"lure":
			g.burst(p,.2,true)
			if hit:
				g.op.s.slow=maxf(g.op.s.slow,1.3)
				for ally in g.enemies:
					if ally.kind!=7 and ally.health>0 and g.flat(ally).distance_to(p)<8.:ally.set_meta("haste",3.)
				g.sound.warning("howl",p-target,-9.,1.3)
		"ram":
			g.arena.wreckage.pressure(g,p,1.5,64.)
			if s.get("wall",false):
				s.rest=2.3
				g.burst(p,.4)
				g.sound.play("metal")
				shed(g,z,s,Vector2.from_angle(s.aim))
		"jet":
			g.burst(p,.4)
			g.fx_field.ignite(g,p,1.2,who)
			s.fuel-=1
			if s.fuel<=0:
				s.fuel=2
				s.stall=2.6
				s.rest=0.
				g.sound.warning("servo",p-target,-9.,.6)
		"arc":
			zap(g,g.surface(s.from,1.2),g.surface(p,1.2))
			if g.op.elements.g and g.op.elements.wet(p):g.op.elements.conduct(p)
		"foam":
			spray(g,z,s)
			if hit:
				g.armor=maxi(0,g.armor-1)
				g.op.s.slow=maxf(g.op.s.slow,1.7)
	if hit:g.injure(kit[5],"INFECTED",p,who,move)

static func spray(g,z,s):
	for i in (10 if g.reduced else 22):
		var way=Vector2.from_angle(s.aim+ARCS.foam*(fposmod(i*.618,1.)-.5))
		g.particle(z.position+Vector3.UP*1.05,g.world(way*(3.5+i%5),.6),.1+.02*(i%4),"d5e07a" if i%3 else "eef0c0",.5,true)

static func splash(g,p,size):
	g.sound.warning("splash",p-g.flat(g.player),-9.,1.15-.1*size)
	for i in (8 if g.reduced else 18):
		var way=Vector2.from_angle(i*2.4)*size*(.7+.4*(i%3))
		g.particle(g.surface(p,.3),g.world(way,2.4+size*(.5+.3*(i%2))),.05+.022*(i%4),"b9dfe4" if i%3 else "6fa9b8",.55,true)

static func shove(g,p,far):
	var q=g.flat(g.player)
	var way=p.direction_to(q) if p.distance_to(q)>.1 else Vector2.RIGHT
	g.player.position=g.surface(g.resolve(q+way*minf(far,g.shot_limit(q,way,far)),.34))

# On the hook the body is hauled in. A dash, a roll or a wall tears it off.
static func reel(g,z,s,p,target,dt):
	s.reel=maxf(0.,s.reel-dt)
	var gap=p.distance_to(target)
	if g.dash_time>0. or gap<1.25 or g.shot_limit(target,target.direction_to(p),gap)<gap-.3:s.reel=0.
	else:g.player.position=g.surface(g.resolve(target.move_toward(p,dt*8.6),.34))
	g.beam(z.position+Vector3.UP*1.2,g.player.position+Vector3.UP*.9,.035,"7a6a55",.05)
	if s.reel<=0.:
		s.rest=.55
		z.cooldown=maxf(z.cooldown,.5)

static func grip(g,z,s,p,target,dt):
	s.hold=maxf(0.,s.hold-dt)
	g.op.s.slow=maxf(g.op.s.slow,.2)
	var way=target.direction_to(p) if p.distance_to(target)>.05 else Vector2.RIGHT
	z.position=g.surface(g.resolve(target+way*.5,.3))
	z.rotation.y=atan2(-way.x,-way.y)
	s.bites-=dt
	if s.bites<=0.:
		s.bites=.75
		g.injure(4,"INFECTED",p,g.attack_id(z),"grip")
	if g.dash_time>0. or s.get("pain",0)>=maxi(18,roundi(z.vitality*.2)):
		s.hold=0.
		z.knock+=way*3.5
	if s.hold<=0.:
		s.rest=1.2
		s.wait=maxf(s.wait,2.6)

# Under the surface until the prey is close, and down again after a strike.
static func surface(g,z,s,p,dist,dt):
	s.away=maxf(0.,s.get("away",0.)-dt)
	var down=not s.cast and s.rest<=0. and s.away<=0. and dist>(3.2 if s.sunk>.5 else 5.4)
	var was=s.sunk
	s.sunk=move_toward(s.sunk,float(down),dt*(1.4 if down else 3.4))
	if was>.5 and s.sunk<=.5:
		splash(g,p,.7)
		s.wait=minf(s.wait,.2)
	elif s.sunk>.6:
		s.trail=s.get("trail",0.)-dt
		if s.trail<=0.:
			s.trail=.32
			g.particle(z.position+Vector3(0,.12,0),Vector3(sin(p.x*7.)*.5,.9,cos(p.y*7.)*.5),.06,"9fc3bd",.5,true)

# ---- Mines -------------------------------------------------------------------
static func minefield(g,z,s,target,dt):
	var nodes=z.get_meta("mine_nodes") if z.has_meta("mine_nodes") else []
	while nodes.size()>s.mines.size():
		var n=nodes.pop_back()
		if is_instance_valid(n):n.queue_free()
	for i in s.mines.size():
		var m=s.mines[i]
		if i>=nodes.size() or not is_instance_valid(nodes[i]):
			var n=mine_node(g,m[0])
			if i<nodes.size():nodes[i]=n
			else:nodes.append(n)
		m[1]=maxf(0.,m[1]-dt)
	z.set_meta("mine_nodes",nodes)
	for m in s.mines.duplicate():
		if m[1]>0.:continue
		var trod=m[0].distance_to(target)<MINE_REACH and g.dash_time<=0.
		for other in g.enemies:
			if trod:break
			if other!=z and other.kind!=7 and other.breed!=SAPPER and other.health>0 and g.flat(other).distance_to(m[0])<.55 and target.distance_to(m[0])<9.:trod=true
		if not trod or g.op.threat.pending.size()>=6:continue
		var i=s.mines.find(m)
		s.mines.remove_at(i)
		if is_instance_valid(nodes[i]):nodes[i].queue_free()
		nodes.remove_at(i)
		blow(g,m[0],.8,g.attack_id(z))

static func mine_node(g,p):
	if not stock.has("mine"):
		var m=Rig.Geo.new()
		Rig.mine(m,Vector3(0,.05,0))
		stock.mine=m.mesh(Rig.STEEL)
	var n=MeshInstance3D.new()
	n.mesh=stock.mine
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(n)
	n.position=g.surface(p)
	n.rotation.y=p.x*3.
	return n

static func blow(g,p,delay,who):
	g.sound.warning("click",p-g.flat(g.player),-5.,1.6)
	g.op.threat.add_alert(g,p,"shell",1.6,delay,14,who)

# Ground marks of both families and their Alphas, when they go off.
static func alert(g,a,nearby):
	var p=a[1]
	if a[2]=="soak":
		splash(g,p,a[3])
		if g.op.elements.g:g.op.elements.soak(p,a[3]+.3,16.)
		if nearby and g.dash_time<=0.:shove(g,p,1.1)
		return
	g.burst(p,.55)
	g.sound.play("boom")
	g.arena.terrain.impact(p,.4)
	g.arena.wreckage.pressure(g,p,a[3],58.)
	for z in g.enemies.duplicate():
		if z.kind!=7 and z.health>0 and g.flat(z).distance_to(p)<a[3]+.2:g.damage(z,44,p.direction_to(g.flat(z)),false,true,"BLAST")

# ---- Taking damage -------------------------------------------------------------
static func shed(g,z,s,dir):
	if s.get("plates",0)<=0:return
	s.plates-=1
	s.plate=roundi(z.vitality*.17)
	g.arena.wreckage.scatter(g,z.position+Vector3.UP*1.2,dir,"drum","59605a",3)
	g.add_float(g.flat(z),"BREAK","ffbe69",21)
	g.op.s.breaks+=1
	g.sound.play("metal")

static func absorb(g,z,amount,dir,critical,heavy):
	var s=state(z)
	if z.breed>19:return Horrors.absorb(g,z,s,amount,dir,critical,heavy)
	if z.breed>SAPPER:return Beasts.absorb(g,z,s,amount,dir,critical,heavy)
	var front=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	var ahead=not dir.is_zero_approx() and dir.dot(front)<-.2
	var behind=not dir.is_zero_approx() and dir.dot(front)>.3
	if s.get("hold",0.)>0.:s.pain=s.get("pain",0)+amount
	match z.breed:
		SILT:if s.sunk>.5:amount*=.45
		LANTERN:
			if s.lamp>0. and (critical or ahead):
				s.lens-=amount*(2. if critical else .6)
				if s.lens<=0.:
					s.lamp=0.
					if s.cast:stop(z,s,1.4)
					else:s.rest=1.4
					g.op.s.breaks+=1
					g.add_float(g.flat(z),"BREAK","9ff7dd",21)
					g.sound.play("crack_ice")
					if g.op.elements.g:g.op.elements.soak(g.flat(z),1.6,10.)
		PLATED:
			if s.plates>0 and not behind:
				s.plate-=amount*(2. if heavy or critical else 1.)
				g.sound.play("metal")
				if s.plate<=0.:shed(g,z,s,dir)
				amount*=.55 if heavy or critical else .3
		JUMPER:if s.get("stall",0.)>0.:amount*=1.5
		BILGE:if s.get("dry",0.)>0.:amount*=1.25
		FOAMER:
			if s.tank>0 and (behind or critical or heavy):
				s.tank-=amount
				if s.tank<=0:
					if s.cast:stop(z,s,1.6)
					else:s.rest=1.6
					z.limbs[0].visible=false
					g.op.s.breaks+=1
					g.add_float(g.flat(z),"BREAK","c2e954",21)
					g.op.threat.alpha.spill(g,g.flat(z),g.flat(z),.3,g.attack_id(z),0)
					amount+=z.vitality*.15
	return maxi(1,roundi(amount))

static func fallen(g,z):
	drop(z)
	var s=state(z)
	if z.breed>19:return Horrors.fallen(g,z,s)
	if z.breed>SAPPER:return Beasts.fallen(g,z,s)
	var p=g.flat(z)
	var who=g.attack_id(z)
	match z.breed:
		BILGE:if s.get("dry",0.)<=0.:g.op.threat.add_alert(g,p,"soak",2.1,1.,9,who)
		JUMPER:if s.fuel>0 and s.get("stall",0.)<=0.:g.op.threat.add_alert(g,p,"shell",1.7,1.1,11,who)
		SAPPER:
			for m in s.mines:blow(g,m[0],1.2,who)
			if z.has_meta("mine_nodes"):
				for n in z.get_meta("mine_nodes"):
					if is_instance_valid(n):n.queue_free()
				z.remove_meta("mine_nodes")
			s.mines=[]
