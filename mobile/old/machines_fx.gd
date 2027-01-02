extends RefCounted
# Turrets, drones, soldiers and minions show what happens to them: recoil and
# muzzle light when they fire, sparks when hit, smoke when worn, a real wreck
# when lost. Reads squad.gd state and never writes to it.
const Geo=preload("res://old/geometry.gd")
static var blade
var seen={}
var wrecks=[]
var rng=RandomNumberGenerator.new()

func setup(g):
	rng.seed=g.run_seed*3+g.room*29+17
	seen={}
	wrecks=[]

static func rotor():
	if blade:return blade
	var g=Geo.new()
	for i in 2:
		g.box(Vector3.ZERO,Vector3(.6,.018,.075),"23262b",Vector3(.12,i*PI*.5,0))
		g.box(Vector3(.27,.0,0).rotated(Vector3.UP,i*PI*.5),Vector3(.08,.022,.08),"d9a13c",Vector3(0,i*PI*.5,0))
	g.solid(Vector3(0,.03,0),Vector3(.11,.09,.11),"b9b29c")
	blade=g.mesh()
	return blade

func enlist(g,u):
	var row={"u":u,"node":u.node,"hp":u.hp,"rounds":u.get("rounds",0),"kick":0.,"jolt":0.,"smoke":rng.randf(),"off":Vector3.ZERO,"blades":[]}
	# The four bodies of a swarm bring their own.
	if u.family==1 and u.role!="swarm":
		for x in [-1,1]:
			for z in [-1,1]:
				var n=MeshInstance3D.new()
				n.mesh=rotor()
				n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				u.node.add_child(n)
				n.position=Vector3(x*.38,1.11,z*.32)
				row.blades.append(n)
	return row

func tick(g,dt):
	if not g.op.enabled:return
	var live={}
	for u in g.op.team.units:
		if not is_instance_valid(u.node):continue
		var key=u.node.get_instance_id()
		live[key]=true
		if not seen.has(key):seen[key]=enlist(g,u)
		update(g,seen[key],dt)
	for key in seen.keys():
		if live.has(key):continue
		var row=seen[key]
		seen.erase(key)
	for w in wrecks.duplicate():
		w.t+=dt
		if not is_instance_valid(w.node) or decay(g,w,dt):wrecks.erase(w)

func update(g,r,dt):
	var u=r.u
	var n=r.node
	var forward=Vector3(sin(n.rotation.y),0,cos(n.rotation.y))
	if u.get("rounds",0)!=r.rounds:
		r.rounds=u.get("rounds",0)
		r.kick=1.
		if u.role not in ["medic","repair","push","carrier"]:fire(g,u,n,forward)
	if u.hp<r.hp:
		r.jolt=1.
		struck(g,u,n)
	r.hp=u.hp
	r.kick=maxf(0.,r.kick-dt*7.)
	r.jolt=maxf(0.,r.jolt-dt*4.)
	var worn=1.-clampf(float(u.hp)/maxf(1.,u.maxhp),0.,1.)
	if u.family<2:
		var bad=smoothstep(.55,.9,worn)
		if u.family==0:
			# The turret keeps its own place, so take the last push back first.
			n.position-=r.off
			r.off=-forward*.13*r.kick*r.kick
			n.position+=r.off
			n.rotation.x=-.05*r.kick+.16*bad
			n.rotation.z=.12*r.jolt*sin(g.run_time*60.)+.09*bad
		else:
			n.rotation.x=.13*clampf(u.brain.stride.length()*.18,0.,1.)-.2*r.kick
			n.rotation.z=.3*r.jolt*sin(g.run_time*44.)+bad*.24*sin(g.run_time*5.+u.maxhp)
			for i in r.blades.size():r.blades[i].rotation.y+=dt*(34. if i!=1 or bad<.5 else 9.)*(1. if i%2 else -1.)
		r.smoke-=dt*(0. if worn<.45 else 1.+2.*bad)
		if r.smoke<=0.:
			r.smoke=.5
			g.pyro.smoke(n.position+Vector3.UP*1.1,.3+.35*bad,Vector3(-.5,1.1,.1))
			if bad>.4:spark(g,n.position+Vector3.UP,4)
	elif u.family==3 and r.kick>.9:
		for i in 3:g.beam(n.position+Vector3(0,1.15-.16*i,0)+forward*.4+forward.cross(Vector3.UP)*.35,n.position+Vector3(0,.8-.16*i,0)+forward*.95-forward.cross(Vector3.UP)*.35,.024,"d6e58a",.1)

