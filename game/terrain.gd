extends RefCounted
# The walkable square uses one shared vertex grid. Only its outermost ring
# stretches to the horizon. R stores signed displacement, G stores scorching.
const SIDE=257
const HALF=128
const STEP=.1875
static var grid
var cells=PackedByteArray()
var map
var dirty=false
var changed=false

var step=STEP
var wide=SIDE
var deep=SIDE
var area
func bind(ground,mat,expanded=false,detour=false):
	if expanded:
		var factor=2.85 if detour else 2.5
		step=STEP*factor
		ground.scale=Vector3(factor,1.,factor)
	if grid==null:
		grid=PlaneMesh.new()
		grid.size=Vector2.ONE*(2*HALF*STEP)
		grid.subdivide_width=SIDE-2
		grid.subdivide_depth=SIDE-2
	ground.mesh=grid
	ground.custom_aabb=AABB(Vector3(-108,-1,-108),Vector3(216,2,216))
	fill(mat)

# Maps with a plan of their own: tiles in world axes, so the renderer skips
# ground that is far away, and a second sheet for pits and water.
const TILE=96
static var tile
static var reliefs={}
static var folded={}   # the same pictures to read from the script
# Corners across, corners down, metres between two of them.
static func grid_of(a):return Vector3(TILE*maxi(5,ceili((a.sheet.x+12.)/128.-.5)*2+1)+1,TILE*maxi(5,ceili((a.sheet.y+12.)/128.-.5)*2+1)+1,64./TILE)

func spread(ground,mat,plan):
	area=plan
	ground.rotation.y=-plan.plan.TURN
	step=64./TILE
	if tile==null:
		tile=PlaneMesh.new()
		tile.size=Vector2.ONE*64.
		tile.subdivide_width=TILE-1
		tile.subdivide_depth=TILE-1
	# Five tiles a side carry the usual sheet, larger plans get two more.
	var span=grid_of(area)
	wide=int(span.x)
	deep=int(span.y)
	var nx=(wide-1)/TILE
	var nz=(deep-1)/TILE
	for i in nx*nz:
		var part=MeshInstance3D.new()
		part.mesh=tile
		part.material_override=mat
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.position=Vector3(i%nx-nx/2,0,i/nx-nz/2)*64.
		part.custom_aabb=AABB(Vector3(-32,-4,-32),Vector3(64,12,64))   # pits below, dams and hills above
		ground.add_child(part)
	fill(mat)
	if not reliefs.has(area.id):
		folded[area.id]=area.folds(wide,deep,step)
		reliefs[area.id]=ImageTexture.create_from_image(folded[area.id])
		for other in reliefs.keys():
			if reliefs.size()>2 and other!=area.id:
				reliefs.erase(other)
				folded.erase(other)
	mat.set_shader_parameter("relief",reliefs[area.id])
	mat.set_shader_parameter("pace",step)

func fill(mat):
	cells.resize(wide*deep*2)
	cells.fill(0)
	# Zero is flat, 1..191 is depression, 192..255 is raised soil.
	map=ImageTexture.create_from_image(image())
	mat.set_shader_parameter("scars",map)

func image():
	return Image.create_from_data(wide,deep,false,Image.FORMAT_RG8,cells)

func flush():
	if dirty:
		map.update(image())
		dirty=false

func pack():
	return cells.compress(FileAccess.COMPRESSION_FASTLZ) if changed else PackedByteArray()

func restore(blob):
	if not blob is PackedByteArray or blob.is_empty():return
	var data=blob.decompress(wide*deep*2,FileAccess.COMPRESSION_FASTLZ)
	if data.size()!=wide*deep*2:return
	cells=data
	changed=true
	dirty=true
	flush()

func sample_at(i):
	var v=cells[i]
	return (-v if v<192 else 256-v)*.004

func height(p):
	var base=area.height(p) if area else 0.
	if not changed:return base
	if area:p=area.back(p)
	var x=p.x/step+wide/2
	var z=p.y/step+deep/2
	if x<1. or z<1. or x>=wide-2 or z>=deep-2:return base
	var idx=(int(z)*wide+int(x))*2
	return base+lerpf(lerpf(sample_at(idx),sample_at(idx+2),x-int(x)),lerpf(sample_at(idx+2*wide),sample_at(idx+2*wide+2),x-int(x)),z-int(z))

# The ground as it is drawn, from the nearest corner of the grid. Quick enough to
# ask for every spark.
func rough(p):
	if not area:return 0.
	p=area.back(p)
	return folded[area.id].get_pixel(clampi(int(p.x/step+wide*.5),0,wide-1),clampi(int(p.y/step+deep*.5),0,deep-1)).r

func impact(p,scale):
	if area:p=area.back(p)
	var radius=clampf(2.13*scale,.97,3.36)
	var depth=clampf(.262*radius,.25,.68)
	var center=p/step+Vector2(wide/2,deep/2)
	var reach=ceili(radius*1.51/step)+1
	var phase=p.dot(Vector2(.37,1.77))
	for z in range(maxi(2,int(center.y)-reach),mini(deep-2,int(center.y)+reach+1)):
		for x in range(maxi(2,int(center.x)-reach),mini(wide-2,int(center.x)+reach+1)):
			var v=(Vector2(x,z)-center)*step/radius
			var a=v.angle()
			var grit=fposmod(sin(x*17.348+z*59.37)*339.417,1.)
			var r=v.length()*(1.+.087*sin(a*5.+phase)+.061*cos(a*9.-phase)+.112*(grit-.5))
			if r>1.34:continue
			var i=(z*wide+x)*2
			var old=sample_at(i)
			var bowl=depth*(1.-smoothstep(.17,.96,r))*(.92+.12*grit)
			var rim=(.07+.13*grit)*minf(1.,scale)*smoothstep(.65,.91,r)*(1.-smoothstep(.93,1.23,r))
			var y=minf(old,rim-bowl) if old<0. or bowl>rim else maxf(old,rim)
			cells[i]=roundi(-y/.004)&255
			cells[i+1]=maxi(cells[i+1],roundi(255*(1.-smoothstep(.56,1.31,r))*(.82+.18*grit)))
	changed=true
	dirty=true
