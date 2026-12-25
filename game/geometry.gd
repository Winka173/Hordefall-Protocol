extends RefCounted
const Paint=preload("res://art/materials.gd")

# qa/perf.gd sets a dictionary here to learn where a load spends its time.
static var laps=null
static var lapped=0
static func lap(what):
	if laps==null:return
	laps[what]=laps.get(what,0)+Time.get_ticks_usec()-lapped
	lapped=Time.get_ticks_usec()

# Batched flat-shaded geometry. Cross sections run from the feet to the crown.
# A map load only notes its pieces down. Worker threads turn every finished
# list into triangles while the rest of the map is laid out, and settle() hands
# the meshes over. Reading vertices, normals or colors works the list off first.
# Off until qa/perf.gd (QA_BOTH=1) finds both ways equal: its one comparison so
# far halved the load but gave another fingerprint. The likely cause is fixed,
# the comparison has not been repeated. See docs/progress/perf.md.
static var threads=false
static var lazy=false
static var waiting=[]    # [mesh, category, job]
enum {SOLID,TRI,LOFT,COPY,BEND,LEAF}
const GREEN=.5       # alpha of a corner that moves in the wind, see breeze.gd
var ops=[]
var job                  # [geometry, task], the list this one was meshed from
var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var vertices : PackedVector3Array :
	get:
		if ops or job:work()
		return _v
	set(x):
		if ops or job:work()
		_v=x
var normals : PackedVector3Array :
	get:
		if ops or job:work()
		return _n
	set(x):
		if ops or job:work()
		_n=x
var colors : PackedColorArray :
	get:
		if ops or job:work()
		return _c
	set(x):
		if ops or job:work()
		_c=x
var frame := Transform3D.IDENTITY

# Is there anything to draw? Asking for vertices.size() would wait for them.
func filled():return not ops.is_empty() or job!=null or not _v.is_empty()

func work():
	if job:
		var old=job
		job=null
		if old[1]>=0:WorkerThreadPool.wait_for_task_completion(old[1])
		old[1]=-1
		_v=old[0]._v.duplicate()
		_n=old[0]._n.duplicate()
		_c=old[0]._c.duplicate()
	var list=ops
	ops=[]
	for o in list:
		match o[0]:
			SOLID:_solid(o[1],o[2],o[3],o[4],o[5],o[6],o[7],o[8])
			TRI:_tri(o[1],o[2],o[3],o[4])
			LOFT:_loft(o[1],o[2],o[3],o[4])
			COPY:_copy(o[1],o[2],o[3])
			BEND:_bend(o[1],o[2])
			LEAF:_leaf(o[1],o[2])

# Takes a stamp: another geometry, or the row [vertices, normals, colors].
func copy(t:Transform3D,stamp,kind=-1):
	if lazy:ops.push_back([COPY,t,stamp,kind])
	else:_copy(t,stamp,kind)

func _copy(t:Transform3D,s,kind=-1):
	var own=s is Array
	_v.append_array(t*(s[0] if own else s.vertices))
	_n.append_array(Transform3D(t.basis,Vector3.ZERO)*(s[1] if own else s.normals))
	_c.append_array(s[2] if own else (s.colors if kind<0 or kind==s.plant else s.toned(kind)))

# The colours of a tree under another number, worked out once for each.
var tones={}
func toned(kind):
	if tones.has(kind):return tones[kind]
	var out:PackedColorArray=colors.duplicate()
	var from:float=.1+.012*plant
	var to:float=.1+.012*kind
	for i in out.size():
		if absf(out[i].a-from)<.004:out[i].a=to
	if not threads:tones[kind]=out
	return out

# Everything drawn between leaf(true) and leaf(false) sways and is bent by blasts.
var _green=0
# A tree also gives its kind, 0 to 59, so that a blast can fell it alone.
var plant=-1
func leaf(on:bool,kind=-1):
	if on and kind>=0:plant=kind
	if lazy:ops.push_back([LEAF,on,kind])
	else:_leaf(on,kind)

