extends RefCounted
# What the combinations look like. One batch of drawn shapes, one batch per
# solid thing, puddles on the ground. No rings anywhere.
# Element = matter: flame licks, jagged lightning, crystals, drops.
# Shape = figure: bounce is a high arch, spread runs from body to body, pierce
# is one long line, burst is a crown around a middle, split is a fan.
const TINT=["ff7a1e","5a7cff","9fe8ff","b8f000"]
const HOT=["fff0b8","f0f2ff","ffffff","f4ffb0"]
const VOICE=["el_shot_fire","el_shot_shock","el_shot_ice","el_shot_acid"]
const Geo=preload("res://old/geometry.gd")
const Dress=preload("res://old/gun_dress.gd")
const Arsenal=preload("res://old/arsenal.gd")
const Smith=preload("res://old/smith.gd")
const CAP=640
const ITEMS=300
enum { TRACE=1, IMPACT=2, BOLT=3, SHARD=5, DROP=6, TONGUE=7, STRAND=8 }
enum { FIRE, SHOCK, ICE, ACID }
var mm
var node
var items=[]
var n=0
var clock=0.
var low=false
var rng=RandomNumberGenerator.new()
var flyers={}
var fitted=[]
var hung
var below
var lid
var gaze
var beating=false
static var soil=[]

func reset():
	items.clear()
	if is_instance_valid(node):node.queue_free()
	node=null
	for f in flyers.values():
		if is_instance_valid(f.get_meta("node")):f.get_meta("node").queue_free()
	flyers.clear()
	if is_instance_valid(hung):hung.queue_free()
	hung=null
	fitted=[]

func start(g):
	low=g.reduced
	node=MultiMeshInstance3D.new()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb=AABB(Vector3(-900,-50,-900),Vector3(1800,100,1800))
	g.level.add_child(node)
	var material=ShaderMaterial.new()
	material.shader=preload("res://old/combo_shape.gdshader")
	material.render_priority=3
	mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.mesh.material=material
	mm.instance_count=CAP
	mm.visible_instance_count=0
	node.multimesh=mm

func ribbon(kind,a,b,width,color,life,strength=1.,speed=Vector3.ZERO,delay=0.):
	if a.distance_squared_to(b)<.0001:return
	if items.size()>(140 if low else ITEMS):items.pop_front()
	items.append([kind,a,b,width,Color(color),life,strength,speed,-delay,rng.randf()])

func dot(at,r,color,life,delay=0.):
	ribbon(IMPACT,at-Vector3.RIGHT*r,at+Vector3.RIGHT*r,r*2.,color,life,1.,Vector3.ZERO,delay)

func put(eye,kind,a,b,width,color,t,strength,seed_value):
	if n>=CAP:return
	var axis=b-a
	var across=eye.cross(axis).normalized()
	if across.length_squared()<.01:return
	mm.set_instance_transform(n,Transform3D(Basis(axis,across*width,axis.normalized().cross(across)),(a+b)*.5))
	mm.set_instance_color(n,color)
	mm.set_instance_custom_data(n,Color(t,kind,seed_value,strength))
	n+=1

# The more is on screen, the less each new effect adds.
func share():return .4 if items.size()>130 else (.65 if items.size()>70 else 1.)

# ---------------------------------------------------------------- one-off effects
func fireball(g,p,size,sup):
	g.pyro.burst(g,p,size,true)
	var at=g.surface(p,.8)
	g.pyro.glint(at,"ff8f38",5.5+6.*size,5.5,.42)
	dot(at,3.*size,"fff1c4" if sup else "ffb14a",.14)
	for i in (5 if g.reduced else int(11*share())):
		var v=Vector3(rng.randf_range(-1,1),rng.randf_range(.2,1.3),rng.randf_range(-1,1))*rng.randf_range(5.,9.)*sqrt(size)
		ribbon(TRACE,at,at+v*.09,.16,"ffd27a" if i%2 else TINT[0],rng.randf_range(.25,.5),1.,v)
	# Licks thrown out along the ground, they outlive the ball.
	for i in (3 if g.reduced else int(7*share()*clampf(size*2.,.4,1.))):
		var d=Vector2.from_angle(TAU*i/7.+rng.randf()*.6)*size*rng.randf_range(2.2,3.6)
		flare(g,p+d,rng.randf_range(.8,1.3)*sqrt(size)*1.3,.12+rng.randf()*.2,rng.randf_range(.5,.9))
	if sup:dot(at,4.5*size,"ffffff",.09)

# One standing flame.
func flare(g,p,tall,delay=0.,life=.6):
	var at=g.surface(p,.04)
	ribbon(TONGUE,at,at+Vector3(-.18,1.,.05)*tall,tall*.62,TINT[0],life,1.,Vector3.ZERO,delay)

# One standing crystal, leaning the way it was driven.
func spike(g,p,lean,tall,delay=0.,life=.8,sup=false):
	var at=g.surface(p,-.06)
	ribbon(SHARD,at,at+(Vector3.UP+g.world(lean)).normalized()*tall,tall*.34,"ffffff" if sup else TINT[2],life,1.,Vector3.ZERO,delay)

# The widths combo.gd gives a bolt that jumps through a pack.
const STORM=[.95,1.25]
func bolt(g,a,b,width,sup,life=.34):
	var from=g.surface(a,1.15)
	var to=g.surface(b,1.05)
	strike(from,to,width,sup,life)
	g.pyro.glint(to,"7f9bff",4.2,4.*width,.18)
	if width in STORM:
		# The pack is one web: a second strand, and sparks run into the ground.
		strike(from,to,.55,sup,life*1.5,.55)
		for i in (1 if g.reduced else 3):
			var d=Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.5,.95)
			ribbon(BOLT,to,g.surface(b+d,.05),.5,TINT[1],life*1.4)
	dot(to,.45*width,HOT[1],.12)

func strike(from,to,width,sup,life,sag=.32):
	var span=from.distance_to(to)
	var parts=clampi(int(span/1.7),1,4)
	var last=from
	var side=(to-from).cross(Vector3.UP).normalized()
	for i in range(1,parts+1):
		var q=from.lerp(to,i/float(parts))
		if i<parts:q+=side*rng.randf_range(-sag,sag)*1.2+Vector3.UP*rng.randf_range(-.2,sag)
		ribbon(BOLT,last,q,(.78 if sup else .6)*width,TINT[1],life)
		last=q

func orb(g,p,r,sup):
	var at=g.surface(p,1.)
	g.pyro.glint(at,"7f9bff",4.+2.4*r,8.,.36)
	dot(at,r*1.1,"ffffff",.07)
	dot(at,r*.7,TINT[1],.3)
	# Sparks fall out of the crown and skip over the ground.
	for i in (4 if g.reduced else int(14*share())):
		var v=Vector3(rng.randf_range(-1,1),rng.randf_range(.3,1.2),rng.randf_range(-1,1)).normalized()*rng.randf_range(5.,11.)
		ribbon(TRACE,at,at+v*.045,.1,HOT[1] if i%2 else "9db2ff",rng.randf_range(.18,.42),1.,v)
	for i in (6 if g.reduced else 10):
		var d=Vector2.from_angle(TAU*i/10.+rng.randf()*.4)
		strike(at+g.world(d*.2),g.surface(p+d*r*rng.randf_range(.75,1.1),rng.randf_range(.1,1.3)),.95,sup,rng.randf_range(.26,.5))

