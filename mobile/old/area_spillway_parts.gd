extends RefCounted
# Set pieces of the Spillway: the wall and its gates, the machines that lived off
# the water, and what lay on the ground of the lake. `b` is the builder in
# area_build.gd. Local x runs to the right and z towards the camera when the yaw
# is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const R=preload("res://old/area_reactor_parts.gd")
const M=preload("res://old/area_modern.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Wild=preload("res://old/area_wild_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Props=preload("res://old/street_props.gd")
const Geo=preload("res://old/geometry.gd")
const Garage=preload("res://old/garage.gd")
const CONC=["99958a","918d82","a19d92"]
const LEAF="5d7a78"            # paint of the gates
const DUTY="b08a3a"            # yellow of everything that moves
const PIPE="6f8583"
const STONE=["8b8270","80786a","968c79"]

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func shed(b,p,yaw=0.,y=0.):return R.shed(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func face(g,pts,tint,out):Garage.face(g,pts,tint,out)

static func furnish(b,plan):
	plan.live=[]
	Pine.plant(b)
	wall(b,plan)
	var glows=crown(b,plan)
	water(b,plan)
	power(b,Vector2(68,-10.6),0.,Vector2(15,6.4))
	for v in [[58,.0],[68,1.],[78,2.]]:penstock(b,plan,v[0],Vector2(v[0],-17.2),v[1]==1.)
	for v in plan.BASINS:basin(b,Vector2(v[0],v[1]),v[2],v[3])
	for i in plan.RACES.size():race(b,Vector2(plan.RACES[i][0],plan.RACES[i][1]),i)
	tank(b,Vector2(-127.4,20.6))
	bridges(b)
	lake(b)
	club(b)
	gates_yard(b)
	meadow(b)
	yard(b,plan)
	for v in plan.HALLS:
		if v.size()>5:M.block(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[6].size(),v[5],Kit.fitter(v[6]))
	Base.hall(b,Vector2(122,34),0.,Vector2(8.,5.2))
	village(b)
	for v in plan.SHUT:R.gate(b,Vector2(v[0],v[1]))
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	Pine.markers(b)
	Dawn.lamps(b,[],glows)

# ---- the wall ----------------------------------------------------------------
# One slice every four metres: battered face to the river, a plain one to the
# lake, parapets one can shoot over.
static func wall(b,plan):
	var n=50
	for k in n:
		var x0=-100.+k*4.
		var x1=x0+4.
		var x=(x0+x1)*.5
		var p=plan.dam(x,0.)
		var way=(plan.dam(x1,0.)-plan.dam(x0,0.))
		var yaw=-way.angle()
		var w=way.length()*.5+.03
		var h0=plan.rise(x0)
		var h1=plan.rise(x1)
		var h=(h0+h1)*.5
		var g=earth(b,p,yaw)
		var bay=absf(x)<20.
		if not bay:
			# Lifts of the pour, darker and greener towards the river.
			var last=null
			for j in 6:
				var u=j/5.
				var row=[Vector3(-w,h0*(1.-u)-.25*u,4.7+2.8*h0/5.*u),Vector3(w,h1*(1.-u)-.25*u,4.7+2.8*h1/5.*u)]
				if last:
					var c=Color(CONC[(k+j)%3]).darkened(.05*absf(sin(k*2.7+j*1.9)))
					if j>3:c=c.lerp(Color("5f6547"),.22+.12*sin(k*1.7))
					face(g,[last[0],last[1],row[1],row[0]],c,Vector3(0,.5,1))
				last=row
			for j in 2:
				# White and rusty runs under the joints.
				var u=sin(k*3.1+j*2.)*w*.8
				if h<2. or (k+j)%3==0:continue
				var long=.35+.3*absf(sin(k*1.3+j))
				face(g,[Vector3(u-.16,h-.15,4.80),Vector3(u+.2,h-.15,4.80),Vector3(u+.05,h*(1.-long),4.84+2.8*h/5.*long),Vector3(u-.03,h*(1.-long),4.84+2.8*h/5.*long)],"c1bba9" if j else "7c5a44",Vector3(0,.4,1))
			face(g,[Vector3(w-.05,h1,4.76),Vector3(w+.03,h1,4.76),Vector3(w+.03,-.1,4.78+2.8*h1/5.),Vector3(w-.05,-.1,4.78+2.8*h1/5.)],"6f6c62",Vector3(0,.4,1))
			if k%3==0 and h>1.6:buttress(g,0.,h,1.1,3.6*h/5.+4.9)
		# Lake side, with the lines the water left year by year.
		for j in 4:
			var lo=lerpf(-1.8,1.,j/4.)
			var a0=lerpf(-1.8,h0,j/4.)
			var a1=lerpf(-1.8,h1,j/4.)
			var c0=lerpf(-1.8,h0,(j+1)/4.)
			var c1=lerpf(-1.8,h1,(j+1)/4.)
			face(g,[Vector3(-w,c0,-5.2),Vector3(w,c1,-5.2),Vector3(w,a1,-5.3),Vector3(-w,a0,-5.3)],Color(["5c5a4a","77735f","8f8a78","9a968a"][j]).darkened(.04*(k%2)),Vector3(0,0,-1))
		if h>.35:
			# Coping and the parapets on both edges.
			for s in [-1,1]:
				var z=s*4.86
				if bay and s>0:continue
				var gone=(k*7+s*3)%19==4
				face(g,[Vector3(-w,h0+.03,z-.45),Vector3(w,h1+.03,z-.45),Vector3(w,h1+.03,z+.42),Vector3(-w,h0+.03,z+.42)],CONC[2],Vector3.UP)
				var tilt=Vector3(0,0,atan2(h1-h0,w*2.))
				g.box(Vector3(0,h+.02,z+.3*s),Vector3(w*2.,.5,.34),Color(CONC[1]).darkened(.1),tilt)
				if gone:
					for j in 3:g.solid(Vector3((j-1)*.9,h+.2,z+.1*sin(j*4.)),Vector3(.7,.34,.5),CONC[j],.5,Vector3(0,j,0),6)
				else:
					g.box(Vector3(0,h+.42,z),Vector3(w*2.-.08,.78,.36),CONC[k%3],tilt)
					g.box(Vector3(0,h+.86,z),Vector3(w*2.-.02,.14,.52),CONC[2],tilt)
			b.low(off(p,yaw,0,-5.),yaw,Vector2(w,.5))
			b.low(off(p,yaw,0,6.05),yaw,Vector2(w,1.35))
		elif h>0.:
			b.low(off(p,yaw,0,4.9),yaw,Vector2(w,.4))
			b.low(off(p,yaw,0,-5.),yaw,Vector2(w,.4))

static func buttress(g,x,h,wide,out):
	var a=Vector3(x-wide*.5,h-.3,4.7)
	var c=Vector3(x-wide*.5,-.2,out)
	var d=Vector3(x-wide*.5,-.2,4.7)
	var r=Vector3(wide,0,0)
	face(g,[a,c,d],Color(CONC[1]).darkened(.2),Vector3.LEFT)
	face(g,[a+r,c+r,d+r],Color(CONC[1]).darkened(.1),Vector3.RIGHT)
	face(g,[a,a+r,c+r,c],CONC[0],Vector3(0,.5,1))
	g.box(Vector3(x,.1,out),Vector3(wide+.5,.5,.8),Color(CONC[1]).darkened(.16))

# Five gates between six piers, and everything on top of the wall.
static func crown(b,plan):
	var glows=[]
	for k in 6:
		var x=-20.+k*8.
		var p=plan.dam(x,0.)
		var yaw=-atan(.0036*x)
		var g=earth(b,p,yaw)
		# A pier with a rounded nose, stained where the water passes.
		g.box(Vector3(0,1.7,5.9),Vector3(1.3,7.,3.2),CONC[k%3])
		face(g,[Vector3(-.65,5.2,7.5),Vector3(.65,5.2,7.5),Vector3(.65,-1.6,10.2),Vector3(-.65,-1.6,10.2)],CONC[2],Vector3(0,.5,1))
		for s in [-1,1]:face(g,[Vector3(s*.65,5.2,7.5),Vector3(s*.65,-1.6,10.2),Vector3(s*.65,-1.6,7.5)],Color(CONC[1]).darkened(.18),Vector3(s,0,0))
		g.box(Vector3(0,5.35,6.),Vector3(1.6,.3,3.5),CONC[2])
		face(g,[Vector3(-.5,.6,9.32),Vector3(.5,.6,9.32),Vector3(.5,-1.6,10.24),Vector3(-.5,-1.6,10.24)],"5f6547",Vector3(0,.5,1))
		var m=at(b,p,yaw)
		if k in [0,5]:m.box(Vector3(0,6.1,6.8),Vector3(.9,1.2,.9),"8f3d2c")
		b.low(off(p,yaw,0,5.4),yaw,Vector2(.9,.8))
	for k in 5:
		var x=-16.+k*8.
		var p=plan.dam(x,0.)
		var yaw=-atan(.0036*x)
		var g=earth(b,p,yaw)
		# Beam, chute and the shadow under the leaf.
		g.box(Vector3(0,4.75,4.75),Vector3(6.9,.55,.7),CONC[1])
		g.box(Vector3(0,5.5,4.6),Vector3(6.9,.12,.12),"8a8779")
		face(g,[Vector3(-3.4,4.6,4.7),Vector3(3.4,4.6,4.7),Vector3(3.4,1.3,4.9),Vector3(-3.4,1.3,4.9)],"2b3130",Vector3(0,0,1))
		face(g,[Vector3(-3.4,1.5,4.9),Vector3(3.4,1.5,4.9),Vector3(3.4,-1.6,8.4),Vector3(-3.4,-1.6,8.4)],Color("6d6e5e").darkened(.06*(k%2)),Vector3(0,.7,1))
		for j in 3:face(g,[Vector3(-2.6+j*2.1,1.36,5.2),Vector3(-2.1+j*2.1,1.36,5.2),Vector3(-2.2+j*2.1,-1.5,8.45),Vector3(-2.5+j*2.1,-1.5,8.45)],"54603f",Vector3(0,.7,1))
		var m=at(b,p,yaw)
		var up=[0.,1.9,0.,.2,0.][k]
		var lean=[0.,.10,0.,-.03,0.][k]
		leaf(m,Vector3(0,3.05+up,5.5),Vector3(-.12,0,lean),6.6,3.3,k)
		b.low(off(p,yaw,0,4.95),yaw,Vector2(3.5,.35))
		# Rails over the beam: pipe, not concrete, so the drop stays visible.
		for y in [5.55,6.]:m.rod(Vector3(-3.4,y,4.9),Vector3(3.4,y,4.9),.045,DUTY,1.,5)
		for j in 4:m.rod(Vector3(-3.+j*2.,5.,4.9),Vector3(-3.+j*2.,6.,4.9),.045,DUTY,1.,5)
		hoist(b,off(p,yaw,0,-6.4),yaw,k)
	# Lamps, wrecks and lost loads along the road on top.
	for k in 9:
		var x=-72.+k*18.
		var p=plan.dam(x,-4.1)
		var h=plan.rise(x)
		var g=at(b,p,-atan(.0036*x),h)
		g.rod(Vector3(0,.0,0),Vector3(0,4.4,0),.08,"5a6260",.7,6)
		g.rod(Vector3(0,4.4,0),Vector3(0,4.7,1.5),.05,"5a6260",1.,5)
		g.box(Vector3(0,4.68,1.6),Vector3(.3,.12,.7),"c9c3ae" if k%4!=2 else "4a4f4e")
		if k%4!=2:glows.append([p.x,p.y+1.6,h+.3,2.2,"ffcf8a" if k%2 else "ffc070"])
		b.low(p,0.,Vector2(.16,.16))
	for v in [[-58,1.6,.12,["hulk"]],[-27,-1.7,1.7,["bags"]],[31,1.9,-.1,["container","6a5a45"]],[6,2.,.2,["barrier"]],[2.4,2.6,-.1,["barrier"]],[-6,-2.8,0.,["crates"]],[47,-2.4,.3,["pallets"]],[63,.6,.4,["hulk"]],[-44,2.7,0.,["bodies"]],[17,-2.7,0.,["spool"]],[-70,-1.6,1.4,["barrier"]]]:
		var p=plan.dam(v[0],v[1])
		if v[3][0]=="bags":nest(b,p,plan.rise(v[0]))
		else:b.put(v[3],p,-atan(.0036*v[0])+v[2])
	return glows

static func nest(b,p,y):
	var g=at(b,p,.1,y)
	P.sandbags(g,Vector3(-2.2,0,.9),Vector3(2.2,0,.9),4)
	P.sandbags(g,Vector3(2.2,0,.9),Vector3(2.4,0,-1.4),3)
	P.crate(g,Vector3(1.2,.2,0),Vector3(.8,.4,.5),"626246",.2)
	b.low(p+Vector2(0,.9),.1,Vector2(2.3,.35))
	b.low(p+Vector2(2.3,-.2),.1,Vector2(.3,1.1))

# A steel gate leaf: skin, girders, wheels on both sides, rust from every seam.
static func leaf(g,p,euler,w,h,n):
	var old=P.turn(g,p,euler)
	g.box(Vector3.ZERO,Vector3(w,h,.16),Color(LEAF).darkened(.05*(n%3)))
	for j in 4:g.box(Vector3(0,(j-1.5)*h*.27,.2),Vector3(w,.2,.3),Color(LEAF).darkened(.22))
	for j in 5:g.box(Vector3((j-2)*w*.22,0,.16),Vector3(.14,h,.22),Color(LEAF).darkened(.14))
	for s in [-1,1]:
		for j in 3:g.solid(Vector3(s*w*.49,(j-1)*h*.36,.16),Vector3(.5,.24,.5),P.IRON,1.,Vector3(0,0,PI*.5),10)
	for j in 6:
		var x=sin(j*2.4+n)*w*.44
		g.box(Vector3(x,-h*.1-.2*absf(sin(j*3.)),.37),Vector3(.16,h*.45,.02),P.RUST,Vector3(0,0,.05*sin(j*5.)))
	g.frame=old

# Winch house over the lake side of a gate. It never hides the road before it.
static func hoist(b,p,yaw,n):
	var g=shed(b,p,yaw)
	var e=earth(b,p,yaw)
	for x in [-1.7,1.7]:e.box(Vector3(x,1.7,0),Vector3(.7,7.,2.),CONC[n%3])
	e.box(Vector3(0,5.1,0),Vector3(4.6,.35,2.6),CONC[2])
	if n==3:
		# This one burnt out: walls to the knee, the drum in the open.
		for s in [-1,1]:g.box(Vector3(s*1.9,5.8,0),Vector3(.2,1.1+.4*s,2.2),"4a4540")
		g.box(Vector3(0,6.2,-1.05),Vector3(3.8,1.9,.18),"57504a")
	else:
		g.box(Vector3(0,6.35,0),Vector3(4.,2.2,2.2),["b4ad9b","aaa593","b9b09c"][n%3])
		g.box(Vector3(0,7.55,0),Vector3(4.4,.2,2.6),"6b5a4c" if n%2 else "5f6b68")
		for j in 2:g.box(Vector3(j*2.-1.,6.5,1.12),Vector3(1.1,.8,.06),"2f3f43")
		g.box(Vector3(0,7.2,1.13),Vector3(1.,.5,.05),"8f3d2c")
	var m=at(b,p,yaw)
	m.rod(Vector3(-1.1,5.75,1.25),Vector3(1.1,5.75,1.25),.3,"4d5350",1.,10)
	for s in [-1,1]:
		m.rod(Vector3(s*.9,5.75,1.25),Vector3(s*.9,5.3,1.7),.03,P.IRON,1.,4)
		P.ring(m,Vector3(s*1.25,5.75,1.25),.42,.05,DUTY,12,Vector3.RIGHT)

# ---- running water --------------------------------------------------------------
# One multimesh for every fall and all the foam: place, width, drop, run and how
# white, how fast, how much it fades towards its end.
static func water(b,plan):
	var rows=[]
	var fall=func(p,yaw,y,w,drop,run,white,fast,fade=.6):rows.append([p,yaw,y,w,drop,run,white,fast,fade])
	for v in [[1,6.3,1.,1.,0.],[3,1.1,.5,.8,-2.4],[3,.7,.4,.8,2.6],[0,.5,.35,.6,1.8],[4,.6,.35,.6,-1.2]]:
		var x=-16.+v[0]*8.+v[4]
		var yaw=-atan(.0036*x)
		fall.call(plan.dam(x,5.1),yaw,1.62,v[1],3.02,3.4,v[2],v[3],.1)
		if v[0]==1:
			fall.call(plan.dam(x,5.0),yaw,3.2,6.3,1.6,.25,.8,.9,0.)
			fall.call(plan.dam(x,5.3),yaw,1.75,6.2,3.1,3.7,.7,.8,.1)
		fall.call(plan.dam(x,8.2),yaw,-1.38,v[1]+1.6,.02,4. if v[0]!=1 else 9.,v[2]*.9,.5)
	# The basin boils under the open gate, then the river draws it out in streaks.
	for v in [[-10,-40,9,8,.8,.4],[-21,-26,5,14,.35,.45],[-23,-12,5,14,.3,.5],[-22,0,5,16,.25,.5],[-20,18,6,14,.25,.5],[20,-24,5,14,.15,.35],[22,4,5,14,.12,.35],[6,40,8,16,.2,.45],[-4,44,8,14,.2,.45],[0,57.6,27,5,.9,.8],[2,61,24,9,.45,.6],[3,74,14,16,.2,.5],[4,94,16,18,.15,.45],[0,116,14,18,.15,.45]]:
		fall.call(Vector2(v[0],v[1]),0.,-1.36,v[2],.02,v[3],v[4],v[5],.9)
	# Tail water under the quay of the turbine hall.
	for y in [-14,-9,-4]:fall.call(Vector2(31.6,y),-PI*.5,-1.34,3.,.02,6.,.55,.6)
	# What leaks out of the drained lake runs down its last channel.
	for v in [[6,-134],[10,-118],[2,-100]]:fall.call(Vector2(v[0],v[1]),0.,-1.36,9.,.02,14.,.14,.3,.9)
	var many=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.use_colors=true
	var quad=QuadMesh.new()
	quad.size=Vector2.ONE
	quad.subdivide_depth=0
	many.mesh=quad
	many.instance_count=rows.size()
	for i in rows.size():
		var v=rows[i]
		var turn=Basis(Vector3.UP,v[1])
		var down=turn*Vector3(0,-v[4],v[5])
		var side=turn*Vector3(v[3],0,0)
		var top=Vector3(v[0].x,v[2],v[0].y)
		many.set_instance_transform(i,Transform3D(Basis(side,-down,side.cross(-down).normalized()),top+down*.5))
		many.set_instance_color(i,Color(v[6],v[7],fposmod(i*.37,1.),v[8]))
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/area_spillway.gdshader")
	mat.set_shader_parameter("grain",b.arena.ground_material.get_shader_parameter("grain"))
	var node=MultiMeshInstance3D.new()
	node.multimesh=many
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.arena.add_child(node)
	# Sill of the weir, with what hangs on it.
	for k in 12:
		var g=earth(b,Vector2(-13.4+k*2.45,55.6+.5*sin(k*.6)))
		g.box(Vector3(0,-1.45,0),Vector3(2.5,.9,1.5),Color(CONC[k%3]).darkened(.12))
		if k%4==1:g.box(Vector3(.3,-.85,-.5),Vector3(3.4,.24,.3),"5f4e39",Vector3(.1,.5*sin(k),.1))

# ---- banks -------------------------------------------------------------------------
static func shoreline(b,plan):
	for poly in [plan.LAND,plan.ISLAND]:
		var land=PackedVector2Array(poly.map(func(q):return Vector2(q[0],q[1])))
		for i in land.size():
			var a=land[i]
			var c=land[(i+1)%land.size()]
			var way=a.direction_to(c)
			var out=way.orthogonal()
			if Geometry2D.is_point_in_polygon((a+c)*.5+out,land):out=-out
			if not b.wet((a+c)*.5+out*2.5) or plan.height((a+c)*.5)>.2:continue
			var built=absf(a.x)<45. and a.y>-45. and a.y<46.
			var lake=a.y<-45.
			var n=maxi(1,int(a.distance_to(c)/(2.4 if built else 2.8)))
			for k in n:
				var w=a.distance_to(c)/n
				var p=a+way*(k+.5)*w
				if b.plan.BRIDGES.any(func(s):return Geometry2D.is_point_in_polygon(p+out*.9,PackedVector2Array(s.map(func(q):return Vector2(q[0],q[1]))))):continue
				var g=earth(b,p,-way.angle())
				var o=(Vector3(out.x,0,out.y)*g.frame.basis).normalized()
				var wear=M.wear(p)
				if built:
					# Poured bank with a sloping foot and a pipe rail.
					g.box(o*.5+Vector3(0,-.8,0),Vector3(w+.04,1.8,.7),Color(CONC[k%3]).darkened(.28))
					g.box(o*.45+Vector3(0,.1,0),Vector3(w-.04,.24,.9),Color(CONC[(k+1)%3]).darkened(.1*wear))
					g.box(o*1.+Vector3(0,-1.3,0),Vector3(w+.02,.5,.8),"5f6547",Vector3.ZERO)
					if wear>.12:
						var m=at(b,p,-way.angle())
						for y in [.6,1.05]:m.rod(o*.6+Vector3(-w*.5,y,0),o*.6+Vector3(w*.5,y,0),.04,PIPE,1.,4)
						m.rod(o*.6+Vector3(w*.5,.1,0),o*.6+Vector3(w*.5,1.05,0),.045,PIPE,1.,4)
				elif lake:
					# The bed breaks off in slabs of dried mud.
					for j in 3:g.solid(o*(.1+j*.75)+Vector3(sin(k*3.+j)*.6,-.1-.42*j,0),Vector3(w*.75,.5,1.3),Color(["8d7c5f","77694f","5b4f3c"][j]).darkened(.06*wear),.86,Vector3(o.z*.2,.3*sin(k*2.+j),0),6)
				else:
					for j in 3:g.solid(o*(.2+j*.7)+Vector3(sin(k*2.3+j*2.)*.9,-.1-.4*j,0),Vector3(.9+.6*wear,.8,1.),Color(STONE[(k+j)%3]).darkened(.08*j),.6,Vector3(0,k*1.3+j,.1),6)
					if k%2:b.put(["reeds",[1.6,.8]],p+out*1.4,-way.angle())

static func edge(b):Pine.edge(b)

static func bridges(b):
	R.deck(b,Vector2(-33.6,11.6),Vector2(-12.2,10.1),10.6)
	R.deck(b,Vector2(12.2,10.1),Vector2(34.8,10.9),10.6)
	Wild.walk(b,Vector2(-18,49.3),Vector2(17,50.7),3.)
	# The lake road crosses the last water on floats.
	var a=Vector2(-13,-111.4)
	var c=Vector2(27,-110.2)
	Wild.walk(b,a,c,4.)
	for k in 9:
		var p=a.lerp(c,(k+.5)/9.)
		var g=at(b,p)
		for s in [-1,1]:g.rod(Vector3(-.9,-1.1,s*2.1),Vector3(.9,-1.1,s*2.1),.55,["3f6a78","8c4a33","6a6f69"][k%3],1.,10)

# ---- power ----------------------------------------------------------------------------
# Three round machines in a hall one runs through. The middle one is open and its
# runner hangs from the crane.
static func power(b,p,yaw,half):
	var nx=int(half.x/1.5)
	var ny=int(half.y/1.4)
	for i in nx:
		for j in ny:
			if b.rng.randf()<.05:continue
			var q=off(p,yaw,((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			earth(b,q,yaw).box(Vector3(0,.012,0),Vector3(half.x*2./nx-.05,.05,half.y*2./ny-.05),Color("8d8a7f" if (i+j)%2 else "7a7d78").darkened(b.rng.randf()*.10))
	var look=M.LOOKS["plant"]
	M.partition(b,p,yaw,Vector2(-half.x,half.y),half,[.17,.5,.83],look,3.6,2.)
	M.partition(b,p,yaw,Vector2(half.x,-half.y),-half,[.33,.67],look,3.8,1.6,"w")
	M.partition(b,p,yaw,-half,Vector2(-half.x,half.y),[.5],look,3.6,1.9)
	M.partition(b,p,yaw,half,Vector2(half.x,-half.y),[.5],look,3.6,1.9)
	for i in 7:
		var x=(i/6.*2.-1.)*(half.x-.5)
		var g=at(b,off(p,yaw,x,-half.y+.6),yaw)
		g.box(Vector3(0,3.1,0),Vector3(.36,6.2,.36),PIPE)
		g.box(Vector3(0,4.7,.5),Vector3(.3,.24,1.),PIPE)
		b.wall(off(p,yaw,x,-half.y+.6),yaw,Vector2(.2,.2))
		if i in [0,2,4,6]:P.truss(g,Vector3(0,6.2,0),Vector3(0,6.4,half.y*.9),.6,6,PIPE,.05,.5)
		if i<6 and i!=2:
			for k in 2:g.box(Vector3(half.x/6.,6.3+.1*k,.4+k*1.2),Vector3(half.x/3.-.1,.07,1.15),["7d6a58","64756f"][(i+k)%2],Vector3(.1,0,.03*sin(i*3.)))
	at(b,p,yaw).box(Vector3(0,4.9,-half.y+1.2),Vector3(half.x*1.94,.26,.24),DUTY)
	# Crane bridge over the open machine, its hook and the runner.
	var c=at(b,off(p,yaw,1.6,0),yaw)
	for x in [-1.,1.]:c.box(Vector3(x,5.2,-half.y*.35),Vector3(.3,.5,half.y*1.3),DUTY)
	c.box(Vector3(0,5.6,-2.4),Vector3(2.4,.6,1.4),"6f7672")
	for s in [-1,1]:c.rod(Vector3(s*.3,5.4,-2.4),Vector3(s*.5,4.1,-2.4),.035,P.IRON,1.,4)
	runner(c,Vector3(0,3.1,-2.4),1.35)
	for v in [[-9.6,-1.2,0],[.0,.6,1],[9.6,-1.2,2]]:unit(b,off(p,yaw,v[0],v[1]),yaw,v[2])
	for v in [[13.2,4.6,"spool"],[5.,5.,"crates"],[-13.4,4.8,"pallets"],[-4.8,-4.6,"crates"]]:b.add([v[2]],off(p,yaw,v[0],v[1]),yaw,.5)
	for x in [-9.6,0.,9.6]:P.hazard(at(b,off(p,yaw,x,half.y+.9),yaw),Vector3(0,.05,0),4.,.5,9,P.WARN,P.IRON,Vector3(-PI*.5,0,0))
	M.words(b,off(p,yaw,-9.6,half.y+2.2),yaw,"UNIT 1",Kit.YELLOW,1.)
	M.words(b,off(p,yaw,.0,half.y+2.2),yaw,"UNIT 2",Kit.YELLOW,1.)
	M.words(b,off(p,yaw,9.6,half.y+2.2),yaw,"UNIT 3",Kit.YELLOW,1.)

static func runner(g,p,r):
	g.solid(p,Vector3(r*.9,1.1,r*.9),"a2a094",.6,Vector3.ZERO,10)
	g.rod(p+Vector3(0,.3,0),p+Vector3(0,1.1,0),.22,P.CHROME,1.,8)
	for k in 8:
		var a=k*TAU/8.
		g.box(p+Vector3(cos(a)*r*.8,-.1,sin(a)*r*.8),Vector3(r*.85,.1,r*.55),"8f8d80" if k%2 else "7a6a58",Vector3(.7,-a,0))
	P.ring(g,p+Vector3(0,-.4,0),r*1.15,.09,P.RUST,16)

static func unit(b,p,yaw,n):
	var e=earth(b,p,yaw)
	e.solid(Vector3(0,.16,0),Vector3(6.8,.32,6.8),CONC[n],1.,Vector3.ZERO,20)
	var g=at(b,p,yaw)
	if n==1:
		# The pit, rings of bolts, the rotor lifted out.
		g.solid(Vector3(0,.34,0),Vector3(4.9,.05,4.9),"15191a",1.,Vector3.ZERO,20)
		P.ring(g,Vector3(0,.5,0),2.55,.26,PIPE,20)
		P.ring(g,Vector3(0,.34,0),1.6,.1,P.RUST,16)
		for k in 14:g.solid(Vector3(cos(k*TAU/14.)*2.55,.8,sin(k*TAU/14.)*2.55),Vector3(.18,.24,.18),P.CHROME,1.,Vector3.ZERO,6)
		for k in 5:g.box(Vector3(0,.36,k*.5-1.),Vector3(1.6-.2*absf(k-2),.03,.12),"3c5a5c",Vector3(0,k*.6,0))
	else:
		g.solid(Vector3(0,1.05,0),Vector3(5.2,1.5,5.2),PIPE if n==0 else "8a7a4c",.97,Vector3.ZERO,20)
		for k in 12:
			var a=k*TAU/12.
			g.box(Vector3(cos(a)*2.6,1.,sin(a)*2.6),Vector3(.2,1.3,.5),Color(PIPE).darkened(.2) if n==0 else Color("6d5f3c"),Vector3(0,-a,0))
		g.solid(Vector3(0,1.86,0),Vector3(4.6,.12,4.6),"5b6663",1.,Vector3.ZERO,20)
		for k in 6:g.box(Vector3(cos(k*TAU/6.)*1.5,1.96,sin(k*TAU/6.)*1.5),Vector3(1.7,.1,.3),"8f9a94",Vector3(0,-k*TAU/6.,0))
		g.solid(Vector3(0,2.35,0),Vector3(1.8,.9,1.8),"a34434" if n==0 else "6a4a3c",.9,Vector3.ZERO,12)
		g.solid(Vector3(0,2.9,0),Vector3(1.,.3,1.),P.CHROME,.6,Vector3.ZERO,10)
		P.ring(g,Vector3(0,2.5,0),2.15,.04,DUTY,16)
		for k in 8:g.rod(Vector3(cos(k*TAU/8.)*2.15,1.9,sin(k*TAU/8.)*2.15),Vector3(cos(k*TAU/8.)*2.15,2.5,sin(k*TAU/8.)*2.15),.035,DUTY,1.,4)
		for k in 6:g.box(Vector3(2.9,.3+k*.26,2.-k*.24),Vector3(.8,.06,.28),"4d5350")
		if n==2:P.grime(g,Vector3(-1.6,1.9,2.2),Vector3(1.4,1.9,2.4),1.2,8,P.SOOT)
	b.wall(p,yaw,Vector2(2.6,1.9))
	b.wall(p,yaw,Vector2(1.9,2.6))

# A pressure pipe from the wall down into the hall. Vehicles pass beneath.
static func penstock(b,plan,x,to,burst):
	var a=plan.dam(x,5.2)
	var n=5
	for k in n:
		var p=a.lerp(to,(k+.5)/n)
		var g=at(b,p,-(to-a).angle())
		var w=a.distance_to(to)/n*.5
		var y0=lerpf(3.9,3.5,float(k)/n)
		var y1=lerpf(3.9,3.5,(k+1.)/n)
		if burst and k==3:
			# A torn shell: the lower half still hangs in place.
			for j in 5:g.box(Vector3(0,y0-.75+.12*absf(j-2)*absf(j-2)*.6,(j-2)*.4),Vector3(w*2.,.08,.44),P.RUST,Vector3((j-2)*.5,0,.02*j))
			for j in 6:g.solid(Vector3(w-.1,y1+cos(j*1.05)*.95,sin(j*1.05)*.95),Vector3(.5,.3,.3),"8c5a44",.2,Vector3(0,0,-1.2),5)
		else:
			g.rod(Vector3(-w,y0,0),Vector3(w,y1,0),1.,Color("9aa198").darkened(.05*(k%2)),1.,14)
			for s in [-w+.12,0.,w-.12]:g.rod(Vector3(s-.09,y0,0),Vector3(s+.09,y0,0),1.12,Color("6f7a75"),1.,14)
			P.scab(g,Vector3(sin(k*3.)*w*.5,y0+1.01,.1),1.1,.4,P.RUST,k*2.,.4)
	for u in [.18,.42,.93]:
		var p=a.lerp(to,u)
		if b.area.road_gap(p)<.7:continue
		var e=earth(b,p,-(to-a).angle())
		for s in [-1,1]:e.box(Vector3(0,1.4,s*.9),Vector3(.7,2.8,.5),CONC[1])
		e.box(Vector3(0,2.6,0),Vector3(.8,.5,2.3),CONC[2])
		b.wall(p,-(to-a).angle(),Vector2(.4,1.15))

# Transformers, portals and the current in the puddles between them.
static func yard(b,plan):
	for v in plan.UNITS:R.transformer(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	R.portal(b,Vector2(129,-47),0.,10.,Vector2(129,-32.6))
	R.portal(b,Vector2(129,-32.6),0.,10.)
	R.bars(b,Vector2(141.6,-47),PI*.5,3)
	R.bars(b,Vector2(125.4,-44),PI*.5,2)
	R.fallen(b,Vector2(102,-60),1.2,14.)
	M.chain(b,[[122,-61.4],[146,-59.6],[148.6,-40],[135,-29.4],[121,-34],[121.6,-46],[122,-61.4]],[[10,5],[36,6],[62,6],[84,6]])
	M.slide(b,Vector2(142,-34.6),-.66,5.)
	M.words(b,Vector2(134,-40.6),0.,"HIGH VOLTAGE",Kit.YELLOW,1.)
	for v in plan.POOLS:b.keep(Vector2(v[0],v[1]),Vector2(1.2,1.2))
	var node=preload("res://old/area_reactor_yard.gd").new()
	node.arena=b.arena
	node.units=plan.live
	node.pools=plan.POOLS.map(func(v):return Vector2(v[0],v[1]))
	b.arena.add_child(node)

# ---- water works -------------------------------------------------------------------------
# A round settling basin with its scraper bridge. state 1 has run dry.
static func basin(b,p,r,state):
	var e=earth(b,p)
	e.solid(Vector3(0,.05,0),Vector3(r*2.,.1,r*2.),"4b4a38" if state else "40503f",1.,Vector3.ZERO,24)
	for k in 22:
		var a=k*TAU/22.
		var q=p+Vector2.from_angle(a)*r
		var g=earth(b,q,R.side(a))
		var w=TAU*r/22.
		var broken=state==1 and k in [15,16]
		if broken:
			for j in 3:g.solid(Vector3((j-1)*.6,.2,.4*j),Vector3(.9,.5,.7),CONC[j],.6,Vector3(0,j*2.,0),6)
			continue
		g.box(Vector3(0,.5,0),Vector3(w+.06,1.,.36),CONC[k%3])
		g.box(Vector3(0,1.04,0),Vector3(w+.06,.12,.6),CONC[(k+1)%3])
		if state==0:g.box(Vector3(0,.55,-.7),Vector3(w*.84,.3,.12),"6f7a72")
	e=earth(b,p)       # the ring above moved the same pen
	if state==0:
		e.solid(Vector3(0,.6,0),Vector3(r*1.9,.1,r*1.9),"56684c",1.,Vector3.ZERO,24)
		for k in 9:e.solid(Vector3(cos(k*2.4)*r*(.3+.05*k),.66,sin(k*2.4)*r*(.3+.05*k)),Vector3(1.6+.3*sin(k),.04,1.1),["6d7a4c","4a5c49","7e8455"][k%3],.8,Vector3(0,k,0),8)
	else:
		for k in 8:e.solid(Vector3(cos(k*2.4)*r*(.2+.08*k),.12,sin(k*2.4)*r*(.2+.08*k)),Vector3(1.8,.16,1.2),["5e5338","6d6244"][k%2],.7,Vector3(0,k,0),7)
	var g=at(b,p,.5+state*1.9)
	g.solid(Vector3(0,.9,0),Vector3(1.1,1.8,1.1),"77736a",.9,Vector3.ZERO,10)
	for s in [-1,1]:
		g.box(Vector3(r*.5,1.35,s*.6),Vector3(r*1.04,.16,.1),PIPE)
		g.rod(Vector3(0,2.2,s*.6),Vector3(r*1.02,2.2,s*.6),.04,DUTY,1.,4)
		for k in 5:g.rod(Vector3(r*.25*k,1.4,s*.6),Vector3(r*.25*k,2.2,s*.6),.035,DUTY,1.,4)
	for k in 9:g.box(Vector3((k+.5)*r/9.,1.42,0),Vector3(r/9.-.05,.06,1.1),"5b6663")
	for k in 5:g.box(Vector3((k+.6)*r/5.6,.75,.0),Vector3(.08,.9,.9),P.RUST,Vector3(0,.5,0))
	g.box(Vector3(r,1.3,0),Vector3(.9,.7,1.1),"8f6a34")
	for k in 4:b.low(p,k*PI/4.,Vector2(r+.1,r*.41))

# A raceway: a long trough where the hatchery kept its trout.
static func race(b,p,n):
	var dry=n in [2,5]
	var e=earth(b,p)
	for s in [-1,1]:
		e.box(Vector3(0,.45,s*1.6),Vector3(11.8,.9,.28),CONC[(n+s)%3 if n+s>=0 else 0])
		e.box(Vector3(s*5.8,.45,0),Vector3(.28,.9,3.2),CONC[1])
	e.box(Vector3(0,.10 if dry else .58,0),Vector3(11.5,.1,3.),"4a4a38" if dry else ["3f5d5c","46625a","3a5558"][n%3])
	var g=at(b,p)
	for k in 9:
		var q=Vector3(sin(k*2.7+n)*5.2,.16 if dry else .65,cos(k*3.9+n)*1.2)
		g.solid(q,Vector3(.5,.08,.16),"b9b8a8" if k%2 else "8f958a",.4,Vector3(0,k*2.,0),6)
	if n%3==0:
		# Net frame against the herons, half pulled off.
		for x in [-5.,-1.6,1.8]:P.tube(g,[Vector3(x,.9,-1.6),Vector3(x,1.7,0),Vector3(x,.9,1.6)],.04,"6f7672",5)
		for k in 12:g.rod(Vector3(-5.+k*.6,.95,-1.5),Vector3(-4.7+k*.6,1.66,0),.012,"9aa08c",1.,3)
		for k in 12:g.rod(Vector3(-5.+k*.6,1.66,0),Vector3(-4.7+k*.6,.95,1.5),.012,"9aa08c",1.,3)
	elif n%3==1:
		g.box(Vector3(2.,.95,0),Vector3(.5,.12,3.6),DUTY)
		for k in 6:g.box(Vector3(2.,.95+.42*cos(k*TAU/6.),.42*sin(k*TAU/6.)),Vector3(.7,.3,.06),"8a8f88",Vector3(k*TAU/6.,0,0))
	g.rod(Vector3(5.8,.3,1.2),Vector3(6.9,.1,1.2),.16,PIPE,1.,8)
	b.low(p,0.,Vector2(5.95,1.75))

# Water tower of the works, tall on five legs, with the name nobody repainted.
static func tank(b,p):
	var g=at(b,p)
	for k in 5:
		var a=k*TAU/5.+.3
		var d=Vector3(cos(a),0,sin(a))
		g.rod(d*2.3,d*1.9+Vector3(0,7.2,0),.17,PIPE,1.,8)
		var e=Vector3(cos(a+TAU/5.),0,sin(a+TAU/5.))
		for j in 2:g.rod(d*(2.2-.2*j)+Vector3(0,.4+j*3.4,0),e*(2.-.2*j)+Vector3(0,3.6+j*3.4,0),.05,P.RUST,1.,4)
		earth(b,p).box(d*2.3+Vector3(0,.15,0),Vector3(.9,.3,.9),CONC[1])
		b.wall(p+Vector2(d.x,d.z)*2.2,0.,Vector2(.3,.3))
	g=at(b,p)
	g.solid(Vector3(0,7.4,0),Vector3(4.,.9,4.),"8f9a92",1.24,Vector3.ZERO,16)
	g.solid(Vector3(0,9.,0),Vector3(5.,2.5,5.),"a3aaa0",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,9.3,0),Vector3(5.06,.5,5.06),"8f3d2c",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,10.7,0),Vector3(5.1,1.,5.1),"7d877f",.14,Vector3.ZERO,16)
	g.rod(Vector3(0,.0,0),Vector3(0,7.,0),.3,"7d877f",1.,8)
	P.ring(g,Vector3(0,8.2,0),2.9,.04,DUTY,16)
	P.ladder(g,Vector3(.5,.3,2.35),Vector3(.5,8.,2.6),.5,14)
	for k in 7:P.grime(g,Vector3(sin(k*.9)*2.52,9.4,cos(k*.9)*2.52),Vector3(sin(k*.9+.2)*2.52,9.4,cos(k*.9+.2)*2.52),1.6,3,P.RUST)

# ---- the empty lake ------------------------------------------------------------------------
const RUINS=[[-84,-72,.3,3.2,2.4],[-93,-66,-.2,2.6,2.2],[-64,-68,.5,3.,2.3],[-46,-84,-.4,3.2,2.4],[-78,-99,.1,2.8,2.2],[-50,-94,.7,2.4,2.]]
static func lake(b):
	church(b,Vector2(-60,-84),.16)
	for v in RUINS:
		var p=Vector2(v[0],v[1])
		if b.area.road_gap(p)<v[3]+.4 or not b.open(p,[v[3],v[4]],v[2],.2):
			b.missed.append(["ruin",p])
			continue
		drowned(b,p,v[2],Vector2(v[3],v[4]))
	dredger(b,Vector2(62,-117),.35)
	for v in [[-38,-70,.6],[44,-78,-.5],[-22,-118,1.2],[40,-114,.2]]:groyne(b,Vector2(v[0],v[1]),v[2])
	# Old field walls that came up with the mud.
	for v in [[[-104,-76],[-96,-72],[-88,-80]],[[-44,-104],[-38,-96],[-30,-96]],[[-70,-62],[-62,-58]],[[70,-70],[80,-76],[92,-74]],[[46,-104],[52,-112]]]:
		for w in M.along(v,1.3):
			if b.area.road_gap(w[0])<.5 or not b.open(w[0],[.6,.4],w[1],.1):continue
			var g=earth(b,w[0],w[1])
			for j in 3:g.solid(Vector3((j-1)*.42,.16+.1*sin(w[2]*3.+j),.1*cos(j*4.)),Vector3(.6,.44,.6),Color(STONE[j]).darkened(.12),.7,Vector3(0,j+w[2],0),6)
			b.low(w[0],w[1],Vector2(.65,.3))
	# Gauges: striped posts that tell how high it stood.
	for v in [[-96,-46],[-34,-64],[40,-66],[92,-46],[-108,-60]]:
		var p=Vector2(v[0],v[1])
		if not b.open(p,[.3,.3],0.,.2) or not b.area.inside(p):continue
		var g=at(b,p,.2)
		for j in 8:g.box(Vector3(0,.3+j*.55,0),Vector3(.3,.55,.12),"c9c3ae" if j%2 else "8f3d2c")
		b.low(p,0.,Vector2(.2,.2))

# Walls up to the hip, a mud line all round and silt on the floor.
static func drowned(b,p,yaw,half):
	var tint=Color(STONE[int(absf(p.x))%3])
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.45],tint,2.2)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[],tint,2.2)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[],tint,2.2)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],tint,2.2)
	var g=earth(b,p,yaw)
	g.box(Vector3(0,.02,0),Vector3(half.x*2.,.06,half.y*2.),"6b5d46")
	for k in 4:g.solid(Vector3(sin(k*2.4)*half.x*.7,.12,cos(k*3.1)*half.y*.6),Vector3(1.1,.3,.8),"77694f",.6,Vector3(0,k,0),7)
	g.box(Vector3(-half.x*.4,.3,-half.y*.5),Vector3(.24,.2,half.y*1.6),"4d4031",Vector3(.3,.4,0))

