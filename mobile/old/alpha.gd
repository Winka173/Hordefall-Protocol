extends RefCounted
const Rig=preload("res://old/alpha_rig.gd")
const Points=preload("res://old/alpha_points.gd")
const Mark=preload("res://old/telegraph.gd")
const Moves=preload("res://old/alpha_moves.gd")
const Titan=preload("res://old/titan_moves.gd")
const Breeds=preload("res://old/breeds.gd")
# A rotation per species. A new phase enables the last entry and shortens recovery.
const DECK=[
	["charge","slam","breach"],["bash","guard","charge"],["sweep","charge","bleed"],["slam","wave","crush"],
	["shell","slam","charge"],["siege","crush","breach"],["charge","wave","rush"],["execute","rush","crush"],
	["fuel","ignite","inferno"],["bolt","shock","emp"],["acid","spore","plague"],["frost","hail","freeze"],
	["corrode","acid","corrode"],["inferno","ignite","fuel"],["shock","wave","emp"],["chain","crush","chain"],
	["nest","acid","brood"],["parasite","leap","nest"],["feed","sweep","charge"],["wall","brood","nest"],
	["bleed","drain","sweep"],["spore","plague","acid"],["link","drain","shell"],["brood","rally","parasite"],
	["leap","sweep","rush"],["burrow","breach","ambush"],["rush","bleed","leap"],["cloak","ambush","sweep"],
	["blink","shock","ambush"],["charge","rush","leap"],["call","rally","surge"],["reinforce","link","rally"],
	["wave","crush","chain"],["siege","reinforce","breach"],["guard","link","shell"],["jam","silence","bolt"],
	["charge","acid","blink"],["charge","wave","parasite"],["link","nest","drain"],["crush","bolt","leap"]]
const FINAL=[
	[["sweep","leap"],["acid","spore","nest"],["beam","blink","grab","bleed","rush"]],
	[["charge","wave"],["parasite","acid","brood"],["hurl","rush","parasite","fan","wave"]],
	[["link","nest"],["drain","brood","wall"],["spikes","reinforce","regrow","link","spore"]],
	[["charge","crush"],["bolt","leap","wave"],["beam","emp","hurl","breach","volley","parasite"]]]
const MOVE=["charge","rush","leap","ambush","blink","burrow","bash","trail","skyfall"]
const AURA=["shell","guard","rally","call","surge","link","feed","reinforce","brood","parasite","cloak","regrow","silence"]
const LOCAL=["slam","wave","sweep","execute","drain","bleed","emp","freeze","jam"]
const SUMMON=["call","surge","reinforce","brood","parasite","nest","wall"]
const RUN=["charge","bash","rush","trail","quake","grab"]
const COLD=["frost","hail","freeze"]
const ENERGY=["emp","bolt","shock","jam"]
const FIRE=["chain","fuel","ignite","inferno","drum"]
const BIO=["acid","corrode","spore","plague","nest","wall"]
const RANGE={"slam":3.2,"wave":4.2,"sweep":2.7,"execute":2.3,"drain":3.4,"bleed":2.7,"emp":4.6,"freeze":3.3,"jam":5.,"crush":2.45,"charge":1.44,"rush":1.28,"bash":1.58,"blink":1.42,"burrow":2.1,"spore":2.7,"plague":2.4,"nest":.9,"wall":1.2,"quake":1.7,"grab":1.15,"trail":1.35,"hurl":2.1,"drum":2.1,"rain":1.55,"spikes":1.5,"anchor":1.35,"tide":6.2,"maw":4.3,"geyser":1.9,"flak":7.2,"barrage":1.7,"pylon":1.1,"skyfall":2.6,"triple":4.4,"heave":5.2,"bodies":1.8}
const DAMAGE={"execute":32,"crush":25,"charge":22,"bash":18,"wave":21,"leap":20,"jam":8,"emp":13,"blink":12,"bleed":12,"quake":18,"grab":8,"trail":18,"hurl":24,"drum":20,"rain":13,"spikes":16,"anchor":18,"tide":17,"maw":22,"geyser":15,"flak":17,"barrage":17,"pylon":14,"skyfall":23,"triple":19,"heave":18,"bodies":16}
# Two follow-ups open beside, along or beyond the line of the attack.
enum { BESIDE, ALONG, BEYOND }
const SPREAD={"hail":ALONG,"freeze":BEYOND,"chain":ALONG,"inferno":BEYOND}
const WALK=5.1
const REACT=.35
const HOWL=.95       # the pause of a new phase
var shared=0.
var moves=Moves.new()

