extends RefCounted
# How the beasts and monsters (90-99) fight. Bodies are in beast_rig.gd. The
# state is the same plain dictionary the drowned use (meta "breed"), so saves,
# ground marks and freezing need nothing new. breeds.gd forwards to this file.
const Mark=preload("res://old/telegraph.gd")
const Rig=preload("res://old/beast_rig.gd")
const FIRST=90
enum {HOUND,MASTIFF,RATS,TUSKER,BEAR,CENTIPEDE,SPIDER,MAW,STAG,BAT}
const RED="ff4e2b"
const VIGOR=[.95,.85,1.15,.9,1.75,1.55,1.5,1.15,1.5,.85]
# name, nearest and farthest start, windup, reach, blow, pause afterwards
const KIT=[
	["pounce",1.4,4.8,.8,1.1,7,2.1],["charge",2.,7.2,1.2,1.35,14,3.4],["gnaw",0.,1.5,.75,1.35,5,1.1],
	["gore",3.,9.,1.3,1.35,16,3.8],["maul",0.,3.,1.2,3.2,17,2.8],["snap",.8,4.4,1.05,1.05,10,2.4],
	["pounce",2.2,6.2,1.1,1.45,11,2.8],["gulp",0.,5.2,1.75,2.1,18,3.8],["gallop",2.6,9.5,1.05,1.2,12,3.2],
	["swoop",2.4,8.,1.,1.05,8,2.6]]
# The spider spits a web between two leaps.
const WEB=["web",2.4,8.,1.05,1.5,3,2.]
const LANES=["charge","gore","snap","gallop","swoop"]
const ARCS={"maul":1.9}
const LOOKS={"web":["e8e2cf",0]}
const CUE={"pounce":["hound_bark",1.],"charge":["mastiff_bark",1.],"gnaw":["rats",1.],"gore":["boar_squeal",1.],"maul":["bear_roar",1.],
	"snap":["centi_click0",1.],"web":["spider_web",1.],"gulp":["maw_inhale",1.],"gallop":["stag_bellow",1.],"swoop":["bat_screech",1.]}
const PULL=2.7
const VOICE=[["hound_growl",1.],["hound_growl",.68],["rats",1.],["boar_grunt",1.],["bear_huff",1.],["centi_click",1.],["spider_hiss",1.],["maw_gulp",.9],["bear_huff",1.5],["bat_wing",1.]]
# Where they live and the first region they show up in.
# Town, industry, medical, military, flood, wild, containment, mesa, coast, hills.
const NATIVE=[
	[[90,0],[92,0],[91,1],[99,2]],[[92,0],[91,1],[96,2]],[[92,0],[97,2],[96,1]],[[90,0],[91,1],[95,2]],
	[[92,0],[95,1],[97,2]],[[90,0],[93,0],[98,1],[94,2]],[[97,1],[96,1],[95,2],[91,1]],
	[[90,0],[95,1],[99,1],[93,1]],[[92,0],[99,1],[97,2],[95,2]],[[93,0],[98,1],[94,2],[99,1]]]
const PACK={90:2,92:1,99:1}
const TIPS=[
	"Do not get hurt near a pack. Fresh blood drives every hound wild.",
	"Step out of the lane at the last moment. It overruns and tires.",
	"Use fire, blasts or wide shots. Single bullets only pick off a few rats.",
	"Its skull turns bullets. Make it hit a wall, then shoot the flank.",
	"When it stands up, get behind it. It is open after both paws land.",
	"Every ring it loses makes it faster. Save a burst for the end.",
	"Leave the pale mark or the web holds you for its leap.",
	"Dash out of the pull, or shoot into the open mouth for more damage.",
	"It turns and runs a second time. Do not step back into its path.",
	"It is weakest just after a dive, when it sits on the ground."]
const TIPS_VI=[
	"Đừng để dính đòn gần bầy. Máu tươi làm cả đàn hóa điên.",
	"Bước khỏi đường lao vào phút chót. Nó trượt quá đà rồi hụt hơi.",
	"Dùng lửa, nổ hoặc đạn tỏa. Đạn đơn chỉ hạ được vài con chuột.",
	"Hộp sọ cản đạn. Dụ nó húc tường rồi bắn vào sườn.",
	"Khi nó đứng dậy, hãy vòng ra sau. Giáng xong hai chân trước là nó sơ hở.",
	"Mất càng nhiều đốt, nó càng nhanh. Giữ sức cho lúc cuối.",
	"Rời vệt trắng, nếu không tơ sẽ giữ chân bạn cho cú nhảy.",
	"Lướt ra khỏi luồng hút, hoặc bắn vào miệng đang mở để gây thêm sát thương.",
	"Nó quay đầu chạy lần hai. Đừng bước lại vào đường cũ.",
	"Nó yếu nhất ngay sau cú bổ nhào, lúc còn đậu dưới đất."]

