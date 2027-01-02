extends RefCounted
# Side-on gun builder. Points use the pixel grid of the painted gun cards
# (336 x 189 per gun, y down), so an outline can be read straight off the art.
# The grid is folded at the trigger: the stock is drawn shorter than the barrel
# because arms and chest have to fit behind it.
const Geo=preload("res://old/geometry.gd")
const GRIP=.27
const STEEL="626c75"
const DARK="3d4248"
const RUBBER="25282c"
const SHINE="a4aaaa"
const BRASS="cc9640"
const WOOD="a65b2e"
const CHERRY="824226"
const OLIVE="75824a"
const MOSS="5b6640"
const HOLE="131417"
var grid
var parts={}
var pivots={}
var name="body"
var g

func _init(spec):
	grid=spec
	part("body")

func part(id,px=0.,py=0.):
	name=id
	if not parts.has(id):
		parts[id]=Geo.new()
		if id!="body":pivots[id]=v(px,py)
	g=parts[id]

# Lamps, coils and hot glass go to an unlit surface of the same part.
func lit(on=true):
	var id=name+("*" if on else "")
	if not parts.has(id):parts[id]=Geo.new()
	g=parts[id]

func v(px,py,x=0.):
	return Vector3(x,(grid[1]-py)*grid[3],GRIP+(px-grid[0])*(grid[2] if px<grid[0] else grid[3]))

func face(a,b,c,col,out):
	if (c-a).cross(b-a).dot(out)<0.:g.tri(a,c,b,col)
	else:g.tri(a,b,c,col)

func quad(a,b,c,d,col,out):
	face(a,b,c,col,out)
	face(a,c,d,col,out)

# Outline extruded sideways with a chamfered rim.
func plate(pts,w,tint,x=0.,rim=.011):
	var col=Color(tint)
	var p=PackedVector2Array()
	for i in range(0,pts.size(),2):
		var q=v(pts[i],pts[i+1])
		p.append(Vector2(q.z,q.y))
	if Geometry2D.is_polygon_clockwise(p):p.reverse()
	var n=p.size()
	rim=minf(rim,w*.6)
	var q=PackedVector2Array()
	var outs=[]
	for i in n:outs.append((p[(i+1)%n]-p[i]).normalized().orthogonal()*-1.)
	var sign_out=1.
	# Pick the outward side from the polygon itself, not from a convention.
	if Geometry2D.is_point_in_polygon((p[0]+p[1])*.5+outs[0]*.0006,p):sign_out=-1.
	for i in n:
		var a=outs[i-1]*sign_out
		var b=outs[i]*sign_out
		var m=(a+b).normalized()
		if m.is_zero_approx():m=b
		q.append(p[i]-m*minf(rim/maxf(.45,m.dot(b)),rim*1.9))
	var cap=Geometry2D.triangulate_polygon(q)
	if cap.is_empty():
		q=p
		cap=Geometry2D.triangulate_polygon(p)
	for s in [-1.,1.]:
		var side=Vector3(s,0,0)
		for k in range(0,cap.size(),3):
			face(lift(q[cap[k]],x+s*w),lift(q[cap[k+1]],x+s*w),lift(q[cap[k+2]],x+s*w),col,side)
		for i in n:
			var j=(i+1)%n
			var o=outs[i]*sign_out
			quad(lift(p[i],x+s*(w-rim)),lift(p[j],x+s*(w-rim)),lift(q[j],x+s*w),lift(q[i],x+s*w),col.lightened(.09),Vector3(s,o.y,o.x))
	for i in n:
		var j=(i+1)%n
		var o=outs[i]*sign_out
		quad(lift(p[i],x-w+rim),lift(p[j],x-w+rim),lift(p[j],x+w-rim),lift(p[i],x+w-rim),col,Vector3(0,o.y,o.x))

func lift(p,x):return Vector3(x,p.y,p.x)

func block(x0,y0,x1,y1,w,tint,x=0.):
	var a=v(x0,y0,x)
	var b=v(x1,y1,x)
	g.box((a+b)*.5,Vector3(w*2.,absf(a.y-b.y),absf(a.z-b.z)),tint)

# Radii are in card pixels as well.
func tube(x0,x1,py,r,tint,flare=1.,x=0.,sides=10):
	g.rod(v(x0,py,x),v(x1,py,x),r*grid[3],tint,flare,sides)

func bore(px,py,r,x=0.):
	tube(px,px+1.,py,r,HOLE,1.,x)

func bar(x0,y0,x1,y1,r,tint,flare=1.,x=0.,xx=null,sides=6):
	g.rod(v(x0,y0,x),v(x1,y1,x if xx==null else xx),r*grid[3],tint,flare,sides)

func chain(pts,r,tint,x=0.,sides=6):
	for i in range(0,pts.size()-2,2):bar(pts[i],pts[i+1],pts[i+2],pts[i+3],r,tint,1.,x,x,sides)