func bind(z):
	var hp=roundi(z.vitality*.125)
	if not z.has_meta("alpha_state"):
		z.set_meta("alpha_state",{"phase":0,"cycle":0,"cast":"","time":0.,"duration":0.,"rest":0.,"from":Vector2.ZERO,"to":Vector2.ZERO,"organs":[hp,hp],"cloak":0.,"yaw":z.rotation.y,"meals":2})
	var s=z.get_meta("alpha_state")
	z.rotation.y=s.yaw
	Points.show(z,0.,0.,s.organs.map(func(hp):return hp>0))
	if z.guard:z.guard.visible=z.shield>0
	# Acid is restored before its owner. Give it back the second Alpha's edge.
	if s.get("slot",0) and z.get_parent():
		for n in z.get_parent().get_children():
			if n is Mark and n.source is Array and n.source.size()==6 and n.source[5]=="boss."+str(z.get_meta("boss")):n.put("owner",1)

func cleanup(z):
	if is_instance_valid(z.marker):z.marker.queue_free()
	z.marker=null
	Moves.drop_props(z)
	moves.signs.wipe(z)
	z.pivot.position.y=0.
	z.pivot.scale=Vector3.ONE

func resist(g,z,damage,dir,crit,heavy):
	var a=z.get_meta("alpha_state")
	var id=z.get_meta("boss")
	var front=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	var flank=dir.dot(front)>-.46
	if id==1 and z.shield>0 and not flank and not crit:
		z.shield=maxf(0.,z.shield-damage*(2. if heavy or z.poison>0 else 1.))
		g.sound.play("metal")
		if z.shield<=0:
			z.guard.visible=false
			g.op.s.breaks+=1
			z.stride*=1.31
			g.add_float(g.flat(z),"BREAK","ffb73a",26)
			g.arena.wreckage.scatter(g,z.guard.global_position,dir,"drum","677068",6)
		return maxi(1,roundi(damage*(.6 if heavy else .19)))
	if id==6 and heavy:damage*=.74
	if a.rest>0:damage*=1.25
	if id==1 and flank:damage*=1.3
	if id==34:damage*=moves.signs.shelter(g,z)
	if not dir.is_zero_approx() and (crit or heavy or flank or a.rest>0):
		var i=int(dir.cross(front)>0.)
		if crit and a.organs[i]<=0:i=1-i
		if a.organs[i]>0:
			a.organs[i]=maxf(0.,a.organs[i]-damage)
			if a.organs[i]<=0:
				g.op.s.breaks+=1
				var part=z.sockets[i]
				part.visible=false
				Points.burst(g,z,i)
				g.arena.wreckage.scatter(g,part.global_position,dir,"drum",Rig.PAINT[id],4)
				g.add_float(g.flat(z),"BREAK","ffb73a",26)
				damage+=z.vitality*.048
				if (a.cast in AURA and a.cast!="silence") or a.cast in ["nest","wall"] or Moves.breaks(a):
					cleanup(z)
					moves.finish(z,a)
					a.cast=""
					a.rest=1.36
				if id==8:g.fx_field.fire(g,g.flat(z),3.4,g.attack_id(z))
	if moves.interrupt(g,z,a,damage):
		cleanup(z)
		moves.finish(z,a)
		a.cast=""
		a.rest=2.
	return maxi(1,roundi(damage))

func speed(z):
	var id=z.get_meta("boss")
	var a=z.get_meta("alpha_state")
	if a.has("sig"):return moves.signs.speed(z,a)
	if a.cast or a.rest>0:return 0.
	if id==1 and z.shield>0:return .72
	if id>=40:return Titan.PACE[id-40]+.09*a.phase
	return (1.48 if id in range(24,30) else 1.)+.09*a.phase

