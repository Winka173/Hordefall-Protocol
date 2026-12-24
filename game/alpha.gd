extends RefCounted
const Rig=preload("res://alpha_rig.gd")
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
	["wave","crush","chain"],["siege","reinforce","breach"],["guard","link","shell"],["jam","bolt","emp"],
	["charge","acid","blink"],["charge","wave","parasite"],["link","nest","drain"],["crush","bolt","leap"]]
const FINAL=[
	[["sweep","leap"],["acid","spore","nest"],["blink","bleed","rush"]],
	[["charge","wave"],["parasite","acid","brood"],["rush","parasite","wave"]],
	[["link","nest"],["drain","brood","wall"],["reinforce","link","spore"]],
	[["charge","crush"],["bolt","leap","wave"],["emp","breach","parasite"]]]
const MOVE=["charge","rush","leap","ambush","blink","burrow","bash"]
const AURA=["shell","guard","rally","call","surge","link","feed","reinforce","brood","parasite","cloak"]
const LOCAL=["slam","wave","sweep","execute","drain","bleed","emp","freeze","jam"]
const ENERGY=["emp","bolt","shock","jam"]
const FIRE=["chain","fuel","ignite","inferno"]
const BIO=["acid","corrode","spore","plague","nest","wall"]
const RANGE={"slam":3.2,"wave":4.2,"sweep":2.7,"execute":2.3,"drain":3.4,"bleed":2.7,"emp":4.6,"freeze":3.3,"jam":5.,"crush":2.45,"charge":1.44,"rush":1.28,"bash":1.58,"blink":1.42,"burrow":2.1,"spore":2.7,"plague":2.4,"nest":.9,"wall":1.2}
const DAMAGE={"execute":32,"crush":25,"charge":22,"bash":18,"wave":21,"leap":20,"jam":8,"emp":13,"blink":12,"bleed":12}
var shared=0.

func bind(z):
	var hp=roundi(z.vitality*.125)
	if not z.has_meta("alpha_state"):
		z.set_meta("alpha_state",{"phase":0,"cycle":0,"cast":"","time":0.,"duration":0.,"rest":0.,"from":Vector2.ZERO,"to":Vector2.ZERO,"organs":[hp,hp],"cloak":0.,"yaw":z.rotation.y,"meals":2})
	var s=z.get_meta("alpha_state")
	z.rotation.y=s.yaw
	for i in 2:z.sockets[i].visible=s.organs[i]>0
	if z.guard:z.guard.visible=z.shield>0

func cleanup(z):
	if is_instance_valid(z.marker):z.marker.queue_free()
	z.marker=null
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
	if not dir.is_zero_approx() and (crit or heavy or flank or a.rest>0):
		var i=int(dir.cross(front)>0.)
		if crit and a.organs[i]<=0:i=1-i
		if a.organs[i]>0:
			a.organs[i]=maxf(0.,a.organs[i]-damage)
			if a.organs[i]<=0:
				g.op.s.breaks+=1
				var part=z.sockets[i]
				part.visible=false
				g.arena.wreckage.scatter(g,part.global_position,dir,"drum",Rig.PAINT[id],4)
				g.add_float(g.flat(z),"BREAK","ffb73a",26)
				damage+=z.vitality*.048
				if a.cast in AURA or a.cast in ["nest","wall"]:
					cleanup(z)
					a.cast=""
					a.rest=1.36
				if id==8:g.fx_field.fire(g,g.flat(z),3.4,g.attack_id(z))
	return maxi(1,roundi(damage))

func speed(z):
	var id=z.get_meta("boss")
	var a=z.get_meta("alpha_state")
	if a.cast or a.rest>0:return 0.
	if id==1 and z.shield>0:return .72
	return (1.48 if id in range(24,30) else 1.)+.09*a.phase

func pose(z):
	var a=z.get_meta("alpha_state")
	a.yaw=z.rotation.y
	if a.cast:
		var t=clampf(1.-a.time/a.duration,0.,1.)
		z.torso.rotation.x-=.44*sin(PI*t)
		for arm in z.arms:arm.rotation.x-=.92*sin(PI*t)
		if a.cast in MOVE:
			var progress=clampf((t-.65)/.35,0.,1.)
			if a.cast in ["leap","ambush"]:z.pivot.position.y=sin(PI*progress)*2.34
			elif a.cast=="burrow":z.pivot.scale.y=1.-.95*sin(PI*t)
			else:z.torso.rotation.x+=progress*.46
	elif a.rest>0:z.torso.rotation.x+=minf(.64,a.rest*1.9)

