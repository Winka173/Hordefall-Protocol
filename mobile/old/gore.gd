extends RefCounted
# Blood that stays: pools spread under bodies, spray and smears stick to walls.
# One draw call for both. FULL shows everything, LOW keeps small pools only and
# OFF draws nothing. The oldest mark gives way when the budget is spent.
const Ambience=preload("res://old/ambience.gd")
const CAP=120
const LOW=46
var marks=[]
var mm
var node
var rng=RandomNumberGenerator.new()
var check=0.
var cursor=0
var dirty=true

func setup(g):
	rng.seed=g.run_seed*13+g.room*7+3
	marks=[]
	node=MultiMeshInstance3D.new()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/gore.gdshader")
	mat.render_priority=-7
	mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.mesh.material=mat
	mm.instance_count=CAP
	mm.visible_instance_count=0
	node.multimesh=mm
	g.level.add_child(node)

static func tint(z):
	if z.kind==5 or z.mutation in [14,24]:return "7f8f1f"
	return "5b120f" if z.mutation!=8 else "43160f"

func put(g,row):
	if not mm or g.blood==0:return
	while marks.size()>=(LOW if g.reduced else CAP):marks.pop_front()
	marks.append(row)
	dirty=true

# mark: position, basis, colour, seed, style, age, spread time, wall, house, shown
func pool(g,p,r,colour,delay=.35):
	r*=[0.,.62,1.][g.blood]
	if r<=.05:return
	for m in marks:
		if m[7]==null and Vector2(m[0].x,m[0].z).distance_squared_to(p)<.2:return
	var flat=Basis(Vector3.RIGHT,-PI*.5).rotated(Vector3.UP,rng.randf()*TAU)
	put(g,[g.surface(p,.04+.0002*(marks.size()%40)),g.tilt(p)*flat*Basis.from_scale(Vector3(r,r*rng.randf_range(.72,1.),1.)*2.),Color(colour),rng.randf(),0.,-delay,rng.randf_range(3.4,5.6),null,null,true])

func contact(g,p,dir,reach):
	var limit=g.shot_limit(p,dir,reach)
	if limit>=reach-.01:return null
	var at=p+dir*limit
	var best=.05
	var found=null
	for w in (g.arena.area.walls(at) if g.arena.area else g.arena.walls):
		if w[2].length()>12.:continue
		var local=(at+dir*.01-w[0]).rotated(w[1])
		var gap=(local.abs()-w[2]).max(Vector2.ZERO).length()
		if gap>=best:continue
		best=gap
		var edge=w[2]-local.abs()
		var normal=Vector2(signf(local.x),0) if edge.x<edge.y else Vector2(0,signf(local.y))
		found=[at,normal.rotated(-w[1]),w]
	return found

func spray(g,z,dir,strong,smear=false):
	if g.blood<2 or dir.is_zero_approx() or g.reduced and not strong and not smear:return
	var p=g.flat(z)
	var hit=contact(g,p,dir.rotated(0. if smear else rng.randf_range(-.18,.18)),1.6 if smear else (2.9 if strong else 1.9))
	if hit==null:return
	# Low kerbs, sandbags and fences have no face to hold the mark.
	var house=Ambience.house(g,hit[0]+dir*.4)
	if house==null:house=Ambience.house(g,hit[0]-dir*.1)
	if house==null:return
	var normal=hit[1]
	var up=Vector3.UP
	var face=Vector3(normal.x,0,normal.y)
	var basis=Basis(up.cross(face),up,face)
	var size=rng.randf_range(.8,1.25)*(1.25 if strong else .85)
	var h=(.75 if smear else rng.randf_range(1.05,1.55))
	if smear:size=1.3
	put(g,[g.surface(hit[0]+normal*.13,h),basis*Basis.from_scale(Vector3(size*(.62 if smear else 1.),size*(1.25 if smear else 1.),1.)),Color(tint(z)),rng.randf(),2. if smear else 1.,0.,.12 if not smear else .8,[hit[0]+normal*.3,-normal],house,true])

func fallen(g,z,style):
	if g.blood==0 or style in ["FIRE","ICE","SHOCK"] or z.has_meta("nest"):return
	var size=.52+.4*z.scale.x*(1.35 if z.kind in [6,7] else 1.)
	pool(g,g.flat(z)+z.knock*.09,size,"73851c" if style=="ACID" else tint(z),.55)

func tick(g,dt):
	if not mm:return
	var growing=false
	for m in marks:
		if m[5]<m[6]:
			m[5]+=dt
			growing=true
	check-=dt
	if check<=0.:
		check=.12
		if g.blood==0 and marks:
			marks.clear()
			dirty=true
		for i in mini(4,marks.size()):
			cursor=(cursor+1)%marks.size()
			var m=marks[cursor]
			if m[7]==null:continue
			var shown=m[8][4].intact and m[8][2].visible and g.shot_limit(m[7][0],m[7][1],.5)<.49
			if shown!=m[9]:
				m[9]=shown
				dirty=true
	if not growing and not dirty:return
	dirty=false
	var n=0
	for m in marks:
		if not m[9] or m[5]<0.:continue
		var t=clampf(m[5]/m[6],0.,1.)
		var grow=1.-pow(1.-t,2.2)
		mm.set_instance_transform(n,Transform3D(m[1].scaled_local(Vector3.ONE*lerpf(.3 if m[4]==0. else .7,1.,grow)),m[0]))
		mm.set_instance_color(n,m[2])
		mm.set_instance_custom_data(n,Color(m[3],m[4],t,0.))
		n+=1
	mm.visible_instance_count=n
