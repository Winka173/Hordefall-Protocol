extends RefCounted
# Pictures of the twelve recipes: the round in flight, the thing it turns into,
# and the piece that sits on the gun. Flat shapes go through the one batch of
# combo_look.gd (`l.put`, `l.ribbon`), solid things have one batch each here.
const Geo=preload("res://old/geometry.gd")
const Dress=preload("res://old/gun_dress.gd")
const Arsenal=preload("res://old/arsenal.gd")
const Smith=preload("res://old/smith.gd")
# Shapes of combo_shape.gdshader.
enum {TRACE=1,IMPACT=2,BOLT=3,SHARD=5,DROP=6,TONGUE=7,STRAND=8}
# The same order as in recipes.gd.
enum {WHEEL,FUSE,PIN,LINE,CLOUD,THUNDER,NAILS,SNOW,GATE,SIXTH,JELLY,BUBBLE}
const ROOM=72
var batch={}
var used={}
var clock=0.
var few=false
# The piece on the gun that moves by itself, and which recipe it belongs to.
var moving
var piece=-1

func sweep():
	for m in batch.values():
		if is_instance_valid(m.get_meta("node")):m.get_meta("node").queue_free()
	batch.clear()
	piece=-1

# ---------------------------------------------------------------- solid things
static func ball(color,clear=1.,wet=.35,glow=0.):
	var mesh=SphereMesh.new()
	mesh.radial_segments=14
	mesh.rings=8
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(color,clear)
	m.roughness=wet
	if clear<1.:m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow>0.:
		m.emission_enabled=true
		m.emission=Color(color)
		m.emission_energy_multiplier=glow
	mesh.material=m
	return mesh

static func form(key):
	match key:
		"snow":return ball("eef7fb",1.,.95)
		"jelly":return ball("a6dc12",.72,.08,.35)
		"bubble":return ball("d9ff62",.26,.03,.18)
		"core":return ball("dfe6ff",1.,.4,2.6)
		"eye":return ball("f8f6e4",1.,.2)
		"pupil":return ball("16180c",1.,.2)
	var p=Geo.new()
	var glows=false
	match key:
		"hoop":
			# A cart wheel on its edge, one metre in radius, axle along x.
			for i in 14:
				var a=TAU*i/14.
				var b=TAU*(i+1)/14.
				p.rod(Vector3(0,cos(a),sin(a))*.92,Vector3(0,cos(b),sin(b))*.92,.1,["3a2920","4b3527"][i%2],1.,6)
				p.box(Vector3(0,cos(a),sin(a))*1.03,Vector3(.24,.07,.3),"23262a",Vector3(a,0,0))
			for i in 6:
				var a=TAU*i/6.
				p.rod(Vector3.ZERO,Vector3(0,cos(a),sin(a))*.9,.055,"5a3d28",.8,5)
			p.rod(Vector3(-.24,0,0),Vector3(.24,0,0),.17,"2b2f33",1.,8)
		"coal":
			glows=true
			for i in 14:
				var a=TAU*(i+.5)/14.
				p.box(Vector3(0,cos(a),sin(a))*.98,Vector3(.17,.13,.24),["ff7a1e","ffc04a"][i%2],Vector3(a,0,0))
		"blade":
			p.solid(Vector3.ZERO,Vector3(1.,.05,1.),"c3c8ca",1.,Vector3.ZERO,14)
			p.solid(Vector3(0,.03,0),Vector3(.34,.09,.34),"b4552c",1.,Vector3.ZERO,8)
			for i in 14:
				var a=TAU*i/14.
				p.box(Vector3(cos(a),0,sin(a))*.52,Vector3(.16,.045,.18),"e6eaea",Vector3(0,-a+.6,0))
		"icicle":
			# One metre from the root to the tip.
			p.rod(Vector3(0,-.05,0),Vector3(.02,.6,.01),.115,"a9dcec",.8,6)
			p.rod(Vector3(.02,.6,.01),Vector3(.04,1.,.02),.092,"f4fdff",.04,6)
			p.rod(Vector3(.07,-.05,.04),Vector3(.13,.44,.07),.07,"cfeef7",.05,5)
		"slab":
			# A broken block of ice, one metre tall.
			p.solid(Vector3(0,.46,0),Vector3(1.,.98,.8),"9fd3e4",.78,Vector3(0,.2,0),6)
			p.solid(Vector3(.16,.62,.1),Vector3(.5,.72,.62),"d9f4fb",.5,Vector3(.1,.5,-.12),5)
			p.solid(Vector3(-.26,.3,.16),Vector3(.46,.6,.6),"c0e8f3",.6,Vector3(-.08,.1,.14),5)
		"post":
			p.rod(Vector3.ZERO,Vector3(0,1.15,0),.05,"5d4a37",.8,6)
			p.solid(Vector3(0,1.15,0),Vector3(.17,.16,.17),"d8dee2",.7)
	var mesh=p.mesh(Geo.Paint.RIFLE)
	if glows:mesh.surface_set_material(0,Smith.lamp())
	return mesh

func place(g,key,xf):
	if not batch.has(key) or not is_instance_valid(batch[key].get_meta("node")):
		var made=MultiMesh.new()
		made.transform_format=MultiMesh.TRANSFORM_3D
		made.mesh=form(key)
		made.instance_count=ROOM
		made.visible_instance_count=0
		var holder=MultiMeshInstance3D.new()
		holder.multimesh=made
		holder.custom_aabb=AABB(Vector3(-900,-50,-900),Vector3(1800,100,1800))
		if key in ["jelly","bubble","core","coal"]:holder.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.level.add_child(holder)
		made.set_meta("node",holder)
		batch[key]=made
	var i=used.get(key,0)
	if i>=ROOM:return
	batch[key].set_instance_transform(i,xf)
	used[key]=i+1