func marker(g,z,a):
	var move=a.cast
	var tint="74dbff" if move in ENERGY else ("c2e954" if move in BIO else ("ff9b34" if move in FIRE else "ff4e2b"))
	var radius=RANGE.get(move,1.94)
	z.marker=g.disc(a.to,radius,tint,.19)
	z.marker.position=g.surface(a.to,.055)
	if move in MOVE:
		var line=preload("res://geometry.gd").new()
		var from=g.surface(a.from,.086)-z.marker.position
		if from.length()>.2:
			for offset in [-.49,.49]:
				var d=Vector3(-from.z,0,from.x).normalized()*offset
				line.rod(from+d,d,.041,tint,1.,5)
			line.build(z.marker)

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
	var deck=FINAL[id-36][a.phase] if id>=36 else DECK[id].slice(0,2+mini(1,a.phase))
	var move=deck[a.cycle%deck.size()]
	a.cycle+=1
	if move in LOCAL and p.distance_to(target)>RANGE[move]+.88:move="charge" if id<8 or id>=24 else "crush"
	if move=="feed" and (a.meals<=0 or not g.enemies.any(func(foe):return foe.kind!=7 and not foe.has_meta("assault") and g.flat(foe).distance_to(p)<=6.)):move="sweep" if p.distance_to(target)<2.7 else "charge"
	if move in AURA and a.organs.max()<=0:move="slam" if p.distance_to(target)<3. else "charge"
	if move in ["nest","wall","call","reinforce","brood","parasite"] and g.op.s.boss_adds<=0:move="acid" if id<24 else "crush"
	var dir=p.direction_to(target)
	var dest=target
	if move in LOCAL or move in AURA:dest=p
	elif move in ["siege","breach"]:dest=siege_target(g,p,target)
	elif move in ["nest","wall"]:dest=g.resolve(p-dir*1.7,.64)
	elif move in MOVE:
		dest=g.resolve(p.move_toward(target+dir*.54,8.7),.62)
		if move not in ["burrow","blink"]:
			var length=p.distance_to(dest)
			var travel=p.direction_to(dest)
			var reach=g.shot_limit(p,travel,length)
			if reach<length:dest=p+travel*maxf(0.,reach-.62)
	elif g.shot_limit(p,dir,p.distance_to(target))<p.distance_to(target)-.15:
		move="breach"
		dest=p+dir*g.shot_limit(p,dir,p.distance_to(target))
	a.cast=move
	a.from=p
	a.to=dest
	a.duration=1.54 if move in MOVE else (1.06 if move in ["sweep","bleed","bolt"] else 1.35)
	a.time=a.duration
	shared=a.duration+.38
	marker(g,z,a)
	g.sound.warning("howl" if move in AURA else "alarm",p-target,-12.)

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
	if move=="cloak":
		a.cloak=2.
		g.dark_time=maxf(g.dark_time,2.)
	if move=="shell":z.shield=minf(170.,z.shield+88.)
	if move in ["call","surge","reinforce","brood","parasite"]:
		var type={"call":10,"surge":19,"reinforce":52,"brood":9,"parasite":48}[move]
		for j in (2 if a.phase else 1):summon(g,type)
	for ally in g.enemies.duplicate():
		if ally.kind==7 or ally.health<=0 or g.flat(ally).distance_to(p)>6.:continue
		if move=="feed" and a.meals>0 and not ally.has_meta("assault"):
			a.meals-=1
			z.health=minf(z.vitality,z.health+z.vitality*.056)
			g.beam(z.position+Vector3.UP*2,ally.position+Vector3.UP,.089,"bd4131",.33)
			g.enemies.erase(ally)
			ally.health=0
			ally.queue_free()
			break
		if move in ["guard","link"]:ally.shield=maxf(ally.shield,36.)
		if move in ["rally","surge","brood","call"]:
			ally.cooldown=0.
			ally.set_meta("haste",4.)
		g.beam(z.position+Vector3.UP*2,ally.position+Vector3.UP,.041,"d7d064",.36)
	g.sound.play("howl")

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
	var r=RANGE.get(move,1.94)
	var hit=t.distance_to(p)<r and g.dash_time<=0
	if move in LOCAL and g.shot_limit(p,p.direction_to(t),r)<p.distance_to(t)-.1:hit=false
	var intact=int(a.organs[0]>0)+int(a.organs[1]>0)
	var power=roundi(DAMAGE.get(move,16)*(.72+.14*intact))
	z.swipe=.35
	if move in ["siege","breach","crush","burrow"] or (move=="charge" and z.get_meta("boss")==0):
		g.arena.wreckage.pressure(g,p,2.73,176.+a.phase*78.)
		g.burst(p,.68)
		g.sound.play("boom")
	elif move in ENERGY:
		for j in 5:
			var end=g.surface(p+Vector2.from_angle(TAU*j/5.)*r,.13)
			g.beam(z.position+Vector3.UP*2,end,.053,"96faff",.23)
		if hit:g.op.build.s.cool+=.7*intact
		for u in g.op.team.units:
			if u.family<2 and g.flat(u.node).distance_to(p)<r+1.:u.wait=maxf(u.wait,.76*intact)
		if move=="jam" and hit:g.op.s.cool=maxf(g.op.s.cool,4.)
		if a.phase and intact:
			for wet in g.fx_field.wet:
				if wet.distance_to(p)<3.4:
					th.add_alert(g,wet,"shock",1.7,1.36,10,attacker)
					break
	elif move in FIRE:
		g.fx_field.ignite(g,p,r,attacker)
		g.fx_field.fire(g,p,7. if move=="inferno" else 4.,attacker)
		if move=="chain":g.detonate(p,2.4,57,true,"BLAST",attacker)
		for j in intact:
			var d=(t-a.from).normalized().orthogonal()*(1 if j else -1)
			th.add_alert(g,p+d*3.13,"breach" if move=="chain" else "fire",1.46,1.47+j*.41,11,attacker)
	elif move in BIO:
		if hit and move=="corrode":g.armor=maxi(0,g.armor-1)
		if g.pools.size()<5:g.pools.append([a.from,p,g.disc(p,1.96,"bcf945",.31),g.object("abef38"),.53,attacker])
		if move in ["spore","plague"]:th.add_alert(g,p,"acid",r+.94,2.,10,attacker)
	elif move in ["frost","hail","freeze"]:
		if hit:g.op.s.slow=1.72
		for j in [-1,1]:th.add_alert(g,p+Vector2(2.95*j,0),"frost",1.48,1.45,9,attacker)
	else:
		g.burst(p,.47)
		if move in ["sweep","bleed","rush"]:th.add_alert(g,p,"impact",r*.88,.99,10,attacker)
		if move=="drain" and hit:z.health=minf(z.vitality,z.health+34.)
	if hit:
		var before=g.player.health
		g.injure(power,"ALPHA",p,attacker,move)
		if before>g.player.health and move in ["bleed","sweep"]:
			g.op.s.wound=2.9
			g.op.s.wound_owner=attacker