func pose(z):
	var a=z.get_meta("alpha_state")
	Points.idle(z)
	a.yaw=z.rotation.y
	# Every loss bends it further down.
	z.torso.rotation.x+=.07*a.phase
	if a.has("sig"):
		moves.signs.pose(z,a)
		return
	if a.get("howl",0.)>0.:
		var up=sin(PI*clampf(a.howl/HOWL,0.,1.))
		z.torso.rotation.x-=.5*up
		z.head.rotation.x-=.4*up
		z.arms[0].rotation.z-=.8*up
		z.arms[1].rotation.z+=.8*up
		return
	if z.get_meta("boss")>=40:
		var own=a.cast in Titan.KINDS
		Titan.Rig.pose(z,clampf(1.-a.time/a.duration,0.,1.) if own else 0.,a.cast if own else "")
		if own:return
	if a.cast:
		var t=clampf(1.-a.time/a.duration,0.,1.)
		z.torso.rotation.x-=.44*sin(PI*t)
		for arm in z.arms:arm.rotation.x-=.92*sin(PI*t)
		if a.cast in MOVE:
			var progress=clampf((t-.65)/.35,0.,1.)
			if a.cast in ["leap","ambush"]:z.pivot.position.y=sin(PI*progress)*2.34
			elif a.cast=="burrow":z.pivot.scale.y=1.-.95*sin(PI*t)
			else:z.torso.rotation.x+=progress*.46
		if a.cast in Moves.KINDS:moves.pose(z,a,t)
	elif a.rest>0:z.torso.rotation.x+=minf(.64,a.rest*1.9)

func rivals(g):
	return g.enemies.filter(func(foe):return foe.health>0 and foe.has_meta("alpha_state"))

# 0 draws a single edge, 1 a double edge. It stays with the Alpha in a save.
func slot(g,z,a):
	if not a.has("slot"):a.slot=int(rivals(g).any(func(foe):return foe!=z and foe.get_meta("alpha_state").get("slot",-1)==0))
	return a.slot

func owner(g,attacker):
	if attacker.begins_with("boss."):
		for z in rivals(g):
			if g.attack_id(z)==attacker:return z
	return null

func element(move):
	if move in COLD:return ["bfe6ff",1]
	if move in ENERGY:return ["74dbff",2]
	if move in BIO:return ["c2e954",3]
	if move in FIRE:return ["ff9b34",4]
	return ["ff4e2b",0]

func dye(z,move):
	if move in Titan.KINDS:return Titan.look(move)
	return Moves.look(z.get_meta("boss")) if move in Moves.KINDS else element(move)

func trace(g,node,from,to,gap,a,sign,who,tint):
	var span=from.distance_to(to)-gap
	if span<.8:return
	Mark.lay(g,node,Mark.TRACE,from+from.direction_to(to)*span,1.,tint,a,sign,who,from)

func marker(g,z,a):
	var move=a.cast
	var who=slot(g,z,a)
	if move in Moves.OWN:
		z.marker=moves.marker(g,z,a,who)
		return
	var r=RANGE.get(move,1.94)
	var look=dye(z,move)
	var kind=Mark.LANE if move in RUN or move in Titan.LASH else (Mark.STAY if move in FIRE or move in BIO else Mark.LEAVE)
	if move in SUMMON:
		kind=Mark.SPAWN
		if move in AURA:r=1.15
	elif move in AURA:
		kind=Mark.BOOST
		r=1.45
	if kind>=Mark.BOOST:look=[Mark.QUIET,0]
	z.marker=Mark.lay(g,g.level,kind,a.to,r,look[0],a,look[1],who,a.from if kind==Mark.LANE else null)
	if move in LOCAL:z.marker.shade(Mark.cover(g,a.to,r))
	if move in Titan.KINDS:Titan.dress(g,a,r,z.marker)
	if kind!=Mark.LANE and (move in MOVE or rivals(g).size()>1):trace(g,z.marker,a.from,a.to,r*.8,a,9 if move in MOVE else 0,who,look[0])