func shards(g,p,r,sup=false):
	var at=g.surface(p,.75)
	dot(at,.5*r,"dff7ff",.16)
	if r>1.:
		g.pyro.glint(at,"bfeaff",3.5+2.*r,4.5,.4)
		mist(g,p,r,"d9f2fa",.5)
	var n=4 if g.reduced else int((6+r*3)*share())
	for i in n:
		var v=Vector3(rng.randf_range(-1,1),rng.randf_range(.1,1.1),rng.randf_range(-1,1)).normalized()*rng.randf_range(2.8,6.2)*sqrt(r)
		ribbon(SHARD,at,at+v.normalized()*rng.randf_range(.3,.62)*sqrt(r),.17*sqrt(r),"ffffff" if sup else TINT[2],rng.randf_range(.36,.62),1.,v)
		if i%2:g.particle(at,v*.8,rng.randf_range(.05,.11),"dff5fb" if i%4==1 else "9fd6ea",.7,true)
	# A big one plants a crown of crystals, all pointing away from the middle.
	if r>1.6:
		for i in (6 if g.reduced else 11):
			var d=Vector2.from_angle(TAU*i/11.+rng.randf()*.4)
			spike(g,p+d*r*rng.randf_range(.4,.75),d*1.1,rng.randf_range(.8,1.4)*sqrt(r)*.8,.03+rng.randf()*.06,rng.randf_range(.8,1.2),sup)

# A cloud that rolls out low and stays a moment.
func mist(g,p,r,tint,alpha):
	for i in (3 if g.reduced else int(9*share())):
		var d=Vector2.from_angle(TAU*i/9.+rng.randf()*.5)
		g.air.puff(g.surface(p+d*r*.25,.3),g.world(d*rng.randf_range(1.6,3.4)*sqrt(r),rng.randf_range(.1,.5)),g.air.STEAM,.5,rng.randf_range(1.1,1.9)*sqrt(r)*.8,rng.randf_range(.7,1.3),Color(tint),alpha,2.6,.05,.5)

func splash(g,p,r):
	var at=g.surface(p,.6)
	if r>1.:
		g.pyro.glint(at,"b9f23a",3.5+2.*r,4.2,.55)
		mist(g,p,r,"8fb81c",.62)
		# The sheet of liquid thrown up by the hit, before it breaks into drops.
		for i in (5 if g.reduced else int(12*share())):
			var d=Vector2.from_angle(TAU*i/12.+rng.randf()*.3)
			var v=g.world(d*rng.randf_range(3.,5.)*sqrt(r),rng.randf_range(3.6,6.4))
			ribbon(DROP,at,at+v*.13,.34*sqrt(r),TINT[3] if i%3 else HOT[3],rng.randf_range(.34,.6),1.,v)
	for i in (5 if g.reduced else int((7+r*5)*share())):
		var d=Vector2.from_angle(TAU*i/(7.+r*5.)+rng.randf()*.5)
		var v=g.world(d*rng.randf_range(.8,1.9)*maxf(.8,r),rng.randf_range(2.2,4.4))
		drop(at,v,rng.randf_range(.2,.4)*clampf(sqrt(r),.7,1.4),rng.randf_range(.45,.75))

func drop(at,v,size,life,delay=0.):
	ribbon(DROP,at-v.normalized()*size*.8,at+v.normalized()*size*.6,size*.72,TINT[3],life,1.,v,delay)

func drip(g,a,b):arch(g,3,a,b,1.1,false,.02)

# A jump from body to body: a high arch, drawn in the matter of its element.
func arch(g,e,a,b,high,sup,beat=0.):
	var from=g.surface(a,1.)
	var to=g.surface(b,1.)
	var parts=clampi(int(from.distance_to(to)*(1.1 if e==1 else 2.2)),3,5 if e==1 or g.reduced else 9)
	var last=from
	for i in range(1,parts+1):
		var k=i/float(parts)
		var q=from.lerp(to,k)+Vector3.UP*sin(PI*k)*high
		var wait=i*beat
		var life=.5+.12*k
		match e:
			0:
				ribbon(TRACE,last,q,.34,TINT[0],life,.9,Vector3.ZERO,wait)
				if i<parts:ribbon(TONGUE,q-Vector3.UP*.1,q+Vector3(-.12,.62,0),.4,TINT[0],life,1.,Vector3.ZERO,wait)
			1:ribbon(BOLT,last,q,.62 if sup else .5,TINT[1],life,1.,Vector3.ZERO,wait)
			2:ribbon(SHARD,last,last.lerp(q,1.25),.3,"ffffff" if sup else TINT[2],life,1.,Vector3.ZERO,wait)
			3:ribbon(DROP,last,q,.34 if i%2 else .22,TINT[3],life,1.,Vector3(0,-.5,0),wait)
		last=q
	# Where it pushed off.
	dot(from,.5,HOT[e],.16)

func lick(g,a,b,sup):
	# Fire runs over the ground from one body to the next.
	var n=4 if g.reduced else clampi(int(a.distance_to(b)*2.6),4,9)
	var side=a.direction_to(b).orthogonal()
	g.pyro.glint(g.surface((a+b)*.5,.8),"ff8f38",5.,3.2,.5)
	for i in n+1:
		var q=a.lerp(b,i/float(n))+side*sin(i*2.1)*.2
		flare(g,q,rng.randf_range(.75,1.15)*(1.3 if sup else 1.),i*.025,rng.randf_range(.75,1.1))
	for i in 3:
		var q=g.surface(a.lerp(b,i/3.),.7)
		g.pyro.emit(g.Pyro.TONGUE,q,g.world(a.direction_to(b)*1.1)+Vector3.UP*.8,1.3 if sup else 1.,.5,.9,.95,i*.05)

func frost(g,a,b,sup):
	var n=5 if g.reduced else clampi(int(a.distance_to(b)*3.),5,11)
	var side=a.direction_to(b).orthogonal()
	for i in n+1:
		var s=-1. if i%2 else 1.
		spike(g,a.lerp(b,i/float(n))+side*s*rng.randf_range(.05,.25),side*s*.5+a.direction_to(b)*.3,rng.randf_range(.55,1.15),i*.022,rng.randf_range(.8,1.15),sup)

func steam(g,p,r):
	for i in (10 if g.reduced else 20):
		var d=Vector2.from_angle(TAU*i/20.+rng.randf()*.3)
		var v=g.world(d*r*rng.randf_range(.5,1.1),rng.randf_range(.5,1.6))
		g.op.elements.vapor.puff(g,g.surface(p+d*.3,.6),v,rng.randf_range(1.6,2.8),rng.randf_range(.8,1.4),"f2f5f3",.75)

func grind(g,p,d,el):
	var at=g.surface(p,1.05)
	for i in 12:
		var v=g.world(d.orthogonal()*rng.randf_range(-3.,7.)+d*rng.randf_range(-1.,3.),rng.randf_range(.5,4.))
		ribbon(TRACE,at,at+v*.08,.14,TINT[el[0][0]] if el and i%2 else "ffc56b",rng.randf_range(.16,.32),1.,v)
	dot(at,.5,"ffd9a0",.08)

func cone(g,p,d,r,color):
	var at=g.surface(p,1.15)
	dot(at,.8,color,.1)
	for i in 9:
		var v=g.world(d.rotated(lerpf(-.42,.42,i/8.)))
		ribbon(TRACE,at,at+v*r*rng.randf_range(.7,1.1),.24,color,.14)

func torch(g,p,d):
	for i in 7:
		var v=g.world(d.rotated(rng.randf_range(-.4,.4))*rng.randf_range(2.4,4.6),.5)
		g.pyro.emit(g.Pyro.TONGUE,g.surface(p,1.05),v*.55,.75+i*.1,.42,.95,.95)

func bite(g,p,d):
	var at=g.surface(p,1.3)
	for k in [-1.,1.]:for i in 4:
		var x=g.world(d.orthogonal()*(i-1.5)*.19)
		ribbon(TRACE,at+x+Vector3.UP*.75*k,at+x+Vector3.UP*.08*k,.24,"fff2d0",.18)