func round_(g,key,at,size):place(g,key,Transform3D(Basis.from_scale(size if size is Vector3 else Vector3.ONE*size),at))

# A piece one metre tall along y, turned to point along `way`.
func point(g,key,at,way,long,wide):
	place(g,key,Transform3D(Basis(Quaternion(Vector3.UP,way.normalized()))*Basis.from_scale(Vector3(wide,long,wide)),at))

# Rolling along d: z looks ahead, x is the axle.
func roller(g,d,turn):return Basis.looking_at(-g.world(d),Vector3.UP)*Basis(Vector3.RIGHT,turn)

# ---------------------------------------------------------------- every frame
# Called from combo_look.gd while its batch is open.
func draw(g,c,eye,dt):
	clock+=dt
	few=g.reduced
	used.clear()
	var l=c.look
	for s in c.shots:
		if s.has_meta("hot") and s.run>.05 and not s.child:flight(g,l,eye,s)
	for t in c.secret.things:
		match t.k:
			WHEEL:wheel(g,l,eye,t)
			FUSE:fuse(g,l,eye,t)
			PIN:pin(g,l,eye,t)
			LINE:line(g,l,eye,t)
			CLOUD:cloud(g,l,eye,t,dt)
			THUNDER:thunder(g,l,eye,t)
			NAILS:nails(g,l,eye,t)
			SNOW:snow(g,l,eye,t)
			GATE:gate(g,l,eye,t)
			SIXTH:sixth(g,l,eye,t)
			JELLY:jelly(g,l,eye,t)
			BUBBLE:bubble(g,l,eye,t)
	for key in batch:batch[key].visible_instance_count=used.get(key,0)
	turn(g,dt)

# What is on its way looks like what it will become.
func flight(g,l,eye,s):
	var at=g.surface(s.p,s.high)
	var d=g.world(s.d)
	var tint=Color(l.TINT[1])
	match s.get_meta("recipe",-1):
		FUSE:
			l.put(eye,TONGUE,at,at-d*.9+Vector3.UP*.25,.5,Color(l.TINT[0]),.1,1.,floorf(clock*18.)*.17)
			l.put(eye,IMPACT,at-Vector3.RIGHT*.4,at+Vector3.RIGHT*.4,.8,Color("fff1c4"),0.,1.,floorf(clock*20.)*.31)
		PIN:
			for i in 3:
				var a=g.world(Vector2.from_angle(s.age*22.+TAU*i/3.))
				l.put(eye,TONGUE,at+a*.2,at+a*.95-d*.3,.55,Color(l.TINT[0]),.1,1.,i*.3)
		LINE:
			# It pays out its wire from the muzzle on.
			var from=g.surface(s.o+s.d*1.1,s.high)
			if from.distance_to(at)>.4:l.put(eye,BOLT,from,at,.45,tint,fmod(s.age*3.,.4),1.,s.o.x)
		CLOUD:l.put(eye,BOLT,at-d*1.2,at,.75,tint,fmod(s.age*3.,.4),1.,s.o.x+s.d.x)
		THUNDER:
			round_(g,"core",at,.34)
			for i in 2:
				var a=Vector3(sin(clock*31.+i*2.),cos(clock*27.+i),sin(clock*23.+i*3.))*.55
				l.put(eye,BOLT,at-a,at+a,.5,tint,.1,1.,floorf(clock*20.)*.13+i)
		NAILS:point(g,"icicle",at-d*.7,d,1.5,1.3)
		GATE:point(g,"icicle",at-d*.4,d,.8,.9)
		SNOW:round_(g,"snow",at,.42)
		SIXTH:
			round_(g,"jelly",at,.36)
			l.put(eye,DROP,at-d*1.1,at+d*.3,.75,Color(l.TINT[3]),0.,1.,s.o.x)
		JELLY:round_(g,"jelly",at,Vector3(.4,.4+.08*sin(s.age*40.),.4))
		BUBBLE:
			round_(g,"bubble",at,.5)
			round_(g,"bubble",at-d*.5+Vector3.UP*.14,.28)

func wheel(g,l,eye,t):
	var at=g.surface(t.p,t.big)
	var spin=roller(g,t.d,t.turn)
	var xf=Transform3D(spin*Basis.from_scale(Vector3.ONE*t.big),at)
	place(g,"hoop",xf)
	place(g,"coal",xf)
	var d=g.world(t.d)
	for i in (5 if few else 8):
		# Flames stand on the rim and stream back.
		var a=TAU*i/8.+t.turn*.3
		var rim=(Vector3.UP*cos(a)+d*sin(a))*t.big
		l.put(eye,TONGUE,at+rim*.8,at+rim*1.25-d*.55+Vector3.UP*.4,.7,Color(l.TINT[0]),.08,1.,i*.23+floorf(clock*16.)*.11)
	l.put(eye,TRACE,g.surface(t.p-t.d*minf(2.4,t.age*8.),.08),g.surface(t.p,.08),.9,Color(l.TINT[0]),0.,.9,0.)
	if l.rng.randf()<(.15 if few else .4):
		var v=-d*l.rng.randf_range(1.,3.)+Vector3(l.rng.randf_range(-1.,1.),l.rng.randf_range(1.,3.),l.rng.randf_range(-1.,1.))
		l.ribbon(TRACE,at,at+v*.09,.13,"ffd27a",.4,1.,v)

