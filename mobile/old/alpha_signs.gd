extends RefCounted
# Plays the signature of an Alpha, see alpha_script.gd for what each one does.
# The running attack is plain data inside alpha_state ("sig"), so a save keeps
# it. Marks and props hang on the body and are rebuilt on demand. One attack
# hurts the player once at most, however many blows it has.
# Things outlive the attack: eggs, pods, a loose arm, a cloud, a ward.
const Acts=preload("res://old/alpha_script.gd")
const Props=preload("res://old/alpha_props.gd")
const Mark=preload("res://old/telegraph.gd")
const Breeds=preload("res://old/breeds.gd")
const Geo=preload("res://old/geometry.gd")
# Life of a thing against bullets, and how long it stays.
const THING={"egg":[48,5.2],"pod":[60,9.],"arm":[115,14.],"cloud":[1,7.],"ward":[1,11.]}
const DRIFT=2.35
const CATCH=1.6
var things=[]

func own(move):return Acts.has(move)
const OWN=Acts.OWN

# ---- Starting --------------------------------------------------------------
# Is there room for it, and is the player where it can reach?
func fits(g,z,a,move,p,target):
	var row=Acts.ROW[move]
	var d=p.distance_to(target)
	if d>row[Acts.REACH] or g.convoy.driving and move in ["leech","inhale","hound","images"]:return false
	if row[Acts.LINE] and g.shot_limit(p,p.direction_to(target),d)<d-.3:return false
	if move in ["limb","ward"] and things.any(func(t):return t.boss==g.attack_id(z)):return false
	if move=="drift" and things.size()>4:return false
	if move=="ward" and friend(g,p,9.)==null and g.op.s.boss_adds<=0:return false
	return true

func start(g,z,a,move,p,target):
	wipe(z)
	g.op.threat.alpha.slot(g,z,a)
	var s={"key":move,"now":0.,"step":0,"steps":[],"blows":[],"hit":false,"f":a.phase,"p":p,"q":target,"seed":int(a.cycle+absf(p.x*7.+p.y*3.)),"until":0.,"soak":0.}
	s.aim=(target-p).angle() if target.distance_to(p)>.1 else PI*.5-z.rotation.y
	a.sig=s
	a.cast=move
	a.from=p
	a.to=target
	Acts.build(g,z,s,0)
	time(a,s)

func delay(a,by):
	for b in a.sig.blows:b.t+=by
	a.sig.steps=a.sig.steps.map(func(t):return t+by)
	if a.sig.has("pull"):a.sig.pull=a.sig.pull.map(func(t):return t+by)
	time(a,a.sig)

func time(a,s):
	var end=s.until
	for b in s.blows:end=maxf(end,b.t+.12)
	for t in s.steps:end=maxf(end,t+.3)
	a.duration=end
	a.time=maxf(.01,end-s.now)

# The pause after it, longer when it was broken or ran into a wall.
static func rest(a):return a.sig.get("stun",Acts.ROW[a.sig.key][Acts.REST]-.15*a.phase)

# Once in a round, twice in a rage. A hurt Alpha begins with it.
static func deck(id,phase,list):
	if not OWN.has(id):return list
	var key=OWN[id]
	match phase:
		0:return list.slice(0,1)+[key]+list.slice(1)
		1:return [key]+list
	return [key]+list.slice(0,3)+[key]+list.slice(3)

# ---- The way out -----------------------------------------------------------
# Rows for alpha.gd: first and last moment, centre, radius, lane start, outline.
func zones(g,a):
	var list=[]
	var s=a.sig
	for b in s.blows:
		if b.done or b.k in ["hop","grave"]:continue
		var left=maxf(0.,b.t-s.now)
		if b.k=="lane":
			list.append([maxf(0.,left-b.run),left+.04,b.to,Mark.BODY,b.from])
			if b.has("burn"):list.append([left,left+b.burn,b.to,Mark.FIRE,b.from])
		elif b.k=="star":list.append([left,left+.06,b.p,b.r,null])
		else:list.append([left,left+.06,b.p,b.r,null,edge(g,b)])
	return list

func rows(g):
	var list=[]
	for t in things:
		if t.k=="cloud":list.append([0.,1.,t.p,size(t)+.3,null])
	return list

# Worked out once: walls and the way out ask for it many times.
static func edge(g,b):
	if not b.has("table"):b.table=outline(g,b)
	return b.table

static func outline(g,b):
	if b.k=="star":return Mark.outline(b.p,b.r,4 if b.has("burn") else 0)
	var out=null
	for part in b.parts:
		var one=Mark.sector(g,b.p,b.r,part[0],part[1])
		if out==null:out=one
		else:
			for i in one.size():out[i]=maxf(out[i],one[i])
	return out

# ---- Every step ------------------------------------------------------------
# False when the attack is over.
func tick(g,z,a,dt):
	var s=a.sig
	var last=s.now
	s.now+=dt
	if broken(g,z,a,dt):return false
	while s.steps and s.now>=s.steps[0]:
		s.steps.pop_front()
		s.step+=1
		var n=s.blows.size()
		Acts.build(g,z,s,s.step)
		if s.has("volley"):volley(g,z,s)
		var way=s.blows.size()==n
		for i in 5:
			# A later blow waits a moment as well, rather than leave no way out.
			# A blow that lands on him before he can react does not count, others still bar the way.
			if way or g.op.threat.alpha.escape(g,g.op.threat.alpha.zones(g).filter(func(h):return h[1]>.36 or not g.op.threat.alpha.struck(h,g.flat(g.player)))):
				way=true
				break
			for j in range(n,s.blows.size()):s.blows[j].t+=.25
			s.steps=s.steps.map(func(t):return t+.25)
		if not way:
			# In a closed corner the follow-up stays away altogether.
			s.blows.resize(n)
			s.steps=[]
		if s.has("release"):let_go(g,z,s)
		time(a,s)
	a.time=maxf(.01,a.duration-s.now)
	if s.key=="hound":chase(g,z,a,s,dt)
	if s.has("pull"):draw_in(g,z,s,dt)
	if s.key=="march":tread(g,z,s,dt)
	if s.has("tied"):hold(g,z,a,s,dt)
	if s.key=="shades" and s.now>.3:g.dark_time=maxf(g.dark_time,.5)
	z.rotation.y=lerp_angle(z.rotation.y,PI*.5-s.aim,1.-exp(-dt*9.))
	var m=stage(z)
	for i in s.blows.size():
		var b=s.blows[i]
		if b.done:continue
		var left=b.t-s.now
		if left>b.w:continue
		if b.has("need") and left>b.get("run",0.) and not standing(g,b):
			drop(m,i)
			b.done=true
			continue
		if b.has("track") and left>b.track:follow(g,z,s,b,m,i)
		show(g,z,b,m,i,left)
		if b.k=="lane":run(g,z,s,b,m,i,last,left)
		elif b.has("hop") or b.k=="hop":leap(g,z,s,b,left)
		if left<=0.:
			b.done=true
			land(g,z,a,s,b,m,i)
			drop(m,i)
			if not a.has("sig"):return false
	z.marker=null
	for i in s.blows.size():
		if m.marks.has(i) and is_instance_valid(m.marks[i]):
			z.marker=m.marks[i]
			break
	return not s.steps.is_empty() or s.now<a.duration