func status(g,m):
	var z=m.z
	var at=z.position+Vector3.UP*rng.randf_range(.5,1.6)
	var d=Vector3(rng.randf_range(-.4,.4),rng.randf_range(-.3,.3),rng.randf_range(-.4,.4))
	if m.t[1]>MEM:ribbon(BOLT,at-d*1.2,at+d*1.2,.42,TINT[1],.15)
	if m.t[2]>MEM and z.frozen>.2 and not z.has_meta("jolt"):dot(at+d,.2,"ffffff",.16)
	if m.t[3]>MEM:
		# It runs down the body.
		drop(at+d*.7,Vector3(0,-1.1,0),rng.randf_range(.26,.42),.45)
	if m.t[0]>MEM and z.burning>0.:
		if g.reduced or rng.randf()<.5:
			ribbon(TONGUE,at+d*.5-Vector3.UP*.25,at+d*.5+Vector3(-.15,.55,0),.42,TINT[0],.34)
		else:g.pyro.emit(g.Pyro.TONGUE,at-Vector3.UP*.2,Vector3(-.3,.9,.1),.62,.4,.8,.8)
	if m.brittle>0.:
		# Pieces keep breaking off.
		ribbon(SHARD,at+d*.6,at+d*.6+Vector3(d.x,-.3,d.z),.13,"e9ffc4",.4,1.,Vector3(d.x*2.,.6,d.z*2.))
const MEM=2.4

# The six answers, each larger and longer than any plain hit.
#   steps: a flash on the body, then a figure that belongs to this pair only
func event(g,key,p,k,sup):
	g.sound.answer(key)
	var at=g.surface(p,1.)
	var few=.5 if g.reduced else 1.
	match key:
		1:
			# Overload: lightning leaves the fireball in long arms.
			for i in int(8*few):
				var d=Vector2.from_angle(TAU*i/8.+rng.randf()*.4)
				strike(at,g.surface(p+d*rng.randf_range(2.6,3.8)*k,.1),1.15,sup,rng.randf_range(.4,.7),.5)
		2:
			# Steam: hot drops race out ahead of a tall white column.
			for i in int(10*few):
				var v=g.world(Vector2.from_angle(TAU*i/10.)*6.,1.6)
				ribbon(TRACE,at,at+v*.14,.3,"e6f4f6",.4,.9,v)
			for i in int(7*few):g.op.elements.vapor.puff(g,at+Vector3.UP*i*.35,Vector3(0,2.6+i*.3,0),2.4,1.5,"ffffff",.8)
		3:
			# Chemical: a green crown of burning acid.
			for i in int(16*few):
				var d=Vector2.from_angle(TAU*i/16.+rng.randf()*.3)
				drop(at,g.world(d*rng.randf_range(3.,5.4)*k,rng.randf_range(3.,5.5)),rng.randf_range(.45,.75),rng.randf_range(.6,.9))
			for i in int(9*few):
				var d=Vector2.from_angle(TAU*i/9.+rng.randf()*.4)*rng.randf_range(1.4,2.7)*k
				var foot=g.surface(p+d,.04)
				ribbon(TONGUE,foot,foot+g.world(d*.25,1.5),.95,TINT[3],rng.randf_range(.7,1.1),1.,Vector3.ZERO,.08+rng.randf()*.12)
			for i in int(5*few):g.op.elements.vapor.puff(g,at,g.world(Vector2.from_angle(i*1.3)*1.6,1.4),2.,1.3,"b9d63a",.55)
		6:
			# Shatter: the body bursts in long crystals with current inside.
			for i in int(16*few):
				var v=Vector3(rng.randf_range(-1,1),rng.randf_range(.15,1.),rng.randf_range(-1,1)).normalized()*rng.randf_range(4.,8.)
				ribbon(SHARD,at,at+v.normalized()*rng.randf_range(.7,1.2)*k,.3,"ffffff" if i%3==0 else TINT[2],rng.randf_range(.5,.8),1.,v)
			for i in int(5*few):
				var d=Vector2.from_angle(TAU*i/5.+rng.randf())*2.*k
				strike(at,g.surface(p+d,.2),.8,sup,.45)
		7:
			# Live acid: current stands up out of the pool.
			for i in int(8*few):
				var d=Vector2.from_angle(TAU*i/8.+rng.randf()*.4)*rng.randf_range(.6,1.9)*k
				ribbon(BOLT,g.surface(p+d,.05),g.surface(p+d*1.12,rng.randf_range(1.4,2.3)),.75,TINT[1],rng.randf_range(.35,.6),1.,Vector3.ZERO,rng.randf()*.3)
				drop(g.surface(p+d,.2),Vector3(0,rng.randf_range(2.4,4.),0),.42,.7,rng.randf()*.2)
		11:
			# Brittle: armour and skin break off in plates that fall straight down.
			for i in int(18*few):
				var d=Vector2.from_angle(TAU*i/14.+rng.randf()*.4)
				var foot=at+g.world(d*.35,rng.randf_range(-.5,.8))
				ribbon(SHARD,foot,foot+g.world(d*.4,-rng.randf_range(.5,1.)),.42,"c9ee6a" if i%2 else "f4ffd8",rng.randf_range(.65,1.),1.,g.world(d*rng.randf_range(2.2,4.4),rng.randf_range(1.2,3.4)))
			for i in int(6*few):spike(g,p+Vector2.from_angle(TAU*i/6.)*.75,Vector2.from_angle(TAU*i/6.)*.9,rng.randf_range(.7,1.),.05,1.1)
			drop(at,Vector3(0,3.,0),.5,.7)
	dot(at,1.9*k,HOT[key/4],.13)

# ---------------------------------------------------------------- ground
static func dirt():
	if soil:return soil
	for e in 5:
		var m=StandardMaterial3D.new()
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo=true
		m.vertex_color_is_srgb=true
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		m.roughness=[1.,1.,.3,.2,.2][e]
		m.metallic_specular=[.1,.1,.6,.7,.7][e]
		if e>1:
			m.emission_enabled=true
			m.emission=Color(["000000","000000","33525c","6a8a00","2f6f8a"][e])
			m.emission_energy_multiplier=[0.,0.,.5,.8,.8][e]
		soil.append(m)
	return soil

# Rings of one puddle: how far out, colour, opacity. A wet body, a bright lip,
# a dark edge. Fire leaves soot, ice a sheet.
const RINGS=[
	[[.0,"17100d",.85],[.55,"1d130e",.75],[1.,"2a1a12",0.]],
	[[.0,"20303f",.3],[.6,"20303f",.2],[1.,"20303f",0.]],
	[[.0,"8fcfe2",.62],[.72,"d9f6fc",.82],[.9,"ffffff",.9],[1.,"8cc7de",.15]],
	[[.0,"8fb800",.94],[.66,"a8dc00",.95],[.84,"d4ff3c",.96],[.93,"3c4a00",.95],[1.,"2a3400",0.]],
	[[.0,"3f9fae",.92],[.62,"58c4c0",.93],[.84,"c8f45a",.96],[.93,"1f3a52",.95],[1.,"1f3a52",0.]]]

