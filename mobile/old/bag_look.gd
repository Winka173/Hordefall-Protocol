extends RefCounted
# How things from the bag look on the ground and on the one who carries them.
# Each kind has its own shape. Rank shows twice: colour and number of bars.
const Geo=preload("res://old/geometry.gd")
const Dress=preload("res://old/gun_dress.gd")
const Arsenal=preload("res://old/arsenal.gd")
const Smith=preload("res://old/smith.gd")
const Fit=preload("res://old/combo_look.gd")
const PACK=["9a8a63","5f6b45","b9b7a2","4e5a4a","6f7d86","3c3a44"]
const TRIM=["6e5f41","3f4a30","c0392b","b98a45","c0392b","f5b81f"]
static var made={}
static var shaft
var clock=0.

static func tint(id,items):
	var row=items[id]
	if row[0]=="core":return Fit.TINT[row[1][0]]
	return {"form":"ffd27a","grip":"c98079" if row[3] else "9fb2bd","under":"d8902a"}[row[0]]

# The very piece that will sit on the gun, freed from it.
static func piece(id,items):
	var key="item%d"%id
	if made.has(key):return made[key]
	var hard=Geo.new()
	var lit=Geo.new()
	var row=items[id]
	var end=Arsenal.muzzle(1)
	if row[3] and row[0]!="under":Dress.graft(hard,lit,1,[row[4]],1)
	else:
		match row[0]:
			"core":
				hard.rod(Vector3(0,.03,end-.5),Vector3(0,.03,end),.03,"4a5055",1.,8)
				Fit.barrel(hard,lit,row[1][0],false,end,Vector3(.04,.07,-.01))
			"form":Fit.form(hard,lit,row[1][0],.4,Vector3(.04,.02,-.05),"ffb347")
			"grip":Fit.stock(hard,lit,row[1],1)
			"under":Fit.underside(hard,lit,row[1],.4,Vector3(.04,.04,-.05))
	made[key]=pair(hard,lit,1.)
	return made[key]

static func pair(hard,lit,size):
	var a=hard.mesh(Geo.Paint.RIFLE) if not hard.vertices.is_empty() else null
	var b=lit.mesh(Geo.Paint.RIFLE) if not lit.vertices.is_empty() else null
	if b:b.surface_set_material(0,Smith.lamp())
	var box=a.get_aabb() if a else b.get_aabb()
	if a and b:box=box.merge(b.get_aabb())
	return [a,b,box.get_center(),size/maxf(.05,box.get_longest_axis_size())]

static func stand(parent,set,scale=1.):
	var root=Node3D.new()
	parent.add_child(root)
	for i in 2:
		if not set[i]:continue
		var n=MeshInstance3D.new()
		n.mesh=set[i]
		n.position=-set[2]*set[3]*scale
		n.scale=Vector3.ONE*set[3]*scale
		if i:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(n)
	return root

static func plain(kind,id,rank):
	var key=[kind,id,rank]
	if made.has(key):return made[key]
	var g=Geo.new()
	var lit=Geo.new()
	var size=.78
	match kind:
		"med":
			g.box(Vector3.ZERO,Vector3(.5,.4,.26),"f1ece0")
			g.box(Vector3(0,.22,0),Vector3(.2,.05,.08),"8d3a32")
			for z in [-.135,.135]:
				g.box(Vector3(0,0,z),Vector3(.28,.09,.012),"d9342b")
				g.box(Vector3(0,0,z),Vector3(.09,.28,.012),"d9342b")
		"plate":
			g.solid(Vector3.ZERO,Vector3(.46,.56,.1),"7f93a3",.8)
			g.solid(Vector3(0,.02,.05),Vector3(.3,.38,.06),"a9bac6",.8)
			for x in [-.17,.17]:g.rod(Vector3(x,.2,.04),Vector3(x,.2,.08),.025,"e3e7ea")
		"scrap":
			size=.55
			for i in 8:
				var a=TAU*i/8.
				g.box(Vector3(cos(a)*.17,.05,sin(a)*.17),Vector3(.08,.07,.08),"c98a4b",Vector3(0,-a,0))
			g.rod(Vector3(0,.02,0),Vector3(0,.08,0),.16,"a86d38",1.,10)
			g.rod(Vector3(.05,.1,-.2),Vector3(.2,.16,.16),.03,"d9b27a")
			g.box(Vector3(-.14,.12,.06),Vector3(.2,.03,.13),"8b949a",Vector3(.2,.5,.1))
		"gear":
			size=.95
			var color=["d8d4c4","8fa3b0","5f86ad","8a63b5","d9a63a"][clampi(rank,0,4)]
			match id:
				0:
					g.solid(Vector3.ZERO,Vector3(.52,.56,.26),color,.86)
					g.solid(Vector3(0,-.04,.13),Vector3(.38,.36,.07),"4b5560",.9)
					for x in [-.17,.17]:g.box(Vector3(x,.3,0),Vector3(.1,.12,.24),"3b434a")
					for i in 3:g.box(Vector3((i-1)*.13,-.2,.15),Vector3(.1,.13,.07),color)
				1:
					for x in [-.13,.13]:
						g.solid(Vector3(x,.1,-.05),Vector3(.17,.34,.19),color,1.05)
						g.solid(Vector3(x,-.07,.07),Vector3(.18,.13,.36),color,.85)
						g.box(Vector3(x,-.15,.06),Vector3(.2,.05,.4),"2c2a28")
						for i in 3:g.box(Vector3(x,.0+.08*i,.06),Vector3(.12,.02,.02),"f0e6cf")
				2:
					g.solid(Vector3.ZERO,Vector3(.5,.6,.28),PACK[rank],.88)
					g.solid(Vector3(0,.22,.03),Vector3(.52,.22,.33),TRIM[rank] if rank in [0,1] else PACK[rank],.86)
					g.solid(Vector3(0,-.12,.17),Vector3(.34,.26,.1),PACK[rank],.9)
					g.rod(Vector3(-.24,.36,0),Vector3(.24,.36,0),.08,TRIM[rank] if rank not in [2,4] else "7a8268",1.,9)
					for x in [-.15,.15]:g.box(Vector3(x,.04,.18),Vector3(.045,.5,.03),"3d372c")
					if rank in [2,4]:
						g.box(Vector3(0,-.11,.23),Vector3(.17,.055,.02),"d9342b")
						g.box(Vector3(0,-.11,.23),Vector3(.055,.17,.02),"d9342b")
					if rank==3:g.rod(Vector3(.29,-.3,0),Vector3(.29,.42,0),.055,"3a4147",1.,8)
					if rank==5:
						for i in 4:g.rod(Vector3(-.2+.13*i,.42,-.02),Vector3(-.22+.15*i,.6,-.06),.03,"efe3c2",.05,6)
						lit.box(Vector3(0,-.11,.23),Vector3(.2,.03,.02),"ffcf4a")
	made[key]=pair(g,lit,size)
	return made[key]