static func tone(height,seed_):return int(absf(height*37.+seed_*101.))%60

var _shade=GREEN
func _leaf(on:bool,kind=-1):
	if on:
		_green=_c.size()
		_shade=GREEN if kind<0 else .1+.012*kind
		return
	for i in range(_green,_c.size()):
		var c:=_c[i]
		c.a=_shade
		_c[i]=c

# Stretch everything drawn so far around a point.
func bend(origin:Vector3,warp:Basis):
	if lazy:ops.push_back([BEND,origin,warp])
	else:_bend(origin,warp)

func _bend(origin:Vector3,warp:Basis):
	_v=Transform3D(Basis.IDENTITY,origin)*(Transform3D(warp,Vector3.ZERO)*(Transform3D(Basis.IDENTITY,-origin)*_v))

# Hand the list to a worker. What was drawn before stays readable.
func dispatch():
	if job:work()
	var other=get_script().new()
	other.ops=ops
	other._v=_v
	other._n=_n
	other._c=_c
	ops=[]
	job=[other,WorkerThreadPool.add_task(other.work,true)]
	return job

# Finish the meshes promised so far.
static func settle():
	for row in waiting:
		if row[2][1]>=0:WorkerThreadPool.wait_for_task_completion(row[2][1])
		row[2][1]=-1
		row[2][0]._fill(row[0],row[1])
	waiting.clear()
const BEVEL = [Vector2(-.72,-1), Vector2(.72,-1), Vector2(1,-.72), Vector2(1,.72), Vector2(.72,1), Vector2(-.72,1), Vector2(-1,.72), Vector2(-1,-.72)]
const BOX = [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]

func at(p=Vector3.ZERO, yaw=0.0):
	frame = Transform3D(Basis(Vector3.UP,yaw),p)

# Level loads spend most of their time here, hence the types and the box path.
func tri(a:Vector3,b:Vector3,c:Vector3,tint:Color):
	if lazy:ops.push_back([TRI,a,b,c,tint])
	else:_tri(a,b,c,tint)

func _tri(a:Vector3,b:Vector3,c:Vector3,tint:Color):
	var normal:Vector3=(c-a).cross(b-a).normalized()
	_v.push_back(a)
	_v.push_back(b)
	_v.push_back(c)
	_n.push_back(normal)
	_n.push_back(normal)
	_n.push_back(normal)
	_c.push_back(tint.darkened(.08+.071*sin(a.x*18.6+a.y*37.3+a.z*11.1)))
	_c.push_back(tint.darkened(.08+.071*sin(b.x*18.6+b.y*37.3+b.z*11.1)))
	_c.push_back(tint.darkened(.08+.071*sin(c.x*18.6+c.y*37.3+c.z*11.1)))

func solid(p:Vector3, size:Vector3, col, top:float=1.0, tilt:Vector3=Vector3.ZERO, sides:int=8, offset:Vector3=Vector3.ZERO):
	if lazy:ops.push_back([SOLID,frame,p,size,col,top,tilt,sides,offset])
	else:_solid(frame,p,size,col,top,tilt,sides,offset)