func ground(g,e,a,b,r,sup,mix):
	var rings=RINGS[4 if mix else e]
	var along=a.direction_to(b) if a.distance_to(b)>.05 else Vector2.RIGHT.rotated(rng.randf()*TAU)
	var span=a.distance_to(b)
	var side=along.orthogonal()
	var steps=mini((20 if g.reduced else 36)+int(span*2.),64)
	var s1=rng.randf()*TAU
	var points=PackedVector3Array()
	var colors=PackedColorArray()
	var index=PackedInt32Array()
	var hub=(a+b)*.5
	# Level ground needs one height, not one for every corner.
	var level=g.surface(hub,.055).y
	for q in [a-along*r,b+along*r,hub+side*r,hub-side*r]:
		if absf(g.surface(q,.055).y-level)>.02:
			level=NAN
			break
	patch(g,rings,steps,func(t):
		var d=Vector2(cos(t),sin(t))
		# Round lobes for what flows, corners for ice.
		var w=r*(.86+.16*sin(t*3.+s1)+.1*sin(t*5.+s1*2.))
		if e==2:w=r*(.8+.3*absf(fmod(t*1.6+s1,1.)-.5)+.25*absf(sin(t*4.+s1)))
		var mid=a.lerp(b,.5+.5*clampf(d.x*1.35,-1.,1.))
		if span>1.:
			var f=mid.distance_to(a)
			w*=1.+.3*sin(f*2.3+s1)*sin(f*5.1)
			mid+=side*(.14*sin(f*1.9+s1)+.06*sin(f*5.3))
		return [mid,mid+along*d.x*w+side*d.y*w],hub,points,colors,index,level)
	# Spatter around it.
	if e!=2 and r>.5:
		for i in (2 if g.reduced else int(3+r*2.+span*.5)):
			var turn=rng.randf()*TAU
			var q=a.lerp(b,rng.randf())+Vector2.from_angle(turn)*r*rng.randf_range(1.12,1.5)
			var small=rng.randf_range(.07,.17)*sqrt(r)
			patch(g,rings,7,func(t):return [q,q+Vector2(cos(t),sin(t)*.8).rotated(turn)*small],q,points,colors,index,level)
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=points
	data[Mesh.ARRAY_COLOR]=colors
	data[Mesh.ARRAY_INDEX]=index
	var up=PackedVector3Array()
	up.resize(points.size())
	up.fill(Vector3.UP)
	data[Mesh.ARRAY_NORMAL]=up
	var root=MeshInstance3D.new()
	root.mesh=ArrayMesh.new()
	root.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	root.material_override=dirt()[4 if mix else e]
	root.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(root)
	if e==FIRE and span>1.5:
		# It catches at once along the whole strip, then keep() feeds it.
		var row=clampi(int(span*1.4),3,6 if g.reduced else 14)
		for i in row:
			var q=a.lerp(b,(i+.5)/row)+side*rng.randf_range(-.6,.6)*r
			flare(g,q,rng.randf_range(1.1,1.7),i*.015,rng.randf_range(.7,1.1))
			g.pyro.emit(g.Pyro.TONGUE,g.surface(q,.25),Vector3(-.3,1.,.1),rng.randf_range(.9,1.25),rng.randf_range(.8,1.1),.75,.95,i*.02)
	if e==ICE:
		# Splinters stand along the frozen row. One batch draws them all.
		var spikes=[]
		for i in int((3 if g.reduced else 5)+span*(1.6 if g.reduced else 3.)):
			var lean=side*rng.randf_range(-.7,.7)
			var q=a.lerp(b,rng.randf())+lean*r+along*rng.randf_range(-.3,.3)*r
			var tall=rng.randf_range(.45,1.15)*(1.25 if sup else 1.)
			spikes.append(Transform3D(Basis(Quaternion(Vector3.UP,(Vector3.UP+g.world(lean*.6)).normalized()))*Basis(Vector3.UP,rng.randf()*3.).scaled(Vector3(.8+tall*.4,tall,.8+tall*.4)),g.surface(q,-.03)))
		root.set_meta("spikes",spikes)
		root.set_meta("born",clock)
	return root

func patch(g,rings,steps,edge,hub,points,colors,index,level):
	var first=points.size()
	var n=rings.size()
	var tints=rings.map(func(k):return Color(k[1],k[2]))
	var bumpy=is_nan(level)
	for i in steps:
		var row=edge.call(TAU*i/steps)
		var from=row[0].lerp(hub,.04)
		for k in n:
			var q=from.lerp(row[1],rings[k][0])
			points.append(g.surface(q,.055) if bumpy else Vector3(q.x,level,q.y))
			colors.append(tints[k])
	for i in steps:
		var u=first+i*n
		var v=first+(i+1)%steps*n
		# The middle is a line, not a point, when the patch is long.
		for k in n-1:index.append_array(PackedInt32Array([u+k,u+k+1,v+k+1,u+k,v+k+1,v+k]))

func keep(g,r,dt):
	if r.has("path"):
		r.puff=r.get("puff",0.)-dt
		if r.puff<=0.:
			r.puff=.085
			for i in r.path.size()-1:strike(g.surface(r.path[i],1.1),g.surface(r.path[i+1],1.1),.7,r.sup,.13)
		return
	if is_instance_valid(r.node) and r.left<.7:r.node.transparency=1.-r.left/.7
	r.puff-=dt
	if r.puff>0.:return
	var span=r.a.distance_to(r.b)
	var q=r.a.lerp(r.b,rng.randf())+Vector2.from_angle(rng.randf()*TAU)*r.r*rng.randf()*.7
	match r.e:
		0:
			# A row of flames that walks up and down the strip, so it stays closed.
			r.puff=clampf(.11-.014*span,.03,.11)*(2. if g.reduced else 1.)
			r.step=r.get("step",0)+1
			q=r.a.lerp(r.b,fmod(r.step*.618,1.))+Vector2.from_angle(rng.randf()*TAU)*r.r*rng.randf()*.5
			var tall=(.75 if span<1. else 1.)*(1.25 if r.sup else 1.)*clampf(r.r*1.5,.7,1.2)
			if r.step%3==0:g.pyro.flame(g.surface(q,.16),tall)
			else:flare(g,q,tall*rng.randf_range(.8,1.25),0.,rng.randf_range(.5,.8))
		3:
			r.puff=.09*(2. if g.reduced else 1.)
			if rng.randf()<.2:g.op.elements.vapor.puff(g,g.surface(q,.3),Vector3(-.2,.6,0),1.1+r.r*.4,1.3,"b9cf5a",.3)
			# Bubbles rise and burst.
			drop(g.surface(q,.08),Vector3(0,rng.randf_range(1.2,2.2),0),rng.randf_range(.16,.3),.42)
			if r.mix:
				var foot=g.surface(q,.05)
				ribbon(BOLT,foot,foot+Vector3(rng.randf_range(-.4,.4),rng.randf_range(.8,1.7),rng.randf_range(-.4,.4)),.55,TINT[1],.16)
		2:r.puff=.2

