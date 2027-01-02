extends RefCounted
# The house that keeps a gun part shows it from the road: the things it was made
# from stand at the door, its light falls out over the steps and its breath
# rises over the roof. Always in the colour of the element. A part without an
# element gets the plain amber of a work lamp.
const Geo=preload("res://old/geometry.gd")
const Props=preload("res://old/encounter_props.gd")
const TINT=["ff7a1e","5a8cff","9fe8ff","b8f000"]
const PLAIN="ffc46b"
const SEEN=46.
var home=-1
var tint=PLAIN
var el=-1
var nodes=[]
var lamp=null
var lot=null
var beat=0.
var wait=0.

func setup(_g):
	home=-1
	el=-1
	nodes=[]
	lamp=null
	lot=null
	beat=0.
	wait=0.

func part(g):
	for r in g.bag.s.house:if r[0]=="item":return r[1]
	return -1

# One dark house, neither at the start nor at the end of the world.
func choose(g,start):
	var best=null
	var near=INF
	for l in g.op.front.lots.list:
		if l.state!=g.op.front.lots.INFESTED or l.s.done or l.s.get("gift",false):continue
		var d=absf(l.p.distance_to(start)-28.)
		if d<near:
			near=d
			best=l
	return best

# Called a few times a second by haunt.gd.
func look(g,start,n):
	var id=part(g)
	if id<0:
		# Taken, or lying inside. The sign stays until somebody picks it up.
		if home>=0 and not g.bag.s.ground.any(func(r):return r.kind=="item" and r.pos.distance_to(lot.p)<6.):put_out()
		return
	if home<0:
		var l=null
		for row in g.op.front.lots.list:if row.address==n.get("part",-9):l=row
		if l==null or l.s.done:l=choose(g,start)
		if l==null:return
		n["part"]=l.address
		lot=l
		home=l.address
		var row=g.bag.ITEMS[id]
		el=row[1][0] if row[0]=="core" else -1
		tint=TINT[el] if el>=0 else PLAIN
	if nodes.is_empty() and g.flat(g.player).distance_to(lot.p)<SEEN:light(g)

func put_out():
	for n in nodes:if is_instance_valid(n):n.queue_free()
	nodes=[]
	lamp=null
	home=-1

func at(local):return lot.p+(local*lot.size).rotated(-lot.yaw)

func light(g):
	var wide=1.28*lot.size.x
	var out=lot.p.direction_to(lot.porch)
	# Light from the doorway on the steps and the yard.
	var fan=Props.fan(g.level,5.4,.5,tint,.42)
	fan.position=g.surface(lot.door-out*.2,.1)
	fan.rotation.y=atan2(out.x,out.y)
	nodes.append(fan)
	lamp=g.fx_field.marker(g,lot.door+out*.7,tint,1.7)
	lamp.omni_range=6.5
	lamp.light_energy=2.4
	nodes.append(lamp)
	for s in [-1,1]:
		var m=Geo.new()
		stock(m,el,s)
		var n=m.build(g.level)
		n.position=g.surface(lot.door+Vector2(s*(wide+.75),.75).rotated(-lot.yaw))
		n.rotation.y=lot.yaw+.25*s
		nodes.append(n)
		# Panes beside the door, lit from inside.
		var pane=MeshInstance3D.new()
		pane.mesh=QuadMesh.new()
		pane.mesh.size=Vector2(.8,.72)
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color(tint).lightened(.18)
		pane.material_override=mat
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.level.add_child(pane)
		pane.position=g.surface(lot.door+Vector2(s*(wide+.95),.09).rotated(-lot.yaw),1.45)
		pane.rotation.y=lot.yaw
		nodes.append(pane)

