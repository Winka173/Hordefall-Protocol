extends RefCounted
# Pale clouds for gas, steam, coolant and screening smoke. One draw per region,
# whatever the number of clouds, and fewer puffs on the low setting.
const CAP=[190,84]
var puffs=[]
var mm
var dim=1.
var rng=RandomNumberGenerator.new()

func setup(g):
	puffs.clear()
	rng.seed=9907
	var quad=QuadMesh.new()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/vapor.gdshader")
	mat.render_priority=-1
	mat.set_shader_parameter("field",preload("res://old/fire_noise.png"))
	quad.material=mat
	mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=quad
	mm.instance_count=CAP[0]
	mm.visible_instance_count=0
	var node=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(node)
	dim=.5 if g.arena.night else 1.

func puff(g,p,travel,size,life,tint,density):
	if puffs.size()>=CAP[int(g.reduced)]:puffs.pop_front()
	puffs.append([p,travel,size,life,0.,rng.randf(),Color(tint)*Color(dim,dim,minf(1.,dim*1.12)),density])

# A loose handful somewhere inside a cloud.
func cloud(g,p,r,tint,density,rise=.35):
	var at=p+Vector2.from_angle(rng.randf()*TAU)*r*sqrt(rng.randf())*.8
	puff(g,g.surface(at,rng.randf_range(.3,.95)),Vector3(rng.randf_range(-.4,.15),rise,rng.randf_range(-.2,.2)),rng.randf_range(2.1,3.1),rng.randf_range(1.7,2.5),tint,density)

func update(dt):
	var n=0
	for i in range(puffs.size()-1,-1,-1):
		var f=puffs[i]
		f[4]+=dt
		if f[4]>=f[3]:
			puffs.remove_at(i)
			continue
	for f in puffs:
		var t=f[4]/f[3]
		var ease_out=1.-pow(1.-t,2.)
		mm.set_instance_transform(n,Transform3D(Basis.from_scale(Vector3.ONE*f[2]*(.4+.8*sqrt(t))),f[0]+f[1]*f[3]*ease_out*.6))
		mm.set_instance_color(n,f[6])
		mm.set_instance_custom_data(n,Color(t,f[5],f[7],0.))
		n+=1
	mm.visible_instance_count=n
