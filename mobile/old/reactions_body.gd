extends RefCounted
# How an infected takes a hit, falls and gets up. Poses are layered over the
# normal animation: speed, damage, stagger and hit boxes never read them.
# Everything here lives in actor.feel and none of it is saved.
const Paint=preload("res://old/art/materials.gd")
enum {HEAD,SHOULDER,GUT,KNEE,REEL}
enum {BACK,DROP,SPIN,KNEES,FACE,FIRE,SHOCK,ICE,ACID,BLAST,SLUMP,HOUND,WALL}
const ENDS=["BACK","DROP","SPIN","KNEES","FACE","FIRE","SHOCK","ICE","ACID","BLAST","SLUMP","HOUND","WALL"]
const LENGTH=[.62,.7,.72,1.2,.66,2.1,1.35,1.05,1.7,.8,.5,.55,.95]
# time, pitch, roll, yaw, height, forward, torso pitch, head pitch, head roll,
# left arm pitch, right arm pitch, arms out, left thigh, right thigh, left knee, right knee
const KEYS=[
	[[.38,-.62,.05,0,.13,-.1,-.38,-.5,.2,-1.9,-1.4,.95,-.62,-.12,.5,.25],[.8,-1.56,.0,.1,.1,-.15,.1,.2,.2,-.8,-1.2,1.2,-.3,.1,.5,.2],[.9,-1.44,0,.1,.24,-.15,.12,-.1,.3,-.7,-1.,1.25,-.36,.06,.6,.3],[1,-1.53,0,.1,.19,-.15,.03,.1,.45,.16,.1,1.2,-.14,.1,.3,.42]],
	[[.34,-.12,.1,0,-.3,0,.5,.85,.2,-.1,-.2,.2,-1.05,-.72,1.75,1.4],[.66,.1,.72,.1,-.3,.1,.62,.9,.4,-.3,-.1,.3,-1.2,-1.,1.9,1.7],[1,.05,1.43,.2,.21,.15,.36,.5,.5,-.7,-.3,.3,-.8,-1.15,1.2,1.6]],
	[[.42,.22,.16,2.3,.03,0,.1,-.2,.4,-.6,-1.1,1.35,-.5,.3,.7,.5],[.8,1.43,.1,3.3,.12,.1,-.1,-.3,.3,-1.8,-1.2,1.0,-.1,.2,.3,.5],[1,1.52,0,3.5,.2,.1,.04,-.1,.6,-2.85,.2,.8,.06,.12,.12,.5]],
	[[.27,.05,.04,0,-.42,0,.34,.5,.1,-.3,-.2,.2,-.1,.05,1.6,1.5],[.56,-.05,-.05,0,-.43,0,-.02,.7,-.2,-.05,-.1,.12,0,.1,1.55,1.5],[.86,1.4,0,0,.1,.38,.1,-.2,.2,-.2,-.6,.4,0,.1,.6,.9],[1,1.52,0,0,.2,.42,.03,.1,.6,.22,-2.8,.5,.05,.1,.2,.5]],
	[[.4,.6,.03,0,.04,.32,.24,-.6,0,-2.1,-1.7,.4,-1.0,.5,.9,.7],[.8,1.5,0,0,.13,.72,-.14,-.5,.2,-2.6,-2.3,.5,.1,.2,.4,.7],[1,1.52,0,0,.2,.84,.03,.1,.5,-2.85,.18,.6,.06,.14,.12,.4]],
	[[.5,.1,0,.3,0,.2,.2,-.5,0,-2.3,-1.9,.9,-.2,.2,.4,.4],[.7,0,.05,.5,-.42,.35,.2,.4,0,-1.,-.7,.5,-.1,.1,1.6,1.5],[.86,.02,0,.5,-.43,.4,.5,.8,0,-.4,-.3,.3,0,.1,1.6,1.5],[1,1.5,0,.5,.18,.7,.2,.1,.4,-2.8,.15,.4,-.5,-.4,1.2,1.1]],
	[[.09,-.08,0,0,.05,0,-.42,-.6,0,-.5,-.5,1.35,0,0,.05,.05],[.52,-.05,.05,0,.05,0,-.36,-.5,0,-.6,-.4,1.45,.05,-.05,.05,.05],[.72,-1.5,.05,0,.12,-.1,-.2,-.4,0,-.4,-.4,1.2,0,0,0,0],[1,-1.53,0,0,.19,-.1,-.05,-.1,.1,-.3,-.4,1.1,0,0,.1,.1]],
	[],
	[[.3,.05,.06,0,-.42,0,.3,.6,.1,-.2,-.3,.3,-.1,0,1.6,1.5],[.62,.2,0,0,-.52,0,.95,.6,.2,-.5,-.4,.4,-.2,.1,1.7,1.6],[1,1.3,0,0,.02,.3,.3,.4,.4,.1,-2.7,.9,-.2,.1,.8,.8]],
	[[.3,-1.9,.4,.6,0,0,-.3,-.4,.3,-2.6,-1.4,1.3,-.9,.4,.9,.3],[.62,-4.4,.2,1.1,0,0,.3,.3,-.3,-1.2,-2.4,1.4,.4,-1.,.6,1.3],[.86,-6.9,0,1.3,.1,0,0,.1,.2,-1.7,-.8,1.3,-.5,.1,.8,.4],[1,-7.81,0,1.3,.2,0,.06,.1,.5,.18,.05,1.3,-.3,.1,.6,.3]],
	[[1,.1,.3,0,-.03,0,1.5,.3,.4,-2.6,-2.2,.7,1.3,1.35,.2,.3]],
	[[.45,0,.9,.3,.12,0,.1,-.3,0,.4,-.4,0,0,0,0,0],[1,0,1.52,.4,.17,0,.02,.2,.3,.5,-.3,0,0,0,0,0]],
	[[.3,-.2,0,0,-.1,0,-.3,-.4,.1,-.6,-.5,.7,-.5,-.3,.8,.6],[.75,-.08,.03,0,-.62,0,-.12,.2,.2,-.2,-.3,.5,-1.35,-1.2,.5,.3],[1,-.1,.12,0,-.72,0,.02,.7,.3,-.1,-.2,.4,-1.42,-1.3,.25,.2]]]
