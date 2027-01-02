extends RefCounted
# Sixteen class skills, each with its own shapes, motion and sound. Shapes are
# small flat-shaded meshes drawn as one batch per kind, only while in use.
# No rings: areas are told by what flies, falls or grows inside them.
const Geo=preload("res://old/geometry.gd")
enum {SHARD,CROSS,SLAB,CARD,CHEVRON,SPIKE,HAND,COIN,GEAR,ROCKET,BRACKET,BOLT,CLAW,PUFF}
const CAP=72
const HUE=["ff8a2a","ffd04a","53d8ee","9ccf5a","b9c4c8","b6d84c","ff4b3a","ff7a26","8ff0a4","e02a24","b684e8","a8de3c","86b8ff","6fd2ff","f0b84a","ff5fa8"]
const SOUND=["pw_power","pw_tech","pw_tech","radio","pw_slam","pw_dark","pw_ghost","pw_slam","pw_heal","pw_power","pw_dark","sizzle","pw_ghost","shock","pw_coin","pw_coin"]
const PITCH=[1.12,.8,1.3,1.,.82,1.25,1.4,1.15,1.,.72,.78,.8,1.,.86,.85,1.15]
static var meshes={}
static var paint
var groups={}
var rows=[]
var ghosts=[]
var rng=RandomNumberGenerator.new()
var wait=0.
var step=0
var charge=0.
var air
var base=Vector3.ZERO

func setup(g):
	rng.seed=g.run_seed*7+g.room*19+11
	groups={}
	rows=[]
	ghosts=[]
	wait=0.

static func shape(kind):
	if meshes.has(kind):return meshes[kind]
	var g=Geo.new()
	var w=Color.WHITE
	match kind:
		SHARD:g.solid(Vector3.ZERO,Vector3(.3,1.,.16),w,.05,Vector3.ZERO,3,Vector3(.1,0,0))
		CROSS:
			g.box(Vector3.ZERO,Vector3(.32,1.,.24),w)
			g.box(Vector3.ZERO,Vector3(1.,.32,.24),w)
		SLAB:
			g.solid(Vector3.ZERO,Vector3(1.,1.3,.17),w,.72,Vector3.ZERO,8)
			g.box(Vector3(0,.12,.09),Vector3(.66,.1,.06),Color(.45,.45,.48))
			for s in [-1,1]:g.solid(Vector3(s*.33,-.4,.1),Vector3(.12,.12,.06),Color(.4,.4,.42))
		CARD:
			g.box(Vector3.ZERO,Vector3(.7,1.,.05),w)
			g.solid(Vector3(0,0,.03),Vector3(.3,.03,.42),Color(.75,.12,.16),1.,Vector3(PI*.5,0,0),4)
		CHEVRON:
			for s in [-1,1]:g.box(Vector3(s*.24,0,0),Vector3(.62,.24,.12),w,Vector3(0,0,-s*.72))
		SPIKE:
			g.rod(Vector3(0,-.5,0),Vector3(.09,.1,0),.13,w,.72,6)
			g.rod(Vector3(.09,.1,0),Vector3(.3,.62,0),.094,w,.05,6)
		HAND:
			g.rod(Vector3(0,-.62,0),Vector3(0,.02,0),.075,w,.8,5)
			g.solid(Vector3(0,.12,0),Vector3(.26,.24,.12),w,1.15)
			for i in 4:
				g.rod(Vector3(-.12+i*.08,.22,0),Vector3(-.17+i*.115,.42,.05),.035,w,.8,4)
				g.rod(Vector3(-.17+i*.115,.42,.05),Vector3(-.17+i*.115,.55,.19),.028,w,.3,4)
			g.rod(Vector3(.12,.1,0),Vector3(.29,.27,.08),.035,w,.4,4)
		COIN:g.rod(Vector3(0,0,-.05),Vector3(0,0,.05),.5,w,1.,8)
		GEAR:
			g.rod(Vector3(0,0,-.09),Vector3(0,0,.09),.36,w,1.,8)
			for i in 6:g.box(Vector3(cos(i*TAU/6)*.42,sin(i*TAU/6)*.42,0),Vector3(.2,.18,.16),w,Vector3(0,0,i*TAU/6))
		ROCKET:
			g.rod(Vector3(0,-.5,0),Vector3(0,.25,0),.13,Color(.42,.45,.36),1.,7)
			g.rod(Vector3(0,.25,0),Vector3(0,.55,0),.13,w,.05,7)
			for i in 3:g.box(Vector3(cos(i*2.1)*.16,-.42,sin(i*2.1)*.16),Vector3(.2,.2,.03),w,Vector3(0,-i*2.1,0))
		BRACKET:
			g.box(Vector3(.25,.5,0),Vector3(.5,.11,.08),w)
			g.box(Vector3(0,.28,0),Vector3(.11,.55,.08),w)
		BOLT:g.solid(Vector3.ZERO,Vector3(.09,1.,.09),w,.5,Vector3.ZERO,4)
		CLAW:
			var last=Vector3(-.5,.28,0)
			for i in 5:
				var x=-.3+i*.2
				var p=Vector3(x,.28-.9*(x+.5)*(x+.5),0)
				g.rod(last,p,[.03,.07,.09,.075,.04][i],w,[2.,1.3,.9,.6,.05][i],4)
				last=p
	# Bake a fixed key light, so the shapes stay readable without shading.
	var sun=Vector3(-.4,.82,.42).normalized()
	for i in g.colors.size():
		var c=g.colors[i]
		var lit=.58+.5*maxf(0.,g.normals[i].dot(sun))
		g.colors[i]=Color(minf(1.,c.r*lit*1.08),minf(1.,c.g*lit*1.08),minf(1.,c.b*lit*1.08))
	var mesh=g.mesh()
	if not paint:
		paint=StandardMaterial3D.new()
		paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.vertex_color_use_as_albedo=true
		paint.vertex_color_is_srgb=true
		paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0,paint)
	meshes[kind]=mesh
	return mesh