static func kit(z,s):return WEB if s.cast=="web" else KIT[z.breed-10]

static func born(z,id):
	var s=z.get_meta("breed")
	if id-FIRST==CENTIPEDE:s.rings=7

static func natives(g):
	var list=[]
	for row in NATIVE[g.op.tactics.HABITAT[g.op.s.map]]:
		if g.room>=row[1]:list.append(row[0])
	return list+preload("res://old/horrors.gd").natives(g)

# A beast rarely comes alone. threat.gd calls this a moment after the first.
static func company(g,id,p):
	for i in PACK.get(id,0):
		var at=g.resolve(p+Vector2.from_angle(i*2.4+p.x)*1.1,.4)
		g.op.threat.spawn(g,at,0,false,id,-1,"pack")

static func pace(g,z,s,dist):
	var hot=1.35 if s.get("frenzy",0.)>0. else 1.
	match z.breed-10:
		HOUND:return hot*(1.5 if dist>4.4 else (.72 if s.wait>.6 else 1.1))
		MASTIFF:return .95 if dist>5. else .7
		RATS:return 1.22
		TUSKER:return .85
		BEAR:return 1.05 if dist>4. else .8
		CENTIPEDE:return .8+.12*(7-s.get("rings",7))
		SPIDER:return 1.25 if dist>5. else .35
		MAW:return .78
		STAG:return 1.2 if dist>5. else .45
		# It keeps off until the next dive.
		BAT:return -.7 if dist<3.6 and s.wait>.4 else (1.3 if dist>6. else .5)
	return 1.

# Blood in the air: called when a beast has wounded the player.
static func frenzy(g,p):
	var any=false
	for z in g.enemies:
		if z.breed==10+HOUND and z.health>0 and g.flat(z).distance_to(p)<13.:
			z.get_meta("breed").frenzy=3.4
			any=true
	if any:g.sound.warning("howl",Vector2(0,-2),-12.,1.35)

# The beasts' part of the clock. True while it holds the body itself.
static func tick(g,z,s,p,target,dt):
	if s.get("frenzy",0.)>0.:s.frenzy=maxf(0.,s.frenzy-dt)
	if z.breed==10+MAW and s.has("gape"):s.erase("gape")
	if z.breed==10+BAT:s.low=float(s.rest>0. or s.cast=="swoop" and s.time<.38*s.duration)

static func start(g,z,s,p,target,dist):
	var row=KIT[z.breed-10]
	if z.breed==10+SPIDER and not s.get("spun",false):row=WEB
	if z.has_meta("sleep") or dist<row[1] or dist>row[2]*(g.op.weather.sight if row[2]>4. else 1.):return
	if row[0]!="gnaw" and g.op.threat.Breeds.busy(g)>=(3 if z.breed==10+HOUND else 2):return
	var dir=p.direction_to(target) if dist>.1 else Vector2(sin(z.rotation.y),cos(z.rotation.y))
	if g.shot_limit(p,dir,dist)<dist-.1:return
	s.from=p
	s.to=p
	s.aim=dir.angle()
	var lead=g.walking.limit_length(1.)
	match row[0]:
		"pounce":s.to=g.resolve(target+lead*(.7 if z.breed==10+HOUND else 1.1),.4)
		"web":s.to=g.resolve(target+lead*1.2,.3)
		"gulp":s.to=p+dir*1.1
		"charge","gore","gallop","snap","swoop":lane(g,z,s,p,dir,dist+{"charge":2.6,"gore":3.4,"gallop":4.2,"snap":1.,"swoop":2.2}[row[0]])
	begin(g,z,s,row,p-target)

static func lane(g,z,s,p,dir,reach):
	var limit=g.shot_limit(p,dir,reach)
	s.wall=limit<reach-.1
	s.from=p
	s.to=p+dir*maxf(.8,limit-.5)
	s.aim=dir.angle()