static func church(b,p,yaw):
	var half=Vector2(5.4,3.5)
	var tint=Color(STONE[0])
	for i in 7:
		for j in 4:
			if (i*3+j)%7==0:continue
			earth(b,off(p,yaw,(i-3)*1.5,(j-1.5)*1.6),yaw).box(Vector3(0,.02,0),Vector3(1.46,.07,1.56),Color("7d7462").darkened(.05*((i+j)%3)))
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.3,.8],tint,3.4,1.2)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[],tint,3.4)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],tint,3.4,1.3)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.6],tint,3.4,1.2)
	# The tower stood above the water all those years, with a light on it.
	var q=off(p,yaw,-half.x-1.7,-half.y+1.)
	var g=earth(b,q,yaw)
	for k in 6:
		g.box(Vector3(0,.7+k*1.2,0),Vector3(3.5-.05*k,1.22,3.5-.05*k),Color(STONE[k%3]).darkened(.2 if k<4 else .0))
		for s in [-1,1]:g.box(Vector3(s*1.6,.7+k*1.2,1.62),Vector3(.5,.9,.4),Color(STONE[(k+1)%3]).darkened(.12))
	g.box(Vector3(0,5.1,1.74),Vector3(3.6,.22,.1),"c1b89f")
	var s=shed(b,q,yaw)
	s.box(Vector3(0,1.2,1.77),Vector3(1.2,2.2,.1),"2a2723")
	s.box(Vector3(0,6.1,1.66),Vector3(1.1,1.4,.1),"1f1d1b")
	s.solid(Vector3(0,8.1,0),Vector3(3.9,1.4,3.9),"6b4a3c",.12,Vector3(.06,0,.05),4)
	var m=at(b,q,yaw)
	m.solid(Vector3(0,6.1,1.5),Vector3(.8,.8,.5),"8f7a45",.6,Vector3.ZERO,10)
	m.rod(Vector3(0,8.7,0),Vector3(.2,10.,0),.05,P.IRON,1.,5)
	m.solid(Vector3(.2,10.1,0),Vector3(.4,.5,.4),"b04a34",.7,Vector3.ZERO,8)
	b.wall(q,yaw,Vector2(1.8,1.8))
	for k in 5:
		var w=off(p,yaw,-2.+k*1.5,sin(k*2.)*1.2)
		if b.open(w,[.9,.3],yaw,.2):
			earth(b,w,yaw+.2*sin(k*3.)).box(Vector3(0,.3,0),Vector3(.35,.5,1.7),"5b4c39",Vector3(0,.1*k,.1*sin(k)))