# ---------------------------------------------------------------- things in the air
func flyer(g,kind):
	if flyers.has(kind) and is_instance_valid(flyers[kind].get_meta("node")):return flyers[kind]
	var p=Geo.new()
	match kind:
		21:
			# Saw blade, flat side up.
			p.solid(Vector3.ZERO,Vector3(.56,.035,.56),"c3c8ca",1.,Vector3.ZERO,14)
			p.solid(Vector3(0,.02,0),Vector3(.2,.05,.2),"b4552c",1.,Vector3.ZERO,8)
			for i in 14:
				var a=TAU*i/14.
				p.box(Vector3(cos(a),0,sin(a))*.29,Vector3(.09,.03,.11),"e6eaea",Vector3(0,-a+.6,0))
		16:
			p.rod(Vector3(0,0,-.3),Vector3(0,0,.2),.085,"56623f",1.,9)
			p.rod(Vector3(0,0,.2),Vector3(0,0,.42),.085,"c4472a",.15,9)
			for i in 4:
				var a=TAU*i/4.+.78
				p.box(Vector3(cos(a),sin(a),-1.9)*Vector3(.12,.12,.13),Vector3(.13,.02,.15),"34393a",Vector3(0,0,a))
		20:
			p.rod(Vector3(0,0,-.42),Vector3(0,0,.34),.022,"8b6b45",1.,6)
			p.rod(Vector3(0,0,.32),Vector3(0,0,.55),.06,"d5dadb",.05,5)
			for i in 3:
				var a=TAU*i/3.
				p.box(Vector3(cos(a)*.06,sin(a)*.06,-.36),Vector3(.1,.012,.17),"d94f2f",Vector3(0,0,a))
		"larva":
			for i in 4:p.solid(Vector3(0,.02*sin(i*2.),-.17+.1*i),Vector3(.2-.03*absf(i-1.5),.17-.02*i,.13),["d9c49a","c9a97c"][i%2],.8,Vector3.ZERO,7)
			for s in [-1,1]:p.rod(Vector3(s*.04,0,.2),Vector3(s*.07,.02,.31),.02,"6b2a22",.1,5)
		"spike":
			# Six sided, broken off at a slant, one metre tall.
			p.rod(Vector3(0,-.05,0),Vector3(.02,.62,.01),.105,"a9dcec",.85,6)
			p.rod(Vector3(.02,.62,.01),Vector3(.06,1.,.03),.09,"f4fdff",.05,6)
			p.rod(Vector3(.09,-.05,.05),Vector3(.2,.42,.1),.06,"cfeef7",.05,5)
		"grenade":
			p.solid(Vector3.ZERO,Vector3(.26,.34,.26),"5d6b3c",.75)
			p.box(Vector3(0,.2,0),Vector3(.09,.1,.09),"b8b9ad")
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=p.mesh(Geo.Paint.RIFLE)
	m.instance_count=MANY if kind is String and kind=="spike" else 96
	m.visible_instance_count=0
	var holder=MultiMeshInstance3D.new()
	holder.multimesh=m
	holder.custom_aabb=AABB(Vector3(-900,-50,-900),Vector3(1800,100,1800))
	g.level.add_child(holder)
	m.set_meta("node",holder)
	flyers[kind]=m
	return m

const MANY=200
# What touches a body this frame, and what still lies near the hero.
func listen(g,c,dt):
	if not g.sound.effects:return
	var here=g.flat(g.player)
	for m in c.marks.values():
		if not is_instance_valid(m.z):continue
		for e in 4:if m.t[e]>c.MEMORY-dt*1.5:g.sound.touch(e,g.flat(m.z)-here)
	if c.pools.is_empty():return
	var near=[0.,0.,0.,0.]
	for r in c.pools:
		var q=Geometry2D.get_closest_point_to_segment(here,r.a,r.b)
		near[r.e]=maxf(near[r.e],(1.-smoothstep(2.,13.,q.distance_to(here)))*clampf(r.left,0.,1.)*clampf(.4+r.r*.4,0.,1.))
	g.sound.ground(near)

# Reads the flight of a shot: every jump leaves an arch, every child a trail.
func follow(g,c,s):
	if not s.el:return
	var e=s.el[0][0]
	if s.child:
		var far=s.get_meta("far",0.)
		if s.run<far+.55:return
		s.set_meta("far",s.run)
		var high=1.1 if s.drop<=0. else .3+1.1*sin(PI*clampf(s.age/(s.age+s.drop),.12,1.))
		var at=g.surface(s.p,high)
		var from=s.get_meta("at",g.surface(s.o,1.1))
		s.set_meta("at",at)
		match e:
			FIRE:
				ribbon(TRACE,from,at,.2,TINT[0],.5,.8)
				if fmod(s.run,1.2)<.6 or s.left<.5:ribbon(TONGUE,at-Vector3.UP*.15,at+Vector3(-.15,.85,0),.55,TINT[0],.6)
			ICE:
				ribbon(TRACE,from,at,.3,TINT[2],.45,.9)
				spike(g,s.p,s.d*1.2,.5+.09*s.run,0.,.75)
			ACID:ribbon(DROP,from,at,.3,TINT[3],.5,1.,Vector3(0,-.9,0))
		return
	if s.form!=c.BOUNCE:return
	if not s.has_meta("from"):
		s.set_meta("from",s.o)
		return
	if s.get_meta("from")==s.o:return
	s.set_meta("from",s.o)
	s.set_meta("hopped",true)
	arch(g,e,s.o,s.p+s.d*maxf(.6,s.left-(0. if s.wall else 1.4)),1.9,s.el[0][1],.02)

# The sick are tied to their neighbours by wet strands: that is where it goes next.
func plague(g,c,eye):
	var left=5 if g.reduced else 12
	for id in c.sick:
		var z=c.sick[id][0]
		if not is_instance_valid(z) or z.health<=0:continue
		var a=z.position+Vector3.UP*1.15*z.scale.y
		var links=0
		# Swollen boils that rise and break on the body itself.
		for i in 4:
			var turn=TAU*i/4.+id%7
			var grow=fmod(clock*1.3+i*.27,1.)
			var boil=a+Vector3(cos(turn)*.34,-.3+.22*i,sin(turn)*.34)*z.scale.y
			put(eye,DROP,boil-Vector3.UP*.2*grow,boil+Vector3.UP*.24*grow,.34*grow+.05,Color(TINT[3]),0.,1.,0.)
		for o in g.enemies:
			if o==z or o.health<=0 or links>=3 or left<=0:continue
			var gap=o.position.distance_squared_to(z.position)
			if gap>10. or gap<.2:continue
			links+=1
			left-=1
			var b=o.position+Vector3.UP*.95*o.scale.y
			var last=a
			var sag=.45+.08*sin(clock*3.+links)
			for i in range(1,5):
				var q=a.lerp(b,i/4.)-Vector3.UP*sag*sin(PI*i/4.)
				put(eye,STRAND,last,q,.27,Color(TINT[3]),0.,1.,0.)
				last=q
			var k=fmod(clock*.9+links*.4,1.)
			var bead=a.lerp(b,k)-Vector3.UP*sag*sin(PI*k)
			put(eye,DROP,bead+Vector3.UP*.16,bead-Vector3.UP*.3,.36,Color(TINT[3]),0.,1.,0.)