const BLASTS=["BLAST","GRENADE","CHEMICAL FLASH","DELAY","SKILL","COUNTER","SHOCKWAVE"]
# Pitch, yaw and roll given to the trunk by a hit on the head, shoulder, belly,
# knee and by a round that rocks the whole body.
const THROWS=[Vector3(-3.2,.6,2.2),Vector3(-1.2,4.4,-1.6),Vector3(3.4,.8,-.5),Vector3(2.2,.6,-2.2),Vector3(-5.2,1.6,1.4)]
var rng=RandomNumberGenerator.new()
var chars={}
var tally={}

func setup(g):
	rng.seed=g.run_seed*17+g.room*131+77

static func plain(z):return z.kind!=8 and z.kind!=7

# ---- live hits

# Guns whose every round should rock a body.
const HEAVY=[2,4,5,10,11,14,15,16,17,22,25,29,30]
func struck(g,z,dir,amount,critical,source=""):
	var s=z.feel
	s.yaw=z.rotation.y
	# An Alpha never breaks step, but steady heavy fire rocks it.
	if z.kind==7:s.jar=minf(1.,s.get("jar",0.)+amount/maxf(1.,z.vitality)*7.+(.12 if critical else 0.))
	if z.kind==7 or dir.is_zero_approx() or s.has("enter"):return
	var tough=.45 if z.kind==6 or z.shield>0. or z.has_meta("elite") else 1.
	var power=clampf((.3+amount/maxf(1.,z.vitality)*1.5)*tough,.34,1.)
	if g.gun in HEAVY and source==g.GUNS[g.gun]:power=maxf(power,.74 if tough==1. else .5)
	if critical:power=minf(1.,power+.25)
	var facing=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	var front=1. if dir.dot(facing)<.2 else -1.
	var side=z.hit_side
	var kind=HEAD
	if not critical:
		if absf(side)>.42:kind=SHOULDER
		elif power>.72:kind=REEL if rng.randf()<.55 else KNEE
		elif power>.46:kind=KNEE if rng.randf()<.45 else GUT
		else:kind=SHOULDER if rng.randf()<.6 else GUT
	if s.has("hit"):
		var h=s.hit
		if h[1]<h[2]*.45 and h[3]>power*.8:return
	var sign_value=signf(side) if absf(side)>.1 else (1. if rng.randf()<.5 else -1.)
	s.hit=[kind,0.,.3+.36*power,power,front,sign_value]
	if z.breed>=0 or z.kind==8:return
	# The blow itself: the trunk is thrown, head and arms follow, all of it
	# comes home on the spring. See footwork.gd.
	var throw=power*(.7 if z.kind==6 else 1.)
	z.Footwork.kick(z,THROWS[kind]*Vector3(front,sign_value,sign_value)*throw)