func fuse(g,l,eye,t):
	var cord=Color("c49a5c")
	for i in range(t.at,t.path.size()-1):
		var a=t.path[i][0]
		var b=t.path[i+1][0]
		var side=a.direction_to(b).orthogonal()
		var from=0.
		if i==t.at:from=clampf(a.distance_to(t.p)/maxf(.1,a.distance_to(b)),0.,1.)
		var last=null
		for j in 7:
			var k=lerpf(from,1.,j/6.)
			# From one chest to the ground and up the next one.
			var q=g.surface(a.lerp(b,k)+side*sin(k*TAU)*.22,1.05-.93*sin(PI*k))
			if last!=null:l.put(eye,STRAND,last,q,.2,cord,0.,1.,0.)
			last=q
		if i==t.at:
			var hot=g.surface(a.lerp(b,from)+side*sin(from*TAU)*.22,1.05-.93*sin(PI*from))
			l.put(eye,IMPACT,hot-Vector3.RIGHT*.6,hot+Vector3.RIGHT*.6,1.2,Color("fff1c4"),0.,1.,floorf(clock*24.)*.37)
			l.put(eye,TONGUE,hot,hot+Vector3(-.1,.7,0),.42,Color(l.TINT[0]),.1,1.,floorf(clock*18.)*.13)
			for n in (1 if few else 2):
				var v=Vector3(l.rng.randf_range(-3.,3.),l.rng.randf_range(1.5,4.5),l.rng.randf_range(-3.,3.))
				l.ribbon(TRACE,hot,hot+v*.06,.09,"ffe08a",.28,1.,v)

func pin(g,l,eye,t):
	var at=g.surface(t.p,.95)
	place(g,"blade",Transform3D(Basis(Vector3.RIGHT,.22)*Basis(Vector3.UP,-t.turn*4.),at))
	var steps=4 if few else 7
	var grow=clampf(t.age*5.,.2,1.)*clampf(t.left*5.,.2,1.)
	for arm in 3:
		var last=at
		for j in range(1,steps+1):
			# Each arm trails behind its root, that makes the spiral.
			var far=t.r*grow*j/steps
			var q=g.surface(t.p+Vector2.from_angle(t.turn+TAU*arm/3.-far*.3)*far,.85)
			l.put(eye,TONGUE,last,q+(q-last)*.45,.75-.4*j/steps,Color(l.TINT[0]),.06+.3*j/steps,1.,arm*.31+j*.17+floorf(clock*18.)*.07)
			last=q
		if l.rng.randf()<(.3 if few else .7):
			var out=Vector2.from_angle(t.turn+TAU*arm/3.)
			var v=g.world(out*5.+out.orthogonal()*-4.,l.rng.randf_range(.5,3.))
			l.ribbon(TRACE,last,last+v*.08,.13,"ffd27a",l.rng.randf_range(.25,.5),1.,v)
	l.put(eye,IMPACT,at-Vector3.RIGHT*.8,at+Vector3.RIGHT*.8,1.6,Color("fff1c4"),0.,.9,floorf(clock*22.)*.29)

func line(g,l,eye,t):
	var a=g.surface(t.a[0],1.2)
	var b=g.surface(t.b[0],1.2)
	# Where nobody stands to hold it there is a post.
	for e in [t.a,t.b]:
		if not is_instance_valid(e[1]) or e[1].health<=0:round_(g,"post",g.surface(e[0]),1.)
	var last=a
	var steps=4 if few else 6
	var beat=.4*fmod(clock*2.7,1.)
	for i in range(1,steps+1):
		var k=i/float(steps)
		var q=a.lerp(b,k)-Vector3.UP*.34*sin(PI*k)
		l.put(eye,STRAND,last,q,.13,Color("30384f"),0.,1.,0.)
		l.put(eye,BOLT,last,q,.75 if t.sup else .6,Color(l.TINT[1]),beat,clampf(t.left*3.,0.,1.),i*.37)
		last=q
	for p in [a,b]:l.put(eye,IMPACT,p-Vector3.RIGHT*.4,p+Vector3.RIGHT*.4,.8,Color(l.TINT[1]),0.,1.,floorf(clock*16.)*.23+p.x)
	if l.rng.randf()<(.1 if few else .3):
		# A bead of current drops off the slack.
		var p=a.lerp(b,l.rng.randf_range(.2,.8))-Vector3.UP*.3
		l.ribbon(BOLT,p,p-Vector3(l.rng.randf_range(-.3,.3),.8,l.rng.randf_range(-.3,.3)),.4,l.TINT[1],.14)