# Rock groyne on the bed: cover on open ground.
static func groyne(b,p,yaw):
	if not b.open(p,[3.6,.9],yaw,.2) or b.area.road_gap(p)<2.:
		b.missed.append(["groyne",p])
		return
	var g=earth(b,p,yaw)
	for k in 11:g.solid(Vector3((k-5)*.64,.34+.12*sin(k*2.),.4*sin(k*2.7)),Vector3(1.1,.9+.3*sin(k*1.7),1.1),Color(STONE[k%3]).darkened(.1),.62,Vector3(0,k,0),7)
	b.low(p,yaw,Vector2(3.5,.8))

# A hull from seven stations: keel, chine and gunwale.
static func hull(g,long,wide,high,tint,deck,blunt=.0,wale="d2c9b2"):
	var rows=[]
	for k in 9:
		var t=k/4.-1.
		var w=wide*.5*(1.-pow(maxf(0.,t),2.6)*(1.-blunt))*(1.-pow(maxf(0.,-t),3.)*.32)
		var top=high*(1.+.16*t*t)
		rows.append([Vector3(t*long*.5,high*.38*pow(maxf(0.,t),2.),0),Vector3(t*long*.5*.985,top*.5,w*.86),Vector3(t*long*.5,top,w)])
	for k in 8:
		var a=rows[k]
		var c=rows[k+1]
		for s in [-1.,1.]:
			var m=Vector3(1,1,s)
			face(g,[a[0]*m,c[0]*m,c[1]*m,a[1]*m],Color(tint).darkened(.28),Vector3(0,-.6,s))
			face(g,[a[1]*m,c[1]*m,c[2]*m,a[2]*m],Color(tint).darkened(.05*(k%2)),Vector3(0,0,s))
			g.rod(a[2]*m,c[2]*m,.05*maxf(1.,high*.6),wale,1.,4)
		var d=Vector3(0,-.12,0)
		face(g,[a[2]*Vector3(1,1,-1)+d,c[2]*Vector3(1,1,-1)+d,c[2]+d,a[2]+d],Color(deck).darkened(.07*(k%2)),Vector3.UP)
	var e=rows[0]
	face(g,[e[0],e[1],e[2],e[2]*Vector3(1,1,-1),e[1]*Vector3(1,1,-1)],Color(tint).darkened(.12),Vector3.LEFT)