# Where the blow leads next. Only the landing point and the build of the Alpha
# decide it, so the way out can be checked before the warning appears.
func echoes(g,z,a):
	var move=a.cast
	var p=a.to
	var r=RANGE.get(move,1.94)
	var intact=int(a.organs[0]>0)+int(a.organs[1]>0)
	var way=a.from.direction_to(p) if a.from.distance_to(p)>.2 else Vector2(sin(a.yaw),cos(a.yaw))
	var pair=[]
	for j in 2:
		var side=1. if j else -1.
		match SPREAD.get(move,BESIDE):
			ALONG:pair.append(way*side)
			BEYOND:pair.append(way.rotated(.62*side))
			_:pair.append(way.orthogonal()*side)
	var list=[]
	if move in Moves.KINDS and move!="drum":return moves.echoes(z,a,way,pair)
	if move in Titan.KINDS:return Titan.echoes(g,a,way,pair,intact)
	if move in ENERGY:
		if a.phase and intact:
			for wet in g.fx_field.wet:
				if wet.distance_to(p)<3.4:
					list.append([wet,"shock",1.7,1.36,10])
					break
	elif move in FIRE:
		for j in intact:list.append([p+pair[j]*3.13,"breach" if move=="chain" else "fire",1.46,1.47+j*.41,11])
	elif move in ["spore","plague"]:list.append([p,"acid",r+.94,2.,10])
	elif move in COLD:
		for j in 2:list.append([p+pair[j]*2.95,"frost",1.48,1.45,9])
	elif move in ["sweep","bleed","rush"]:
		# The hunters skid on past the end of a rush. The others strike the same spot twice.
		var skid=1.5 if move=="rush" and z.get_meta("boss") in range(24,30) else 0.
		list.append([p+way*skid,"impact",r*.88,.99,10])
	return list

# A hazard is [first moment, last moment, centre, radius, lane start or null].
static func alert_zone(t,p,effect,r):
	var list=[[t,t+.06,p,r,null]]
	if effect=="fire":list.append([t,t+4.1,p,Mark.FIRE,null])
	if effect=="acid":list.append([t+.08,t+1.37,p,Mark.ACID,null])
	return list

func cast_zone(g,z,a):
	var move=a.cast
	if a.has("sig"):return moves.signs.zones(g,a)
	if move in AURA or move in SUMMON:return []
	if move in Moves.OWN:return moves.zones(a,a.time-a.get("ran",0.)*float(a.get("act",0.)>0.))
	var list=[[a.time,a.time+.06,a.to,RANGE.get(move,1.94),null]] if not Titan.ARC.has(move) else Titan.rows(a,RANGE[move])
	if move in RUN or move in Titan.LASH:list.append([maxf(0.,a.time-.35*a.duration),a.time,a.to,Mark.BODY,a.from])
	if move in FIRE:list.append([a.time,a.time+(7. if move=="inferno" else 4.),a.to,Mark.FIRE,null])
	if move in BIO:list.append([a.time+.53,a.time+1.82,a.to,Mark.ACID,null])
	for e in echoes(g,z,a):list.append_array(alert_zone(a.time+e[3],e[0],e[1],e[2]))
	return list

func zones(g):
	var list=moves.flying_zones()+moves.signs.rows(g)
	for row in g.op.threat.pending:
		if row[2]!="phase":list.append_array(alert_zone(row[0],row[1],row[2],row[3]))
	list.append_array(g.op.threat.barrage.zones())
	for pool in g.pools:list.append([maxf(0.,pool[4]),pool[4]+1.29,pool[1],Mark.ACID,null])
	for f in g.fx_field.fires:list.append([0.,f[1],f[0],Mark.FIRE,null])
	for z in rivals(g):
		var a=z.get_meta("alpha_state")
		if a.cast:list.append_array(cast_zone(g,z,a))
	return list+Breeds.zones(g)

static func struck(h,p):
	if h.size()>5:
		# A wedge or all but a wedge: its outline, with a little to spare on both sides.
		if p.distance_to(h[2])>h[3]+.1:return false
		var side=h[2].direction_to(p).orthogonal()*.14
		return Mark.inside(h[2],h[5],p+side) or Mark.inside(h[2],h[5],p-side)
	var q=h[2] if h[4]==null else Geometry2D.get_closest_point_to_segment(p,h[4],h[2])
	return p.distance_to(q)<h[3]+.1

static func safe(list,p,dir,d,speed):
	var stop=REACT+d/speed
	for h in list:
		if h[1]>stop and struck(h,p+dir*d):return false
		var t=h[0]
		while t<minf(h[1],stop):
			if struck(h,p+dir*clampf((t-REACT)*speed,0.,d)):return false
			t+=.08
	return true

# Can a player who reacts late and only walks still get out? Three separate
# headings must work, unless the ground under the player is already clear.
func escape(g,list):
	var p=g.flat(g.player)
	if safe(list,p,Vector2.ZERO,0.,WALK):return true
	var speed=WALK*minf(1.,g.op.build.movement())*(.62 if g.op.s.slow>0 else 1.)
	var ways=0
	for i in 24:
		var dir=Vector2.from_angle(TAU*i/24.)
		var free=g.shot_limit(p,dir,6.)-.36
		for d in [1.1,1.9,2.7,3.5,4.4,5.4]:
			if d>free or g.within_map(p+dir*d)!=p+dir*d:break
			if safe(list,p,dir,d,speed):
				ways+=1
				break
		if ways>2:return true
	return false