func draw(g,c,dt):
	clock+=dt
	step=dt
	if not is_instance_valid(node):start(g)
	n=0
	var eye=g.camera.global_basis.z
	var used={}
	for s in c.shots:
		follow(g,c,s)
		if s.run<.05 and not s.back:continue
		var hop=0.
		if s.has_meta("hopped"):hop=1.5*sin(PI*clampf(s.run/maxf(.4,s.run+s.left-1.4),0.,1.))
		var high=s.high+hop
		if s.child and s.drop>0.:high=.3+1.1*sin(PI*clampf(s.age/(s.age+s.drop),.12,1.))
		var at=g.surface(s.p,high)
		var dir=g.world(s.d)
		var e=s.el[0][0] if s.el else -1
		var sup=s.el and s.el[0][1]
		var tint=Color(TINT[e] if e>=0 else "ffc25e")
		var hot=Color(HOT[e] if e>=0 else "fff0c8")
		var solid=s.shell in [15,16,20,21,22,30]
		var tail=minf(maxf(s.run,.12),[1.6,1.,1.9,1.2,1.7][e])*(.55 if s.child else 1.)*(.7 if solid else 1.)
		if s.shell in [10,25]:tail*=1.7
		var wide=(.52 if solid else .34)*s.size*(1.45 if sup else 1.)
		match e:
			ICE:
				# A flying crystal and its cold wake.
				put(eye,TRACE,at-dir*tail,at,wide*1.3,tint,0.,.8,0.)
				if not solid:put(eye,SHARD,at-dir*.55,at+dir*.55*sqrt(s.size),maxf(.2,wide*.9),Color.WHITE if sup else tint,0.,1.,s.o.x)
			ACID:
				put(eye,TRACE,at-dir*tail,at,wide*1.2,tint,0.,.7,0.)
				put(eye,DROP,at-dir*.5*sqrt(s.size),at+dir*.24,maxf(.26,wide*1.25),tint,0.,1.,s.o.x)
			SHOCK:
				put(eye,BOLT,at-dir*maxf(.5,tail),at+dir*.14,wide*1.7,tint,fmod(s.age*3.,.4),1.,s.o.x)
			_:
				put(eye,TRACE,at-dir*tail,at+dir*.14,wide*1.5,tint,0.,1.,s.o.x)
				put(eye,TRACE,at-dir*tail*.55,at+dir*.12,wide*.7,Color.WHITE if sup else hot,0.,1.,0.)
				if e==0:put(eye,TONGUE,at+dir*.25,at-dir*maxf(.6,tail*.75),wide*2.2,tint,.1,1.,s.o.x+floorf(s.age*20.)*.13)
		if e==0 and not g.reduced and rng.randf()<.22:g.pyro.emit(g.Pyro.TONGUE,at,Vector3(0,.5,0)+dir,.55*s.size,.3,.85,.8)
		if e==3 and rng.randf()<.25:drop(at,Vector3(0,-.8,0),.18*s.size+.08,.4)
		if s.shell==16 and rng.randf()<.4:g.pyro.smoke(at-dir*.4,.3*s.size)
		if solid:
			var kind={15:"grenade",30:"grenade",22:20}.get(s.shell,s.shell)
			var m=flyer(g,kind)
			var i=used.get(kind,0)
			if i<96:
				var basis=Basis(Vector3.UP,s.age*26.) if s.shell==21 else Basis.looking_at(-dir,Vector3.UP)
				if s.shell==21:basis=Basis(dir.cross(Vector3.UP).normalized(),.25)*basis
				m.set_instance_transform(i,Transform3D(basis.scaled(Vector3.ONE*maxf(.75,s.size)*1.25),at))
				used[kind]=i+1
	for l in c.lobs:
		var m=flyer(g,"grenade")
		var i=used.get("grenade",0)
		var p=l.a.lerp(l.b,l.t)
		var at=g.surface(p,.25+(1.1 if not l.small else .1)*(1.-l.t)+sin(PI*l.t)*(2.1 if not l.small else 1.1))
		m.set_instance_transform(i,Transform3D(Basis(Vector3(1,.3,.2).normalized(),l.t*9.).scaled(Vector3.ONE*(.8 if l.small else 1.35)),at))
		used["grenade"]=i+1
		if l.slot in [0,1,2,3]:put(eye,IMPACT,at-Vector3.RIGHT*.4,at+Vector3.RIGHT*.4,.8,Color(TINT[l.slot]),0.,1.,floorf(clock*12.)*.37)
	for b in c.broods:
		var m=flyer(g,"larva")
		var i=used.get("larva",0)
		var wave=sin(clock*17.+b.p.x)
		m.set_instance_transform(i,Transform3D(Basis.looking_at(-g.world(b.d),Vector3.UP).scaled(Vector3(1.-.13*wave,1.+.13*wave,1.+.2*wave)),g.surface(b.p,.13+.05*absf(wave))))
		used["larva"]=i+1
	listen(g,c,dt)
	for r in c.pools:
		if r.e!=ICE or not is_instance_valid(r.node):continue
		var m=flyer(g,"spike")
		var grown=clampf((clock-r.node.get_meta("born"))*7.,.05,1.)*clampf(r.left/.4,.05,1.)
		for t in r.node.get_meta("spikes"):
			var i=used.get("spike",0)
			if i>=MANY:break
			m.set_instance_transform(i,t.scaled_local(Vector3(1.,grown,1.)))
			used["spike"]=i+1
	plague(g,c,eye)
	c.secret.art.draw(g,c,eye,dt)
	for k in flyers:flyers[k].visible_instance_count=used.get(k,0)
	for i in range(items.size()-1,-1,-1):
		var it=items[i]
		it[8]+=dt
		if it[8]>=it[5]:
			items.remove_at(i)
			continue
		if it[8]<0.:continue
		var shift=it[7]*it[8]
		if it[7]!=Vector3.ZERO:shift.y-=5.*it[8]*it[8]
		put(eye,it[0],it[1]+shift,it[2]+shift,it[3],it[4],it[8]/it[5],it[6],it[9])
	mm.visible_instance_count=n
	dress(g,c)

# ---------------------------------------------------------------- on the gun
func dress(g,c):
	var a=g.player
	if not is_instance_valid(a.weapon):return
	var bag=g.bag
	var worn=[bag.s.fit.core,bag.s.fit.form,bag.s.fit.grip] if bag.on else [null,null,null]
	# Living pieces are drawn as organs, the rest as machined parts.
	var organs=[]
	var made=[true,true,true]
	for i in 3:
		if worn[i] and bag.ITEMS[worn[i][0]][3]:
			made[i]=false
			var look=bag.ITEMS[worn[i][0]][4]
			if not look in g.parts:organs.append(look)
	var nature=bag.nature()
	var key=[a.weapon.get_instance_id(),g.gun,c.core,c.form,c.under,c.shells.get(g.gun,-1),organs,worn[2][0] if worn[2] else -1,nature,c.secret.shown(c,g)]
	if is_instance_valid(below):below.position.z=(.75 if c.under==6 else .3)*sin(PI*clampf(c.jab,0.,1.))
	if beating and is_instance_valid(hung):breathe(g,c)
	if key==fitted:return
	fitted=key
	if is_instance_valid(hung):hung.queue_free()
	hung=Node3D.new()
	a.weapon.add_child(hung)
	# Fatter than life across the barrel: at play zoom a true part is two pixels.
	hung.scale=Vector3(FAT,FAT,1.)
	below=null
	lid=null
	beating=nature==1
	var hard=Geo.new()
	var lit=Geo.new()
	var end=Arsenal.muzzle(g.gun)
	var small=g.gun in [0,5,27]
	var elements=c.elements(g.gun)
	if organs:Dress.graft(hard,lit,g.gun,organs,1)
	if worn[2] and made[2]:stock(hard,lit,bag.ITEMS[worn[2][0]][1],g.gun)
	if c.core>=0 and made[0]:barrel(hard,lit,c.core,elements[0][1],end,Dress.rim(g.gun,end-.1,.08))
	if c.form>=0 and made[1]:
		var z=.42 if small else lerpf(.42,end,.42)
		form(hard,lit,c.form,z,Dress.rim(g.gun,z,.07),TINT[c.core] if c.core>=0 else "e8c98a")
	if c.shells.has(g.gun):
		# The eaten gun shows as a bulky second receiver on the side.
		var z=.36
		var r=Dress.rim(g.gun,z,.07)
		var tone=g.Arms.TONES[c.shells[g.gun]]
		hard.box(Vector3(-r.x-.05,(r.y+r.z)*.5,z),Vector3(.09,.12,.3),tone)
		hard.rod(Vector3(-r.x-.05,(r.y+r.z)*.5+.03,z+.1),Vector3(-r.x-.05,(r.y+r.z)*.5+.03,maxf(z+.36,end-.06)),.04,"8b959b",1.,8)
		hard.rod(Vector3(-r.x-.05,(r.y+r.z)*.5+.03,maxf(z+.3,end-.12)),Vector3(-r.x-.05,(r.y+r.z)*.5+.03,maxf(z+.38,end-.04)),.054,"23282c",1.,8)
		for i in 3:hard.box(Vector3(-r.x-.1,(r.y+r.z)*.5,z-.09+i*.09),Vector3(.02,.13,.025),"c79a45")
	var glow=Color(TINT[c.core]) if c.core>=0 else Color("ffb347")
	if nature==1:creature(hard,lit,g.gun,end,glow)
	elif nature==-1:machined(hard,lit,g.gun,end,glow)
	join(hung,hard,lit)
	c.secret.art.dress(hung,key[-1],g.gun,end)
	if nature==1:eye_on(g)
	if c.under:
		below=Node3D.new()
		hung.add_child(below)
		hard=Geo.new()
		lit=Geo.new()
		var z=.44 if small else end-.34
		underside(hard,lit,c.under,z,Dress.rim(g.gun,z,.08))
		join(below,hard,lit)

