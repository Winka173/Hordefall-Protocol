extends RefCounted
# Shared drawing helpers of the planned maps Last Fill and Line Nine: lines of
# houses that keep to a kerb, bands of ground along a road, and the cut of the
# road net at the outline. A plan fills the lists and calls ready_lots() first.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://old/area.gd")
const TURN=0.
var LAND=[]
var ROADS=[]
var WATER=[]
var CORE=[]
var LOT=[]
var SLOTS=[]
var lines=[]
var taken=[]         # [middle, radius] no house may stand on
var extra=[]         # polylines houses keep away from: [half, points]
var outline

func ready_lots(pads):
	for r in ROADS:lines.append([r[0],r[2],Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1])))])
	for v in pads:taken.append([Vector2(v[0],v[1]),v[2]])

func land():
	if outline==null:outline=PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1])))
	return outline

func lane(name):
	for l in lines:
		if l[0]==name:return [Area.Lane.new(l[2]),l[1]]

# A house beside a road: metres along it, side, metres from kerb to middle.
func plot(name,x,side,back=8.2):
	var l=lane(name)
	var n=l[0].dir(x).orthogonal()*side
	# South of a road the roof leans over the lawn as the camera sees it.
	var q=l[0].at(x)+n*(l[1]+back+2.6*maxf(0.,n.y))
	return [snappedf(q.x,.1),snappedf(q.y,.1),snappedf(rad_to_deg(atan2(-n.x,-n.y)),.1),0]

# The same without the allowance for the roof, for set pieces.
func kerb(name,x,side,back):
	var l=lane(name)
	var n=l[0].dir(x).orthogonal()*side
	var q=l[0].at(x)+n*(l[1]+back)
	return [q.x,q.y,rad_to_deg(atan2(-n.x,-n.y))]

func core(name,x,side,rest,back=8.2):
	var v=plot(name,x,side,back)
	taken.append([Vector2(v[0],v[1]),8.6])
	return [v[0],v[1],v[2]]+rest

func row(name,from,step,side,to=INF,back=8.2):
	var out=[]
	var x=from
	var l=lane(name)
	while x<minf(to,l[0].hi-8.):
		var v=plot(name,x,side,back)
		if fits(v):
			out.append(v)
			taken.append([Vector2(v[0],v[1]),6.4])
			x+=step
		else:x+=2.
	return out

static func to_line(p,line):
	var best=INF
	for i in line.size()-1:best=minf(best,Geometry2D.get_closest_point_to_segment(p,line[i],line[i+1]).distance_to(p))
	return best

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
		best=minf(best,to_line(p,l[2])-l[1])
	return best

func fits(v):
	var p=Vector2(v[0],v[1])
	var yaw=deg_to_rad(v[2])
	if taken.any(func(t):return t[0].distance_to(p)<t[1]+6.4):return false
	for c in [Vector2(-4.4,-3.4),Vector2(4.4,-3.4),Vector2(4.4,4.4),Vector2(-4.4,4.4),Vector2(0,-3.4),Vector2.ZERO]:
		var q=p+c.rotated(-yaw)
		if gap(q)<1.9 or gap(q-Vector2(0,5.),2.5)<-1.6 or not Geometry2D.is_point_in_polygon(q,land()):return false
		if extra.any(func(e):return to_line(q,e[1])<e[0]):return false
	var poly=land()
	for i in poly.size():
		if Geometry2D.get_closest_point_to_segment(p,poly[i],poly[(i+1)%poly.size()]).distance_to(p)<6.6:return false
	return true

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

# Runs once the ground is painted. The tar goes on past the outline, but the net
# for vehicles keeps only what lies inside.
func turn():
	for r in ROADS:
		var line=Array(Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1]))))
		for i in 2:
			while line.size()>4 and not Geometry2D.is_point_in_polygon(line[2],land()):line.pop_front()
			line.reverse()
		r[3]=line.map(func(p):return [p.x,p.y])

func height(_p):return 0.