# The dredger sat down when the water left and leans on its bucket ladder.
static func dredger(b,p,yaw):
	var g=at(b,p,yaw)
	var old=P.turn(g,Vector3(0,-.35,0),Vector3(.07,0,-.03))
	hull(g,16.,6.2,2.1,"7a4436","7d776a",.75)
	for s in [-1,1]:
		for k in 9:g.rod(Vector3(-7.+k*1.6,2.1,s*2.8),Vector3(-7.+k*1.6,3.,s*2.75),.04,"a19c8c",1.,4)
		g.rod(Vector3(-7.2,3.,s*2.75),Vector3(5.8,3.,s*2.75),.04,"a19c8c",1.,4)
	g.box(Vector3(-4.6,3.2,0),Vector3(4.2,2.4,3.6),"b5ad98")
	g.box(Vector3(-4.6,4.5,0),Vector3(4.6,.18,4.),"5f6b68")
	g.box(Vector3(-4.2,5.4,-.4),Vector3(2.4,1.7,2.4),"a9a18c")
	g.box(Vector3(-4.2,5.5,.82),Vector3(2.,.8,.06),"2f3f43")
	g.box(Vector3(-4.2,6.35,-.4),Vector3(2.8,.16,2.8),"8f3d2c")
	for j in 2:g.box(Vector3(-5.6+j*1.6,3.4,1.82),Vector3(.8,.8,.06),"2f3f43")
	g.rod(Vector3(-6.,4.6,-1.),Vector3(-6.,7.4,-1.),.32,"4a4540",.9,9)
	# Bucket ladder over the bow.
	for s in [-1,1]:
		g.rod(Vector3(-.6,4.2,s*.7),Vector3(10.2,.7,s*.7),.13,DUTY,1.,6)
		g.rod(Vector3(3.2,2.,s*1.6),Vector3(4.4,6.2,0),.12,DUTY,1.,6)
	g.rod(Vector3(4.4,6.2,0),Vector3(9.2,1.4,0),.04,P.IRON,1.,4)
	g.rod(Vector3(4.4,6.2,0),Vector3(-3.,4.6,0),.04,P.IRON,1.,4)
	for k in 9:
		var u=k/8.
		g.solid(Vector3(lerpf(-.2,10.2,u),lerpf(4.5,1.1,u),0),Vector3(.7,.7,1.1),P.RUST if k%2 else "5d5650",.7,Vector3(0,0,-.35),6)
	P.scab(g,Vector3(1.,2.02,.6),2.4,1.,P.RUST,3.,.3)
	P.scab(g,Vector3(3.,2.02,-1.),1.8,.8,P.RUST,5.,1.3)
	g.frame=old
	var e=earth(b,p,yaw)
	for k in 14:e.solid(Vector3(cos(k*TAU/14.)*8.,.1,sin(k*TAU/14.)*3.4),Vector3(2.4,.6,1.4),"77694f" if k%2 else "6b5d46",.5,Vector3(0,k,0),7)
	b.wall(p,yaw,Vector2(7.6,2.9))
	b.low(off(p,yaw,9.2,0),yaw,Vector2(1.8,.9))