func join(parent,hard,lit):
	if not hard.vertices.is_empty():hard.build(parent,Geo.Paint.RIFLE)
	if lit.vertices.is_empty():return
	var m=lit.build(parent,Geo.Paint.RIFLE)
	m.mesh.surface_set_material(0,Smith.lamp())
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

const FAT=1.45
# Three living parts: flesh has grown over the gun, with veins and a throat.
static func creature(g,lit,gun,end,glow):
	var small=gun in [0,5,27]
	var from=.16 if small else .06
	for i in 6:
		var z=lerpf(from,end-.16,i/5.)
		var r=Dress.rim(gun,z,.07)
		var h=r.y-r.z
		g.solid(Vector3(.012*(i%2*2-1),(r.y+r.z)*.5+h*.12,z),Vector3(r.x*2.+.018,h*.62+.02,(end-from)*.21),["6b3436","7c4642","582a30"][i%3],.72,Vector3(0,0,.3*(i%2)),8)
	for s in [-1,1]:
		var last=null
		for i in 7:
			var z=lerpf(from-.02,end-.1,i/6.)
			var r=Dress.rim(gun,z,.07)
			var p=Vector3(s*(r.x*.6+.03),r.y+.012+.02*sin(i*2.2+s),z)
			if last!=null:lit.rod(last,p,.013,glow.lerp(Color("ff5a4a"),.25),.9,5)
			last=p
	# Teeth around the mouth of the barrel.
	var r=Dress.rim(gun,end-.06,.07)
	for i in 7:
		var a=TAU*i/7.
		var c=Vector3(cos(a)*(r.x+.035),(r.y+r.z)*.5+sin(a)*(r.x+.035),end-.08)
		g.rod(c,c+Vector3(cos(a)*.03,sin(a)*.03,.17),.022,"f1e6c6",.06,5)

# Three plain parts: pale plates, one clean line of light, a square brake.
static func machined(g,lit,gun,end,glow):
	var small=gun in [0,5,27]
	var from=.14 if small else .02
	var mid=lerpf(from,end,.45)
	for s in [-1,1]:
		for i in 3:
			var z=lerpf(from+.08,end-.2,i/2.)
			var r=Dress.rim(gun,z,.07)
			g.box(Vector3(s*(r.x+.014),(r.y+r.z)*.5+.01,z),Vector3(.02,minf(.12,(r.y-r.z)*.8+.03),(end-from)*.24),"dfe4e2")
	var top=Dress.rim(gun,mid,.2)
	g.box(Vector3(0,top.y+.014,mid),Vector3(.05,.024,(end-from)*.72),"eef1ee")
	lit.box(Vector3(0,top.y+.03,mid),Vector3(.018,.01,(end-from)*.66),glow.lerp(Color.WHITE,.45))
	var r=Dress.rim(gun,end-.06,.07)
	g.box(Vector3(0,(r.y+r.z)*.5,end+.01),Vector3(.1,.085,.12),"cfd6d6")
	for i in 2:g.box(Vector3(0,(r.y+r.z)*.5,end-.015+i*.05),Vector3(.108,.05,.018),"262b2f")

# One wet eye on top of the receiver. It follows the aim lazily and blinks.
func eye_on(g):
	var z=.4 if g.gun in [0,5,27] else .47
	var r=Dress.rim(g.gun,z,.1)
	gaze=Node3D.new()
	gaze.position=Vector3(0,r.y+.06,z)
	gaze.scale=Vector3(1.15,1.5,1.35)
	hung.add_child(gaze)
	var hard=Geo.new()
	var lit=Geo.new()
	hard.solid(Vector3(0,-.03,0),Vector3(.17,.08,.2),"6c2436",.8,Vector3.ZERO,9)
	hard.solid(Vector3.ZERO,Vector3(.13,.1,.15),"efe3c4",.8,Vector3.ZERO,10)
	lit.solid(Vector3(0,.036,.012),Vector3(.12,.062,.135),"ffc02e",.7,Vector3.ZERO,9)
	hard.box(Vector3(0,.066,.012),Vector3(.03,.01,.1),"140d08")
	join(gaze,hard,lit)
	lid=Node3D.new()
	gaze.add_child(lid)
	hard=Geo.new()
	hard.solid(Vector3(0,.012,.01),Vector3(.16,.15,.19),"a34650",.8,Vector3.ZERO,9)
	hard.box(Vector3(0,.09,.01),Vector3(.12,.008,.02),"3a1119")
	join(lid,hard,Geo.new())

func breathe(g,_c):
	# Slow at rest, quick when it bites or fires.
	var quick=2.6+4.*clampf(g.shot_time*3.,0.,1.)
	pulse+=quick*step
	var k=sin(pulse)
	hung.scale=Vector3(FAT*(1.+.11*k),FAT*(1.+.14*k),1.)
	if not is_instance_valid(lid):return
	var beat=fmod(clock,3.4)
	lid.visible=beat<.2 or beat>.42 and beat<.56
	gaze.rotation=Vector3(.16*sin(clock*1.7),0.,.3*sin(clock*.9))
	if not g.reduced and rng.randf()<.02:drop(a_mouth(g),Vector3(0,-1.,0),.13,.45)
var pulse=0.
var step=0.
func a_mouth(g):return g.player.weapon.to_global(Vector3(0,-.05,Arsenal.muzzle(g.gun)))

static func barrel(g,lit,e,sup,end,r):
	var y=(r.y+r.z)*.5
	var w=minf(maxf(r.x,(r.y-r.z)*.5)+.012,.068)
	match e:
		0:
			# Heat shroud with glowing slots and a fuel can.
			for i in 4:
				g.rod(Vector3(0,y,end-.24+i*.065),Vector3(0,y,end-.2+i*.065),w+.026,"3d4248",1.,9)
				lit.rod(Vector3(0,y,end-.2+i*.065),Vector3(0,y,end-.176+i*.065),w+.014,"ff8a2b" if i%2 else "ffc05a",1.,9)
			g.rod(Vector3(w+.075,y-.05,end-.46),Vector3(w+.075,y-.05,end-.24),.052,"c23a22",1.,9)
			g.rod(Vector3(w+.075,y-.05,end-.24),Vector3(w+.02,y,end-.16),.017,"b98a45")
		1:
			# Coils with light between them, two horns at the muzzle.
			for i in 4:
				g.rod(Vector3(0,y,end-.32+i*.08),Vector3(0,y,end-.29+i*.08),w+.034,"c79a45",1.,10)
				lit.rod(Vector3(0,y,end-.285+i*.08),Vector3(0,y,end-.25+i*.08),w+.014,"8fd0ff" if not sup else "ffffff",1.,8)
			for k in [-1,1]:
				g.rod(Vector3(k*(w+.03),y+.02,end-.06),Vector3(k*(w+.075),y+.05,end+.1),.018,"d8dee2",.5,6)
				lit.solid(Vector3(k*(w+.078),y+.052,end+.115),Vector3(.045,.045,.045),"d9f4ff",.8)
		2:
			# Frosted jacket grown over with splinters.
			g.rod(Vector3(0,y,end-.3),Vector3(0,y,end-.06),w+.04,"8fb9c6",1.,7)
			for i in 11:
				var a=i*2.4
				var at=Vector3(cos(a)*(w+.03),y+sin(a)*(w+.03),end-.28+.023*i)
				lit.rod(at,at+Vector3(cos(a)*.1,sin(a)*.1,.075),.03,"e6fbff" if i%2 else "9adcf0",.05,5)
		3:
			# A glass tank of acid and a dripping lip.
			lit.rod(Vector3(0,y+w+.07,end-.42),Vector3(0,y+w+.07,end-.16),.058,"9fd022" if not sup else "d6ff52",1.,10)
			for z in [end-.43,end-.29,end-.15]:g.rod(Vector3(0,y+w+.07,z-.014),Vector3(0,y+w+.07,z+.014),.068,"444b3c",1.,10)
			g.rod(Vector3(0,y+w+.05,end-.15),Vector3(0,y+.02,end-.03),.022,"6b7259")
			g.rod(Vector3(0,y,end-.1),Vector3(0,y,end-.02),w+.035,"59614a",1.15,9)
			for i in 3:lit.solid(Vector3((i-1)*.04,y-w-.05-.02*(i%2),end-.04),Vector3(.026,.07,.026),"b8ea2c",.3)