# Nodes of the running attack. They live on the body and never in a save.
func stage(z):
	if not z.has_meta("sign_stage"):z.set_meta("sign_stage",{"marks":{},"props":{},"clocks":{}})
	return z.get_meta("sign_stage")

func drop(m,i):
	for list in [m.marks,m.props]:
		if list.has(i):
			if is_instance_valid(list[i]):list[i].queue_free()
			list.erase(i)
	m.clocks.erase(i)

func wipe(z):
	if z.has_meta("sign_stage"):
		var m=z.get_meta("sign_stage")
		for i in m.marks.keys()+m.props.keys():drop(m,i)
		z.remove_meta("sign_stage")
	if z.has_meta("sign_rope"):
		var n=z.get_meta("sign_rope")
		if is_instance_valid(n):n.queue_free()
		z.remove_meta("sign_rope")
	z.pivot.rotation.x=0.

func show(g,z,b,m,i,left):
	if b.k=="hop":return
	var span=b.run/.35 if b.k=="lane" else b.w
	if not m.clocks.has(i):m.clocks[i]={"time":left,"duration":span}
	m.clocks[i].time=maxf(0.,left)
	if not is_instance_valid(m.marks.get(i)):
		var who=z.get_meta("alpha_state").get("slot",0)
		var n
		if b.k=="lane":n=Mark.lay(g,g.level,Mark.LANE,b.to,.95,Mark.DANGER,m.clocks[i],5 if b.has("burn") else 0,who,b.from)   # 5: it will burn
		elif b.k=="grave":n=Mark.lay(g,g.level,Mark.SPAWN,b.p,1.15,Mark.QUIET,m.clocks[i],0,who)
		else:
			n=Mark.lay(g,g.level,Mark.LEAVE,b.p,b.r,Mark.DANGER,m.clocks[i],0,who)
			if b.k=="cut":
				n.shade(edge(g,b))
				n.split(b.p,b.r)
		m.marks[i]=n
		if left<b.w-.05 or b.t>b.w+.05:g.sound.warning("alarm",flat(b)-g.flat(g.player),-19.,1.15)
	elif b.has("veil") and int(left*8.)!=int((left+.04)*8.):
		# A pillar shot down no longer throws a safe shadow.
		b.table=outline(g,b)
		m.marks[i].shade(b.table)
	carry(g,z,b,m,i,left)

static func flat(b):return b.to if b.k=="lane" else b.p

func standing(g,b):
	var moves=g.op.threat.alpha.moves
	for p in b.need:
		var here=moves.wrecks.any(func(w):return w.p.distance_to(p)<.2) or things.any(func(t):return t.p.distance_to(p)<.2) or g.enemies.any(func(z):return z.kind!=7 and z.health>0 and g.flat(z).distance_to(p)<1.6)
		if not here:return false
	if b.has("web"):return not burnt(g,b)
	return true

# Fire on the ground eats a strand that crosses it.
func burnt(g,b):
	for f in g.fx_field.fires:
		if Geometry2D.get_closest_point_to_segment(f[0],b.from,b.to).distance_to(f[0])<1.:
			for k in 5:g.pyro.emit(g.Pyro.TONGUE,g.surface(b.from.lerp(b.to,k*.25),.4),Vector3(0,1.,0),.8,.5,.9,.8)
			return true
	return false

func follow(g,z,s,b,m,i):
	var way=g.flat(z).direction_to(g.flat(g.player))
	var to=Acts.reach(g,g.flat(z),way,7.4)
	s.aim=way.angle()
	b.from=g.flat(z)
	if to.distance_to(b.to)<.16:return
	b.to=to
	# The torn edge is seeded by its place, so a new place needs a new mark.
	if m.marks.has(i) and is_instance_valid(m.marks[i]):m.marks[i].queue_free()
	m.marks.erase(i)

# ---- Harm ------------------------------------------------------------------
func hit(g,z,s,power,from,fx):
	if s.hit or g.dash_time>0.:return false
	s.hit=g.hurt<=0.
	var hp=g.player.health
	g.injure(power,"ALPHA",from,g.attack_id(z),s.key)
	if g.player.health>=hp:return false
	match fx:
		"ice":g.op.s.slow=maxf(g.op.s.slow,1.7)
		"shock":g.op.build.s.cool+=.8
		"acid":g.armor=maxi(0,g.armor-1)
		"air":g.op.s.slow=maxf(g.op.s.slow,1.2)
		"blood","claw":
			g.op.s.wound=maxf(g.op.s.wound,2.4)
			g.op.s.wound_owner=g.attack_id(z)
			if s.key=="scourge":z.health=minf(z.vitality,z.health+z.vitality*.015)
	return true

func power(a,key):return roundi(Acts.ROW[key][Acts.HARM]*(.72+.14*(int(a.organs[0]>0)+int(a.organs[1]>0))))

func run(g,z,s,b,m,i,before,left):
	var span=b.run/.35
	var t=1.-maxf(0.,left)/span
	if t<.65:return
	var ratio=smoothstep(.65,1.,t)
	var last=smoothstep(.65,1.,1.-maxf(0.,b.t-before)/span)
	var a=z.get_meta("alpha_state")
	var fx=b.get("fx",Acts.ROW[s.key][Acts.MATTER])
	if last<=0.:
		s.aim=(b.to-b.from).angle() if b.has("body") and b.body else s.aim
		if b.has("take"):take(g,z,b)
	var length=b.from.distance_to(b.to)
	if b.has("body") and b.body:
		z.position=g.surface(g.resolve(b.from.lerp(b.to,ratio),.5))
		z.pivot.scale.y=.06 if b.has("under") else 1.
	for k in range(int(length*last/.8),int(length*ratio/.8)):trace(g,b,(k+.6)*.8/length,k,fx)
	if Mark.in_strip(b.from,b.to,g.flat(g.player),length*(last-1.),length*(ratio-1.)):
		if hit(g,z,s,power(a,s.key),b.from.lerp(b.to,last),fx) and b.has("tie"):tie(g,z,a,s)
	g.op.team.lane(g,b.from,b.to,length*(last-1.),length*(ratio-1.),power(a,s.key),s.key,g.attack_id(z),stage(z).get_or_add("crew%d"%i,[]))

