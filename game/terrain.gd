extends RefCounted
# The walkable square uses one shared vertex grid. Only its outermost ring
# stretches to the horizon. R stores signed displacement, G stores scorching.
const SIDE=257
const HALF=128
const STEP=.1875
const BYTES=SIDE*SIDE*2
static var grid
var cells=PackedByteArray()
var map
var dirty=false
var changed=false

var step=STEP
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
	cells.resize(BYTES)
	cells.fill(0)
	# Zero is flat, 1..191 is depression, 192..255 is raised soil.
	map=ImageTexture.create_from_image(image())
	mat.set_shader_parameter("scars",map)

func image():
	return Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_RG8,cells)

func flush():
	if dirty:
		map.update(image())
		dirty=false

func pack():
	return cells.compress(FileAccess.COMPRESSION_FASTLZ) if changed else PackedByteArray()

func restore(blob):
	if not blob is PackedByteArray or blob.is_empty():return
	var data=blob.decompress(BYTES,FileAccess.COMPRESSION_FASTLZ)
	if data.size()!=BYTES:return
	cells=data
	changed=true
	dirty=true
	flush()

func sample_at(i):
	var v=cells[i]
	return (-v if v<192 else 256-v)*.004

func height(p):
	if not changed:return 0.
	var x=p.x/step+HALF
	var z=p.y/step+HALF
	if x<1. or z<1. or x>=SIDE-2 or z>=SIDE-2:return 0.
	var idx=(int(z)*SIDE+int(x))*2
	return lerpf(lerpf(sample_at(idx),sample_at(idx+2),x-int(x)),lerpf(sample_at(idx+2*SIDE),sample_at(idx+2*SIDE+2),x-int(x)),z-int(z))

func impact(p,scale):
	var radius=clampf(2.13*scale,.97,3.36)
	var depth=clampf(.262*radius,.25,.68)
	var center=p/step+Vector2.ONE*HALF
	var reach=ceili(radius*1.51/step)+1
	var phase=p.dot(Vector2(.37,1.77))
	for z in range(maxi(2,int(center.y)-reach),mini(SIDE-2,int(center.y)+reach+1)):
		for x in range(maxi(2,int(center.x)-reach),mini(SIDE-2,int(center.x)+reach+1)):
			var v=(Vector2(x,z)-center)*step/radius
			var a=v.angle()
			var grit=fposmod(sin(x*17.348+z*59.37)*339.417,1.)
			var r=v.length()*(1.+.087*sin(a*5.+phase)+.061*cos(a*9.-phase)+.112*(grit-.5))
			if r>1.34:continue
			var i=(z*SIDE+x)*2
			var old=sample_at(i)
			var bowl=depth*(1.-smoothstep(.17,.96,r))*(.92+.12*grit)
			var rim=(.07+.13*grit)*minf(1.,scale)*smoothstep(.65,.91,r)*(1.-smoothstep(.93,1.23,r))
			var y=minf(old,rim-bowl) if old<0. or bowl>rim else maxf(old,rim)
			cells[i]=roundi(-y/.004)&255
			cells[i+1]=maxi(cells[i+1],roundi(255*(1.-smoothstep(.56,1.31,r))*(.82+.18*grit)))
	changed=true
	dirty=true