static func begin(g,z,s,row,away):
	s.cast=row[0]
	s.duration=row[3]*(.82 if s.get("frenzy",0.)>0. else 1.)
	s.time=s.duration
	s.wait=row[6]*(.6 if s.get("frenzy",0.)>0. else 1.)
	s.struck=false
	if not g.op.threat.Breeds.fair(g):
		s.cast=""
		s.wait=.5
		return
	if s.cast!="gnaw":mark(g,z,s)
	var cue=["spider_hiss",1.] if s.cast=="pounce" and z.breed-10==SPIDER else CUE[s.cast]
	g.sound.warning(cue[0],away,-13.,cue[1])

static func mark(g,z,s):
	var r=kit(z,s)[4]
	var look=LOOKS.get(s.cast,[RED,0])
	var is_lane=s.cast in LANES
	z.marker=Mark.lay(g,g.level,Mark.LANE if is_lane else Mark.LEAVE,s.to,r,look[0],s,look[1],0,s.from if is_lane else null)
	if ARCS.has(s.cast):
		z.marker.shade(Mark.sector(g,s.to,r,s.aim,ARCS[s.cast]))
		z.marker.split(s.to,r)

# Hazard rows in the format of alpha.gd.
static func zones(z,s,list):
	var r=kit(z,s)[4]
	if ARCS.has(s.cast):
		for k in 5:list.append([s.time,s.time+.06,s.to+Vector2.from_angle(s.aim+ARCS[s.cast]*((k+.5)/5.-.5))*r,r*ARCS[s.cast]*.12,s.to])
		return
	list.append([s.time,s.time+.06,s.to,r,null])
	if s.cast in LANES:list.append([maxf(0.,s.time-.38*s.duration),s.time,s.to,Mark.BODY,s.from])

static func run(g,z,s,p,target,dt):
	if s.cast!="gnaw" and not is_instance_valid(z.marker):mark(g,z,s)
	var face=p.direction_to(target).angle() if s.cast=="gnaw" else s.aim
	z.rotation.y=lerp_angle(z.rotation.y,PI*.5-face,1.-exp(-dt*12.))
	var before=1.-s.time/s.duration
	s.time=maxf(0.,s.time-dt)
	var t=1.-s.time/s.duration
	if s.cast in LANES and t>=.62:
		var last=smoothstep(.62,1.,before)
		var ratio=smoothstep(.62,1.,t)
		var span=s.from.distance_to(s.to)
		z.position=g.surface(g.resolve(s.from.lerp(s.to,ratio),.42))
		if not g.reduced and s.cast!="swoop" and int(t*24.)!=int(before*24.):g.pyro.emit(g.Pyro.DUST,z.position+Vector3(0,.15,0),Vector3(0,.5,0),.8,.45,.04,.4)
		if not s.struck and g.dash_time<=0. and Mark.in_strip(s.from,s.to,target,span*(last-1.),span*(ratio-1.)):
			s.struck=true
			wound(g,z,s,p,target)
			if s.cast in ["charge","gore","gallop"]:g.op.threat.Breeds.shove(g,p,1.5)
	elif s.cast=="pounce" and t>=.62:
		z.position=g.surface(g.resolve(s.from.lerp(s.to,smoothstep(.62,.98,t)),.4))
	elif s.cast=="gulp":inhale(g,z,s,p,target,t,dt)
	if s.time<=0.:land(g,z,s,target)

# The mouth draws in air. The player can walk against it, a dash breaks it.
static func inhale(g,z,s,p,target,t,dt):
	if t<.25:return
	var way=Vector2.from_angle(s.aim)
	var gap=p.distance_to(target)
	if g.dash_time<=0. and gap<6.4 and gap>.9 and p.direction_to(target).dot(way)>.55 and g.shot_limit(p,p.direction_to(target),gap)>=gap-.2:
		g.player.position=g.surface(g.resolve(target.move_toward(s.to,dt*PULL*smoothstep(.25,.5,t)),.34))
	s.puff=s.get("puff",0.)-dt
	if s.puff<=0.:
		s.puff=.09 if g.reduced else .045
		var at=s.to+way.rotated(randf_range(-.55,.55))*randf_range(3.,5.6)
		g.particle(g.surface(at,randf_range(.2,1.5)),g.world(at.direction_to(p)*7.,.5),randf_range(.03,.07),"cdb99a",.5,false)