func fire(g,u,n,forward):
	if u.family==3:return
	var wide=.2 if u.family<2 else 0.
	var p=n.position+Vector3.UP*(.94 if u.family==0 else (.9 if u.family==1 else 1.35))+forward*(.95 if u.family!=1 else .6)
	# What the shot takes from the player's gun wins over the model, see calling.gd.
	var tint=u["tint"] if u.has("tint") else {"shock":"8fdcff","frost":"bfeeff","toxin":"c4e85a","fire":"ff7a2c"}.get(u.role,"ffcf6a")
	var side=forward.cross(Vector3.UP)*wide*(1. if u.get("rounds",0)%2 else -1.)
	g.gun_fx.ribbon(g.gun_fx.FLASH,p+side-forward*.2,p+side+forward*(.95 if u.role in ["heavy","rail","rocket"] else .66),.7,tint,.075)
	if not g.reduced and u.role not in ["shock","frost","fire","toxin"]:g.feel.stains.brass(g,p,forward,u.role)
	var key={"rail":"gun_sniper","heavy":"gun_heavy","rocket":"gun_launcher","grenadier":"gun_launcher","close":"gun_shotgun","shock":"gun_energy","frost":"gun_cryo","fire":"flame","toxin":"gun_bio"}.get(u.role,"gun_smg")
	g.sound.warning(key,g.flat(n)-g.flat(g.player),-27.,1.12)

func struck(g,u,n):
	var p=n.position+Vector3.UP
	if u.family<2:
		spark(g,p,7)
		g.sound.warning("metal",g.flat(n)-g.flat(g.player),-24.,1.3)
	else:
		if u.family==2:n.flinch=.26
		if g.blood:
			for i in 4:g.particle(p,g.world(Vector2.from_angle(rng.randf()*TAU)*2.,1.6),.07,"8f1a14",.5,true)

func spark(g,p,count):
	for i in (count/2 if g.reduced else count):
		var v=g.world(Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(1.,4.),rng.randf_range(.6,3.))
		g.gun_fx.ribbon(g.gun_fx.TRACE,p,p+v*.07,.06,"ffc35a",rng.randf_range(.15,.35),1.,0.,v)

# The squad lets go of this unit. True keeps its node here for the last act.
func keep(g,u):
	var n=u.node
	if u.hp>0 and u.family>1:return false
	seen.erase(n.get_instance_id())
	if u.family>=2:
		var dir=Vector2.from_angle(rng.randf()*TAU)
		n.knock=dir*2.
		n.fall=0.
		n.feel.end={"style":g.feel.Body.KNEES if rng.randf()<.5 else g.feel.Body.BACK,"t":0.,"len":.9,"from":g.feel.body.grab(n),"yaw":n.rotation.y,"p":g.flat(n),"side":1.,"next":0.,"rest":0.,"lift":1.}
		g.fallen.append(n)
		if g.fallen.size()>15:g.fallen.pop_front().queue_free()
		return true
	wrecks.append({"node":n,"t":0.,"family":u.family,"dead":u.hp<=0,"from":n.position,"yaw":n.rotation.y,"spin":rng.randf_range(4.,9.)*(1. if rng.randf()<.5 else -1.),"next":0.,"way":Vector2.from_angle(rng.randf()*TAU)*1.1})
	if u.hp<=0:
		spark(g,n.position+Vector3.UP,14)
		g.arena.wreckage.scatter(g,n.position+Vector3.UP*.8,Vector2.ZERO,"drum","65b2b4" if u.family else "c59b42",4 if g.reduced else 7)
		g.sound.warning("planks",g.flat(n)-g.flat(g.player),-12.,1.5)
	return true

# True once the node is gone.
func decay(g,w,dt):
	var n=w.node
	w.next-=dt
	if not w.dead:
		# Time ran out: a drone leaves upward, a turret folds down.
		var u=clampf(w.t/.8,0.,1.)
		if w.family==1:n.position=w.from+Vector3(w.way.x*u*3.,u*u*9.,w.way.y*u*3.)
		else:n.scale.y=lerpf(1.,.12,u*u)
		if u<1.:return false
		n.queue_free()
		return true
	if w.family==1:
		var u=minf(1.,w.t/.72)
		var ground=g.arena.terrain.height(g.flat(n))
		n.position=Vector3(w.from.x+w.way.x*u,lerpf(w.from.y,ground-.62,u*u),w.from.z+w.way.y*u)
		n.rotation=Vector3(.7*u,w.yaw+w.spin*u,.5*u)
		if w.next<=0.:
			w.next=.09
			g.pyro.smoke(n.position+Vector3.UP,.42)
			spark(g,n.position+Vector3.UP,2)
		if u<1.:return false
		if not w.has("down"):
			w.down=true
			g.burst(g.flat(n),.3,true)
			g.sound.warning("crush",g.flat(n)-g.flat(g.player),-10.,.8)
	else:
		var u=minf(1.,w.t/.5)
		n.rotation=Vector3(.34*u*u,w.yaw,.42*u*u)
		if not w.has("down") and u>=1.:
			w.down=true
			g.burst(g.flat(n),.26,true)
	if w.next<=0. and w.t<7.:
		w.next=.3 if not g.reduced else .55
		g.pyro.smoke(n.position+Vector3.UP*(.9 if w.family==0 else 1.1),.6,Vector3(-.7,1.5,.1))
		if w.t<3.5:g.pyro.flame(n.position+Vector3.UP*(.8 if w.family==0 else 1.),.4)
	return w.t>30.