func pose(g,z,dt):
	var s=z.feel
	if z.kind==7:
		var jar=s.get("jar",0.)
		if jar<.01:return
		s.jar=jar*exp(-dt*3.2)
		var way=signf(z.hit_side) if absf(z.hit_side)>.1 else 1.
		z.torso.rotation.z+=.15*way*jar
		z.torso.rotation.y+=.12*way*jar
		z.head.rotation.x-=.26*jar
		z.head.rotation.z+=.2*way*jar
		for i in 2:z.arms[i].rotation.z+=(i*2-1)*.22*jar
		return
	afflict(z)
	var lean=0.
	var k=z.knock.length()
	# Pushed, but not off its feet: one foot drags, the other hurries after.
	if z.breed<0 and z.kind!=8:
		var shoved=0.
		if k>1.6:shoved=clampf((k-1.4)*.3,0.,1.)*(1. if z.knock.dot(Vector2(sin(z.rotation.y),cos(z.rotation.y)))>0. else -1.)
		z.shove=lerpf(z.shove,shoved,1.-exp(-dt*(30. if absf(shoved)>absf(z.shove) else 11.)))
		if absf(z.shove)<.01:z.shove=0.
		else:z.torso.rotation.x+=.42*z.shove
	if k>5.2 and z.kind!=8 and z.breed<10 and not z.crippled:
		# A blast lifts the feet before the push runs out.
		var away=z.knock.dot(Vector2(sin(z.rotation.y),cos(z.rotation.y)))/k
		lean=clampf((k-5.2)*.13,0.,.95)*(1. if away>0. else -1.)
		z.position.y+=absf(lean)*.2
	z.rotation.x=lerpf(z.rotation.x,lean,1.-exp(-dt*(20. if lean else 9.)))
	if z.kind==8 or z.breed>9:
		if s.has("hit"):
			# The last frame of a flinch clears it: keep hold of it first.
			var struck=s.hit
			var e=envelope(s,dt)
			var way=struck[5]
			z.torso.rotation.z+=e*.42*way
			z.torso.rotation.y+=e*.3*way
			z.torso.position.y-=.09*maxf(0.,e)
			z.head.rotation.y-=e*.7*way
			z.head.rotation.x-=e*.4*struck[4]
		return
	if z.has_meta("hop"):
		vault(z,z.get_meta("hop")[2])
		return
	if not z.crippled and z.mutation<21 and z.mutation!=5 and s.get("gait",0):gait(z,s,1.-z.Footwork.showing(z))
	if not s.has("hit"):return
	var h=s.hit
	var e=envelope(s,dt)
	var f=h[4]
	var side=h[5]
	match h[0]:
		HEAD:
			z.head.rotation.x-=1.05*e*f
			z.head.rotation.z+=.62*e*side
			z.torso.rotation.x-=.46*e*f
		SHOULDER:
			z.torso.rotation.y+=1.05*e*side
			z.torso.rotation.z-=.24*e*side
			z.head.rotation.y-=.6*e*side
			var arm=z.arms[0 if side<0. else 1]
			arm.rotation.x-=.8*e*f
			arm.rotation.z+=1.05*e*side
		GUT:
			z.torso.rotation.x+=.72*e
			z.head.rotation.x-=.3*e
			for i in 2:z.arms[i].rotation.x+=.62*e
		KNEE:
			if z.crippled or z.mutation>=21:return
			e=maxf(0.,e)
			z.position.y-=.36*e*z.scale.y
			z.torso.rotation.x+=.42*e
			for i in 2:
				z.thighs[i].rotation.x-=(.95 if i==int(side>0.) else .5)*e
				z.calves[i].rotation.x+=(1.55 if i==int(side>0.) else 1.05)*e
		REEL:
			z.torso.rotation.x-=.88*e*f
			z.head.rotation.x+=.5*e*f
			for i in 2:z.arms[i].rotation.z+=(i*2-1)*.95*e
			if not z.crippled and z.mutation<21:z.thighs[int(side>0.)].rotation.x+=.72*e*f

