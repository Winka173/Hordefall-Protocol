extends RefCounted

# Batched flat-shaded geometry. Cross sections run from the feet to the crown.
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var frame := Transform3D.IDENTITY
const BEVEL = [Vector2(-.72,-1), Vector2(.72,-1), Vector2(1,-.72), Vector2(1,.72), Vector2(.72,1), Vector2(-.72,1), Vector2(-1,.72), Vector2(-1,-.72)]
const BOX = [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]

func at(p=Vector3.ZERO, yaw=0.0):
	frame = Transform3D(Basis(Vector3.UP,yaw),p)

func tri(a,b,c,tint):
	var normal = (c-a).cross(b-a).normalized()
	for point in [a,b,c]:
		vertices.push_back(point)
		normals.push_back(normal)
		var variation = sin(point.x*18.6+point.y*37.3+point.z*11.1)
		colors.push_back(tint.darkened(.08+.071*variation))

func solid(p, size, col, top=1.0, tilt=Vector3.ZERO, sides=8, offset=Vector3.ZERO):
	var t = frame * Transform3D(Basis.from_euler(tilt),p)
	var lo = t * Vector3(0,-size.y*.5,0)
	var hi = t * (offset + Vector3(0,size.y*.5,0))
	var base = []
	var rim = []
	for i in sides:
		var v = Vector2.from_angle(i*TAU/sides)
		if sides == 4: v=BOX[i]
		if sides == 8: v=BEVEL[i]
		var delta = t.basis * Vector3(v.x*size.x*.5,0,v.y*size.z*.5)
		base.append(lo+delta)
		rim.append(hi+delta*top)
	var color = Color(col)
	for i in sides:
		var j = (i+1)%sides
		tri(lo,base[j],base[i],color.darkened(.14))
		if top > 0: tri(hi,rim[i],rim[j],color)
		tri(base[i],base[j],rim[j],color)
		if top > 0: tri(base[i],rim[j],rim[i],color)

func box(p,size,col,tilt=Vector3.ZERO):
	solid(p,size,col,1.0,tilt,4)

func rod(a,b,r,col,end=1.0,sides=7):
	var old = frame
	frame = old * Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),(a+b)*.5)
	solid(Vector3.ZERO,Vector3(r*2,a.distance_to(b),r*2),col,end,Vector3.ZERO,sides)
	frame = old

func mesh():
	var data = []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=vertices
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_COLOR]=colors
	var result = ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=1
	mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
	result.surface_set_material(0,mat)
	return result

func build(parent):
	var model = MeshInstance3D.new()
	model.mesh=mesh()
	parent.add_child(model)
	return model

# Rings store height, width, depth, fore-aft displacement and optional lateral offset.
func loft(rings,tint,sides=10):
	var last=[]
	for k in rings.size():
		var ring=rings[k]
		var center=Vector3(ring[4] if ring.size()>4 else 0,ring[0],ring[3])
		var edge=[]
		for i in sides:
			var dir=Vector2.from_angle((i+.5)*TAU/sides)
			edge.append(frame*(center+Vector3(dir.x*ring[1]*.5,0,dir.y*ring[2]*.5)))
		var color=Color(tint)
		for i in sides:
			var j=(i+1)%sides
			if k==0:
				tri(frame*center,edge[j],edge[i],color.darkened(.19))
			else:
				tri(last[i],last[j],edge[j],color)
				tri(last[i],edge[j],edge[i],color)
			if k==rings.size()-1:tri(frame*center,edge[i],edge[j],color)
		last=edge

