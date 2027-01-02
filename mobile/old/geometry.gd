extends RefCounted
const Paint=preload("res://old/art/materials.gd")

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
# Both ways give the same map, vertex by vertex. See docs/progress/perf.md.
static var threads=true
static var lazy=false
static var sources=null  # node to geometry while a map loads, see bundle.gd
static var whole=false   # workers also make the meshes, for whoever calls settle()
static var waiting=[]    # [mesh, category, job]
# Few hands only: scripts on many threads fight over memory and shared counters,
# and on a machine with 32 cores a dozen of them were slower than one.
static var crew=3
enum {LISTED,TAKEN,DONE}
static var listed=[]
static var hands=0
static var latch=Mutex.new()
# Layouts before 6 are compared bit by bit with what they were, so they keep the
# old sums. The quick ones differ by less than a hair's breadth.
static var exact=false
enum {SOLID,TRI,LOFT,COPY,BEND,LEAF,LATER,SMOOTH}
# Lumps, limbs and worn edges in place of prisms and boxes, see soft.gd.
const Soft=preload("res://old/soft.gd")
var soft=false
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
		take(old)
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
			LATER:o[1].call(self)
			SMOOTH:Soft.add(self,o[1],o[2],o[3],Color(o[4]),o[5],o[6],o[7],o[8])

# Something that reads or moves the corners drawn so far. It must touch nothing
# but the geometry it is handed.
func later(what:Callable):
	if lazy:ops.push_back([LATER,what])
	else:what.call(self)

# Takes a stamp: another geometry, or the row [vertices, normals, colors].
func copy(t:Transform3D,stamp,kind=-1):
	if lazy:ops.push_back([COPY,t,stamp,kind])
	else:_copy(t,stamp,kind)

func _copy(t:Transform3D,s,kind=-1):
	var own=s is Array
	# Several workers copy one stamp at once. Its getters would take the finished
	# list over in all of them, and one would read half of it. So it stays there.
	var from=s if own else s.done()
	_v.append_array(t*(s[0] if own else from.vertices))
	_n.append_array(Transform3D(t.basis,Vector3.ZERO)*(s[1] if own else from.normals))
	_c.append_array(s[2] if own else (from.colors if kind<0 or kind==s.plant else s.toned(kind)))

func done():
	var row=job
	if not row:return self
	take(row)
	return row[0]

# The colours of a tree under another number, worked out once for each.
var tones={}
func toned(kind):
	if tones.has(kind):return tones[kind]
	var out:PackedColorArray=done().colors.duplicate()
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

# Take the finished corners back without copying them. For a list that was handed
# over with no mesh in mind and that nobody else reads.
func claim():
	if not job:return
	take(job)
	_v=job[0]._v
	_n=job[0]._n
	_c=job[0]._c
	job=null

# Hand the list to a worker. What was drawn before stays readable.
func dispatch(goal=[]):
	if job:work()
	var other=get_script().new()
	other.ops=ops
	other.soft=soft
	other._v=_v
	other._n=_n
	other._c=_c
	ops=[]
	job=[other,LISTED]+goal
	latch.lock()
	listed.push_back(job)
	var more=hands<crew
	if more:hands+=1
	latch.unlock()
	if more:WorkerThreadPool.add_task(labour,true)
	return job

static func labour():
	while true:
		latch.lock()
		var next=null
		while next==null and not listed.is_empty():
			next=listed.pop_front()
			if next[1]!=LISTED:next=null
		if next==null:
			hands-=1
			latch.unlock()
			return
		next[1]=TAKEN
		latch.unlock()
		_carry(next)

static func _carry(row):
	row[0].work()
	if row.size()>2:row[0]._fill(row[2],row[3])
	latch.lock()
	row[1]=DONE
	latch.unlock()

static func ready(row):
	latch.lock()
	var done=row[1]==DONE
	latch.unlock()
	return done

# Wait for a list, or draw it here if nobody has begun it.
static func take(row):
	latch.lock()
	var own=row[1]==LISTED
	if own:row[1]=TAKEN
	latch.unlock()
	if own:_carry(row)
	else:
		while not ready(row):OS.delay_usec(60)

# Finish the meshes promised so far.
static func settle():
	for row in waiting:
		take(row[2])
		if row[2].size()>2:
			row[0].set_block_signals(false)
			row[0].emit_changed()
		else:row[2][0]._fill(row[0],row[1])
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
	# A tapered or leaning box is a blade or a slab of its own making.
	if soft and (sides!=4 or top==1. and offset==Vector3.ZERO):
		if lazy:ops.push_back([SMOOTH,frame,p,size,col,top,tilt,sides,offset])
		else:Soft.add(self,frame,p,size,Color(col),top,tilt,sides,offset)
	elif lazy:ops.push_back([SOLID,frame,p,size,col,top,tilt,sides,offset])
	else:_solid(frame,p,size,col,top,tilt,sides,offset)

