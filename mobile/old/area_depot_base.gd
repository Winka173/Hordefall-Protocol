extends RefCounted
# What the plans of the Weapons Depot, Relay 07, the Drone Factory and the
# Biohazard Lab share. A child holds the drawing (LAND, ROADS, DISTRICTS, PIECES
# and the rest) and calls prepare() from its _init. What follows from the roads
# is worked out here, so it moves along when a road does: street lamps, field
# sites, the places the dead come from, gates, walks and paved plots.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://old/area.gd")
const P=preload("res://old/area_parts.gd")
const M=preload("res://old/area_modern.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Lots=preload("res://old/area_lots.gd")
const Own=preload("res://old/area_depot_kit.gd")
const TURN=0.
var MODERN=true
var LAMPS=[]
var SITES=[]
var HOLES=[]
var ENTRIES=[]
var SHUT=[]
var land
var lines=[]         # [name, half width, line, ground, box]
var solid=[]         # what stands on the drawing: [point, yaw, half size]

static func v2(q):return Vector2(q[0],q[1])
static func rnd(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)

func prepare():
	land=PackedVector2Array(get("LAND").map(v2))
	for r in get("ROADS"):
		var line=Area.smooth(r[3].map(v2))
		var box=Rect2(line[0],Vector2.ZERO)
		for p in line:box=box.expand(p)
		lines.append([r[0],r[2],line,r[1],box.grow(r[2])])
	for v in get("PIECES"):
		var foot=get("Parts").FOOT.get(v[0])
		if foot:solid.append([v2(v[1]),deg_to_rad(v[2]),foot*(v[3] if v.size()>3 and v[3] is float else 1.)])
	for v in get("HALLS"):solid.append([Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4])])
	for v in get("CORE"):solid.append([Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(5.2,4.6)])
	for g in get("SLOTS"):
		for v in g.at:solid.append([Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(5.,4.4) if v[3]==1 else Vector2(4.2,3.8)])
	grounds_()
	ways()
	along()
	mouths_()

# Poured ground ends at the outline, beyond it lies the open country.
func grounds_():
	var grown=Geometry2D.offset_polygon(land,1.2)[0]
	for d in get("DISTRICTS").slice(1):
		if d.pattern!=GRASS:d.poly=cut(grown,d.poly)
	var ground=get("GROUND")
	for v in get("PLOTS"):ground.append({"tint":v[0],"pattern":v[1],"poly":v[2]})
	for name in get("WALKS"):
		for l in lines:
			if l[0]==name:ground.push_front({"tint":"8a877b","pattern":SLAB,"poly":Lots.strip(l[2],l[1]+2.5)})

# The largest piece two outlines have in common.
static func cut(a,box):
	var most=[]
	var size=0.
	for part in Geometry2D.intersect_polygons(a,PackedVector2Array(box.map(v2))):
		var area=0.
		for k in part.size():area+=part[k].cross(part[(k+1)%part.size()])
		if absf(area)>size:
			size=absf(area)
			most=Array(part).map(func(q):return [q.x,q.y])
	return most

# Where a road leaves the map there is a gate, and the dead come in by it.
func ways():
	for l in lines:
		if l[1]<2.95:continue
		for side in 2:
			var line=Array(l[2])
			if side:line.reverse()
			if Geometry2D.is_point_in_polygon(line[0],land):continue
			for i in line.size():
				if Geometry2D.is_point_in_polygon(line[i],land):
					var q=line[mini(i+1,line.size()-1)]
					SHUT.append([q.x,q.y])
					ENTRIES.append([q.x,q.y])
					break
	ENTRIES.append_array(get("BREACHES"))

func road_gap(p,skip=-1):
	var best=INF
	for i in lines.size():
		var l=lines[i]
		if i==skip or not l[4].grow(9.).has_point(p):continue
		var line=l[2]
		for k in line.size()-1:best=minf(best,Geometry2D.get_closest_point_to_segment(p,line[k],line[k+1]).distance_to(p)-l[1])
	return best

func outline_gap(p):
	if not Geometry2D.is_point_in_polygon(p,land):return -1.
	var best=INF
	for i in land.size():best=minf(best,Geometry2D.get_closest_point_to_segment(p,land[i],land[(i+1)%land.size()]).distance_to(p))
	return best

func taken(p,r):
	for w in solid:
		var q=(p-w[0]).rotated(w[1]).abs()-w[2]
		if q.x<r and q.y<r:return true
	return false

func along():
	for i in lines.size():
		var l=lines[i]
		if l[1]<2.4:continue
		var lane=Area.Lane.new(l[2])
		var n=0
		var x=8.
		while x<lane.hi-5.:
			var s=1. if n%2 else -1.
			var p=lane.at(x,s*(l[1]+1.))
			if outline_gap(p)>1.5 and road_gap(p,i)>1.:
				LAMPS.append([p.x,p.y])
				n+=1
				x+=20.
			else:x+=4.
		x=9.
		while x<lane.hi-6.:
			for s in [-1,1]:
				var p=lane.at(x,s*(l[1]+2.7))
				if outline_gap(p)>4.4 and road_gap(p,i)>4. and not taken(p,4.6):SITES.append([p.x,p.y])
			x+=14.

func mouths_():
	var box=Rect2(land[0],Vector2.ZERO)
	for p in land:box=box.expand(p)
	var start=v2(get("START"))
	for i in int(box.size.x/22.)+1:
		for j in int(box.size.y/22.)+1:
			var p=box.position+Vector2(i+.5*(j%2),j)*22.+Vector2(rnd(i,j),rnd(j,i+7.))*9.
			if outline_gap(p)<4. or taken(p,1.6) or road_gap(p)<1.2 or p.distance_to(start)<13. or height(p)<-.5:continue
			HOLES.append([snappedf(p.x,.1),snappedf(p.y,.1)])

# Runs once the ground is painted. The tar goes on outside, but vehicles need
# roads that begin at the outline, so the net keeps only that part.
func turn():
	for r in get("ROADS"):
		var line=Array(Area.smooth(r[3].map(v2)))
		for i in 2:
			while line.size()>4 and not Geometry2D.is_point_in_polygon(line[2],land):line.pop_front()
			line.reverse()
		r[3]=line.map(func(p):return [p.x,p.y])

func shapes():return [get("LAND")]+get("DECKS")
func height(_p):return 0.
func beyond(_p):return "pines"
func rim(_p):return "plant"          # what the outline is made of here
func paving(_name):return null       # paved plot under the houses of a district

# ---- building --------------------------------------------------------------
func furnish(b):
	Pine.plant(b)
	var parts=get("Parts")
	for v in get("PIECES"):parts.callv(v[0],[b,v2(v[1]),deg_to_rad(v[2])]+v.slice(4 if v.size()>3 and v[3] is float else 3))
	for v in get("PLOTS"):
		if v.size()<4:Kit.rim(b,v[2])
	for v in get("HALLS"):
		if v.size()<6:continue
		M.block(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[6].size(),v[5],Kit.fitter(v[6]))
		# Emergency lighting in the middle and one end.
		for x in [0.,-.66]:Own.light(b,"glow",Own.off(Vector2(v[0],v[1]),deg_to_rad(v[2]),x*v[3],0.),0.,["cfe2ff",2.6,3.6])
	call("grounds",b)
	Kit.plots(b,func(p):return paving(b.area.district(p).name))
	for v in SHUT:Own.gate(b,v2(v))
	for v in get("DRUMS"):Pine.drum(b,v2(v))
	for v in get("GROVES"):Own.grove(b,v)
	Pine.markers(b)

func edge(b):Own.edge(b)