func land(g,z,a,s,b,m,i):
	var fx=b.get("fx",Acts.ROW[s.key][Acts.MATTER])
	var who=g.attack_id(z)
	var moves=g.op.threat.alpha.moves
	if b.k=="hop":
		if b.blink:puff(g,g.flat(z))
		z.position=g.surface(b.p)
		puff(g,b.p)
		return
	if b.k=="grave":
		wake(g,b.p)
		return
	z.swipe=.35
	var p=flat(b)
	var table=m.marks[i].table if m.marks.has(i) and is_instance_valid(m.marks[i]) else outline(g,b) if b.k!="lane" else Mark.outline(b.to,.95)
	if b.k!="lane" and not b.get("thing",""):g.op.team.strike(g,p,b.r,power(a,s.key),s.key,who,table)
	var struck=Mark.inside(p,table,g.flat(g.player)) and hit(g,z,s,power(a,s.key),p,fx)
	if b.k=="cut":
		var n=0
		for part in b.parts:
			var many=(5 if g.reduced else 9) if part[1]<3. else (8 if g.reduced else 16)
			for j in many:
				var way=part[0]+part[1]*((j+.5)/many-.5)
				var far=table[int(fposmod(way/TAU,1.)*64.)%64]
				n+=1
				blow(g,p+Vector2.from_angle(way)*far*(.35+.6*fposmod(n*.618,1.)),fx,.75,n%3==0)
		if fx=="shock":
			for j in 5:
				var way=b.parts[0][0]+b.parts[0][1]*((j+.5)/5.-.5)
				Breeds.zap(g,z.position+Vector3.UP*2.,g.surface(p+Vector2.from_angle(way)*table[int(fposmod(way/TAU,1.)*64.)%64],.2))
		noise(g,p,fx,-5.)
		g.shake=maxf(g.shake,.2)
	elif b.k=="star":
		if b.has("sky") and fx=="shock":
			for j in 2:Breeds.zap(g,g.surface(p+Vector2(.6*j-.3,0),9.),g.surface(p,.1))
		blow(g,p,fx,b.r*.62,true)
		noise(g,p,fx,-6.)
		if b.has("feed") and struck:z.health=minf(z.vitality,z.health+z.vitality*.03)
	else:
		blow(g,p,fx,.8,true)
		noise(g,p,fx,-11.)
	if b.has("heavy"):
		if b.k=="lane":
			for j in 3:g.arena.wreckage.pressure(g,b.from.lerp(b.to,.34+.33*j),1.3,b.heavy*.5)
		g.arena.wreckage.pressure(g,p,1.7 if b.k=="lane" else b.r,b.heavy)
	if b.has("burn"):
		for j in clampi(roundi(b.from.distance_to(b.to)/1.7),2,4):g.fx_field.fire(g,b.from.lerp(b.to,(j+.5)/clampi(roundi(b.from.distance_to(b.to)/1.7),2,4)),b.burn,who)
	if b.get("leave",""):moves.place(g,p,p.x*1.7,b.leave,"d7be91" if b.leave!="slab" else "6a6066",-1.,null,b.get("life",-1. if b.leave=="slab" else 9.))
	if b.has("bar"):
		# Always solid: it is gone after three seconds and one side is open.
		moves.place(g,(b.from+b.to)*.5,-(b.to-b.from).angle(),"bars","5b6468",-1.,true,3.1)
	if b.get("thing",""):add(g,z,b.thing,p)
	if b.get("spill",false):
		for j in 3:
			var way=b.parts[0][0]+(j-1)*1.5
			g.op.threat.alpha.spill(g,g.flat(z),g.resolve(g.flat(z)+Vector2.from_angle(way)*3.6,.4),.2,who,a.get("slot",0))
	if b.has("push") and struck:Breeds.shove(g,g.flat(z),b.push)
	if b.has("wall") and b.wall:
		# It ran into something solid. That is the opening.
		s.steps=[]
		s.stun=3.4
		g.shake=maxf(g.shake,.4)
		noise(g,p,"boom",-6.)
		g.arena.wreckage.scatter(g,g.surface(p,.6),(b.from-b.to).normalized(),"house","6a6066",8)
	if s.key=="crescendo":
		for ally in g.enemies:
			if ally.kind!=7 and g.flat(ally).distance_to(p)<8.:
				ally.cooldown=0.
				ally.set_meta("haste",3.)

# ---- Movement of the body --------------------------------------------------
func leap(g,z,s,b,left):
	if b.get("blink",false):return
	var span=.42
	if left>span:return
	if not b.has("from"):b.from=g.flat(z)
	var u=clampf(1.-left/span,0.,1.)
	z.position=g.surface(g.resolve(b.from.lerp(b.p,smoothstep(0.,1.,u)),.5))
	s.aim=(b.p-b.from).angle() if b.from.distance_to(b.p)>.3 and u<.9 else s.aim
	z.pivot.scale.y=1.
	b.air=sin(PI*u)*(1.9 if b.from.distance_to(b.p)>1.4 else .8)

func speed(z,a):
	var s=a.sig
	if s.key!="hound" or s.has("lunge") or s.now<.9:return 0.
	# Metres in a second, a little less than a walking player.
	return (4.2+.16*s.f)/(2.16*maxf(.2,z.stride))

# Runs after the player, digs in when close and lunges along a marked strip.
func chase(g,z,a,s,dt):
	var p=g.flat(z)
	var q=g.flat(g.player)
	s.aim=(q-p).angle() if not s.has("lunge") and p.distance_to(q)>.2 else s.aim
	if s.has("lunge"):
		if s.now>s.lunge:s.erase("lunge")
		return
	if s.now<.9 or s.left<=0 or s.now>s.until-.4:return
	if p.distance_to(q)<3.1:
		s.left-=1
		s.lunge=s.now+1.5
		s.until+=.9
		Acts.lane(s,1.4,p,Acts.reach(g,p,p.direction_to(q),p.distance_to(q)+1.5),{"run":.26,"body":true,"heavy":60.})
		time(a,s)
		g.sound.warning("bear_roar",p-q,-9.,1.1)
	elif int(s.now*5.)!=int((s.now-dt)*5.):
		g.pyro.emit(g.Pyro.DUST,g.surface(p,.15),Vector3(0,.7,0),.8,.5,.05,.5)
		g.sound.warning("thud",p-q,-13.,.75)

# It walks behind its own rows.
func tread(g,z,s,dt):
	for b in s.blows:
		if b.done or b.t-s.now>.45:continue
		z.position=g.surface(g.resolve(g.flat(z).move_toward(b.walk,dt*4.2),.5))
		return