# ---- boat club -----------------------------------------------------------------------------
const COATS=["c9c4b2","3f6478","8c4636","5b6b52","b5aa90"]
static func yacht(b,p,yaw,n,down):
	if not b.open(p,[3.6,1.5],yaw,.15) or b.area.road_gap(p)<1.6 or not b.area.inside(p):
		b.missed.append(["yacht",p])
		return
	var g=at(b,p,yaw)
	var lift=0. if down else 1.
	var old=P.turn(g,Vector3(0,lift-(.1 if down else 0.),0),Vector3(.55 if down else 0.,0,.03*sin(n)))
	hull(g,6.8,2.2,1.1,COATS[n%5],"a5895e",.0,"8a6a44")
	g.box(Vector3(.4,1.3,0),Vector3(2.2,.5,1.1),"d0c8b2" if n%2 else "b8ab8d")
	g.box(Vector3(.4,1.34,.56),Vector3(1.6,.2,.04),"2f3f43")
	g.box(Vector3(-1.9,1.03,0),Vector3(1.5,.1,1.),"5d4a34")
	g.box(Vector3(-.2,-.35,0),Vector3(1.6,.9,.16),"5b3a30")
	if n%3!=2:
		g.rod(Vector3(1.4,1.1,0),Vector3(1.3,7.4,0),.06,"b9ab88",.7,6)
		g.rod(Vector3(1.4,1.7,0),Vector3(-2.4,1.8,.1),.05,"b9ab88",1.,5)
		if n%2:g.solid(Vector3(-.5,1.95,0),Vector3(3.4,.34,.36),"8f8a78",.8,Vector3.ZERO,8)
		for s in [-1,1]:g.rod(Vector3(1.3,7.2,0),Vector3(1.3,1.1,s*.95),.012,P.CHROME,1.,3)
		g.rod(Vector3(1.3,7.2,0),Vector3(3.4,1.3,0),.012,P.CHROME,1.,3)
	g.frame=old
	if not down:
		for x in [-1.6,1.4]:
			g.box(Vector3(x,.1,0),Vector3(.18,.18,2.4),"5a5650")
			for s in [-1,1]:g.rod(Vector3(x,.1,s*1.1),Vector3(x,1.35,s*.95),.06,"8f3d2c",1.,5)
	b.wall(p,yaw,Vector2(3.4,1.05))