func siege_target(g,p,goal):
	var result=goal
	var best=9.
	for t in g.arena.wreckage.targets:
		if not t.intact or t.pos.distance_to(p)>14.:continue
		for wall in t.bounds:
			if t.hp[wall[4]]<=0:continue
			var d=wall[0].distance_to(p)+wall[0].distance_to(goal)*.33
			if d<best:
				best=d
				result=wall[0]
	return result

func start(g,z,a,p,target):
	var id=z.get_meta("boss")
	var deck=Titan.deck(id,a.phase) if id>=40 else (FINAL[id-36][a.phase] if id>=36 else DECK[id].slice(0,2+mini(1,a.phase)))
	if a.phase>1 and id<36:deck=Moves.rage(id,deck)
	deck=moves.signs.deck(id,a.phase,deck)
	var next=not a.get("queue",[]).is_empty()
	var move=a.queue.pop_front() if next else deck[a.cycle%deck.size()]
	a.cycle+=int(not next)
	if moves.signs.own(move):
		if moves.signs.fits(g,z,a,move,p,target):
			signature(g,z,a,move,p,target)
			return
		move=deck[a.cycle%deck.size()]
		a.cycle+=1
	if Moves.CHAINS.has(move):
		a.queue=Moves.CHAINS[move].duplicate()
		a.chained=true
		next=true
		move=a.queue.pop_front()
	var wanted=move
	if move in Moves.KINDS:move=moves.swap(g,z,a,move,p,target)
	if move in Titan.KINDS:move=Titan.swap(g,move,p,target)
	if move in LOCAL and p.distance_to(target)>RANGE[move]+.88:move="charge" if id<8 or id>=24 else "crush"
	if move=="feed" and (a.meals<=0 or not g.enemies.any(func(foe):return foe.kind!=7 and not foe.has_meta("assault") and not foe.has_meta("carry") and g.flat(foe).distance_to(p)<=6.)):move="sweep" if p.distance_to(target)<2.7 else "charge"
	if move in AURA and a.organs.max()<=0 and move not in Moves.CHANNEL:move="slam" if p.distance_to(target)<3. else "charge"
	if move in ["nest","wall","call","reinforce","brood","parasite"] and g.op.s.boss_adds<=0:move="acid" if id<24 else "crush"
	var dir=p.direction_to(target)
	var dest=target
	if move in Moves.KINDS and move!="trail":dest=moves.aim(g,z,a,move,p,target)
	elif move in Titan.KINDS and move!="skyfall":dest=Titan.aim(g,z,a,move,p,target)
	elif move in LOCAL or move in AURA:dest=p
	elif move in ["siege","breach"]:dest=siege_target(g,p,target)
	elif move in ["nest","wall"]:dest=g.resolve(p-dir*1.7,.64)
	elif move in MOVE:
		dest=g.resolve(p.move_toward(target+dir*.54,8.7),.62)
		if move not in ["burrow","blink","skyfall"]:
			var length=p.distance_to(dest)
			var travel=p.direction_to(dest)
			var reach=g.shot_limit(p,travel,length)
			if reach<length:dest=p+travel*maxf(0.,reach-.62)
	elif g.shot_limit(p,dir,p.distance_to(target))<p.distance_to(target)-.15:
		move="breach"
		dest=p+dir*g.shot_limit(p,dir,p.distance_to(target))
	a.cast=move
	a.from=a.base if move=="pylon" else p
	a.to=dest
	# Wide blows need the time to walk out from the middle.
	a.duration=maxf(1.54 if move in MOVE else (1.06 if move in ["sweep","bleed","bolt"] else 1.35),REACT+.16+RANGE.get(move,1.94)/WALK) if not Moves.TIME.has(move) else Moves.TIME[move]
	if Titan.TIME.has(move):a.duration=Titan.TIME[move]
	# Overlapping marks land on separate beats.
	for row in g.op.threat.pending:
		if absf(row[0]-a.duration)<.2 and row[1].distance_to(dest)<row[3]+RANGE.get(move,1.94):a.duration=row[0]+.24
	a.time=a.duration
	a.ran_down=false
	if move not in AURA and not escape(g,zones(g)):
		# Hold the blow until there is a way out. In a closed corner give more time instead.
		a.held=a.get("held",0)+1
		if a.held<5:
			a.cast=""
			if next:a.queue.push_front(wanted)
			else:a.cycle-=1
			z.set_meta("ability",.26)
			return
		a.duration*=1.35
		a.time=a.duration
	a.held=0
	shared=a.duration+.38+(Moves.ARC/Moves.TURN if move=="beam" else 0.)
	marker(g,z,a)
	g.sound.warning("howl" if move in AURA else "alarm",p-target,-12.)