func draw_in(g,z,s,dt):
	if s.now<s.pull[0] or s.now>s.pull[1]:return
	var p=g.flat(z)
	var way=Vector2.from_angle(s.aim)
	var q=g.flat(g.player)
	var strong=2.3+.35*s.f
	if g.dash_time<=0. and q.distance_to(p)<8. and q.distance_to(p)>1.2 and absf(angle_difference(s.aim,(q-p).angle()))<.95 and g.shot_limit(p,p.direction_to(q),q.distance_to(p))>=q.distance_to(p)-.3:
		g.player.position=g.surface(g.resolve(q.move_toward(p,strong*dt),.34))
	for foe in g.enemies.duplicate():
		if foe==z or foe.kind==7 or foe.health<=0 or g.flat(foe).distance_to(p)>6.5 or absf(angle_difference(s.aim,(g.flat(foe)-p).angle()))>.95:continue
		foe.position=g.surface(g.resolve(g.flat(foe).move_toward(p,strong*1.4*dt),.4))
	for j in (1 if g.reduced else 3):
		var spot=p+way.rotated(g.pyro.rng.randf_range(-.8,.8))*g.pyro.rng.randf_range(2.6,7.)
		g.particle(g.surface(spot,g.pyro.rng.randf_range(.1,.9)),g.world(spot.direction_to(p)*g.pyro.rng.randf_range(6.,9.),.5),g.pyro.rng.randf_range(.05,.13),["8d7a62","6b5a4c","9c4038"][j%3],.45,false)
		if j==0:g.pyro.emit(g.Pyro.DUST,g.surface(spot,.2),g.world(spot.direction_to(p)*5.,.2),.7,.5,.04,.4)

# ---- The tendril of the Parasite Queen -------------------------------------
func tie(g,z,a,s):
	s.tied=4.
	s.until=s.now+4.1
	time(a,s)

func hold(g,z,a,s,dt):
	s.tied-=dt
	var p=g.flat(z)
	var q=g.flat(g.player)
	var d=p.distance_to(q)
	var torn=d>6.4 or g.dash_time>0. or z.frozen>0. or g.shot_limit(p,p.direction_to(q),d)<d-.3
	if s.tied<=0. or torn:
		s.erase("tied")
		s.until=s.now
		s.stun=2.3 if torn else 1.2
		if torn:
			g.add_float(q,"FREE","6ffad2",26)
			noise(g,q,"blood",-8.)
		time(a,s)
		if z.has_meta("sign_rope"):
			z.get_meta("sign_rope").queue_free()
			z.remove_meta("sign_rope")
		return
	g.op.s.slow=maxf(g.op.s.slow,.12)
	z.health=minf(z.vitality,z.health+z.vitality*.006*dt)
	s.aim=(q-p).angle()
	rope(g,z,z.position+Vector3.UP*1.5,g.player.position+Vector3.UP*.9)
	if int(s.now*3.)!=int((s.now-dt)*3.):g.particle(g.player.position+Vector3.UP,g.world(q.direction_to(p)*6.,.5),.1,"8a1f26" if g.blood else "c9a060",.5,false)

func rope(g,z,from,to):
	if not z.has_meta("sign_rope") or not is_instance_valid(z.get_meta("sign_rope")):
		var n=MeshInstance3D.new()
		n.mesh=Props.mesh("rope")
		g.level.add_child(n)
		z.set_meta("sign_rope",n)
	var way=to-from
	if way.length()>.1:z.get_meta("sign_rope").transform=Transform3D(Basis(Quaternion(Vector3.UP,way.normalized()))*Basis.from_scale(Vector3(1.,way.length(),1.)),from)

# ---- What breaks an attack -------------------------------------------------
# Ice stops a blow, current stops a run, fire eats webs and flesh. It has to
# last a moment, and not again for a while.
func broken(g,z,a,dt):
	var s=a.sig
	var row=Acts.ROW[s.key]
	if a.get("numb",0.)>0. or row[Acts.WEAK]=="":return false
	var on=false
	var need=.3
	match row[Acts.WEAK]:
		"cold":on=z.frozen>.02 and not z.has_meta("jolt")
		"fire":
			on=z.burning>0.
			need=.9
		"shock":
			on=z.frozen>.02 and z.has_meta("jolt")
			var m=g.mix.marks.get(z.get_instance_id())
			on=on or m!=null and m.t[1]>g.mix.MEMORY-1.
			need=.55
	s.soak+=dt if on else -dt*.5
	s.soak=maxf(0.,s.soak)
	if s.soak<need:return false
	a.numb=11.
	var p=g.flat(z)
	g.add_float(p,"INTERRUPTED","ffb73a",26)
	match row[Acts.WEAK]:
		"cold":
			for j in 6:g.arena.wreckage.fragment(g,z.position+Vector3(0,1.3,0),Vector2.from_angle(j)*2.4,2.5,4,"cfeaf5",.4,0.)
			g.sound.warning("crack_ice",p-g.flat(g.player),-6.)
		"fire":
			for j in 6:g.pyro.emit(g.Pyro.TONGUE,z.position+Vector3(0,.8+.2*j,0),Vector3(sin(j),1.2,cos(j)),1.2,.6,.9,.9)
			if s.key=="fuse":
				# The can goes off in his own hands.
				g.burst(p,.7)
				g.sound.play("boom")
				a.rest=3.
				g.damage(z,roundi(z.vitality*.03),Vector2.ZERO,false,false,"REACTION")
		"shock":
			for j in 4:Breeds.zap(g,z.position+Vector3.UP*2.,g.surface(p+Vector2.from_angle(j*1.6)*1.5,.1))
			g.sound.warning("shock",p-g.flat(g.player),-7.)
	s.stun=2.4
	return true

# ---- Things left on the field ----------------------------------------------
func add(g,z,kind,p,more={}):
	var t={"k":kind,"p":p,"hp":THING[kind][0],"life":THING[kind][1],"boss":g.attack_id(z),"now":0.,"beat":1.6}
	t.merge(more,true)
	things.append(t)
	while things.size()>9:remove(things[0])
	return t

func let_go(g,z,s):
	var row=s.release[0]
	s.erase("release")
	var p=g.flat(z)
	if row[0]=="cloud":
		for i in row[1]:add(g,z,"cloud",g.resolve(p+Vector2.from_angle(s.aim+(i-(row[1]-1)*.5)*1.5)*1.3,.4),{"slow":1.-.17*i,"beat":0.})
		g.sound.warning("jet",p-g.flat(g.player),-9.,.6)
	else:
		var ally=friend(g,p,9.)
		if ally==null and g.op.s.boss_adds>0:
			var at=g.resolve(p+Vector2.from_angle(s.aim+PI*.75)*2.2,.5)
			if g.op.threat.spawn(g,at,0,false,52,-1,"boss"):
				g.op.s.boss_adds-=1
				ally=g.enemies.back()
		if ally:
			ally.shield=maxf(ally.shield,40.)
			add(g,z,"ward",g.flat(ally))
			g.sound.warning("metal",p-g.flat(g.player),-5.,.6)