static func club(b):
	for v in [[-133,-101,.1,0,0],[-133,-94,.05,1,0],[-133,-87,-.08,2,0],[-121,-98,.12,3,0],[-121,-90,-.1,4,1],[-120,-82,0.,5,0],[-90,-101,.3,6,1],[-94,-114,-.5,1,1],[-78,-122,2.4,3,1]]:yacht(b,Vector2(v[0],v[1]),v[2],v[3],v[4]==1)
	# Two piers that end in the air. The mud is a metre and a half below them.
	for v in [[Vector2(-98,-95),Vector2(-82,-97)],[Vector2(-93,-107),Vector2(-74,-108)]]:
		var way=v[0].direction_to(v[1])
		var yaw=-way.angle()
		var n=int(v[0].distance_to(v[1])/1.2)
		for k in n:
			var p=v[0].lerp(v[1],(k+.5)/n)
			if b.area.road_gap(p)<1. or not b.open(p,[.6,1.],yaw,.0):continue
			var g=Pine.wood(b,p,yaw)
			var gone=k in [5,9]
			for j in 3:
				if gone and j:continue
				g.box(Vector3((j-1)*.4,1.12+.02*sin(k*3.+j),0),Vector3(.36,.09,1.9),Pine.TIMBER[(k+j)%4],Vector3(0,.03*sin(k*2.+j),0))
			for s in [-1,1]:
				g.box(Vector3(0,.98,s*.7),Vector3(1.24,.18,.14),"54452f")
				if k%2==0:g.rod(Vector3(0,0,s*.85),Vector3(0,1.7 if k%4==0 else 1.1,s*.85),.12,"5a4a36",.9,7)
				if k%3==1:g.solid(Vector3(.2,.9,s*1.05),Vector3(.5,.5,.24),P.RUBBER,1.,Vector3(PI*.5,0,0),10)
			b.low(p,yaw,Vector2(.62,1.))
	M.pylon(b,Vector2(-120,-72),0.,"LAKE CLUB","shop",4.6)