func tick(g,z,dt):
	var a=z.get_meta("alpha_state")
	var phase=2 if z.health<=z.vitality*.33 else int(z.health<=z.vitality*.67)
	if phase>a.phase:
		a.phase=phase
		a.cycle=0
		g.add_float(g.flat(z),"PHASE "+str(phase+1),"ffc757",28)
	a.cloak=maxf(0.,a.cloak-dt)
	if z.get_meta("boss")==27:
		for part in [z.torso,z.head]+z.arms+z.thighs+z.calves+z.sockets:
			part.transparency=.76 if a.cloak>0 else 0.
	if a.cast:
		if not is_instance_valid(z.marker):marker(g,z,a)
		a.time=maxf(0.,a.time-dt)
		var t=1.-a.time/a.duration
		z.marker.get_child(0).scale=Vector3.ONE*(.18+.82*t)
		if a.cast in MOVE and t>=.65:
			var ratio=smoothstep(.65,1.,t)
			if a.cast in ["blink","burrow"]:ratio=float(t>=.99)
			var before=g.flat(z)
			var now=g.resolve(a.from.lerp(a.to,ratio),.58)
			z.position=g.surface(now)
			if a.cast in ["charge","bash","rush"]:
				var body=Geometry2D.get_closest_point_to_segment(g.flat(g.player),before,now) if before!=now else now
				if body.distance_to(g.flat(g.player))<.91:g.injure(DAMAGE.get(a.cast,16),"ALPHA",before,g.attack_id(z),a.cast)
		if a.time<=0:
			cleanup(z)
			strike(g,z,a)
			a.cast=""
			a.rest=1.08-.16*a.phase
			z.set_meta("ability",1.84-.34*a.phase)
		return
	if a.rest>0:
		a.rest=maxf(0.,a.rest-dt)
		return
	var wait=z.get_meta("ability",2.)-dt
	z.set_meta("ability",wait)
	var p=g.flat(z)
	var target=g.flat(g.player)
	if wait<=0 and shared<=0 and z.frozen<=0 and p.distance_to(target)<11. and g.op.threat.pending.size()<4:
		start(g,z,a,p,target)