func envelope(s,dt):
	var h=s.hit
	h[1]+=dt
	var u=h[1]/h[2]
	if u>=1.:
		s.erase("hit")
		return 0.
	# The blow arrives at once. The body swings back past its place and settles.
	var rise=.034/h[2]
	if u<rise:return h[3]*(.35+.65*u/rise)
	var v=(u-rise)/(1.-rise)
	return h[3]*cos(v*3.5)*pow(1.-v,1.2)

# Six ways to walk. The seed comes with the outfit, speed is untouched. `free`
# is what a blow in progress leaves over, so a stiff arm still strikes.
static func gait(z,s,free):
	var c=z.clock
	var move=z.stride_weight
	match s.gait:
		1:
			# The bad leg trails and the body falls onto the good one.
			var drag=int(s.seed%2)
			var load=maxf(0.,sin(c)*(1. if drag else -1.))*move
			z.position.y-=.05*load*z.scale.y
			z.torso.rotation.z+=(.1+.2*load)*(1. if drag else -1.)*free
			z.thighs[drag].rotation.x=lerpf(z.thighs[drag].rotation.x,.24,.72*free)
			z.calves[drag].rotation.x=lerpf(z.calves[drag].rotation.x,.06,.8*free)
		2:
			z.torso.rotation.x+=.3*free
			z.head.rotation.x-=.42*free
			for i in 2:z.arms[i].rotation.x+=.46*free
		3:
			for i in 2:
				z.arms[i].rotation.x=lerpf(z.arms[i].rotation.x,-1.72-.12*sin(c+i)-.05*z.lag_v.x,.8*free)
				z.arms[i].rotation.z*=1.-.65*free
			z.torso.rotation.x-=.14*free
		4:
			var dead=int(s.seed%2)
			z.arms[dead].rotation.x=lerpf(z.arms[dead].rotation.x,.1+.26*sin(c-1.1)*(.3+move)-.09*z.lag_v.x,.88*free)
			z.torso.rotation.z+=.17*(1. if dead else -1.)*free
			z.head.rotation.z-=.3*(1. if dead else -1.)*free
		5:
			# A fit: the jerk goes through the spring, so it never snaps back.
			var beat=sin(c*1.7+s.seed)
			if beat>.86:
				z.head.rotation.y+=.7*sin(c*23.)*(beat-.86)*7.*free
				z.torso.rotation.y+=.2*sin(c*19.)*(beat-.86)*7.*free
		6:
			z.torso.rotation.x-=.34*free
			z.head.rotation.x+=.25*free
			for i in 2:z.arms[i].rotation.x+=.34*free

static func vault(z,t):
	var up=sin(PI*clampf(t,0.,1.))
	z.torso.rotation.x+=.55*up
	for i in 2:
		z.arms[i].rotation.x=lerpf(z.arms[i].rotation.x,-1.75+1.2*t,up)
		z.thighs[i].rotation.x=lerpf(z.thighs[i].rotation.x,-1.45-.3*i,up)
		z.calves[i].rotation.x=lerpf(z.calves[i].rotation.x,1.75,up)

# Frost and char replace the shared material, so no extra surface is drawn.
func afflict(z):
	if z.frozen<=0. and z.has_meta("jolt"):z.remove_meta("jolt")
	var want="ice" if z.frozen>.25 and not z.has_meta("jolt") else ("burn" if z.burning>.1 else "")
	if want!=z.feel.get("coat",""):coat(z,want)

func coat(z,want):
	z.feel.coat=want
	var mat=null
	if want:
		if not chars.has(want):
			var m=ShaderMaterial.new()
			m.shader=preload("res://old/remains.gdshader")
			m.set_shader_parameter("mode",["ice","burn","char","acid"].find(want))
			chars[want]=m
		mat=chars[want]
	wear(z.pivot,mat)

func wear(node,mat):
	if node is MeshInstance3D:node.material_override=mat
	for c in node.get_children():
		if c is Node3D:wear(c,mat)

# ---- deaths

func cause(g,z,amount,source,shot):
	if z.kind==8 or z.breed>9:return HOUND
	if z.frozen>.12 and z.kind!=7:return ICE
	if source in ["ARC","WET ARC"] or shot and g.gun in [18,28]:return SHOCK
	if z.burning>0. or source=="FIRE" or shot and g.gun in [3,27]:return FIRE
	if source in BLASTS or shot and g.gun in [15,16,30] or z.knock.length()>8.5 and amount>=70 and not shot:return BLAST
	if z.poison>0. or source=="TOXIN":return ACID
	return -1

