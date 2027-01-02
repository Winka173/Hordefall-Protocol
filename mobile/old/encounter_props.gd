extends RefCounted
# Set pieces of the radio calls. Each one is a single mesh, built once and kept,
# with a silhouette that still reads from the play camera.
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Marks=preload("res://old/ground_marks.gd")
const Flight=preload("res://old/flight.gd")
const Base=preload("res://old/airbase.gd")
const Transport=preload("res://old/departure.gd")
const Fixtures=preload("res://old/fixtures.gd")
const OLIVE="59603f"
const CANVAS="8d8560"
const RED="b23a26"
const WHITE="e4dac0"
const CYAN="7fd6dc"
const LIME="b6dc4c"
const AMBER="f0b840"
static var cache={}

static func node(parent,key):
	if not cache.has(key):
		var g=Geo.new()
		draw(g,key)
		cache[key]=g.mesh(Geo.Paint.MACHINE)
	var model=MeshInstance3D.new()
	model.mesh=cache[key]
	parent.add_child(model)
	return model

# Four ragged wedges that point at the spot. They never close into an outline.
static func pointer(parent,tint="79e9f9"):
	var key="pointer"+tint
	if not cache.has(key):
		var verts=PackedVector3Array()
		var colors=PackedColorArray()
		for i in 4:
			var b=Basis(Vector3.UP,PI*.25+i*PI*.5)
			for v in [[Vector3(-.3,0,1.92),0.],[Vector3(.33,0,1.84),0.],[Vector3(.02,0,1.16),.85],[Vector3(-.12,0,2.2),.0],[Vector3(.17,0,2.3),0.],[Vector3(.01,0,1.66),.6]]:
				verts.append(b*v[0])
				colors.append(Color(tint,maxf(.16,v[1])))
		cache[key]=Marks.shape(verts,colors)
	var model=MeshInstance3D.new()
	model.mesh=cache[key]
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(model)
	return model

# A torn fan along +Z. Used for steam, energy arms and strike directions.
static func fan(parent,length,half,tint,alpha):
	var key="fan%.1f/%.2f/%s"%[length,half,tint]
	if not cache.has(key):
		var verts=PackedVector3Array()
		var colors=PackedColorArray()
		for i in 7:
			var a=lerpf(-half,half,i/7.)
			var b=lerpf(-half,half,(i+1)/7.)
			var r=length*(.86+.14*absf(sin(i*2.7+1.)))
			var q=length*(.86+.14*absf(sin((i+1)*2.7+1.)))
			var near=.42
			for v in [[Vector3(sin(a)*near,0,cos(a)*near),1.],[Vector3(sin(a)*r,0,cos(a)*r),.25],[Vector3(sin(b)*q,0,cos(b)*q),.25],
				[Vector3(sin(a)*near,0,cos(a)*near),1.],[Vector3(sin(b)*q,0,cos(b)*q),.25],[Vector3(sin(b)*near,0,cos(b)*near),1.]]:
				verts.append(v[0])
				colors.append(Color(tint,alpha*v[1]))
		cache[key]=Marks.shape(verts,colors)
	var model=MeshInstance3D.new()
	model.mesh=cache[key]
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(model)
	return model

static func water(parent,size):
	var model=MeshInstance3D.new()
	model.mesh=PlaneMesh.new()
	model.mesh.size=size
	model.material_override=ShaderMaterial.new()
	model.material_override.shader=preload("res://old/flood.gdshader")
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(model)
	return model

static func bird(g,rescue=true):
	var b=Flight.new()
	g.level.add_child(b)
	b.construct(g,rescue)
	b.scale=Vector3.ONE*.69
	b.engine.volume_db=-23.
	return b

static func plane(g):
	var b=Base.aircraft(true).build(g.level,Geo.Paint.AIRCRAFT)
	Base.propellers(b)
	b.scale=Vector3.ONE*.92
	return b

static func vehicle(g,i):
	var root=Node3D.new()
	g.level.add_child(root)
	if i==1:g.arena.car(Vector2.ZERO,0,"cec1a4",true,true,true).build(root,Geo.Paint.VEHICLE)
	else:
		var t=Transport.new()
		t.transport(root,i==2)
		t.door.position=Vector3(-1.507,1.416,-.08)
		root.scale=Vector3.ONE*.7
	return root

# Civilians share the soldier body, so the coat and headwear carry the role.
static func person(g,p,look):
	var n=g.make_actor(0,p)
	n.equip(0,[])
	n.weapon.visible=false
	n.scale=Vector3.ONE*.88
	var id={"doctor":"p2","mechanic":"p1","civ0":"c1","civ1":"c3","civ2":"c5","civ3":"c7","operator":"a11","trader":"p9","merchant":"p10"}.get(look,"c0")
	n.Wardrobe.outfit(n,id)
	return n

static func lie(n):
	n.pivot.rotation.x=-1.48
	n.pivot.position.y=-.72

static func beacon(g,p,tint):
	g.solid(p+Vector3(0,.05,0),Vector3(.22,.1,.22),P.IRON)
	g.rod(p+Vector3(0,.1,0),p+Vector3(0,.34,0),.05,tint)
	g.solid(p+Vector3(0,.4,0),Vector3(.14,.13,.14),tint,.5)

static func radio(g,p):
	P.crate(g,p,Vector3(.72,.52,.44),OLIVE)
	g.solid(p+Vector3(0,.68,0),Vector3(.56,.32,.32),"3f473a")
	for i in 3:g.box(p+Vector3(-.16+i*.15,.7,.17),Vector3(.08,.1,.03),AMBER if i else LIME)
	g.rod(p+Vector3(.22,.8,0),p+Vector3(.3,2.4,-.1),.022,P.IRON)

static func flag(g,p,torn=false):
	g.rod(p,p+Vector3(0,2.7,0),.04,P.CAST)
	if torn:
		g.solid(p+Vector3(.26,2.1,.03),Vector3(.44,.36,.03),"6d4635",.5,Vector3(0,0,-.4),4)
		g.solid(p+Vector3(.42,1.82,.03),Vector3(.16,.26,.03),"6d4635",.3,Vector3(0,0,-.7),4)
	else:
		g.box(p+Vector3(.42,2.42,0),Vector3(.8,.46,.03),"4f7a58",Vector3(0,.12,.04))
		g.box(p+Vector3(.42,2.42,.02),Vector3(.24,.24,.02),WHITE,Vector3(0,.12,.79))