func friend(g,p,far):
	var best=null
	for z in g.enemies:
		if z.kind==7 or z.health<=0 or not z.visible or z.has_meta("nest"):continue
		var d=g.flat(z).distance_to(p)
		if d<far:
			far=d
			best=z
	return best

# How much of a blow the Guardian still feels.
func shelter(g,z):
	var who=g.attack_id(z)
	return .35 if things.any(func(t):return t.k=="ward" and t.boss==who) else 1.

func volley(g,z,s):
	s.erase("volley")
	var q=g.flat(g.player)
	var from=things.filter(func(t):return t.k=="pod").map(func(t):return t.p)
	for foe in g.enemies:
		if from.size()<4 and foe.kind!=7 and foe.health>0 and g.flat(foe).distance_to(q)<9. and g.flat(foe).distance_to(q)>2.:
			from.append(g.flat(foe))
			foe.set_meta("brace",g.run_time+1.6)   # it stands and aims
	for i in from.size():
		var way=from[i].direction_to(q)
		if g.shot_limit(from[i],way,from[i].distance_to(q))<from[i].distance_to(q)-.3:continue
		Acts.lane(s,1.15+.34*i,from[i],Acts.reach(g,from[i],way,from[i].distance_to(q)+1.6),{"run":.4,"need":[from[i]],"prop":"spine","w":1.5})

func remove(t):
	things.erase(t)
	for n in [t.get("node"),t.get("mark")]:
		if is_instance_valid(n):n.queue_free()

static func size(t):return lerpf(1.1,1.95,smoothstep(0.,3.5,t.now))*smoothstep(0.,.8,t.life)

func keeper(g,t):
	for z in g.enemies:
		if z.health>0 and z.has_meta("alpha_state") and g.attack_id(z)==t.boss:return z
	return null

func step(g,dt):
	for t in things.duplicate():
		t.now+=dt
		t.life-=dt
		var z=keeper(g,t)
		if t.k!="cloud" and not is_instance_valid(t.get("node")) and t.k!="ward":
			t.node=MeshInstance3D.new()
			t.node.mesh=Props.mesh(t.k)
			g.level.add_child(t.node)
		var fire=t.k in ["egg","pod","cloud"] and (g.fx_field.fires.any(func(f):return f[0].distance_to(t.p)<1.3) or t.k=="cloud" and g.enemies.any(func(o):return o.burning>0. and g.flat(o).distance_to(t.p)<size(t)))
		if z==null or t.hp<=0 or fire:
			burst(g,z,t,fire)
			continue
		match t.k:
			"egg":
				var u=t.now/THING.egg[1]
				t.node.position=g.surface(t.p,.05)
				t.node.scale=Vector3.ONE*(.85+.3*u+.05*sin(t.now*(6.+20.*u)))
				t.node.rotation.y=t.p.x
				if t.life<=0.:hatch(g,t)
			"pod":
				t.node.position=g.surface(t.p,-.9+.9*smoothstep(0.,.5,t.now))
				t.node.scale=Vector3.ONE*(1.+.03*sin(t.now*7.))
				var look=g.flat(g.player)-t.p
				t.node.rotation.y=atan2(look.x,look.y)
				if t.life<=0.:burst(g,z,t,false)
			"arm":crawl(g,z,t,dt)
			"cloud":haunt(g,z,t,dt)
			"ward":guard(g,z,t,dt)

func burst(g,z,t,fire):
	var p=t.p
	remove(t)
	match t.k:
		"cloud":
			if not fire:return
			g.burst(p,.6,true)
			g.sound.play("boom")
			g.blast(p,2.1,58,null,"REACTION")
			return
		"ward":
			if z:reel(g,z,2.8)
			return
		"arm":
			if z:
				z.arms[0].visible=true
				reel(g,z,1.8)
	blow(g,p,"fire" if fire else "flesh",.7,true)
	noise(g,p,"flesh",-7.)
	if z and t.k=="egg" and t.hp<=0 and not things.any(func(o):return o.k=="egg" and o.boss==t.boss):reel(g,z,2.)

# The Alpha loses its footing: whatever it was doing ends.
func reel(g,z,rest):
	var a=z.get_meta("alpha_state")
	g.add_float(g.flat(z),"BREAK","ffb73a",26)
	g.op.threat.alpha.cleanup(z)
	g.op.threat.alpha.moves.finish(z,a)
	a.cast=""
	a.rest=maxf(a.rest,rest)
	z.stagger=.61
	g.sound.warning("die_heavy",g.flat(z)-g.flat(g.player),-10.,1.2)

func hatch(g,t):
	var p=t.p
	remove(t)
	blow(g,p,"flesh",.7,true)
	noise(g,p,"flesh",-7.)
	if g.op.s.boss_adds>0 and p.distance_to(g.flat(g.player))>1. and g.op.threat.spawn(g,p,0,false,48,-1,"boss"):
		g.op.s.boss_adds-=1
		g.enemies.back().cooldown=.7
	else:g.op.threat.add_alert(g,p,"acid",1.5,1.,8,t.boss)

# Drags itself after the player, rears up and slams.
func crawl(g,z,t,dt):
	z.arms[0].visible=false
	var q=g.flat(g.player)
	t.beat-=dt
	var way=t.p.direction_to(q) if t.p.distance_to(q)>.1 else Vector2.RIGHT
	if t.has("to"):
		var u=clampf(1.-t.beat/1.15,0.,1.)
		var up=smoothstep(0.,.6,u)*(1.-smoothstep(.86,1.,u))
		t.p=t.from.lerp(t.to,smoothstep(.62,1.,u))
		t.node.position=g.surface(t.p,.1+1.7*up)
		t.node.rotation=Vector3(-1.1*up+.3*sin(t.now*9.),atan2(way.x,way.y),0)
		if t.beat<=0.:
			t.erase("to")
			t.beat=1.7
			g.arena.terrain.impact(t.p,.35)
	else:
		if t.p.distance_to(q)>1.7:t.p=g.resolve(t.p.move_toward(q,dt*1.5),.35)
		t.node.position=g.surface(t.p,.06+.1*absf(sin(t.now*5.)))
		t.node.rotation=Vector3(.16*sin(t.now*5.),atan2(way.x,way.y),.12*sin(t.now*2.5))
		if t.beat<=0. and t.p.distance_to(q)<4.4:
			t.from=t.p
			t.to=g.resolve(q,.4)
			t.beat=1.15
			g.op.threat.add_alert(g,t.to,"impact",1.4,1.15,13,t.boss)
	if t.life<=0.:burst(g,z,t,false)

