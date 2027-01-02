extends RefCounted
# Lots measured from the kerb, for plans whose lines of fronts follow the bends
# of their roads. The plan itself holds ROADS and LAND, see area_suburb.gd.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://old/area.gd")
var lines=[]   # [name, half width, smooth line, ground]
var taken=[]   # what is spoken for: [middle, radius]
var outline

func draft():
	for r in get("ROADS"):lines.append([r[0],r[2],Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1]))),r[1]])

# A band of ground along a line, this far to both sides.
static func strip(points,wide):
	var l=Area.Lane.new(points)
	var n=maxi(2,int(l.hi/3.))
	var out=[]
	for s in [1,-1]:
		for k in n+1:
			var q=l.at(l.hi*(k if s>0 else n-k)/n,s*wide)
			out.append([q.x,q.y])
	return out

func lane(name):
	for l in lines:
		if l[0]==name:return [Area.Lane.new(l[2]),l[1]]

# One lot: metres along the road, side (1 is left of the way it runs), and the
# distance from kerb to the middle of the house.
func plot(name,x,side,back=8.2):
	var l=lane(name)
	var n=l[0].dir(x).orthogonal()*side
	# South of a road the roof leans over the lawn as the camera sees it.
	var q=l[0].at(x)+n*(l[1]+back+2.6*maxf(0.,n.y))
	return [snappedf(q.x,.1),snappedf(q.y,.1),snappedf(rad_to_deg(atan2(-n.x,-n.y)),.1),0]

# Lots every so many metres, wherever one fits.
func row(name,from,step,side,to=INF,back=8.2):
	var out=[]
	var x=from
	var l=lane(name)
	while x<minf(to,l[0].hi-10.):
		var v=plot(name,x,side,back)
		if fits(v):
			out.append(v)
			taken.append([Vector2(v[0],v[1]),6.4])
			x+=step
		else:x+=2.
	return out

# Lots around the end of a close, at these angles.
func around(mid,far,list):
	var out=[]
	for a in list:
		var n=Vector2.from_angle(deg_to_rad(a))
		var q=mid+n*(far+1.6*maxf(0.,n.y))
		var v=[q.x,q.y,rad_to_deg(atan2(-n.x,-n.y)),0]
		if fits(v):
			out.append(v)
			taken.append([q,6.2])
	return out

var hulls=[]     # box of every road in lines
func gap(p,least=0.):
	var best=INF
	for j in range(hulls.size(),lines.size()):
		var hull=Rect2(lines[j][2][0],Vector2.ZERO)
		for q in lines[j][2]:hull=hull.expand(q)
		hulls.append(hull)
	for j in lines.size():
		var l=lines[j]
		if l[1]<least:continue
		# A road whose box is farther than the best so far cannot be nearer itself.
		if p.distance_to(p.clamp(hulls[j].position,hulls[j].end))-l[1]>=best:continue
		for i in l[2].size()-1:best=minf(best,Geometry2D.get_closest_point_to_segment(p,l[2][i],l[2][i+1]).distance_to(p)-l[1])
	return best

func barred(_p):return false

func fits(v):
	var p=Vector2(v[0],v[1])
	var yaw=deg_to_rad(v[2])
	if taken.any(func(t):return t[0].distance_to(p)<t[1]+6.4):return false
	for c in [Vector2(-4.4,-3.4),Vector2(4.4,-3.4),Vector2(4.4,4.4),Vector2(-4.4,4.4),Vector2(0,-3.4),Vector2.ZERO]:
		var q=p+c.rotated(-yaw)
		if not Geometry2D.is_point_in_polygon(q,land()) or barred(q):return false
		if gap(q)<1.9 or gap(q-Vector2(0,5.),2.5)<-1.6:return false
	var poly=land()
	for i in poly.size():
		if Geometry2D.get_closest_point_to_segment(p,poly[i],poly[(i+1)%poly.size()]).distance_to(p)<6.6:return false
	return true

func land():
	if outline==null:outline=PackedVector2Array(get("LAND").map(func(q):return Vector2(q[0],q[1])))
	return outline

# Runs once the ground is painted. Vehicles need roads that begin at the outline.
func turn():
	for r in get("ROADS"):
		var line=Array(Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1]))))
		for i in 2:
			while line.size()>4 and not Geometry2D.is_point_in_polygon(line[2],land()):line.pop_front()
			line.reverse()
		r[3]=line.map(func(p):return [p.x,p.y])