const HIGH=3.3
func cloud(g,l,eye,t,dt):
	t.puff-=dt
	if t.puff<=0. and t.left>.35:
		t.puff=.16 if few else .075
		var q=t.p+Vector2.from_angle(l.rng.randf()*TAU)*l.rng.randf()*1.1
		g.op.elements.vapor.puff(g,g.surface(q,HIGH+l.rng.randf_range(-.2,.35)),Vector3(0,.12,0),l.rng.randf_range(1.6,2.3),.7,["394056","525b75"][l.rng.randi()%2],.7)
	# It flickers from inside, and a little rain falls.
	if fmod(clock*3.+t.p.x,1.)<.22:
		var at=g.surface(t.p,HIGH)
		l.put(eye,BOLT,at-Vector3(.9,.1,0),at+Vector3(.8,.2,.2),.6,Color(l.TINT[1]),.1,.9,floorf(clock*14.)*.19)
	if not few and l.rng.randf()<.5:
		var at=g.surface(t.p+Vector2.from_angle(l.rng.randf()*TAU)*l.rng.randf()*1.3,HIGH-.4)
		l.ribbon(TRACE,at,at-Vector3.UP*.5,.05,"a9bbe8",.3,.7,Vector3(0,-7.,0))

func thunderbolt(g,c,from,p,sup):
	var l=c.look
	var top=g.surface(from+Vector2(l.rng.randf_range(-.5,.5),l.rng.randf_range(-.5,.5)),HIGH-.2)
	var foot=g.surface(p,.1)
	l.strike(top,foot,1.7,sup,.3,.5)
	l.dot(foot+Vector3.UP*.5,.9,l.HOT[1],.12)
	for i in (2 if few else 4):
		var d=Vector2.from_angle(TAU*i/4.+l.rng.randf())*l.rng.randf_range(.6,1.2)
		l.ribbon(BOLT,foot,g.surface(p+d,.05),.45,l.TINT[1],.3)

func thunder(g,l,eye,t):
	var at=g.surface(t.p,t.big)
	var grow=clampf(t.age*6.,.2,1.)
	round_(g,"core",at,t.big*1.15*grow)
	var tint=Color(l.TINT[1])
	l.put(eye,IMPACT,at-Vector3.RIGHT*1.1,at+Vector3.RIGHT*1.1,2.2,tint,0.,.9,floorf(clock*15.)*.21)
	var beat=floorf(clock*16.)
	for i in (4 if few else 7):
		# Current crawls over the ball and grabs at the ground.
		var a=Vector3(sin(beat*2.1+i*1.7),cos(beat*1.3+i*2.3),sin(beat*.7+i*3.1)).normalized()
		l.put(eye,BOLT,at+a*t.big*.4,at+a*t.big*1.9,.5 if not t.sup else .7,tint,.1,1.,beat*.13+i*.41)
	for i in 2:
		var foot=t.p+Vector2.from_angle(beat*1.9+i*PI)*.95
		l.put(eye,BOLT,at,g.surface(foot,.04),.55,tint,.1,1.,beat*.17+i)
	l.put(eye,TRACE,g.surface(t.p-t.d*minf(1.8,t.age*4.),.1),g.surface(t.p,.1),.8,tint,0.,.8,0.)

func nails(g,l,eye,t):
	if not t.stuck:
		var k=clampf(t.age/.13,0.,1.)
		point(g,"icicle",g.surface(t.from.lerp(t.to,k)-t.d*.7,1.2),g.world(t.d),1.5,1.3)
		return
	var grown=clampf((t.age-.13)*6.,.05,1.)*clampf(t.left*5.,.05,1.)
	var n=t.n
	var side=n.orthogonal()
	# The nail itself, straight through the chest.
	point(g,"icicle",g.surface(t.to+n*.75,1.35),g.world(-n,-.12),1.35,1.5)
	for i in (6 if few else 11):
		var mix=fposmod(i*.618,1.)
		var off=sin(i*2.4+t.to.x)
		if t.wall:
			var foot=g.surface(t.to-n*.38+side*off*1.25,.25+mix*1.75)
			point(g,"icicle",foot,g.world(n+side*off*.55,(mix-.5)*.7),(.5+.55*fposmod(i*.37,1.))*grown,1.1)
		else:
			var d=Vector2.from_angle(i*2.4)
			point(g,"icicle",g.surface(t.to+d*(.5+.4*mix),-.05),g.world(d*.7,1.),(.6+.6*mix)*grown,1.2)
	if l.rng.randf()<.12:g.particle(g.surface(t.to,1.6),Vector3(l.rng.randf_range(-.5,.5),-.3,l.rng.randf_range(-.5,.5)),.06,"dff5fb",.8,true)

func snow(g,l,eye,t):
	var at=g.surface(t.p,t.big)
	round_(g,"snow",at,t.big*2.)
	var spin=roller(g,t.d,t.turn)
	for i in 9:
		# Lumps on it show that it turns.
		var a=Vector3(sin(i*2.4),cos(i*1.7),sin(i*3.9+1.)).normalized()
		round_(g,"snow",at+spin*a*t.big*.78,t.big*(.62+.2*sin(i*5.)))
	for i in mini(t.got,5):
		# Arms and legs of those inside.
		var a=Vector3(cos(i*2.1),sin(i*2.9),cos(i*3.7)).normalized()
		l.put(eye,STRAND,at+spin*a*t.big*.8,at+spin*a*t.big*1.45,.26,Color("7d8a63"),0.,1.,0.)
	l.put(eye,TRACE,g.surface(t.p-t.d*minf(2.6,t.age*6.),.06),g.surface(t.p,.06),t.big*2.2,Color("f2fbff"),0.,.75,0.)
	if l.rng.randf()<(.3 if few else .8):
		var v=g.world(-t.d.rotated(l.rng.randf_range(-.9,.9))*l.rng.randf_range(1.,3.),l.rng.randf_range(1.,2.6))
		g.particle(g.surface(t.p,.15),v,l.rng.randf_range(.05,.13),"eef9fd",.6,true)

