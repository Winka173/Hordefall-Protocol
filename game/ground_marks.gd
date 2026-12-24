extends RefCounted
# Marks on the ground without circles or outlines. "crack" warns of an impact:
# glowing fissures whose tips reach the edge of the damage area. "pool" is a
# spill with a ragged edge. Anything else is only a holder for other nodes.
static var paint

static func material():
	if paint==null:
		paint=StandardMaterial3D.new()
		paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.vertex_color_use_as_albedo=true
		paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	return paint

static func shape(verts,colors):
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=verts
	data[Mesh.ARRAY_COLOR]=colors
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	mesh.surface_set_material(0,material())
	return mesh

# A blot whose rim wanders. `solid` is the share of the radius at full strength.
static func blot(radius,tint,alpha,solid,rng,rough):
	var verts=PackedVector3Array()
	var colors=PackedColorArray()
	var n=22
	var rim=[]
	var phase=rng.randf()*TAU
	for i in n:
		var a=TAU*i/n
		var reach=1.-rough*(.5+.27*sin(a*3.+phase)+.23*sin(a*5.-phase*2.))-rng.randf()*rough*.35
		rim.append(Vector3(cos(a),0,sin(a))*radius*reach)
	var core=Color(tint,alpha)
	var edge=Color(tint,0.)
	for i in n:
		var p=rim[i]
		var q=rim[(i+1)%n]
		for v in [Vector3.ZERO,p*solid,q*solid]:
			verts.append(v)
			colors.append(core)
		for v in [[p*solid,core],[p,edge],[q,edge],[p*solid,core],[q,edge],[q*solid,core]]:
			verts.append(v[0])
			colors.append(v[1])
	return shape(verts,colors)

static func strip(verts,colors,a,b,wa,wb,ca,cb):
	var side=(b-a).normalized().cross(Vector3.UP)
	for v in [[a-side*wa,ca],[a+side*wa,ca],[b+side*wb,cb],[a-side*wa,ca],[b+side*wb,cb],[b-side*wb,cb]]:
		verts.append(v[0])
		colors.append(v[1])

static func fissures(radius,tint,rng):
	var verts=PackedVector3Array()
	var colors=PackedColorArray()
	var arms=clampi(roundi(4.+radius*1.7),6,12)
	var hot=Color(tint).lerp(Color("fff0c2"),.55)
	for i in arms:
		var angle=TAU*(i+rng.randf_range(-.28,.28))/arms
		var end=radius*(1. if i%2==0 else rng.randf_range(.68,.93))
		var steps=4
		var last=Vector3.ZERO
		for j in range(1,steps+1):
			var t=float(j)/steps
			var bend=angle+rng.randf_range(-.2,.2)*(0. if j==steps else 1.)
			var next=Vector3(cos(bend),0,sin(bend))*end*t
			var w0=lerpf(.12,.035,(j-1.)/steps)*minf(1.3,radius*.45)
			var w1=lerpf(.12,.035,t)*minf(1.3,radius*.45)
			strip(verts,colors,last,next,w0*2.3,w1*2.3,Color(tint,.5),Color(tint,.34))
			strip(verts,colors,last+Vector3.UP*.008,next+Vector3.UP*.008,w0,w1,Color(hot,.96),Color(hot.lerp(Color(tint),t),.92))
			if j in [2,3]:
				var fork=bend+(.62 if (i+j)%2 else -.62)
				var tip=next+Vector3(cos(fork),0,sin(fork))*end*.2
				if tip.length()<radius:strip(verts,colors,next,tip,w1*.8,.012,Color(hot,.85),Color(tint,.5))
			last=next
	return shape(verts,colors)

static func make(radius,tint,alpha,look):
	var node=MeshInstance3D.new()
	var child=MeshInstance3D.new()
	node.add_child(child)
	if look!="":
		var rng=RandomNumberGenerator.new()
		rng.randomize()
		if look=="crack":
			node.mesh=blot(radius,tint,minf(.42,alpha+.12),.3,rng,.22)
			child.mesh=fissures(radius,tint,rng)
			child.position.y=.012
		else:
			node.mesh=blot(radius,tint,minf(.7,alpha*1.5),.74,rng,.34)
			child.mesh=blot(radius*.52,Color(tint).lightened(.24),alpha*.8,.4,rng,.5)
			child.position=Vector3(radius*.12,.01,-radius*.1)
	for item in [node,child]:item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

# Fissures open from the centre and reach full length as the hit lands.
static func open(node,progress):
	if is_instance_valid(node) and node.get_child_count():node.get_child(0).scale=Vector3.ONE*lerpf(.34,1.,clampf(progress,0.,1.))
