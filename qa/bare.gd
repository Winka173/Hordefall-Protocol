extends SceneTree
# Bare ground of the planned regions: open earth wider than SPAN metres with
# nothing standing on it. Roads, houses, props, the plan's OPEN places, field
# sites, start and rides count as used, and so does one round of 18 m for the
# fights in every district. Prints the worst ten per region in drawing metres:
# [x, y, half width, district]. QA_SPAN is that width,
# QA_ONLY="2,5" picks regions, QA_MAP_SEED the seed, QA_DUMP writes every spot as
# JSON (game/area_yards.gd was filled from it). Also walks the ground on a grid of
# half a metre: what cannot be reached from the start is listed.
var SPAN=float(option("QA_SPAN","14"))
const FORMS=[2,2,3,1,3,4,6,1,7,8,2,9,0,5,9,6,10,5,10,4,4,3,9,6,4,8,2,4,7,11,1,7,10]
var w=0
var h=0
var from=Vector2.ZERO
var far=PackedFloat32Array()    # metres to the nearest thing, by square metre
var land=PackedByteArray()

func option(name,other):return OS.get_environment(name) if OS.has_environment(name) else other

func _initialize():run.call_deferred()

func run():
	var out={}
	var ids=Array(option("QA_ONLY",",".join(range(33))).split(",")).map(func(v):return int(v))
	for id in ids:
		var arena=load("res://scenery.gd").new()
		root.add_child(arena)
		arena.layout_seed=int(option("QA_MAP_SEED","53808"))
		arena.region=id
		arena.layout_version=6
		arena.area=load("res://area.gd").new()
		var t=Time.get_ticks_msec()
		arena.generate(1,FORMS[id])
		t=Time.get_ticks_msec()-t
		measure(arena)
		var bare=share(arena.area)
		var rounds=[]
		var spots=[]
		reserve(arena.area,rounds)
		while spots.size()<120:
			var p=widest(arena.area)
			if p[2]<SPAN*.5:break
			spots.append(p)
			stamp(Vector2(p[0],p[1]),3.)
		out[id]={"spots":spots,"rounds":rounds,"bare":bare}
		print("%d %s: build ms %d, bare %d m2 of %d, left after the fighting rounds %d spots, worst ten %s"%[id,arena.area.plan.DISTRICTS[0].name,t,bare[0],bare[1],spots.size(),spots.slice(0,10)])
		walk(arena)
		arena.free()
		await process_frame
	if OS.has_environment("QA_DUMP"):FileAccess.open(option("QA_DUMP",""),FileAccess.WRITE).store_string(JSON.stringify(out))
	quit()

func measure(arena):
	var area=arena.area
	from=area.drawing.position.floor()
	w=int(area.drawing.size.x)+2
	h=int(area.drawing.size.y)+2
	far.resize(w*h)
	far.fill(1000.)
	land.resize(w*h)
	var high=PackedFloat32Array()
	high.resize(w*h)
	for y in h:
		for x in w:
			var p=area.to(from+Vector2(x+.5,y+.5))
			high[y*w+x]=area.height(p)+.42
			land[y*w+x]=int(area.inside(p))
			if not land[y*w+x] or area.laid(p):far[y*w+x]=0.
	for n in arena.find_children("*","MeshInstance3D",true,false):
		if n.mesh==null or n.material_override==arena.ground_material or n==arena.fog or not n.mesh is ArrayMesh:continue
		var t=n.global_transform
		for s in n.mesh.get_surface_count():
			var v:PackedVector3Array=n.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for i in range(0,v.size(),3):
				var q:Vector3=t*v[i]
				var p:Vector2=Vector2(q.x,q.z).rotated(-area.plan.TURN)-from
				var x:=int(p.x)
				var y:=int(p.y)
				if x>=0 and y>=0 and x<w and y<h and q.y>high[y*w+x]:far[y*w+x]=0.
	for wall in arena.walls:
		var r=wall[2]
		for x in range(-int(r.x),int(r.x)+1):
			for y in range(-int(r.y),int(r.y)+1):stamp(area.back(wall[0]+Vector2(x,y).rotated(-wall[1])),.5,false)
	# Two sweeps give the distance to the next used square.
	for y in range(1,h):
		for x in range(1,w-1):
			var i=y*w+x
			far[i]=minf(far[i],minf(minf(far[i-1]+1.,far[i-w]+1.),minf(far[i-w-1],far[i-w+1])+1.414))
	for y in range(h-2,-1,-1):
		for x in range(w-2,0,-1):
			var i=y*w+x
			far[i]=minf(far[i],minf(minf(far[i+1]+1.,far[i+w]+1.),minf(far[i+w-1],far[i+w+1])+1.414))