func gate(g,_l,_eye,t):
	var side=t.d.orthogonal()
	var n=maxi(3,int((t.a+t.b)/.56))
	for i in n:
		var k=(i+.5)/n
		var off=lerpf(t.a,-t.b,k)
		# It shoots up from the middle outwards.
		var grown=clampf(t.age*7.-absf(off)*.9,.03,1.)*clampf(t.left*6.+.3,.3,1.)
		var mix=fposmod(i*.618+t.p.x,1.)
		var p=t.p+side*off+t.d*(mix-.5)*.22
		var turned=Basis.looking_at(-g.world(t.d.rotated((mix-.5)*.7)),Vector3.UP)*Basis(Vector3.BACK,(mix-.5)*.3)
		place(g,"slab",Transform3D(turned*Basis.from_scale(Vector3(.72,(1.05+.5*mix)*grown,.62)),g.surface(p,-.05)))
		if i%2==0 or not few:
			# Spikes lean at those who come.
			var way=1. if i%2==0 else -1.
			point(g,"icicle",g.surface(p+t.d*.25*way,.12),g.world(t.d*way*.9+side*(mix-.5)*.5,.8),(.6+.35*mix)*grown,1.1)

func sixth(g,l,eye,t):
	var tint=Color(l.TINT[3])
	var fade=clampf(t.left*2.,0.,1.)
	for arm in (2 if few else 3):
		# A slow whirl that goes down the middle.
		var last=null
		for j in 6:
			var far=1.75*(1.-j/6.)
			var q=g.surface(t.p+Vector2.from_angle(clock*2.6+TAU*arm/3.+j*.62)*far,.1)
			if last!=null:l.put(eye,STRAND,last,q,.3-.03*j,tint,0.,fade,0.)
			last=q
	if l.rng.randf()<(.12 if few else .3):
		var p=t.p+Vector2.from_angle(l.rng.randf()*TAU)*l.rng.randf()*1.4
		l.drop(g.surface(p,.1),Vector3(0,l.rng.randf_range(1.6,3.2),0),l.rng.randf_range(.2,.42),.55)
	if l.rng.randf()<.06:g.op.elements.vapor.puff(g,g.surface(t.p,.4),Vector3(-.2,.9,0),2.,1.4,"b9cf5a",.4)

func jelly(g,l,eye,t):
	var up=sin(PI*clampf(t.hop,0.,1.))
	var size=.62+.13*t.n
	var at=g.surface(t.p,.35*size+1.05+up*1.6)
	# Long in the air, flat when it lands.
	var tall=.72+.5*up
	var turned=Basis.looking_at(-g.world(t.d),Vector3.UP)
	place(g,"jelly",Transform3D(turned*Basis.from_scale(Vector3(1.32-.4*up,tall,1.32-.4*up)*size),at))
	for s in [-1.,1.]:
		var look=turned*Vector3(s*.27,.26*tall,.42)*size
		round_(g,"eye",at+look,.3*size)
		round_(g,"pupil",at+look*1.16+Vector3.UP*.03,.15*size)
	l.put(eye,DROP,at+Vector3.UP*.1-g.world(t.d)*size*1.1,at,.45*size,Color(l.TINT[3]),0.,1.,0.)
	if l.rng.randf()<.3:l.drop(at-Vector3.UP*.2,Vector3(0,-.8,0),.24,.45)

func bubble(g,l,eye,t):
	var grown=smoothstep(0.,.35,t.age)
	var at=g.surface(t.p,1.+t.h)
	var wave=.06*sin(clock*6.+t.n*2.)
	round_(g,"bubble",at,Vector3(2.25+wave,2.35-wave,2.25+wave)*grown)
	# Two wet glints, that is what makes it read as a bubble.
	var up=eye.cross(Vector3.RIGHT).normalized()
	var spot=at+(up*.62-Vector3.RIGHT*.52)*grown+eye*.4
	l.put(eye,SHARD,spot-Vector3(.2,-.02,0),spot+Vector3(.2,.2,0),.2,Color("fbffe8"),0.,.95,0.)
	var low=at-(up*.7-Vector3.RIGHT*.5)*grown+eye*.4
	l.put(eye,DROP,low,low-up*.22,.14,Color(l.TINT[3]),0.,.9,0.)
	if l.rng.randf()<.08:l.drop(at-Vector3.UP*1.1,Vector3(0,-.6,0),.2,.4)

# ---------------------------------------------------------------- moments
# The gun has just become something else.
func birth(g,c,e):
	var l=c.look
	var at=g.surface(g.flat(g.player)+g.aim*.9,1.25)
	l.dot(at,1.5,l.HOT[e],.22)
	for i in (8 if g.reduced else 16):
		var v=Vector3(sin(i*2.4),.3+.7*fposmod(i*.618,1.),cos(i*2.4))*l.rng.randf_range(2.,5.)
		l.ribbon([TONGUE,BOLT,SHARD,DROP][e],at,at+v*.12,.26,l.TINT[e],l.rng.randf_range(.35,.6),1.,v)

func punch(g,c,p,d):
	var l=c.look
	var at=g.surface(p,1.25)
	l.dot(at,1.1,"fff3d6",.12)
	for i in 7:
		var v=g.world(d.rotated(lerpf(-1.2,1.2,i/6.))*6.,l.rng.randf_range(-.5,1.5))
		l.ribbon(TRACE,at,at+v*.12,.2,"ffe3a8",.2,1.,v)