# What the part was made of, stacked at the door.
static func stock(m,e,s):
	match e:
		0:
			for i in 3:
				var p=Vector3(.42*(i-1),0,.18*(i%2))
				m.box(p+Vector3(0,.26,0),Vector3(.34,.5,.2),"9c3a20",Vector3(0,.3*(i-1),.12 if i==2 else 0.))
				m.box(p+Vector3(0,.27,.11),Vector3(.23,.09,.02),"f0a040",Vector3(0,.3*(i-1),.6))
				m.rod(p+Vector3(-.1,.55,0),p+Vector3(.1,.55,0),.025,"33302d")
			m.solid(Vector3(0,.03,.35),Vector3(1.5,.03,.9),"241d19",.8,Vector3.ZERO,9)
		1:
			m.solid(Vector3(0,.42,0),Vector3(.3,.84,.3),"8a4b2a",1.,Vector3.ZERO,10)
			for y in [.04,.82]:m.solid(Vector3(0,y,0),Vector3(.86,.08,.86),"5d4a35",1.,Vector3.ZERO,12)
			for i in 5:m.solid(Vector3(0,.18+i*.13,0),Vector3(.62,.09,.62),"c4713a" if i%2 else "a65c30",1.,Vector3.ZERO,12)
			for i in 3:m.solid(Vector3(.62*s,.2+.22*i,.05),Vector3(.24-.03*i,.13,.24-.03*i),"b9d2ea",.9,Vector3.ZERO,9)
			m.rod(Vector3(.62*s,.1,.05),Vector3(.62*s,.98,.05),.05,"4a4f52")
		2:
			for i in 2:
				var p=Vector3(.46*i-.2,0,.12*i)
				m.solid(p+Vector3(0,.55,0),Vector3(.34,1.1,.34),"b9c9cc",.96,Vector3.ZERO,10)
				m.solid(p+Vector3(0,1.16,0),Vector3(.2,.14,.2),"6f7f84",.7,Vector3.ZERO,8)
				m.box(p+Vector3(0,.7,.17),Vector3(.22,.12,.02),"7fd8f2")
			for i in 9:
				var a=i*2.4
				var r=.35+.09*i
				m.solid(Vector3(cos(a)*r,.12,sin(a)*r+.25),Vector3(.17,.3+.2*(i%3),.17),"dff6fb" if i%2 else "a9dcea",.08,Vector3(sin(a)*.4,i,-cos(a)*.4),5)
		3:
			for i in 2:
				var p=Vector3(.62*i-.3,0,.2*i)
				m.solid(p+Vector3(0,.45,0),Vector3(.52,.9,.52),"7f8c2c",1.,Vector3.ZERO,12)
				for y in [.1,.45,.8]:m.solid(p+Vector3(0,y,0),Vector3(.56,.05,.56),"4c5420",1.,Vector3.ZERO,12)
				m.box(p+Vector3(0,.55,.27),Vector3(.26,.26,.02),"e6e04a",Vector3(0,0,.78))
			for i in 5:m.solid(Vector3(.3*cos(i*2.4),.04,.55+.22*sin(i*2.4)),Vector3(.5-.05*i,.04,.42-.04*i),"b8e020",.8,Vector3.ZERO,9)
		_:
			m.box(Vector3(0,.3,0),Vector3(.95,.52,.5),"6d5136")
			for y in [.14,.44]:m.box(Vector3(0,y,.26),Vector3(1.,.07,.03),"8d6b47")
			m.box(Vector3(0,.62,0),Vector3(.62,.14,.3),"9d3f2a")
			m.rod(Vector3(-.18,.74,0),Vector3(.18,.74,0),.025,"c9c2ae")
			m.rod(Vector3(-.36,.6,.05),Vector3(.3,.72,.12),.04,"9aa0a4")

func tick(g,dt):
	if nodes.is_empty() or home<0:return
	var was=beat
	beat+=dt
	var gap=g.flat(g.player).distance_to(lot.p)
	if gap>30.:return
	var due=func(t):return floori(beat/t)>floori(was/t)
	var away=lot.p.direction_to(lot.porch)
	var roof=g.surface(lot.p+away*.4,4.1)
	var door=g.surface(lot.door+away*.6,.4)
	if lamp:
		match el:
			0:lamp.light_energy=2.2+.8*sin(beat*13.)*sin(beat*7.3)
			1:lamp.light_energy=3.6 if fmod(beat,1.7)<.3 and fmod(beat,.09)<.05 else 1.3
			_:lamp.light_energy=2.1+.3*sin(beat*1.7)
	var slow=2. if g.reduced else 1.
	match el:
		0:
			if due.call(.3*slow):g.air.puff(roof,Vector3(-.5,1.5,.15),g.air.SMOKE,.5,1.5,3.6,Color("e0702a"),.5)
			if due.call(.14*slow):g.particle(roof+Vector3(sin(beat*9.)*.8,-.3,cos(beat*7.)*.5),Vector3(sin(beat*5.)*.6,2.4,.2),.075,"ff9b36",1.2,false)
			if due.call(3.4):hear(g,"sizzle",gap)
		1:
			if due.call(1.7):
				var a=roof+Vector3(-.9,-.2,0)
				var b=roof+Vector3(.9,.1,.2)
				for k in 2:
					var mid=(a+b)*.5+Vector3(0,.5+.4*k,.3*k)
					g.beam(a,mid,.035,"8fb4ff",.2)
					g.beam(mid,b,.035,"dcebff",.2)
				for i in 5:g.particle(roof,Vector3(sin(i*2.4)*2.4,2.6,cos(i*2.4)*2.4),.06,"8fb4ff",.8,true)
				hear(g,"el_hit_shock",gap)
			if due.call(.5*slow):g.air.puff(roof,Vector3(-.3,1.2,.1),g.air.STEAM,.4,1.3,2.4,Color("6f95ff"),.42)
		2:
			if due.call(.3*slow):g.air.puff(roof,Vector3(-.35,.8,.1),g.air.STEAM,.6,1.7,3.8,Color("c4f0ff"),.55)
			if due.call(.4*slow):g.air.puff(door,g.world(away*1.1,.05),g.air.STEAM,.5,1.6,2.6,Color("c4f0ff"),.5)
			if due.call(5.):hear(g,"crack_ice",gap)
		3:
			if due.call(.3*slow):g.air.puff(roof,Vector3(-.4,1.1,.1),g.air.SMOKE,.55,1.6,3.8,Color("a9d020"),.55)
			if due.call(.35*slow):g.particle(door+Vector3(sin(beat*7.)*.8,-.3,cos(beat*5.)*.4),Vector3(0,1.2,0),.07,"d4f05a",.6,false)
			if due.call(4.):hear(g,"gurgle",gap)
		_:
			if due.call(.4*slow):g.particle(door+Vector3(sin(beat*9.)*.7,.7,0),Vector3(0,.6,0),.04,"ffd98a",1.1,false)

func hear(g,key,gap):g.sound.warning(key,lot.p-g.flat(g.player),-15.-.5*gap)
