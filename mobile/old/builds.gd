extends RefCounted
# Body types of ordinary infected, so a crowd of twenty is not one man twenty
# times over. A type is a set of scales and offsets on the nodes a body already
# has, a warp baked into the shared trunk mesh, and a lean on top of the walk:
# no extra node, no extra draw call. Rules and hit width never read this file.
const G=preload("res://old/growths.gd")
enum {PLAIN,FAT,GAUNT,BENT,BROAD,SMALL,LEGS,STUMP,SPRINT,SPIT}
# size of the whole body; head size and place; shoulders wide, thick, long;
# hips apart, thigh, shin.
const SHAPE=[
	[Vector3.ONE,1.,Vector3.ZERO,1.,1.,1.,1.,1.,1.],
	[Vector3(1.2,.97,1.22),.92,Vector3(0,-.04,.02),1.34,1.24,.94,1.6,1.42,.86],
	[Vector3(.85,1.24,.85),.86,Vector3(0,.09,.03),.92,.7,1.26,.86,.7,1.],
	[Vector3(1.02,.97,1.04),.96,Vector3(0,-.13,.17),1.,1.,1.16,1.12,.98,1.],
	[Vector3(1.04,.94,1.02),.86,Vector3(0,-.14,.03),1.46,1.56,1.1,1.28,1.12,.92],
	[Vector3(.86,.74,.86),1.3,Vector3(0,.0,.01),.94,.92,.98,.95,.95,1.],
	[Vector3(.98,1.,.98),.9,Vector3(0,-.02,.02),.92,.8,1.,1.62,1.66,1.1],
	[Vector3(1.,1.04,1.),1.,Vector3.ZERO,1.,1.12,1.14,1.,1.,1.],
	[Vector3(.9,1.03,.92),.9,Vector3(0,-.06,.1),.94,.78,1.04,.95,.82,.95],
	[Vector3(1.03,1.,1.06),1.02,Vector3(0,.02,.03),1.12,.82,1.05,1.3,1.08,.9]]
# trunk pitch, head pitch, roll of the walk, arms apart, arm pitch, how far the
# hips sink.
const STANCE=[
	[0.,0.,0.,0.,0.,0.],
	[-.34,.12,.17,.36,.16,0.],
	[-.2,.24,.03,-.04,.26,0.],
	[.52,-.46,.05,.08,-.3,.03],
	[.06,-.02,.12,.34,.1,.02],
	[-.12,.02,.08,.34,-.62,0.],
	[.04,.05,.15,.12,.16,0.],
	[.05,0.,.07,.1,0.,0.],
	[.3,-.34,.02,.34,1.55,.05],
	[-.44,-.2,.05,.46,.42,0.]]
const BAKED=[FAT,GAUNT,BENT,BROAD,LEGS,STUMP,SPRINT,SPIT]
# Who may have which. A walker can be anybody, the others stay with their role:
# the heavy one is thick, the quick one thin with its arms thrown back, the
# spitter leans away from its own throat.
const CAST={0:[PLAIN,FAT,GAUNT,BENT,STUMP,BROAD,SMALL,PLAIN,LEGS],2:[FAT,BROAD,LEGS],3:[SPRINT],4:[BENT,PLAIN,STUMP,GAUNT],5:[SPIT]}

static func pick(z,id,seed_):
	if z.mutation or id>0 or z.kind>5:return PLAIN
	var list=CAST[0] if id==0 or z.kind==1 else CAST[z.kind]
	return list[seed_/13%list.size()]

static func fit(g,z,b,seed_):
	var r=SHAPE[b]
	z.build=b
	z.stub=-1
	z.pivot.scale=r[0]*Vector3(1.,[1.,1.04,.97,1.02][seed_/11%4],1.)
	var hair=z.head.scale
	z.head.scale=hair*r[1]
	z.head.position=Vector3(0,.805,.067)+r[2]
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.285*s*r[3],.533,0)
		z.arms[i].scale=Vector3(r[4]/z.torso.scale.x,r[5],r[4])
		z.thighs[i].position.x=.143*s*r[6]
		z.thighs[i].scale=Vector3(r[7],1.,r[7])
		z.calves[i].scale=Vector3(r[8],1.,r[8])
	if b==STUMP and not z.lost:
		# Lost long ago. A picture only: to every rule this arm is still there.
		var i=seed_/5%2
		var node=z.arms[i]
		var id=node.get_meta("salvage")[1]+"#fore-"
		var mesh=g.feel.Sever.mesh(g.arena.wreckage,id)
		if mesh:
			node.mesh=mesh
			node.set_meta("salvage",["body",id])
			z.stub=i