func group(g,kind):
	if groups.has(kind):return groups[kind]
	var node=MultiMeshInstance3D.new()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=shape(kind)
	mm.instance_count=CAP
	mm.visible_instance_count=0
	node.multimesh=mm
	g.level.add_child(node)
	groups[kind]=mm
	return mm

# Row: shape, place, velocity, turn, spin, size, age, life, colour, follow, gravity
func add(kind,p,v,turn,spin,size,life,tint,follow=false,gravity=0.,delay=0.):
	if kind==PUFF:
		# Soft smoke from the shared batch. It cannot follow, so it starts at the hero.
		var thick=clampf(Color(tint).a*1.5,.3,.8)
		air.puff(p+(base if follow else Vector3.ZERO),v,2.,size*.9,size*2.6,life*1.25,Color(tint).srgb_to_linear(),thick,1.5,.1,.35,0.,delay)
		return
	if rows.size()>150:return
	rows.append([kind,p,v,turn,spin,size if size is Vector3 else Vector3.ONE*size,-delay,life,Color(tint),follow,gravity])

func scatter(g):return .5 if g.reduced else 1.
func dir(a,r,y=0.):return Vector3(cos(a)*r,y,sin(a)*r)

func cast(g,job,ult):
	air=g.air
	base=g.player.position
	var p=g.surface(g.flat(g.player))
	var c=HUE[job]
	var big=1.35 if ult else 1.
	var n=func(count):return maxi(3,roundi(count*scatter(g)*big))
	var aim=g.world(g.aim)
	var yaw=atan2(g.aim.x,g.aim.y)
	g.sound.play(SOUND[job],-7. if ult else -10.,PITCH[job])
	g.feel.buzz(g,"skill",1.3 if ult else 1.)
	step=0
	wait=0.
	match job:
		0:
			for i in n.call(7):add(CHEVRON,Vector3(0,.5+i*.34,0),Vector3(0,1.4,0),Vector3(-.3,yaw,0),Vector3.ZERO,.72-.05*i,.75,c,true,0.,i*.05)
			for i in n.call(12):add(SHARD,dir(i*2.4,.5,1.),dir(i*2.4,3.4,2.5),Vector3(0,i,0),Vector3(7,0,5),.24,.7,"ffd27a",true,7.)
		1:
			var at=p+aim*1.9
			for i in 4:
				for j in 3:add(BOLT,at+dir(PI*.25+i*PI*.5,1.,.35+j*.7),Vector3.ZERO,Vector3(PI*.5 if j else 0.,PI*.25+i*PI*.5,0),Vector3.ZERO,Vector3(.7,1.35 if j else 2.,.7),1.25,c,false,0.,j*.08)
			for i in n.call(6):add(GEAR,at+dir(i*1.05,.35,2.4),dir(i*1.05,1.2,-2.6),Vector3(0,i,0),Vector3(0,0,6),.42,.9,"c98a34",false,0.,.1*i)
		2:
			for i in n.call(9):add(BOLT,p+dir(i*2.4,.4+.35*i,.4),Vector3(0,9.,0),Vector3.ZERO,Vector3.ZERO,Vector3(.8,2.2,.8),.7,c,false,0.,i*.04)
			for i in 4:add(BRACKET,p+dir(i*PI*.5+.78,1.3,1.8),dir(i*PI*.5+.78,-.9),Vector3(0,yaw,i*PI*.5),Vector3.ZERO,.7,.9,c)
		3:
			for i in n.call(5):add(CHEVRON,Vector3(0,2.7+i*.42,0),Vector3.ZERO,Vector3(0,0,PI),Vector3.ZERO,1.05-.12*i,1.3,"f3e3a1" if i%2 else c,true,0.,i*.07)
			for i in n.call(14):add(PUFF,p+aim*1.8+Vector3(0,.2,0),Vector3(rng.randf_range(-.4,.1),1.6+.13*i,rng.randf_range(-.2,.2)),Vector3(i,i*2.,0),Vector3(.5,.7,0),.5+.05*i,1.5,Color(c,.6),false,0.,i*.07)
		4:
			for i in 4:add(SLAB,Vector3(sin(yaw+i*PI*.5)*1.05,2.6,cos(yaw+i*PI*.5)*1.05),Vector3(0,-9.,0),Vector3(0,yaw+i*PI*.5,0),Vector3.ZERO,Vector3(1.15,1.05,1.),.19,"a8b2b5",true)
			for i in n.call(12):add(SHARD,p+dir(i*2.4,.8,.1),dir(i*2.4,4.5,3.2),Vector3(i,0,i),Vector3(6,3,0),.4,.9,"8b7a5e",false,11.,.17)
			for i in 7:g.pyro.emit(g.Pyro.DUST,p+dir(i*.9,1.1,.1),dir(i*.9,2.2,.5),1.6,.8,.04,.7)
		5:
			for i in n.call(13):add(SPIKE,p+dir(i*2.4,.75+.21*i,.1),Vector3(0,.7,0),Vector3(.4*sin(i),-i*2.4,-.4),Vector3.ZERO,Vector3(1.2,1.5+.3*(i%3),1.2),.95,"dccfa4" if i%3 else c,false,0.,.04*i)
			for i in n.call(9):add(PUFF,p+dir(i*2.1,.5,.5),dir(i*2.1,2.3,.9),Vector3(i,i,0),Vector3(1,1,0),.55,.9,Color("9c4f8f" if i%2 else c,.55))
		6:
			var from=Vector3(0,1.25,0)
			for i in 7:add(BOLT,from+aim*(1.2+i*2.),Vector3.ZERO,Vector3(PI*.5,yaw,0),Vector3.ZERO,Vector3(.42,1.8,.42),.8,c,true,0.,i*.025)
			for z in g.enemies:
				if not z.visible or g.flat(z).distance_squared_to(g.flat(g.player))>(196. if ult else 90.):continue
				for i in 4:add(BRACKET,z.position+Vector3(0,1.15*z.scale.y,.2)+Vector3(cos(i*PI*.5+2.36),sin(i*PI*.5+2.36),0)*1.25,Vector3(cos(i*PI*.5+2.36),sin(i*PI*.5+2.36),0)*-.75,Vector3(0,0,i*PI*.5),Vector3.ZERO,.55,1.,c)
		7:
			for i in n.call(7):
				add(ROCKET,p+dir(i*2.4,.5,.8),Vector3(cos(i*2.4)*1.6,11.+i,sin(i*2.4)*1.6)+aim*2.,Vector3(aim.z*.2,0,-aim.x*.2),Vector3.ZERO,.8,.62,"d9432b",false,0.,i*.07)
				g.pyro.smoke(p+dir(i*2.4,.5,.6),.8,Vector3(cos(i*2.4)*.6,1.2,sin(i*2.4)*.4))
			for i in n.call(5):add(CHEVRON,p+aim*(2.4+i*.9)+Vector3(0,.25,0),Vector3.ZERO,Vector3(-PI*.5,yaw+PI,0),Vector3.ZERO,.95,.9,"ffcf3a" if i%2 else "2c2a28",false,0.,i*.06)
		8:
			for i in n.call(11):add(CROSS,p+dir(i*2.4,.55+.2*i,.2),Vector3(0,1.5+.2*(i%3),0),Vector3.ZERO,Vector3(0,2.2,0),.34+.07*(i%3),1.5,c if i%3 else "f6fff2",false,0.,.05*i)
			add(CROSS,Vector3(0,2.9,0),Vector3(0,.35,0),Vector3.ZERO,Vector3(0,1.5,0),1.05,1.2,"f6fff2",true)
		9:
			for i in 3:add(CLAW,Vector3(0,1.+.34*i,0)+aim*.85,aim*3.4,Vector3(-.4,yaw+PI*.5+.2,.75-.32*i),Vector3.ZERO,2.1*big,.42,c if i!=1 else "ffb09a",true,0.,i*.06)
			for i in n.call(14):add(SHARD,Vector3(0,1.1,0),dir(i*2.4,4.6,2.6),Vector3(i,i,0),Vector3(5,0,8),.3,.65,"a31712" if g.blood else "ff9a52",true,8.)
		10:
			for i in n.call(9):
				var at=p+dir(i*2.4,.9+.26*i,-.55)
				add(HAND,at,Vector3(0,1.5,0),Vector3(.15*sin(i),i*1.9,.2*cos(i)),Vector3.ZERO,1.15,1.35,"d8d2b2",false,1.,.07*i)
				add(PUFF,at+Vector3(0,.6,0),Vector3(0,.7,0),Vector3(i,0,i),Vector3(0,1,0),.6,1.1,Color("5a3a86",.6),false,0.,.07*i)
		11:
			for i in n.call(16):add(PUFF,p+dir(i*2.4,.4,.5),dir(i*2.4,1.6+.17*i,.35),Vector3(i,i*.7,0),Vector3(.6,.9,0),.6,1.3,Color(c if i%3 else "7a4fa0",.26))
			for i in n.call(8):add(SHARD,p+Vector3(0,.9,0),dir(i*2.4+.4,3.2,3.4),Vector3(i,0,i),Vector3(8,2,4),.3,.8,"bfe6e0",false,10.)
		12:
			for i in 3:ghost(g,.5+.22*i,Vector3(0,0,0))
			for i in n.call(10):add(BOLT,p+dir(i*2.4,.7,.3+.18*i),-aim*3.2,Vector3(PI*.5,yaw,0),Vector3.ZERO,Vector3(.6,1.3,.6),.5,c,false,0.,i*.02)
		13:
			for i in n.call(7):bolt(p+dir(i*.9,.3,1.),p+dir(i*.9+.2,3.4+.5*(i%3),.15),c,.5,i*.03)
			bolt(p+Vector3(0,9.,0),p+Vector3(0,1.2,0),"e2fbff",.4,0.)
			for i in n.call(8):add(SHARD,Vector3(0,1.1,0),dir(i*2.4,5.,1.),Vector3(i,i,0),Vector3(9,0,9),.24,.45,c,true)
		14:
			for i in n.call(18):
				var a=dir(i*2.4,3.4+.1*i,.3+.13*(i%5))
				add([GEAR,SLAB,SHARD][i%3],p+a,-a*1.35+Vector3(0,1.3,0),Vector3(i,i*2.,0),Vector3(4,3,5),[.36,.3,.42][i%3],.74,["b98a4a","8d9296","d8a53e"][i%3],false,0.,.02*i)
			for i in n.call(6):add(CHEVRON,Vector3(0,2.4+.3*i,0),Vector3(0,-1.2,0),Vector3(0,0,PI),Vector3.ZERO,.5,.9,c,true,0.,.08*i)
		15:
			var luck=g.op.build.s.bank>=0 and g.scrap>0
			for i in 5:
				var turn=(i-2)*.42
				add(CARD,Vector3(sin(turn)*1.25,2.5+cos(turn)*.7,0),Vector3(sin(turn)*.6,.5,0),Vector3(0,0,-turn),Vector3(0,3.4,0),.62,1.35,"fff6e2",true,0.,i*.06)
			for i in n.call(14):add(COIN,Vector3(0,1.6,0),dir(i*2.4,1.7,5.+.3*(i%4)),Vector3(i,0,0),Vector3(9,2,0),.2,1.1,"ffcf4a" if luck else "9aa0a6",true,11.,.3)