func haunt(g,z,t,dt):
	var q=g.flat(g.player)
	t.p=g.resolve(t.p.move_toward(q,dt*(DRIFT+.12*z.get_meta("alpha_state").phase)*t.get("slow",1.)*smoothstep(0.,.8,t.now)),.3)
	var r=size(t)
	if not is_instance_valid(t.get("mark")):
		t.clock=[t.life]
		t.mark=Mark.lay(g,g.level,Mark.STAY,t.p,2.,"c2e954",t.clock,3)
		t.mark.put("live",1.)
		t.rim=Mark.outline(Vector2(3.1,7.7),2.,3,true)
	t.clock[0]=t.life+1.
	t.mark.position=g.world(t.p)
	t.mark.put("origin",t.p)
	var now=t.rim.duplicate()
	for i in now.size():now[i]*=r/2.
	t.mark.shade(now)
	t.beat-=dt
	if t.beat<=0.:
		t.beat=.16 if g.reduced else .08
		var spot=t.p+Vector2.from_angle(t.now*37.)*r*.75*fposmod(t.now*7.3,1.)
		g.air.puff(g.surface(spot,.35),g.world(t.p.direction_to(q)*.8,.25),g.air.SMOKE,.75*r,1.25*r,1.5,Color("a9c42e"),.8,1.6,.08,.4)
	if t.life>0. and t.now>.5 and g.gear!=4 and g.dash_time<=0. and Mark.inside(t.p,now,q):
		g.injure(9,"ACID",t.p,t.boss,"drift")
		t.life=minf(t.life,.6)
	if t.life<=0.:remove(t)

# The tie between the Guardian and the one it protects.
func guard(g,z,t,dt):
	var ally=null
	var best=1.9
	for foe in g.enemies:
		if foe.kind!=7 and foe.health>0 and g.flat(foe).distance_to(t.p)<best:
			best=g.flat(foe).distance_to(t.p)
			ally=foe
	if ally==null:
		burst(g,z,t,false)
		return
	t.p=g.flat(ally)
	t.beat-=dt
	if t.beat<=0.:
		t.beat=.1
		var a=z.position+Vector3.UP*1.7
		var b=ally.position+Vector3.UP*1.2
		var mid=(a+b)*.5+Vector3(0,.5+.12*sin(t.now*9.),0)
		g.beam(a,mid,.07,"74c4f4",.12)
		g.beam(mid,b,.07,"74c4f4",.12)
		g.particle(b+Vector3(sin(t.now*5.)*.5,.3,cos(t.now*5.)*.5),Vector3(0,1.,0),.08,"bfe6ff",.4,false)
	if t.life<=0.:remove(t)

# Bullets and blasts find what stands, and set off a waiting charge.
func shot(g,start,dir,limit):
	var amount=g.DAMAGE[g.gun]
	for t in things:
		if t.k in ["cloud","ward"]:continue
		var to=t.p-start
		if dir.dot(to)>0. and dir.dot(to)<limit+.4 and absf(dir.cross(to))<.55:wound(g,t,amount,dir)
	early(g,func(p):
		var to=p-start
		return dir.dot(to)>0. and dir.dot(to)<limit+.4 and absf(dir.cross(to))<.45)

func blast(g,p,r):
	for t in things:
		if t.k!="ward" and t.k!="cloud" and t.p.distance_to(p)<r+.3:wound(g,t,60,p.direction_to(t.p))
	early(g,func(q):return q.distance_to(p)<r)

func wound(g,t,amount,dir):
	t.hp-=amount
	g.particle(g.surface(t.p,.8),g.world(dir*2.,1.6),.1,"8a2a2c" if g.blood else "8d7a62",.5,true)
	g.sound.warning("hit",t.p-g.flat(g.player),-14.)

func early(g,near):
	for z in g.enemies:
		if not z.has_meta("alpha_state") or not z.get_meta("alpha_state").has("sig"):continue
		var s=z.get_meta("alpha_state").sig
		for b in s.blows:
			# Only while it still leaves time to step back.
			if b.has("pop") and not b.done and b.t-s.now>.6 and b.t-s.now<b.w-.35 and near.call(b.p):b.t=s.now+.6

func fallen(g,z):
	var who=g.attack_id(z)
	for t in things.duplicate():
		if t.boss==who:
			if t.k=="cloud":t.life=minf(t.life,.7)
			else:burst(g,null,t,false)

func pack():
	return things.map(func(t):
		var row=t.duplicate(true)
		for key in ["node","mark","rim","clock"]:row.erase(key)
		return row)

func restore(g,data):
	clear()
	for row in data:things.append(row.duplicate(true))

func clear():
	for t in things.duplicate():remove(t)

# ---- Props that fly or stand -----------------------------------------------
func carry(g,z,b,m,i,left):
	var key=b.get("prop","")
	if key=="" and not b.has("rise") and not b.has("root") and not b.has("strand"):return
	if b.has("rise"):
		# The ground lifts before the pillar breaks through.
		if left<.5 and g.pyro.rng.randf()<.4:g.particle(g.surface(b.p+Vector2.from_angle(left*40.)*.5,.05),Vector3(0,2.2,0),.1,"cfeaf5" if b.leave=="ice" else "95504a",.4,true)
		return
	if b.has("strand") or b.has("root"):
		var u=smoothstep(b.w,b.run,left)
		if left<b.run and b.has("root"):return
		if not is_instance_valid(m.props.get(i)):m.props[i]=node(g,"root" if b.has("root") else "strand")
		var from=g.surface(b.from,.1 if b.has("root") else .9)
		var to=g.surface(b.from.lerp(b.to,maxf(.05,u)),.12 if b.has("root") else .8)
		var way=to-from
		m.props[i].transform=Transform3D(Basis(Quaternion(Vector3.UP,way.normalized()))*Basis.from_scale(Vector3(1.,way.length(),1.)),from)
		return
	var n=m.props.get(i)
	if b.k=="lane":
		if left>b.run+.35:return
		if not is_instance_valid(n):
			n=node(g,key)
			m.props[i]=n
		var ratio=smoothstep(.65,1.,1.-maxf(0.,left)/(b.run/.35))
		var way=b.from.direction_to(b.to)
		n.position=g.surface(b.from.lerp(b.to,ratio),Props.HIGH.get(key,.1))
		n.rotation=Vector3(0,atan2(way.x,way.y),0)
		if key=="cleaver":n.rotation=Vector3(0,b.t*3.+left*26.,0)
		elif key=="crawler":
			n.position.y+=.12*absf(sin(left*24.))
			n.rotation.z=.14*sin(left*24.)
		elif key=="rib":n.rotation.x=left*14.
		elif key in ["shade","image"]:n.position.y+=.08*sin(left*20.)
		return
	if b.has("stand"):
		if not is_instance_valid(n):
			n=node(g,key)
			m.props[i]=n
		n.position=g.surface(b.p,-.7+.7*smoothstep(b.w,b.w-.4,left))
		# The last half second it shakes.
		n.rotation=Vector3(.12*sin(left*60.),b.p.x,0)*float(left<.6)+Vector3(0,b.p.x,0)*float(left>=.6)
		return
	var flight=.6
	if left>flight:return
	if not is_instance_valid(n):
		n=node(g,key)
		m.props[i]=n
	var u=clampf(1.-left/flight,0.,1.)
	if b.has("sky"):n.position=g.surface(b.p,left*17.+.3)
	else:
		var from=z.position+Vector3.UP*1.9
		n.position=from.lerp(g.surface(b.p,.3),u)+Vector3.UP*sin(PI*u)*2.1
	n.rotation=Vector3(u*8.,b.p.x+u*3.,u*5.)