# The attack only this Alpha has. Without a way out it waits, then does without.
func signature(g,z,a,move,p,target):
	moves.signs.start(g,z,a,move,p,target)
	if not escape(g,zones(g)):
		a.held=a.get("held",0)+1
		cleanup(z)
		moves.finish(z,a)
		a.cast=""
		z.set_meta("ability",.26)
		if a.held<5:a.cycle-=1
		else:a.held=0
		return
	a.held=0
	shared=a.duration+.38
	var row=moves.signs.Acts.ROW[move]
	g.sound.warning(row[1],p-target,-7.,row[2])

func close(z,a):
	var rest=maxf(a.rest,moves.signs.rest(a))
	cleanup(z)
	moves.finish(z,a)
	a.cast=""
	a.rest=rest
	z.set_meta("ability",1.84-.34*a.phase)

# A new phase is seen on the body: pieces come off, it rears up, the dust flies.
func worsen(g,z,a):
	var p=g.flat(z)
	a.howl=HOWL
	if a.cast=="":a.rest=maxf(a.rest,HOWL)
	g.feel.sever.plates(g,z,Vector2.ZERO,3+2*a.phase)
	for j in (6 if g.reduced else 12):
		var way=Vector2.from_angle(j*TAU/(6. if g.reduced else 12.))
		g.pyro.emit(g.Pyro.DUST,g.surface(p+way*.5,.2),g.world(way*3.4,.6),1.4,.9,.04,.7)
		g.particle(z.position+Vector3(0,1.4,0),g.world(way*2.6,2.4),.12,"6b1813" if g.blood else "8d7a62",.8,true)
	g.arena.terrain.impact(p,.45)
	g.shake=maxf(g.shake,.26)
	g.sound.warning("bear_roar",p-g.flat(g.player),-6.,.62+.08*a.phase)

func summon(g,id):
	if g.op.s.boss_adds>0 and g.op.threat.send(g,1,id,"boss"):
		g.op.s.boss_adds-=1
		return true
	return false

func nest(g,p,wall):
	if g.op.s.boss_adds<=0 or p.distance_to(g.flat(g.player))<1.65:return
	if not g.op.threat.spawn(g,p,0,false,0,-1,"nest"):return
	g.op.s.boss_adds-=1
	var n=g.enemies.back()
	n.health=132 if wall else 81
	n.vitality=n.health
	n.set_meta("nest",[-1. if wall else 3.4,2])
	nest_mesh(n)

func nest_mesh(n):
	n.pivot.visible=false
	n.piece(n,"nest",func(mesh):
		for i in 9:
			var angle=i*TAU/9.
			var base=Vector3(cos(angle),0,sin(angle))*.59
			var end=base*.64+Vector3.UP*(.67+.33*sin(5.*angle))
			mesh.rod(base,end,.24,"744036",.72)
			mesh.rod(end,end+Vector3.UP*.22,.161,"b8ce5a",.23)
		mesh.solid(Vector3.UP*.59,Vector3(.84,1.16,.84),"be6145",.62))

func tick_nest(g,z,dt):
	var n=z.get_meta("nest")
	if n[0]<0 or n[1]<=0:return
	n[0]-=dt
	if n[0]<=0:
		if z.has_meta("objective"):
			if g.op.threat.send(g,0,48,"nest"):n[1]-=1
		elif summon(g,48):n[1]-=1
		n[0]=4.8