func _solid(frame_:Transform3D,p:Vector3, size:Vector3, col, top:float, tilt:Vector3, sides:int, offset:Vector3):
	var t:Transform3D = frame_ * Transform3D(Basis.from_euler(tilt),p)
	var lo:Vector3 = t * Vector3(0,-size.y*.5,0)
	var hi:Vector3 = t * (offset + Vector3(0,size.y*.5,0))
	var color := Color(col)
	if sides==4 and top==1. and offset==Vector3.ZERO:
		if exact:_slab(t,size,lo,hi,color)
		else:_block(t.basis.x*size.x*.5,hi-lo,t.basis.z*size.z*.5,lo,color)
		return
	if not exact and sides<RINGS.size():
		_prism(t.basis.x*size.x*.5,t.basis.z*size.z*.5,lo,hi,color,top,sides)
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

# Corners of every cross section, worked out once.
static var RINGS=rings()
static func rings():
	var out=[]
	for n in 33:
		var ring=PackedVector3Array()
		for i in n:
			var v:Vector2=BEVEL[i] if n==8 else (BOX[i] if n==4 else Vector2.from_angle(i*TAU/n))
			ring.push_back(Vector3(v.x,0,v.y))
		out.push_back(ring)
	return out
const GRIT=Vector3(18.6,37.3,11.1)

# The same triangles as the loop above. Whole rings are moved at once, a side is
# flat and so needs one normal, and every corner is tinted once.
func _prism(x:Vector3,z:Vector3,lo:Vector3,hi:Vector3,c:Color,top:float,sides:int):
	var ring:PackedVector3Array=RINGS[sides]
	var base:PackedVector3Array=Transform3D(x,Vector3.ZERO,z,lo)*ring
	var rim:PackedVector3Array=Transform3D(x*top,Vector3.ZERO,z*top,hi)*ring
	var full:=top>0.
	var each:=12 if full else 6
	var v:=PackedVector3Array()
	var n:=PackedVector3Array()
	var s:=PackedColorArray()
	v.resize(each*sides)
	n.resize(each*sides)
	s.resize(each*sides)
	var dim:=c.darkened(.14)
	var under:=_mul(dim,_vary(lo))
	var peak:=_mul(c,_vary(hi))
	var bi:Vector3=base[0]
	var ri:Vector3=rim[0]
	var n1:Vector3=(bi-lo).cross(base[1]-lo).normalized()
	var n2:Vector3=(rim[1]-hi).cross(ri-hi).normalized()
	var k:=.92-.071*sin(bi.dot(GRIT))
	var wi:=Color(c.r*k,c.g*k,c.b*k,c.a)
	var di:=Color(dim.r*k,dim.g*k,dim.b*k,c.a)
	k=.92-.071*sin(ri.dot(GRIT))
	var ci:=Color(c.r*k,c.g*k,c.b*k,c.a)
	var o:=0
	for i in sides:
		var j:=i+1 if i+1<sides else 0
		var bj:Vector3=base[j]
		var rj:Vector3=rim[j]
		k=.92-.071*sin(bj.dot(GRIT))
		var wj:=Color(c.r*k,c.g*k,c.b*k,c.a)
		var dj:=Color(dim.r*k,dim.g*k,dim.b*k,c.a)
		var side:Vector3=(rj-bi).cross(bj-bi).normalized()
		v[o]=lo;v[o+1]=bj;v[o+2]=bi
		n[o]=n1;n[o+1]=n1;n[o+2]=n1
		s[o]=under;s[o+1]=dj;s[o+2]=di
		if full:
			k=.92-.071*sin(rj.dot(GRIT))
			var cj:=Color(c.r*k,c.g*k,c.b*k,c.a)
			v[o+3]=hi;v[o+4]=ri;v[o+5]=rj;v[o+6]=bi;v[o+7]=bj;v[o+8]=rj;v[o+9]=bi;v[o+10]=rj;v[o+11]=ri
			n[o+3]=n2;n[o+4]=n2;n[o+5]=n2;n[o+6]=side;n[o+7]=side;n[o+8]=side;n[o+9]=side;n[o+10]=side;n[o+11]=side
			s[o+3]=peak;s[o+4]=ci;s[o+5]=cj;s[o+6]=wi;s[o+7]=wj;s[o+8]=cj;s[o+9]=wi;s[o+10]=cj;s[o+11]=ci
			ci=cj
			o+=12
		else:
			v[o+3]=bi;v[o+4]=bj;v[o+5]=rj
			n[o+3]=side;n[o+4]=side;n[o+5]=side
			s[o+3]=wi;s[o+4]=wj;s[o+5]=peak
			o+=6
		bi=bj
		ri=rj
		wi=wj
		di=dj
	_v.append_array(v)
	_n.append_array(n)
	_c.append_array(s)