# ---------------------------------------------------------------- on the gun
# i is the recipe, hung the holder combo_look.gd made for this gun.
func dress(hung,i,gun,end):
	piece=i
	moving=null
	if i<0:return
	var small=gun in [0,5,27]
	var z=.4 if small else lerpf(.42,end,.38)
	var r=Dress.rim(gun,z,.07)
	var y=(r.y+r.z)*.5
	var hard=Geo.new()
	var lit=Geo.new()
	# The moving piece has its own origin, so it can turn on the spot.
	var live=Geo.new()
	var glow=Geo.new()
	var at=Vector3.ZERO
	match i:
		WHEEL:
			at=Vector3(-r.x-.08,y+.02,z)
			hard.rod(Vector3(-r.x,y+.02,z),Vector3(-r.x-.12,y+.02,z),.02,"4d555c")
			for k in 10:
				var a=TAU*k/10.
				var b=TAU*(k+1)/10.
				live.rod(Vector3(0,cos(a),sin(a))*.13,Vector3(0,cos(b),sin(b))*.13,.018,"3a2920",1.,5)
				glow.box(Vector3(0,cos(a),sin(a))*.15,Vector3(.03,.022,.04),["ff7a1e","ffd05a"][k%2],Vector3(a,0,0))
			for k in 4:
				var a=TAU*k/4.
				live.rod(Vector3.ZERO,Vector3(0,cos(a),sin(a))*.12,.012,"8a5a34",1.,5)
		FUSE:
			# Three sticks strapped below, the cord runs up over the top.
			for k in 3:hard.rod(Vector3((k-1)*.044,r.z-.05-.02*float(k==1),z-.12),Vector3((k-1)*.044,r.z-.05-.02*float(k==1),z+.13),.026,"c4321f",1.,7)
			for k in 2:hard.box(Vector3(0,r.z-.055,z-.06+k*.12),Vector3(.15,.07,.022),"2a2724")
			var last=Vector3(0,r.z-.05,z+.13)
			for k in range(1,7):
				var a=PI*k/6.
				var p=Vector3(sin(a)*(r.x+.05),lerpf(r.z-.05,r.y+.05,k/6.),z+.13+.03*sin(a*2.))
				hard.rod(last,p,.009,"c49a5c",1.,5)
				last=p
			at=last
			glow.solid(Vector3(0,.012,0),Vector3(.045,.07,.045),"fff1c4",.2)
			glow.solid(Vector3(0,.0,.0),Vector3(.075,.04,.075),"ff8a2b",.4)
		PIN:
			at=Vector3(-r.x-.06,y+.03,z)
			hard.rod(Vector3(-r.x,y+.03,z),Vector3(-r.x-.08,y+.03,z),.016,"b98a45")
			for k in 6:
				var a=TAU*k/6.
				var tip=Vector3(0,cos(a),sin(a))*.15
				var bent=Vector3(0,cos(a+.55),sin(a+.55))*.1
				live.rod(Vector3.ZERO,bent,.016,["d9402a","f2c14a"][k%2],1.,5)
				live.rod(bent,tip,.02,["d9402a","f2c14a"][k%2],.6,5)
				glow.solid(tip,Vector3(.034,.034,.034),"fff0b8",.8)
		LINE:
			# Two insulators and a slack wire between them.
			var top=[]
			for k in 2:
				var q=lerpf(z-.14,end-.1,k)
				var u=Dress.rim(gun,q,.07).y
				hard.rod(Vector3(0,u,q),Vector3(0,u+.09,q),.013,"5d4a37",1.,5)
				for n in 2:hard.rod(Vector3(0,u+.035+n*.03,q),Vector3(0,u+.05+n*.03,q),.032,"e6ece8",.8,8)
				top.append(Vector3(0,u+.105,q))
			var last=top[0]
			for k in range(1,7):
				var p=top[0].lerp(top[1],k/6.)-Vector3.UP*.045*sin(PI*k/6.)
				glow.rod(last,p,.009,"a9bcff",1.,5)
				last=p
			# A scrap of cloth hangs on it.
			var mid=top[0].lerp(top[1],.5)-Vector3.UP*.05
			hard.box(mid-Vector3(0,.035,0),Vector3(.008,.07,.08),"b8493a",Vector3(0,0,.15))
		CLOUD:
			# A lightning rod with a weather vane.
			var u=r.y
			hard.rod(Vector3(0,u,z),Vector3(0,u+.24,z),.012,"c79a45",.5,6)
			glow.solid(Vector3(0,u+.25,z),Vector3(.034,.05,.034),"dfe6ff",.3)
			at=Vector3(0,u+.15,z)
			live.rod(Vector3(0,0,-.12),Vector3(0,0,.12),.01,"8b949a",1.,5)
			live.solid(Vector3(0,0,.13),Vector3(.045,.045,.06),"c79a45",.1,Vector3(PI*.5,0,0),4)
			live.box(Vector3(0,.012,-.11),Vector3(.01,.07,.06),"c79a45")
			for k in 4:hard.solid(Vector3([-.05,.02,.07,-.01][k],u+.055+.012*(k%2),z-.05+.035*k),Vector3(.095,.06,.09),["46506a","5c6681"][k%2],.7)
		THUNDER:
			# A plasma globe. The arcs inside keep turning.
			hard.rod(Vector3(0,r.y-.01,z),Vector3(0,r.y+.045,z),.06,"383e43",.8,10)
			hard.rod(Vector3(0,r.y+.045,z),Vector3(0,r.y+.06,z),.055,"c79a45",1.,10)
			at=Vector3(0,r.y+.13,z)
			glow.solid(Vector3.ZERO,Vector3(.05,.05,.05),"ffffff",.8)
			for k in 7:
				var a=Vector3(sin(k*2.4),cos(k*1.7),sin(k*3.9)).normalized()
				var bent=a*.045+Vector3(.012,-.01,.012)*(1. if k%2 else -1.)
				glow.rod(a*.02,bent,.006,"b9c6ff",1.,4)
				glow.rod(bent,a*.082,.006,"5a7cff",.5,4)
			for k in 6:
				# The glass is a cage of thin ribs.
				var a=TAU*k/6.
				for n in 4:
					var u=PI*n/4.
					var w=PI*(n+1)/4.
					hard.rod(at+Vector3(cos(a)*sin(u),-cos(u),sin(a)*sin(u))*.09,at+Vector3(cos(a)*sin(w),-cos(w),sin(a)*sin(w))*.09,.004,"9fb2c8",1.,4)
		NAILS:
			# A row of spare nails and frost on both flanks.
			for s in [-1,1]:
				for k in 4:lit.rod(Vector3(s*(r.x+.03),y+.05-.03*k,z-.1+.03*k),Vector3(s*(r.x+.045),y+.055-.03*k,z+.2+.03*k),.016,["e6fbff","9adcf0"][k%2],.05,6)
				hard.box(Vector3(s*(r.x+.03),y,z-.06),Vector3(.05,.16,.035),"4c5a66")
			for k in 7:
				var a=PI*.5+(k-3)*.42
				lit.rod(Vector3(cos(a)*(r.x+.01),y+sin(a)*(r.x+.01),end-.07),Vector3(cos(a)*(r.x+.1),y+sin(a)*(r.x+.1),end+.03),.02,"cdf3fc",.05,5)
		SNOW:
			# Somebody built a snowman on it.
			hard.solid(Vector3(0,r.y+.045,z),Vector3(.14,.11,.14),"eaf4f8",.8,Vector3.ZERO,10)
			hard.solid(Vector3(0,r.y+.125,z),Vector3(.1,.09,.1),"f6fbfd",.8,Vector3.ZERO,10)
			hard.rod(Vector3(0,r.y+.125,z+.045),Vector3(0,r.y+.12,z+.12),.013,"ef7b22",.05,6)
			for s in [-1,1]:
				hard.box(Vector3(s*.022,r.y+.145,z+.044),Vector3(.014,.014,.014),"15171a")
				hard.rod(Vector3(s*.06,r.y+.06,z),Vector3(s*.13,r.y+.1,z+.03),.007,"5a3d28",.8,4)
			hard.rod(Vector3(0,r.y+.165,z),Vector3(0,r.y+.172,z),.06,"23262a",1.,9)
			hard.rod(Vector3(0,r.y+.172,z),Vector3(0,r.y+.23,z),.038,"23262a",1.,9)
			hard.rod(Vector3(0,r.y+.18,z),Vector3(0,r.y+.193,z),.0395,"c0392b",1.,9)
		GATE:
			# Blocks of ice on both sides like the cheeks of a shield.
			for s in [-1,1]:
				for k in 3:
					hard.solid(Vector3(s*(r.x+.055),y+.01*(k%2),z-.1+k*.12),Vector3(.075,.2+.03*(k%2),.125),["9fd3e4","d9f4fb","b8e4f0"][k],.8,Vector3(0,0,s*-.1),6)
				lit.rod(Vector3(s*(r.x+.05),y+.08,z+.2),Vector3(s*(r.x+.1),y+.17,z+.27),.026,"e6fbff",.05,5)
		SIXTH:
			# Six rounds around the barrel, one of them eats through its case.
			var fat=maxf(r.x,(r.y-r.z)*.5)+.045
			at=Vector3(0,y,minf(z+.1,end-.08))
			for k in 6:
				var a=TAU*k/6.+PI*.5
				var p=Vector3(cos(a)*fat,sin(a)*fat,0)
				if k==0:
					glow.rod(p-Vector3(0,0,.05),p+Vector3(0,0,.06),.028,"c8f52c",.6,7)
					glow.solid(p-Vector3(0,.04,0),Vector3(.022,.06,.022),"b8ea2c",.3)
				else:live.rod(p-Vector3(0,0,.045),p+Vector3(0,0,.05),.021,"b98a45",.55,7)
			for k in 10:
				var a=TAU*k/10.
				var b=TAU*(k+1)/10.
				live.rod(Vector3(cos(a)*fat,sin(a)*fat,-.05),Vector3(cos(b)*fat,sin(b)*fat,-.05),.012,"4b5140",1.,5)
		JELLY:
			# It sits on the gun and waits.
			hard.rod(Vector3(0,r.y,z),Vector3(0,r.y+.02,z),.08,"59614a",1.,10)
			at=Vector3(0,r.y+.02,z)
			glow.solid(Vector3(0,.05,0),Vector3(.15,.1,.15),"a6dc12",.62,Vector3.ZERO,10)
			glow.solid(Vector3(0,.095,-.01),Vector3(.08,.04,.08),"d6ff52",.5,Vector3.ZERO,9)
			for s in [-1,1]:
				live.solid(Vector3(s*.034,.075,.058),Vector3(.036,.036,.03),"f8f6e4",.8)
				live.box(Vector3(s*.036,.078,.074),Vector3(.014,.018,.01),"16180c")
		BUBBLE:
			# The ring that blows them, and a bottle of what it is dipped in.
			var fat=r.x+.05
			for k in 12:
				var a=TAU*k/12.
				var b=TAU*(k+1)/12.
				hard.rod(Vector3(cos(a)*fat,y+sin(a)*fat,end+.05),Vector3(cos(b)*fat,y+sin(b)*fat,end+.05),.014,"e05a8a",1.,5)
			hard.rod(Vector3(0,y-fat,end+.05),Vector3(0,r.z,end-.12),.012,"e05a8a",1.,5)
			lit.rod(Vector3(r.x+.05,y-.02,z-.07),Vector3(r.x+.05,y-.02,z+.07),.042,"b8ea2c",.85,9)
			hard.rod(Vector3(r.x+.05,y-.02,z+.07),Vector3(r.x+.05,y-.02,z+.1),.03,"f3efe2",1.,8)
			at=Vector3(0,y,end+.07)
			glow.solid(Vector3.ZERO,Vector3(.09,.09,.09),"e4ff8a",.75,Vector3.ZERO,10)
	join(hung,hard,lit)
	if live.vertices.is_empty() and glow.vertices.is_empty():return
	moving=Node3D.new()
	moving.position=at
	hung.add_child(moving)
	join(moving,live,glow)