# Sustained looks while the skill is active. A few pieces per beat.
func sustain(g,job,ult,dt):
	air=g.air
	base=g.player.position
	wait-=dt
	if wait>0.:return
	step+=1
	wait=(.2 if g.reduced else .1)*[1.,1.6,1.4,2.4,1.,1.,1.4,2.,1.,1.,1.4,.8,.8,.8,1.6,1.6][job]
	var a=step*2.4
	var c=HUE[job]
	var p=g.surface(g.flat(g.player))
	var yaw=atan2(g.aim.x,g.aim.y)
	match job:
		0:
			var back=-g.world(g.aim)*.3
			for s in [-1,1]:add(SHARD,Vector3(0,1.5,0)+back+g.world(g.aim.orthogonal())*.3*s,back*5.+Vector3(0,2.2,0),Vector3(.3,yaw,s*.3),Vector3(0,3,0),Vector3(.3,.62,.5),.42,c if step%2 else "ffe08a",true)
		1:
			for u in g.op.team.units:
				if u.family==0 and step%2:add(GEAR,u.node.position+Vector3(rng.randf_range(-.4,.4),1.4,0),Vector3(0,1.2,0),Vector3.ZERO,Vector3(0,0,5),.22,.6,c)
		2:
			for u in g.op.team.units:
				if u.family==1:add(BOLT,u.node.position+Vector3(0,1.6,0),Vector3(0,3.,0),Vector3.ZERO,Vector3.ZERO,Vector3(.4,.9,.4),.4,c)
		3:
			for u in g.op.team.units:
				if u.family==2:add(CHEVRON,u.node.position+Vector3(0,2.5,0),Vector3(0,.3,0),Vector3(0,0,PI),Vector3.ZERO,.4,.45,c)
		4:
			if step%2:
				for i in 4:add(SLAB,Vector3(sin(yaw+i*PI*.5)*.95,.95,cos(yaw+i*PI*.5)*.95),Vector3.ZERO,Vector3(0,yaw+i*PI*.5,0),Vector3.ZERO,Vector3(.95,.95,1.),.3,Color("b9c4c8" if not ult else "e8d59a",.72),true)
		5:
			add(SPIKE,p+dir(a,.8+.3*(step%4),-.1),Vector3(0,.8,0),Vector3(0,-a,-.35),Vector3.ZERO,Vector3(1.,1.1,1.),.5,"dccfa4")
			add(PUFF,Vector3(0,1.,0)+dir(a,.35),Vector3(0,1.3,0),Vector3(a,0,a),Vector3(1,1,0),.34,.6,Color(c,.5),true)
		6:
			add(BOLT,Vector3(0,1.25,0)+g.world(g.aim)*(1.4+step%5*2.2),g.world(g.aim)*4.,Vector3(PI*.5,yaw,0),Vector3.ZERO,Vector3(.24,1.4,.24),.22,c,true)
			for z in g.enemies:
				if step%3 or not z.visible or not (z.kind==7 or z.has_meta("elite")):continue
				for i in 4:add(BRACKET,z.position+Vector3(0,1.15*z.scale.y,.2)+Vector3(cos(i*PI*.5+2.36),sin(i*PI*.5+2.36),0)*.95,Vector3.ZERO,Vector3(0,0,i*PI*.5),Vector3.ZERO,.42,.45,c)
		8:
			add(CROSS,p+dir(a,.8+.62*(step%5),.1),Vector3(0,1.4,0),Vector3.ZERO,Vector3(0,2.,0),.26,1.,c if step%3 else "f6fff2")
		9:
			add(PUFF,Vector3(rng.randf_range(-.2,.2),1.4,0),-g.world(g.aim)*.6+Vector3(0,1.6,0),Vector3(a,0,a),Vector3(1,0,1),.33,.5,Color("c2261f",.6),true)
			if g.firing and step%2:add(CLAW,Vector3(0,1.1,0)+g.world(g.aim)*.9,g.world(g.aim)*4.,Vector3(-.3,yaw+PI*.5,.5*(1. if step%4>1 else -1.)),Vector3.ZERO,1.1,.24,c,true)
		10:
			for u in g.op.team.units:
				if u.family==3:add(PUFF,u.node.position+Vector3(0,.6,0),Vector3(0,1.2,0),Vector3(a,0,a),Vector3(0,1,0),.36,.6,Color("6a45a0",.55))
			add(HAND,p+dir(a,1.4+.4*(step%4),-.5),Vector3(0,1.4,0),Vector3(0,a,0),Vector3.ZERO,.8,.7,"d8d2b2",false,1.4)
		11:
			var r=g.op.build.field_radius()
			add(PUFF,p+dir(a,r*sqrt(fposmod(step*.618,1.))*.92,.45),dir(a+1.3,.6,.25),Vector3(a,0,a),Vector3(.4,.7,0),.7,1.5,Color([c,"cfe04a","7a4fa0"][step%3],.2))
		12:if step%3==0:ghost(g,.34,Vector3.ZERO)
		13:
			var r=g.op.build.field_radius()*.8
			bolt(p+Vector3(0,1.2,0),p+dir(a,r*(.4+.6*fposmod(step*.37,1.)),.1),c if step%3 else "e2fbff",.2,0.)
		14,15:add(COIN if job==15 else GEAR,p+dir(a,1.6,.4),-dir(a,2.4)+Vector3(0,1.5,0),Vector3(a,0,0),Vector3(6,3,0),.17,.6,"ffcf4a")