static func tent(g,tint,cross):
	for s in [-1,1]:
		g.box(Vector3(0,1.2,s*.72),Vector3(2.8,.06,1.76),tint,Vector3(s*.72,0,0))
		g.rod(Vector3(s*1.36,0,0),Vector3(s*1.36,1.86,0),.05,P.WOOD)
		for t in [-1,1]:g.rod(Vector3(s*1.36,1.7,0),Vector3(s*1.9,.04,t*1.5),.014,P.BONE,1.,4)
	g.rod(Vector3(-1.46,1.83,0),Vector3(1.46,1.83,0),.05,P.WOOD)
	g.box(Vector3(-1.34,.86,0),Vector3(.05,1.5,1.5),Color(tint).darkened(.3))
	if cross:
		for v in [Vector3(1.02,.05,.3),Vector3(.3,.05,1.02)]:g.box(Vector3(0,1.27,.78),v,RED,Vector3(.72,0,0))
	else:
		for i in 3:P.scab(g,Vector3(-.7+i*.7,1.3,.76),.4,.2,"564f39",i,i)
	P.bag(g,Vector3(1.7,0,.7),"6f5138",.4)
	P.suitcase(g,Vector3(1.6,0,-.5),"54646a",Vector3(0,.6,0))

static func screen(g,p,tint=CYAN,w=.56):
	g.box(p,Vector3(w,.42,.08),P.IRON,Vector3(-.16,0,0))
	g.box(p+Vector3(0,.005,.05),Vector3(w*.84,.32,.02),tint,Vector3(-.16,0,0))
	for i in 3:g.box(p+Vector3(-w*.18,.08-i*.08,.067),Vector3(w*.36,.02,.01),"1c3336",Vector3(-.16,0,0))

static func organ(g,p,k,tint="b4c94f"):
	for i in 6:
		var d=Vector3(cos(i*TAU/6.),0,sin(i*TAU/6.))*.5*k
		g.rod(p+d*1.5,p+d*.6+Vector3.UP*.5*k,.09*k,"6a3037",.7,5)
	g.solid(p+Vector3.UP*.55*k,Vector3(.8,1.1,.76)*k,"7d3a40",.5)
	for i in 4:g.solid(p+Vector3(.28*sin(i*2.4),.42+.22*i,.3*cos(i*2.4))*k,Vector3(.34,.36,.34)*k,tint,.6)

static func pipe_valve(g,p,tint):
	g.rod(p,p+Vector3(0,1.02,0),.13,P.CAST)
	g.solid(p+Vector3(0,.56,0),Vector3(.44,.18,.44),P.IRON)
	P.ring(g,p+Vector3(0,1.02,.3),.36,.05,tint,10,Vector3.BACK)
	for i in 2:g.rod(p+Vector3(cos(i*PI*.5),sin(i*PI*.5),0)*.34+Vector3(0,1.02,.3),p-Vector3(cos(i*PI*.5),sin(i*PI*.5),0)*.34+Vector3(0,1.02,.3),.035,tint)