static func join(parent,hard,lit):
	if not hard.vertices.is_empty():hard.build(parent,Geo.Paint.RIFLE)
	if lit.vertices.is_empty():return
	var m=lit.build(parent,Geo.Paint.RIFLE)
	m.mesh.surface_set_material(0,Smith.lamp())
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func turn(g,dt):
	if piece<0 or not is_instance_valid(moving):return
	var busy=clampf(g.shot_time*3.,0.,1.)
	match piece:
		WHEEL,PIN:moving.rotation.x+=dt*(2.+14.*busy)
		FUSE:moving.scale=Vector3.ONE*(1.+.35*sin(clock*31.)*sin(clock*17.))
		CLOUD:moving.rotation.y=.7*sin(clock*1.3)+.3*sin(clock*3.1)+busy*sin(clock*22.)*.4
		THUNDER:moving.rotation+=Vector3(1.3,2.1,.7)*dt*(1.+3.*busy)
		SIXTH:
			# The green one is on top when it is next.
			var left=int(g.capacity(g.gun))-int(g.ammo[g.gun])
			var want=TAU*((left+1)%6)/6.
			moving.rotation.z=lerp_angle(moving.rotation.z,want,1.-exp(-dt*18.))
		JELLY:
			var beat=sin(clock*4.+busy*6.)
			moving.scale=Vector3(1.-.1*beat,1.+.2*beat+.3*busy,1.-.1*beat)
		BUBBLE:
			# One bubble after the other swells and leaves.
			var k=fmod(clock*.7,1.)
			moving.scale=Vector3.ONE*(.2+1.1*smoothstep(0.,.8,k))
			moving.visible=k<.9