func model(g,bag,row):
	var root=Node3D.new()
	g.level.add_child(root)
	root.position=g.surface(row.pos)
	var turn
	match row.kind:
		"item":turn=stand(root,piece(row.id,bag.ITEMS))
		"gun":
			turn=Node3D.new()
			root.add_child(turn)
			var n=MeshInstance3D.new()
			n.mesh=Arsenal.whole(row.id)
			var box=n.mesh.get_aabb()
			n.scale=Vector3.ONE*1.3
			n.rotation.y=PI*.5
			n.position=-(n.basis*box.get_center())
			turn.add_child(n)
		_:turn=stand(root,plain(row.kind,row.id,row.rank))
	turn.position.y=.55
	root.set_meta("turn",turn)
	if row.kind in ["item","gun","gear"]:
		var rank=bag.rare(row)
		var color=Color(bag.RARE[rank])
		var bars=Geo.new()
		for i in rank+1:bars.box(Vector3((i-rank*.5)*.17,.05,.42),Vector3(.13,.05,.07),bag.RARE[rank])
		var strip=bars.build(root,Geo.Paint.RIFLE)
		strip.mesh.surface_set_material(0,Smith.lamp())
		strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		strip.rotation.y=-PI*.0
		root.set_meta("strip",strip)
		if rank>=1:beam(root,color,rank)
	return root

# A thin shaft. Only what is worth crossing the street for has a tall one.
func beam(root,color,rank):
	if shaft==null:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://old/loot_beam.gdshader")
		shaft=QuadMesh.new()
		shaft.material=mat
	var n=MeshInstance3D.new()
	n.mesh=shaft
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.scale=Vector3(.26+.06*rank,[1.,1.3,3.4,5.][rank],1.)
	n.position.y=n.scale.y*.5+.1
	n.set_instance_shader_parameter("tint",color)
	n.set_instance_shader_parameter("rank",float(rank)+.6)
	root.add_child(n)

func tick(g,bag,dt):
	clock+=dt
	for row in bag.s.ground:
		var n=bag.nodes.get(row.n)
		if not is_instance_valid(n):continue
		n.position=g.surface(row.pos)
		var turn=n.get_meta("turn")
		turn.position.y=.55+.07*sin(clock*3.1+row.n)
		turn.rotation.y=clock*1.1+row.n if row.kind!="gun" else .4*sin(clock*.9+row.n)-.3

# The part grows out of its back and glows, readable from the far camera.
func brand(g,z,id,items):
	var body=z.torso
	if not is_instance_valid(body):return
	var root=stand(body,piece(id,items),1.05)
	root.position=Vector3(0,.42,-.26)
	root.rotation=Vector3(-.9,.0,.35)
	var lit=Geo.new()
	var color=tint(id,items)
	for i in 5:
		var a=i*2.4
		lit.solid(Vector3(cos(a)*.17,.3+.09*i,-.24+.05*sin(a)),Vector3.ONE*(.11+.03*(i%3)),color,.75,Vector3.ZERO,7)
	var lamp=lit.build(body,Geo.Paint.RIFLE)
	lamp.mesh.surface_set_material(0,Smith.lamp())
	lamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light=OmniLight3D.new()
	light.light_color=Color(color)
	light.light_energy=1.5
	light.omni_range=2.7
	light.shadow_enabled=false
	light.position=Vector3(0,.7,-.3)
	body.add_child(light)