static func draw(g,key):
	match key:
		"post":
			P.sandbags(g,Vector3(-1.9,0,1.25),Vector3(1.9,0,1.25))
			for s in [-1,1]:P.sandbags(g,Vector3(s*2.05,0,1.1),Vector3(s*2.05,0,-.5),2)
			radio(g,Vector3(-.85,0,0))
			P.crate(g,Vector3(.95,0,.15),Vector3(.9,.46,.56),"6d6f46",.3)
			P.crate(g,Vector3(1.05,.46,.15),Vector3(.7,.36,.46),OLIVE,-.2)
			flag(g,Vector3(-1.7,0,-.4))
		"ruin":
			P.sandbags(g,Vector3(-1.9,0,1.25),Vector3(-.2,0,1.35),2)
			P.sandbags(g,Vector3(1.9,0,.2),Vector3(1.6,0,-1.1),2)
			P.stain(g,Vector3(.3,0,.1),Vector2(3.2,2.4),"4a2420")
			P.crate(g,Vector3(-.7,0,-.2),Vector3(1.1,.5,.6),"6d5b3a",.7)
			for i in 5:g.solid(Vector3(sin(i*2.4)*1.2,.08,cos(i*2.4)*.9),Vector3(.3,.14,.2),P.IRON,.7,Vector3(0,i,0),5)
			g.rod(Vector3(.6,.05,-.5),Vector3(1.8,.9,-.9),.05,P.WOOD)
			flag(g,Vector3(-1.5,0,-.4),true)
		"flare":
			beacon(g,Vector3(.5,0,.7),"ff5a35")
			P.bag(g,Vector3(-.8,0,.5),OLIVE,.5)
			g.box(Vector3(.9,.03,-.3),Vector3(.7,.05,.42),"6b5a3b",Vector3(0,.5,0))
			for i in 7:g.rod(Vector3(-.4+.17*i,.03,.95+.06*sin(i*3.)),Vector3(-.28+.17*i,.03,.99+.06*cos(i*2.)),.018,"cfa048",1.,5)
		"stand":
			g.box(Vector3(-.2,.5,.9),Vector3(1.9,.09,1.),P.PLANK,Vector3(1.25,.08,0))
			P.crate(g,Vector3(-1.2,0,.2),Vector3(.8,.6,.6),"7a6440",.2)
			P.stain(g,Vector3(0,0,0),Vector2(1.7,1.4),"4a2420")
			beacon(g,Vector3(.95,0,.5),"ff5a35")
		"medtent":tent(g,"b7ae8c",true)
		"shelter":
			tent(g,"7d6b48",false)
			P.sandbags(g,Vector3(-1.4,0,1.95),Vector3(.5,0,1.95),1)
		"generator":
			g.solid(Vector3(0,.62,0),Vector3(1.7,.95,.96),"a5783e",.95)
			g.box(Vector3(-.35,.66,.5),Vector3(.72,.62,.03),"221f1e")
			for i in 4:g.rod(Vector3(-.6+i*.17,.5,.5),Vector3(-.55+i*.17,.26,.8),.022,[RED,AMBER,"3f6fa0","2a2625"][i],1.,4)
			g.box(Vector3(-.4,.05,1.1),Vector3(.7,.05,.56),"8d6a3f",Vector3(0,.3,0))
			g.box(Vector3(.45,.75,.5),Vector3(.5,.36,.03),P.CAST)
			g.rod(Vector3(.62,1.1,0),Vector3(.62,1.6,0),.09,P.IRON)
			P.crate(g,Vector3(1.4,0,.6),Vector3(.56,.36,.34),RED,.4)
		"tower":
			P.truss(g,Vector3(0,0,0),Vector3(0,2.1,0),1.5,3,P.WOOD,.07)
			g.box(Vector3(0,2.15,0),Vector3(1.9,.1,1.9),P.PLANK)
			P.sandbags(g,Vector3(-.85,2.2,.85),Vector3(.85,2.2,.85),1)
			for s in [-1,1]:g.rod(Vector3(s*.85,2.2,-.85),Vector3(s*.85,3.6,-.85),.05,P.WOOD)
			g.box(Vector3(0,3.6,-.2),Vector3(2.,.06,1.6),"5f6b43",Vector3(.16,0,0))
			P.ladder(g,Vector3(.9,0,1.3),Vector3(.9,2.2,.95),.5,7,P.WOOD)
		"planks":
			P.crate(g,Vector3(-.4,0,0),Vector3(1.,.42,.6),"76633d",.3)
			for i in 6:g.box(Vector3(.7,.06+i*.07,-.2),Vector3(1.6,.06,.24),P.PLANK,Vector3(0,.08*sin(i*2.),0))
			g.rod(Vector3(-.5,.44,.1),Vector3(-.2,.5,.2),.04,P.WOOD)
			g.box(Vector3(-.17,.52,.21),Vector3(.14,.1,.1),P.CHROME)
		"ammo":
			for i in 3:P.crate(g,Vector3(-.9+.66*i,0,-1.+.1*(i%2)),Vector3(.6,.4,.44),"6b6f42",.1*i)
			P.crate(g,Vector3(-.5,.4,-1.),Vector3(.6,.36,.44),OLIVE)
			P.sandbags(g,Vector3(-1.2,0,1.),Vector3(1.2,0,1.),2)
			for i in 9:g.rod(Vector3(.4+.07*i,.04,-.45),Vector3(.42+.07*i,.04,-.34),.02,"cfa048",1.,5)
		"drone":
			P.stain(g,Vector3(0,0,.2),Vector2(3.2,1.8),"3a322b")
			g.solid(Vector3(0,.24,0),Vector3(1.04,.33,.76),"5f8986",.68,Vector3(.24,.4,.3))
			g.box(Vector3(.2,.3,.36),Vector3(.3,.24,.2),RED,Vector3(.24,.4,.3))
			for i in 4:
				var d=Vector3(cos(i*PI*.5+.6),.1+.14*(i%2),sin(i*PI*.5+.6))
				g.rod(Vector3(0,.25,0),d*.92,.05,"535348")
				if i:g.box(d*.98,Vector3(.8,.035,.1),"34343c",Vector3(.2,i,.3))
			g.solid(Vector3(-1.4,.08,.7),Vector3(.5,.06,.12),"34343c",1.,Vector3(0,.7,.1),4)
		"beacon":
			radio(g,Vector3(0,0,0))
			g.rod(Vector3(-.75,0,.2),Vector3(-.62,1.2,.1),.03,P.CAST)
			P.ring(g,Vector3(-.62,1.3,.1),.34,.03,WHITE,9,Vector3(.3,.6,.7).normalized())
			g.rod(Vector3(-.62,1.25,.1),Vector3(-.5,1.52,.4),.02,WHITE)
			beacon(g,Vector3(.85,0,.6),"4ee6d8")
		"lz":
			for s in [-1,1]:
				for t in [-1,1]:beacon(g,Vector3(s*2.5,0,t*2.1),"ff5a35")
				g.box(Vector3(s*.55,.025,0),Vector3(.26,.02,1.9),WHITE)
				g.box(Vector3(s*2.35,.025,0),Vector3(.09,.02,1.3),AMBER,Vector3(0,s*.1,0))
			g.box(Vector3(0,.025,0),Vector3(.9,.02,.26),WHITE)
			g.rod(Vector3(-2.7,0,-1.),Vector3(-2.7,2.,-1.),.03,P.CAST)
			g.solid(Vector3(-2.4,1.9,-1.),Vector3(.6,.26,.26),"d8622e",.5,Vector3(0,0,1.4),6)
		"crate","testcrate":
			var test=key=="testcrate"
			P.crate(g,Vector3.ZERO,Vector3(1.3,.86,.94),"5a6f74" if test else "6d6f46",.12)
			g.box(Vector3(0,.9,0),Vector3(1.1,.04,.16),CYAN if test else AMBER,Vector3(0,.12,0))
			for s in [-1,1]:g.rod(Vector3(s*.6,.86,0),Vector3(s*.95,.2,1.),.014,WHITE,1.,4)
			g.solid(Vector3(.1,.06,1.5),Vector3(2.,.08,1.1),"c9c2a8" if test else "b8b08c",.8,Vector3(0,.3,0),7)
			for i in 4:g.box(Vector3(-.6+i*.42,.12,1.5),Vector3(.06,.05,1.1),RED,Vector3(0,.3,0))
			if test:P.trefoil(g,Vector3(0,.46,.5),.26)
		"chute":
			for i in 10:
				var a=i*TAU/10.
				var b=(i+1)*TAU/10.
				var lo=[Vector3(cos(a)*1.5,1.9,sin(a)*1.5),Vector3(cos(b)*1.5,1.9,sin(b)*1.5)]
				var tint=Color("c9c2a8" if i%2 else RED)
				g.tri(lo[0],lo[1],Vector3(0,2.9,0),tint)
				g.tri(lo[1],lo[0],Vector3(0,2.9,0),tint.darkened(.3))
				if i%2==0:g.rod(Vector3(0,.8,0),lo[0],.012,WHITE,1.,3)
		"plane":
			P.stain(g,Vector3(0,0,.4),Vector2(6.6,3.4),"33291f")
			g.rod(Vector3(-2.7,.62,.4),Vector3(-.2,.8,0),.78,"6e7461",.95,12)
			g.rod(Vector3(.6,.7,.1),Vector3(2.9,.4,.7),.72,"6e7461",.3,12)
			g.rod(Vector3(-.2,.8,0),Vector3(-.12,.8,0),.62,"221f1e",1.,12)
			for i in 6:g.rod(Vector3(-.2,.8,0)+Vector3(0,cos(i*1.05),sin(i*1.05))*.66,Vector3(.24+.1*(i%3),.8,0)+Vector3(0,cos(i*1.05),sin(i*1.05))*.7,.04,P.CAST)
			g.box(Vector3(-1.5,.55,1.9),Vector3(1.1,.12,2.6),"7a806a",Vector3(.12,.2,.05))
			g.box(Vector3(1.2,.18,-1.7),Vector3(1.,.12,2.2),"7a806a",Vector3(-.1,.7,.14))
			g.solid(Vector3(-2.6,1.6,.4),Vector3(.9,1.2,.13),"6e7461",.5,Vector3(0,.1,.1),4)
			g.box(Vector3(-2.6,2.05,.4),Vector3(.52,.2,.16),RED,Vector3(0,.1,.1))
			for i in 4:g.box(Vector3(-2.2+i*.5,1.,1.03),Vector3(.24,.24,.04),"26363b")
		"box":
			P.crate(g,Vector3.ZERO,Vector3(.86,.54,.6),"7b6a3e",.2)
			g.box(Vector3(0,.56,0),Vector3(.3,.03,.62),AMBER,Vector3(0,.2,0))
		"buried":
			P.stain(g,Vector3(0,0,0),Vector2(2.3,1.7),"5b4128")
			P.crate(g,Vector3(0,-.22,0),Vector3(1.1,.56,.66),"57643f",.4)
			for i in 6:P.rock(g,Vector3(sin(i*2.4)*.95,0,cos(i*2.4)*.7),Vector3(.34,.2,.3),"6d5135",i)
			g.rod(Vector3(-.8,0,.5),Vector3(-1.05,1.4,.3),.035,P.WOOD)
			g.solid(Vector3(-.78,.1,.52),Vector3(.26,.36,.06),P.CHROME,.8,Vector3(-.2,.4,.2),5)
		"rack":
			g.box(Vector3(0,.95,-.3),Vector3(2.5,1.9,.12),"4c5441")
			for s in [-1,1]:g.box(Vector3(s*1.25,.95,0),Vector3(.1,1.9,.66),P.IRON)
			for y in [.12,1.,1.86]:g.box(Vector3(0,y,0),Vector3(2.5,.07,.6),P.CAST)
			for i in 5:
				var x=-.94+i*.47
				g.rod(Vector3(x,.2,.12),Vector3(x,.9,-.12),.04,"262829")
				g.box(Vector3(x,.32,.1),Vector3(.09,.3,.12),P.WOOD)
				g.rod(Vector3(x-.1,1.2,0),Vector3(x+.14,1.5,0),.05,"31352f")
			P.crate(g,Vector3(-.9,0,.95),Vector3(.8,.42,.5),"6b6f42",.3)
			P.hazard(g,Vector3(0,1.98,.05),2.4,.2,8)
		"stall":
			g.box(Vector3(0,.5,.55),Vector3(2.4,.12,.7),"4a3327")
			g.box(Vector3(0,.26,.86),Vector3(2.4,.5,.06),"33262a")
			for s in [-1,1]:g.rod(Vector3(s*1.2,0,-.6),Vector3(s*1.2,2.2,-.6),.05,P.WOOD)
			for s in [-1,1]:g.rod(Vector3(s*1.2,0,.9),Vector3(s*1.2,1.85,.9),.05,P.WOOD)
			for i in 5:g.box(Vector3(-1.04+i*.52,2.05,.14),Vector3(.52,.05,1.8),"3a2740" if i%2 else "6a2c33",Vector3(.21,0,0))
			for i in 4:g.solid(Vector3(-.9+i*.6,.7,.55),Vector3(.26,.3,.26),[LIME,RED,AMBER,"7a5aa0"][i],.6)
			g.rod(Vector3(1.2,1.8,.9),Vector3(1.2,1.5,1.1),.02,P.IRON)
			g.solid(Vector3(1.2,1.4,1.1),Vector3(.2,.26,.2),"ffcf6a",.8)
			P.crate(g,Vector3(-.9,0,-.4),Vector3(.8,.6,.5),"3d3540",.2)
		"cart":
			g.box(Vector3(0,.72,0),Vector3(1.9,.1,1.1),P.PLANK)
			for s in [-1,1]:
				P.ring(g,Vector3(s*.5,.42,.62),.42,.05,P.WOOD,12,Vector3.BACK)
				P.ring(g,Vector3(s*.5,.42,-.62),.42,.05,P.WOOD,12,Vector3.BACK)
				g.box(Vector3(0,.92,s*.52),Vector3(1.9,.3,.06),"9a6a35")
				g.rod(Vector3(-.94,.72,s*.4),Vector3(-1.9,.5,s*.34),.04,P.WOOD)
			for i in 3:g.rod(Vector3(-.6+i*.6,.8,-.5),Vector3(-.6+i*.6,1.9,0),.035,P.WOOD)
			g.box(Vector3(0,1.72,.34),Vector3(1.8,.05,1.06),"c08b3b",Vector3(.62,0,0))
			g.box(Vector3(0,1.72,-.34),Vector3(1.8,.05,1.06),"8c5a2c",Vector3(-.62,0,0))
			P.crate(g,Vector3(-.4,.76,.1),Vector3(.6,.4,.5),"6b6f42")
			g.solid(Vector3(.4,.98,.1),Vector3(.5,.42,.5),"b7a26a",.8)
			for i in 3:g.rod(Vector3(.95,.95-.2*i,-.3+.3*i),Vector3(1.05,.6-.2*i,-.3+.3*i),.07,P.CHROME)
		"bench":
			for s in [-1,1]:
				for t in [-1,1]:g.rod(Vector3(s*1.5,0,t*1.1-.2),Vector3(s*1.5,2.3,t*1.1-.2),.05,P.CAST)
			g.box(Vector3(0,2.35,-.2),Vector3(3.3,.07,2.5),"4f6b57",Vector3(.1,0,0))
			g.box(Vector3(0,.82,-.1),Vector3(2.5,.12,.86),P.PLANK)
			for s in [-1,1]:g.box(Vector3(s*1.05,.4,-.1),Vector3(.24,.8,.76),P.IRON)
			g.solid(Vector3(-.8,1.02,0),Vector3(.34,.3,.3),RED)
			g.rod(Vector3(-.8,1.02,.1),Vector3(-.8,1.02,.42),.05,P.CHROME)
			g.solid(Vector3(.1,.98,-.1),Vector3(.66,.24,.22),"6d6a64",.7)
			g.rod(Vector3(.6,.9,.1),Vector3(.75,1.5,-.1),.03,P.IRON)
			g.solid(Vector3(.78,1.52,.0),Vector3(.28,.14,.24),"ffd98a",.6)
			g.box(Vector3(0,1.5,-.54),Vector3(2.4,.9,.05),"5c5342")
			for i in 6:g.rod(Vector3(-1.+i*.4,1.72,-.49),Vector3(-1.+i*.4,1.36,-.49),.03,P.CHROME if i%2 else P.WOOD)
			P.crate(g,Vector3(1.5,0,.9),Vector3(.6,.7,.46),RED,-.3)
		"tank":
			g.solid(Vector3(0,.2,0),Vector3(1.9,.4,1.5),"454c50")
			g.rod(Vector3(0,.4,0),Vector3(0,2.1,0),.52,"8fe06c",1.,12)
			for y in [.45,1.25,2.1]:g.rod(Vector3(0,y,0),Vector3(0,y+.12,0),.6,P.CHROME,1.,12)
			for i in 4:
				var d=Vector3(cos(i*PI*.5+.8),0,sin(i*PI*.5+.8))
				g.rod(d*.62+Vector3.UP*.4,d*.62+Vector3.UP*2.2,.05,P.CAST)
			g.solid(Vector3(.05,1.25,0),Vector3(.3,.9,.3),"6d3a45",.6)
			screen(g,Vector3(-.95,1.05,.62),"9bf07a")
			g.box(Vector3(-.95,.5,.56),Vector3(.5,.7,.34),"33383b")
			P.tube(g,[Vector3(.6,1.9,0),Vector3(1.2,1.6,.2),Vector3(1.25,.3,.4)],.08,"27302e")
			P.trefoil(g,Vector3(.35,.24,.77),.18)
		"pods":
			P.stain(g,Vector3.ZERO,Vector2(3.4,2.),"3c4a2a")
			for i in 3:
				var x=-1.05+i*1.05
				g.solid(Vector3(x,.16,0),Vector3(.76,.32,.7),"4a4f4d")
				g.solid(Vector3(x,.7,0),Vector3(.52,.8,.5),["9bd74e","d98fb0","e8904a"][i],.6)
				for s in [-1,1]:g.rod(Vector3(x+s*.3,.3,0),Vector3(x+s*.16,1.2,0),.035,P.CHROME)
				g.solid(Vector3(x,1.2,0),Vector3(.42,.13,.42),"3a3e3d")
		"desk":
			g.box(Vector3(0,.74,0),Vector3(2.1,.08,.86),"a3a596")
			for s in [-1,1]:g.box(Vector3(s*.85,.36,0),Vector3(.34,.72,.8),"6f7369")
			screen(g,Vector3(-.4,1.12,.02))
			screen(g,Vector3(.32,1.1,.05),LIME,.46)
			g.box(Vector3(-.3,.8,.3),Vector3(.6,.03,.2),P.IRON)
			for i in 3:g.rod(Vector3(.72+i*.12,.78,.2),Vector3(.72+i*.12,1.04,.2),.045,[LIME,RED,CYAN][i])
			for i in 5:g.box(Vector3(sin(i*2.4)*1.3,.02,.8+.3*cos(i*1.7)),Vector3(.24,.01,.32),WHITE,Vector3(0,i,0))
		"cabinet":
			for i in 2:
				g.box(Vector3(-.36+i*.72,.72,0),Vector3(.66,1.44,.6),"5e6457" if i else "6b6a58")
				for j in 3:
					g.box(Vector3(-.36+i*.72,.3+j*.44,.31+(.26 if i==1 and j==1 else 0.)),Vector3(.58,.38,.04),"787c6b")
					g.box(Vector3(-.36+i*.72,.34+j*.44,.35+(.26 if i==1 and j==1 else 0.)),Vector3(.2,.05,.03),P.CHROME)
			g.box(Vector3(.36,.86,.45),Vector3(.5,.24,.3),WHITE)
			g.box(Vector3(-.3,1.48,0),Vector3(.4,.05,.32),RED,Vector3(0,.3,0))
		"chest":
			P.stain(g,Vector3.ZERO,Vector2(2.6,2.),"3a1c2c")
			g.box(Vector3(0,.38,0),Vector3(1.4,.7,.8),"3c3138")
			g.rod(Vector3(-.7,.72,0),Vector3(.7,.72,0),.4,"4a3a43",1.,10)
			for s in [-1,1]:
				g.box(Vector3(s*.46,.5,0),Vector3(.12,1.02,.86),"7d4a63")
				for i in 3:g.rod(Vector3(s*(.7+.1*i),.02,.4-.3*i),Vector3(s*(1.05+.2*i),.3+.2*i,.55-.4*i),.07,"6a2f4b",.2,5)
			g.solid(Vector3(0,.64,.44),Vector3(.32,.36,.1),"d35fa0",.6)
			for i in 5:g.solid(Vector3(-.55+i*.27,1.12+.05*sin(i*2.),.1*cos(i*3.)),Vector3(.2,.24,.2),"b0447c",.3,Vector3(.2*sin(i),i,0),5)
		"case":
			g.solid(Vector3(0,.24,0),Vector3(1.9,.48,1.),"33383b")
			g.box(Vector3(0,.72,0),Vector3(1.7,.46,.8),"567a84")
			g.rod(Vector3(-.6,.74,.1),Vector3(.64,.74,.1),.1,CYAN)
			g.box(Vector3(-.3,.72,.1),Vector3(.34,.3,.2),WHITE)
			for s in [-1,1]:g.box(Vector3(s*.88,.7,0),Vector3(.1,.6,.9),P.CHROME)
			P.hazard(g,Vector3(0,.26,.51),1.6,.18,7)
		"fusebox":
			g.box(Vector3(0,.95,0),Vector3(1.1,1.5,.42),"68715f")
			g.box(Vector3(0,.98,.22),Vector3(.9,1.24,.03),"252725")
			for i in 6:g.rod(Vector3(-.24+.24*(i%3),1.2-.42*(i/3),.26),Vector3(-.24+.24*(i%3),1.46-.42*(i/3),.26),.05,AMBER if i in [0,4] else "5a3d30")
			g.box(Vector3(-.78,.96,.42),Vector3(.06,1.3,.74),"7b846f",Vector3(0,.5,0))
			P.hazard(g,Vector3(0,1.78,.05),1.1,.16,5)
			P.tube(g,[Vector3(.4,.2,.1),Vector3(.9,.06,.3),Vector3(1.7,.06,.1)],.06,P.RUBBER)
		"breaker":
			g.rod(Vector3(0,0,0),Vector3(0,1.9,0),.09,P.WOOD)
			g.box(Vector3(0,1.15,.13),Vector3(.62,.84,.26),"7c6a4c")
			g.box(Vector3(0,1.15,.28),Vector3(.42,.6,.04),"2b2b29")
			g.rod(Vector3(0,1.02,.3),Vector3(0,1.3,.56),.05,RED)
			g.solid(Vector3(0,1.74,.12),Vector3(.18,.18,.16),AMBER,.7)
			P.tube(g,[Vector3(0,1.86,0),Vector3(.5,1.2,-.3),Vector3(.9,.05,-.4)],.03,P.RUBBER,4)
		"fuel":
			g.rod(Vector3(-1.7,.86,-.7),Vector3(1.,.86,-.7),.72,"a05032",1.,14)
			for i in 3:g.rod(Vector3(-1.5+i*1.1,.86,-.7),Vector3(-1.36+i*1.1,.86,-.7),.76,P.IRON,1.,14)
			P.hazard(g,Vector3(-.4,.9,.04),1.,.3,5)
			pipe_valve(g,Vector3(1.4,0,.1),RED)
			P.tube(g,[Vector3(.9,.7,-.4),Vector3(1.4,.6,-.3),Vector3(1.4,.55,.1),Vector3(1.4,.1,1.)],.12,P.CAST)
			g.solid(Vector3(1.4,.03,1.5),Vector3(1.5,.04,1.1),"2a2326",.9,Vector3.ZERO,9)
		"chem":
			for i in 4:
				var lay=i==3
				var c=Vector3(-1.1+i*.62,.55,-.7)
				if lay:g.rod(Vector3(.6,.32,-.2),Vector3(1.3,.32,.5),.32,"c5b43a",1.,10)
				else:
					g.rod(c-Vector3.UP*.5,c+Vector3.UP*.45,.31,["8aa33a","c5b43a","6d7f3a"][i],1.,10)
					g.rod(c+Vector3.UP*.1,c+Vector3.UP*.2,.33,P.IRON,1.,10)
			pipe_valve(g,Vector3(0,0,.35),"6bb7a0")
			g.rod(Vector3(-.9,0,.4),Vector3(-.9,1.3,.4),.03,P.CAST)
			g.box(Vector3(-.9,1.36,.42),Vector3(.5,.44,.04),AMBER)
			P.trefoil(g,Vector3(-.9,1.36,.45),.17)
		"cells","cell":
			for i in (3 if key=="cells" else 1):
				var x=(i-1)*1.35 if key=="cells" else 0.
				g.solid(Vector3(x,.16,0),Vector3(1.05,.32,1.),"43494b")
				g.solid(Vector3(x,2.05,0),Vector3(1.,.26,.96),"43494b",.8)
				for j in 5:
					var a=j*TAU/5.+.4
					var broken=j in [1,2]
					g.rod(Vector3(x+cos(a)*.42,.3,sin(a)*.42),Vector3(x+cos(a)*(.42 if not broken else .7),1.95 if not broken else .9,sin(a)*(.42 if not broken else .7)),.05,P.CHROME)
				g.solid(Vector3(x,.6,-.06),Vector3(.62,.6,.6),"8fbf5a",.5)
				for j in 4:g.solid(Vector3(x+sin(j*2.4)*.6,.05,.5+.2*cos(j*3.)),Vector3(.24,.05,.16),"9fd6d8",.4,Vector3(0,j,0),4)
			P.stain(g,Vector3(0,0,.5),Vector2(3.6 if key=="cells" else 1.8,1.8),"5d7a34")
		"pylon":
			P.truss(g,Vector3.ZERO,Vector3(0,2.5,0),.7,4,P.CAST,.05,.4)
			g.rod(Vector3(-.7,2.2,0),Vector3(.7,2.2,0),.05,P.IRON)
			for s in [-1,1]:
				for j in 3:g.solid(Vector3(s*.62,2.05-j*.12,0),Vector3(.24,.07,.24),"7a4a34",.8)
			g.solid(Vector3(0,2.62,0),Vector3(.32,.3,.32),"9be8ff",.6)
		"junction":
			g.box(Vector3(0,.7,0),Vector3(1.2,1.4,.7),"5a6a70")
			g.box(Vector3(0,.76,.37),Vector3(.9,.9,.04),"272b2d")
			g.rod(Vector3(-.2,.6,.4),Vector3(-.2,1.,.62),.06,RED)
			g.solid(Vector3(.24,1.02,.4),Vector3(.16,.16,.1),AMBER)
			P.hazard(g,Vector3(0,1.32,.38),1.1,.16,6)
			P.tube(g,[Vector3(.5,.2,.1),Vector3(1.,.06,.5),Vector3(1.9,.06,.6)],.07,P.RUBBER)
		"press":
			g.solid(Vector3(0,.35,-.3),Vector3(2.4,.7,1.7),"6b5a3c")
			for s in [-1,1]:g.box(Vector3(s*.95,1.5,-.3),Vector3(.34,1.8,.8),"8a6a35")
			g.box(Vector3(0,2.45,-.3),Vector3(2.4,.5,1.),"8a6a35")
			g.rod(Vector3(0,2.3,-.3),Vector3(0,1.4,-.3),.2,P.CHROME)
			g.box(Vector3(0,1.3,-.3),Vector3(1.3,.26,.9),P.IRON)
			P.wheel(g,Vector3(-1.4,1.7,-.3),.66,.16)
			P.hazard(g,Vector3(0,.4,.57),2.2,.26,8)
			for i in 3:g.rod(Vector3(-.9+i*.9,.35,.5),Vector3(-.9+i*.9,.35,.85),.1,P.CAST)
			pipe_valve(g,Vector3(1.6,0,.6),RED)
		"gate":
			for s in [-1,1]:g.box(Vector3(s*1.5,1.,-.8),Vector3(.5,2.,.7),P.STONE)
			g.box(Vector3(0,1.95,-.8),Vector3(3.5,.34,.8),P.STONE)
			g.box(Vector3(0,1.42,-.8),Vector3(2.5,.7,.16),"516a62")
			for i in 5:g.box(Vector3(-1.+i*.5,1.42,-.7),Vector3(.07,.7,.06),P.RUST)
			for i in 9:g.box(Vector3(-1.1+i*.27,.5,-.74+.05*sin(i)),Vector3(.2,1.05,.08),"8fc9d6" if i%2 else "5f9fb4",Vector3(.2,0,.04*sin(i*2.)))
			pipe_valve(g,Vector3(0,0,.35),"4f9ab0")
		"hydrant":
			g.solid(Vector3(0,.08,0),Vector3(.7,.16,.7),P.STONE)
			g.rod(Vector3(0,.1,0),Vector3(0,.95,0),.24,RED,.94,10)
			g.solid(Vector3(0,1.04,0),Vector3(.44,.26,.44),"d64a2c",.4,Vector3.ZERO,10)
			for s in [-1,1]:g.rod(Vector3(s*.18,.66,0),Vector3(s*.42,.66,0),.11,P.CHROME)
			g.rod(Vector3(0,.6,.18),Vector3(0,.6,.44),.14,P.CHROME)
			P.tube(g,[Vector3(0,.6,.44),Vector3(.2,.08,.8),Vector3(.7,.06,.7),Vector3(.9,.06,1.2)],.08,"c9b27a")
		"console":
			g.box(Vector3(0,.5,0),Vector3(1.2,1.,.6),"4d5a5c")
			g.box(Vector3(0,1.03,.14),Vector3(1.2,.08,.72),"3a4446",Vector3(.36,0,0))
			for i in 5:g.solid(Vector3(-.42+.21*i,1.09,.2),Vector3(.1,.08,.1),[RED,AMBER,RED,LIME,RED][i])
			screen(g,Vector3(0,1.42,-.16),"f08a5a",.8)
			g.rod(Vector3(.5,1.2,-.2),Vector3(.5,1.86,-.2),.04,P.IRON)
			g.solid(Vector3(.5,1.95,-.2),Vector3(.24,.24,.24),RED,.7)
			P.hazard(g,Vector3(0,.2,.32),1.1,.2,6)
		"reactor":
			g.solid(Vector3(0,.25,0),Vector3(2.,.5,2.),"4a5258",.9,Vector3.ZERO,10)
			g.rod(Vector3(0,.5,0),Vector3(0,2.,0),.5,"6fe3d0",1.,12)
			for i in 6:
				var d=Vector3(cos(i*TAU/6.),0,sin(i*TAU/6.))
				g.rod(d*.74+Vector3.UP*.4,d*.6+Vector3.UP*2.2,.08,P.CAST)
				g.rod(d*.26+Vector3.UP*2.2,d*.26+Vector3.UP*(2.6+.16*(i%3)),.06,AMBER)
			g.rod(Vector3(0,2.05,0),Vector3(0,2.3,0),.66,"4a5258",.8,12)
			P.trefoil(g,Vector3(0,.26,1.),.22)
		"boards":
			for i in 4:g.box(Vector3(.04*sin(i*3.),.3+i*.36,0),Vector3(1.9,.24,.08),P.PLANK if i%2 else "8a6a44",Vector3(0,0,.12*sin(i*2.6)))
			for s in [-1,1]:g.box(Vector3(s*.8,.85,-.06),Vector3(.16,1.7,.1),P.WOOD)
			g.box(Vector3(0,1.9,0),Vector3(1.3,.4,.06),WHITE,Vector3(0,0,.05))
			for i in 4:g.box(Vector3(-.42+i*.28,1.9,.04),Vector3(.07,.26,.02),RED,Vector3(0,0,.05+.2*(i%2)))
		"stretcher":
			for s in [-1,1]:g.rod(Vector3(-1.15,.28,s*.36),Vector3(1.15,.28,s*.36),.035,P.WOOD)
			g.box(Vector3(0,.28,0),Vector3(1.9,.04,.66),"8d8560")
			for s in [-1,1]:g.box(Vector3(s*.8,.13,0),Vector3(.05,.26,.66),P.CAST)
			P.crate(g,Vector3(-.4,0,1.),Vector3(.6,.36,.4),WHITE,.3)
			for v in [Vector3(.3,.02,.1),Vector3(.1,.02,.3)]:g.box(Vector3(-.4,.39,1.),v,RED,Vector3(0,.3,0))
			P.stain(g,Vector3(.3,0,-.1),Vector2(1.7,1.1),"4a2420")
		"samples":
			P.crate(g,Vector3(-.8,0,.5),Vector3(.8,.5,.5),"9aa39a",.3)
			for i in 3:g.rod(Vector3(-1.+i*.2,.5,.5),Vector3(-1.+i*.2,.84,.5),.06,[LIME,CYAN,"d98fb0"][i])
			P.trefoil(g,Vector3(-.66,.26,.77),.15)
			g.box(Vector3(.6,.03,.5),Vector3(.6,.05,.4),WHITE,Vector3(0,.5,0))
		"parts":
			P.crate(g,Vector3(-.8,0,.5),Vector3(.9,.44,.5),RED,.2)
			P.wheel(g,Vector3(.9,.36,.3),.36,.24)
			g.solid(Vector3(.1,.18,.9),Vector3(.5,.34,.4),P.CAST,.7)
			g.rod(Vector3(-.6,.48,.5),Vector3(-.2,.5,.6),.03,P.CHROME)
		"mast":
			P.truss(g,Vector3(-.9,0,-.6),Vector3(-.9,3.4,-.6),.6,5,RED,.04,.35)
			g.solid(Vector3(-.9,3.5,-.6),Vector3(.2,.24,.2),"ff6a4a")
			P.ring(g,Vector3(-.6,2.6,-.4),.4,.04,WHITE,9,Vector3(.6,.3,.7).normalized())
			radio(g,Vector3(.3,0,.1))
		"vault":
			g.solid(Vector3(0,.95,-.2),Vector3(2.3,1.9,1.5),"4a4f54")
			g.rod(Vector3(0,1.,.52),Vector3(0,1.,.72),.74,P.CAST,1.,14)
			P.bolts(g,Vector3(0,1.,.72),.6,8,P.CHROME,.07,Vector3.BACK)
			for i in 3:g.rod(Vector3(0,1.,.8)-Vector3(cos(i*1.05),sin(i*1.05),0)*.4,Vector3(0,1.,.8)+Vector3(cos(i*1.05),sin(i*1.05),0)*.4,.04,P.WARN)
			P.hazard(g,Vector3(0,.12,.57),2.2,.2,8)
			g.box(Vector3(.9,1.6,.57),Vector3(.26,.2,.04),LIME)
		"lock":
			g.box(Vector3(0,.6,0),Vector3(.5,1.2,.4),"4a4f54")
			g.box(Vector3(0,1.2,.1),Vector3(.5,.06,.5),"33383b",Vector3(.4,0,0))
			g.solid(Vector3(0,1.27,.1),Vector3(.22,.12,.22),RED)
			g.rod(Vector3(0,1.2,-.14),Vector3(0,1.9,-.14),.03,P.IRON)
			g.solid(Vector3(0,1.96,-.14),Vector3(.18,.18,.18),AMBER,.6)
		"sacs":organ(g,Vector3.ZERO,1.15)
		"sac":organ(g,Vector3.ZERO,1.5,"d9a24a")
		"door":
			P.sandbags(g,Vector3(-2.4,0,1.2),Vector3(-1.1,0,1.2),2)
			P.sandbags(g,Vector3(1.1,0,1.2),Vector3(2.4,0,1.2),2)
			beacon(g,Vector3(-1.3,0,.7),"ff5a35")
			P.crate(g,Vector3(1.7,0,.4),Vector3(.8,.5,.5),"6b6f42",.3)
		"cryo":
			# A block that froze from the floor up. What stands in it is only a shape.
			g.solid(Vector3(0,.14,0),Vector3(2.1,.28,1.8),"43494b")
			P.hazard(g,Vector3(0,.16,.91),1.8,.18,7)
			g.solid(Vector3(0,1.32,-.12),Vector3(1.72,2.3,1.36),"a9cfd6",.8,Vector3(0,.1,.02),7)
			g.solid(Vector3(.12,2.5,-.2),Vector3(1.1,.5,.9),"cfe4e6",.45,Vector3(.1,.5,-.06),6)
			for i in 5:g.solid(Vector3(sin(i*2.4)*.95,.52+.1*(i%3),.24+cos(i*2.4)*.62),Vector3(.46,.86+.2*(i%2),.42),"bcdbe0" if i%2 else "8fb8c4",.25,Vector3(.16*cos(i),i,.2*sin(i*2.4)),5)
			# Dark through the thin front: shoulders, a head and one hand on the ice.
			g.solid(Vector3(.02,1.02,.58),Vector3(.78,1.2,.12),"2f4a55",.8,Vector3(-.03,0,0),6)
			g.solid(Vector3(.02,1.84,.52),Vector3(.4,.44,.1),"2a424d",.7,Vector3(-.03,0,.1),6)
			for i in 4:g.rod(Vector3(-.5+.07*i,1.42,.6),Vector3(-.54+.09*i,1.66+.04*sin(i*2.),.61),.026,"2a424d",.7,4)
			for s in [-1,1]:g.rod(Vector3(s*.9,.2,-.6),Vector3(s*.9,2.1,-.7),.07,P.CAST)
			P.tube(g,[Vector3(-.9,1.9,-.7),Vector3(-1.4,1.,-.3),Vector3(-1.7,.07,.5)],.08,P.RUBBER)
			for i in 5:g.solid(Vector3(-1.1+.55*i,.05,1.2+.2*sin(i*3.)),Vector3(.32,.1,.24),"cfe4e6",.5,Vector3(0,i,0),5)
		"dray":
			# A handcart that lost a wheel, and what is left of its load.
			g.box(Vector3(0,.5,0),Vector3(1.9,.09,1.1),P.PLANK,Vector3(0,0,-.3))
			for s in [-1,1]:
				g.box(Vector3(.02,.68,s*.52),Vector3(1.9,.3,.06),"7f5b34",Vector3(0,0,-.3))
				g.rod(Vector3(-.9,.74,s*.4),Vector3(-1.95,1.02,s*.34),.04,P.WOOD)
			P.ring(g,Vector3(-.3,.42,.64),.42,.05,P.WOOD,12,Vector3.BACK)
			P.ring(g,Vector3(-.3,.42,-.64),.42,.05,P.WOOD,12,Vector3.BACK)
			P.ring(g,Vector3(1.35,.06,.75),.42,.05,P.WOOD,12,Vector3(.1,1.,.1).normalized())
			P.bag(g,Vector3(1.1,0,-.3),"b39a63",.7)
			P.bag(g,Vector3(1.5,0,.1),"a68b56",-.4)
			g.solid(Vector3(1.6,.05,.5),Vector3(1.2,.1,.8),"c9b27a",.4,Vector3.ZERO,8)
			P.crate(g,Vector3(-.3,.62,0),Vector3(.62,.4,.5),"6b6f42",.3)
		"colours":
			g.box(Vector3(.42,2.42,0),Vector3(.8,.46,.03),"4f7a58",Vector3(0,.12,.04))
			g.box(Vector3(.42,2.42,.02),Vector3(.24,.24,.02),WHITE,Vector3(0,.12,.79))
		"flyer":
			# The drone that was mended, with its red tail and one new grey arm.
			g.solid(Vector3.ZERO,Vector3(.8,.27,.58),"5f8986",.7)
			g.box(Vector3(0,.05,-.3),Vector3(.24,.2,.16),RED)
			g.box(Vector3(0,-.06,.3),Vector3(.2,.14,.12),"22282a")
			for i in 4:
				var d=Vector3(cos(i*PI*.5+.8),.08,sin(i*PI*.5+.8))
				g.rod(Vector3.ZERO,d*.72,.04,"b9b5a6" if i==1 else "535348")
				g.solid(d*.74+Vector3.UP*.05,Vector3(.62,.02,.62),"34343c",1.,Vector3.ZERO,10)
		"barricade":
			for i in 3:g.box(Vector3(0,.3+i*.36,0),Vector3(2.4,.27,.12),P.PLANK if i%2 else "8a6a44",Vector3(0,0,.07*sin(i*2.6)))
			for s in [-1,1]:
				g.rod(Vector3(s*.9,0,-.5),Vector3(s*.9,1.3,.05),.07,P.WOOD)
				g.rod(Vector3(s*.9,.05,.1),Vector3(s*1.25,1.1,.7),.05,P.WOOD,.3)