func node(g,key):
	var n=MeshInstance3D.new()
	n.mesh=Props.mesh(key)
	if key in ["shade","image","strand","root"]:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(n)
	return n

# A rib that flies home takes its pillar along and mends the shell.
func take(g,z,b):
	var moves=g.op.threat.alpha.moves
	for w in moves.wrecks.duplicate():
		if w.p.distance_to(b.need[0])<.2:
			moves.lift(g,w)
			z.shield=minf(170.,z.shield+18.)
			blow(g,b.from,"bone",.6,true)

# A body stands up again where it fell, unless it is burning.
func wake(g,p):
	if g.fx_field.fires.any(func(f):return f[0].distance_to(p)<1.4) or p.distance_to(g.flat(g.player))<1.:
		blow(g,p,"fire",.5,false)
		return
	blow(g,p,"earth",.6,true)
	if g.op.s.boss_adds<=0:return
	for z in g.fallen.duplicate():
		if is_instance_valid(z) and z.visible and g.flat(z).distance_to(p)<.6 and z.kind!=7:
			z.visible=false
			break
	if g.op.threat.spawn(g,p,0,false,[0,2,7][int(absf(p.x*3.))%3],-1,"boss"):
		g.op.s.boss_adds-=1
		g.enemies.back().set_meta("haste",3.)
		g.sound.warning("voice_mutant",p-g.flat(g.player),-10.,.8)

# ---- What the blow looks like ----------------------------------------------
const SOUND={"earth":"crush","metal":"metal","bone":"gore_bone","boom":"boom","fire":"flame","shock":"shock","ice":"crack_ice","acid":"splat","blood":"gore_tear","flesh":"squish","claw":"gore_tear","dark":"pw_ghost","air":"howl"}
func noise(g,p,fx,db):
	var at=p-g.flat(g.player)
	g.sound.warning(SOUND[fx],at,db)
	if fx in ["earth","metal","bone"]:g.sound.warning("thud",at,db-3.,.7)

func puff(g,p):
	for j in 6:g.pyro.emit(g.Pyro.DUST,g.surface(p+Vector2.from_angle(j)*.3,.4+.2*j),g.world(Vector2.from_angle(j*1.1)*1.4,.7),1.,.55,.02,.6)
	g.sound.warning("dash",p-g.flat(g.player),-10.,.7)

const TONES={"earth":["433d42","796e67","755035"],"metal":["677068","454a4c","9a8f7e"],"bone":["d7be91","a58a63","e9dfc6"],"boom":["433d42","2b211d","755035"],"fire":["2b211d","ff8a23","ffb347"],
	"shock":["a5f3ff","74dbff","e8fbff"],"ice":["cfeaf5","7fb0cd","ffffff"],"acid":["b6dc48","73851c","d8ea7a"],"blood":["6b1813","4d1512","8a2a2c"],"flesh":["95504a","6d3b33","b8ce5a"],"claw":["6b1813","796e67","e9dfc6"],"dark":["211d2c","3b3352","6d5fa0"],"air":["b8ab98","8d8579","d9ccb0"]}
func blow(g,p,fx,r,solid):
	var tone=TONES[fx]
	if fx in ["blood","flesh"] and not g.blood:tone=["4d392f","6b5a4c","8d7a62"]
	var low=g.reduced
	var wide=clampf(r,.4,2.)
	if fx=="boom":
		g.burst(p,clampf(r*.62,.45,.85),not solid)
		g.arena.terrain.impact(p,clampf(r*.5,.3,.8))
		return
	if fx=="fire":
		for j in (3 if low else 6):g.pyro.emit(g.Pyro.TONGUE,g.surface(p+Vector2.from_angle(j*2.4)*.3*wide,.3),g.world(Vector2.from_angle(j*2.4)*1.4*wide,1.5),1.5*wide,.6,.95,.9)
		g.pyro.emit(g.Pyro.SMOKE,g.surface(p,.6),Vector3(-.5,1.6,.1),1.5*wide,1.3,.6,.5)
	elif fx!="shock":
		for j in (2 if low else 4):g.pyro.emit(g.Pyro.DUST,g.surface(p+Vector2.from_angle(j*1.7)*.3*wide,.2),g.world(Vector2.from_angle(j*1.7+p.x)*1.9*wide,.9),1.25*wide,.8,.04,.65)
	if fx=="shock" and solid:
		for j in 3:Breeds.zap(g,g.surface(p,.3),g.surface(p+Vector2.from_angle(j*2.1+p.x)*1.5*wide,.1))
	for j in (4 if low else 9):
		var way=Vector2.from_angle(j*2.4+p.y)
		g.particle(g.surface(p+way*.2,.25),g.world(way*(1.6+.5*(j%4))*wide,2.2+.6*(j%3)),.07+.03*(j%3),tone[j%3],.7,true)
	if solid:
		if fx in ["earth","metal","bone","ice","claw","flesh"]:
			g.arena.terrain.impact(p,clampf(r*.34,.2,.55))
			for j in (1 if low else 3):
				g.arena.wreckage.fragment(g,g.surface(p,.3),Vector2.from_angle(j*2.1+p.x)*(1.3+.6*j),2.4+.4*j,4 if fx=="ice" else 0,tone[j%3],.36+.12*(j%2),0.)
	if fx=="blood" and g.blood or fx=="acid":g.stain(p,.55*wide,"4d1512" if fx=="blood" else "6d7f2c",9.)
	elif fx=="ice":g.stain(p,.8*wide,"cfe6ee",8.)