static func wound(g,z,s,from,target):
	var health=g.player.health
	var row=kit(z,s)
	g.injure(row[5]+g.room,"INFECTED",from,g.attack_id(z),"grip" if s.cast=="web" else row[0])
	if health<=g.player.health:return
	frenzy(g,target)
	if s.cast in ["pounce","gnaw","charge","maul"]:g.sound.warning("hound_bite",g.flat(z)-g.flat(g.player))
	match s.cast:
		"web":g.op.s.slow=maxf(g.op.s.slow,1.9)
		"snap":g.op.s.slow=maxf(g.op.s.slow,.8)

static func land(g,z,s,target):
	var move=s.cast
	var row=kit(z,s)
	var p=s.to
	var Breeds=g.op.threat.Breeds
	var hit=false
	if move in LANES:hit=false
	elif move=="gnaw":hit=g.flat(z).distance_to(target)<row[4]
	elif ARCS.has(move):hit=Mark.inside(p,Mark.sector(g,p,row[4],s.aim,ARCS[move]),target)
	else:hit=Mark.inside(p,Mark.outline(p,row[4],LOOKS.get(move,[RED,0])[1]),target)
	if hit and g.dash_time<=0.:wound(g,z,s,p,target)
	Breeds.stop(z,s,.45 if move in ["pounce","gnaw","web","snap"] else .9)
	z.swipe=.35
	match move:
		"charge":
			s.rest=1.9
			if s.get("wall",false):crash(g,z,s,p,70.)
		"gore":
			if s.get("wall",false):
				crash(g,z,s,p,150.)
				s.rest=2.7
		"maul":
			s.rest=1.5
			g.arena.wreckage.pressure(g,p+Vector2.from_angle(s.aim)*1.5,1.7,95.)
			g.arena.terrain.impact(p+Vector2.from_angle(s.aim)*1.6,.25)
			g.burst(p+Vector2.from_angle(s.aim)*1.6,.45)
			g.sound.play("crush")
		"web":
			s.spun=true
			s.wait=.4
			for i in (6 if g.reduced else 14):g.particle(g.surface(p,.3),g.world(Vector2.from_angle(i*2.4)*(1.+.4*(i%3)),1.6),.05+.02*(i%3),"eee8d6",.6,true)
		"pounce":
			s.spun=false
			g.pyro.emit(g.Pyro.DUST,g.surface(p,.1),Vector3(0,.4,0),.9,.5,.04,.5)
		"gulp":
			s.rest=1.3
			g.sound.play("crush")
		"gallop":
			# It wheels round and runs once more.
			if not s.get("again",false):
				s.again=true
				s.rest=0.
				var at=g.flat(z)
				var dir=at.direction_to(target)
				if at.distance_to(target)>1.6 and g.shot_limit(at,dir,at.distance_to(target))>=at.distance_to(target)-.1:
					lane(g,z,s,at,dir,at.distance_to(target)+4.)
					begin(g,z,s,row,at-target)
			else:
				s.again=false
				s.rest=1.6
		"swoop":s.rest=1.3

static func crash(g,z,s,p,force):
	g.arena.wreckage.pressure(g,p+Vector2.from_angle(s.aim)*.6,1.5,force)
	g.burst(p,.4)
	g.sound.play("crush")
	g.op.s.breaks+=1
	g.add_float(g.flat(z),"BREAK","ffbe69",21)

static func absorb(g,z,s,amount,dir,critical,heavy):
	var front=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	var ahead=not dir.is_zero_approx() and dir.dot(front)<-.35
	match z.breed-10:
		RATS:amount*=1.6 if heavy else .8
		TUSKER:if ahead and s.rest<=0.:amount*=.45
		BEAR:if s.rest>.5:amount*=1.35
		MAW:if s.cast=="gulp" and ahead and s.time<.75*s.duration:amount*=1.6
		BAT:if s.rest>0.:amount*=1.4
		CENTIPEDE:
			var left=clampi(ceili(7.*float(z.health-amount)/maxf(1.,z.vitality)),1,7)
			if left<s.get("rings",7):
				s.rings=left
				g.arena.wreckage.scatter(g,z.position+Vector3.UP*.4,dir,"flesh","96695f",2)
				g.sound.warning("squish" if g.sound.samples.has("squish") else "scrape",g.flat(z)-g.flat(g.player),-12.,.8)
	return maxi(1,roundi(amount))

static func fallen(g,z,s):
	if z.breed==10+MAW and g.op.threat.pending.size()<6:g.op.threat.add_alert(g,g.flat(z),"acid",1.9,1.1,9,g.attack_id(z))