func aura(g,z,a):
	var p=g.flat(z)
	var move=a.cast
	if move in Moves.CHANNEL:
		moves.aura(g,z,a)
		return
	if move=="cloak":
		a.cloak=2.
		g.dark_time=maxf(g.dark_time,2.)
	if move=="shell":z.shield=minf(170.,z.shield+88.)
	if move in ["call","surge","reinforce","brood","parasite"]:
		var type={"call":10,"surge":19,"reinforce":52,"brood":9,"parasite":48}[move]
		if z.get_meta("boss")>=40:type=Titan.KIN[z.get_meta("boss")-40]
		for j in (2 if a.phase else 1):summon(g,type)
	for ally in g.enemies.duplicate():
		if ally.kind==7 or ally.health<=0 or g.flat(ally).distance_to(p)>6.:continue
		if move=="feed" and a.meals>0 and not ally.has_meta("assault") and not ally.has_meta("carry"):
			a.meals-=1
			z.health=minf(z.vitality,z.health+z.vitality*.056)
			g.beam(z.position+Vector3.UP*2,ally.position+Vector3.UP,.089,"bd4131",.33)
			g.enemies.erase(ally)
			# Its warning and its mines go with it.
			Breeds.drop(ally)
			for n in ally.get_meta("mine_nodes",[]):
				if is_instance_valid(n):n.queue_free()
			ally.health=0
			ally.queue_free()
			break
		if move in ["guard","link"]:ally.shield=maxf(ally.shield,36.)
		if move in ["rally","surge","brood","call"]:
			ally.cooldown=0.
			ally.set_meta("haste",4.)
		g.beam(z.position+Vector3.UP*2,ally.position+Vector3.UP,.041,"d7d064",.36)
	g.sound.play("howl")

func spill(g,from,p,delay,attacker,who):
	if g.pools.size()>=5:return
	var row=[from,p,null,g.object("abef38"),delay,attacker]
	row[2]=Mark.pool(g,row,who)
	g.pools.append(row)

func strike(g,z,a):
	var move=a.cast
	var p=a.to
	var t=g.flat(g.player)
	var th=g.op.threat
	var attacker=g.attack_id(z)
	if move in AURA:
		aura(g,z,a)
		return
	if move in ["nest","wall"]:
		nest(g,p,move=="wall")
		return
	if move=="beam":return
	if move in Moves.OWN:
		moves.launch(g,z,a)
		return
	var r=RANGE.get(move,1.94)
	var hit=g.dash_time<=0 and Mark.inside(p,Titan.shape(g,a,r) if Titan.ARC.has(move) else Mark.cover(g,p,r) if move in LOCAL else Mark.outline(p,r,dye(z,move)[1],move in BIO),t)
	var intact=int(a.organs[0]>0)+int(a.organs[1]>0)
	var power=roundi(DAMAGE.get(move,16)*(.72+.14*intact))
	z.swipe=.35
	g.op.team.strike(g,p,r,power,move,attacker,Titan.shape(g,a,r) if Titan.ARC.has(move) else Mark.cover(g,p,r) if move in LOCAL else Mark.outline(p,r,dye(z,move)[1],move in BIO))
	if move in Titan.KINDS:Titan.land(g,z,a,hit,intact)
	elif move in ["siege","breach","crush","burrow"] or (move=="charge" and z.get_meta("boss")==0):
		g.arena.wreckage.pressure(g,p,2.73,176.+a.phase*78.)
		g.burst(p,.68)
		g.sound.play("boom")
		moves.breach(g,z,a)
	elif move in ENERGY:
		for j in 5:
			var end=g.surface(p+Vector2.from_angle(TAU*j/5.)*r,.13)
			g.beam(z.position+Vector3.UP*2,end,.053,"96faff",.23)
		if hit:g.op.build.s.cool+=.7*intact
		for u in g.op.team.units:
			if u.family<2 and g.flat(u.node).distance_to(p)<r+1.:u.wait=maxf(u.wait,.76*intact)
		if move=="jam" and hit:g.op.s.cool=maxf(g.op.s.cool,4.)
	elif move in FIRE:
		g.fx_field.ignite(g,p,r,attacker)
		g.fx_field.fire(g,p,7. if move=="inferno" else 4.,attacker)
		if move=="chain":g.detonate(p,2.4,57,true,"BLAST",attacker)
	elif move in BIO:
		if hit and move=="corrode":g.armor=maxi(0,g.armor-1)
		spill(g,a.from,p,.53,attacker,slot(g,z,a))
	elif move in COLD:
		if hit:g.op.s.slow=1.72
	else:
		g.burst(p,.47,move=="spikes")
		if move=="drain" and hit:z.health=minf(z.vitality,z.health+34.)
	for e in echoes(g,z,a):th.add_alert(g,e[0],e[1],e[2],e[3],e[4],attacker)
	if move in Moves.KINDS:moves.land(g,z,a)
	if hit and not a.get("ran_down",false):
		var before=g.player.health
		g.injure(power,"ALPHA",p,attacker,move)
		if before>g.player.health and move in ["bleed","sweep"]:
			g.op.s.wound=2.9
			g.op.s.wound_owner=attacker