# ---- gate works ------------------------------------------------------------------------------
static func gates_yard(b):
	Base.gantry(b,Vector2(142,26),0.)
	# A new leaf under the hook, one on trestles, ribs of a third.
	var g=at(b,Vector2(142,23))
	leaf(g,Vector3(0,2.6,0),Vector3(-.06,0,.02),7.4,3.4,1)
	for s in [-1,1]:g.box(Vector3(s*2.4,.45,0),Vector3(.5,.9,1.6),"6b4a34")
	b.wall(Vector2(142,23),0.,Vector2(3.8,.6))
	g=at(b,Vector2(112,17.4),.1)
	leaf(g,Vector3(0,.8,0),Vector3(-PI*.5,0,0),6.8,3.2,4)
	for s in [-1,1]:g.box(Vector3(s*2.6,.35,0),Vector3(.4,.7,3.),"6b4a34")
	b.low(Vector2(112,17.4),.1,Vector2(3.5,1.7))
	g=at(b,Vector2(112,47.4),.35)
	for k in 5:g.box(Vector3((k-2)*1.2,.6,0),Vector3(.16,1.2,2.6),P.RUST)
	for s in [-1,1]:g.box(Vector3(0,1.,s*1.),Vector3(6.,.16,.2),"8c5a44")
	b.low(Vector2(112,47.4),.35,Vector2(3.1,1.4))
	# Rolled pipe, large enough to hide in.
	for v in [[158,44,1.4],[161,32,1.5],[104,46,.3]]:
		var p=Vector2(v[0],v[1])
		if not b.open(p,[2.4,1.5],v[2],.1):
			b.missed.append(["shell pipe",p])
			continue
		g=at(b,p,v[2])
		g.rod(Vector3(-2.3,1.3,0),Vector3(2.3,1.3,0),1.3,"8a5f48",1.,16)
		for x in [-2.28,2.28]:
			g.rod(Vector3(x-.05,1.3,0),Vector3(x+.05,1.3,0),1.36,"6d4a3a",1.,16)
			g.rod(Vector3(x*1.03-.02,1.3,0),Vector3(x*1.03+.02,1.3,0),1.16,"1d1b1a",1.,16)
		b.wall(p,v[2],Vector2(2.35,1.25))
	M.hatch(b,Vector2(142,17.6),0.,Vector2(4.4,.8),Kit.YELLOW)
	M.palisade(b,[[92,46],[101,56],[112,60],[126,62]],[[7,5],[30,5]])
	M.pylon(b,Vector2(102.6,20.4),.1,"GATE WORKS","depot",4.8)