# One step of something that runs along a lane.
func trace(g,b,u,k,fx):
	var p=b.from.lerp(b.to,clampf(u,0.,1.))
	var side=b.from.direction_to(b.to).orthogonal()*(1. if k%2 else -1.)
	var tone=TONES[fx]
	if fx in ["blood","flesh"] and not g.blood:tone=["4d392f","6b5a4c","8d7a62"]
	match fx:
		"fire":
			for j in 2:g.pyro.emit(g.Pyro.TONGUE,g.surface(p+side*.3*(j*2-1),.25),Vector3(0,1.3,0),1.1,.55,.9,.9)
		"shock":Breeds.zap(g,g.surface(p,.9),g.surface(p+side*.8,.1))
		"dark","air":g.pyro.emit(g.Pyro.DUST,g.surface(p,.6),g.world(side*.7,.5),.9,.5,.0,.5)
		_:
			g.pyro.emit(g.Pyro.DUST,g.surface(p,.25),g.world(side*.8,1.3),.95,.7,.04,.65)
			for j in (1 if g.reduced else 3):g.particle(g.surface(p,.2),g.world(side*(1.1+.5*j),2.+.5*j),.08+.02*j,tone[(j+k)%3],.6,true)
			if fx in ["earth","bone","metal"] and k%2==0:
				g.arena.terrain.impact(p,.26)
				if not g.reduced:g.arena.wreckage.fragment(g,g.surface(p,.25),side*1.2,2.3,0,tone[k%3],.32,0.)
	if b.has("lash"):g.beam(g.surface(b.from,1.4),g.surface(p,.5),.05,"8a1f26" if g.blood else "8d7a62",.1)
	if b.has("oil") and k%2==0:g.stain(p,.5,"1d1a18",10.)

# ---- How the body tells it -------------------------------------------------
func pose(z,a):
	var s=a.sig
	var next=null
	var past=9.
	for b in s.blows:
		if b.k=="grave":continue
		if b.done:past=minf(past,s.now-b.t)
		elif next==null or b.t<next.t:next=b
	var u=0.
	if next!=null:
		var at=next.t-(next.run*.75 if next.k=="lane" else 0.)-s.now
		u=clampf(1.-at/minf(next.w,1.25),0.,1.)
	var draw=smoothstep(0.,.5,u)*(1.-smoothstep(.84,1.,u))
	var go=maxf(smoothstep(.84,1.,u),exp(-maxf(0.,past)*7.) if past<.7 else 0.)
	var odd=1. if s.blows.filter(func(b):return b.done).size()%2 else -1.
	var t=z.torso
	var l=z.arms[0]
	var r=z.arms[1]
	match Acts.ROW[s.key][Acts.POSE]:
		"smash":
			t.rotation.x+=-.42*draw+.72*go
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,-2.9*draw-.7*go,maxf(draw,go))
		"shove":
			t.rotation.x+=.55*draw+.25*go
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,.7*draw-1.6*go,maxf(draw,go))
			z.pivot.position.y-=.16*draw
		"throw":
			t.rotation.y+=.65*draw-.6*go
			t.rotation.x+=-.2*draw+.4*go
			r.rotation.x=lerpf(r.rotation.x,-2.6*draw-1.1*go,maxf(draw,go))
			l.rotation.x-=.5*draw
		"fall":
			# Up on its toes, then all of it comes down and stays down.
			var down=smoothstep(.86,1.,u) if s.blows and not s.blows[0].done else 1.
			t.rotation.x-=.3*draw*(1.-down)
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,-2.7,maxf(draw,down))
			z.pivot.rotation.x=1.38*down
			z.pivot.position.y+=.24*down
			if down>=1.:z.pivot.rotation.z=.16*sin(s.now*5.)*draw
		"pull":
			t.rotation.x+=.35*draw-.5*go
			for arm in z.arms:
				arm.rotation.x=lerpf(arm.rotation.x,-1.5*draw-.2*go,maxf(draw,go))
				arm.rotation.z*=1.+draw
		"clap":
			t.rotation.x+=-.22*draw+.4*go
			l.rotation.z-=1.15*draw
			r.rotation.z+=1.15*draw
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,-1.45,maxf(draw,go))
			t.rotation.y+=.5*odd*draw
		"run":
			t.rotation.x+=.35*draw+.6*go
			for i in 2:z.arms[i].rotation.x=lerpf(z.arms[i].rotation.x,.8+.35*sin(s.now*14.+i*PI),maxf(draw,go))
			z.pivot.position.y-=.14*draw
		"sky":
			t.rotation.x-=.4*maxf(draw,.4)
			for arm in z.arms:arm.rotation.x=-2.7+.1*sin(s.now*40.)+.9*go
		"roar","gape":
			t.rotation.x+=-.45*draw+.5*go+.03*sin(s.now*45.)*draw
			z.head.rotation.x-=.35*draw
			l.rotation.z-=.7*draw
			r.rotation.z+=.7*draw
			if s.key=="inhale":z.pivot.scale=Vector3(1.+.12*draw,1.+.05*draw,1.+.12*draw)
		"birth":
			t.rotation.x+=.6*draw-.5*go
			z.pivot.position.y-=.24*draw
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,-.6,draw)
		"whip":
			t.rotation.y+=(.95*draw-1.05*go)*odd
			t.rotation.x+=.25*go
			var arm=z.arms[int(odd>0.)]
			arm.rotation.x=lerpf(arm.rotation.x,-2.1*draw-1.3*go,maxf(draw,go))
		"point":
			r.rotation.x=lerpf(r.rotation.x,-1.62,maxf(draw,go))
			t.rotation.y-=.25*maxf(draw,go)
			t.rotation.x-=.14*draw
		"dig":
			t.rotation.x+=.8*draw
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,-.9+.9*sin(s.now*22.),draw)
			if s.step>0 or u>.7:z.pivot.scale.y=.06
			if next!=null and next.has("hop") and next.t-s.now<.42:z.pivot.scale.y=1.
		"hug":
			t.rotation.x+=.3*draw-.3*go
			l.rotation.z+=.5*draw-.9*go
			r.rotation.z-=.5*draw-.9*go
			for arm in z.arms:arm.rotation.x=lerpf(arm.rotation.x,-1.3,draw)
	if next!=null and next.has("air") and next.t-s.now<.42:
		z.pivot.position.y+=next.air
		t.rotation.x+=.3
	if s.has("tied"):
		r.rotation.x=-1.6
		t.rotation.x-=.25+.05*sin(s.now*30.)