# Two pieces for the slot under the barrel. y is the underside of the gun.
static func under(g,lit,k,z,y):
	match k:
		5:
			# A bug zapper: a racket with live strings, handle towards the grip.
			g.rod(Vector3(0,y-.05,z-.2),Vector3(0,y-.05,z+.02),.026,"f2b53a",1.,8)
			g.box(Vector3(0,y-.022,z-.1),Vector3(.02,.014,.05),"c0392b")
			for i in 12:
				var a=TAU*i/12.
				var b=TAU*(i+1)/12.
				g.rod(Vector3(cos(a)*.1,y-.05,z+.17+sin(a)*.15),Vector3(cos(b)*.1,y-.05,z+.17+sin(b)*.15),.015,"3f6fb0",1.,5)
			for i in 4:
				var x=(i-1.5)*.045
				var long=.14*sqrt(maxf(.05,1.-x*x/.01))
				lit.rod(Vector3(x,y-.05,z+.17-long),Vector3(x,y-.05,z+.17+long),.006,"a9bcff",1.,4)
			for i in 5:
				var q=(i-2)*.055
				var wide=.095*sqrt(maxf(.05,1.-q*q/.0225))
				lit.rod(Vector3(-wide,y-.05,z+.17+q),Vector3(wide,y-.05,z+.17+q),.006,"e8eeff",1.,4)
		6:
			# A boxing glove on a spring.
			g.box(Vector3(0,y-.03,z-.14),Vector3(.1,.1,.08),"4d555c")
			for i in 14:
				var a=i*1.35
				var b=(i+1)*1.35
				g.rod(Vector3(cos(a)*.045,y-.04+sin(a)*.045,z-.1+i*.018),Vector3(cos(b)*.045,y-.04+sin(b)*.045,z-.082+i*.018),.01,"d9d2bd",1.,5)
			g.rod(Vector3(0,y-.04,z+.15),Vector3(0,y-.04,z+.2),.058,"f3efe2",1.05,9)
			g.solid(Vector3(0,y-.035,z+.28),Vector3(.17,.15,.18),"cf2f27",.82,Vector3.ZERO,9)
			g.solid(Vector3(0,y+.015,z+.3),Vector3(.13,.08,.14),"e2463a",.8,Vector3.ZERO,8)
			g.solid(Vector3(.085,y-.02,z+.24),Vector3(.06,.07,.1),"b52620",.75,Vector3(0,.3,0),7)