static func form(g,lit,f,z,r,tint):
	var top=r.y
	match f:
		0:
			# Spring
			for i in 9:
				var a=i*1.3
				var b=(i+1)*1.3
				g.rod(Vector3(cos(a)*.05,top+.065+sin(a)*.05,z-.14+i*.032),Vector3(cos(b)*.05,top+.065+sin(b)*.05,z-.108+i*.032),.013,"d9d2bd",1.,5)
		1:
			# Dish with prongs
			g.rod(Vector3(0,top,z),Vector3(0,top+.09,z),.02,"5b6166")
			for i in 5:
				var a=lerpf(-1.1,1.1,i/4.)
				g.rod(Vector3(0,top+.09,z),Vector3(sin(a)*.17,top+.09+cos(a)*.1,z+.05),.014,"c3b48c",.7,5)
				lit.solid(Vector3(sin(a)*.175,top+.09+cos(a)*.105,z+.055),Vector3(.036,.036,.036),tint,.8)
		2:
			# Long needle over the barrel
			g.rod(Vector3(0,top+.045,z-.15),Vector3(0,top+.045,z+.2),.026,"9aa3a8",1.,6)
			g.rod(Vector3(0,top+.045,z+.2),Vector3(0,top+.045,z+.44),.026,"dfe5e6",.05,6)
			lit.box(Vector3(0,top+.075,z),Vector3(.014,.01,.24),tint)
		3:
			# Swollen drum
			g.solid(Vector3(0,top+.08,z),Vector3(.15,.14,.19),"6d757b",.85)
			for i in 4:
				var a=TAU*i/4.+.4
				lit.solid(Vector3(cos(a)*.08,top+.09+sin(a)*.05,z+.07),Vector3(.04,.05,.05),tint,.6)
		4:
			# Three short pipes
			for i in 3:
				var x=(i-1)
				g.rod(Vector3(x*.035,top+.045,z-.1),Vector3(x*.1,top+.06,z+.17),.025,"7d858a",1.2,7)
				lit.rod(Vector3(x*.1,top+.06,z+.17),Vector3(x*.103,top+.061,z+.18),.02,tint,1.,7)

# Ordinary grips: a long box, a plate, a scope, a silencer.
static func stock(g,lit,kind,gun):
	var end=Arsenal.muzzle(gun)
	var small=gun in [0,5,27]
	var z=.36 if small else .3
	var r=Dress.rim(gun,z,.07)
	match kind:
		"mag":
			g.box(Vector3(.0,r.z-.14,z),Vector3(.065,.3,.12),"3f474d",Vector3(-.22,0,0))
			for i in 3:g.box(Vector3(.0,r.z-.07-.08*i,z+.01+.018*i),Vector3(.075,.018,.13),"c9a24a",Vector3(-.22,0,0))
		"plate":
			for s in [-1,1]:
				g.box(Vector3(s*(r.x+.05),(r.y+r.z)*.5+.03,z+.12),Vector3(.022,.24,.3),"7f93a3",Vector3(0,s*.12,s*-.1))
				for k in [-.09,.09]:g.rod(Vector3(s*(r.x+.06),(r.y+r.z)*.5+.09,z+.12+k),Vector3(s*(r.x+.075),(r.y+r.z)*.5+.09,z+.12+k),.018,"dfe5e8",1.,6)
		"scope":
			g.rod(Vector3(0,r.y+.075,z-.13),Vector3(0,r.y+.075,z+.16),.036,"2c3338",1.,9)
			g.rod(Vector3(0,r.y+.075,z+.16),Vector3(0,r.y+.075,z+.22),.036,"2c3338",1.45,9)
			for k in [-.06,.09]:g.box(Vector3(0,r.y+.025,z+k),Vector3(.03,.06,.035),"6b7378")
			lit.rod(Vector3(0,r.y+.075,z+.22),Vector3(0,r.y+.075,z+.226),.045,"7fe0ff",1.,9)
		"quiet":
			var e=Dress.rim(gun,end-.05,.07)
			var y=(e.y+e.z)*.5
			g.rod(Vector3(0,y,end-.04),Vector3(0,y,end+.24),.052,"33393d",1.,10)
			for i in 4:g.rod(Vector3(0,y,end+.02+i*.05),Vector3(0,y,end+.034+i*.05),.056,"596267",1.,10)

static func underside(g,lit,k,z,r):
	var y=maxf(r.z,-.075)-.035
	match k:
		1:
			g.box(Vector3(0,y-.02,z-.06),Vector3(.07,.08,.3),"d8902a")
			g.box(Vector3(0,y-.05,z+.27),Vector3(.02,.09,.46),"aab0b2")
			for i in 9:
				for s in [-1,1]:g.box(Vector3(0,y-.05+.05*s,z+.07+i*.05),Vector3(.024,.03,.024),"eceff0",Vector3(.7,0,0))
		2:
			# Two fat sawn-off barrels, a pale ring at the mouth and a wooden pump.
			for x in [-.044,.044]:
				g.rod(Vector3(x,y-.05,z-.16),Vector3(x,y-.05,z+.34),.042,"5a6268",1.,9)
				g.rod(Vector3(x,y-.05,z+.29),Vector3(x,y-.05,z+.35),.05,"c9ccc4",1.,9)
				lit.rod(Vector3(x,y-.05,z+.35),Vector3(x,y-.05,z+.354),.034,"16130f",1.,8)
			g.box(Vector3(0,y-.09,z-.02),Vector3(.16,.1,.22),"9a5c30")
			g.box(Vector3(0,y-.05,z+.16),Vector3(.18,.06,.05),"3a3d40")
		3:
			# A red bottle lying under the barrel, a brass nozzle and a pilot flame.
			g.rod(Vector3(0,y-.1,z-.24),Vector3(0,y-.1,z+.08),.074,"c0442a",1.,10)
			g.rod(Vector3(0,y-.1,z-.1),Vector3(0,y-.1,z-.05),.08,"e8c25a",1.,10)
			g.rod(Vector3(0,y-.1,z+.08),Vector3(0,y-.07,z+.18),.06,"8a8d86",.5,9)
			g.rod(Vector3(0,y-.07,z+.16),Vector3(0,y-.05,z+.34),.036,"c9a24a",1.7,8)
			lit.solid(Vector3(0,y-.05,z+.41),Vector3(.07,.17,.07),"ffb347",.08,Vector3(PI*.5,0,0))
		4:
			for s in [0,1]:
				var h=y-.02-.085*s
				g.solid(Vector3(0,h,z+.05),Vector3(.12,.045,.26),"9c4a42" if s==0 else "87403b",.85,Vector3(.16*(1 if s else -1),0,0))
				for i in 5:
					for x in [-.045,.045]:g.rod(Vector3(x,h-.01+.02*s,z-.04+i*.05),Vector3(x*.9,h-.05+.09*s,z-.03+i*.05),.012,"e9dcb6",.1,4)
		_:preload("res://old/recipes_look.gd").under(g,lit,k,z,y)