# A plain box: one shape stretched into place.
static var BRICK=brick()
static func brick():
	var o:=Vector3.ZERO
	var h:=Vector3.UP
	var a:=Vector3(-1,0,-1)
	var b:=Vector3(1,0,-1)
	var d:=Vector3(1,0,1)
	var e:=Vector3(-1,0,1)
	var k:=a+h
	var l:=b+h
	var m:=d+h
	var n:=e+h
	var dn:=Vector3.DOWN
	var r:=Vector3.RIGHT
	var w:=Vector3.LEFT
	var f:=Vector3(0,0,1)
	var q:=Vector3(0,0,-1)
	return [PackedVector3Array([o,b,a, h,k,l, a,b,l, a,l,k, o,d,b, h,l,m, b,d,m, b,m,l, o,e,d, h,m,n, d,e,n, d,n,m, o,a,e, h,n,k, e,a,k, e,k,n]),
		PackedVector3Array([dn,dn,dn, h,h,h, q,q,q, q,q,q, dn,dn,dn, h,h,h, r,r,r, r,r,r, dn,dn,dn, h,h,h, f,f,f, f,f,f, dn,dn,dn, h,h,h, w,w,w, w,w,w])]

func _block(x:Vector3,up:Vector3,z:Vector3,lo:Vector3,c:Color):
	var form:Array=BRICK
	_v.append_array(Transform3D(x,up,z,lo)*form[0])
	_n.append_array(Transform3D(up.cross(z).normalized(),z.cross(x).normalized(),x.cross(up).normalized(),Vector3.ZERO)*form[1])
	var p:=lo.dot(GRIT)
	var fx:=x.dot(GRIT)
	var fz:=z.dot(GRIT)
	var u:=c.darkened(.14)
	var k:=.92-.071*sin(p)
	var uo:=Color(u.r*k,u.g*k,u.b*k,c.a)
	k=.92-.071*sin(p-fx-fz)
	var ca:=Color(c.r*k,c.g*k,c.b*k,c.a)
	var ua:=Color(u.r*k,u.g*k,u.b*k,c.a)
	k=.92-.071*sin(p+fx-fz)
	var cb:=Color(c.r*k,c.g*k,c.b*k,c.a)
	var ub:=Color(u.r*k,u.g*k,u.b*k,c.a)
	k=.92-.071*sin(p+fx+fz)
	var cd:=Color(c.r*k,c.g*k,c.b*k,c.a)
	var ud:=Color(u.r*k,u.g*k,u.b*k,c.a)
	k=.92-.071*sin(p-fx+fz)
	var ce:=Color(c.r*k,c.g*k,c.b*k,c.a)
	var ue:=Color(u.r*k,u.g*k,u.b*k,c.a)
	p+=up.dot(GRIT)
	k=.92-.071*sin(p)
	var ch:=Color(c.r*k,c.g*k,c.b*k,c.a)
	k=.92-.071*sin(p-fx-fz)
	var ck:=Color(c.r*k,c.g*k,c.b*k,c.a)
	k=.92-.071*sin(p+fx-fz)
	var cl:=Color(c.r*k,c.g*k,c.b*k,c.a)
	k=.92-.071*sin(p+fx+fz)
	var cm:=Color(c.r*k,c.g*k,c.b*k,c.a)
	k=.92-.071*sin(p-fx+fz)
	var cn:=Color(c.r*k,c.g*k,c.b*k,c.a)
	_c.append_array(PackedColorArray([uo,ub,ua, ch,ck,cl, ca,cb,cl, ca,cl,ck, uo,ud,ub, ch,cl,cm, cb,cd,cm, cb,cm,cl, uo,ue,ud, ch,cm,cn, cd,ce,cn, cd,cn,cm, uo,ua,ue, ch,cn,ck, ce,ca,ck, ce,ck,cn]))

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
	if lazy:
		# Nobody in the scene may hear of it before settle() says so.
		if whole:
			result.set_block_signals(true)
			result.get_rid()     # made here, or two threads would make it at once
		waiting.append([result,category,dispatch([result,Paint.surface(category)] if whole else [])])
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
	result.surface_set_material(0,category if category is Material else Paint.surface(category))

func build(parent,category=Paint.MACHINE):
	var model = MeshInstance3D.new()
	model.mesh=mesh(category)
	if sources!=null:sources[model]=self
	parent.add_child(model)
	return model

# Rings store height, width, depth, fore-aft displacement and optional lateral offset.
func loft(rings,tint,sides=10):
	if lazy:ops.push_back([LOFT,frame,rings,tint,sides])
	else:_loft(frame,rings,tint,sides)

func _loft(frame_:Transform3D,rings,tint,sides):
	if soft:
		Soft.loft(self,frame_,rings,Color(tint),sides)
		return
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