# Square metres that lie in some empty circle of SPAN across, and all free land.
func share(area):
	var deep=[]
	var free_=0
	for i in far.size():
		if far[i]>0. and far[i]<900.:free_+=1
		if far[i]>=SPAN*.5:deep.append(i)
	var hit=PackedByteArray()
	hit.resize(far.size())
	var r=int(SPAN*.5)
	for i in deep:
		for y in range(-r,r+1):
			var half=int(sqrt(r*r-y*y))
			for x in range(-half,half+1):
				var k=i+y*w+x
				if k>=0 and k<hit.size():hit[k]=1
	return [hit.count(1),free_]

func stamp(p,r,near=true):
	var c=p-from
	if not near:
		if c.x>=0. and c.y>=0. and c.x<w and c.y<h:far[int(c.y)*w+int(c.x)]=0.
		return
	for y in range(maxi(0,int(c.y-r-24.)),mini(h,int(c.y+r+24.))):
		for x in range(maxi(0,int(c.x-r-24.)),mini(w,int(c.x+r+24.))):
			far[y*w+x]=minf(far[y*w+x],maxf(0.,Vector2(x+.5,y+.5).distance_to(c)-r))

# What stays open on purpose.
func reserve(area,rounds):
	var plan=area.plan
	# By now these are turned into the world.
	stamp(area.back(area.start_point()),6.)
	for v in plan.EVACS+plan.POSTS:stamp(area.back(Vector2(v[0],v[1])),5.)
	for v in area.works:stamp(area.back(v[0]),4.)
	for v in plan.OPEN:stamp(area.back(Vector2(v[0],v[1])),float(v[2]))
	for d in plan.DISTRICTS:
		if not d.has("name"):continue
		var best=[0.,0.,0.]
		for i in far.size():
			if far[i]<=best[2] or far[i]>900.:continue
			var p=from+Vector2(i%w+.5,i/w+.5)
			if area.district(area.to(p))==d:best=[p.x,p.y,far[i]]
		if best[2]<8.:continue
		rounds.append([best[0],best[1],snappedf(best[2],.1),plan.DISTRICTS.find(d)])
		stamp(Vector2(best[0],best[1]),9.)

func widest(area):
	var best=0
	for i in far.size():
		if far[i]>far[best] and far[i]<900.:best=i
	var p=from+Vector2(best%w+.5,best/w+.5)
	return [p.x,p.y,snappedf(far[best],.1),area.plan.DISTRICTS.find(area.district(area.to(p)))]

# A flood over half metres. Walls are grown by the width of a body.
func walk(arena):
	var area=arena.area
	var shut=PackedByteArray()
	shut.resize(w*h*4)
	for v in arena.walls:
		var c=(area.back(v[0])-from)*2.
		var turn=v[1]+area.plan.TURN
		var half=(v[2]+Vector2(.4,.4))*2.
		var r=int(half.length())+1
		for y in range(maxi(0,int(c.y)-r),mini(h*2,int(c.y)+r+1)):
			for x in range(maxi(0,int(c.x)-r),mini(w*2,int(c.x)+r+1)):
				var q=(Vector2(x+.5,y+.5)-c).rotated(turn).abs()
				if q.x<half.x and q.y<half.y:shut[y*w*2+x]=1
	var seen=PackedByteArray()
	seen.resize(shut.size())
	var home=(area.back(area.start_point())-from)*2.
	var edge=PackedInt32Array([int(home.y)*w*2+int(home.x)])
	seen[edge[0]]=1
	while edge.size():
		var next=PackedInt32Array()
		for i in edge:
			for k in [i-1,i+1,i-w*2,i+w*2]:
				if k<0 or k>=seen.size() or seen[k] or shut[k] or not land[(k/(w*2)/2)*w+(k%(w*2))/2]:continue
				seen[k]=1
				next.append(k)
		edge=next
	var lost=0
	for i in shut.size():
		if not shut[i] and not seen[i] and land[(i/(w*2)/2)*w+(i%(w*2))/2]:lost+=1
	var bad=[]
	var near=func(what,p,r):
		var c=(area.back(p)-from)*2.
		for y in range(maxi(0,int(c.y-r*2)),mini(h*2,int(c.y+r*2)+1)):
			for x in range(maxi(0,int(c.x-r*2)),mini(w*2,int(c.x+r*2)+1)):
				if seen[y*w*2+x]:return
		bad.append([what,area.back(p).round()])
	for b in arena.get_meta("district").buildings:near.call("door",b[0]+Vector2.DOWN.rotated(-b[3])*5.4,1.2)
	for v in area.places:near.call("cache",v.pos,1.6)
	for v in area.works:near.call("site",v[0],1.95)
	for v in area.crates:near.call("crate",v,1.6)
	for v in area.entries+area.posts:near.call("way in",v,3.)
	for v in area.mouths():near.call("mouth",v,1.5)
	for v in area.plan.EVACS:near.call("ride",Vector2(v[0],v[1]),1.)
	print("   cut off %d m2, out of reach %s"%[lost/4,bad])