# ---- meadow and village -----------------------------------------------------------------------
# Where the flood set down what it had carried through the village.
static func meadow(b):
	var p=Vector2(33,88)
	var e=earth(b,p,.3)
	e.solid(Vector3(0,.5,0),Vector3(9.4,1.3,6.),"5a4b36",.5,Vector3.ZERO,10)
	e.solid(Vector3(1.6,1.1,-.6),Vector3(5.2,1.3,3.6),"66563f",.5,Vector3(0,.4,0),9)
	var car=Geo.new()
	Props.draw(car,"hulk",[],1.)
	var tops=[["6b7a80",0],["8b5344",1],["5d6b56",2]]
	for v in [[-2.8,.5,1.2,.4,.5,-.12],[1.,1.3,-.4,1.8,-.25,.2],[3.2,.8,1.,2.6,.2,.35],[-.4,1.9,.6,.9,.9,.1]]:
		b.hard.at()
		b.hard.copy(Transform3D(Basis(Vector3.UP,.3),Vector3(p.x,0,p.y))*Transform3D(Basis.from_euler(Vector3(v[4],v[3],v[5])),Vector3(v[0],v[1],v[2])),car)
	for k in 9:
		var g=Pine.wood(b,p,.3+k*.7)
		g.rod(Vector3(-2.4+.3*k,.9+.12*k,1.6*sin(k*2.)),Vector3(1.6+.3*k,1.5-.1*k,1.8*cos(k*2.)),.16,Pine.BARK,.7,7)
	for k in 6:
		var g=shed(b,p,.3+k)
		g.box(Vector3(2.2*sin(k*2.),1.5,1.6*cos(k*1.4)),Vector3(2.,.07,1.),["7a6b58","5d6b63","8f3d2c"][k%3],Vector3(.4*sin(k*3.),k,.3))
	b.wall(p,.3,Vector2(4.3,2.7))
	# Mud and rows of reed lie the way the water went.
	for v in [[26,72,.9],[40,102,1.2],[30,106,.8],[64,92,.5],[82,86,.7]]:
		var q=Vector2(v[0],v[1])
		if b.open(q,[2.4,.8],v[2],.2) and b.area.road_gap(q)>1.:b.put(["driftwood"],q,v[2])
	M.jersey(b,[[50,72],[56,74],[60,80]])
	for v in [[76,92,.3],[79.4,90.6,.4],[70,79,1.2]]:Kit.cot(b,Vector2(v[0],v[1]),v[2],.4)

static func village(b):
	M.brick(b,[[-92,93.4],[-92,84],[-92,72],[-60,72],[-60,93]],[[7,3],[30,5],[46,5],[66,4]])
	M.tactile(b,Vector2(-76,84.4),Vector2(-76,92))
	M.pylon(b,Vector2(-62.4,24.4),.2,"SPILLWAY","office",4.6)
	# Ground of the works team, later the landing place.
	for v in [[[-67,110],[-54,110]],[[-67,131],[-54,131]],[[-67,110],[-67,131]],[[-54,110],[-54,131]],[[-67,120.5],[-54,120.5]]]:Kit.paint(b,Vector2(v[0][0],v[0][1]),Vector2(v[1][0],v[1][1]),.14,Kit.WHITE,1.6)
	var g=at(b,Vector2(-60.5,109.6),PI)
	P.tube(g,[Vector3(-2.,0,0),Vector3(-2.,2.2,0),Vector3(2.,2.2,0),Vector3(2.,0,0)],.07,"d0cbb8",6)
	for k in 8:g.rod(Vector3(-2.+k*.57,2.2,0),Vector3(-2.+k*.57,.1,-1.1),.012,"b9b6a4",1.,3)
	b.low(Vector2(-60.5,109.6),0.,Vector2(2.1,.12))
	M.parking(b,Vector2(-94,7.6),0.,5,.7)
	Kit.plots(b,func(p):
		var name=b.area.district(p).name
		if name=="WORKERS' VILLAGE":return ["8b8a80",["pale","rail","pale"][int(absf(p.x))%3]]
		if name in ["WATER WORKS","BOAT CLUB","SWITCHYARD"]:return ["82827b",""]
		return null)