# A disc on both flanks: screws, dials, hub caps.
func rivet(px,py,r,w,tint,sides=8):
	var p=v(px,py)
	g.rod(p-Vector3(w,0,0),p+Vector3(w,0,0),r*grid[3],tint,1.,sides)

func hoop(px,py,r,thick,tint,sides=14):
	for i in sides:
		var a=TAU*i/sides
		var b=TAU*(i+1)/sides
		var c=v(px,py)
		var k=r*grid[3]
		g.rod(c+Vector3(cos(a)*k,sin(a)*k,0),c+Vector3(cos(b)*k,sin(b)*k,0),thick*grid[3],tint,1.,5)

func cone(x0,y0,x1,y1,r,tint,x=0.,xx=null,sides=5):
	bar(x0,y0,x1,y1,r,tint,.06,x,xx,sides)

func rail(x0,x1,py,w=.024,tint=DARK):
	block(x0,py-1.5,x1,py+2.,w,tint)
	var n=maxi(3,int((x1-x0)/9.))
	for i in n:
		var a=x0+(x1-x0)*(i+.2)/n
		block(a,py-4.,a+(x1-x0)*.5/n,py-1.,w*1.12,tint)

func slots(x0,py,step,count,w,sx,sy,tint=HOLE):
	for i in count:block(x0+i*step,py,x0+i*step+sx,py+sy,w,tint)

func guard(x0,py,x1,depth,tint=DARK):
	chain([x0,py,x0+(x1-x0)*.12,py+depth*.8,x0+(x1-x0)*.32,py+depth,x0+(x1-x0)*.78,py+depth,x1,py+depth*.45,x1,py],1.5,tint)
	chain([x0+(x1-x0)*.5,py,x0+(x1-x0)*.42,py+depth*.42,x0+(x1-x0)*.52,py+depth*.78],1.4,SHINE)

func scope(x0,x1,py,r,tint,glass="59b6b8"):
	var n=x1-x0
	tube(x0+n*.2,x1-n*.2,py,r*.58,tint)
	tube(x0,x0+n*.24,py,r*.8,tint)
	tube(x0+n*.03,x0+n*.09,py,r*.92,RUBBER)
	tube(x1-n*.36,x1-n*.17,py,r*.6,tint,1.62)
	tube(x1-n*.17,x1,py,r,tint)
	tube(x1-n*.03,x1+.6,py,r*1.06,RUBBER)
	tube(x1,x1+1.4,py,r*.82,glass)
	tube(x0-1.,x0,py,r*.6,glass)
	bar(x0+n*.45,py,x0+n*.45,py-r*1.35,r*.42,RUBBER)
	rivet(x0+n*.45,py,r*.42,r*grid[3]*1.2,RUBBER)
	for k in [.3,.66]:
		tube(x0+n*k-2.5,x0+n*k+2.5,py,r*.74,RUBBER)
		block(x0+n*k-3.,py,x0+n*k+3.,py+r*1.9,.018,RUBBER)

# Alternating hazard segments around the barrel axis.
func hazard(x0,x1,py,r,a,b,count=12):
	var c=v(x0,py)
	var d=v(x1,py)
	for i in count:
		var t=TAU*(i+.5)/count
		var k=r*grid[3]
		g.box((c+d)*.5+Vector3(cos(t),sin(t),0)*k*.9,Vector3(k*.24,k*TAU/count*1.02,d.z-c.z),b if i%2 else a,Vector3(0,0,t))

func done():
	var out={}
	for id in parts:
		if id.ends_with("*") or parts[id].vertices.is_empty():continue
		out[id]=pack([parts[id]],[parts.get(id+"*")])
	return out

func whole():
	var solid=[]
	var glow=[]
	for id in parts:
		(glow if id.ends_with("*") else solid).append(parts[id])
	return pack(solid,glow)

static var shine

static func pack(solid,glow):
	var result
	for group in [solid,glow]:
		var all=Geo.new()
		for s in group:
			if s==null:continue
			all.vertices.append_array(s.vertices)
			all.normals.append_array(s.normals)
			all.colors.append_array(s.colors)
		if all.vertices.is_empty():continue
		if result==null and group==solid:
			result=all.mesh(Geo.Paint.RIFLE)
			continue
		if result==null:result=ArrayMesh.new()
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=all.vertices
		data[Mesh.ARRAY_NORMAL]=all.normals
		data[Mesh.ARRAY_COLOR]=all.colors
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		result.surface_set_material(result.get_surface_count()-1,lamp())
	return result

static func lamp():
	if shine==null:
		shine=StandardMaterial3D.new()
		shine.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		shine.vertex_color_use_as_albedo=true
		shine.vertex_color_is_srgb=true
	return shine