func bolt(a,b,tint,life,delay):
	var last=a
	var n=4
	for i in range(1,n+1):
		var p=a.lerp(b,float(i)/n)
		if i<n:p+=Vector3(rng.randf_range(-.42,.42),rng.randf_range(-.3,.3),rng.randf_range(-.42,.42))
		var d=p-last
		if d.length()>.05:
			var turn=Basis(Quaternion(Vector3.UP,d.normalized())).get_euler()
			add(BOLT,(p+last)*.5,Vector3.ZERO,turn,Vector3.ZERO,Vector3(1.1,d.length(),1.1),life*rng.randf_range(.6,1.),tint,false,0.,delay)
		last=p

# A frozen copy of the current pose. Shares every mesh with the player.
func ghost(g,life,offset):
	if ghosts.size()>=(2 if g.reduced else 5):return
	var root=Node3D.new()
	g.level.add_child(root)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=Color(HUE[12],.4)
	copy(g.player,root,mat)
	root.position+=offset
	ghosts.append([root,mat,life,life])

func copy(from,root,mat):
	if from is MeshInstance3D and from.visible and from.mesh:
		var n=MeshInstance3D.new()
		n.mesh=from.mesh
		n.material_override=mat
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(n)
		n.global_transform=from.global_transform
	for c in from.get_children():
		if c is Node3D and c.visible:copy(c,root,mat)