func _solid(frame_:Transform3D,p:Vector3, size:Vector3, col, top:float, tilt:Vector3, sides:int, offset:Vector3):
	var t:Transform3D = frame_ * Transform3D(Basis.from_euler(tilt),p)
	var lo:Vector3 = t * Vector3(0,-size.y*.5,0)
	var hi:Vector3 = t * (offset + Vector3(0,size.y*.5,0))
	var color := Color(col)
	if sides==4 and top==1. and offset==Vector3.ZERO:
		_slab(t,size,lo,hi,color)
		return
	var base:Array[Vector3]=[]
	var rim:Array[Vector3]=[]
	var warm:Array[Color]=[]
	var cold:Array[Color]=[]
	var crown:Array[Color]=[]
	var dim := color.darkened(.14)
	for i in sides:
		var v:Vector2 = BEVEL[i] if sides==8 else (BOX[i] if sides==4 else Vector2.from_angle(i*TAU/sides))
		var delta:Vector3 = t.basis * Vector3(v.x*size.x*.5,0,v.y*size.z*.5)
		var foot:=lo+delta
		var head:=hi+delta*top
		base.push_back(foot)
		rim.push_back(head)
		var k:=_vary(foot)
		warm.push_back(_mul(color,k))
		cold.push_back(_mul(dim,k))
		if top>0.:crown.push_back(_mul(color,_vary(head)))
	var under:=_mul(dim,_vary(lo))
	var peak:=_mul(color,_vary(hi))
	if top<=0.:
		for i in sides:
			var j:int = (i+1)%sides
			var n1:Vector3=(base[i]-lo).cross(base[j]-lo).normalized()
			var n2:Vector3=(rim[j]-base[i]).cross(base[j]-base[i]).normalized()
			_v.append_array(PackedVector3Array([lo,base[j],base[i],base[i],base[j],rim[j]]))
			_n.append_array(PackedVector3Array([n1,n1,n1,n2,n2,n2]))
			_c.append_array(PackedColorArray([under,cold[j],cold[i],warm[i],warm[j],peak]))
		return
	for i in sides:
		var j:int = (i+1)%sides
		var bi:=base[i]
		var bj:=base[j]
		var ri:=rim[i]
		var rj:=rim[j]
		var n1:Vector3=(bi-lo).cross(bj-lo).normalized()
		var n2:Vector3=(rj-hi).cross(ri-hi).normalized()
		var n3:Vector3=(rj-bi).cross(bj-bi).normalized()
		var n4:Vector3=(ri-bi).cross(rj-bi).normalized()
		_v.append_array(PackedVector3Array([lo,bj,bi,hi,ri,rj,bi,bj,rj,bi,rj,ri]))
		_n.append_array(PackedVector3Array([n1,n1,n1,n2,n2,n2,n3,n3,n3,n4,n4,n4]))
		_c.append_array(PackedColorArray([under,cold[j],cold[i],peak,crown[i],crown[j],warm[i],warm[j],crown[j],warm[i],crown[j],crown[i]]))

func _vary(p:Vector3)->float:return .92-.071*sin(p.x*18.6+p.y*37.3+p.z*11.1)
func _mul(c:Color,v:float)->Color:return Color(c.r*v,c.g*v,c.b*v,c.a)