func died(g,z,dir,amount,source,critical):
	var s=z.feel
	z.Footwork.settle(z)
	if not z.visible or s.has("enter") and s.enter[0]=="car":return
	var shot=source==g.GUNS[g.gun]
	var facing=Vector2(sin(s.get("yaw",z.rotation.y)),cos(s.get("yaw",z.rotation.y)))
	var behind=dir.dot(facing)>.25
	if behind or dir.is_zero_approx():z.rotation.y=s.get("yaw",z.rotation.y)
	var style=cause(g,z,amount,source,shot)
	var roll=rng.randf()
	if style<0:
		if z.crippled or z.mutation==27:style=SLUMP
		elif critical:style=DROP
		elif behind:style=FACE if roll<.7 else KNEES
		elif g.shot_limit(g.flat(z),dir,1.25)<1.12:style=WALL
		elif amount>=z.vitality*.8 or g.gun in [2,4,11,14,26,29,32] and shot:style=BACK
		elif absf(z.hit_side)>.4:style=SPIN
		else:style=[KNEES,BACK,DROP,FACE][int(roll*3.99)]
	elif (z.crippled or z.mutation==27) and style!=ICE:style=SLUMP
	if z.kind==7 and style in [SPIN,ICE,WALL]:style=KNEES
	tally[ENDS[style]]=tally.get(ENDS[style],0)+1
	var length=LENGTH[style]*(1.35 if z.kind in [6,7] else rng.randf_range(.92,1.12))
	var start=grab(z)
	s.end={"style":style,"t":0.,"len":length,"from":start,"yaw":z.rotation.y,"p":g.flat(z),"side":1. if roll<.5 else -1.,"next":0.,"rest":0.,"lift":clampf(amount*.012,.5,1.5)}
	z.rotation.x=0.
	if style==WALL:
		var reach=g.shot_limit(g.flat(z),dir,1.25)
		s.end.p+=dir*(reach-.36)
		z.knock=Vector2.ZERO
	elif style in [DROP,SHOCK,ICE,ACID,FIRE,SLUMP]:z.knock*=.14
	elif style==KNEES:z.knock*=.3
	elif style==FACE:z.knock=dir*minf(3.4,z.knock.length()*.5)
	match style:
		FIRE:coat(z,"burn")
		ICE:coat(z,"ice")
		_:
			if s.get("coat",""):coat(z,"")
	speak(g,z,style)

func speak(g,z,style):
	var at=g.flat(z)-g.flat(g.player)
	if style==ICE:
		g.sound.warning("crack_ice",at,-17.)
		return
	var key="die_hound" if z.kind==8 or z.breed in [10,11,18] else ("die_heavy" if z.kind in [6,7] else "die")
	if z.breed>11:key=g.sound.LAST_CRY.get(z.breed,key)
	g.sound.warning(key,at,-16. if z.kind!=7 else -7.,rng.randf_range(.86,1.16)*(1.18 if style==FIRE else 1.))
	if style==SHOCK:g.sound.warning("shock",at,-19.,1.2)
	if style==ACID:g.sound.warning("sizzle",at,-16.)

static func joint(z,node,home):return node!=null and is_instance_valid(node) and node.get_parent()==home

# Current angles in the order of a key row.
func grab(z):
	var row=[0.,z.rotation.x,z.rotation.z,0.,0.,0.,z.torso.rotation.x,z.head.rotation.x,z.head.rotation.z]
	if z.kind==8:return row+[z.arms[0].rotation.x,z.arms[1].rotation.x,0.,0.,0.,0.,0.]
	return row+[z.arms[0].rotation.x,z.arms[1].rotation.x,absf(z.arms[1].rotation.z),z.thighs[0].rotation.x,z.thighs[1].rotation.x,z.calves[0].rotation.x,z.calves[1].rotation.x]

# One row for all of them: the caller uses it up before the next body falls.
static var between=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.]
static func blend(a,b,w):
	for i in 16:between[i]=a[i]+(b[i]-a[i])*w
	return between