func tick(g,dt):
	if g.op.enabled and g.op.build.s.active>0.:sustain(g,g.op.build.job,g.op.build.s.ultimate,dt)
	for e in ghosts.duplicate():
		e[2]-=dt
		e[1].albedo_color.a=.42*maxf(0.,e[2]/e[3])
		if e[2]<=0.:
			e[0].queue_free()
			ghosts.erase(e)
	if rows.is_empty() and charge==0.:return
	var used={}
	for kind in groups:used[kind]=0
	base=g.player.position
	for i in range(rows.size()-1,-1,-1):
		var r=rows[i]
		r[6]+=dt
		if r[6]>=r[7]:
			rows.remove_at(i)
			continue
		if r[6]<0.:continue
		r[2].y-=r[10]*dt
		r[1]+=r[2]*dt
		r[3]+=r[4]*dt
		var mm=group(g,r[0])
		var n=used.get(r[0],0)
		if n>=CAP:continue
		var u=r[6]/r[7]
		var grow=smoothstep(0.,.16,u)
		var fade=1.-smoothstep(.62,1.,u)
		var at=r[1]+(base if r[9] else Vector3.ZERO)
		mm.set_instance_transform(n,Transform3D(Basis.from_euler(r[3])*Basis.from_scale(r[5]*lerpf(.35,1.,grow)),at))
		mm.set_instance_color(n,Color(r[8],r[8].a*fade))
		used[r[0]]=n+1
	for kind in groups:groups[kind].visible_instance_count=used.get(kind,0)
	charge=float(rows.size())