# The same sixteen triangles as the loop above, written out for a plain box.
func _slab(t:Transform3D,size:Vector3,lo:Vector3,hi:Vector3,c:Color):
	var x:Vector3=t.basis.x*size.x*.5
	var z:Vector3=t.basis.z*size.z*.5
	# Rounded exactly like the loop above, so old layouts keep their fingerprints.
	var w:float=size.x*.5
	var h:float=size.z*.5
	var da:Vector3=t.basis*Vector3(-w,0,-h)
	var db:Vector3=t.basis*Vector3(w,0,-h)
	var dd:Vector3=t.basis*Vector3(w,0,h)
	var de:Vector3=t.basis*Vector3(-w,0,h)
	var a:=lo+da
	var b:=lo+db
	var d:=lo+dd
	var e:=lo+de
	var up:=hi-lo
	var k:=hi+da
	var l:=hi+db
	var m:=hi+dd
	var n:=hi+de
	_v.append_array(PackedVector3Array([lo,b,a, hi,k,l, a,b,l, a,l,k, lo,d,b, hi,l,m, b,d,m, b,m,l, lo,e,d, hi,m,n, d,e,n, d,n,m, lo,a,e, hi,n,k, e,a,k, e,k,n]))
	var ny:Vector3=z.cross(x).normalized()
	var nx:Vector3=up.cross(z).normalized()
	var nz:Vector3=x.cross(up).normalized()
	var dn:=-ny
	var wx:=-nx
	var wz:=-nz
	_n.append_array(PackedVector3Array([dn,dn,dn, ny,ny,ny, wz,wz,wz, wz,wz,wz, dn,dn,dn, ny,ny,ny, nx,nx,nx, nx,nx,nx, dn,dn,dn, ny,ny,ny, nz,nz,nz, nz,nz,nz, dn,dn,dn, ny,ny,ny, wx,wx,wx, wx,wx,wx]))
	var under:=c.darkened(.14)
	var sa:=_vary(a)
	var sb:=_vary(b)
	var sd:=_vary(d)
	var se:=_vary(e)
	var ca:=_mul(c,sa)
	var cb:=_mul(c,sb)
	var cd:=_mul(c,sd)
	var ce:=_mul(c,se)
	var ck:=_mul(c,_vary(k))
	var cl:=_mul(c,_vary(l))
	var cm:=_mul(c,_vary(m))
	var cn:=_mul(c,_vary(n))
	var ch:=_mul(c,_vary(hi))
	var uo:=_mul(under,_vary(lo))
	var ua:=_mul(under,sa)
	var ub:=_mul(under,sb)
	var ud:=_mul(under,sd)
	var ue:=_mul(under,se)
	_c.append_array(PackedColorArray([uo,ub,ua, ch,ck,cl, ca,cb,cl, ca,cl,ck, uo,ud,ub, ch,cl,cm, cb,cd,cm, cb,cm,cl, uo,ue,ud, ch,cm,cn, cd,ce,cn, cd,cn,cm, uo,ua,ue, ch,cn,ck, ce,ca,ck, ce,ck,cn]))

func box(p,size,col,tilt=Vector3.ZERO):
	solid(p,size,col,1.0,tilt,4)

func rod(a,b,r,col,end=1.0,sides=7):
	var old = frame
	frame = old * Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),(a+b)*.5)
	solid(Vector3.ZERO,Vector3(r*2,a.distance_to(b),r*2),col,end,Vector3.ZERO,sides)
	frame = old

func mesh(category=Paint.MACHINE):
	var result = ArrayMesh.new()
	if lazy:waiting.append([result,category,dispatch()])
	else:
		if ops or job:work()
		_fill(result,category)
	return result

func _fill(result,category):
	var data = []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=_v
	data[Mesh.ARRAY_NORMAL]=_n
	data[Mesh.ARRAY_COLOR]=_c
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	result.surface_set_material(0,Paint.surface(category))

func build(parent,category=Paint.MACHINE):
	var model = MeshInstance3D.new()
	model.mesh=mesh(category)
	parent.add_child(model)
	return model

# Rings store height, width, depth, fore-aft displacement and optional lateral offset.
func loft(rings,tint,sides=10):
	if lazy:ops.push_back([LOFT,frame,rings,tint,sides])
	else:_loft(frame,rings,tint,sides)

func _loft(frame_:Transform3D,rings,tint,sides):
	var last=[]
	for k in rings.size():
		var ring=rings[k]
		var center=Vector3(ring[4] if ring.size()>4 else 0,ring[0],ring[3])
		var edge=[]
		for i in sides:
			var dir=Vector2.from_angle((i+.5)*TAU/sides)
			edge.append(frame_*(center+Vector3(dir.x*ring[1]*.5,0,dir.y*ring[2]*.5)))
		var color=Color(tint)
		for i in sides:
			var j=(i+1)%sides
			if k==0:
				_tri(frame_*center,edge[j],edge[i],color.darkened(.19))
			else:
				_tri(last[i],last[j],edge[j],color)
				_tri(last[i],edge[j],edge[i],color)
			if k==rings.size()-1:_tri(frame_*center,edge[i],edge[j],color)
		last=edge