func fall(g,z,dt):
	var e=z.feel.get("end")
	if e==null:return false
	var ground=g.arena.terrain
	z.fall=minf(1.,z.fall+dt/e.len)
	if e.has("still"):
		if ground.changed:z.position.y=ground.height(g.flat(z))+e.still
		return true
	if z.flesh and z.flesh.sink(g,self,e,dt):return true
	e.t+=dt
	var u=minf(1.,e.t/e.len)
	var row=e.from
	if e.style==ICE:
		# A frozen body keeps its pose and tips over like a statue.
		row=e.from.duplicate()
		var fallen=pow(clampf((u-.36)/.5,0.,1.),2.4)
		row[1]=-1.5*fallen
		row[4]=.17*fallen
	else:
		var before=e.from
		for key in KEYS[e.style]:
			if u<=key[0]:
				var w=(u-before[0])/maxf(.001,key[0]-before[0])
				# Knocked at once, then slowly over, then down hard.
				if is_same(before,e.from):w=1.-pow(1.-w,2.2)
				else:w=w*w*(3.-2.*w) if key[0]<.7 else pow(w,2.3)
				row=blend(before,key,w)
				break
			before=key
			row=key
	apply(z,row,e)
	var step=int(u>.55)+int(u>.8)+int(u>=1.)
	if step>e.get("dull",0):
		e["dull"]=step
		dull(z.pivot,step)
	if z.knock!=Vector2.ZERO:
		e.p=g.resolve(e.p+z.knock*dt,.24) if g.arena.walls.size()<900 else e.p+z.knock*dt
		z.knock=z.knock.move_toward(Vector2.ZERO,dt*(16. if e.style!=BLAST else 9.))
	var f=Vector2(sin(e.yaw),cos(e.yaw))
	var at=e.p+f*row[5]*z.scale.x
	var lift=row[4]*z.scale.y
	if e.style==BLAST:lift+=sin(PI*minf(1.,u/.84))*e.lift
	var flop=0.
	if u>=1. and e.style not in [SLUMP,WALL]:
		# Dead weight: up a hand's breadth, down again, and the limbs last.
		flop=sin(PI*minf(1.,e.rest/BOUNCE))*(1. if e.style!=HOUND else .6)
		lift+=.075*flop*z.scale.y
		loll(z,e,flop)
	z.position=g.world(at,ground.height(at)+lift)
	# The hips let go of whatever step or blow they were in.
	if z.breed<0:
		var hip=z.pivot.position
		var loose=exp(-dt*16.)
		z.pivot.position=Vector3(hip.x*loose,hip.y*loose if absf(hip.y)<.4 else hip.y,hip.z*loose)
	z.rotation.y=e.yaw+row[3]*e.side
	effects(g,z,e,u,dt)
	if u>=1.:
		e.rest+=dt
		if e.rest>(1.5 if e.style in [FIRE,SHOCK,ACID] else BOUNCE):e.still=lift-.075*flop*z.scale.y
	return true

# A body that has come down takes a darker copy of its own paint, in three
# steps. The copies are shared by everybody, so nothing is added to draw.
const REST=[1.,.86,.74,.62]
static var paler={}
static func resting(mat,step):
	if not mat is ShaderMaterial or mat.shader!=Paint.SURFACE:return null
	var key=[mat.get_meta("alive",mat).get_instance_id(),step]
	if not paler.has(key):
		var m=mat.duplicate()
		m.set_meta("alive",mat.get_meta("alive",mat))
		m.set_shader_parameter("paint_rest",REST[step])
		paler[key]=m
	return paler[key]
static func dull(node,step):
	if node is MeshInstance3D and node.mesh:
		for i in node.mesh.get_surface_count():
			var m=resting(node.mesh.surface_get_material(i),step)
			if m:node.set_surface_override_material(i,m)
	for c in node.get_children():
		if c is Node3D:dull(c,step)

const BOUNCE=.24
func loll(z,e,flop):
	if z.breed>9 or z.kind==8:return
	if joint(z,z.head,z.torso):z.head.rotation.z+=.2*flop*e.side
	for i in 2:
		if joint(z,z.arms[i],z.torso):z.arms[i].rotation.x+=(.24+.14*i)*flop*(1. if z.rotation.x>0. else -1.)
		if joint(z,z.thighs[i],z.pivot):z.thighs[i].rotation.x-=(.16-.07*i)*flop