func rested(z,a):
	cleanup(z)
	a.ran_down=false
	a.rest=1.08-.16*a.phase
	z.set_meta("ability",1.84-.34*a.phase)
	moves.finish(z,a)
	a.cast=""

func tick(g,z,dt):
	var a=z.get_meta("alpha_state")
	var phase=moves.phase(z,a,2 if z.health<=z.vitality*.33 else int(z.health<=z.vitality*.67),dt)
	if phase>a.phase:
		a.phase=phase
		a.cycle=0
		g.add_float(g.flat(z),"PHASE "+str(phase+1),"ffc757",28)
		if a.why:g.add_float(g.flat(z)+Vector2(0,-.7),a.why,"ff8a5c",24)
		worsen(g,z,a)
	a.howl=maxf(0.,a.get("howl",0.)-dt)
	a.numb=maxf(0.,a.get("numb",0.)-dt)
	a.cloak=maxf(0.,a.cloak-dt)
	Points.tick(g,z,a,dt)
	if z.get_meta("boss")==27:
		for part in [z.torso,z.head]+z.arms+z.thighs+z.calves+z.sockets:
			part.transparency=.76 if a.cloak>0 else 0.
	if a.has("sig"):
		if moves.signs.tick(g,z,a,dt):shared=maxf(shared,a.time+.3)
		elif a.has("sig"):close(z,a)
		return
	if a.cast:
		var held=a.get("act",0.)>0.
		if not is_instance_valid(z.marker) and not (held and a.cast=="grab"):marker(g,z,a)
		if held:
			moves.act(g,z,a,dt)
			if a.act<=0.:rested(z,a)
			return
		var last=smoothstep(.65,1.,1.-a.time/a.duration)
		var beat=int(a.time*8.)
		a.time=maxf(0.,a.time-dt)
		var t=1.-a.time/a.duration
		# A wall that falls during the windup no longer throws a safe shadow.
		if a.cast in LOCAL and beat!=int(a.time*8.):z.marker.shade(Mark.cover(g,a.to,RANGE[a.cast]))
		if Titan.ARC.has(a.cast) and beat!=int(a.time*8.):z.marker.shade(Titan.shape(g,a,RANGE[a.cast]))
		if a.cast in MOVE and t>=.65:
			var ratio=smoothstep(.65,1.,t)
			if a.cast in ["blink","burrow"]:ratio=float(t>=.99)
			if a.cast=="skyfall":ratio=1.
			z.position=g.surface(g.resolve(a.from.lerp(a.to,ratio),.58))
			if a.cast in RUN:
				# Test the marked strip, not the nudge a wall gives the body.
				var run=a.from.distance_to(a.to)
				if not a.get("ran_down",false) and Mark.in_strip(a.from,a.to,g.flat(g.player),run*(last-1.),run*(ratio-1.)):
					# One charge hits once, also when the warning was a long one.
					a.ran_down=g.hurt<=0 and g.dash_time<=0
					g.injure(DAMAGE.get(a.cast,16),"ALPHA",a.from.lerp(a.to,last),g.attack_id(z),a.cast)
				g.op.team.lane(g,a.from,a.to,run*(last-1.),run*(ratio-1.),DAMAGE.get(a.cast,16),a.cast,g.attack_id(z))
		if a.cast in Moves.KINDS:moves.windup(g,z,a,t,last,dt)
		if a.cast in Titan.KINDS:Titan.windup(g,z,a,t,last,dt)
		if a.time<=0:
			if moves.open(g,z,a):return
			if a.cast not in Moves.OWN:cleanup(z)
			strike(g,z,a)
			rested(z,a)
		return
	if a.rest>0:
		a.rest=maxf(0.,a.rest-dt)
		return
	var wait=z.get_meta("ability",2.)-dt
	z.set_meta("ability",wait)
	var p=g.flat(z)
	var target=g.op.team.sense.revenge(g,z,a.cycle,p)
	if wait<=0 and shared<=0 and z.frozen<=0 and p.distance_to(target)<11. and g.op.threat.pending.size()<4:
		start(g,z,a,p,target)