# After the common walk, before a blow. Six numbers and two waves.
static func pose(z)->void:
	if z.crippled:return
	var r:Array=STANCE[z.build]
	var c:float=z.clock
	var w:float=z.stride_weight
	var trunk:Node3D=z.torso
	var roll:float=r[2]*cos(c)*w
	trunk.position.y-=r[5]
	trunk.rotation.x+=r[0]+.03*absf(sin(c))*w
	trunk.rotation.z+=roll
	z.head.rotation.x+=r[1]
	z.head.rotation.z-=roll*.7
	for i in 2:
		var arm:Node3D=z.arms[i]
		arm.rotation.x+=r[4]
		arm.rotation.z+=(i*2-1)*(r[3]+.4*roll)
	if z.stub>=0:
		var s:=1. if z.stub else -1.
		trunk.rotation.z+=.17*s
		trunk.rotation.y+=.22*s
		z.arms[z.stub].rotation.x=.25+.3*sin(c)*w

# A body with a stump strikes with the arm it has.
static func strike(z,way):
	z.blow_kind=way
	z.lead=-1. if z.stub else 1.

# --- the trunk ----------------------------------------------------------------

static func bump(x:float,at:float,wide:float)->float:
	var d:=(x-at)/wide
	return exp(-d*d)

# Moves every corner of a finished trunk, so whatever is worn goes along.
static func bake(g,b,cloth,skin):
	match b:
		BENT:
			g.solid(Vector3(.05,.54,-.2),Vector3(.6,.5,.5),cloth,.62,Vector3(-.25,.1,.12),8)
			for j in 5:g.solid(Vector3(.05+.02*sin(j*2.),.3+.13*j,-.42+.1*absf(j-2)),Vector3(.09,.1,.12),Color(cloth).darkened(.25),.5,Vector3(-.3,0,0),5)
		BROAD:g.solid(Vector3(0,.63,-.03),Vector3(.52,.3,.4),cloth,.62,Vector3(.12,0,0),8)
		STUMP:
			# Whoever took the arm also left the fence post in.
			g.rod(Vector3(.05,.16,.2),Vector3(-.16,1.02,-.66),.05,"8a6a48",.9,5)
			g.solid(Vector3(-.17,1.06,-.7),Vector3(.18,.2,.16),"9b7a54",.4,Vector3(-.7,0,.2),4)
			g.solid(Vector3(-.03,.5,-.2),Vector3(.24,.24,.1),"6d2019",.6,Vector3.ZERO,6)
		GAUNT:
			g.rod(Vector3(0,.6,-.01),Vector3(0,.86,.08),.075,skin,.86,7)
			g.solid(Vector3(0,.88,.1),Vector3(.13,.12,.13),skin)
	var v:PackedVector3Array=g.vertices
	for i in v.size():
		var p:=v[i]
		match b:
			FAT:
				var w:=bump(p.y,.15,.27)
				var front:=smoothstep(-.02,.17,p.z)
				p.x*=1.14+.62*w
				p.z=p.z*(1.14+.36*w)+.3*w*front
				p.y-=.17*w*front
			GAUNT,SPRINT:
				var w:=bump(p.y,.28,.17)
				var k:=1. if b==GAUNT else .7
				p.x*=1.-k*(.1+.26*w)
				p.z*=1.-k*(.12+.24*w)
			BROAD:
				var w:=smoothstep(.28,.56,p.y)
				p.x*=1.+.36*w
				p.z*=1.04+.3*w
			LEGS:
				var w:=1.-smoothstep(.02,.32,p.y)
				p.x*=.9+.5*w
				p.z*=.92+.46*w
			SPIT:
				var w:=bump(p.y,.16,.2)
				p.x*=1.+.2*w
				p.z=p.z*1.08+.12*w*smoothstep(0.,.17,p.z)
		v[i]=p
	g.vertices=v
	var n:PackedVector3Array=g.normals
	for i in range(0,v.size(),3):
		var up:=(v[i+2]-v[i]).cross(v[i+1]-v[i]).normalized()
		for j in 3:n[i+j]=up
	g.normals=n
	match b:
		FAT:
			# The shirt gave up a while ago.
			g.solid(Vector3(0,-.04,.23),Vector3(.7,.32,.64),skin,.96,Vector3(.12,0,0),9)
			g.solid(Vector3(0,-.02,.56),Vector3(.07,.07,.03),Color(skin).darkened(.4),.7,Vector3.ZERO,6)
			g.solid(Vector3(0,.68,.02),Vector3(.36,.2,.36),skin,.8,Vector3.ZERO,8)
		SPIT:
			g.solid(Vector3(0,.63,.2),Vector3(.46,.42,.4),"96a348",.72,Vector3(.2,0,0),9)
			for j in 4:g.rod(Vector3(-.12+.08*j,.8,.24),Vector3(-.17+.11*j,.46,.36),.016,"4d5a20",.8,4)
			for s in [-1,1]:g.solid(Vector3(.22*s,.7,.06),Vector3(.2,.24,.24),"a8b255",.7,Vector3(0,0,.2*s),7)