func apply(z,row,e):
	z.rotation.x=row[1]
	z.rotation.z=row[2]*e.side
	if not joint(z,z.torso,z.pivot):return
	z.torso.rotation=z.torso.rotation.lerp(Vector3(row[6],0,0),.3)
	z.torso.rotation.x=row[6]
	if joint(z,z.head,z.torso):
		z.head.rotation.x=row[7]
		z.head.rotation.z=row[8]*e.side
	if z.breed>9:
		(preload("res://old/beast_rig.gd") if z.breed<20 else preload("res://old/horror_rig.gd")).lie(z,minf(1.,e.t/e.len))
		return
	if z.kind==8:
		for i in z.arms.size():z.arms[i].rotation.x=row[9+i%2]
		return
	var jitter=0.
	if e.style==SHOCK and e.t<e.len+1.1:jitter=sin(e.t*71.)*.2*(1. if e.t<e.len*.6 else .5*maxf(0.,sin(e.t*9.)))
	if e.style==FIRE and e.t<e.len*.62:jitter=sin(e.t*15.)*.62
	for i in 2:
		if joint(z,z.arms[i],z.torso):z.arms[i].rotation=Vector3(row[9+i]+jitter*(1.-2.*i),0.,(i*2-1)*(row[11]+absf(jitter)*.4))
		if joint(z,z.thighs[i],z.pivot):z.thighs[i].rotation=Vector3(row[12+i]+(jitter*(i*2-1)*.6 if e.style==FIRE else jitter*.3),0,0)
		if joint(z,z.calves[i],z.thighs[i]):z.calves[i].rotation.x=row[14+i]
	if e.style==ACID:
		var melt=smoothstep(.45,1.,e.t/e.len)
		z.pivot.scale=e.get_or_add("size",z.pivot.scale)*Vector3(1.+.22*melt,1.-.34*melt,1.-.42*melt)

func effects(g,z,e,u,dt):
	e.next-=dt
	if e.has("hit")==false and u>.8 and e.style not in [SLUMP,WALL]:
		e.hit=true
		var at=g.flat(z)
		g.pyro.emit(g.Pyro.DUST,g.surface(at,.12),Vector3(0,.35,0),1.1*z.scale.x,.5,.04,.5)
		g.sound.warning(g.sound.FALL.get(g.feel.ambience.surface(g,at),"thud"),at-g.flat(g.player),(-20. if z.kind not in [6,7] else -12.),rng.randf_range(.86,1.2))
		if e.style==ICE:crumble(g,z)
	if e.next>0.:return
	e.next=.13 if not g.reduced else .24
	var body=z.position+Vector3.UP*(1.1 if u<.6 else .45)
	var off=Vector3(rng.randf_range(-.3,.3),rng.randf_range(-.2,.3),rng.randf_range(-.3,.3))
	match e.style:
		FIRE:
			if u<.95:g.pyro.flame(body+off,.62)
			elif not e.has("ash"):
				e.ash=true
				coat(z,"char")
			g.pyro.smoke(body+off+Vector3.UP*.5,.55+.35*u,Vector3(-.5,1.3,.1))
		SHOCK:
			if u<.55 or rng.randf()<.35:
				var tip=body+off*3.
				g.beam(body+off,tip,.035,"9fe3ff",.09)
				g.beam(tip,tip+off.cross(Vector3.UP)*1.6,.024,"e8fbff",.07)
			elif u>=1.:g.pyro.smoke(body,.34,Vector3(-.2,.8,0))
		ACID:
			if not e.has("rot") and u>.4:
				e.rot=true
				coat(z,"acid")
			g.particle(body+off,Vector3(off.x,1.1,off.z),.06+.05*rng.randf(),"b7dc46",.7,false)

func crumble(g,z):
	for part in [z.head,z.arms[0],z.arms[1]]:
		if not joint(z,part,z.torso) or not part.visible or rng.randf()<.3:continue
		part.reparent(g.level)
		g.arena.wreckage.launch(g,part,Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(1.2,3.),2.2,0.,.16)
	g.sound.warning("crack_ice",g.flat(z)-g.flat(g.player),-13.,1.2)
	for i in (6 if g.reduced else 15):
		var v=Vector2.from_angle(i*2.4)*rng.randf_range(1.,4.6)
		g.particle(z.position+Vector3.UP*.3,g.world(v,rng.randf_range(1.,3.6)),rng.randf_range(.06,.15),"c9eef6" if i%3 else "8cc6da",1.4,true)
