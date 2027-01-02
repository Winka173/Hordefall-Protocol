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
	# Pieces run a little into each other, or bends would show gaps.
	var way=(b-a).normalized()
	var side=way.cross(Vector3.UP)
	a-=way*wa*.35
	b+=way*wb*.35
	for v in [[a-side*wa,ca],[a+side*wa,ca],[b+side*wb,cb],[a-side*wa,ca],[b+side*wb,cb],[b-side*wb,cb]]:
		verts.append(v[0])
		colors.append(v[1])

static func fissures(radius,tint,rng):
	# Lips, heat and seam are drawn one after the other over the whole star.
	var lay=[[PackedVector3Array(),PackedColorArray()],[PackedVector3Array(),PackedColorArray()],[PackedVector3Array(),PackedColorArray()]]
	var arms=clampi(roundi(4.+radius*1.7),6,12)
	# Broken ground: dark torn lips and only a thin seam of light deep inside.
	var hot=Color(tint).lerp(Color("ffe2a0"),.3)
	var lip=Color(tint).darkened(.88)
	var deep=Color(tint).darkened(.5)
	for i in arms:
		var angle=TAU*(i+rng.randf_range(-.28,.28))/arms
		var end=radius*(1. if i%2==0 else rng.randf_range(.68,.93))
		var steps=7
		var last=Vector3.ZERO
		for j in range(1,steps+1):
			var t=float(j)/steps
			var bend=angle+rng.randf_range(-.24,.24)*(0. if j==steps else 1.)*minf(1.,1.9-1.4*t)
			var next=Vector3(cos(bend),0,sin(bend))*end*t
			var w0=lerpf(.12,.035,(j-1.)/steps)*minf(1.3,radius*.45)
			var w1=lerpf(.12,.035,t)*minf(1.3,radius*.45)
			var wild=rng.randf_range(.75,1.35)
			strip(lay[0][0],lay[0][1],last,next,w0*1.5,w1*1.5*wild,Color(lip,.86),Color(lip,.78))
			strip(lay[1][0],lay[1][1],last+Vector3.UP*.006,next+Vector3.UP*.006,w0*.62,w1*.62*wild,Color(deep,.9),Color(deep,.75))
			strip(lay[2][0],lay[2][1],last+Vector3.UP*.012,next+Vector3.UP*.012,w0*.4,w1*.42,Color(hot,1.),Color(hot.lerp(Color(tint),t),.8))
			if j in [2,4,5]:
				var fork=bend+(.62 if (i+j)%2 else -.62)
				var tip=next+Vector3(cos(fork),0,sin(fork))*end*rng.randf_range(.12,.22)
				if tip.length()<radius:
					strip(lay[0][0],lay[0][1],next,tip,w1*1.2,.015,Color(lip,.8),Color(lip,.4))
					strip(lay[2][0],lay[2][1],next+Vector3.UP*.008,tip+Vector3.UP*.008,w1*.32,.006,Color(tint,.9),Color(deep,.5))
			last=next
	return shape(lay[0][0]+lay[1][0]+lay[2][0],lay[0][1]+lay[1][1]+lay[2][1])

static func make(radius,tint,alpha,look):
	var node=MeshInstance3D.new()
	var child=MeshInstance3D.new()
	node.add_child(child)
	if look!="":
		var rng=RandomNumberGenerator.new()
		rng.randomize()
		if look=="crack":
			node.mesh=blot(radius,tint,minf(.34,alpha+.06),.3,rng,.22)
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
